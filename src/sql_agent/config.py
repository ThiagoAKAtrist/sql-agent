"""Configuração do agente, carregada de variáveis de ambiente e `.env`."""

from __future__ import annotations

import ipaddress
import re
from functools import lru_cache
from pathlib import Path
from typing import Literal
from urllib.parse import urlparse

from pydantic import Field, SecretStr, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

_LOCAL_HOSTNAMES = {"localhost", "host.docker.internal"}
_BASE_NAME = re.compile(r"[a-z0-9][a-z0-9_-]{0,63}")


class BaseNotFoundError(ValueError):
    """`--base` com nome inválido ou sem o arquivo `.env.<nome>`."""


def is_local_host(host: str) -> bool:
    """Indica se o host é loopback, rede privada ou nome local conhecido."""
    host = host.strip("[]").lower()
    if host in _LOCAL_HOSTNAMES or host.endswith(".local"):
        return True
    try:
        ip = ipaddress.ip_address(host)
    except ValueError:
        return False
    return ip.is_loopback or ip.is_private or ip.is_link_local


class Settings(BaseSettings):
    """Parâmetros de execução. Nenhum segredo deve ser versionado."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
        populate_by_name=True,
    )

    llm_provider: Literal["ollama"] = "ollama"
    ollama_host: str = "http://127.0.0.1:11434"
    ollama_model: str = Field(default="qwen2.5-coder:7b", alias="SQL_GENERATION_MODEL")
    ollama_temperature: float = Field(default=0.0, ge=0.0, le=2.0, alias="LLM_TEMPERATURE")
    ollama_seed: int | None = 42
    ollama_num_ctx: int = Field(default=8192, gt=0)
    ollama_num_predict: int = Field(default=1024, gt=0)
    ollama_timeout_s: float = Field(default=120.0, gt=0)

    # Pode conter senha: SecretStr evita que ela apareça em repr, logs e erros de validação.
    database_url: SecretStr | None = None
    db_query_timeout_s: float = Field(default=30.0, gt=0)
    db_max_rows: int = Field(default=1000, gt=0)
    db_max_response_bytes: int = Field(default=1_000_000, gt=0)
    # Listas separadas por vírgula (ver `validation/access.py`).
    db_blocked_tables: str = ""
    db_blocked_columns: str = ""
    audit_log_path: Path = Path("logs/audit.jsonl")
    # Perfis de acesso, usados só quando `--perfil` é informado.
    access_profiles_path: Path = Path("perfis.toml")
    # Dicionário semântico: `DICTIONARY_PATH` fixa o arquivo; senão, `<DICTIONARY_DIR>/<base>.json`.
    dictionary_dir: Path = Path("dicionarios")
    dictionary_path: Path | None = None

    local_only: bool = True

    @model_validator(mode="after")
    def _validate_local_only(self) -> Settings:
        parsed = urlparse(self.ollama_host)
        if parsed.scheme not in {"http", "https"} or not parsed.hostname:
            raise ValueError(f"OLLAMA_HOST inválido: {self.ollama_host!r} (use http://host:porta)")
        if self.local_only and not is_local_host(parsed.hostname):
            raise ValueError(
                f"LOCAL_ONLY=true recusa o host não local {parsed.hostname!r}. "
                "Use um endereço local/privado ou desative LOCAL_ONLY explicitamente."
            )
        return self


def base_env_file(base: str) -> Path:
    """Arquivo de uma base extra: `.env.<nome>`, lido por cima do `.env`."""
    if not _BASE_NAME.fullmatch(base):
        raise BaseNotFoundError(
            f"Nome de base inválido: {base!r} (use letras minúsculas, números, _ ou -)."
        )
    path = Path(f".env.{base}")
    if not path.is_file():
        raise BaseNotFoundError(f"Base {base!r} não configurada: crie o arquivo {path}.")
    return path


@lru_cache
def get_settings(base: str | None = None) -> Settings:
    """Sem `base`, lê só o `.env`. Com `base`, o `.env.<base>` sobrepõe o `.env`."""
    if base is None:
        return Settings()
    return Settings(_env_file=(".env", base_env_file(base)))  # type: ignore[call-arg]
