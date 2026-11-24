"""Testes unitários da configuração de sessão e da classificação de erros (sem servidor)."""

from typing import Any

import pytest
from sqlalchemy import exc as sa_exc

from sql_agent.db import (
    DBAuthenticationError,
    DBAuthorizationError,
    DBConfigError,
    DBError,
    DBSyntaxError,
    DBTimeoutError,
    DBUnavailableError,
    classify_db_error,
)
from sql_agent.db.readonly import session_statements, transaction_statements


def test_sqlite_session() -> None:
    assert session_statements("sqlite", 30) == ("PRAGMA query_only = ON",)


def test_postgres_session() -> None:
    assert session_statements("postgresql", 30) == (
        "SET SESSION CHARACTERISTICS AS TRANSACTION READ ONLY",
        "SET statement_timeout = 30000",
    )
    assert transaction_statements("postgresql") == ("SET TRANSACTION READ ONLY",)


def test_mysql_session_uses_milliseconds() -> None:
    assert session_statements("mysql", 30) == (
        "SET SESSION TRANSACTION READ ONLY",
        "SET SESSION max_execution_time = 30000",
    )


@pytest.mark.parametrize(
    ("dialect", "mariadb"), [("mariadb", False), ("mysql", True), ("mariadb", True)]
)
def test_mariadb_session_uses_seconds(dialect: str, mariadb: bool) -> None:
    assert session_statements(dialect, 30, mariadb=mariadb) == (
        "SET SESSION TRANSACTION READ ONLY",
        "SET SESSION max_statement_time = 30",
    )


def test_unknown_dialect() -> None:
    with pytest.raises(DBConfigError):
        session_statements("oracle", 30)


def test_sqlite_and_mysql_have_no_per_transaction_statements() -> None:
    assert transaction_statements("sqlite") == ()
    assert transaction_statements("mysql") == ()


class FakeDriverError(Exception):
    def __init__(self, message: str = "", *, sqlstate: str | None = None, code: int | None = None):
        super().__init__(*([code, message] if code is not None else [message]))
        self.sqlstate = sqlstate


def wrap(orig: Exception, cls: type[sa_exc.DBAPIError] = sa_exc.ProgrammingError) -> Exception:
    return cls("SELECT 1", {}, orig)


@pytest.mark.parametrize(
    ("orig", "expected"),
    [
        (FakeDriverError("canceling statement", sqlstate="57014"), DBTimeoutError),
        (FakeDriverError("x", code=3024), DBTimeoutError),
        (FakeDriverError("x", code=1969), DBTimeoutError),
        (FakeDriverError("interrupted"), DBTimeoutError),
        (FakeDriverError("read-only transaction", sqlstate="25006"), DBAuthorizationError),
        (FakeDriverError("permission denied", sqlstate="42501"), DBAuthorizationError),
        (
            FakeDriverError("Access denied for user 'root'@'localhost'", code=1698),
            DBAuthenticationError,
        ),
        (FakeDriverError("Access denied (using password: YES)", code=1045), DBAuthenticationError),
        (
            FakeDriverError("password authentication failed", sqlstate="28P01"),
            DBAuthenticationError,
        ),
        (FakeDriverError("Access denied for user to database", code=1044), DBAuthorizationError),
        (FakeDriverError("x", code=1792), DBAuthorizationError),
        (FakeDriverError("x", code=1142), DBAuthorizationError),
        (FakeDriverError("attempt to write a readonly database"), DBAuthorizationError),
        (FakeDriverError("syntax error", sqlstate="42601"), DBSyntaxError),
        (FakeDriverError("relation does not exist", sqlstate="42P01"), DBSyntaxError),
        (FakeDriverError("x", code=1064), DBSyntaxError),
        (FakeDriverError("no such column: z"), DBSyntaxError),
        (FakeDriverError("x", sqlstate="08006"), DBUnavailableError),
        (FakeDriverError("x", code=2003), DBUnavailableError),
        (FakeDriverError("unable to open database file"), DBUnavailableError),
        (FakeDriverError("outra coisa"), DBError),
    ],
)
def test_classification(orig: FakeDriverError, expected: type[DBError]) -> None:
    result = classify_db_error(wrap(orig))
    assert type(result) is expected


def test_operational_error_defaults_to_unavailable() -> None:
    err = classify_db_error(wrap(FakeDriverError("???"), sa_exc.OperationalError))
    assert isinstance(err, DBUnavailableError)


def test_classified_messages_are_safe() -> None:
    err = classify_db_error(wrap(FakeDriverError("password=hunter2 failed", sqlstate="08001")))
    assert "hunter2" not in str(err)


def test_db_error_is_passed_through() -> None:
    original: Any = DBTimeoutError("t")
    assert classify_db_error(original) is original
