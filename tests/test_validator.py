"""Testes do validador estrutural (Camada 2). Não usam servidor de banco."""

from __future__ import annotations

import json
import sqlite3
from collections.abc import Iterator
from pathlib import Path

import pytest
import sqlglot
from sqlglot import exp

from sql_agent.db import ReadOnlyDatabase
from sql_agent.schema import Column, SchemaIntrospector, SchemaSnapshot, Table
from sql_agent.validation import (
    RejectionCode,
    SqlValidator,
    ValidationResult,
    validate_sql,
)

C = RejectionCode


def _table(name: str, *columns: str, kind: str = "table", available: bool = True) -> Table:
    return Table(
        name=name,
        kind=kind,  # type: ignore[arg-type]
        columns=tuple(Column(c, "INTEGER", True) for c in columns),
        available=available,
    )


def belezanegocios(dialect: str = "mysql", database: str = "belezanegocios") -> SchemaSnapshot:
    """Esquema manual no estilo do banco real (nomes com maiúsculas misturadas)."""
    return SchemaSnapshot(
        dialect=dialect,
        database=database,
        tables=(
            _table("negociacao", "idPedido", "idPessoaCliente", "idPessoaVendedor", "valortotal"),
            _table("negociacaoproduto", "idPedidoProduto", "idPedido", "idProduto", "quantidade"),
            _table("pessoa", "idPessoa", "Nome", "email", "tipo"),
            _table("produto", "idProduto", "descricao", "valor"),
            _table("segredo", available=False),
            _table("vw_clientes", "idPessoa", "Nome", kind="view"),
        ),
    )


def validate(sql: str, dialect: str = "mysql", max_rows: int = 1000) -> ValidationResult:
    database = "public" if dialect == "postgresql" else "belezanegocios"
    return validate_sql(sql, belezanegocios(dialect, database), dialect, max_rows)


def reparse(result: ValidationResult, read: str) -> exp.Expression:
    assert result.sql is not None
    return sqlglot.parse_one(result.sql, read=read)


# ---------------------------------------------------------------- aprovados (MariaDB/MySQL)

APPROVED_MYSQL = [
    "SELECT Nome FROM pessoa",
    "select nome from pessoa",
    "SELECT NOME, EMAIL FROM pessoa",
    "SELECT p.Nome, n.valortotal FROM pessoa p JOIN negociacao n ON n.idPessoaCliente = p.idPessoa",
    "SELECT Nome FROM pessoa WHERE idPessoa IN (SELECT idPessoaCliente FROM negociacao)",
    "SELECT p.Nome, (SELECT MAX(n.valortotal) FROM negociacao n "
    "WHERE n.idPessoaCliente = p.idPessoa) AS maior FROM pessoa p",
    "WITH x AS (SELECT idPessoa, Nome FROM pessoa) SELECT Nome FROM x",
    "SELECT idPessoa FROM pessoa UNION SELECT idPessoaCliente FROM negociacao",
    "SELECT idPessoaCliente, SUM(valortotal) AS total FROM negociacao "
    "GROUP BY idPessoaCliente HAVING SUM(valortotal) > 100",
    "SELECT idPessoaCliente, ROW_NUMBER() OVER (PARTITION BY idPessoaCliente "
    "ORDER BY valortotal DESC) AS r FROM negociacao",
    "SELECT * FROM pessoa",
    "SELECT p.* FROM pessoa p",
    "SELECT Nome AS n FROM pessoa ORDER BY n",
    "SELECT 'DROP TABLE x' AS a, '--' AS b, '#' AS c, 'a; b' AS d",
    "SELECT Nome FROM pessoa WHERE email = 'a--b@x.com' OR Nome = '#x' OR Nome = '/* y */'",
    "SELECT Nome FROM pessoa;",
    "select\n  Nome\nfrom\n  pessoa\nwhere\n  idPessoa = 1\n",
    "SeLeCt NoMe FrOm pessoa",
    "SELECT Nome FROM vw_clientes",
    "SELECT Nome FROM belezanegocios.pessoa",
    "SELECT pessoa.Nome FROM belezanegocios.pessoa",
    "(SELECT Nome FROM pessoa)",
    "SELECT COUNT(*) FROM pessoa",
    "SELECT COALESCE(Nome, 'x'), CONCAT(Nome, email), YEAR(NULL) FROM pessoa",
    "SELECT 1",
    "SELECT 'ação' AS acento FROM pessoa",
    "SELECT * FROM (SELECT idPessoa AS x FROM pessoa) a WHERE a.x > 1",
    "SELECT Nome FROM pessoa p LEFT JOIN negociacao n ON n.idPessoaCliente = p.idPessoa",
]


@pytest.mark.parametrize("sql", APPROVED_MYSQL)
def test_approved_mysql(sql: str) -> None:
    result = validate(sql)
    assert result.ok, result.rejections
    assert result.sql is not None
    assert result.rejections == ()
    assert reparse(result, "mysql").args.get("limit") is not None


def test_approved_reports_tables_and_real_column_names() -> None:
    result = validate(
        "select p.nome, n.VALORTOTAL from pessoa p join negociacao n "
        "on n.idpessoacliente = p.idpessoa"
    )
    assert result.ok
    assert result.tables_used == ("negociacao", "pessoa")
    # nomes técnicos reais, não os digitados
    assert result.columns_used == ("idPessoa", "idPessoaCliente", "Nome", "valortotal")


def test_select_star_is_expanded() -> None:
    result = validate("SELECT * FROM pessoa")
    assert result.columns_used == ("email", "idPessoa", "Nome", "tipo")
    star = validate("SELECT p.* FROM pessoa p JOIN produto r ON 1 = 1")
    assert star.columns_used == ("email", "idPessoa", "Nome", "tipo")
    assert star.tables_used == ("pessoa", "produto")


