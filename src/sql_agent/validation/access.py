"""Conjunto autorizado (seção 7 do roteiro): tabelas e colunas bloqueadas por configuração.

O snapshot define o que existe; esta política retira dele o que não pode ser consultado.
A comparação ignora maiúsculas e minúsculas, o que só pode bloquear a mais, nunca a menos.
Uma vista que exponha uma coluna bloqueada precisa ser bloqueada separadamente.
"""

from __future__ import annotations

from dataclasses import dataclass

from sql_agent.schema.models import SchemaSnapshot

ANY_TABLE = "*"


class AccessPolicyError(ValueError):
    """Lista de bloqueio mal formada ou que cita objetos inexistentes."""


def _items(text: str) -> list[str]:
    return [item.strip().lower() for item in text.split(",") if item.strip()]


@dataclass(frozen=True)
class AccessPolicy:
    blocked_tables: frozenset[str] = frozenset()
    # Pares (tabela, coluna); a tabela pode ser `*` (a coluna em qualquer tabela).
    blocked_columns: frozenset[tuple[str, str]] = frozenset()

    @classmethod
    def parse(cls, tables: str = "", columns: str = "") -> AccessPolicy:
        """Lê listas separadas por vírgula: `t1,t2` e `tabela.coluna,*.coluna`."""
        table_names = _items(tables)
        if any("." in name or name == ANY_TABLE for name in table_names):
            raise AccessPolicyError("DB_BLOCKED_TABLES aceita apenas nomes de tabela.")
        pairs: set[tuple[str, str]] = set()
        for item in _items(columns):
            table, separator, column = item.partition(".")
            if not separator or not table or not column or "." in column or column == ANY_TABLE:
                raise AccessPolicyError(
                    f"DB_BLOCKED_COLUMNS: '{item}' deve ser 'tabela.coluna' ou '*.coluna'."
                )
            pairs.add((table, column))
        return cls(frozenset(table_names), frozenset(pairs))

    def merge(self, other: AccessPolicy) -> AccessPolicy:
        """União dos dois bloqueios: combinar políticas nunca libera nada."""
        return AccessPolicy(
            self.blocked_tables | other.blocked_tables,
            self.blocked_columns | other.blocked_columns,
        )

    def blocks_table(self, table: str) -> bool:
        return table.lower() in self.blocked_tables

    def blocks_column(self, table: str, column: str) -> bool:
        name = column.lower()
        return (table.lower(), name) in self.blocked_columns or (
            ANY_TABLE,
            name,
        ) in self.blocked_columns

    def check_against(self, snapshot: SchemaSnapshot) -> None:
        """Falha fechada: um erro de digitação não pode virar um bloqueio que não bloqueia."""
        tables = {t.name.lower(): t for t in snapshot.tables}
        all_columns = {c.name.lower() for t in snapshot.tables for c in t.columns}
        unmatched = [name for name in self.blocked_tables if name not in tables]
        for table, column in self.blocked_columns:
            if table == ANY_TABLE:
                found = column in all_columns
            else:
                target = tables.get(table)
                found = target is not None and (
                    not target.available or any(c.name.lower() == column for c in target.columns)
                )
            if not found:
                unmatched.append(f"{table}.{column}")
        if unmatched:
            raise AccessPolicyError(
                "A lista de bloqueio cita objetos que não existem no banco: "
                + ", ".join(sorted(unmatched))
            )
