import json
import sqlite3
from collections.abc import Iterator
from pathlib import Path
from typing import Any

import pytest
from sqlalchemy import event
from typer.testing import CliRunner

from sql_agent.cli import app
from sql_agent.db import DBConfigError, DBUnavailableError, ReadOnlyDatabase
from sql_agent.schema import SchemaIntrospector, SchemaSnapshot, is_system_schema

DDL = """
CREATE TABLE customer (
    id INTEGER PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    email TEXT,
    status CHAR(1) DEFAULT 'A'
);
CREATE TABLE product (
    sku TEXT NOT NULL,
    variant INTEGER NOT NULL,
    price NUMERIC(10, 2),
    PRIMARY KEY (sku, variant)
);
CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer (id),
    sku TEXT,
    variant INTEGER,
    FOREIGN KEY (sku, variant) REFERENCES product (sku, variant)
);
CREATE TABLE audit_log (message TEXT, created_at TIMESTAMP);
CREATE VIEW active_customer AS SELECT id, name FROM customer WHERE status = 'A';
"""


def make_db_file(path: Path, ddl: str = DDL) -> Path:
    conn = sqlite3.connect(path)
    conn.executescript(ddl)
    if ddl == DDL:
        conn.execute("INSERT INTO customer (name, email) VALUES ('Segredo', 'x@y.z')")
    conn.commit()
    conn.close()
    return path


@pytest.fixture
def db_file(tmp_path: Path) -> Path:
    return make_db_file(tmp_path / "shop.db")


@pytest.fixture
def db(db_file: Path) -> Iterator[ReadOnlyDatabase]:
    database = ReadOnlyDatabase(f"sqlite:///{db_file}")
    yield database
    database.dispose()


@pytest.fixture
def snapshot(db: ReadOnlyDatabase) -> SchemaSnapshot:
    return SchemaIntrospector(db).introspect()


def test_tables_and_views_are_detected(snapshot: SchemaSnapshot) -> None:
    assert snapshot.dialect == "sqlite"
    assert snapshot.database == "main"
    kinds = {t.name: t.kind for t in snapshot.tables}
    assert kinds == {
        "active_customer": "view",
        "audit_log": "table",
        "customer": "table",
        "orders": "table",
        "product": "table",
    }


def test_columns_types_and_nullability(snapshot: SchemaSnapshot) -> None:
    customer = snapshot.get_table("customer")
    assert customer is not None
    by_name = {c.name: c for c in customer.columns}
    assert by_name["name"].type == "VARCHAR(80)"
    assert not by_name["name"].nullable
    assert by_name["email"].nullable
    assert by_name["status"].default == "'A'"
    assert by_name["id"].comment is None
    assert customer.comment is None
    assert customer.primary_key == ("id",)


def test_columns_are_alphabetical(snapshot: SchemaSnapshot) -> None:
    customer = snapshot.get_table("customer")
    assert customer is not None
    assert [c.name for c in customer.columns] == ["email", "id", "name", "status"]
    assert [t.name for t in snapshot.tables] == sorted(t.name for t in snapshot.tables)


def test_composite_primary_key(snapshot: SchemaSnapshot) -> None:
    product = snapshot.get_table("product")
    assert product is not None
    assert product.primary_key == ("sku", "variant")


def test_foreign_keys(snapshot: SchemaSnapshot) -> None:
    orders = snapshot.get_table("orders")
    assert orders is not None
    fks = {fk.referred_table: fk for fk in orders.foreign_keys}
    assert fks["customer"].columns == ("customer_id",)
    assert fks["customer"].referred_columns == ("id",)
    assert fks["product"].columns == ("sku", "variant")
    assert fks["product"].referred_columns == ("sku", "variant")


def test_table_without_primary_key(snapshot: SchemaSnapshot) -> None:
    audit = snapshot.get_table("audit_log")
    assert audit is not None
    assert audit.primary_key == ()
    assert audit.foreign_keys == ()


def test_summary(snapshot: SchemaSnapshot) -> None:
    assert snapshot.summary() == {
        "columns": 4 + 3 + 4 + 2 + 2,
        "foreign_keys": 2,
        "tables": 4,
        "tables_without_pk": 1,
        "unavailable": 0,
        "views": 1,
    }


def test_get_table_is_case_insensitive(snapshot: SchemaSnapshot) -> None:
    assert snapshot.get_table("CUSTOMER") is not None
    assert snapshot.get_table("nao_existe") is None


def test_deterministic_to_dict(db: ReadOnlyDatabase) -> None:
    first = SchemaIntrospector(db).introspect().to_dict()
    second = SchemaIntrospector(db).introspect().to_dict()
    assert json.dumps(first, sort_keys=True) == json.dumps(second, sort_keys=True)
    assert first == second


def test_to_dict_keys_are_sorted_and_json_ready(snapshot: SchemaSnapshot) -> None:
    data = snapshot.to_dict()
    assert list(data) == sorted(data)
    table = data["tables"][0]
    assert list(table) == sorted(table)
    assert list(table["columns"][0]) == sorted(table["columns"][0])
    json.dumps(data)


def test_system_tables_are_ignored(tmp_path: Path) -> None:
    path = make_db_file(
        tmp_path / "seq.db", "CREATE TABLE t (id INTEGER PRIMARY KEY AUTOINCREMENT);"
    )
    with ReadOnlyDatabase(f"sqlite:///{path}") as database:
        # AUTOINCREMENT cria `sqlite_sequence`, que não deve aparecer no esquema.
        names = [t.name for t in SchemaIntrospector(database).introspect().tables]
    assert names == ["t"]


