"""Modelos imutáveis do esquema introspectado (somente metadados, nunca dados).

Todos os `to_dict` devolvem dicionários com chaves em ordem alfabética, para que a mesma
estrutura sempre gere a mesma serialização JSON (seção 9 do roteiro).
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Literal

TableKind = Literal["table", "view"]


@dataclass(frozen=True)
class Column:
    name: str
    type: str
    nullable: bool
    comment: str | None = None
    default: str | None = None

    def to_dict(self) -> dict[str, Any]:
        return {
            "comment": self.comment,
            "default": self.default,
            "name": self.name,
            "nullable": self.nullable,
            "type": self.type,
        }


@dataclass(frozen=True)
class ForeignKey:
    columns: tuple[str, ...]
    referred_table: str
    referred_columns: tuple[str, ...]
    name: str | None = None
    referred_schema: str | None = None

    def to_dict(self) -> dict[str, Any]:
        return {
            "columns": list(self.columns),
            "name": self.name,
            "referred_columns": list(self.referred_columns),
            "referred_schema": self.referred_schema,
            "referred_table": self.referred_table,
        }


@dataclass(frozen=True)
class Table:
    name: str
    kind: TableKind
    comment: str | None = None
    columns: tuple[Column, ...] = ()
    primary_key: tuple[str, ...] = ()
    foreign_keys: tuple[ForeignKey, ...] = ()
    available: bool = True
    unavailable_reason: str | None = None

    def to_dict(self) -> dict[str, Any]:
        return {
            "available": self.available,
            "columns": [c.to_dict() for c in self.columns],
            "comment": self.comment,
            "foreign_keys": [fk.to_dict() for fk in self.foreign_keys],
            "kind": self.kind,
            "name": self.name,
            "primary_key": list(self.primary_key),
            "unavailable_reason": self.unavailable_reason,
        }


@dataclass(frozen=True)
class SchemaSnapshot:
    dialect: str
    database: str
    tables: tuple[Table, ...] = ()

    def get_table(self, name: str) -> Table | None:
        """Busca uma tabela ou vista pelo nome, sem diferenciar maiúsculas de minúsculas."""
        wanted = name.lower()
        return next((t for t in self.tables if t.name.lower() == wanted), None)

    def summary(self) -> dict[str, int]:
        """Contagens gerais. `tables_without_pk` considera só tabelas (não vistas) acessíveis."""
        base_tables = [t for t in self.tables if t.kind == "table"]
        return {
            "columns": sum(len(t.columns) for t in self.tables),
            "foreign_keys": sum(len(t.foreign_keys) for t in self.tables),
            "tables": len(base_tables),
            "tables_without_pk": sum(1 for t in base_tables if t.available and not t.primary_key),
            "unavailable": sum(1 for t in self.tables if not t.available),
            "views": len(self.tables) - len(base_tables),
        }

    def to_dict(self) -> dict[str, Any]:
        return {
            "database": self.database,
            "dialect": self.dialect,
            "tables": [t.to_dict() for t in self.tables],
        }
