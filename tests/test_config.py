from typing import Any

import pytest
from pydantic import ValidationError

from sql_agent.config import Settings, is_local_host


def make(**kwargs: Any) -> Settings:
    return Settings(_env_file=None, **kwargs)  # type: ignore[call-arg]


def test_defaults_match_roadmap() -> None:
    s = make()
    assert s.ollama_model == "qwen2.5-coder:7b"
    assert s.ollama_temperature == 0.0
    assert s.local_only is True


@pytest.mark.parametrize(
    "host",
    ["127.0.0.1", "localhost", "172.29.240.1", "192.168.0.10", "10.0.0.2", "::1", "pc.local"],
)
def test_local_hosts(host: str) -> None:
    assert is_local_host(host)


@pytest.mark.parametrize("host", ["8.8.8.8", "api.openai.com", "example.com"])
def test_non_local_hosts(host: str) -> None:
    assert not is_local_host(host)


def test_rejects_public_host_in_local_mode() -> None:
    with pytest.raises(ValidationError, match="LOCAL_ONLY"):
        make(ollama_host="http://api.example.com:11434")


def test_allows_public_host_when_local_only_disabled() -> None:
    s = make(ollama_host="http://api.example.com:11434", local_only=False)
    assert s.ollama_host.startswith("http://api.example.com")


def test_rejects_invalid_url() -> None:
    with pytest.raises(ValidationError, match="OLLAMA_HOST"):
        make(ollama_host="127.0.0.1:11434")


def test_reads_environment(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("SQL_GENERATION_MODEL", "outro:1b")
    monkeypatch.setenv("OLLAMA_SEED", "7")
    s = make()
    assert s.ollama_model == "outro:1b"
    assert s.ollama_seed == 7
