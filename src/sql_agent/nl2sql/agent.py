"""Fluxo NL2SQL mínimo (seção 8): pergunta, prompt, modelo, validação, execução, JSON.

O SQL do modelo só chega ao banco por `SafeExecutor`. Ainda não há seleção de esquema,
dicionário nem resposta ao pedido de esclarecimento.
"""

from __future__ import annotations

import time
import uuid
from collections.abc import Sequence
from typing import Any

from sql_agent.audit import AuditLog
from sql_agent.db import ReadOnlyDatabase
from sql_agent.execution import ExecutionResult, ModelInfo, SafeExecutor
from sql_agent.llm import LLMClient, LLMError, LLMModelNotFoundError, LLMResponse
from sql_agent.nl2sql.prompt import Prompt, build_prompt
from sql_agent.nl2sql.reply import REPLY_SCHEMA, ModelReply, ReplyError, clean_sql, parse_reply
from sql_agent.nl2sql.restricted import drop_restricted_projections
from sql_agent.nl2sql.result import AskResult
from sql_agent.schema.models import SchemaSnapshot
from sql_agent.validation import AccessPolicy

MAX_QUESTION_LENGTH = 2000
# Estimativa folgada de caracteres por token, só para barrar prompts grandes demais.
_CHARS_PER_TOKEN = 3
_MAX_LOGGED_RESPONSE = 20_000


def restricted_requested(
    names: Sequence[str], snapshot: SchemaSnapshot, access: AccessPolicy
) -> tuple[str, ...]:
    """Do que o modelo apontou como restrito, só o que existe e está mesmo bloqueado."""
    wanted = {name.strip().strip('`"').lower() for name in names}
    found: set[str] = set()
    for table in snapshot.tables:
        for column in table.columns:
            if not access.blocks_column(table.name, column.name):
                continue
            full = f"{table.name}.{column.name}"
            if full.lower() in wanted or column.name.lower() in wanted:
                found.add(full)
    return tuple(sorted(found, key=str.lower))