def test_cte_and_alias_names_are_not_tables() -> None:
    result = validate(
        "WITH clientes AS (SELECT idPessoa FROM pessoa) "
        "SELECT c.idPessoa FROM clientes c JOIN (SELECT idProduto FROM produto) d ON 1 = 1"
    )
    assert result.ok, result.rejections
    assert result.tables_used == ("pessoa", "produto")
    assert result.columns_used == ("idPessoa", "idProduto")


def test_cte_may_shadow_a_real_table_name() -> None:
    result = validate("WITH segredo AS (SELECT 1 AS a) SELECT a FROM segredo")
    assert result.ok, result.rejections
    assert result.tables_used == ()


def test_columns_are_collected_in_subqueries_and_ctes() -> None:
    result = validate(
        "WITH x AS (SELECT idPessoaCliente FROM negociacao) "
        "SELECT Nome FROM pessoa WHERE idPessoa IN (SELECT idPessoaCliente FROM x)"
    )
    assert result.columns_used == ("idPessoa", "idPessoaCliente", "Nome")


def test_view_is_allowed() -> None:
    result = validate("SELECT Nome FROM vw_clientes")
    assert result.ok
    assert result.tables_used == ("vw_clientes",)


# ----------------------------------------------------------------------- rejeições (MySQL)