def test_system_schema_names() -> None:
    for name in ("information_schema", "MySQL", "performance_schema", "sys", "pg_catalog"):
        assert is_system_schema(name)
    assert is_system_schema("sqlite_master")
    assert not is_system_schema("belezanegocios")
    assert not is_system_schema("main")


def test_empty_database(tmp_path: Path) -> None:
    path = make_db_file(tmp_path / "empty.db", "")
    with ReadOnlyDatabase(f"sqlite:///{path}") as database:
        snapshot = SchemaIntrospector(database).introspect()
    assert snapshot.tables == ()
    assert snapshot.summary()["tables"] == 0


def test_only_catalog_is_read(db: ReadOnlyDatabase) -> None:
    """Nenhuma consulta pode tocar as tabelas de dados: só PRAGMA e sqlite_master."""
    statements: list[str] = []

    def record(_conn: Any, _cursor: Any, statement: str, *_args: Any) -> None:
        statements.append(statement)

    event.listen(db._engine, "before_cursor_execute", record)
    SchemaIntrospector(db).introspect()

    assert statements
    for statement in statements:
        upper = statement.upper()
        assert upper.startswith("PRAGMA") or "SQLITE_MASTER" in upper, statement
        assert "FROM CUSTOMER" not in upper and 'FROM "CUSTOMER"' not in upper


def test_unavailable_object_does_not_abort(
    db: ReadOnlyDatabase, monkeypatch: pytest.MonkeyPatch
) -> None:
    from sqlalchemy.engine.reflection import Inspector
    from sqlalchemy.exc import OperationalError

    original = Inspector.get_columns

    def flaky(self: Inspector, table_name: str, *args: Any, **kwargs: Any) -> Any:
        if table_name == "audit_log":
            raise OperationalError("PRAGMA", {}, Exception("not authorized"))
        return original(self, table_name, *args, **kwargs)

    monkeypatch.setattr(Inspector, "get_columns", flaky)
    snapshot = SchemaIntrospector(db).introspect()

    audit = snapshot.get_table("audit_log")
    assert audit is not None
    assert not audit.available
    assert audit.unavailable_reason
    assert audit.columns == ()
    customer = snapshot.get_table("customer")
    assert customer is not None and customer.available
    assert snapshot.summary()["unavailable"] == 1
    assert snapshot.summary()["tables_without_pk"] == 0


def test_fatal_errors_abort_with_db_error(
    db: ReadOnlyDatabase, monkeypatch: pytest.MonkeyPatch
) -> None:
    from sqlalchemy.engine.reflection import Inspector
    from sqlalchemy.exc import OperationalError

    def broken(self: Inspector, *args: Any, **kwargs: Any) -> Any:
        raise OperationalError("PRAGMA", {}, Exception("connection refused"))

    monkeypatch.setattr(Inspector, "get_columns", broken)
    with pytest.raises(DBUnavailableError):
        SchemaIntrospector(db).introspect()


def test_database_without_schema_is_config_error(
    db: ReadOnlyDatabase, monkeypatch: pytest.MonkeyPatch
) -> None:
    from sqlalchemy.engine.reflection import Inspector

    monkeypatch.setattr(Inspector, "default_schema_name", property(lambda self: None))
    with pytest.raises(DBConfigError):
        SchemaIntrospector(db).introspect()


def test_introspection_stays_read_only(db: ReadOnlyDatabase, db_file: Path) -> None:
    SchemaIntrospector(db).introspect()
    conn = sqlite3.connect(db_file)
    try:
        assert conn.execute("SELECT count(*) FROM customer").fetchone()[0] == 1
    finally:
        conn.close()


# --- CLI -------------------------------------------------------------------------------------

runner = CliRunner()


def test_cli_summary(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_file}")
    from sql_agent.config import get_settings

    get_settings.cache_clear()
    result = runner.invoke(app, ["introspect"])
    get_settings.cache_clear()

    assert result.exit_code == 0, result.output
    assert "Tabelas: 4" in result.output
    assert "vistas: 1" in result.output
    assert "tabelas sem PK: 1" in result.output
    assert "customer" in result.output
    assert "Segredo" not in result.output


def test_cli_json_and_table(db_file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    from sql_agent.config import get_settings

    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_file}")
    get_settings.cache_clear()
    full = runner.invoke(app, ["introspect", "--json"])
    one = runner.invoke(app, ["introspect", "--json", "--table", "orders"])
    missing = runner.invoke(app, ["introspect", "--table", "nada"])
    get_settings.cache_clear()

    assert full.exit_code == 0
    assert len(json.loads(full.output)["tables"]) == 5
    assert json.loads(one.output)["name"] == "orders"
    assert missing.exit_code == 1


def test_cli_fails_without_database_url(monkeypatch: pytest.MonkeyPatch, tmp_path: Path) -> None:
    from sql_agent.config import get_settings

    monkeypatch.chdir(tmp_path)
    monkeypatch.delenv("DATABASE_URL", raising=False)
    get_settings.cache_clear()
    result = runner.invoke(app, ["introspect"])
    get_settings.cache_clear()

    assert result.exit_code == 1
    assert "DATABASE_URL" in result.output
