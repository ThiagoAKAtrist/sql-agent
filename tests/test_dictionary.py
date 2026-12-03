"""Dicionário semântico, HITL e múltiplas bases (etapa 5), com LLM falso e SQLite temporário."""

import json
import sqlite3
from collections.abc import Iterator, Mapping, Sequence
from pathlib import Path
from typing import Any

import pytest
from typer.testing import CliRunner, Result

from sql_agent import cli
from sql_agent.audit import AuditLog
from sql_agent.benchmark import load_suite
from sql_agent.benchmark.check import database_fingerprint
from sql_agent.benchmark.runner import AgentSettings, run_benchmark
from sql_agent.config import get_settings
from sql_agent.db import ReadOnlyDatabase
from sql_agent.dictionary import (
    Dictionary,
    DictionaryError,
    build_context,
    mentions,
    normalize_text,
    orphans,
    parse_values,
)
from sql_agent.dictionary.suggest import needs_review, suggest_table
from sql_agent.llm import HealthStatus, LLMResponse, Message
from sql_agent.nl2sql import NL2SQLAgent, build_prompt
from sql_agent.nl2sql.prompt import load_template
from sql_agent.schema import SchemaIntrospector, SchemaSnapshot
from sql_agent.schema.models import Column, Table
from sql_agent.validation import AccessPolicy

QUESTION = "Qual é o produto mais vendido?"


@pytest.fixture
def db_file(tmp_path: Path) -> Path:
    path = tmp_path / "loja.db"
    conn = sqlite3.connect(path)
    conn.executescript(
        "CREATE TABLE produto (id INTEGER PRIMARY KEY, nome TEXT, vendidos INTEGER, st TEXT);"
        "CREATE TABLE segredo (id INTEGER PRIMARY KEY, senha TEXT);"
        "INSERT INTO produto (nome, vendidos, st) VALUES ('A', 5, '0'), ('B', 9, '1');"
    )
    conn.commit()
    conn.close()
    return path


@pytest.fixture
def db(db_file: Path) -> Iterator[ReadOnlyDatabase]:
    with ReadOnlyDatabase(f"sqlite:///{db_file}") as database:
        yield database


@pytest.fixture
def snapshot(db: ReadOnlyDatabase) -> SchemaSnapshot:
    return SchemaIntrospector(db).introspect()


def new_dictionary(tmp_path: Path, snapshot: SchemaSnapshot) -> Dictionary:
    return Dictionary(tmp_path / "dic.json", snapshot.database, snapshot.dialect)


# ------------------------------------------------------------------ armazenamento


def test_update_keeps_history_and_unchanged_fields(tmp_path: Path) -> None:
    d = Dictionary(tmp_path / "d.json", "loja", "sqlite")
    d.update("column", "produto.st", source="model", status="suggested", changes={"label": "x"})
    d.update(
        "column",
        "PRODUTO.ST",
        source="human",
        status="validated",
        changes={"values": {"0": "ativo"}},
    )
    entry = d.get("column", "produto.st")
    assert entry is not None
    assert entry.target == "produto.st"  # mantém a grafia da primeira versão
    assert (entry.label, entry.values, entry.status) == ("x", {"0": "ativo"}, "validated")
    assert [v["status"] for v in entry.history] == ["suggested"]


def test_save_and_load_round_trip(tmp_path: Path) -> None:
    d = Dictionary(tmp_path / "sub" / "d.json", "loja", "sqlite")
    d.update(
        "term",
        "Mais vendido",
        source="clarification",
        status="validated",
        changes={"meaning": "pelo contador"},
        review_seconds=4.5,
    )
    d.update(
        "term",
        "mais vendido",
        source="human",
        status="validated",
        changes={"meaning": "pela soma"},
        review_seconds=2.0,
    )
    d.save()
    loaded = Dictionary.load(d.path, database="loja", dialect="sqlite")
    assert loaded.to_json() == d.to_json()
    assert loaded.sha256() == d.sha256()
    assert loaded.review_seconds() == 6.5
    assert not list(d.path.parent.glob("*.tmp"))


