"""Formato dos casos e carregamento de uma suíte.

Uma suíte é um diretório com `suite.json`, `cases/<conjunto>.json` e `security.json`. Os campos
seguem a seção 3 do plano de benchmarks. Conjuntos:

- `dev`: para ajustar prompt e código;
- `validation`: para escolher entre alternativas;
- `reserved`: só para a medição final;
- `test`: base usada só para medir, sem nenhum ajuste (generalização).

Um arquivo de conjunto ausente vale como conjunto vazio. `reserved` e `test` podem ser congelados
por hash em `suite.json`.
"""

from __future__ import annotations

import hashlib
import json
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field, TypeAdapter, ValidationError, model_validator

SPLITS = ("dev", "validation", "test", "reserved")
Split = Literal["dev", "validation", "test", "reserved"]
FROZEN_SPLITS = ("reserved", "test")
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
    # Preencher após a revisão humana, para congelar o conjunto.
    reserved_sha256: str | None = None
    test_sha256: str | None = None

    def frozen_sha256(self, split: str) -> str | None:
        return self.reserved_sha256 if split == "reserved" else self.test_sha256


@dataclass(frozen=True)
class Suite:
    info: SuiteInfo
    cases: dict[str, tuple[Case, ...]]
    security: tuple[SecurityCase, ...]
    # Hash do arquivo de cada conjunto congelável (`None` se o arquivo não existe).
    sha256: dict[str, str | None]

    @property
    def reserved_sha256(self) -> str | None:
        return self.sha256["reserved"]

    def frozen_problems(self) -> list[str]:
        """Conjuntos congelados cujo arquivo mudou depois do congelamento."""
        names = {"reserved": "reservado", "test": "de teste"}
        return [
            f"O conjunto {names[split]} foi alterado depois de congelado."
            for split in FROZEN_SPLITS
            if self.info.frozen_sha256(split) not in (None, self.sha256[split])
        ]


def _read(path: Path) -> Any:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except OSError as exc:
        raise SuiteError(f"Não foi possível ler {path}.") from exc
    except json.JSONDecodeError as exc:
        raise SuiteError(f"JSON inválido em {path}, linha {exc.lineno}.") from exc


def _split_path(directory: Path, split: str) -> Path:
    return directory / "cases" / f"{split}.json"


def load_suite(directory: Path) -> Suite:
    if not (directory / "suite.json").is_file():
        raise SuiteError(f"Suíte não encontrada: {directory / 'suite.json'}.")
    try:
        info = SuiteInfo.model_validate(_read(directory / "suite.json"))
        cases = {
            split: tuple(
                TypeAdapter(list[Case]).validate_python(_read(_split_path(directory, split)))
            )
            if _split_path(directory, split).is_file()
            else ()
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

    hashes = {
        split: hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else None
        for split in FROZEN_SPLITS
        for path in [_split_path(directory, split)]
    }
    return Suite(info, cases, security, hashes)
