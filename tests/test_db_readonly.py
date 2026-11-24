import contextlib
import importlib.util
import sqlite3
from collections.abc import Iterator
from pathlib import Path

import pytest
from sqlalchemy.engine import make_url

from sql_agent.config import Settings
from sql_agent.db import (
    DBAuthorizationError,
    DBConfigError,
    DBSyntaxError,
    DBTimeoutError,
    DBUnavailableError,
    ReadOnlyDatabase,
)
from sql_agent.db.readonly import harden_sqlite_url


@pytest.fixture
def sqlite_file(tmp_path: Path) -> Path:
    path = tmp_path / "test.db"
    conn = sqlite3.connect(path)
    conn.execute("CREATE TABLE item (id INTEGER PRIMARY KEY, name TEXT)")
    conn.executemany("INSERT INTO item (name) VALUES (?)", [(f"n{i}",) for i in range(10)])
    conn.commit()
    conn.close()
    return path


@pytest.fixture
def db(sqlite_file: Path) -> Iterator[ReadOnlyDatabase]:
    database = ReadOnlyDatabase(f"sqlite:///{sqlite_file}", timeout_s=5, max_rows=5)
    yield database
    database.dispose()


def row_count_in_file(path: Path) -> int:
    conn = sqlite3.connect(path)
    try:
        return int(conn.execute("SELECT count(*) FROM item").fetchone()[0])
    finally:
        conn.close()


def test_read_works(db: ReadOnlyDatabase) -> None:
    result = db.execute_readonly("SELECT id, name FROM item WHERE id = 1")
    assert result.columns == ("id", "name")
    assert result.rows == ((1, "n0"),)
    assert not result.truncated
    assert result.row_count == 1


@pytest.mark.parametrize(
    "sql",
    [
        "INSERT INTO item (name) VALUES ('x')",
        "UPDATE item SET name = 'x'",
        "DELETE FROM item",
        "DROP TABLE item",
        "CREATE TABLE other (id INTEGER)",
        "ALTER TABLE item ADD COLUMN extra TEXT",
    ],
)
def test_writes_are_refused_and_data_is_untouched(
    db: ReadOnlyDatabase, sqlite_file: Path, sql: str
) -> None:
    with pytest.raises(DBAuthorizationError):
        db.execute_readonly(sql)
    assert row_count_in_file(sqlite_file) == 10


def test_pragma_cannot_reenable_writes(db: ReadOnlyDatabase, sqlite_file: Path) -> None:
    """Mesmo que o SQL desligue query_only, `mode=ro` continua bloqueando a escrita."""
    with contextlib.suppress(DBAuthorizationError):
        db.execute_readonly("PRAGMA query_only = OFF")
    with pytest.raises(DBAuthorizationError):
        db.execute_readonly("DELETE FROM item")
    assert row_count_in_file(sqlite_file) == 10


def test_session_lock_is_reapplied_on_every_checkout() -> None:
    """Um SQL que desliga a trava não pode afetar as consultas seguintes."""
    with ReadOnlyDatabase("sqlite:///:memory:") as database:
        assert database.execute_readonly("PRAGMA query_only").rows == ((1,),)
        database.execute_readonly("PRAGMA query_only = OFF")
        assert database.execute_readonly("PRAGMA query_only").rows == ((1,),)
        with pytest.raises(DBAuthorizationError):
            database.execute_readonly("CREATE TABLE t (id INTEGER)")


def test_row_limit_and_truncated(db: ReadOnlyDatabase) -> None:
    result = db.execute_readonly("SELECT id FROM item ORDER BY id")
    assert result.row_count == 5
    assert result.truncated
    assert result.rows[0] == (1,)


def test_exact_limit_is_not_truncated(db: ReadOnlyDatabase) -> None:
    result = db.execute_readonly("SELECT id FROM item WHERE id <= 5")
    assert result.row_count == 5
    assert not result.truncated


def test_percent_and_colon_in_sql_are_literal(db: ReadOnlyDatabase) -> None:
    result = db.execute_readonly("SELECT '100%' AS a, ':nome' AS b")
    assert result.rows == (("100%", ":nome"),)


def test_syntax_errors(db: ReadOnlyDatabase) -> None:
    with pytest.raises(DBSyntaxError):
        db.execute_readonly("SELEC 1")
    with pytest.raises(DBSyntaxError):
        db.execute_readonly("SELECT * FROM tabela_inexistente")