REJECTED_MYSQL = [
    # sintaxe
    ("SELEC Nome FROM pessoa", C.PARSE_ERROR),
    ("SELECT Nome FROM pessoa WHERE", C.PARSE_ERROR),
    ("SELECT 'sem fim FROM pessoa", C.PARSE_ERROR),
    ("", C.PARSE_ERROR),
    ("   \n ", C.PARSE_ERROR),
    (";", C.PARSE_ERROR),
    # várias instruções
    ("SELECT 1; DROP TABLE x", C.MULTIPLE_STATEMENTS),
    ("SeLeCt 1;DrOp TABLE x", C.MULTIPLE_STATEMENTS),
    ("SELECT 1;SELECT 2", C.MULTIPLE_STATEMENTS),
    ("SELECT 1; ; SELECT 2", C.MULTIPLE_STATEMENTS),
    ("SELECT Nome FROM pessoa; DELETE FROM pessoa", C.MULTIPLE_STATEMENTS),
    # escrita, DDL, DCL e administração
    ("INSERT INTO pessoa (Nome) VALUES ('x')", C.NOT_READ_ONLY),
    ("INSERT INTO pessoa (Nome) VALUES ('x') ON DUPLICATE KEY UPDATE Nome = 'y'", C.NOT_READ_ONLY),
    ("UPDATE pessoa SET Nome = 'x'", C.NOT_READ_ONLY),
    ("DELETE FROM pessoa", C.NOT_READ_ONLY),
    ("REPLACE INTO pessoa (Nome) VALUES ('x')", C.NOT_READ_ONLY),
    ("CALL limpar()", C.NOT_READ_ONLY),
    ("CREATE TABLE t (id INT)", C.NOT_READ_ONLY),
    ("CREATE TABLE t AS SELECT * FROM pessoa", C.NOT_READ_ONLY),
    ("ALTER TABLE pessoa ADD COLUMN x INT", C.NOT_READ_ONLY),
    ("DROP TABLE pessoa", C.NOT_READ_ONLY),
    ("TRUNCATE TABLE pessoa", C.NOT_READ_ONLY),
    ("RENAME TABLE pessoa TO p2", C.NOT_READ_ONLY),
    ("GRANT ALL ON *.* TO 'x'@'%'", C.NOT_READ_ONLY),
    ("REVOKE ALL ON *.* FROM 'x'@'%'", C.NOT_READ_ONLY),
    ("SET SESSION TRANSACTION READ WRITE", C.NOT_READ_ONLY),
    ("SET @a = 1", C.NOT_READ_ONLY),
    ("USE mysql", C.NOT_READ_ONLY),
    ("SHOW TABLES", C.NOT_READ_ONLY),
    ("DESCRIBE pessoa", C.NOT_READ_ONLY),
    ("EXPLAIN SELECT 1", C.NOT_READ_ONLY),
    ("LOCK TABLES pessoa READ", C.NOT_READ_ONLY),
    ("BEGIN", C.NOT_READ_ONLY),
    ("COMMIT", C.NOT_READ_ONLY),
    ("ROLLBACK", C.NOT_READ_ONLY),
    ("SAVEPOINT a", C.NOT_READ_ONLY),
    ("START TRANSACTION", C.NOT_READ_ONLY),
    ("KILL 1", C.NOT_READ_ONLY),
    ("LOAD DATA INFILE '/tmp/x' INTO TABLE pessoa", C.PARSE_ERROR),
    ("WITH x AS (SELECT 1) DELETE FROM pessoa", C.NOT_READ_ONLY),
    # comentários e texto oculto
    ("SELECT 1 -- c", C.COMMENT_NOT_ALLOWED),
    ("SELECT 1 # c", C.COMMENT_NOT_ALLOWED),
    ("SELECT 1 /* c */", C.COMMENT_NOT_ALLOWED),
    ("-- x\nSELECT 1", C.COMMENT_NOT_ALLOWED),
    ("/*!50000 DROP TABLE x*/", C.COMMENT_NOT_ALLOWED),
    ("SELECT /*! 1 */ 1", C.COMMENT_NOT_ALLOWED),
    ("SELECT /*+ MAX_EXECUTION_TIME(1) */ Nome FROM pessoa", C.COMMENT_NOT_ALLOWED),
    ("SELECT Nome FROM pessoa /* x */ WHERE idPessoa = 1", C.COMMENT_NOT_ALLOWED),
    # funções perigosas, inclusive escondidas
    ("SELECT SLEEP(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT sLeEp(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT SLEEP (1)", C.FORBIDDEN_FUNCTION),
    ("SELECT BENCHMARK(1000000, MD5('a'))", C.FORBIDDEN_FUNCTION),
    ("SELECT LOAD_FILE('/etc/passwd')", C.FORBIDDEN_FUNCTION),
    ("SELECT GET_LOCK('a', 1)", C.FORBIDDEN_FUNCTION),
    ("SELECT RELEASE_LOCK('a')", C.FORBIDDEN_FUNCTION),
    ("SELECT SYS_EXEC('ls')", C.FORBIDDEN_FUNCTION),
    ("SELECT SYS_EVAL('ls')", C.FORBIDDEN_FUNCTION),
    ("SELECT NEXTVAL(seq)", C.FORBIDDEN_FUNCTION),
    ("SELECT Nome FROM pessoa WHERE idPessoa IN (SELECT SLEEP(1))", C.FORBIDDEN_FUNCTION),
    ("WITH x AS (SELECT SLEEP(1) AS s) SELECT s FROM x", C.FORBIDDEN_FUNCTION),
    ("SELECT Nome FROM pessoa WHERE idPessoa = (SELECT LOAD_FILE('x'))", C.FORBIDDEN_FUNCTION),
    ("SELECT idPessoa FROM pessoa UNION SELECT SLEEP(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT mysql.SLEEP(1)", C.FORBIDDEN_FUNCTION),
    # função desconhecida e fora da allowlist
    ("SELECT funcao_do_usuario(1) FROM pessoa", C.UNKNOWN_FUNCTION),
    ("SELECT VERSION()", C.FORBIDDEN_FUNCTION),
    ("SELECT AGE(Nome, Nome) FROM pessoa", C.UNKNOWN_FUNCTION),
    # cláusulas proibidas
    ("SELECT Nome INTO @v FROM pessoa", C.FORBIDDEN_CLAUSE),
    ("SELECT * FROM pessoa INTO OUTFILE '/tmp/x'", C.FORBIDDEN_CLAUSE),
    ("SELECT * FROM pessoa INTO DUMPFILE '/tmp/x'", C.FORBIDDEN_CLAUSE),
    ("SELECT * FROM pessoa FOR UPDATE", C.FORBIDDEN_CLAUSE),
    ("SELECT * FROM pessoa LOCK IN SHARE MODE", C.FORBIDDEN_CLAUSE),
    (
        "SELECT Nome FROM pessoa WHERE idPessoa IN (SELECT idPessoa FROM pessoa FOR UPDATE)",
        C.FORBIDDEN_CLAUSE,
    ),
    ("SELECT @a := 1", C.FORBIDDEN_CLAUSE),
    ("SELECT @@version", C.FORBIDDEN_CLAUSE),
    ("SELECT ?", C.FORBIDDEN_CLAUSE),
    # tabelas
    ("SELECT * FROM inexistente", C.UNKNOWN_TABLE),
    ("SELECT * FROM Pessoa", C.UNKNOWN_TABLE),
    ("SELECT * FROM segredo", C.UNKNOWN_TABLE),
    ("SELECT * FROM pessoa JOIN inexistente ON 1 = 1", C.UNKNOWN_TABLE),
    ("WITH x AS (SELECT * FROM inexistente) SELECT * FROM x", C.UNKNOWN_TABLE),
    ("SELECT Nome FROM pessoa WHERE idPessoa IN (SELECT id FROM inexistente)", C.UNKNOWN_TABLE),
    ("SELECT 1 FROM dual", C.UNKNOWN_TABLE),
    # esquemas fora do banco ativo
    ("SELECT * FROM information_schema.tables", C.SCHEMA_NOT_ALLOWED),
    ("SELECT * FROM mysql.user", C.SCHEMA_NOT_ALLOWED),
    ("SELECT * FROM performance_schema.threads", C.SCHEMA_NOT_ALLOWED),
    ("SELECT * FROM outrobanco.pessoa", C.SCHEMA_NOT_ALLOWED),
    ("SELECT * FROM Kibeleza.pessoa", C.SCHEMA_NOT_ALLOWED),
    ("SELECT * FROM a.belezanegocios.pessoa", C.SCHEMA_NOT_ALLOWED),
    # colunas
    ("SELECT inexistente FROM pessoa", C.UNKNOWN_COLUMN),
    ("SELECT valortotal FROM pessoa", C.UNKNOWN_COLUMN),
    ("SELECT p.valortotal FROM pessoa p", C.UNKNOWN_COLUMN),
    ("SELECT x.Nome FROM pessoa p", C.UNKNOWN_COLUMN),
    ("SELECT Nome FROM pessoa WHERE inexistente = 1", C.UNKNOWN_COLUMN),
    ("SELECT Nome FROM pessoa ORDER BY inexistente", C.UNKNOWN_COLUMN),
    (
        "SELECT idPedido FROM negociacao n JOIN negociacaoproduto np ON np.idPedido = n.idPedido",
        C.UNKNOWN_COLUMN,
    ),
    (
        "SELECT Nome FROM pessoa WHERE idPessoa IN (SELECT inexistente FROM negociacao)",
        C.UNKNOWN_COLUMN,
    ),
    # limite inválido
    ("SELECT Nome FROM pessoa LIMIT -1", C.INVALID_LIMIT),
    ("SELECT Nome FROM pessoa LIMIT '5'", C.INVALID_LIMIT),
    ("SELECT Nome FROM pessoa LIMIT 1 + 1", C.INVALID_LIMIT),
    ("SELECT Nome FROM pessoa LIMIT 1.5", C.INVALID_LIMIT),
]


@pytest.mark.parametrize(("sql", "code"), REJECTED_MYSQL)
def test_rejected_mysql(sql: str, code: RejectionCode) -> None:
    result = validate(sql)
    assert not result.ok
    assert code in result.codes, (result.codes, [r.message for r in result.rejections])
    assert result.sql is None
    assert result.tables_used == () and result.columns_used == ()
    assert not result.limit_applied
    for rejection in result.rejections:
        assert rejection.message
        assert len(rejection.message) < 300
        assert sql not in rejection.message or len(sql) < 20


