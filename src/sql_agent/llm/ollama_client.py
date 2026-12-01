"""Cliente do Ollama local."""

from __future__ import annotations

import time
from collections.abc import Mapping, Sequence
from typing import Any

import httpx
import ollama

from sql_agent.config import Settings
from sql_agent.llm.base import HealthStatus, LLMResponse, Message
from sql_agent.llm.errors import (
    LLMConnectionError,
    LLMError,
    LLMModelNotFoundError,
    LLMResponseError,
    LLMTimeoutError,
)


def _same_model(requested: str, installed: str) -> bool:
    """Compara nomes de modelo, tratando a ausência de tag como `latest`."""

    def normalize(name: str) -> str:
        return name if ":" in name else f"{name}:latest"

    return normalize(requested) == normalize(installed)


class OllamaClient:
    def __init__(self, settings: Settings, client: ollama.Client | None = None) -> None:
        self._settings = settings
        self._client = client or ollama.Client(
            host=settings.ollama_host,
            timeout=settings.ollama_timeout_s,
        )

    def _options(self) -> dict[str, Any]:
        s = self._settings
        options: dict[str, Any] = {
            "temperature": s.ollama_temperature,
            "num_ctx": s.ollama_num_ctx,
            "num_predict": s.ollama_num_predict,
        }
        if s.ollama_seed is not None:
            options["seed"] = s.ollama_seed
        return options

    def chat(
        self, messages: Sequence[Message], *, json_schema: Mapping[str, Any] | None = None
    ) -> LLMResponse:
        """Com `json_schema`, o Ollama restringe a resposta a um JSON desse formato."""
        started = time.perf_counter()
        try:
            response = self._client.chat(
                model=self._settings.ollama_model,
                messages=[{"role": m.role, "content": m.content} for m in messages],
                options=self._options(),
                stream=False,
                format=dict(json_schema) if json_schema is not None else None,
            )
        except Exception as exc:
            raise self._translate(exc) from exc
        latency_ms = round((time.perf_counter() - started) * 1000)
        return LLMResponse(
            text=response.message.content or "",
            model=response.model or self._settings.ollama_model,
            latency_ms=latency_ms,
            prompt_tokens=response.prompt_eval_count,
            completion_tokens=response.eval_count,
            finish_reason=response.done_reason,
        )

    def health_check(self) -> HealthStatus:
        """Verifica a conexão e se o modelo configurado está instalado."""
        try:
            listing = self._client.list()
        except Exception as exc:
            raise self._translate(exc) from exc

        installed = tuple(sorted(m.model for m in listing.models if m.model))
        match = next(
            (
                m
                for m in listing.models
                if m.model and _same_model(self._settings.ollama_model, m.model)
            ),
            None,
        )
        details = match.details if match else None
        return HealthStatus(
            host=self._settings.ollama_host,
            model=self._settings.ollama_model,
            available_models=installed,
            model_installed=match is not None,
            quantization=details.quantization_level if details else None,
            parameter_size=details.parameter_size if details else None,
        )

    def runtime_info(self) -> dict[str, Any]:
        """Servidor, identificação do modelo e memória que ele ocupa, para o benchmark."""
        model = self._settings.ollama_model
        try:
            reply = httpx.get(f"{self._settings.ollama_host.rstrip('/')}/api/version", timeout=10)
            version = reply.raise_for_status().json().get("version")
            installed = self._client.list().models
            running = self._client.ps().models
        except Exception as exc:
            raise self._translate(exc) from exc
        found = next((m for m in installed if m.model and _same_model(model, m.model)), None)
        loaded = next((m for m in running if m.model and _same_model(model, m.model)), None)
        details = found.details if found else None
        return {
            "server_version": version,
            "model": model,
            "digest": found.digest if found else None,
            "quantization": details.quantization_level if details else None,
            "model_bytes": int(loaded.size) if loaded and loaded.size else None,
            "vram_bytes": int(loaded.size_vram) if loaded and loaded.size_vram else None,
        }

    def _translate(self, exc: Exception) -> LLMError:
        host = self._settings.ollama_host
        if isinstance(exc, ollama.ResponseError):
            if exc.status_code == 404:
                return LLMModelNotFoundError(
                    f"Modelo {self._settings.ollama_model!r} não encontrado em {host}. "
                    f"Execute `ollama pull {self._settings.ollama_model}`."
                )
            return LLMResponseError(f"Ollama respondeu com erro {exc.status_code}: {exc.error}")
        if isinstance(exc, httpx.TimeoutException):
            return LLMTimeoutError(
                f"Timeout de {self._settings.ollama_timeout_s}s ao falar com {host}."
            )
        if isinstance(exc, (httpx.ConnectError, ConnectionError)):
            return LLMConnectionError(
                f"Não foi possível conectar ao Ollama em {host}. "
                "Verifique se está em execução e se OLLAMA_HOST está correto."
            )
        return LLMError(f"Falha inesperada ao usar o Ollama: {exc}")
