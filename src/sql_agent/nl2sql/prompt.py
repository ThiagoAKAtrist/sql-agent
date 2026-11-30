"""Prompt versionado (seção 9) e a descrição do esquema enviada ao modelo.

O modelo recebe apenas metadados, nunca linhas de dados. Tabelas bloqueadas ficam de fora;
colunas bloqueadas aparecem pelo nome, marcadas como restritas, sem o comentário do catálogo.
A versão de um prompt já usado em medições não deve ser editada: crie `vN+1.txt`.
"""

from __future__ import annotations

import hashlib
import re
from dataclasses import dataclass
from importlib import resources

from sql_agent.llm import Message
from sql_agent.schema.models import SchemaSnapshot, Table
from sql_agent.validation import AccessPolicy

PROMPT_VERSION = "v2"

_DIALECT_NAMES = {
    "mysql": "MariaDB/MySQL",
    "mariadb": "MariaDB/MySQL",
    "postgresql": "PostgreSQL",
    "sqlite": "SQLite",
}
_PLAIN_NAME = re.compile(r"[^\W\d]\w*")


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


def _describe_table(table: Table, dialect: str, access: AccessPolicy) -> str:
    lines: list[str] = []
    for column in table.columns:
        line = f"{_name(column.name, dialect)} {column.type}"
        if not column.nullable:
            line += " NOT NULL"
        if access.blocks_column(table.name, column.name):
            line += " [RESTRITA]"
        else:
            line += _comment(column.comment)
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
    return f"{kind} {_name(table.name, dialect)} (\n{body}\n){_comment(table.comment)}"


def authorized_tables(snapshot: SchemaSnapshot, access: AccessPolicy) -> tuple[Table, ...]:
    return tuple(t for t in snapshot.tables if t.available and not access.blocks_table(t.name))


@dataclass(frozen=True)
class Prompt:
    version: str
    sha256: str  # do modelo de texto, para detectar edição sem troca de versão
    messages: tuple[Message, ...]
    tables: tuple[str, ...]

    @property
    def chars(self) -> int:
        return sum(len(m.content) for m in self.messages)


def build_prompt(
    question: str,
    snapshot: SchemaSnapshot,
    dialect: str,
    access: AccessPolicy,
    version: str = PROMPT_VERSION,
) -> Prompt:
    template = load_template(version)
    tables = authorized_tables(snapshot, access)
    schema = "\n\n".join(_describe_table(t, dialect, access) for t in tables)
    # `replace`, e não `format`: o esquema pode conter chaves.
    system = template.replace("{dialeto}", _DIALECT_NAMES.get(dialect, dialect))
    system = system.replace("{esquema}", schema)
    return Prompt(
        version=version,
        sha256=hashlib.sha256(template.encode("utf-8")).hexdigest(),
        messages=(Message("system", system), Message("user", question)),
        tables=tuple(t.name for t in tables),
    )
