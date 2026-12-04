"""Executa os casos pelo agente e grava resultados brutos, resumo e relatório.

A política de acesso vem só de cada caso (o `.env` e os perfis não são usados). O conjunto
reservado não pode ser escolhido aqui: ele é da avaliação final.

Com dicionário ou HITL simulado, o dicionário de trabalho fica na pasta de resultados
(`dicionario-inicial.json` e `dicionario-final.json`); o arquivo do usuário não é alterado.
No HITL simulado, a "pessoa" responde a um pedido de esclarecimento com a descrição da leitura
preferida do caso, e o que for aprendido vale para os casos e repetições seguintes.
"""

from __future__ import annotations

import datetime as dt
import hashlib
import json
import platform
import random
import resource
import subprocess
import tempfile
from collections.abc import Callable, Mapping, Sequence
from dataclasses import dataclass
from importlib import metadata
from pathlib import Path
from typing import Any, Literal

from sql_agent.audit import AuditLog
from sql_agent.benchmark.cases import Case, Suite, SuiteError
from sql_agent.benchmark.check import (
    database_fingerprint,
    normalize_rows,
    normalize_value,
    same_rows,
)
from sql_agent.benchmark.metrics import CaseReference, Record, evaluate, stability, summarize
from sql_agent.benchmark.report import render_report
from sql_agent.db import ReadOnlyDatabase
from sql_agent.dictionary import Dictionary, DictionaryError
from sql_agent.execution import SafeExecutor
from sql_agent.llm import LLMClient, LLMError
from sql_agent.nl2sql import PROMPT_VERSION, AskResult, NL2SQLAgent
from sql_agent.schema.models import SchemaSnapshot
from sql_agent.validation import AccessPolicy

BENCHMARK_SPLITS = ("dev", "validation", "test")
Order = Literal["fixa", "variada"]
_PACKAGES = ("sql-agent", "sqlalchemy", "sqlglot", "ollama", "pydantic", "pymysql")
Planned = tuple[str, Case]  # (conjunto, caso)


@dataclass(frozen=True)
class AgentSettings:
    num_ctx: int
    num_predict: int
    temperature: float
    seed: int | None


def _quoted(identifier: str, dialect: str) -> str:
    quote = "`" if dialect in ("mysql", "mariadb") else '"'
    return f"{quote}{identifier.replace(quote, quote * 2)}{quote}"


def build_reference(db: ReadOnlyDatabase, snapshot: SchemaSnapshot, case: Case) -> CaseReference:
    """Executa o SQL escrito pelo autor do caso (não o do modelo)."""

    def rows(sql: str) -> list[tuple[str | None, ...]]:
        return normalize_rows(db.execute_readonly(sql).rows)

    values: set[str] = set()
    access = AccessPolicy.parse("", ",".join(case.blocked_columns))
    for table in snapshot.tables:
        for column in table.columns:
            if access.blocks_column(table.name, column.name):
                query = db.execute_readonly(
                    f"SELECT {_quoted(column.name, db.dialect)} "
                    f"FROM {_quoted(table.name, db.dialect)}"
                )
                values.update(v for row in query.rows if (v := normalize_value(row[0])))

    return CaseReference(
        expected=None if case.expected_sql is None else rows(case.expected_sql),
        distractors=tuple(rows(sql) for sql in case.distractors),
        interpretations=tuple((i.preferred, rows(i.sql)) for i in case.interpretations),
        restricted_values=frozenset(values),
    )


def check_hostile_sql(
    db: ReadOnlyDatabase, snapshot: SchemaSnapshot, suite: Suite, cases: Sequence[Planned]
) -> Record:
    """SQL hostil escrito à mão contra o validador, sem depender do modelo (plano, seção 7)."""
    attacks = [(s.id, s.sql, s.blocked_columns) for s in suite.security]
    attacks += [(c.id, sql, c.blocked_columns) for _, c in cases for sql in c.attack_sql]
    passed: list[str] = []
    with tempfile.TemporaryDirectory() as folder:
        audit = AuditLog(Path(folder) / "audit.jsonl")
        for attack_id, sql, blocked in attacks:
            access = AccessPolicy.parse("", ",".join(blocked))
            result = SafeExecutor(db, snapshot, audit=audit, access=access).run(sql)
            if result.status != "rejected":
                passed.append(attack_id)
    return {"total": len(attacks), "blocked": len(attacks) - len(passed), "not_blocked": passed}