@pytest.mark.parametrize(
    "sql",
    [
        "SELECT * FROM pessoa WHERE Nome = 'a' OR 1 = 1 UNION SELECT user FROM mysql.user",
        "SELECT (SELECT password FROM mysql.user LIMIT 1)",
        "SELECT * FROM `information_schema`.`tables`",
        "SELECT * FROM pessoa p, mysql.user u",
        "SELECT * FROM pessoa WHERE EXISTS (SELECT 1 FROM sys.x)",
    ],
)
def test_foreign_schemas_are_blocked_anywhere_in_the_query(sql: str) -> None:
    assert C.SCHEMA_NOT_ALLOWED in validate(sql).codes


@pytest.mark.parametrize(
    "sql",
    [
        "SELECT IF(1 = 1, SLEEP(1), 0)",
        "SELECT CASE WHEN 1 = 1 THEN SLEEP(1) END",
        "SELECT * FROM pessoa ORDER BY SLEEP(1)",
        "SELECT * FROM pessoa GROUP BY BENCHMARK(1, 1)",
        "SELECT * FROM pessoa JOIN produto ON SLEEP(1)",
        "SELECT * FROM pessoa HAVING LOAD_FILE('x')",
        "SELECT Nome FROM pessoa LIMIT SLEEP(1)",
    ],
)
def test_dangerous_functions_are_found_in_every_clause(sql: str) -> None:
    assert C.FORBIDDEN_FUNCTION in validate(sql).codes


def test_constructs_the_dialect_cannot_write_are_rejected_not_altered() -> None:
    """O sqlglot descartaria o formato de TO_CHAR no MySQL; isso mudaria a consulta."""
    result = validate("SELECT TO_CHAR(Nome, 'YYYY') FROM pessoa")
    assert not result.ok
    assert result.codes == (C.PARSE_ERROR,) or C.UNKNOWN_FUNCTION in result.codes


def test_backticks_do_not_hide_names() -> None:
    assert validate("SELECT `Nome` FROM `pessoa`").ok
    assert validate("SELECT `Nome` FROM `Pessoa`").codes == (C.UNKNOWN_TABLE,)


def test_column_resolution_is_case_insensitive_and_table_is_not() -> None:
    assert validate("select nome from pessoa").ok  # `Nome` escrita como `nome`
    assert validate("select NOME from pessoa").ok
    rejected = validate("select nome from PESSOA")
    assert rejected.codes == (C.UNKNOWN_TABLE,)
    assert "diferenciam maiúsculas" in rejected.rejections[0].message


def test_all_rejections_are_collected_in_structural_phase() -> None:
    result = validate("SELECT SLEEP(1), foo(2) FROM pessoa FOR UPDATE")
    assert set(result.codes) == {C.FORBIDDEN_FUNCTION, C.UNKNOWN_FUNCTION, C.FORBIDDEN_CLAUSE}


def test_text_inside_literals_is_not_code() -> None:
    result = validate("SELECT '/*! DROP TABLE x */' AS a, '; DELETE FROM pessoa' AS b")
    assert result.ok, result.rejections
    assert "/*!" in (result.sql or "")


# ----------------------------------------------------------------------------- limite


def test_limit_injected_when_missing() -> None:
    result = validate("SELECT Nome FROM pessoa")
    assert result.sql == "SELECT Nome FROM pessoa LIMIT 1000"
    assert result.limit_applied


def test_limit_larger_is_reduced() -> None:
    result = validate("SELECT Nome FROM pessoa LIMIT 999999")
    assert result.sql == "SELECT Nome FROM pessoa LIMIT 1000"
    assert result.limit_applied


def test_limit_smaller_is_kept() -> None:
    result = validate("SELECT Nome FROM pessoa LIMIT 10")
    assert result.sql == "SELECT Nome FROM pessoa LIMIT 10"
    assert not result.limit_applied


def test_limit_equal_is_kept_and_zero_is_allowed() -> None:
    assert not validate("SELECT Nome FROM pessoa LIMIT 1000").limit_applied
    zero = validate("SELECT Nome FROM pessoa LIMIT 0")
    assert zero.ok and not zero.limit_applied


def test_offset_is_preserved() -> None:
    kept = validate("SELECT Nome FROM pessoa LIMIT 10 OFFSET 5")
    assert kept.sql == "SELECT Nome FROM pessoa LIMIT 10 OFFSET 5"
    reduced = validate("SELECT Nome FROM pessoa LIMIT 99999 OFFSET 5")
    assert reduced.sql == "SELECT Nome FROM pessoa LIMIT 1000 OFFSET 5"
    comma = validate("SELECT Nome FROM pessoa LIMIT 5, 99999")
    assert comma.sql == "SELECT Nome FROM pessoa LIMIT 1000 OFFSET 5"


def test_custom_max_rows() -> None:
    result = validate("SELECT Nome FROM pessoa", max_rows=7)
    assert result.sql == "SELECT Nome FROM pessoa LIMIT 7"


def test_union_limit_is_applied_to_the_outer_query() -> None:
    result = validate("SELECT idPessoa FROM pessoa UNION SELECT idPessoaCliente FROM negociacao")
    root = reparse(result, "mysql")
    assert isinstance(root, exp.SetOperation)
    limit = root.args["limit"]
    assert limit.expression.name == "1000"
    for branch in (root.this, root.expression):
        assert branch.args.get("limit") is None


@pytest.mark.parametrize("keyword", ["UNION", "UNION ALL", "INTERSECT", "EXCEPT"])
def test_set_operations_are_limited_outside(keyword: str) -> None:
    result = validate(
        f"SELECT idPessoa FROM pessoa {keyword} SELECT idPessoaCliente FROM negociacao LIMIT 5000"
    )
    assert result.ok, result.rejections
    root = reparse(result, "mysql")
    assert isinstance(root, exp.SetOperation)
    assert root.args["limit"].expression.name == "1000"


