"""Introspecção de metadados do banco ativo (tabelas, vistas, colunas, PK, FK e comentários).

Lê somente o catálogo, nunca linhas de dados, e usa a conexão somente leitura de
`ReadOnlyDatabase`, de modo que a trava de sessão e o timeout continuam valendo.
"""

from __future__ import annotations

import warnings
from typing import Any

from sqlalchemy import Connection, inspect
from sqlalchemy import exc as sa_exc
from sqlalchemy.engine import Dialect
from sqlalchemy.engine.reflection import Inspector
from sqlalchemy.types import NullType

from sql_agent.db import (
    DBAuthenticationError,
    DBConfigError,
    DBTimeoutError,
    DBUnavailableError,
    ReadOnlyDatabase,
    classify_db_error,
)
from sql_agent.schema.models import Column, ForeignKey, SchemaSnapshot, Table, TableKind

SYSTEM_SCHEMAS = frozenset(
    {"information_schema", "mysql", "performance_schema", "sys", "pg_catalog", "pg_toast"}
)
_UNKNOWN_TYPE = "desconhecido"
# Falhas que invalidam toda a leitura: não faz sentido marcar apenas um objeto.
_FATAL = (DBTimeoutError, DBUnavailableError, DBAuthenticationError)


def is_system_schema(name: str) -> bool:
    lowered = name.lower()
    return lowered in SYSTEM_SCHEMAS or lowered.startswith(("sqlite_", "pg_temp", "pg_toast"))


def is_system_table(name: str) -> bool:
    return name.lower().startswith("sqlite_")


def _sort_key(name: str) -> tuple[str, str]:
    return (name.lower(), name)


def _text_or_none(value: Any) -> str | None:
    if value is None:
        return None
    text = str(value).strip()
    return text or None


def _type_text(type_: Any, dialect: Dialect) -> str:
    """Texto do tipo nativo; usa um fallback seguro se o SQLAlchemy não o reconhecer."""
    if isinstance(type_, NullType):
        return _UNKNOWN_TYPE
    try:
        return str(type_.compile(dialect=dialect))
    except Exception:
        return type(type_).__name__ or _UNKNOWN_TYPE


class SchemaIntrospector:
    def __init__(self, db: ReadOnlyDatabase) -> None:
        self._db = db

    def introspect(self) -> SchemaSnapshot:
        """Lê o esquema do banco ativo. Erros viram `DBError`; objetos negados, indisponíveis."""
        return self._db.run_readonly(self._read)

    def _read(self, conn: Connection) -> SchemaSnapshot:
        # O SQLAlchemy avisa (SAWarning) sobre tipos não reconhecidos; tratamos pelo fallback.
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", sa_exc.SAWarning)
            inspector = inspect(conn)
            schema = inspector.default_schema_name
            if not schema:
                raise DBConfigError("A DATABASE_URL não indica um banco de dados específico.")
            if is_system_schema(schema):
                raise DBConfigError(
                    "O banco ativo é um esquema de sistema e não será introspectado."
                )

            table_kind: TableKind = "table"
            view_kind: TableKind = "view"
            objects: list[tuple[str, TableKind]] = []
            objects.extend((n, table_kind) for n in inspector.get_table_names(schema=schema))
            objects.extend((n, view_kind) for n in inspector.get_view_names(schema=schema))
            objects.sort(key=lambda o: _sort_key(o[0]))
            tables = tuple(
                self._read_table(conn, inspector, schema, name, kind)
                for name, kind in objects
                if not is_system_table(name)
            )

        return SchemaSnapshot(dialect=self._db.dialect, database=schema, tables=tables)

    def _read_table(
        self,
        conn: Connection,
        inspector: Inspector,
        schema: str,
        name: str,
        kind: TableKind,
    ) -> Table:
        try:
            raw_columns = inspector.get_columns(name, schema=schema)
            pk = inspector.get_pk_constraint(name, schema=schema)
            raw_fks = inspector.get_foreign_keys(name, schema=schema)
            try:
                comment = _text_or_none(inspector.get_table_comment(name, schema=schema)["text"])
            except NotImplementedError:
                comment = None
        except sa_exc.SQLAlchemyError as exc:
            error = classify_db_error(exc)
            if isinstance(error, _FATAL):
                raise error from None
            # Em bancos como o PostgreSQL, um erro aborta a transação: recomeçamos limpo.
            conn.rollback()
            return Table(name=name, kind=kind, available=False, unavailable_reason=str(error))

        dialect = inspector.dialect
        columns = tuple(
            sorted(
                (
                    Column(
                        name=c["name"],
                        type=_type_text(c["type"], dialect),
                        nullable=bool(c.get("nullable", True)),
                        comment=_text_or_none(c.get("comment")),
                        default=_text_or_none(c.get("default")),
                    )
                    for c in raw_columns
                ),
                key=lambda col: _sort_key(col.name),
            )
        )
        foreign_keys = tuple(
            sorted(
                (
                    ForeignKey(
                        columns=tuple(fk["constrained_columns"]),
                        referred_table=fk["referred_table"],
                        referred_columns=tuple(c for c in fk["referred_columns"] if c),
                        name=fk.get("name"),
                        referred_schema=fk.get("referred_schema"),
                    )
                    for fk in raw_fks
                ),
                key=lambda fk: (fk.columns, fk.referred_table, fk.name or ""),
            )
        )
        return Table(
            name=name,
            kind=kind,
            comment=comment,
            columns=columns,
            primary_key=tuple(pk.get("constrained_columns") or ()),
            foreign_keys=foreign_keys,
        )
