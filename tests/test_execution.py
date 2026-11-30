"""Caminho seguro único: validação, auditoria e execução (SQLite temporário)."""

from __future__ import annotations

import json
import sqlite3
import stat
from collections.abc import Iterator
from pathlib import Path

import pytest
from typer.testing import CliRunner, Result

from sql_agent.audit import AuditError, AuditLog
from sql_agent.cli import app
from sql_agent.config import get_settings
from sql_agent.db import ReadOnlyDatabase
from sql_agent.execution import ModelInfo, SafeExecutor
from sql_agent.schema import SchemaIntrospector
from sql_agent.validation import AccessPolicy, RejectionCode


@pytest.fixture
def db_file(tmp_path: Path) -> Path:
    path = tmp_path / "shop.db"
    conn = sqlite3.connect(path)
    conn.execute("CREATE TABLE item (id INTEGER PRIMARY KEY, name TEXT, secret TEXT)")
    conn.executemany(
        "INSERT INTO item (name, secret) VALUES (?, ?)",
        [(f"nome{i}", f"oculto{i}") for i in range(10)],
    )
    conn.commit()
    conn.close()
    return path


@pytest.fixture
def db(db_file: Path) -> Iterator[ReadOnlyDatabase]:
    database = ReadOnlyDatabase(f"sqlite:///{db_file}", timeout_s=5, max_rows=5)
    yield database
    database.dispose()


@pytest.fixture
def log_path(tmp_path: Path) -> Path:
    return tmp_path / "logs" / "audit.jsonl"


def make(db: ReadOnlyDatabase, log_path: Path, access: AccessPolicy | None = None) -> SafeExecutor:
    snapshot = SchemaIntrospector(db).introspect()
    return SafeExecutor(db, snapshot, audit=AuditLog(log_path), access=access)


def records(log_path: Path) -> list[dict[str, object]]:
    return [json.loads(line) for line in log_path.read_text(encoding="utf-8").splitlines()]


@pytest.mark.parametrize(
    ("sql", "rows", "truncated"),
    [
        ("SELECT id FROM item", 5, True),
        ("SELECT id FROM item LIMIT 100", 5, True),
        ("SELECT id FROM item LIMIT 6", 5, True),
        ("SELECT id FROM item LIMIT 5", 5, False),
        ("SELECT id FROM item LIMIT 2", 2, False),
        ("SELECT id FROM item WHERE id <= 5", 5, False),
        ("SELECT id FROM item WHERE id <= 6", 5, True),
        ("SELECT id FROM item WHERE id < 0", 0, False),
    ],
)
def test_truncated_is_reported_through_the_validator(
    db: ReadOnlyDatabase, log_path: Path, sql: str, rows: int, truncated: bool
) -> None:
    result = make(db, log_path).run(sql)
    assert result.status == "success", result
    assert result.row_count == rows
    assert result.truncated is truncated
    assert result.truncated_reason == ("rows" if truncated else None)


def test_response_size_limit(db_file: Path, log_path: Path) -> None:
    with ReadOnlyDatabase(f"sqlite:///{db_file}", max_rows=100, max_response_bytes=12) as db:
        result = make(db, log_path).run("SELECT name FROM item")
        assert (result.row_count, result.truncated_reason) == (2, "bytes")
        huge = make(db, log_path).run("SELECT 'xxxxxxxxxxxxxxxxxxxx' AS big")
        assert (huge.row_count, huge.truncated_reason) == (0, "bytes")


@pytest.mark.parametrize("sql", ["DELETE FROM item", "SELECT 1; DROP TABLE item", "SELEC 1"])
def test_rejected_sql_never_reaches_the_database(
    db: ReadOnlyDatabase, log_path: Path, sql: str, monkeypatch: pytest.MonkeyPatch
) -> None:
    executor = make(db, log_path)

    def fail(_sql: str) -> None:
        raise AssertionError("não deveria executar")

    monkeypatch.setattr(db, "execute_readonly", fail)
    result = executor.run(sql)
    assert result.status == "rejected"
    assert result.rows == ()
    assert [r["event"] for r in records(log_path)] == ["validation"]


