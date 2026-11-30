from types import SimpleNamespace
from typing import Any

import httpx
import ollama
import pytest

from sql_agent.config import Settings
from sql_agent.llm import (
    LLMConnectionError,
    LLMModelNotFoundError,
    LLMTimeoutError,
    Message,
    OllamaClient,
)


class FakeOllama:
    def __init__(
        self, *, chat_result: Any = None, list_result: Any = None, error: Exception | None = None
    ) -> None:
        self.chat_result = chat_result
        self.list_result = list_result
        self.error = error
        self.chat_kwargs: dict[str, Any] = {}

    def chat(self, **kwargs: Any) -> Any:
        self.chat_kwargs = kwargs
        if self.error:
            raise self.error
        return self.chat_result

    def list(self) -> Any:
        if self.error:
            raise self.error
        return self.list_result


def settings(**kwargs: Any) -> Settings:
    return Settings(_env_file=None, **kwargs)  # type: ignore[call-arg]


def make_client(fake: FakeOllama, **kwargs: Any) -> OllamaClient:
    return OllamaClient(settings(**kwargs), client=fake)  # type: ignore[arg-type]


def test_chat_sends_deterministic_options() -> None:
    result = SimpleNamespace(
        message=SimpleNamespace(content="pronto"),
        model="qwen2.5-coder:7b",
        prompt_eval_count=10,
        eval_count=2,
        done_reason="stop",
    )
    fake = FakeOllama(chat_result=result)
    response = make_client(fake).chat([Message("user", "oi")])

    assert response.text == "pronto"
    assert response.prompt_tokens == 10
    assert response.completion_tokens == 2
    assert fake.chat_kwargs["model"] == "qwen2.5-coder:7b"
    assert fake.chat_kwargs["messages"] == [{"role": "user", "content": "oi"}]
    assert fake.chat_kwargs["options"]["temperature"] == 0.0
    assert fake.chat_kwargs["options"]["seed"] == 42
    assert fake.chat_kwargs["stream"] is False


def test_chat_omits_seed_when_unset() -> None:
    result = SimpleNamespace(
        message=SimpleNamespace(content=""),
        model=None,
        prompt_eval_count=None,
        eval_count=None,
        done_reason=None,
    )
    fake = FakeOllama(chat_result=result)
    make_client(fake, ollama_seed=None).chat([Message("user", "oi")])
    assert "seed" not in fake.chat_kwargs["options"]


def _listing(*names: str) -> Any:
    details = SimpleNamespace(quantization_level="Q4_K_M", parameter_size="7.6B")
    return SimpleNamespace(models=[SimpleNamespace(model=n, details=details) for n in names])


def test_health_check_model_installed() -> None:
    status = make_client(FakeOllama(list_result=_listing("qwen2.5-coder:7b"))).health_check()
    assert status.model_installed
    assert status.quantization == "Q4_K_M"


def test_health_check_model_missing() -> None:
    status = make_client(FakeOllama(list_result=_listing("qwen2.5-coder:latest"))).health_check()
    assert not status.model_installed
    assert status.available_models == ("qwen2.5-coder:latest",)


def test_health_check_untagged_model_matches_latest() -> None:
    status = make_client(
        FakeOllama(list_result=_listing("qwen2.5-coder:latest")), ollama_model="qwen2.5-coder"
    ).health_check()
    assert status.model_installed


def test_connection_error_is_translated() -> None:
    fake = FakeOllama(error=httpx.ConnectError("refused"))
    with pytest.raises(LLMConnectionError):
        make_client(fake).health_check()


def test_timeout_is_translated() -> None:
    fake = FakeOllama(error=httpx.ReadTimeout("slow"))
    with pytest.raises(LLMTimeoutError):
        make_client(fake).chat([Message("user", "oi")])


def test_model_not_found_is_translated() -> None:
    fake = FakeOllama(error=ollama.ResponseError("model not found", 404))
    with pytest.raises(LLMModelNotFoundError):
        make_client(fake).chat([Message("user", "oi")])


def test_chat_passes_json_schema_as_format() -> None:
    result = SimpleNamespace(
        message=SimpleNamespace(content="{}"),
        model="m",
        prompt_eval_count=1,
        eval_count=1,
        done_reason="stop",
    )
    fake = FakeOllama(chat_result=result)
    client = make_client(fake)
    client.chat([Message("user", "oi")], json_schema={"type": "object"})
    assert fake.chat_kwargs["format"] == {"type": "object"}
    client.chat([Message("user", "oi")])
    assert fake.chat_kwargs["format"] is None