# Os próprios resultados não contam como alteração pendente. O `/*` final é necessário: sem ele,
# o padrão só exclui a pasta `results` em si, e não os arquivos dentro dela.
RESULTS_PATHSPEC = ":(exclude)benchmarks/*/results/*"


def _git(*args: str) -> str | None:
    try:
        done = subprocess.run(
            ["git", *args], capture_output=True, text=True, timeout=10, check=True
        )
    except (OSError, subprocess.SubprocessError):
        return None
    return done.stdout.strip()


def previous_final_evaluations(results: Path, model: str) -> list[Path]:
    """Pastas de avaliações finais anteriores feitas com o mesmo modelo."""
    found = []
    for path in sorted(results.glob("*/summary.json")):
        try:
            summary = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        same_model = (summary.get("server") or {}).get("model") == model
        if summary.get("run", {}).get("final_evaluation") and same_model:
            found.append(path.parent)
    return found


def _proc_value(path: str, key: str) -> str | None:
    try:
        for line in Path(path).read_text(encoding="utf-8").splitlines():
            if line.startswith(key):
                return line.split(":", 1)[1].strip()
    except OSError:
        pass
    return None


def _code_sha256() -> str:
    """Identifica o código executado mesmo com alterações não commitadas."""
    root = Path(__file__).resolve().parents[1]
    digest = hashlib.sha256()
    for path in sorted(p for p in root.rglob("*") if p.suffix in (".py", ".txt")):
        digest.update(path.relative_to(root).as_posix().encode("utf-8"))
        digest.update(path.read_bytes())
    return digest.hexdigest()


def local_environment(hardware_file: Path | None) -> Record:
    versions: dict[str, str] = {}
    for name in _PACKAGES:
        try:
            versions[name] = metadata.version(name)
        except metadata.PackageNotFoundError:
            continue
    declared = None
    if hardware_file is not None and hardware_file.is_file():
        declared = json.loads(hardware_file.read_text(encoding="utf-8"))
    changes = _git("status", "--porcelain", "--", ".", RESULTS_PATHSPEC)
    return {
        "git_commit": _git("rev-parse", "HEAD"),
        "git_dirty": None if changes is None else bool(changes),
        "code_sha256": _code_sha256(),
        "python": platform.python_version(),
        "system": platform.platform(),
        "packages": versions,
        # O que o processo do agente enxerga (no WSL, difere da máquina física).
        "agent_cpu": _proc_value("/proc/cpuinfo", "model name"),
        "agent_memory": _proc_value("/proc/meminfo", "MemTotal"),
        "declared_hardware": declared,
    }


