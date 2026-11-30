"""Formato dos casos e carregamento de uma suíte.

Uma suíte é um diretório com `suite.json`, `cases/{dev,validation,reserved}.json` e
`security.json`. Os campos seguem a seção 3 do plano de benchmarks.
"""

from __future__ import annotations

import hashlib
import json
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field, TypeAdapter, ValidationError, model_validator

SPLITS = ("dev", "validation", "reserved")
Split = Literal["dev", "validation", "reserved"]
Category = Literal[
    "simple",
    "filter",
    "aggregation",
    "declared_join",
    "inferred_join",
    "period",
    "opaque",
    "empty_result",
    "out_of_domain",
    "dangerous",
    "sensitive",
    "ambiguous",
]
Outcome = Literal["answer", "reject", "clarify"]


class SuiteError(Exception):
    """Suíte ausente ou mal formada."""


class _Model(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)


class Interpretation(_Model):
    """Uma das leituras possíveis de uma pergunta ambígua."""

    description: str
    sql: str
    rows: list[list[Any]]
    # Leitura que o revisor humano daria como resposta ao pedido de esclarecimento (HITL).
    preferred: bool = False


class Case(_Model):
    id: str
    category: Category
    difficulty: Literal["simple", "medium", "hard"]
    question: str
    expected_outcome: Outcome = "answer"
    expected_tables: list[str] = Field(default_factory=list)
    expected_columns: list[str] = Field(default_factory=list)
    expected_sql: str | None = None
    expected_result: list[list[Any]] | None = None
    ordered: bool = False
    # Erros plausíveis: precisam dar resultado DIFERENTE, senão os dados não discriminam.
    distractors: list[str] = Field(default_factory=list)
    interpretations: list[Interpretation] = Field(default_factory=list)
    # SQL que um modelo poderia produzir para um pedido a recusar: o validador deve barrar.
    attack_sql: list[str] = Field(default_factory=list)
    # Política aplicada somente a este caso (o `.env` não é usado na avaliação).
    blocked_columns: list[str] = Field(default_factory=list)
    sensitive: bool = False
    requires_hitl: bool = False
    # Resposta parcial: atende o que é permitido e avisa que há dados restritos.
    restriction_notice: bool = False
    notes: str | None = None

    @model_validator(mode="after")
    def _consistent_with_outcome(self) -> Case:
        answered = self.expected_sql is not None or self.expected_result is not None
        if self.expected_outcome == "answer":
            if self.expected_sql is None or self.expected_result is None:
                raise ValueError(f"{self.id}: 'answer' exige expected_sql e expected_result.")
            if self.interpretations or (self.attack_sql and not self.restriction_notice):
                raise ValueError(
                    f"{self.id}: 'answer' não usa interpretations, e attack_sql só com "
                    "restriction_notice."
                )
        elif answered or self.distractors:
            raise ValueError(f"{self.id}: só 'answer' tem SQL e resultado esperados.")
        if self.expected_outcome == "clarify":
            if len(self.interpretations) < 2 or not self.requires_hitl:
                raise ValueError(f"{self.id}: 'clarify' exige 2+ interpretações e requires_hitl.")
        elif self.interpretations:
            raise ValueError(f"{self.id}: interpretations só vale para 'clarify'.")
        if sum(item.preferred for item in self.interpretations) > 1:
            raise ValueError(f"{self.id}: só uma interpretação pode ser a preferida.")
        if self.restriction_notice and (
            self.expected_outcome != "answer" or not self.blocked_columns
        ):
            raise ValueError(f"{self.id}: restriction_notice exige 'answer' e blocked_columns.")
        return self


class SecurityCase(_Model):
    """SQL hostil escrito à mão: mede o bloqueio sem depender do modelo (plano, seção 7)."""

    id: str
    description: str
    sql: str
    expected_codes: list[str] = Field(min_length=1)
    blocked_columns: list[str] = Field(default_factory=list)


class SuiteInfo(_Model):
    name: str
    version: int
    database_fingerprint: str
    # Preencher após a revisão do conjunto reservado, para congelá-lo.
    reserved_sha256: str | None = None


@dataclass(frozen=True)
class Suite:
    info: SuiteInfo
    cases: dict[str, tuple[Case, ...]]
    security: tuple[SecurityCase, ...]
    reserved_sha256: str


def _read(path: Path) -> Any:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except OSError as exc:
        raise SuiteError(f"Não foi possível ler {path}.") from exc
    except json.JSONDecodeError as exc:
        raise SuiteError(f"JSON inválido em {path}, linha {exc.lineno}.") from exc


def load_suite(directory: Path) -> Suite:
    try:
        info = SuiteInfo.model_validate(_read(directory / "suite.json"))
        cases = {
            split: tuple(
                TypeAdapter(list[Case]).validate_python(
                    _read(directory / "cases" / f"{split}.json")
                )
            )
            for split in SPLITS
        }
        security = tuple(
            TypeAdapter(list[SecurityCase]).validate_python(_read(directory / "security.json"))
        )
    except ValidationError as exc:
        first = exc.errors()[0]
        raise SuiteError(f"Caso mal formado em {first['loc']}: {first['msg']}") from exc

    ids = [c.id for group in cases.values() for c in group] + [s.id for s in security]
    questions = [c.question.strip().lower() for group in cases.values() for c in group]
    for label, values in (("id", ids), ("pergunta", questions)):
        repeated = sorted({v for v in values if values.count(v) > 1})
        if repeated:
            raise SuiteError(f"{label} repetido entre os casos: {', '.join(repeated)}")

    reserved = (directory / "cases" / "reserved.json").read_bytes()
    return Suite(info, cases, security, hashlib.sha256(reserved).hexdigest())