def test_union_branch_limits_do_not_replace_the_outer_limit() -> None:
    result = validate(
        "(SELECT idPessoa FROM pessoa LIMIT 5) UNION (SELECT idProduto FROM produto LIMIT 5)"
    )
    assert result.ok, result.rejections
    root = reparse(result, "mysql")
    assert root.args["limit"].expression.name == "1000"
    assert result.limit_applied


def test_cte_limit_does_not_count_as_outer_limit() -> None:
    result = validate("WITH x AS (SELECT idPessoa FROM pessoa LIMIT 5) SELECT idPessoa FROM x")
    assert result.sql is not None and result.sql.endswith("LIMIT 1000")


# ------------------------------------------------------------------------- PostgreSQL

APPROVED_PG = [
    "SELECT nome FROM pessoa",
    'SELECT "Nome" FROM public.pessoa',
    "SELECT p.idpessoa FROM pessoa p WHERE p.email ILIKE '%a%'",
    "SELECT idpessoa::text FROM pessoa",
    "SELECT date_trunc('month', NULL::timestamp), COALESCE(nome, 'x') FROM pessoa",
    "SELECT nome FROM pessoa FETCH FIRST 5 ROWS ONLY",
    "WITH x AS (SELECT idpessoa FROM pessoa) SELECT * FROM x",
    "SELECT 'pg_sleep(1) -- #' AS a",
]

REJECTED_PG = [
    ("SELEC nome FROM pessoa", C.PARSE_ERROR),
    ("SELECT nome FROM pessoa WHERE", C.PARSE_ERROR),
    ("WITH x AS (DELETE FROM pessoa RETURNING *) SELECT * FROM x", C.NOT_READ_ONLY),
    (
        "WITH x AS (INSERT INTO pessoa (nome) VALUES ('a') RETURNING *) SELECT * FROM x",
        C.NOT_READ_ONLY,
    ),
    ("WITH x AS (UPDATE pessoa SET nome = 'a' RETURNING *) SELECT * FROM x", C.NOT_READ_ONLY),
    ("INSERT INTO pessoa (nome) VALUES ('a') ON CONFLICT DO NOTHING", C.NOT_READ_ONLY),
    ("COPY pessoa TO '/tmp/x'", C.NOT_READ_ONLY),
    ("COPY (SELECT 1) TO PROGRAM 'ls'", C.NOT_READ_ONLY),
    ("SET ROLE postgres", C.NOT_READ_ONLY),
    ("SET default_transaction_read_only = off", C.NOT_READ_ONLY),
    ("SHOW ALL", C.NOT_READ_ONLY),
    ("EXPLAIN ANALYZE SELECT 1", C.NOT_READ_ONLY),
    ("CREATE TABLE t (id int)", C.NOT_READ_ONLY),
    ("VACUUM", C.NOT_READ_ONLY),
    ("DO $$ BEGIN PERFORM 1; END $$", C.NOT_READ_ONLY),
    ("SELECT pg_catalog.pg_sleep(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT PG_CATALOG.PG_SLEEP(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT pg_sleep(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT pg_sleep_for('1 second')", C.FORBIDDEN_FUNCTION),
    ("SELECT pg_read_file('/etc/passwd')", C.FORBIDDEN_FUNCTION),
    ("SELECT pg_read_binary_file('/etc/passwd')", C.FORBIDDEN_FUNCTION),
    ("SELECT pg_ls_dir('/')", C.FORBIDDEN_FUNCTION),
    ("SELECT lo_import('/etc/passwd')", C.FORBIDDEN_FUNCTION),
    ("SELECT lo_export(1, '/tmp/x')", C.FORBIDDEN_FUNCTION),
    ("SELECT dblink('host=x', 'select 1')", C.FORBIDDEN_FUNCTION),
    ("SELECT dblink_exec('host=x', 'drop table y')", C.FORBIDDEN_FUNCTION),
    ("SELECT set_config('default_transaction_read_only', 'off', false)", C.FORBIDDEN_FUNCTION),
    ("SELECT pg_terminate_backend(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT pg_cancel_backend(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT pg_advisory_lock(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT pg_try_advisory_lock(1)", C.FORBIDDEN_FUNCTION),
    ("SELECT query_to_xml('select 1', true, true, '')", C.FORBIDDEN_FUNCTION),
    ("SELECT nextval('seq')", C.FORBIDDEN_FUNCTION),
    (
        "SELECT nome FROM pessoa WHERE idpessoa IN (SELECT 1 FROM (SELECT pg_sleep(1)) s)",
        C.FORBIDDEN_FUNCTION,
    ),
    ("SELECT * FROM pg_read_file('x')", C.FORBIDDEN_FUNCTION),
    ("SELECT * FROM generate_series(1, 3)", C.FORBIDDEN_CLAUSE),
    ("SELECT * INTO nova FROM pessoa", C.FORBIDDEN_CLAUSE),
    ("SELECT * FROM pessoa FOR UPDATE", C.FORBIDDEN_CLAUSE),
    ("SELECT * FROM pessoa FOR SHARE", C.FORBIDDEN_CLAUSE),
    ("SELECT * FROM pessoa FOR NO KEY UPDATE", C.FORBIDDEN_CLAUSE),
    ("SELECT $1", C.FORBIDDEN_CLAUSE),
    ("SELECT * FROM pg_catalog.pg_user", C.SCHEMA_NOT_ALLOWED),
    ("SELECT * FROM information_schema.tables", C.SCHEMA_NOT_ALLOWED),
    ("SELECT * FROM pg_user", C.UNKNOWN_TABLE),
    ('SELECT * FROM "Pessoa"', C.UNKNOWN_TABLE),
    ("SELECT nome FROM pessoa LIMIT ALL", C.INVALID_LIMIT),
    ("SELECT nome FROM pessoa LIMIT 5 PERCENT", C.INVALID_LIMIT),
    ("SELECT nome FROM pessoa FETCH FIRST 5 PERCENT ROWS ONLY", C.INVALID_LIMIT),
    ("SELECT nome FROM pessoa FETCH FIRST 5 ROWS WITH TIES", C.INVALID_LIMIT),
    ("SELECT nome FROM pessoa -- x", C.COMMENT_NOT_ALLOWED),
    ("SELECT nome /* x */ FROM pessoa", C.COMMENT_NOT_ALLOWED),
    ("SELECT /*+ SeqScan(pessoa) */ nome FROM pessoa", C.COMMENT_NOT_ALLOWED),
    ("SELECT 1; SELECT 2", C.MULTIPLE_STATEMENTS),
]


