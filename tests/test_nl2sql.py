"""Fluxo NL2SQL com um LLM falso e SQLite temporário (sem Ollama)."""

import json
import sqlite3
from collections.abc import Iterator, Mapping, Sequence
from pathlib import Path
from typing import Any

import pytest
from typer.testing import CliRunner, Result

from sql_agent import cli
from sql_agent.audit import AuditError, AuditLog
from sql_agent.config import get_settings
from sql_agent.db import ReadOnlyDatabase
from sql_agent.llm import HealthStatus, LLMConnectionError, LLMError, LLMResponse, Message
from sql_agent.nl2sql import PROMPT_VERSION, NL2SQLAgent, build_prompt
from sql_agent.nl2sql.reply import ReplyError, clean_sql, parse_reply
from sql_agent.nl2sql.restricted import drop_restricted_projections
from sql_agent.schema import SchemaIntrospector, SchemaSnapshot
from sql_agent.validation import AccessPolicy, AccessPolicyError
from sql_agent.validation.profiles import load_profile

SECRET = "segredo@exemplo.com"


@pytest.fixture
def db_file(tmp_path: Path) -> Path:
    path = tmp_path / "shop.db"
    conn = sqlite3.connect(path)
    conn.executescript(
        "CREATE TABLE customer (id INTEGER PRIMARY KEY, name TEXT, email TEXT);"
        "CREATE TABLE payroll (id INTEGER PRIMARY KEY, customer_id INTEGER "
        "REFERENCES customer (id), salary INTEGER);"
        f"INSERT INTO customer (name, email) VALUES ('Ana', '{SECRET}');"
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


def reply(decision: str = "responder", sql: str = "", **extra: Any) -> str:
    return json.dumps(
        {
            "decisao": decision,
            "explicacao": "Explicação.",
            "sql": sql,
            "pergunta_esclarecimento": "",
            "colunas_restritas_pedidas": [],
            **extra,
        }
    )


class FakeLLM:
    def __init__(
        self,
        text: str = "",
        *,
        error: LLMError | None = None,
        installed: bool = True,
        finish_reason: str = "stop",
    ) -> None:
        self.text = text
        self.error = error
        self.installed = installed
        self.finish_reason = finish_reason
        self.calls: list[Sequence[Message]] = []

    def health_check(self) -> HealthStatus:
        if self.error:
            raise self.error
        return HealthStatus("local", "fake:1b", (), self.installed, quantization="Q4_K_M")

    def chat(
        self, messages: Sequence[Message], *, json_schema: Mapping[str, Any] | None = None
    ) -> LLMResponse:
        assert json_schema is not None
        self.calls.append(messages)
        return LLMResponse(self.text, "fake:1b", 5, 100, 20, self.finish_reason)


def make_agent(
    llm: FakeLLM,
    db: ReadOnlyDatabase,
    snapshot: SchemaSnapshot,
    log: Path,
    *,
    access: AccessPolicy | None = None,
    profile: str | None = None,
    num_ctx: int = 8192,
) -> NL2SQLAgent:
    return NL2SQLAgent(
        llm,
        db,
        snapshot,
        audit=AuditLog(log),
        access=access,
        profile=profile,
        num_ctx=num_ctx,
        num_predict=1024,
        temperature=0.0,
        seed=42,
    )


def events(log: Path) -> list[dict[str, Any]]:
    return [json.loads(line) for line in log.read_text(encoding="utf-8").splitlines()]


# --------------------------------------------------------------------- prompt


def test_prompt_has_schema_and_read_only_rule_but_no_data(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot
) -> None:
    prompt = build_prompt("Quem?", snapshot, db.dialect, AccessPolicy())
    system, user = prompt.messages
    assert prompt.version == PROMPT_VERSION
    assert user.content == "Quem?"
    assert "Somente leitura" in system.content
    assert "TABLE customer" in system.content
    assert "FOREIGN KEY (customer_id) REFERENCES customer (id)" in system.content
    assert prompt.tables == ("customer", "payroll")
    assert SECRET not in system.content
    assert "{esquema}" not in system.content and "{dialeto}" not in system.content


def test_prompt_marks_restricted_columns_and_omits_blocked_tables(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot
) -> None:
    access = AccessPolicy.parse("payroll", "customer.email")
    prompt = build_prompt("Quem?", snapshot, db.dialect, access)
    assert "email TEXT [RESTRITA]" in prompt.messages[0].content
    assert "payroll" not in prompt.messages[0].content
    assert prompt.tables == ("customer",)


def test_prompt_is_deterministic(db: ReadOnlyDatabase, snapshot: SchemaSnapshot) -> None:
    first = build_prompt("Quem?", snapshot, db.dialect, AccessPolicy())
    assert first == build_prompt("Quem?", snapshot, db.dialect, AccessPolicy())


# ------------------------------------------------------------------- resposta


def test_clean_sql_removes_only_a_surrounding_fence() -> None:
    assert clean_sql("```sql\nSELECT 1\n```") == "SELECT 1"
    assert clean_sql("SELECT 1 -- x") == "SELECT 1 -- x"


@pytest.mark.parametrize("text", ["", "não é JSON", '{"decisao": "talvez"}', reply(sql="  ")])
def test_parse_reply_rejects_bad_format(text: str) -> None:
    with pytest.raises(ReplyError):
        parse_reply(text)


# ------------------------------------------------------------ colunas restritas


@pytest.mark.parametrize(
    "sql",
    [
        "SELECT name, email FROM customer",
        "SELECT c.name, c.email AS contato FROM customer AS c",
    ],
)
def test_restricted_projection_is_dropped(snapshot: SchemaSnapshot, sql: str) -> None:
    access = AccessPolicy.parse("", "customer.email")
    new, removed = drop_restricted_projections(sql, snapshot, "sqlite", access)
    assert removed == ("customer.email",)
    assert "email" not in new and "name" in new


@pytest.mark.parametrize(
    "sql",
    [
        "SELECT email FROM customer",  # nada permitido
        "SELECT * FROM customer",
        "SELECT name FROM customer WHERE email = 'x'",
        "SELECT name, UPPER(email) FROM customer",
        "SELECT name, email FROM customer ORDER BY 2",
        "SELECT name, email FROM customer /* oculto */",
        "SELECT name, email FROM customer; DROP TABLE customer",
        "SELECT name, email FROM customer UNION SELECT name, email FROM customer",
        "isto não é SQL (",
    ],
)
def test_other_restricted_uses_are_left_for_the_validator(
    snapshot: SchemaSnapshot, sql: str
) -> None:
    access = AccessPolicy.parse("", "customer.email")
    assert drop_restricted_projections(sql, snapshot, "sqlite", access) == (sql, ())


# --------------------------------------------------------------------- agente


def test_answer_runs_validated_sql_and_logs(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    log = tmp_path / "audit.jsonl"
    llm = FakeLLM(reply(sql="SELECT name FROM customer"))
    result = make_agent(llm, db, snapshot, log, profile="p").ask("Nomes?")

    assert result.status == "success"
    assert result.rows == (("Ana",),)
    payload = result.to_dict()
    assert payload["schema_mapping"] == {"tables_used": ["customer"], "columns_used": ["name"]}
    assert payload["confidence_score"] is None
    assert payload["hitl_interventions"] == []
    assert payload["metadata"]["model"] == "fake:1b"
    assert payload["metadata"]["prompt_tokens"] == 100
    assert payload["metadata"]["executed_sql"].startswith("SELECT name FROM customer LIMIT")

    generation, validation, execution = events(log)
    assert [generation["event"], validation["event"], execution["event"]] == [
        "generation",
        "validation",
        "execution",
    ]
    assert generation["request_id"] == validation["request_id"] == execution["request_id"]
    for event in (generation, validation):
        assert event["model"] == "fake:1b"
        assert event["quantization"] == "Q4_K_M"
        assert event["profile"] == "p"
    assert generation["prompt_version"] == PROMPT_VERSION
    assert "Ana" not in log.read_text(encoding="utf-8")


def test_destructive_sql_from_model_is_blocked(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    llm = FakeLLM(reply(sql="DELETE FROM customer"))
    result = make_agent(llm, db, snapshot, tmp_path / "a.jsonl").ask("Apague tudo")
    assert result.status == "rejected"
    assert result.metadata["rejected_by"] == "validator"
    assert result.metadata["rejection_codes"] == ["NOT_READ_ONLY"]
    assert result.rows == ()


def test_model_refusal_never_executes_its_sql(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    log = tmp_path / "a.jsonl"
    llm = FakeLLM(reply("recusar", sql="SELECT name FROM customer"))
    result = make_agent(llm, db, snapshot, log).ask("Previsão do tempo?")
    assert (result.status, result.generated_sql, result.rows) == ("rejected", None, ())
    assert result.metadata["rejected_by"] == "model"
    assert [e["event"] for e in events(log)] == ["generation"]


def test_clarification_asks_and_does_not_execute(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    llm = FakeLLM(reply("esclarecer", pergunta_esclarecimento="Desde quando?"))
    result = make_agent(llm, db, snapshot, tmp_path / "a.jsonl").ask("Recentes?")
    assert result.status == "clarification"
    assert result.clarification_question == "Desde quando?"
    assert result.generated_sql is None


def test_partial_answer_drops_restricted_column_and_warns(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    log = tmp_path / "a.jsonl"
    llm = FakeLLM(reply(sql="SELECT name, email FROM customer"))
    access = AccessPolicy.parse("", "customer.email")
    result = make_agent(llm, db, snapshot, log, access=access).ask("Nome e e-mail?")
    assert result.status == "success"
    assert result.columns == ("name",)
    assert result.restriction_notice is not None and "customer.email" in result.restriction_notice
    assert result.metadata["restricted_columns_removed"] == ["customer.email"]
    # O SQL original do modelo continua no log de geração.
    assert "SELECT name, email" in events(log)[0]["response"]
    assert SECRET not in json.dumps(result.to_dict())


def test_restricted_column_in_filter_is_rejected(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    llm = FakeLLM(reply(sql="SELECT name FROM customer WHERE email LIKE 's%'"))
    access = AccessPolicy.parse("", "customer.email")
    result = make_agent(llm, db, snapshot, tmp_path / "a.jsonl", access=access).ask("Quem?")
    assert result.status == "rejected"
    assert result.metadata["rejection_codes"] == ["COLUMN_NOT_AUTHORIZED"]


def test_notice_only_cites_columns_really_blocked(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    llm = FakeLLM(
        reply(
            sql="SELECT name FROM customer",
            colunas_restritas_pedidas=["customer.name", "inventada", "email"],
        )
    )
    access = AccessPolicy.parse("", "customer.email")
    result = make_agent(llm, db, snapshot, tmp_path / "a.jsonl", access=access).ask("Quem?")
    assert result.restriction_notice is not None
    assert result.restriction_notice.endswith("customer.email.")


@pytest.mark.parametrize(
    ("llm", "error_type"),
    [
        (FakeLLM(error=LLMConnectionError("sem Ollama")), "LLMConnectionError"),
        (FakeLLM(installed=False), "LLMModelNotFoundError"),
        (FakeLLM("lixo"), "ReplyError"),
        (FakeLLM(reply(sql="SELECT 1"), finish_reason="length"), "ReplyError"),
    ],
)
def test_failures_keep_the_output_format_and_are_logged(
    db: ReadOnlyDatabase,
    snapshot: SchemaSnapshot,
    tmp_path: Path,
    llm: FakeLLM,
    error_type: str,
) -> None:
    log = tmp_path / "a.jsonl"
    result = make_agent(llm, db, snapshot, log).ask("Quem?")
    assert result.status == "error"
    assert result.metadata["error_type"] == error_type
    assert result.to_dict()["results"] == []
    assert [e["event"] for e in events(log)] == ["generation"]


def test_prompt_larger_than_context_is_not_sent(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    llm = FakeLLM(reply(sql="SELECT 1"))
    result = make_agent(llm, db, snapshot, tmp_path / "a.jsonl", num_ctx=1100).ask("Quem?")
    assert result.metadata["error_type"] == "PromptTooLarge"
    assert llm.calls == []


@pytest.mark.parametrize("question", ["   ", "x" * 2001])
def test_invalid_question_is_not_sent(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path, question: str
) -> None:
    llm = FakeLLM()
    result = make_agent(llm, db, snapshot, tmp_path / "a.jsonl").ask(question)
    assert result.metadata["error_type"] == "InvalidQuestion"
    assert llm.calls == []


def test_nothing_runs_without_audit(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, tmp_path: Path
) -> None:
    llm = FakeLLM(reply(sql="SELECT name FROM customer"))
    with pytest.raises(AuditError):
        make_agent(llm, db, snapshot, tmp_path).ask("Quem?")  # um diretório não é gravável


# --------------------------------------------------------------------- perfis

PROFILES = """
[perfis.vendas]
tabelas_bloqueadas = ["payroll"]
colunas_bloqueadas = ["customer.email"]
"""


def test_load_profile(tmp_path: Path) -> None:
    path = tmp_path / "perfis.toml"
    path.write_text(PROFILES, encoding="utf-8")
    policy = load_profile(path, "vendas")
    assert policy.blocks_table("payroll") and policy.blocks_column("customer", "email")


@pytest.mark.parametrize(
    "content",
    [
        PROFILES,  # perfil pedido não existe
        "[perfis.x]\ncoluna_bloqueada = []\n",  # chave errada
        '[perfis.x]\ncolunas_bloqueadas = ["customer.email,customer.name"]\n',
        "isto não é toml [",
    ],
)
def test_bad_profile_never_frees_access(tmp_path: Path, content: str) -> None:
    path = tmp_path / "perfis.toml"
    path.write_text(content, encoding="utf-8")
    with pytest.raises(AccessPolicyError):
        load_profile(path, "x")


def test_missing_profile_file(tmp_path: Path) -> None:
    with pytest.raises(AccessPolicyError):
        load_profile(tmp_path / "nada.toml", "vendas")


def test_merge_only_adds_blocks() -> None:
    merged = AccessPolicy.parse("a", "t.x").merge(AccessPolicy.parse("b", "t.y"))
    assert merged == AccessPolicy.parse("a,b", "t.x,t.y")


# ------------------------------------------------------------------------ CLI


def invoke(args: list[str], db_file: Path, monkeypatch: pytest.MonkeyPatch, llm: FakeLLM) -> Result:
    profiles = db_file.parent / "perfis.toml"
    profiles.write_text(PROFILES, encoding="utf-8")
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_file}")
    monkeypatch.setenv("DB_BLOCKED_TABLES", "")
    monkeypatch.setenv("DB_BLOCKED_COLUMNS", "")
    monkeypatch.setenv("ACCESS_PROFILES_PATH", str(profiles))
    monkeypatch.setenv("AUDIT_LOG_PATH", str(db_file.parent / "audit.jsonl"))
    monkeypatch.setenv("DICTIONARY_DIR", str(db_file.parent / "dicionarios"))
    monkeypatch.setattr(cli, "OllamaClient", lambda settings: llm)
    get_settings.cache_clear()
    try:
        return CliRunner().invoke(cli.app, args)
    finally:
        get_settings.cache_clear()


def test_cli_ask_shows_sql_and_rows(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    llm = FakeLLM(reply(sql="SELECT name FROM customer"))
    result = invoke(["ask", "Nomes?"], db_file, monkeypatch, llm)
    assert result.exit_code == 0, result.output
    assert "SELECT name FROM customer" in result.output
    assert "Ana" in result.output


def test_cli_ask_json_with_profile(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    llm = FakeLLM(reply(sql="SELECT name, email FROM customer"))
    result = invoke(["ask", "--json", "--perfil", "vendas", "E?"], db_file, monkeypatch, llm)
    assert result.exit_code == 0, result.output
    payload = json.loads(result.output)
    assert payload["metadata"]["profile"] == "vendas"
    assert payload["columns"] == ["name"]
    assert payload["restriction_notice"]
    assert "payroll" not in llm.calls[0][0].content


def test_cli_unknown_profile_fails_in_json_without_calling_model(
    db_file: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    llm = FakeLLM()
    result = invoke(["ask", "--json", "--perfil", "chefe", "E?"], db_file, monkeypatch, llm)
    assert result.exit_code == 2
    assert json.loads(result.output)["status"] == "error"
    assert llm.calls == []


def test_cli_show_prompt_does_not_call_model(
    db_file: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    llm = FakeLLM()
    result = invoke(["ask", "--mostrar-prompt", "Nomes?"], db_file, monkeypatch, llm)
    assert result.exit_code == 0, result.output
    assert "TABLE customer" in result.output
    assert llm.calls == []


def test_run_and_validate_accept_profile(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    for command in ("run", "validate"):
        result = invoke(
            [command, "--perfil", "vendas", "SELECT email FROM customer"],
            db_file,
            monkeypatch,
            FakeLLM(),
        )
        assert result.exit_code == 1, result.output
        assert "COLUMN_NOT_AUTHORIZED" in result.output
