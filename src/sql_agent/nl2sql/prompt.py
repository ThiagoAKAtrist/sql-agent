"""Prompt versionado (seção 9) e a descrição do esquema enviada ao modelo.

O modelo recebe apenas metadados, nunca linhas de dados. Tabelas bloqueadas ficam de fora;
colunas bloqueadas aparecem pelo nome, marcadas como restritas, sem o comentário do catálogo.
Uma entrada validada do dicionário substitui o comentário do catálogo do mesmo objeto, e os
termos confirmados pelo usuário vão num bloco próprio, só quando a pergunta os cita.
A versão de um prompt já usado em medições não deve ser editada: crie `vN+1.txt`.
"""

from __future__ import annotations

import hashlib
import re
from dataclasses import dataclass
from importlib import resources

from sql_agent.dictionary import DictionaryContext, Entry
from sql_agent.llm import Message
from sql_agent.schema.models import SchemaSnapshot, Table
from sql_agent.validation import AccessPolicy

PROMPT_VERSION = "v3"

_DIALECT_NAMES = {
    "mysql": "MariaDB/MySQL",
    "mariadb": "MariaDB/MySQL",
    "postgresql": "PostgreSQL",
    "sqlite": "SQLite",
}
_PLAIN_NAME = re.compile(r"[^\W\d]\w*")
_FIELD = re.compile(r"\{(dialeto|esquema|definicoes)\}")


def load_template(version: str = PROMPT_VERSION) -> str:
    path = resources.files("sql_agent.nl2sql") / "prompts" / f"{version}.txt"
    return path.read_text(encoding="utf-8")


def _name(identifier: str, dialect: str) -> str:
    if _PLAIN_NAME.fullmatch(identifier):
        return identifier
    quote = "`" if dialect in ("mysql", "mariadb") else '"'
    return f"{quote}{identifier.replace(quote, quote * 2)}{quote}"


def _comment(text: str | None) -> str:
    if not text or not text.strip():
        return ""
    flat = " ".join(text.split()).replace("'", "''")
    return f" COMMENT '{flat}'"


def _describe_table(
    table: Table,
    dialect: str,
    access: AccessPolicy,
    context: DictionaryContext,
    catalog_comments: bool,
) -> str:
    def comment(catalog: str | None, key: str, entries: dict[str, Entry]) -> str:
        entry = entries.get(key)
        if entry is not None:
            return _comment(entry.describe())
        return _comment(catalog) if catalog_comments else ""

    lines: list[str] = []
    for column in table.columns:
        line = f"{_name(column.name, dialect)} {column.type}"
        if not column.nullable:
            line += " NOT NULL"
        if access.blocks_column(table.name, column.name):
            line += " [RESTRITA]"
        else:
            key = f"{table.name}.{column.name}".lower()
            line += comment(column.comment, key, context.columns)
        lines.append(line)

    def names(columns: tuple[str, ...]) -> str:
        return ", ".join(_name(c, dialect) for c in columns)

    if table.primary_key:
        lines.append(f"PRIMARY KEY ({names(table.primary_key)})")
    for fk in table.foreign_keys:
        if access.blocks_table(fk.referred_table):
            continue
        lines.append(
            f"FOREIGN KEY ({names(fk.columns)}) REFERENCES "
            f"{_name(fk.referred_table, dialect)} ({names(fk.referred_columns)})"
        )

    kind = "VIEW" if table.kind == "view" else "TABLE"
    body = ",\n".join(f"  {line}" for line in lines)
    table_comment = comment(table.comment, table.name.lower(), context.tables)
    return f"{kind} {_name(table.name, dialect)} (\n{body}\n){table_comment}"


def _definitions(context: DictionaryContext) -> str:
    if not context.terms:
        return ""
    lines = [
        "",
        "Definições confirmadas pelo usuário para termos desta pergunta. Siga-as e não peça "
        "esclarecimento sobre esses termos:",
    ]
    for term in context.terms:
        line = f'- "{term.target}": {term.describe()}'
        if term.context:
            line += f" (ligado a: {', '.join(term.context)})"
        lines.append(line)
    return "\n".join(lines) + "\n"


def authorized_tables(snapshot: SchemaSnapshot, access: AccessPolicy) -> tuple[Table, ...]:
    return tuple(t for t in snapshot.tables if t.available and not access.blocks_table(t.name))


@dataclass(frozen=True)
class Prompt:
    version: str
    sha256: str  # do modelo de texto, para detectar edição sem troca de versão
    messages: tuple[Message, ...]
    tables: tuple[str, ...]
    dictionary_terms: tuple[str, ...] = ()
    dictionary_entries: int = 0

    @property
    def chars(self) -> int:
        return sum(len(m.content) for m in self.messages)


def build_prompt(
    question: str,
    snapshot: SchemaSnapshot,
    dialect: str,
    access: AccessPolicy,
    version: str = PROMPT_VERSION,
    *,
    context: DictionaryContext | None = None,
    catalog_comments: bool = True,
) -> Prompt:
    """`catalog_comments=False` esconde os comentários do catálogo (base sem documentação)."""
    template = load_template(version)
    context = context or DictionaryContext()
    tables = authorized_tables(snapshot, access)
    schema = "\n\n".join(
        _describe_table(t, dialect, access, context, catalog_comments) for t in tables
    )
    # Uma passada só, e não `format`: esquema e definições podem conter chaves.
    fields = {
        "dialeto": _DIALECT_NAMES.get(dialect, dialect),
        "esquema": schema,
        "definicoes": _definitions(context),
    }
    system = _FIELD.sub(lambda match: fields[match.group(1)], template)
    return Prompt(
        version=version,
        sha256=hashlib.sha256(template.encode("utf-8")).hexdigest(),
        messages=(Message("system", system), Message("user", question)),
        tables=tuple(t.name for t in tables),
        dictionary_terms=tuple(t.target for t in context.terms),
        dictionary_entries=context.size,
    )