def test_blocked_column_is_rejected_on_execution(db: ReadOnlyDatabase, log_path: Path) -> None:
    executor = make(db, log_path, AccessPolicy.parse("", "item.secret"))
    result = executor.run("SELECT * FROM item")
    assert result.status == "rejected"
    assert result.validation.codes == (RejectionCode.COLUMN_NOT_AUTHORIZED,)
    assert executor.run("SELECT name FROM item").status == "success"


def test_database_error_is_structured(db: ReadOnlyDatabase, db_file: Path, log_path: Path) -> None:
    executor = make(db, log_path)
    conn = sqlite3.connect(db_file)
    conn.execute("DROP TABLE item")  # o esquema mudou depois da introspecção
    conn.commit()
    conn.close()
    result = executor.run("SELECT name FROM item")
    assert result.status == "error"
    assert result.error_type == "DBSyntaxError"
    assert records(log_path)[-1]["status"] == "error"


def test_audit_records_sql_and_metadata_but_no_data(db: ReadOnlyDatabase, log_path: Path) -> None:
    result = make(db, log_path).run(
        "select name, secret from item", model=ModelInfo("modelo:7b", "Q4_K_M")
    )
    before, after = records(log_path)
    assert before["event"] == "validation"
    assert before["original_sql"] == "select name, secret from item"
    assert before["final_sql"] == result.validation.sql
    assert before["tables_used"] == ["item"]
    assert (before["model"], before["quantization"]) == ("modelo:7b", "Q4_K_M")
    assert after["event"] == "execution"
    assert after["row_count"] == 5
    assert before["request_id"] == after["request_id"] == result.request_id
    text = log_path.read_text(encoding="utf-8")
    assert "nome0" not in text and "oculto0" not in text
    assert stat.S_IMODE(log_path.stat().st_mode) == 0o600


def test_nothing_runs_if_the_audit_cannot_be_written(
    db: ReadOnlyDatabase, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    blocker = tmp_path / "arquivo"
    blocker.write_text("não é um diretório")
    executor = make(db, blocker / "audit.jsonl")

    def fail(_sql: str) -> None:
        raise AssertionError("não deveria executar")

    monkeypatch.setattr(db, "execute_readonly", fail)
    with pytest.raises(AuditError):
        executor.run("SELECT name FROM item")


# ---------------------------------------------------------------- CLI

runner = CliRunner()


def cli(
    args: list[str],
    db_file: Path,
    log_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    blocked_columns: str = "",
) -> Result:
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_file}")
    monkeypatch.setenv("DB_MAX_ROWS", "3")
    monkeypatch.setenv("DB_BLOCKED_TABLES", "")
    monkeypatch.setenv("DB_BLOCKED_COLUMNS", blocked_columns)
    monkeypatch.setenv("AUDIT_LOG_PATH", str(log_path))
    get_settings.cache_clear()
    try:
        return runner.invoke(app, args)
    finally:
        get_settings.cache_clear()


def test_cli_run_prints_rows_and_truncation(
    db_file: Path, log_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    result = cli(["run", "SELECT name FROM item ORDER BY id"], db_file, log_path, monkeypatch)
    assert result.exit_code == 0, result.output
    assert "nome0" in result.output and "nome3" not in result.output
    assert "cortado" in result.output
    assert log_path.exists()


def test_cli_run_json(db_file: Path, log_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    result = cli(
        ["run", "--json", "SELECT id FROM item ORDER BY id"], db_file, log_path, monkeypatch
    )
    payload = json.loads(result.output)
    assert payload["status"] == "success"
    assert payload["results"] == [[1], [2], [3]]
    assert payload["truncated"] is True


def test_cli_run_rejection_and_blocklist(
    db_file: Path, log_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    result = cli(["run", "SELECT secret FROM item"], db_file, log_path, monkeypatch, "item.secret")
    assert result.exit_code == 1
    assert "COLUMN_NOT_AUTHORIZED" in result.output
    assert "oculto" not in result.output


@pytest.mark.parametrize("command", ["run", "validate"])
def test_cli_invalid_blocklist_stops_everything(
    command: str, db_file: Path, log_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    result = cli([command, "SELECT id FROM item"], db_file, log_path, monkeypatch, "item.nada")
    assert result.exit_code == 2
    assert "Configuração inválida" in result.output
    assert not log_path.exists()
