"""Enriquecimento semântico com o modelo local: sugere rótulo, significado, sinônimos, unidade e
códigos de tabelas e colunas a partir dos metadados (nunca de dados).

O resultado entra no dicionário como `suggested` e só vai para o prompt depois que uma pessoa
o aceita (`sql-agent dicionario revisar`). Decisões humanas nunca são sobrescritas.
"""

from __future__ import annotations

import hashlib
import re
from dataclasses import dataclass
from importlib import resources
from typing import Any

from pydantic import BaseModel, ConfigDict, ValidationError

from sql_agent.dictionary.store import Dictionary, DictionaryError, Entry
from sql_agent.llm import LLMClient, Message
from sql_agent.schema.models import SchemaSnapshot, Table
from sql_agent.validation import AccessPolicy

SUGGEST_VERSION = "s1"
_FIELD = re.compile(r"\{(dialeto|tabelas|tabela)\}")


class _Value(BaseModel):
    model_config = ConfigDict(frozen=True)
    valor: str
    significado: str


class ColumnSuggestion(BaseModel):
    model_config = ConfigDict(frozen=True)
    coluna: str
    rotulo: str
    significado: str
    sinonimos: list[str]
    unidade: str
    valores: list[_Value]


class TableSuggestion(BaseModel):
    model_config = ConfigDict(frozen=True)
    rotulo: str
    significado: str
    colunas: list[ColumnSuggestion]


_TEXT = {"type": "string"}
SUGGESTION_SCHEMA: dict[str, Any] = {
    "type": "object",
    "properties": {
        "rotulo": _TEXT,
        "significado": _TEXT,
        "colunas": {
            "type": "array",
            "items": {
                "type": "object",
                "properties": {
                    "coluna": _TEXT,
                    "rotulo": _TEXT,
                    "significado": _TEXT,
                    "sinonimos": {"type": "array", "items": _TEXT},
                    "unidade": _TEXT,
                    "valores": {
                        "type": "array",
                        "items": {
                            "type": "object",
                            "properties": {"valor": _TEXT, "significado": _TEXT},
                            "required": ["valor", "significado"],
                        },
                    },
                },
                "required": list(ColumnSuggestion.model_fields),
            },
        },
    },
    "required": list(TableSuggestion.model_fields),
}


def _describe(table: Table, access: AccessPolicy) -> str:
    """Só metadados. Colunas restritas ficam de fora: não precisam de sugestão."""
    lines = []
    for column in table.columns:
        if access.blocks_column(table.name, column.name):
            continue
        line = f"- {column.name} {column.type}"
        if column.name in table.primary_key:
            line += " (chave primária)"
        if column.comment:
            line += f" -- comentário: {' '.join(column.comment.split())}"
        lines.append(line)
    for fk in table.foreign_keys:
        if not access.blocks_table(fk.referred_table):
            lines.append(
                f"- chave estrangeira ({', '.join(fk.columns)}) -> "
                f"{fk.referred_table} ({', '.join(fk.referred_columns)})"
            )
    header = f"{table.name}"
    if table.comment:
        header += f" -- comentário: {' '.join(table.comment.split())}"
    return header + "\n" + "\n".join(lines)


def build_messages(
    snapshot: SchemaSnapshot, table: Table, access: AccessPolicy
) -> tuple[Message, ...]:
    template = (
        resources.files("sql_agent.dictionary") / "prompts" / f"{SUGGEST_VERSION}.txt"
    ).read_text(encoding="utf-8")
    others = [
        t.name for t in snapshot.tables if t.name != table.name and not access.blocks_table(t.name)
    ]
    fields = {
        "dialeto": snapshot.dialect,
        "tabelas": ", ".join(others) or "(nenhuma)",
        "tabela": _describe(table, access),
    }
    text = _FIELD.sub(lambda m: fields[m.group(1)], template)
    return (Message("user", text),)


@dataclass(frozen=True)
class SuggestionRun:
    table: str
    created: tuple[Entry, ...]
    skipped: tuple[str, ...]  # alvos com decisão humana ou sugestão já existente
    prompt_tokens: int | None
    completion_tokens: int | None
    latency_ms: int


def suggest_table(
    llm: LLMClient,
    dictionary: Dictionary,
    snapshot: SchemaSnapshot,
    table: Table,
    access: AccessPolicy,
    *,
    redo: bool = False,
) -> SuggestionRun:
    """Pede sugestões para uma tabela e grava as que cabem (não salva o arquivo)."""
    messages = build_messages(snapshot, table, access)
    response = llm.chat(messages, json_schema=SUGGESTION_SCHEMA)
    try:
        if response.finish_reason == "length":
            raise ValueError
        suggestion = TableSuggestion.model_validate_json(response.text)
    except (ValidationError, ValueError) as exc:
        raise DictionaryError(f"Sugestão mal formada para a tabela {table.name}.") from exc

    origin = {
        "suggest_version": SUGGEST_VERSION,
        "prompt_sha256": hashlib.sha256(messages[0].content.encode("utf-8")).hexdigest()[:16],
        "model": response.model,
    }
    created: list[Entry] = []
    skipped: list[str] = []

    def store(kind: Any, target: str, changes: dict[str, Any]) -> None:
        current = dictionary.get(kind, target)
        if current is not None and (current.status != "suggested" or not redo):
            skipped.append(target)
            return
        if not any(changes.values()):
            return
        created.append(
            dictionary.update(
                kind, target, source="model", status="suggested", changes=changes, origin=origin
            )
        )

    store("table", table.name, {"label": suggestion.rotulo, "meaning": suggestion.significado})
    known = {
        c.name.lower(): c.name
        for c in table.columns
        if not access.blocks_column(table.name, c.name)
    }
    seen: set[str] = set()
    for item in suggestion.colunas:
        name = known.get(item.coluna.strip().lower())
        if name is None or name in seen:  # coluna inventada ou repetida pelo modelo
            continue
        seen.add(name)
        store(
            "column",
            f"{table.name}.{name}",
            {
                "label": item.rotulo.strip(),
                "meaning": item.significado.strip(),
                "synonyms": tuple(s.strip() for s in item.sinonimos if s.strip()),
                "unit": item.unidade.strip(),
                "values": {
                    v.valor.strip(): v.significado.strip()
                    for v in item.valores
                    if v.valor.strip() and v.significado.strip()
                },
            },
        )
    return SuggestionRun(
        table.name,
        tuple(created),
        tuple(skipped),
        response.prompt_tokens,
        response.completion_tokens,
        response.latency_ms,
    )


def needs_review(table: Table, column_name: str | None = None) -> str | None:
    """Por que um objeto sem entrada validada merece atenção humana (seção 5), ou `None`."""
    if column_name is None:
        return None if table.comment else "tabela sem comentário"
    column = next(c for c in table.columns if c.name == column_name)
    kind = column.type.lower()
    code_like = (
        kind.startswith(("enum", "bit", "bool", "tinyint", "char(1)", "char(2)", "smallint"))
        or re.search(r"(^|_)(tp|st|fl|cod|tipo|status|situacao|flag|ind)($|_|[A-Z])", column.name)
        is not None
    )
    if column.comment:
        return None
    if code_like:
        return "coluna de código sem comentário"
    if len(column.name) <= 3 and column.name not in table.primary_key:
        return "nome curto ou sigla sem comentário"
    return None