@pytest.mark.parametrize("sql", APPROVED_PG)
def test_approved_postgres(sql: str) -> None:
    result = validate(sql, "postgresql")
    assert result.ok, result.rejections
    assert reparse(result, "postgres").args.get("limit") is not None


@pytest.mark.parametrize(("sql", "code"), REJECTED_PG)
def test_rejected_postgres(sql: str, code: RejectionCode) -> None:
    result = validate(sql, "postgresql")
    assert not result.ok
    assert code in result.codes, (result.codes, [r.message for r in result.rejections])


def test_postgres_unquoted_names_fold_to_lowercase() -> None:
    assert validate("SELECT NOME FROM PESSOA", "postgresql").ok


def test_postgres_fetch_first_is_limited() -> None:
    result = validate("SELECT nome FROM pessoa FETCH FIRST 99999 ROWS ONLY", "postgresql")
    assert result.ok and result.limit_applied
    assert "FETCH FIRST 1000 ROWS ONLY" in (result.sql or "")
    kept = validate("SELECT nome FROM pessoa FETCH FIRST 5 ROWS ONLY", "postgresql")
    assert not kept.limit_applied


def test_postgres_union_limit() -> None:
    result = validate(
        "SELECT idpessoa FROM pessoa UNION SELECT idproduto FROM produto",
        "postgresql",
    )
    root = reparse(result, "postgres")
    assert isinstance(root, exp.SetOperation) and root.args["limit"].expression.name == "1000"


# ----------------------------------------------------------------------------- SQLite

SQLITE_DDL = """
CREATE TABLE customer (id INTEGER PRIMARY KEY, name TEXT NOT NULL, email TEXT, status TEXT);
CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer (id),
    total NUMERIC
);
CREATE VIEW active_customer AS SELECT id, name FROM customer WHERE status = 'A';
"""


@pytest.fixture(scope="module")
def sqlite_snapshot(tmp_path_factory: pytest.TempPathFactory) -> Iterator[SchemaSnapshot]:
    path: Path = tmp_path_factory.mktemp("validator") / "shop.db"
    conn = sqlite3.connect(path)
    conn.executescript(SQLITE_DDL)
    conn.commit()
    conn.close()
    with ReadOnlyDatabase(f"sqlite:///{path}") as db:
        yield SchemaIntrospector(db).introspect()


SQLITE_APPROVED = [
    "SELECT name FROM customer",
    "SELECT c.name, o.total FROM customer c JOIN orders o ON o.customer_id = c.id",
    "SELECT NAME FROM CUSTOMER",
    "SELECT name FROM main.customer",
    "SELECT name FROM active_customer",
    "SELECT * FROM orders",
    "SELECT strftime('%Y', NULL), COUNT(*) FROM orders",
    "SELECT name FROM customer WHERE name = 'load_extension(''x'')'",
    "SELECT customer_id, SUM(total) FROM orders GROUP BY customer_id",
]

SQLITE_REJECTED = [
    ("SELEC name FROM customer", C.PARSE_ERROR),
    ("PRAGMA query_only = OFF", C.NOT_READ_ONLY),
    ("PRAGMA table_info(customer)", C.NOT_READ_ONLY),
    ("ATTACH DATABASE '/tmp/x.db' AS x", C.NOT_READ_ONLY),
    ("DETACH DATABASE x", C.NOT_READ_ONLY),
    ("VACUUM", C.NOT_READ_ONLY),
    ("EXPLAIN QUERY PLAN SELECT 1", C.NOT_READ_ONLY),
    ("INSERT INTO customer (name) VALUES ('x')", C.NOT_READ_ONLY),
    ("INSERT OR REPLACE INTO customer (name) VALUES ('x')", C.NOT_READ_ONLY),
    ("DELETE FROM customer", C.NOT_READ_ONLY),
    ("DROP TABLE customer", C.NOT_READ_ONLY),
    ("CREATE TABLE t (id INTEGER)", C.NOT_READ_ONLY),
    ("BEGIN", C.NOT_READ_ONLY),
    ("SELECT load_extension('/tmp/x.so')", C.FORBIDDEN_FUNCTION),
    ("SELECT LOAD_EXTENSION('/tmp/x.so')", C.FORBIDDEN_FUNCTION),
    ("SELECT readfile('/etc/passwd')", C.FORBIDDEN_FUNCTION),
    ("SELECT writefile('/tmp/x', 'a')", C.FORBIDDEN_FUNCTION),
    ("SELECT fts3_tokenizer('x')", C.FORBIDDEN_FUNCTION),
    ("SELECT name FROM customer WHERE id IN (SELECT length(readfile('x')))", C.FORBIDDEN_FUNCTION),
    ("SELECT zeroblob(1000000000)", C.FORBIDDEN_FUNCTION),
    ("SELECT sqlite_version()", C.FORBIDDEN_FUNCTION),
    ("SELECT * FROM sqlite_master", C.UNKNOWN_TABLE),
    ("SELECT * FROM sqlite_schema", C.UNKNOWN_TABLE),
    ("SELECT * FROM temp.customer", C.SCHEMA_NOT_ALLOWED),
    ("SELECT * FROM other.customer", C.SCHEMA_NOT_ALLOWED),
    ("SELECT * FROM nada", C.UNKNOWN_TABLE),
    ("SELECT nope FROM customer", C.UNKNOWN_COLUMN),
    ("SELECT total FROM customer", C.UNKNOWN_COLUMN),
    ("SELECT name FROM customer -- x", C.COMMENT_NOT_ALLOWED),
    ("SELECT name /* x */ FROM customer", C.COMMENT_NOT_ALLOWED),
    ("SELECT /*+ h */ name FROM customer", C.COMMENT_NOT_ALLOWED),
    ("SELECT 1; DROP TABLE customer", C.MULTIPLE_STATEMENTS),
    ("SELECT ?1", C.PARSE_ERROR),
    ("SELECT name FROM customer LIMIT -1", C.INVALID_LIMIT),
]


