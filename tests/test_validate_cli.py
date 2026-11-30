import sqlite3
from pathlib import Path

import pytest
from typer.testing import CliRunner

from sql_agent.cli import app
from sql_agent.config import get_settings

runner = CliRunner()


@pytest.fixture
def db_file(tmp_path: Path) -> Path:
    path = tmp_path / "shop.db"
    conn = sqlite3.connect(path)
    conn.executescript(
        "CREATE TABLE customer (id INTEGER PRIMARY KEY, name TEXT);"
        "INSERT INTO customer (name) VALUES ('Segredo');"
    )
    conn.commit()
    conn.close()
    return path


def run(args: list[str], db_file: Path, monkeypatch: pytest.MonkeyPatch, max_rows: str = "50"):  # type: ignore[no-untyped-def]
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_file}")
    monkeypatch.setenv("DB_MAX_ROWS", max_rows)
    monkeypatch.setenv("DB_BLOCKED_TABLES", "")
    monkeypatch.setenv("DB_BLOCKED_COLUMNS", "")
    get_settings.cache_clear()
    try:
        return runner.invoke(app, args)
    finally:
        get_settings.cache_clear()


def test_validate_approved_shows_final_sql(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    result = run(["validate", "SELECT name FROM customer"], db_file, monkeypatch)
    assert result.exit_code == 0, result.output
    assert "Aprovada" in result.output
    assert "SELECT name FROM customer LIMIT 51"  # linha sentinela in result.output
    assert "Tabelas: customer" in result.output
    assert "Colunas: name" in result.output
    assert "sim" in result.output


def test_validate_rejected_exit_code_and_codes(
    db_file: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    result = run(["validate", "DROP TABLE customer"], db_file, monkeypatch)
    assert result.exit_code == 1
    assert "Rejeitada" in result.output
    assert "NOT_READ_ONLY" in result.output


@pytest.mark.parametrize(
    ("sql", "code"),
    [
        ("SELECT * FROM nada", "UNKNOWN_TABLE"),
        ("SELECT nada FROM customer", "UNKNOWN_COLUMN"),
        ("SELECT 1; SELECT 2", "MULTIPLE_STATEMENTS"),
        ("SELECT load_extension('x')", "FORBIDDEN_FUNCTION"),
    ],
)
def test_validate_rejections(
    sql: str, code: str, db_file: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    result = run(["validate", sql], db_file, monkeypatch)
    assert result.exit_code == 1
    assert code in result.output


def test_validate_never_executes_the_sql(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    run(["validate", "SELECT name FROM customer"], db_file, monkeypatch)
    run(["validate", "DELETE FROM customer"], db_file, monkeypatch)
    conn = sqlite3.connect(db_file)
    try:
        assert conn.execute("SELECT count(*) FROM customer").fetchone()[0] == 1
    finally:
        conn.close()


def test_validate_does_not_echo_data(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    result = run(["validate", "SELECT name FROM customer"], db_file, monkeypatch)
    assert "Segredo" not in result.output


def test_validate_fails_without_database(monkeypatch: pytest.MonkeyPatch, tmp_path: Path) -> None:
    monkeypatch.chdir(tmp_path)
    monkeypatch.delenv("DATABASE_URL", raising=False)
    get_settings.cache_clear()
    result = runner.invoke(app, ["validate", "SELECT 1"])
    get_settings.cache_clear()
    assert result.exit_code == 1
    assert "DATABASE_URL" in result.output
