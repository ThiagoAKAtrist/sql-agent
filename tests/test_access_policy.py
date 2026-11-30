"""Conjunto autorizado: tabelas e colunas bloqueadas, inclusive tentativas de contorno."""

from __future__ import annotations

import pytest

from sql_agent.schema import Column, SchemaSnapshot, Table
from sql_agent.validation import (
    AccessPolicy,
    AccessPolicyError,
    RejectionCode,
    ValidationResult,
    validate_sql,
)

C = RejectionCode


def _table(name: str, *columns: str) -> Table:
    return Table(name=name, kind="table", columns=tuple(Column(c, "TEXT", True) for c in columns))


def snapshot(dialect: str = "mysql") -> SchemaSnapshot:
    return SchemaSnapshot(
        dialect=dialect,
        database="public" if dialect == "postgresql" else "loja",
        tables=(
            _table("pessoa", "id", "Nome", "email"),
            _table("pedido", "id", "pessoa_id", "total"),
            _table("contato", "id", "email"),
            _table("segredo", "id", "valor"),
        ),
    )


POLICY = AccessPolicy.parse("segredo", "pessoa.email")


def check(sql: str, dialect: str = "mysql", policy: AccessPolicy = POLICY) -> ValidationResult:
    return validate_sql(sql, snapshot(dialect), dialect, 100, access=policy)


@pytest.mark.parametrize(
    "sql",
    [
        "SELECT email FROM pessoa",
        "SELECT EMAIL FROM pessoa",
        "SELECT p.email FROM pessoa p",
        "SELECT loja.pessoa.email FROM loja.pessoa",
        "SELECT * FROM pessoa",
        "SELECT p.* FROM pessoa p",
        "SELECT Nome FROM pessoa WHERE email LIKE 'a%'",
        "SELECT Nome FROM pessoa ORDER BY email",
        "SELECT COUNT(*) FROM pessoa GROUP BY email",
        "SELECT COUNT(email) FROM pessoa",
        "SELECT CONCAT(Nome, email) AS x FROM pessoa",
        "SELECT x.e FROM (SELECT email AS e FROM pessoa) x",
        "SELECT * FROM (SELECT * FROM pessoa) x",
        "WITH x AS (SELECT * FROM pessoa) SELECT Nome FROM x",
        "WITH x(a) AS (SELECT email FROM pessoa) SELECT a FROM x",
        "SELECT total FROM pedido WHERE EXISTS (SELECT 1 FROM pessoa p WHERE p.email = 'x')",
        "SELECT (SELECT MAX(email) FROM pessoa) AS m FROM pedido",
        "SELECT p.id FROM pessoa p WHERE EXISTS (SELECT 1 FROM contato c WHERE c.email = p.email)",
        "SELECT p.id FROM pessoa p JOIN contato c USING (email)",
        "SELECT p.id FROM pessoa p NATURAL JOIN contato c",
        "SELECT id FROM pessoa UNION SELECT email FROM pessoa",
        "SELECT JSON_OBJECT('a', p.*) FROM pessoa p",
        "SELECT Nome FROM pessoa p JOIN contato c ON c.email = p.email",
    ],
)
def test_blocked_column_is_rejected_everywhere(sql: str) -> None:
    result = check(sql)
    assert not result.ok, result.sql
    assert result.sql is None


@pytest.mark.parametrize(
    "sql",
    ["SELECT email FROM pessoa", "SELECT * FROM pessoa", "SELECT Nome FROM pessoa ORDER BY email"],
)
def test_blocked_column_uses_a_specific_code(sql: str) -> None:
    result = check(sql)
    assert result.codes == (C.COLUMN_NOT_AUTHORIZED,)
    assert "pessoa.email" in result.rejections[0].message


@pytest.mark.parametrize(
    "sql",
    [
        "SELECT Nome FROM pessoa",
        "SELECT id, Nome FROM pessoa ORDER BY Nome",
        "SELECT COUNT(*) FROM pessoa",
        "SELECT email FROM contato",
        "SELECT p.Nome, c.email FROM pessoa p JOIN contato c ON c.id = p.id",
        "SELECT * FROM pedido",
        "SELECT 'email' AS texto FROM pessoa",
    ],
)
def test_other_columns_remain_available(sql: str) -> None:
    result = check(sql)
    assert result.ok, result.rejections


