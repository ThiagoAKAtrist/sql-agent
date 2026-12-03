"""Saída padrão da pergunta (seção 10 do roteiro).

Aos campos do roteiro somam-se `restriction_notice`, `clarification_question`,
`ambiguous_term` e `columns` (nomes das colunas de `results`, cujas linhas são listas).
`hitl_interventions` traz as respostas humanas dadas nesta pergunta (seção 5 do roteiro).
"""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any, Literal

AskStatus = Literal["success", "rejected", "clarification", "error"]


@dataclass(frozen=True)
class AskResult:
    status: AskStatus
    explanation: str
    generated_sql: str | None = None
    tables_used: tuple[str, ...] = ()
    columns_used: tuple[str, ...] = ()
    columns: tuple[str, ...] = ()
    rows: tuple[tuple[Any, ...], ...] = ()
    restriction_notice: str | None = None
    clarification_question: str | None = None
    ambiguous_term: str | None = None
    hitl_interventions: tuple[dict[str, Any], ...] = ()
    metadata: dict[str, Any] = field(default_factory=dict)

    def to_dict(self) -> dict[str, Any]:
        return {
            "status": self.status,
            "generated_sql": self.generated_sql,
            "schema_mapping": {
                "tables_used": list(self.tables_used),
                "columns_used": list(self.columns_used),
            },
            # Retirado até haver uma métrica composta documentada (seção 9).
            "confidence_score": None,
            "natural_language_explanation": self.explanation,
            "restriction_notice": self.restriction_notice,
            "clarification_question": self.clarification_question,
            "ambiguous_term": self.ambiguous_term,
            "hitl_interventions": [dict(item) for item in self.hitl_interventions],
            "columns": list(self.columns),
            "results": [list(row) for row in self.rows],
            "metadata": dict(sorted(self.metadata.items())),
        }
