"""Contrato mínimo de um provedor de LLM, independente do backend."""

from __future__ import annotations

from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from typing import Any, Literal, Protocol

Role = Literal["system", "user", "assistant"]


@dataclass(frozen=True)
class Message:
    role: Role
    content: str


@dataclass(frozen=True)
class LLMResponse:
    text: str
    model: str
    latency_ms: int
    prompt_tokens: int | None = None
    completion_tokens: int | None = None
    finish_reason: str | None = None


@dataclass(frozen=True)
class HealthStatus:
    host: str
    model: str
    available_models: tuple[str, ...]
    model_installed: bool
    quantization: str | None = None
    parameter_size: str | None = None


class LLMClient(Protocol):
    def chat(
        self, messages: Sequence[Message], *, json_schema: Mapping[str, Any] | None = None
    ) -> LLMResponse: ...

    def health_check(self) -> HealthStatus: ...