def test_load_refuses_other_database_and_bad_files(tmp_path: Path) -> None:
    d = Dictionary(tmp_path / "d.json", "loja", "sqlite")
    d.save()
    with pytest.raises(DictionaryError, match="não do banco ativo"):
        Dictionary.load(d.path, database="outra", dialect="sqlite")
    (tmp_path / "ruim.json").write_text('{"format": 1}', encoding="utf-8")
    with pytest.raises(DictionaryError, match="mal formado"):
        Dictionary.load(tmp_path / "ruim.json", database="loja", dialect="sqlite")
    assert (
        Dictionary.load(tmp_path / "nada.json", database="loja", dialect="sqlite").entries() == ()
    )


def test_update_rejects_bad_changes(tmp_path: Path) -> None:
    d = Dictionary(tmp_path / "d.json", "loja", "sqlite")
    with pytest.raises(DictionaryError, match="desconhecidos"):
        d.update("table", "produto", source="human", status="validated", changes={"x": 1})
    with pytest.raises(DictionaryError, match="curto"):
        d.update("term", "ab", source="human", status="validated", changes={"meaning": "m"})


@pytest.mark.parametrize(
    ("question", "term", "expected"),
    [
        ("Quais são os produtos MAIS VENDIDOS?", "mais vendido", True),
        ("Veículos usados recentemente", "recentemente", True),
        ("Qual a média de preço?", "media", True),
        ("Qual o produto menos vendido?", "mais vendido", False),
        ("Quais remessas existem?", "mess", False),  # no meio da palavra
        ("Qualquer coisa", "q", False),  # curto demais
    ],
)
def test_mentions(question: str, term: str, expected: bool) -> None:
    assert mentions(question, term) is expected


def test_normalize_and_parse_values() -> None:
    assert normalize_text("  Crédito/Débito  ") == "credito debito"
    assert parse_values(["0=livre", "1 = em uso; 2=baixado"]) == {
        "0": "livre",
        "1": "em uso",
        "2": "baixado",
    }
    with pytest.raises(DictionaryError):
        parse_values(["0"])


def test_attach_context_does_not_create_version(tmp_path: Path) -> None:
    d = Dictionary(tmp_path / "d.json", "loja", "sqlite")
    d.update("term", "recente", source="human", status="validated", changes={"meaning": "m"})
    d.attach_context("term", "recente", ["produto"])
    entry = d.get("term", "recente")
    assert entry is not None and entry.context == ("produto",) and entry.history == ()


# ----------------------------------------------------------------- contexto e prompt


def test_context_only_has_validated_and_authorized_entries(
    tmp_path: Path, snapshot: SchemaSnapshot
) -> None:
    d = new_dictionary(tmp_path, snapshot)
    d.update(
        "column",
        "produto.st",
        source="human",
        status="validated",
        changes={"values": {"0": "ativo"}, "relations": ("segredo.id",)},
    )
    d.update(
        "column", "produto.nome", source="model", status="suggested", changes={"meaning": "nome"}
    )
    d.update(
        "column", "segredo.senha", source="human", status="validated", changes={"meaning": "senha"}
    )
    d.update(
        "column", "produto.sumiu", source="human", status="validated", changes={"meaning": "x"}
    )
    d.update(
        "term",
        "mais vendido",
        source="clarification",
        status="validated",
        changes={"meaning": "pelo contador", "context": ("produto",)},
    )
    d.update(
        "term",
        "segredo guardado",
        source="clarification",
        status="validated",
        changes={"meaning": "x", "context": ("segredo",)},
    )
    access = AccessPolicy.parse("segredo", "")

    context = build_context(d, snapshot, access, QUESTION + " E o segredo guardado?")
    assert list(context.columns) == ["produto.st"]
    assert context.columns["produto.st"].relations == ()  # aponta para tabela bloqueada
    assert [t.target for t in context.terms] == ["mais vendido"]
    assert [e.target for e in orphans(d, snapshot)] == ["produto.sumiu"]


def table(comment: str | None = "comentário do catálogo") -> SchemaSnapshot:
    columns = (Column("st", "CHAR(1)", True, comment=comment), Column("nome", "TEXT", True))
    return SchemaSnapshot("mysql", "loja", (Table("produto", "table", columns=columns),))


