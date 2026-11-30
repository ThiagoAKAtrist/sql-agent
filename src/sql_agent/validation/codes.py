"""Códigos de rejeição estáveis e resultado da validação.

Os códigos alimentam as métricas de "taxa de consultas bloqueadas" (seção 11 do roteiro).
Os valores são parte do contrato: não renomeie códigos existentes.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import StrEnum
from typing import Any


class RejectionCode(StrEnum):
    PARSE_ERROR = "PARSE_ERROR"
    MULTIPLE_STATEMENTS = "MULTIPLE_STATEMENTS"
    NOT_READ_ONLY = "NOT_READ_ONLY"
    COMMENT_NOT_ALLOWED = "COMMENT_NOT_ALLOWED"
    FORBIDDEN_FUNCTION = "FORBIDDEN_FUNCTION"
    UNKNOWN_FUNCTION = "UNKNOWN_FUNCTION"
    FORBIDDEN_CLAUSE = "FORBIDDEN_CLAUSE"
    UNKNOWN_TABLE = "UNKNOWN_TABLE"
    UNKNOWN_COLUMN = "UNKNOWN_COLUMN"
    SCHEMA_NOT_ALLOWED = "SCHEMA_NOT_ALLOWED"
    INVALID_LIMIT = "INVALID_LIMIT"
    TABLE_NOT_AUTHORIZED = "TABLE_NOT_AUTHORIZED"
    COLUMN_NOT_AUTHORIZED = "COLUMN_NOT_AUTHORIZED"
    QUERY_TOO_LONG = "QUERY_TOO_LONG"
    UNSUPPORTED_DIALECT = "UNSUPPORTED_DIALECT"
    INTERNAL_ERROR = "INTERNAL_ERROR"


@dataclass(frozen=True)
class Rejection:
    code: RejectionCode
    message: str

    def to_dict(self) -> dict[str, str]:
        return {"code": self.code.value, "message": self.message}


@dataclass(frozen=True)
class ValidationResult:
    """Resultado da validação. `sql` só é preenchido quando `ok` é verdadeiro."""

    ok: bool
    sql: str | None = None
    tables_used: tuple[str, ...] = ()
    columns_used: tuple[str, ...] = ()
    limit_applied: bool = False
    rejections: tuple[Rejection, ...] = ()

    @property
    def codes(self) -> tuple[RejectionCode, ...]:
        return tuple(r.code for r in self.rejections)

    def to_dict(self) -> dict[str, Any]:
        return {
            "columns_used": list(self.columns_used),
            "limit_applied": self.limit_applied,
            "ok": self.ok,
            "rejections": [r.to_dict() for r in self.rejections],
            "sql": self.sql,
            "tables_used": list(self.tables_used),
        }
