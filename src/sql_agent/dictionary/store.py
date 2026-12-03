"""Dicionário semântico persistente de um banco (seção 4 do roteiro).

Um arquivo JSON por banco. Cada entrada descreve uma tabela, uma coluna (`tabela.coluna`) ou
um termo de negócio aprendido num esclarecimento. Alterar uma entrada guarda a versão anterior
em `history`: a última versão validada vale, e o histórico técnico não se perde.

Só entradas `validated` chegam ao prompt. Sugestões do modelo (`suggested`) esperam revisão.
"""

from __future__ import annotations

import datetime as dt
import hashlib
import json
import os
import re
import tempfile
import unicodedata
from collections.abc import Iterable, Mapping
from pathlib import Path
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field, ValidationError

Kind = Literal["table", "column", "term"]
Source = Literal["catalog", "model", "human", "clarification"]
Status = Literal["validated", "suggested", "rejected"]

FORMAT = 1
KIND_LABELS: dict[str, str] = {"table": "tabela", "column": "coluna", "term": "termo"}
STATUS_LABELS: dict[str, str] = {
    "validated": "validado",
    "suggested": "sugerido",
    "rejected": "rejeitado",
}
SOURCE_LABELS: dict[str, str] = {
    "catalog": "catálogo",
    "model": "modelo",
    "human": "humano",
    "clarification": "esclarecimento",
}
# Termos mais curtos que isto casariam com quase qualquer pergunta.
MIN_TERM_LENGTH = 3
_EDITABLE = ("label", "meaning", "synonyms", "unit", "values", "relations", "context")


class DictionaryError(Exception):
    """Dicionário ilegível, de outro banco ou com alteração inválida."""


class Entry(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)

    kind: Kind
    target: str = Field(min_length=1)
    label: str = ""
    meaning: str = ""
    synonyms: tuple[str, ...] = ()
    unit: str = ""
    # Códigos conhecidos e seu significado, por exemplo {"0": "disponível"}.
    values: dict[str, str] = Field(default_factory=dict)
    # Outras colunas (`tabela.coluna`) que guardam a mesma coisa.
    relations: tuple[str, ...] = ()
    # Tabelas ou colunas ligadas a um termo.
    context: tuple[str, ...] = ()
    source: Source
    status: Status
    updated_at: str
    # Segundos que a pessoa gastou para decidir (revisão ou esclarecimento).
    review_seconds: float | None = None
    # De onde veio: pergunta original e pedido de esclarecimento, por exemplo.
    origin: dict[str, str] = Field(default_factory=dict)
    history: tuple[dict[str, Any], ...] = ()

    @property
    def key(self) -> str:
        return entry_key(self.kind, self.target)

    def describe(self) -> str:
        """Texto curto para o prompt. O rótulo só entra sem significado, e os sinônimos ficam
        de fora (servem para achar termos na pergunta), para poupar tokens."""
        parts = [self.meaning.strip() or self.label.strip()]
        if self.values:
            parts.append(
                "Valores: " + "; ".join(f"{code} = {text}" for code, text in self.values.items())
            )
        if self.unit:
            parts.append(f"Unidade: {self.unit}")
        if self.relations:
            parts.append("Corresponde a: " + ", ".join(self.relations))
        return ". ".join(p.strip().rstrip(".") for p in parts if p.strip()) + "."


class _File(BaseModel):
    model_config = ConfigDict(extra="forbid")

    format: Literal[1]
    database: str
    dialect: str
    entries: list[Entry]


def normalize_text(text: str) -> str:
    """Minúsculas, sem acentos e com as palavras separadas por um espaço."""
    decomposed = unicodedata.normalize("NFKD", text.casefold())
    plain = "".join(c for c in decomposed if not unicodedata.combining(c))
    return " ".join(re.findall(r"\w+", plain))


def entry_key(kind: str, target: str) -> str:
    name = normalize_text(target) if kind == "term" else target.strip().lower()
    return f"{kind}:{name}"


def mentions(question: str, term: str) -> bool:
    """O termo aparece na pergunta a partir do início de uma palavra (aceita plural)."""
    wanted = normalize_text(term)
    if len(wanted) < MIN_TERM_LENGTH:
        return False
    return re.search(rf"(?<!\w){re.escape(wanted)}", normalize_text(question)) is not None


def now() -> str:
    return dt.datetime.now(dt.UTC).isoformat(timespec="seconds")