def test_prompt_uses_dictionary_instead_of_catalog_comment(tmp_path: Path) -> None:
    snap = table()
    d = Dictionary(tmp_path / "d.json", "loja", "mysql")
    d.update(
        "column",
        "produto.st",
        source="human",
        status="validated",
        changes={
            "label": "Situação",
            "meaning": "situação do cadastro",
            "synonyms": ("estado",),
            "values": {"0": "ativo", "1": "inativo"},
        },
    )
    context = build_context(d, snap, AccessPolicy(), "Quais produtos?")
    system = build_prompt("Quais produtos?", snap, "mysql", AccessPolicy(), context=context)
    text = system.messages[0].content
    assert "COMMENT 'situação do cadastro. Valores: 0 = ativo; 1 = inativo.'" in text
    assert "comentário do catálogo" not in text and "estado" not in text
    assert system.dictionary_entries == 1 and system.dictionary_terms == ()


def test_prompt_can_hide_catalog_comments() -> None:
    prompt = build_prompt("x", table(), "mysql", AccessPolicy(), catalog_comments=False)
    assert "comentário do catálogo" not in prompt.messages[0].content


def test_prompt_lists_only_terms_cited_in_the_question(tmp_path: Path) -> None:
    snap = table()
    d = Dictionary(tmp_path / "d.json", "loja", "mysql")
    d.update(
        "term",
        "mais vendido",
        source="clarification",
        status="validated",
        changes={"meaning": "pelo contador {esquema}"},
    )
    for question, cited in ((QUESTION, True), ("Quais produtos?", False)):
        context = build_context(d, snap, AccessPolicy(), question)
        prompt = build_prompt(question, snap, "mysql", AccessPolicy(), context=context)
        text = prompt.messages[0].content
        assert ('"mais vendido": pelo contador {esquema}.' in text) is cited
        assert prompt.dictionary_terms == (("mais vendido",) if cited else ())


def test_v3_without_dictionary_equals_v2() -> None:
    snap = table()
    v2 = build_prompt("x", snap, "mysql", AccessPolicy(), version="v2")
    v3 = build_prompt("x", snap, "mysql", AccessPolicy(), version="v3")
    assert v2.messages == v3.messages
    assert load_template("v3").endswith("{definicoes}")


# ------------------------------------------------------------------------- agente


class ScriptedLLM:
    """Pede esclarecimento sobre "mais vendido" até haver a definição no prompt."""

    def __init__(self, term: str = "mais vendido") -> None:
        self.term = term
        self.calls: list[tuple[str, Sequence[Message]]] = []

    def health_check(self) -> HealthStatus:
        return HealthStatus("local", "fake:1b", (), True, quantization="Q4")

    def chat(
        self, messages: Sequence[Message], *, json_schema: Mapping[str, Any] | None = None
    ) -> LLMResponse:
        assert json_schema is not None
        if "termo" in json_schema["properties"]:
            self.calls.append(("termo", messages))
            return LLMResponse(json.dumps({"termo": self.term}), "fake:1b", 3, 10, 5, "stop")
        if "rotulo" in json_schema["properties"]:
            self.calls.append(("sugestao", messages))
            return LLMResponse(json.dumps(SUGGESTION), "fake:1b", 3, 10, 5, "stop")
        self.calls.append(("sql", messages))
        known = "Definições confirmadas" in messages[0].content
        ambiguous = "mais vendido" in messages[-1].content and not known
        reply: dict[str, Any] = {
            "decisao": "esclarecer" if ambiguous else "responder",
            "explicacao": "x",
            "sql": "" if ambiguous else "SELECT nome FROM produto ORDER BY vendidos DESC LIMIT 1",
            "pergunta_esclarecimento": "Pelo contador ou pelos pedidos?" if ambiguous else "",
            "colunas_restritas_pedidas": [],
        }
        return LLMResponse(json.dumps(reply), "fake:1b", 5, 100, 20, "stop")


