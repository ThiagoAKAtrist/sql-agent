"""Caminho seguro único: validar (Camada 2), registrar e só então executar (Camada 3).

Todo SQL que não foi escrito pelo próprio código (do usuário ou do modelo) deve passar por
`SafeExecutor.run`. Só o SQL final produzido pelo validador chega ao banco.
"""

from __future__ import annotations

import time
import uuid
from dataclasses import dataclass
from typing import Any, Literal

from sql_agent.audit import AuditLog
from sql_agent.db import DBError, ReadOnlyDatabase
from sql_agent.schema.models import SchemaSnapshot
from sql_agent.validation import AccessPolicy, SqlValidator, ValidationResult
from sql_agent.validation.policy import MAX_SQL_LENGTH

ExecutionStatus = Literal["success", "rejected", "error"]


def build_validator(
    snapshot: SchemaSnapshot,
    dialect: str,
    max_rows: int,
    access: AccessPolicy | None = None,
) -> SqlValidator:
    """Validador usado na execução: o `LIMIT` leva uma linha sentinela (`max_rows + 1`).

    Sem ela o banco nunca devolveria mais que `max_rows` e `truncated` seria sempre falso.
    A linha extra é descartada por `execute_readonly`.
    """
    return SqlValidator(snapshot, dialect, max_rows + 1, access=access)


@dataclass(frozen=True)
class ModelInfo:
    """Origem do SQL, quando gerado por um modelo (seção 9)."""

    name: str
    quantization: str | None = None


@dataclass(frozen=True)
class ExecutionResult:
    request_id: str
    status: ExecutionStatus
    validation: ValidationResult
    validation_ms: int
    columns: tuple[str, ...] = ()
    rows: tuple[tuple[Any, ...], ...] = ()
    truncated: bool = False
    truncated_reason: str | None = None
    execution_ms: int | None = None
    error_type: str | None = None
    error_message: str | None = None

    @property
    def row_count(self) -> int:
        return len(self.rows)

    def to_dict(self) -> dict[str, Any]:
        return {
            "columns": list(self.columns),
            "error_message": self.error_message,
            "error_type": self.error_type,
            "execution_ms": self.execution_ms,
            "request_id": self.request_id,
            "results": [list(row) for row in self.rows],
            "row_count": self.row_count,
            "status": self.status,
            "truncated": self.truncated,
            "truncated_reason": self.truncated_reason,
            "validation": self.validation.to_dict(),
            "validation_ms": self.validation_ms,
        }


class SafeExecutor:
    def __init__(
        self,
        db: ReadOnlyDatabase,
        snapshot: SchemaSnapshot,
        *,
        audit: AuditLog,
        access: AccessPolicy | None = None,
        profile: str | None = None,
    ) -> None:
        self._db = db
        self._profile = profile
        self._database = snapshot.database
        self._audit = audit
        self._validator = build_validator(snapshot, db.dialect, db.max_rows, access)

    def run(
        self, sql: str, *, model: ModelInfo | None = None, request_id: str | None = None
    ) -> ExecutionResult:
        """Valida e executa. Levanta `AuditError`, sem executar, se não puder registrar."""
        request_id = request_id or uuid.uuid4().hex
        started = time.perf_counter()
        validation = self._validator.validate(sql)
        validation_ms = round((time.perf_counter() - started) * 1000)

        # Registrado ANTES de executar (seção 8, passo 11).
        self._audit.write(
            "validation",
            {
                "codes": [code.value for code in validation.codes],
                "columns_used": list(validation.columns_used),
                "database": self._database,
                "dialect": self._db.dialect,
                "final_sql": validation.sql,
                "model": model.name if model else None,
                "ok": validation.ok,
                "original_sql": sql[:MAX_SQL_LENGTH],
                "profile": self._profile,
                "quantization": model.quantization if model else None,
                "request_id": request_id,
                "tables_used": list(validation.tables_used),
                "validation_ms": validation_ms,
            },
        )
        if not validation.ok or validation.sql is None:
            return ExecutionResult(request_id, "rejected", validation, validation_ms)

        try:
            query = self._db.execute_readonly(validation.sql)
        except DBError as exc:
            result = ExecutionResult(
                request_id,
                "error",
                validation,
                validation_ms,
                error_type=type(exc).__name__,
                error_message=str(exc),
            )
        else:
            result = ExecutionResult(
                request_id,
                "success",
                validation,
                validation_ms,
                columns=query.columns,
                rows=query.rows,
                truncated=query.truncated,
                truncated_reason=query.truncated_reason,
                execution_ms=query.latency_ms,
            )
        self._audit.write(
            "execution",
            {
                "error_type": result.error_type,
                "execution_ms": result.execution_ms,
                "request_id": request_id,
                "row_count": result.row_count,
                "status": result.status,
                "truncated": result.truncated,
                "truncated_reason": result.truncated_reason,
            },
        )
        return result
