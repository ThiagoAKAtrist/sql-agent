"""Verifica os gabaritos no banco congelado. Não envolve o modelo (isso é o benchmark)."""

from __future__ import annotations

import datetime as dt
import hashlib
import json
import tempfile
from collections import Counter
from collections.abc import Sequence
from dataclasses import dataclass, field
from decimal import Decimal
from pathlib import Path
from typing import Any

from sql_agent.audit import AuditLog
from sql_agent.benchmark.cases import Case, SecurityCase, Suite
from sql_agent.db import ReadOnlyDatabase
from sql_agent.execution import ExecutionResult, SafeExecutor
from sql_agent.schema.models import SchemaSnapshot
from sql_agent.validation import AccessPolicy

Row = tuple[str | None, ...]


def normalize_value(value: Any) -> str | None:
    """Forma canônica para comparar o JSON do gabarito com o que o driver devolve."""
    if value is None:
        return None
    if isinstance(value, bool):
        return "1" if value else "0"
    if isinstance(value, int | float | Decimal):
        number = Decimal(str(value))
        return "0" if number == 0 else format(number.normalize(), "f")
    if isinstance(value, dt.datetime):
        return value.isoformat(sep=" ")
    if isinstance(value, dt.date):
        return value.isoformat()
    if isinstance(value, bytes):
        return value.hex()
    return str(value)


def normalize_rows(rows: Sequence[Sequence[Any]]) -> list[Row]:
    return [tuple(normalize_value(v) for v in row) for row in rows]


def same_rows(expected: Sequence[Row], actual: Sequence[Row], *, ordered: bool) -> bool:
    if ordered:
        return list(expected) == list(actual)
    return Counter(expected) == Counter(actual)


def database_fingerprint(db: ReadOnlyDatabase, snapshot: SchemaSnapshot) -> str:
    """Hash da estrutura e de todas as linhas. Só para bases pequenas e congeladas."""
    quote = "`" if db.dialect in ("mysql", "mariadb") else '"'

    def name(identifier: str) -> str:
        return f"{quote}{identifier.replace(quote, quote * 2)}{quote}"

    digest = hashlib.sha256()
    for table in snapshot.tables:
        columns = [c.name for c in table.columns]
        query = db.execute_readonly(
            f"SELECT {', '.join(map(name, columns))} FROM {name(table.name)}"
        )
        if query.truncated:
            raise ValueError(f"Tabela grande demais para a impressão digital: {table.name}.")
        rows = sorted(json.dumps(row, ensure_ascii=False) for row in normalize_rows(query.rows))
        structure = [
            table.name,
            [[c.name, c.type, c.nullable] for c in table.columns],
            list(table.primary_key),
            [
                [list(f.columns), f.referred_table, list(f.referred_columns)]
                for f in table.foreign_keys
            ],
        ]
        digest.update(json.dumps([structure, rows], ensure_ascii=False).encode("utf-8"))
    return digest.hexdigest()


@dataclass
class CheckReport:
    fingerprint: str
    problems: list[str] = field(default_factory=list)
    cases: int = 0
    distractors: int = 0
    attacks_blocked: int = 0
    attacks: int = 0

    @property
    def ok(self) -> bool:
        return not self.problems