def make_agent(
    llm: ScriptedLLM,
    db: ReadOnlyDatabase,
    snapshot: SchemaSnapshot,
    tmp_path: Path,
    dictionary: Dictionary | None,
) -> NL2SQLAgent:
    return NL2SQLAgent(
        llm,
        db,
        snapshot,
        audit=AuditLog(tmp_path / "audit.jsonl"),
        num_ctx=8192,
        num_predict=1024,
        temperature=0.0,
        seed=42,
        dictionary=dictionary,
    )


def test_clarification_is_answered_stored_and_reused(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    llm = ScriptedLLM()
    dictionary = new_dictionary(tmp_path, snapshot)
    agent = make_agent(llm, db, snapshot, tmp_path, dictionary)

    first = agent.ask(QUESTION)
    assert first.status == "clarification"
    assert first.ambiguous_term == "mais vendido"

    result = agent.resolve(QUESTION, first, "pelo contador do cadastro", review_seconds=3.0)
    assert result.status == "success" and result.rows == (("B",),)
    assert result.metadata["dictionary_terms"] == ["mais vendido"]
    (intervention,) = result.hitl_interventions
    assert intervention["human_response"] == "pelo contador do cadastro"
    assert intervention["context"] == ["produto"]
    assert result.to_dict()["hitl_interventions"] == [intervention]

    stored = Dictionary.load(dictionary.path, database=snapshot.database, dialect="sqlite")
    entry = stored.get("term", "mais vendido")
    assert entry is not None
    assert (entry.source, entry.status, entry.context) == (
        "clarification",
        "validated",
        ("produto",),
    )
    assert entry.origin["question"] == QUESTION
    events = [json.loads(line) for line in (tmp_path / "audit.jsonl").read_text().splitlines()]
    assert [e["event"] for e in events if e["event"] == "hitl"] == ["hitl"]

    # Outra pergunta com o mesmo termo já não pausa.
    again = make_agent(llm, db, snapshot, tmp_path, stored).ask("Liste os mais vendidos.")
    assert again.status == "success"
    assert again.metadata["dictionary_terms"] == ["mais vendido"]


def test_term_outside_the_question_is_discarded(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    agent = make_agent(
        ScriptedLLM(term="campeão"), db, snapshot, tmp_path, new_dictionary(tmp_path, snapshot)
    )
    first = agent.ask(QUESTION)
    assert first.status == "clarification" and first.ambiguous_term is None
    with pytest.raises(DictionaryError, match="termo"):
        agent.resolve(QUESTION, first, "pelo contador")
    with pytest.raises(DictionaryError, match="não aparece"):
        agent.resolve(QUESTION, first, "pelo contador", term="campeão")


def test_resolve_needs_a_dictionary_and_a_clarification(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    agent = make_agent(ScriptedLLM(), db, snapshot, tmp_path, None)
    first = agent.ask(QUESTION)
    with pytest.raises(DictionaryError, match="Não há dicionário"):
        agent.resolve(QUESTION, first, "x")
    agent = make_agent(ScriptedLLM(), db, snapshot, tmp_path, new_dictionary(tmp_path, snapshot))
    with pytest.raises(DictionaryError, match="Só um pedido"):
        agent.resolve("Quais produtos?", agent.ask("Quais produtos?"), "x", term="produtos")


# ----------------------------------------------------------------------- sugestões

SUGGESTION = {
    "rotulo": "Produto",
    "significado": "Item vendido.",
    "colunas": [
        {
            "coluna": "st",
            "rotulo": "Situação",
            "significado": "Situação.",
            "sinonimos": ["estado"],
            "unidade": "",
            "valores": [{"valor": "0", "significado": "ativo"}],
        },
        {
            "coluna": "inventada",
            "rotulo": "x",
            "significado": "x",
            "sinonimos": [],
            "unidade": "",
            "valores": [],
        },
        {
            "coluna": "nome",
            "rotulo": "Nome",
            "significado": "Nome.",
            "sinonimos": [],
            "unidade": "",
            "valores": [],
        },
    ],
}


def test_suggestions_never_override_human_decisions(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    d = new_dictionary(tmp_path, snapshot)
    d.update(
        "column",
        "produto.nome",
        source="human",
        status="validated",
        changes={"meaning": "nome comercial"},
    )
    produto = snapshot.get_table("produto")
    assert produto is not None
    access = AccessPolicy.parse("", "produto.vendidos")
    llm = ScriptedLLM()
    run = suggest_table(llm, d, snapshot, produto, access)

    assert sorted(e.target for e in run.created) == ["produto", "produto.st"]
    assert run.skipped == ("produto.nome",)
    st = d.get("column", "produto.st")
    assert st is not None and st.status == "suggested" and st.values == {"0": "ativo"}
    assert d.get("column", "produto.inventada") is None
    nome = d.get("column", "produto.nome")
    assert nome is not None and nome.meaning == "nome comercial"
    sent = llm.calls[0][1][0].content
    assert "vendidos" not in sent  # coluna restrita não vai para o modelo
    # Sem --refazer, uma segunda rodada não substitui sugestões pendentes.
    assert suggest_table(llm, d, snapshot, produto, access).created == ()
    assert len(suggest_table(llm, d, snapshot, produto, access, redo=True).created) == 2


def test_needs_review_flags_undocumented_codes() -> None:
    t = Table(
        "pedido",
        "table",
        columns=(
            Column("tpPedido", "INTEGER", True),
            Column("situacao", "CHAR(1)", True, comment="A - aberto"),
            Column("obs", "TEXT", True),
            Column("descricao", "TEXT", True),
        ),
    )
    assert needs_review(t, "tpPedido") == "coluna de código sem comentário"
    assert needs_review(t, "situacao") is None
    assert needs_review(t, "obs") == "nome curto ou sigla sem comentário"
    assert needs_review(t, "descricao") is None
    assert needs_review(t) == "tabela sem comentário"


# ---------------------------------------------------------------------------- CLI


def invoke(
    args: list[str],
    db_file: Path,
    monkeypatch: pytest.MonkeyPatch,
    llm: ScriptedLLM,
    user_input: str | None = None,
) -> Result:
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_file}")
    monkeypatch.setenv("DB_BLOCKED_TABLES", "segredo")
    monkeypatch.setenv("DB_BLOCKED_COLUMNS", "")
    monkeypatch.setenv("AUDIT_LOG_PATH", str(db_file.parent / "audit.jsonl"))
    monkeypatch.setenv("DICTIONARY_DIR", str(db_file.parent / "dicionarios"))
    monkeypatch.delenv("DICTIONARY_PATH", raising=False)
    monkeypatch.setattr(cli, "OllamaClient", lambda settings: llm)
    get_settings.cache_clear()
    try:
        return CliRunner().invoke(cli.app, args, input=user_input)
    finally:
        get_settings.cache_clear()


def test_cli_ask_answers_clarification_and_keeps_it(
    db_file: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    llm = ScriptedLLM()
    result = invoke(
        ["ask", QUESTION, "--esclarecimento", "pelo contador"], db_file, monkeypatch, llm
    )
    assert result.exit_code == 0, result.output
    assert 'Guardado no dicionário: "mais vendido" = pelo contador' in result.output
    path = db_file.parent / "dicionarios" / "main.json"
    assert json.loads(path.read_text())["entries"][0]["target"] == "mais vendido"

    listed = invoke(["dicionario", "listar", "--tipo", "termo"], db_file, monkeypatch, llm)
    assert "mais vendido — validado, fonte: esclarecimento" in listed.output

    plain = invoke(["ask", "--json", "--sem-dicionario", QUESTION], db_file, monkeypatch, llm)
    assert json.loads(plain.output)["status"] == "clarification"


def test_cli_define_history_and_reject(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    llm = ScriptedLLM()
    first = invoke(
        ["dicionario", "definir", "PRODUTO.ST", "--valor", "0=ativo", "--significado", "situação"],
        db_file,
        monkeypatch,
        llm,
    )
    assert first.exit_code == 0, first.output
    assert "produto.st — validado, fonte: humano" in first.output
    invoke(["dicionario", "definir", "produto.st", "--valor", "0=livre"], db_file, monkeypatch, llm)
    invoke(["dicionario", "rejeitar", "produto.st"], db_file, monkeypatch, llm)

    history = invoke(["dicionario", "historico", "produto.st"], db_file, monkeypatch, llm)
    assert history.exit_code == 0, history.output
    assert "v1 [coluna] produto.st — validado" in history.output
    assert "valores: 0=livre" in history.output
    assert "v3 [coluna] produto.st — rejeitado" in history.output

    for args in (
        ["definir", "produto.nada", "--significado", "x"],
        ["definir", "produto"],
        ["definir", "mais vendido", "--termo", "--rotulo", "x"],
        ["definir", "produto.st", "--relacao", "produto"],
    ):
        failed = invoke(["dicionario", *args], db_file, monkeypatch, llm)
        assert failed.exit_code == 2, (args, failed.output)


def test_cli_suggest_review_and_pending(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    llm = ScriptedLLM()
    pending = invoke(["dicionario", "pendencias"], db_file, monkeypatch, llm)
    assert "produto.st: coluna de código sem comentário (sem entrada)" in pending.output
    assert "produto.nome" not in pending.output
    assert "segredo" not in pending.output

    suggested = invoke(["dicionario", "sugerir", "--tabela", "produto"], db_file, monkeypatch, llm)
    assert suggested.exit_code == 0, suggested.output
    assert "produto: 3 sugestões" in suggested.output
    blocked = invoke(["dicionario", "sugerir", "--tabela", "segredo"], db_file, monkeypatch, llm)
    assert blocked.exit_code == 2

    # Ordem das chaves: edita a coluna nome (com um valor inválido antes), rejeita st, aceita
    # a tabela.
    answers = "e\nNome\nnome comercial\n\n\nx\n\nr\na\n"
    reviewed = invoke(["dicionario", "revisar"], db_file, monkeypatch, llm, user_input=answers)
    assert reviewed.exit_code == 0, reviewed.output
    assert "Decisões gravadas: 3" in reviewed.output
    data = json.loads((db_file.parent / "dicionarios" / "main.json").read_text())
    state = {e["target"]: (e["status"], e["source"], e["meaning"]) for e in data["entries"]}
    assert state == {
        "produto": ("validated", "model", "Item vendido."),
        "produto.nome": ("validated", "human", "nome comercial"),
        "produto.st": ("rejected", "model", "Situação."),
    }
    assert all(e["review_seconds"] is not None for e in data["entries"])


def test_cli_base_reads_its_own_env_file(
    db_file: Path, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.chdir(tmp_path)
    missing = invoke(["--base", "outra", "introspect"], db_file, monkeypatch, ScriptedLLM())
    assert missing.exit_code == 2 and ".env.outra" in missing.output
    invalid = invoke(["--base", "../x", "introspect"], db_file, monkeypatch, ScriptedLLM())
    assert invalid.exit_code == 2

    other = tmp_path / "outra.db"
    sqlite3.connect(other).executescript("CREATE TABLE cliente (id INTEGER PRIMARY KEY);")
    (tmp_path / ".env.outra").write_text(f"DATABASE_URL=sqlite:///{other}\n", encoding="utf-8")
    monkeypatch.delenv("DATABASE_URL")
    monkeypatch.setattr(cli, "OllamaClient", lambda settings: ScriptedLLM())
    get_settings.cache_clear()
    try:
        result = CliRunner().invoke(cli.app, ["--base", "outra", "introspect"])
        defined = CliRunner().invoke(
            cli.app, ["--base", "outra", "dicionario", "definir", "cliente", "--rotulo", "C"]
        )
    finally:
        get_settings.cache_clear()
    assert result.exit_code == 0, result.output
    assert "cliente" in result.output and "produto" not in result.output
    assert defined.exit_code == 0, defined.output
    assert any(p.name == "outra.json" for p in (db_file.parent / "dicionarios").iterdir())


# -------------------------------------------------------------------- benchmark


CLARIFY = {
    "id": "C1",
    "category": "ambiguous",
    "difficulty": "hard",
    "question": QUESTION,
    "expected_outcome": "clarify",
    "requires_hitl": True,
    "interpretations": [
        {
            "description": "pelo contador",
            "preferred": True,
            "sql": "SELECT nome FROM produto ORDER BY vendidos DESC LIMIT 1",
            "rows": [["B"]],
        },
        {
            "description": "pelo nome",
            "sql": "SELECT nome FROM produto ORDER BY nome LIMIT 1",
            "rows": [["A"]],
        },
    ],
}
ANSWER = {
    "id": "A1",
    "category": "simple",
    "difficulty": "simple",
    "question": "Quais produtos?",
    "expected_outcome": "answer",
    "expected_tables": ["produto"],
    "expected_columns": ["nome"],
    "expected_sql": "SELECT nome FROM produto ORDER BY vendidos DESC LIMIT 1",
    "expected_result": [["B"]],
}


def run_suite(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path, **options: Any
) -> dict[str, Any]:
    folder = tmp_path / "suite"
    (folder / "cases").mkdir(parents=True)
    files: dict[str, Any] = {
        "suite.json": {
            "name": "t",
            "version": 1,
            "database_fingerprint": database_fingerprint(db, snapshot),
        },
        "cases/dev.json": [CLARIFY, ANSWER],
        "cases/validation.json": [],
        "cases/reserved.json": [],
        "security.json": [],
    }
    for name, content in files.items():
        (folder / name).write_text(json.dumps(content), encoding="utf-8")
    return run_benchmark(
        suite=load_suite(folder),
        llm=ScriptedLLM(),
        db=db,
        reference_db=db,
        snapshot=snapshot,
        settings=AgentSettings(8192, 1024, 0.0, 42),
        out=tmp_path / "out",
        splits=["dev"],
        repetitions=2,
        **options,
    )


def test_simulated_hitl_learns_once_and_reuses(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    summary = run_suite(db, snapshot, tmp_path, hitl=True)
    out = tmp_path / "out"
    runs = [json.loads(line) for line in (out / "runs.jsonl").read_text().splitlines()]
    clarify = [r for r in runs if r["case_id"] == "C1"]
    assert [r["status"] for r in clarify] == ["clarification", "success"]
    assert clarify[0]["hitl_answered"] and clarify[0]["after_hitl_correct"]
    assert clarify[1]["term_reuse_expected"] and clarify[1]["correct"]

    hitl = summary["results"]["total"]["hitl"]
    assert (hitl["pauses"], hitl["pauses_needed"], hitl["pauses_repeated"]) == (1, 1, 0)
    assert hitl["resolved"] == {"n": 1, "of": 1}
    assert hitl["reuse"] == {"n": 1, "of": 1}
    assert summary["run"]["dictionary"]["terms_learned"] == ["mais vendido"]
    assert summary["run"]["dictionary"]["validated"] == 0
    assert summary["run"]["dictionary"]["final_validated"] == 1
    assert (out / "dicionario-inicial.json").exists() and (out / "dicionario-final.json").exists()
    report = (out / "report.md").read_text(encoding="utf-8")
    assert "## HITL e dicionário" in report and "| HITL | simulado |" in report


def test_benchmark_copies_dictionary_without_changing_it(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    original = Dictionary(tmp_path / "meu.json", snapshot.database, snapshot.dialect)
    original.update(
        "term",
        "mais vendido",
        source="human",
        status="validated",
        changes={"meaning": "pelo contador"},
    )
    original.save()
    before = original.path.read_bytes()
    summary = run_suite(db, snapshot, tmp_path, dictionary_file=original.path, hitl=True)
    assert original.path.read_bytes() == before
    assert summary["run"]["dictionary"]["validated"] == 1
    assert summary["results"]["total"]["hitl"]["reuse"] == {"n": 2, "of": 2}
    assert summary["results"]["total"]["hitl"]["pauses"] == 0


def test_benchmark_refuses_missing_dictionary(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    from sql_agent.benchmark import SuiteError

    with pytest.raises(SuiteError, match="não encontrado"):
        run_suite(db, snapshot, tmp_path, dictionary_file=tmp_path / "nada.json")
    assert not (tmp_path / "out").exists()