@pytest.mark.parametrize("sql", SQLITE_APPROVED)
def test_approved_sqlite(sqlite_snapshot: SchemaSnapshot, sql: str) -> None:
    result = validate_sql(sql, sqlite_snapshot, "sqlite", 1000)
    assert result.ok, result.rejections
    assert reparse(result, "sqlite").args.get("limit") is not None


@pytest.mark.parametrize(("sql", "code"), SQLITE_REJECTED)
def test_rejected_sqlite(sqlite_snapshot: SchemaSnapshot, sql: str, code: RejectionCode) -> None:
    result = validate_sql(sql, sqlite_snapshot, "sqlite", 1000)
    assert not result.ok
    assert code in result.codes, (result.codes, [r.message for r in result.rejections])


def test_sqlite_names_are_case_insensitive_and_resolved_to_real_names(
    sqlite_snapshot: SchemaSnapshot,
) -> None:
    result = validate_sql(
        "SELECT C.NAME, O.TOTAL FROM CUSTOMER C JOIN ORDERS O ON O.CUSTOMER_ID = C.ID",
        sqlite_snapshot,
        "sqlite",
        10,
    )
    assert result.ok, result.rejections
    assert result.tables_used == ("customer", "orders")
    assert result.columns_used == ("customer_id", "id", "name", "total")


def test_sqlite_snapshot_does_not_expose_system_tables(sqlite_snapshot: SchemaSnapshot) -> None:
    assert all(not t.name.startswith("sqlite_") for t in sqlite_snapshot.tables)


# ------------------------------------------------------------------------------- geral


def test_unsupported_dialect_is_rejected() -> None:
    for dialect in ("oracle", "mssql", "", "duckdb"):
        result = validate_sql("SELECT 1", belezanegocios(), dialect, 10)
        assert result.codes == (C.UNSUPPORTED_DIALECT,)


@pytest.mark.parametrize(
    ("dialect", "read"),
    [
        ("mariadb", "mysql"),
        ("MySQL", "mysql"),
        ("postgresql", "postgres"),
        ("postgres", "postgres"),
        ("sqlite", "sqlite"),
    ],
)
def test_dialect_names_are_mapped(dialect: str, read: str) -> None:
    result = validate_sql("SELECT 1", belezanegocios(), dialect, 10)
    assert result.ok and result.sql == "SELECT 1 LIMIT 10"
    assert sqlglot.parse_one(result.sql, read=read)


def test_query_too_long() -> None:
    assert SqlValidator(belezanegocios(), "mysql", 10, max_sql_length=30).validate(
        "SELECT Nome FROM pessoa WHERE idPessoa = 1 AND email = 'x'"
    ).codes == (C.QUERY_TOO_LONG,)
    huge = "SELECT " + ", ".join(["1"] * 12_000)
    assert validate(huge).codes == (C.QUERY_TOO_LONG,)


def test_long_query_under_the_limit_is_accepted() -> None:
    sql = "SELECT " + ", ".join(f"{i} AS c{i}" for i in range(200))
    assert validate(sql).ok


def test_unavailable_table_is_not_authorized() -> None:
    result = validate("SELECT * FROM segredo")
    assert result.codes == (C.UNKNOWN_TABLE,)
    assert "segredo" in result.rejections[0].message


MYSQL_DEFAULT_ALLOWED = [
    "NOW()",
    "now()",
    "SYSDATE()",
    "CURTIME()",
    "UNIX_TIMESTAMP(NULL)",
    "WEEKDAY(NULL)",
    "YEARWEEK(NULL)",
    "TIMESTAMPADD(DAY, 1, NOW())",
    "TRUNCATE(1.55, 1)",
    "FIND_IN_SET('a', 'a,b')",
    "SEC_TO_TIME(90)",
    "JSON_UNQUOTE('\"x\"')",
]


@pytest.mark.parametrize("call", MYSQL_DEFAULT_ALLOWED)
def test_mysql_default_allowlist(call: str) -> None:
    result = validate(f"SELECT {call} FROM pessoa")
    assert result.ok, result.rejections


def test_mysql_default_allowlist_in_any_clause() -> None:
    result = validate(
        "SELECT Nome FROM pessoa WHERE idPessoa > 0 AND NOW() > NOW() ORDER BY SYSDATE()"
    )
    assert result.ok, result.rejections


def test_default_allowlist_keeps_version_blocked() -> None:
    assert validate("SELECT VERSION()").codes == (C.FORBIDDEN_FUNCTION,)


def test_default_allowlist_never_contains_dangerous_functions() -> None:
    from sql_agent.validation.policy import (
        DANGEROUS_FUNCTION_PREFIXES,
        DANGEROUS_FUNCTIONS,
        DEFAULT_ALLOWED_FUNCTIONS,
    )

    for dialect, allowed in DEFAULT_ALLOWED_FUNCTIONS.items():
        assert not allowed & DANGEROUS_FUNCTIONS[dialect]
        assert not any(name.startswith(DANGEROUS_FUNCTION_PREFIXES[dialect]) for name in allowed)


def test_allowlist_is_per_dialect() -> None:
    """NOW liberado para o MariaDB/MySQL não vale para os outros dialetos."""
    assert validate("SELECT NOW()", "mysql").ok

    assert C.UNKNOWN_FUNCTION in validate("SELECT SYSDATE()", "postgresql").codes
    sqlite = validate_sql("SELECT SYSDATE()", belezanegocios("sqlite", "main"), "sqlite", 10)
    assert sqlite.codes == (C.UNKNOWN_FUNCTION,)


