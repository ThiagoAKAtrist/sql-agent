"""Fluxo NL2SQL mínimo (seção 8): pergunta, prompt, modelo, validação, execução, JSON.

O SQL do modelo só chega ao banco por `SafeExecutor`. O dicionário semântico (etapa 5) entra
no prompt; quando o modelo pede esclarecimento, `resolve` guarda a resposta humana como termo
validado e refaz a pergunta. Todas as tabelas autorizadas vão no prompt (sem seleção de esquema).
"""

from __future__ import annotations

import dataclasses
import json
import re
import time
import uuid
from collections.abc import Sequence
from importlib import resources
from typing import Any

from sql_agent.audit import AuditLog
from sql_agent.db import ReadOnlyDatabase
from sql_agent.dictionary import Dictionary, DictionaryError, build_context, mentions
from sql_agent.execution import ExecutionResult, ModelInfo, SafeExecutor
from sql_agent.llm import LLMClient, LLMError, LLMModelNotFoundError, LLMResponse, Message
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
# Chamada separada, só quando há pedido de esclarecimento: um campo a mais na resposta
# principal fez o modelo degenerar (etapa 5), como já ocorrera na etapa 3.
TERM_PROMPT_VERSION = "termo_v1"
_TERM_SCHEMA = {
    "type": "object",
    "properties": {"termo": {"type": "string"}},
    "required": ["termo"],
}
_TERM_FIELD = re.compile(r"\{(pergunta|esclarecimento)\}")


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
        dictionary: Dictionary | None = None,
        catalog_comments: bool = True,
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
        self._dictionary = dictionary
        self._catalog_comments = catalog_comments
        # Também valida a política contra o esquema, antes de qualquer chamada ao modelo.
        self._executor = SafeExecutor(
            db, snapshot, audit=audit, access=self._access, profile=profile
        )

    @property
    def dictionary(self) -> Dictionary | None:
        return self._dictionary

    def prompt_for(self, question: str) -> Prompt:
        context = None
        if self._dictionary is not None:
            context = build_context(self._dictionary, self._snapshot, self._access, question)
        return build_prompt(
            question,
            self._snapshot,
            self._db.dialect,
            self._access,
            context=context,
            catalog_comments=self._catalog_comments,
        )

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
            catalog_comments=self._catalog_comments,
            dictionary_sha256=self._dictionary.sha256() if self._dictionary else None,
            dictionary_entries_in_prompt=prompt.dictionary_entries,
            dictionary_terms=list(prompt.dictionary_terms),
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
        return finish(self._act(question, reply, model, request_id, metadata))

    def _ambiguous_term(
        self, question: str, clarification: str, metadata: dict[str, Any]
    ) -> str | None:
        """Pede ao modelo a expressão da pergunta que causa a dúvida. Falha vira `None`."""
        template = (
            resources.files("sql_agent.nl2sql") / "prompts" / f"{TERM_PROMPT_VERSION}.txt"
        ).read_text(encoding="utf-8")
        fields = {"pergunta": question, "esclarecimento": clarification}
        text = _TERM_FIELD.sub(lambda m: fields[m.group(1)], template)
        try:
            response = self._llm.chat([Message("user", text)], json_schema=_TERM_SCHEMA)
            term = str(json.loads(response.text)["termo"]).strip().strip("\"'")
        except (LLMError, ValueError, KeyError, TypeError):
            return None
        metadata["term_ms"] = response.latency_ms
        return term if term and mentions(question, term) else None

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
        self,
        question: str,
        reply: ModelReply,
        model: ModelInfo,
        request_id: str,
        metadata: dict[str, Any],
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
            clarification = reply.pergunta_esclarecimento.strip() or explanation
            return AskResult(
                "clarification",
                explanation,
                clarification_question=clarification,
                ambiguous_term=self._ambiguous_term(question, clarification, metadata),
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

    def resolve(
        self,
        question: str,
        clarification: AskResult,
        answer: str,
        *,
        term: str | None = None,
        review_seconds: float | None = None,
    ) -> AskResult:
        """Guarda a resposta humana a um pedido de esclarecimento e refaz a pergunta.

        A resposta vira um termo validado do dicionário (fonte "esclarecimento") e passa a ir no
        prompt de qualquer pergunta que cite o termo. Se o termo já existia, a versão anterior
        fica no histórico. Levanta `DictionaryError` sem dicionário, sem termo ou sem resposta,
        e `AuditError` (antes de gravar o dicionário) se não puder registrar.
        """
        if self._dictionary is None:
            raise DictionaryError("Não há dicionário para guardar a resposta.")
        if clarification.status != "clarification":
            raise DictionaryError("Só um pedido de esclarecimento pode ser respondido.")
        answer = answer.strip()
        chosen = (term or clarification.ambiguous_term or "").strip()
        if not answer or not chosen:
            raise DictionaryError("Informe a resposta e o termo que ela define.")
        # O termo precisa aparecer na pergunta, senão a resposta nunca seria reaproveitada.
        if not mentions(question, chosen):
            raise DictionaryError(f"O termo {chosen!r} não aparece na pergunta.")

        record = {
            "term": chosen,
            "question": clarification.clarification_question,
            "human_response": answer,
            "original_question": question,
            "validated": True,
        }
        self._audit.write(
            "hitl",
            {
                **record,
                "request_id": clarification.metadata.get("request_id"),
                "database": self._snapshot.database,
                "review_seconds": review_seconds,
            },
        )
        self._dictionary.update(
            "term",
            chosen,
            source="clarification",
            status="validated",
            changes={"meaning": answer, "context": ()},
            review_seconds=review_seconds,
            origin={
                "question": question,
                "clarification": clarification.clarification_question or "",
            },
        )
        self._dictionary.save()

        result = self.ask(question)
        context = result.tables_used if result.status == "success" else ()
        if context:
            self._dictionary.attach_context("term", chosen, context)
            self._dictionary.save()
        intervention = {**record, "context": list(context)}
        return dataclasses.replace(
            result, hitl_interventions=(*clarification.hitl_interventions, intervention)
        )