@pytest.mark.parametrize(
    "sql",
    [
        "SELECT p FROM pessoa p",
        "SELECT to_json(p) FROM pessoa p",
        "SELECT (p).email FROM pessoa p",
        "SELECT row_to_json(pessoa) FROM pessoa",
        "SELECT p.id FROM pessoa p NATURAL JOIN contato c",
    ],
)
def test_postgres_whole_row_references_do_not_leak(sql: str) -> None:
    assert not check(sql, "postgresql").ok


def test_wildcard_blocks_the_column_in_every_table() -> None:
    policy = AccessPolicy.parse("", "*.email")
    assert not check("SELECT email FROM contato", policy=policy).ok
    assert not check("SELECT email FROM pessoa", policy=policy).ok
    assert check("SELECT Nome FROM pessoa", policy=policy).ok


@pytest.mark.parametrize(
    "sql",
    [
        "SELECT valor FROM segredo",
        "SELECT COUNT(*) FROM Segredo",
        "SELECT id FROM pedido WHERE id IN (SELECT id FROM segredo)",
        "WITH x AS (SELECT * FROM segredo) SELECT * FROM x",
    ],
)
def test_blocked_table_is_rejected(sql: str) -> None:
    result = check(sql, "sqlite")
    assert result.codes == (C.TABLE_NOT_AUTHORIZED,)


@pytest.mark.parametrize(
    ("tables", "columns"),
    [("nada", ""), ("", "pessoa.nada"), ("", "nada.email"), ("", "*.nada")],
)
def test_entry_that_matches_nothing_fails_closed(tables: str, columns: str) -> None:
    with pytest.raises(AccessPolicyError, match="não existem"):
        check("SELECT 1", policy=AccessPolicy.parse(tables, columns))


@pytest.mark.parametrize(
    ("tables", "columns"),
    [("a.b", ""), ("*", ""), ("", "email"), ("", "pessoa."), ("", "a.b.c"), ("", "pessoa.*")],
)
def test_malformed_entries_are_refused(tables: str, columns: str) -> None:
    with pytest.raises(AccessPolicyError):
        AccessPolicy.parse(tables, columns)


def test_parse_ignores_blanks_and_case() -> None:
    policy = AccessPolicy.parse(" Segredo , ", " Pessoa.EMAIL ,")
    assert policy == POLICY
    assert AccessPolicy.parse() == AccessPolicy()


@pytest.mark.parametrize(
    ("dialect", "sql"),
    [
        ("mysql", "SELECT CURRENT_USER()"),
        ("mysql", "SELECT CURRENT_USER"),
        ("mysql", "SELECT USER()"),
        ("mysql", "SELECT SESSION_USER()"),
        ("mysql", "SELECT DATABASE()"),
        ("mysql", "SELECT SCHEMA()"),
        ("mysql", "SELECT CONNECTION_ID()"),
        ("mysql", "SELECT CURRENT_ROLE()"),
        ("postgresql", "SELECT current_user"),
        ("postgresql", "SELECT current_database()"),
        ("postgresql", "SELECT current_schema"),
        ("postgresql", "SELECT current_catalog"),
        ("postgresql", "SELECT version()"),
        ("postgresql", "SELECT current_setting('x')"),
        ("sqlite", "SELECT sqlite_source_id()"),
    ],
)
def test_server_information_functions_are_forbidden(dialect: str, sql: str) -> None:
    result = check(sql, dialect)
    assert result.codes == (C.FORBIDDEN_FUNCTION,)


@pytest.mark.parametrize("dialect", ["mysql", "postgresql", "sqlite"])
@pytest.mark.parametrize(
    "sql",
    [
        "SELECT c FROM pessoa AS p(a, b, c)",
        "SELECT * FROM pessoa AS p(a, b, c)",
        "SELECT p.a FROM pessoa p(a)",
        "WITH x AS (SELECT a FROM pessoa AS p(a)) SELECT a FROM x",
    ],
)
def test_renaming_columns_in_a_table_alias_is_refused(dialect: str, sql: str) -> None:
    # Recusado mesmo sem bloqueio: o validador não saberia qual coluna está sendo lida.
    for policy in (POLICY, AccessPolicy()):
        result = check(sql, dialect, policy)
        assert result.codes == (C.FORBIDDEN_CLAUSE,)