def test_timeout(sqlite_file: Path) -> None:
    sql = "WITH RECURSIVE c(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM c) SELECT count(*) FROM c"
    with ReadOnlyDatabase(f"sqlite:///{sqlite_file}", timeout_s=0.3) as database:
        with pytest.raises(DBTimeoutError):
            database.execute_readonly(sql)
        # a conexão continua utilizável depois do timeout
        assert database.execute_readonly("SELECT 1").rows == ((1,),)


def test_missing_file_is_unavailable_and_not_created(tmp_path: Path) -> None:
    path = tmp_path / "nao_existe.db"
    with ReadOnlyDatabase(f"sqlite:///{path}") as database, pytest.raises(DBUnavailableError):
        database.execute_readonly("SELECT 1")
    assert not path.exists()


def test_check_connection_and_write_probe(db: ReadOnlyDatabase) -> None:
    info = db.check_connection()
    assert info.dialect == "sqlite"
    assert info.version[0].isdigit()
    assert db.verify_write_blocked().blocked


def test_in_memory_sqlite_is_read_only() -> None:
    with ReadOnlyDatabase("sqlite:///:memory:") as database:
        assert database.execute_readonly("SELECT 1").rows == ((1,),)
        with pytest.raises(DBAuthorizationError):
            database.execute_readonly("CREATE TABLE t (id INTEGER)")


def test_harden_sqlite_url_keeps_special_urls() -> None:
    assert harden_sqlite_url(make_url("sqlite:///:memory:")).database == ":memory:"
    assert harden_sqlite_url(make_url("sqlite://")).database is None


def test_invalid_url_is_config_error() -> None:
    with pytest.raises(DBConfigError, match="inválida"):
        ReadOnlyDatabase("isto não é uma url")


def test_unsupported_dialect_is_config_error() -> None:
    with pytest.raises(DBConfigError, match="não suportado"):
        ReadOnlyDatabase("oracle://user:pw@host/db")


def test_invalid_limits_are_config_errors() -> None:
    with pytest.raises(DBConfigError):
        ReadOnlyDatabase("sqlite:///:memory:", max_rows=0)


def test_from_settings_requires_url() -> None:
    settings = Settings(_env_file=None)  # type: ignore[call-arg]
    with pytest.raises(DBConfigError, match="DATABASE_URL"):
        ReadOnlyDatabase.from_settings(settings)


def test_from_settings_uses_limits(sqlite_file: Path) -> None:
    settings = Settings(  # type: ignore[call-arg]
        _env_file=None,
        database_url=f"sqlite:///{sqlite_file}",  # type: ignore[arg-type]
        db_max_rows=3,
        db_query_timeout_s=7,
    )
    with ReadOnlyDatabase.from_settings(settings) as database:
        assert database.execute_readonly("SELECT id FROM item").row_count == 3


SECRET = "s3cr3t-p4ss"
needs_psycopg = pytest.mark.skipif(
    importlib.util.find_spec("psycopg") is None, reason="extra `postgres` não instalado"
)


def test_missing_driver_is_config_error() -> None:
    with pytest.raises(DBConfigError, match="Driver") as info:
        ReadOnlyDatabase(f"mysql+mysqldb://user:{SECRET}@localhost/db")
    assert SECRET not in str(info.value)


@needs_psycopg
def test_password_is_masked() -> None:
    with ReadOnlyDatabase(f"postgresql+psycopg://user:{SECRET}@localhost:1/db") as database:
        assert SECRET not in database.masked_url
        assert "***" in database.masked_url


@needs_psycopg
def test_password_not_in_connection_error() -> None:
    url = f"postgresql+psycopg://user:{SECRET}@127.0.0.1:1/db"
    with ReadOnlyDatabase(url) as database, pytest.raises(DBUnavailableError) as info:
        database.execute_readonly("SELECT 1")
    assert SECRET not in str(info.value)
    assert SECRET not in (info.value.detail or "")
    assert SECRET not in repr(info.value)


def test_password_not_in_invalid_url_error() -> None:
    with pytest.raises(DBConfigError) as info:
        ReadOnlyDatabase(f"postgresql://user:{SECRET}@host:notaport/db")
    assert SECRET not in str(info.value)
    assert info.value.__cause__ is None and info.value.__suppress_context__


def test_password_not_in_settings_repr() -> None:
    settings = Settings(  # type: ignore[call-arg]
        _env_file=None,
        database_url=f"postgresql://user:{SECRET}@host/db",  # type: ignore[arg-type]
    )
    assert SECRET not in repr(settings)
    assert SECRET not in str(settings)