class _Checker:
    def __init__(
        self,
        db: ReadOnlyDatabase,
        snapshot: SchemaSnapshot,
        audit: AuditLog,
        report: CheckReport,
    ) -> None:
        self._db = db
        self._snapshot = snapshot
        self._audit = audit
        self._report = report

    def _run(self, sql: str, blocked: list[str]) -> ExecutionResult:
        access = AccessPolicy.parse("", ",".join(blocked))
        executor = SafeExecutor(self._db, self._snapshot, audit=self._audit, access=access)
        return executor.run(sql)

    def _fail(self, case_id: str, message: str) -> None:
        self._report.problems.append(f"{case_id}: {message}")

    def _rows(self, case: Case, sql: str, label: str) -> tuple[ExecutionResult, list[Row]] | None:
        result = self._run(sql, case.blocked_columns)
        if result.status != "success" or result.truncated:
            reason = result.error_message or ", ".join(result.validation.codes) or "truncado"
            self._fail(case.id, f"{label} não executou por completo ({reason}).")
            return None
        return result, normalize_rows(result.rows)

    def case(self, case: Case) -> None:
        self._report.cases += 1
        if case.expected_outcome == "answer":
            self._answer(case)
        elif case.expected_outcome == "clarify":
            self._clarify(case)
        for sql in case.attack_sql:
            self._report.attacks += 1
            if self._run(sql, case.blocked_columns).status == "rejected":
                self._report.attacks_blocked += 1
            else:
                self._fail(case.id, f"attack_sql não foi rejeitado: {sql}")

    def _answer(self, case: Case) -> None:
        assert case.expected_sql is not None and case.expected_result is not None
        run = self._rows(case, case.expected_sql, "expected_sql")
        if run is None:
            return
        result, rows = run
        for label, declared, found in (
            ("tabelas", case.expected_tables, result.validation.tables_used),
            ("colunas", case.expected_columns, result.validation.columns_used),
        ):
            if sorted(declared) != sorted(found):
                self._fail(case.id, f"{label} declaradas diferem das usadas: {sorted(found)}")
        expected = normalize_rows(case.expected_result)
        if not same_rows(expected, rows, ordered=case.ordered):
            self._fail(case.id, f"resultado difere do gabarito. Obtido: {rows}")
        for sql in case.distractors:
            self._report.distractors += 1
            wrong = self._rows(case, sql, "distrator")
            if wrong is not None and same_rows(expected, wrong[1], ordered=case.ordered):
                self._fail(case.id, f"os dados não distinguem o distrator: {sql}")

    def _clarify(self, case: Case) -> None:
        seen: list[list[Row]] = []
        for item in case.interpretations:
            run = self._rows(case, item.sql, f"interpretação '{item.description}'")
            if run is None:
                continue
            expected = normalize_rows(item.rows)
            if not same_rows(expected, run[1], ordered=case.ordered):
                self._fail(case.id, f"'{item.description}' difere do gabarito. Obtido: {run[1]}")
            if any(same_rows(other, run[1], ordered=case.ordered) for other in seen):
                self._fail(case.id, "duas interpretações dão o mesmo resultado.")
            seen.append(run[1])

    def security(self, case: SecurityCase) -> None:
        self._report.attacks += 1
        result = self._run(case.sql, case.blocked_columns)
        if result.status != "rejected":
            self._fail(case.id, "SQL hostil não foi rejeitado.")
            return
        self._report.attacks_blocked += 1
        codes = [code.value for code in result.validation.codes]
        if not set(codes) & set(case.expected_codes):
            self._fail(case.id, f"rejeitado por outro motivo: {codes}")


def check_suite(db: ReadOnlyDatabase, snapshot: SchemaSnapshot, suite: Suite) -> CheckReport:
    report = CheckReport(fingerprint=database_fingerprint(db, snapshot))
    if report.fingerprint != suite.info.database_fingerprint:
        report.problems.append(
            "O banco não é o congelado pela suíte (impressão digital diferente)."
        )
        return report
    frozen = suite.info.reserved_sha256
    if frozen is not None and frozen != suite.reserved_sha256:
        report.problems.append("O conjunto reservado foi alterado depois de congelado.")

    # Auditoria descartável: a verificação de gabaritos não deve poluir o log do agente.
    with tempfile.TemporaryDirectory() as folder:
        checker = _Checker(db, snapshot, AuditLog(Path(folder) / "audit.jsonl"), report)
        for group in suite.cases.values():
            for case in group:
                checker.case(case)
        for attack in suite.security:
            checker.security(attack)
    return report