class Dictionary:
    """Dicionário de um banco, carregado em memória. `save` grava de forma atômica."""

    def __init__(self, path: Path, database: str, dialect: str) -> None:
        self.path = path
        self.database = database
        self.dialect = dialect
        self._entries: dict[str, Entry] = {}

    @classmethod
    def load(cls, path: Path, *, database: str, dialect: str) -> Dictionary:
        """Arquivo ausente vira dicionário vazio. Arquivo de outro banco é recusado."""
        dictionary = cls(path, database, dialect)
        if not path.exists():
            return dictionary
        try:
            data = _File.model_validate_json(path.read_bytes())
        except OSError as exc:
            raise DictionaryError(f"Não foi possível ler o dicionário {path}.") from exc
        except ValidationError as exc:
            first = exc.errors()[0]
            raise DictionaryError(
                f"Dicionário mal formado em {path}: {first['loc']}: {first['msg']}"
            ) from exc
        if (data.database, data.dialect) != (database, dialect):
            raise DictionaryError(
                f"O dicionário {path} é do banco {data.database!r} ({data.dialect}), "
                f"não do banco ativo {database!r} ({dialect})."
            )
        for entry in data.entries:
            if entry.key in dictionary._entries:
                raise DictionaryError(f"Entrada repetida no dicionário: {entry.target}.")
            dictionary._entries[entry.key] = entry
        return dictionary

    # ----------------------------------------------------------------- leitura

    def get(self, kind: Kind, target: str) -> Entry | None:
        return self._entries.get(entry_key(kind, target))

    def entries(
        self, *, kind: Kind | None = None, status: Status | None = None
    ) -> tuple[Entry, ...]:
        found = (
            e
            for e in self._entries.values()
            if (kind is None or e.kind == kind) and (status is None or e.status == status)
        )
        return tuple(sorted(found, key=lambda e: e.key))

    def matching_terms(self, question: str) -> tuple[Entry, ...]:
        """Termos validados citados na pergunta (pelo nome ou por um sinônimo)."""
        return tuple(
            e
            for e in self.entries(kind="term", status="validated")
            if any(mentions(question, name) for name in (e.target, *e.synonyms))
        )

    def to_json(self) -> str:
        payload = {
            "format": FORMAT,
            "database": self.database,
            "dialect": self.dialect,
            "entries": [e.model_dump(mode="json") for e in self.entries()],
        }
        return json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=True) + "\n"

    def sha256(self) -> str:
        return hashlib.sha256(self.to_json().encode("utf-8")).hexdigest()

    def review_seconds(self) -> float:
        """Tempo humano registrado, somando as versões anteriores."""
        total = 0.0
        for entry in self._entries.values():
            for version in (*entry.history, entry.model_dump()):
                seconds = version.get("review_seconds")
                if isinstance(seconds, int | float):
                    total += seconds
        return round(total, 1)

    # --------------------------------------------------------------- alteração

    def update(
        self,
        kind: Kind,
        target: str,
        *,
        source: Source,
        status: Status,
        changes: Mapping[str, Any] | None = None,
        review_seconds: float | None = None,
        origin: Mapping[str, str] | None = None,
    ) -> Entry:
        """Cria ou altera uma entrada. Campos não informados mantêm o valor anterior."""
        changes = dict(changes or {})
        unknown = set(changes) - set(_EDITABLE)
        if unknown:
            raise DictionaryError(f"Campos desconhecidos: {', '.join(sorted(unknown))}.")
        if kind == "term" and len(normalize_text(target)) < MIN_TERM_LENGTH:
            raise DictionaryError(f"Termo curto demais: {target!r}.")
        previous = self.get(kind, target)
        base: dict[str, Any] = {}
        history: tuple[dict[str, Any], ...] = ()
        if previous is not None:
            base = previous.model_dump(include=set(_EDITABLE))
            snapshot = previous.model_dump(mode="json", exclude={"history"})
            history = (*previous.history, snapshot)
            target = previous.target
        try:
            entry = Entry(
                **{**base, **changes},
                kind=kind,
                target=target.strip(),
                source=source,
                status=status,
                updated_at=now(),
                review_seconds=review_seconds,
                origin=dict(origin or {}),
                history=history,
            )
        except ValidationError as exc:
            raise DictionaryError(f"Entrada inválida: {exc.errors()[0]['msg']}") from exc
        self._entries[entry.key] = entry
        return entry

    def attach_context(self, kind: Kind, target: str, context: Iterable[str]) -> None:
        """Completa o contexto da versão atual, sem criar outra (é a mesma decisão humana)."""
        entry = self.get(kind, target)
        if entry is not None:
            merged = tuple(dict.fromkeys((*entry.context, *context)))
            self._entries[entry.key] = entry.model_copy(update={"context": merged})

    def save(self) -> None:
        """Grava num arquivo temporário e troca, para não deixar o JSON pela metade."""
        self.path.parent.mkdir(parents=True, exist_ok=True)
        descriptor, temporary = tempfile.mkstemp(
            dir=self.path.parent, prefix=f".{self.path.name}.", suffix=".tmp"
        )
        try:
            with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
                handle.write(self.to_json())
            os.replace(temporary, self.path)
        except OSError as exc:
            Path(temporary).unlink(missing_ok=True)
            raise DictionaryError(f"Não foi possível gravar o dicionário {self.path}.") from exc


def parse_values(items: Iterable[str]) -> dict[str, str]:
    """`["0=disponível", "1=em uso"]` → `{"0": "disponível", "1": "em uso"}`."""
    values: dict[str, str] = {}
    for item in items:
        for part in item.split(";"):
            if not part.strip():
                continue
            code, sep, text = part.partition("=")
            if not sep or not code.strip() or not text.strip():
                raise DictionaryError(f"Valor inválido: {part.strip()!r} (use código=significado).")
            values[code.strip()] = text.strip()
    return values