class NL2SQLAgent:
    def __init__(
        self,
        llm: LLMClient,
        db: ReadOnlyDatabase,
        snapshot: SchemaSnapshot,
        *,
        audit: AuditLog,
        access: AccessPolicy | None = None,
        profile: str | None = None,
        num_ctx: int,
        num_predict: int,
        temperature: float,
        seed: int | None,
    ) -> None:
        self._llm = llm
        self._db = db
        self._snapshot = snapshot
        self._audit = audit
        self._access = access or AccessPolicy()
        self._profile = profile
        self._num_ctx = num_ctx
        self._num_predict = num_predict
        self._temperature = temperature
        self._seed = seed
        # Também valida a política contra o esquema, antes de qualquer chamada ao modelo.
        self._executor = SafeExecutor(
            db, snapshot, audit=audit, access=self._access, profile=profile
        )

    def prompt_for(self, question: str) -> Prompt:
        return build_prompt(question, self._snapshot, self._db.dialect, self._access)

    def ask(self, question: str) -> AskResult:
        """Levanta `AuditError`, sem executar nada, se não puder registrar."""
        started = time.perf_counter()
        request_id = uuid.uuid4().hex
        question = question.strip()
        metadata: dict[str, Any] = {
            "request_id": request_id,
            "database": self._snapshot.database,
            "dialect": self._db.dialect,
            "profile": self._profile,
            "model": None,
            "quantization": None,
            "temperature": self._temperature,
            "seed": self._seed,
            "num_ctx": self._num_ctx,
            "row_count": 0,
            "truncated": False,
        }

        def finish(result: AskResult) -> AskResult:
            result.metadata["latency_ms"] = round((time.perf_counter() - started) * 1000)
            return result

        def failure(error_type: str, message: str) -> AskResult:
            metadata["error_type"] = error_type
            return finish(AskResult("error", message, metadata=metadata))

        if not question or len(question) > MAX_QUESTION_LENGTH:
            return failure(
                "InvalidQuestion",
                f"A pergunta deve ter de 1 a {MAX_QUESTION_LENGTH} caracteres.",
            )

        prompt = self.prompt_for(question)
        metadata.update(
            prompt_version=prompt.version,
            prompt_sha256=prompt.sha256,
            prompt_chars=prompt.chars,
            tables_in_prompt=list(prompt.tables),
        )
        # O Ollama corta em silêncio o que excede a janela; melhor não enviar.
        if prompt.chars / _CHARS_PER_TOKEN > self._num_ctx - self._num_predict:
            return failure(
                "PromptTooLarge",
                "O esquema não cabe na janela de contexto configurada (OLLAMA_NUM_CTX).",
            )

        model: ModelInfo | None = None
        response: LLMResponse | None = None
        try:
            status = self._llm.health_check()
            model = ModelInfo(status.model, status.quantization)
            metadata.update(model=model.name, quantization=model.quantization)
            if not status.model_installed:
                raise LLMModelNotFoundError(
                    f"Modelo '{status.model}' não instalado. Execute `ollama pull {status.model}`."
                )
            response = self._llm.chat(prompt.messages, json_schema=REPLY_SCHEMA)
        except LLMError as exc:
            self._log_generation(question, metadata, None, None, type(exc).__name__)
            return failure(type(exc).__name__, str(exc))

        metadata.update(
            prompt_tokens=response.prompt_tokens,
            completion_tokens=response.completion_tokens,
            generation_ms=response.latency_ms,
        )
        try:
            if response.finish_reason == "length":
                raise ReplyError("A resposta do modelo foi cortada pelo limite de tokens.")
            reply = parse_reply(response.text)
        except ReplyError as exc:
            self._log_generation(question, metadata, response.text, None, "ReplyError")
            return failure("ReplyError", str(exc))

        self._log_generation(question, metadata, response.text, reply, None)
        return finish(self._act(reply, model, request_id, metadata))

    def _log_generation(
        self,
        question: str,
        metadata: dict[str, Any],
        response: str | None,
        reply: ModelReply | None,
        error_type: str | None,
    ) -> None:
        # O modelo nunca recebe linhas de dados, então a resposta dele também pode ser gravada.
        self._audit.write(
            "generation",
            {
                **metadata,
                "question": question,
                "response": None if response is None else response[:_MAX_LOGGED_RESPONSE],
                "decision": reply.decisao if reply else None,
                "error_type": error_type,
            },
        )

    def _act(
        self, reply: ModelReply, model: ModelInfo, request_id: str, metadata: dict[str, Any]
    ) -> AskResult:
        sql: str | None = None
        removed: tuple[str, ...] = ()
        if reply.decisao == "responder":
            sql, removed = drop_restricted_projections(
                clean_sql(reply.sql), self._snapshot, self._db.dialect, self._access
            )
            if removed:
                metadata["restricted_columns_removed"] = list(removed)
        restricted = sorted(
            set(removed)
            | set(
                restricted_requested(reply.colunas_restritas_pedidas, self._snapshot, self._access)
            ),
            key=str.lower,
        )
        notice = (
            f"Há dados restritos que não foram consultados: {', '.join(restricted)}."
            if restricted
            else None
        )
        explanation = reply.explicacao.strip()
        metadata["decision"] = reply.decisao

        if reply.decisao == "recusar":
            metadata["rejected_by"] = "model"
            return AskResult(
                "rejected",
                explanation or "A pergunta não pode ser respondida por este banco.",
                restriction_notice=notice,
                metadata=metadata,
            )
        if sql is None:  # só resta "esclarecer"
            return AskResult(
                "clarification",
                explanation,
                clarification_question=reply.pergunta_esclarecimento.strip() or explanation,
                restriction_notice=notice,
                metadata=metadata,
            )

        run = self._executor.run(sql, model=model, request_id=request_id)
        return self._from_execution(run, sql, explanation, notice, metadata)

    def _from_execution(
        self,
        run: ExecutionResult,
        sql: str,
        explanation: str,
        notice: str | None,
        metadata: dict[str, Any],
    ) -> AskResult:
        metadata.update(
            validation_ms=run.validation_ms,
            execution_ms=run.execution_ms,
            executed_sql=run.validation.sql,
            row_count=run.row_count,
            truncated=run.truncated,
            truncated_reason=run.truncated_reason,
        )
        if run.status == "rejected":
            metadata.update(
                rejected_by="validator",
                rejection_codes=[code.value for code in run.validation.codes],
            )
            reasons = " ".join(r.message for r in run.validation.rejections)
            return AskResult(
                "rejected",
                f"A consulta gerada foi bloqueada pela validação e não foi executada. {reasons}",
                generated_sql=sql,
                restriction_notice=notice,
                metadata=metadata,
            )
        if run.status == "error":
            metadata["error_type"] = run.error_type
            explanation = run.error_message or "Falha ao executar a consulta."
        return AskResult(
            run.status,
            explanation,
            generated_sql=sql,
            tables_used=run.validation.tables_used,
            columns_used=run.validation.columns_used,
            columns=run.columns,
            rows=run.rows,
            restriction_notice=notice,
            metadata=metadata,
        )