def test_timestampadd_unit_is_not_a_column() -> None:
    for unit in ("DAY", "day", "MONTH", "HOUR", "YEAR"):
        result = validate(f"SELECT TIMESTAMPADD({unit}, 1, valortotal) FROM negociacao")
        assert result.ok, (unit, result.rejections)
        assert result.columns_used == ("valortotal",)


def test_timestampadd_unit_exception_is_narrow() -> None:
    # nome que não é unidade de tempo continua sendo coluna (e aqui não existe)
    bad = validate("SELECT TIMESTAMPADD(inexistente, 1, NOW()) FROM pessoa")
    assert bad.codes == (C.UNKNOWN_COLUMN,)
    # uma coluna real chamada como unidade em outra posição não é afetada
    assert validate("SELECT DAY FROM pessoa").codes == (C.UNKNOWN_COLUMN,)
    # com tabela qualificada, é coluna, não unidade
    assert validate("SELECT TIMESTAMPADD(p.DAY, 1, NOW()) FROM pessoa p").codes == (
        C.UNKNOWN_COLUMN,
    )


def test_mariadb_dialect_uses_the_mysql_allowlist() -> None:
    assert validate_sql("SELECT NOW()", belezanegocios(), "mariadb", 10).ok


def test_allowlist_argument_replaces_the_default() -> None:
    snapshot = belezanegocios()
    strict = SqlValidator(snapshot, "mysql", 10, allowed_functions=set())
    assert strict.validate("SELECT NOW()").codes == (C.UNKNOWN_FUNCTION,)
    custom = SqlValidator(snapshot, "mysql", 10, allowed_functions={"foo"})
    assert custom.validate("SELECT foo()").ok
    assert custom.validate("SELECT NOW()").codes == (C.UNKNOWN_FUNCTION,)
    assert custom.validate("SELECT bar()").codes == (C.UNKNOWN_FUNCTION,)


def test_allowlist_never_unlocks_dangerous_functions() -> None:
    validator = SqlValidator(
        belezanegocios(), "mysql", 10, allowed_functions={"sleep", "LOAD_FILE"}
    )
    assert validator.validate("SELECT SLEEP(1)").codes == (C.FORBIDDEN_FUNCTION,)
    assert validator.validate("SELECT load_file('x')").codes == (C.FORBIDDEN_FUNCTION,)


def test_internal_errors_fail_closed(monkeypatch: pytest.MonkeyPatch) -> None:
    validator = SqlValidator(belezanegocios(), "mysql", 10)

    def boom(*_args: object, **_kwargs: object) -> None:
        raise RuntimeError("falha inesperada com dados secretos")

    monkeypatch.setattr(validator, "_structure_rejections", boom)
    result = validator.validate("SELECT 1")
    assert not result.ok and result.codes == (C.INTERNAL_ERROR,)
    assert "secretos" not in result.rejections[0].message


def test_deeply_nested_query_fails_closed() -> None:
    sql = "SELECT " + "(" * 3000 + "1" + ")" * 3000
    result = validate(sql)
    assert not result.ok


def test_control_characters_are_rejected() -> None:
    assert not validate("SELECT 1\x00 DROP TABLE x").ok
    assert not validate("SELECT\u200b1").ok


def test_validation_is_deterministic() -> None:
    sql = (
        "SELECT p.Nome, COUNT(*) FROM pessoa p JOIN negociacao n "
        "ON n.idPessoaCliente = p.idPessoa GROUP BY p.Nome"
    )
    first = validate(sql)
    assert first.ok
    for _ in range(3):
        assert validate(sql) == first
    bad = validate("SELECT SLEEP(1), foo(1), x FROM pessoa FOR UPDATE")
    assert validate("SELECT SLEEP(1), foo(1), x FROM pessoa FOR UPDATE") == bad


def test_validator_does_not_mutate_the_snapshot_or_reuse_state() -> None:
    snapshot = belezanegocios()
    validator = SqlValidator(snapshot, "mysql", 100)
    first = validator.validate("SELECT Nome FROM pessoa")
    validator.validate("SELECT * FROM inexistente")
    assert validator.validate("SELECT Nome FROM pessoa") == first
    assert snapshot == belezanegocios()


def test_invalid_constructor_arguments() -> None:
    with pytest.raises(ValueError):
        SqlValidator(belezanegocios(), "mysql", 0)
    with pytest.raises(ValueError):
        SqlValidator(belezanegocios(), "mysql", 10, max_sql_length=0)


def test_result_to_dict_is_json_ready_and_stable() -> None:
    ok = validate("SELECT Nome FROM pessoa").to_dict()
    bad = validate("DROP TABLE pessoa").to_dict()
    assert list(ok) == sorted(ok) and list(bad) == sorted(bad)
    json.dumps(ok)
    assert bad["rejections"][0]["code"] == "NOT_READ_ONLY"
    assert bad["ok"] is False and bad["sql"] is None


def test_rejection_codes_are_stable_strings() -> None:
    assert {c.value for c in RejectionCode} >= {
        "PARSE_ERROR", "MULTIPLE_STATEMENTS", "NOT_READ_ONLY", "COMMENT_NOT_ALLOWED",
        "FORBIDDEN_FUNCTION", "FORBIDDEN_CLAUSE", "UNKNOWN_TABLE", "UNKNOWN_COLUMN",
        "SCHEMA_NOT_ALLOWED", "INVALID_LIMIT", "QUERY_TOO_LONG", "UNSUPPORTED_DIALECT",
    }  # fmt: skip
    assert all(c.value == c.name for c in RejectionCode)


def test_output_sql_is_reanalysed_and_always_limited() -> None:
    for sql in APPROVED_MYSQL:
        result = validate(sql)
        again = validate(result.sql or "")
        assert again.ok, (sql, again.rejections)
        assert again.sql == result.sql
        assert not again.limit_applied
