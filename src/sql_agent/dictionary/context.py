"""O que do dicionário vai para o prompt de uma pergunta.

Só entram entradas validadas cujo alvo existe no esquema e está autorizado. Nada do que é
bloqueado aparece: tabela bloqueada, coluna restrita ou termo ligado a elas.
"""

from __future__ import annotations

from dataclasses import dataclass, field

from sql_agent.dictionary.store import Dictionary, Entry
from sql_agent.schema.models import SchemaSnapshot
from sql_agent.validation import AccessPolicy


@dataclass(frozen=True)
class DictionaryContext:
    tables: dict[str, Entry] = field(default_factory=dict)  # nome da tabela em minúsculas
    columns: dict[str, Entry] = field(default_factory=dict)  # "tabela.coluna" em minúsculas
    terms: tuple[Entry, ...] = ()

    @property
    def size(self) -> int:
        return len(self.tables) + len(self.columns) + len(self.terms)


def _allowed(reference: str, snapshot: SchemaSnapshot, access: AccessPolicy) -> bool:
    """`tabela` ou `tabela.coluna` existente e não bloqueada."""
    table_name, _, column_name = reference.strip().partition(".")
    table = snapshot.get_table(table_name)
    if table is None or not table.available or access.blocks_table(table.name):
        return False
    if not column_name:
        return True
    column = next((c for c in table.columns if c.name.lower() == column_name.lower()), None)
    return column is not None and not access.blocks_column(table.name, column.name)


def orphans(dictionary: Dictionary, snapshot: SchemaSnapshot) -> tuple[Entry, ...]:
    """Entradas de tabela ou coluna que não existem mais no esquema."""
    everything = AccessPolicy()
    return tuple(
        e
        for e in dictionary.entries()
        if e.kind != "term" and not _allowed(e.target, snapshot, everything)
    )


def build_context(
    dictionary: Dictionary, snapshot: SchemaSnapshot, access: AccessPolicy, question: str
) -> DictionaryContext:
    tables: dict[str, Entry] = {}
    columns: dict[str, Entry] = {}

    def visible(entry: Entry) -> Entry:
        kept = tuple(r for r in entry.relations if _allowed(r, snapshot, access))
        return entry if kept == entry.relations else entry.model_copy(update={"relations": kept})

    for entry in dictionary.entries(status="validated"):
        if entry.kind == "term" or not _allowed(entry.target, snapshot, access):
            continue
        if entry.kind == "table":
            tables[entry.target.lower()] = visible(entry)
        else:
            columns[entry.target.lower()] = visible(entry)
    terms = tuple(
        visible(term)
        for term in dictionary.matching_terms(question)
        if all(_allowed(ref, snapshot, access) for ref in term.context)
    )
    return DictionaryContext(tables, columns, terms)