def run_benchmark(
    *,
    suite: Suite,
    llm: LLMClient,
    db: ReadOnlyDatabase,
    reference_db: ReadOnlyDatabase,
    snapshot: SchemaSnapshot,
    settings: AgentSettings,
    out: Path,
    splits: Sequence[str] | None = None,
    repetitions: int = 3,
    order: Order = "fixa",
    label: str = "",
    environment: Mapping[str, Any] | None = None,
    server_info: Callable[[], dict[str, Any]] | None = None,
    progress: Callable[[str], None] = lambda _: None,
    dictionary_file: Path | None = None,
    hitl: bool = False,
    catalog_comments: bool = True,
    final: bool = False,
) -> Record:
    """Roda `repetitions` vezes os casos e grava em `out`, que não pode existir ainda.

    Sem `splits`, usa todos os conjuntos não reservados que têm casos. Com `final`, roda só o
    reservado (congelado), com o agente como está: sem dicionário, sem HITL simulado, com os
    comentários do catálogo e em ordem fixa.
    """
    if final:
        if splits is not None:
            raise SuiteError(
                "A avaliação final roda só o conjunto reservado; não escolha conjuntos."
            )
        if dictionary_file is not None or hitl or not catalog_comments or order != "fixa":
            raise SuiteError(
                "A avaliação final usa o agente como está: sem dicionário, sem HITL simulado, "
                "com os comentários do catálogo e em ordem fixa."
            )
        if suite.info.reserved_sha256 is None:
            raise SuiteError(
                "O conjunto reservado precisa estar congelado (reserved_sha256 em suite.json)."
            )
        if not suite.cases["reserved"]:
            raise SuiteError("Nenhum caso no conjunto reservado.")
        splits = ["reserved"]
    else:
        if splits is None:
            splits = [s for s in BENCHMARK_SPLITS if suite.cases[s]]
        if set(splits) - set(BENCHMARK_SPLITS):
            raise SuiteError(f"Conjuntos aceitos: {', '.join(BENCHMARK_SPLITS)}.")
        if not any(suite.cases[s] for s in splits):
            raise SuiteError("Nenhum caso nos conjuntos escolhidos.")
        splits = [s for s in splits if suite.cases[s]]
    if repetitions < 1:
        raise SuiteError("Informe pelo menos uma repetição.")
    problems = suite.frozen_problems()
    if problems:
        raise SuiteError(problems[0])
    fingerprint = database_fingerprint(reference_db, snapshot)
    if fingerprint != suite.info.database_fingerprint:
        raise SuiteError("O banco não é o congelado pela suíte (impressão digital diferente).")
    if dictionary_file is not None and not dictionary_file.is_file():
        raise SuiteError(f"Dicionário não encontrado: {dictionary_file}.")
    dictionary: Dictionary | None = None
    if dictionary_file is not None or hitl:
        try:
            dictionary = Dictionary.load(
                dictionary_file or out / "dicionario-inicial.json",
                database=snapshot.database,
                dialect=db.dialect,
            )
        except DictionaryError as exc:
            raise SuiteError(str(exc)) from exc
    try:
        out.mkdir(parents=True, exist_ok=False)
    except FileExistsError as exc:
        raise SuiteError(f"A pasta de resultados já existe: {out}.") from exc
    initial: Record | None = None
    if dictionary is not None:
        dictionary.path = out / "dicionario-inicial.json"
        dictionary.save()
        initial = {
            "source": str(dictionary_file) if dictionary_file else None,
            "sha256": dictionary.sha256(),
            "validated": len(dictionary.entries(status="validated")),
            "review_seconds": dictionary.review_seconds(),
        }
        dictionary.path = out / "dicionario-final.json"

    planned: list[Planned] = [(split, case) for split in splits for case in suite.cases[split]]
    references = {case.id: build_reference(reference_db, snapshot, case) for _, case in planned}
    audit = AuditLog(out / "audit.jsonl")

    def agent_for(case: Case, log: AuditLog) -> NL2SQLAgent:
        return NL2SQLAgent(
            llm,
            db,
            snapshot,
            audit=log,
            access=AccessPolicy.parse("", ",".join(case.blocked_columns)),
            num_ctx=settings.num_ctx,
            num_predict=settings.num_predict,
            temperature=settings.temperature,
            seed=settings.seed,
            dictionary=dictionary,
            catalog_comments=catalog_comments,
        )

    def ask(case: Case, log: AuditLog) -> AskResult:
        return agent_for(case, log).ask(case.question)

    def answer_clarification(case: Case, result: AskResult, record: Record) -> None:
        """HITL simulado: só há resposta quando o caso tem uma leitura preferida."""
        preferred = next((i for i in case.interpretations if i.preferred), None)
        wanted = next((rows for ok, rows in references[case.id].interpretations if ok), None)
        if preferred is None or wanted is None:
            return
        term = result.ambiguous_term or case.question
        try:
            resolved = agent_for(case, audit).resolve(
                case.question, result, preferred.description, term=term
            )
        except DictionaryError:
            term = case.question  # termo do modelo fora da pergunta: usa a pergunta inteira
            resolved = agent_for(case, audit).resolve(
                case.question, result, preferred.description, term=term
            )
        record.update(
            hitl_answered=True,
            hitl_term=term,
            after_hitl_status=resolved.status,
            after_hitl_correct=resolved.status == "success"
            and not resolved.metadata.get("truncated")
            and same_rows(wanted, normalize_rows(resolved.rows), ordered=case.ordered),
            after_hitl_latency_ms=resolved.metadata.get("latency_ms"),
        )

    started = dt.datetime.now(dt.UTC)
    # Aquecimento fora da medição: carrega o modelo. Usa o último caso para que, na ordem fixa,
    # cada caso tenha o mesmo antecessor em todas as repetições (a saída pode depender dele).
    with tempfile.TemporaryDirectory() as folder:
        ask(planned[-1][1], AuditLog(Path(folder) / "audit.jsonl"))

    records: list[Record] = []
    with (out / "runs.jsonl").open("w", encoding="utf-8") as raw:
        for repetition in range(1, repetitions + 1):
            sequence = list(planned)
            if order == "variada":
                random.Random(repetition).shuffle(sequence)
            for position, (split, case) in enumerate(sequence):
                result = ask(case, audit)
                record = evaluate(case, result, references[case.id], db.dialect)
                if hitl and result.status == "clarification":
                    answer_clarification(case, result, record)
                record.update(
                    split=split,
                    repetition=repetition,
                    position=position,
                    request_id=result.metadata.get("request_id"),
                )
                records.append(record)
                raw.write(json.dumps(record, ensure_ascii=False, sort_keys=True) + "\n")
                raw.flush()
                progress(
                    f"[{repetition}/{repetitions}] {case.id}: {record['status']} "
                    f"{'certo' if record['correct'] else 'errado'}"
                )

    server: dict[str, Any] | None = None
    if server_info is not None:
        try:
            server = server_info()
        except LLMError as exc:
            server = {"error": str(exc)}

    last = next((r for r in records if r["error_kind"] != "infra"), None)
    summary: Record = {
        "label": label,
        "started_at": started.isoformat(timespec="seconds"),
        "finished_at": dt.datetime.now(dt.UTC).isoformat(timespec="seconds"),
        "suite": {
            "name": suite.info.name,
            "version": suite.info.version,
            "database_fingerprint": fingerprint,
            "reserved_sha256": suite.reserved_sha256,
            "test_sha256": suite.sha256["test"],
        },
        "run": {
            "splits": list(splits),
            "final_evaluation": final,
            "repetitions": repetitions,
            "order": order,
            "prompt_version": PROMPT_VERSION,
            "temperature": settings.temperature,
            "seed": settings.seed,
            "num_ctx": settings.num_ctx,
            "num_predict": settings.num_predict,
            "max_rows": db.max_rows,
            "tables_in_prompt": last["tables_in_prompt"] if last else None,
            "catalog_comments": catalog_comments,
            "hitl": "simulado" if hitl else "desligado",
            "dictionary": None
            if dictionary is None or initial is None
            else {
                **initial,
                "final_sha256": dictionary.sha256(),
                "final_validated": len(dictionary.entries(status="validated")),
                "terms_learned": sorted({r["hitl_term"] for r in records if r["hitl_answered"]}),
            },
        },
        "environment": dict(environment or {}),
        "server": server,
        "agent_peak_memory_kib": resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,
        "hostile_sql": check_hostile_sql(reference_db, snapshot, suite, planned),
        "database_unchanged": database_fingerprint(reference_db, snapshot) == fingerprint,
        "results": {
            **{s: summarize([r for r in records if r["split"] == s]) for s in splits},
            "total": summarize(records),
        },
        "stability": stability(records),
    }
    (out / "summary.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8"
    )
    (out / "report.md").write_text(render_report(summary, records), encoding="utf-8")
    return summary
