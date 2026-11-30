"""Perfis de acesso por tabela e coluna (RBAC simulado), lidos de um arquivo TOML.

Isto **não é autenticação**: quem roda o comando escolhe o perfil, ou nenhum. Serve para
demonstrar e medir o bloqueio por papel. Não há filtro por linha.

```toml
[perfis.vendedor]
descricao = "Consulta vendas, sem dados de contato."
tabelas_bloqueadas = ["veiculo"]
colunas_bloqueadas = ["pessoa.email", "*.cpf"]
```
"""

from __future__ import annotations

import tomllib
from pathlib import Path

from pydantic import BaseModel, ConfigDict, Field, ValidationError

from sql_agent.validation.access import AccessPolicy, AccessPolicyError


class _Profile(BaseModel):
    # `extra="forbid"`: uma chave digitada errada não pode virar um bloqueio ignorado.
    model_config = ConfigDict(extra="forbid", frozen=True)

    descricao: str = ""
    tabelas_bloqueadas: list[str] = Field(default_factory=list)
    colunas_bloqueadas: list[str] = Field(default_factory=list)


class _ProfileFile(BaseModel):
    model_config = ConfigDict(extra="forbid", frozen=True)

    perfis: dict[str, _Profile]


def load_profile(path: Path, name: str) -> AccessPolicy:
    """Política do perfil `name`. Arquivo ou perfil ausente é erro: nunca libera por omissão."""
    try:
        data = tomllib.loads(path.read_text(encoding="utf-8"))
        profiles = _ProfileFile.model_validate(data).perfis
    except OSError as exc:
        raise AccessPolicyError(f"Não foi possível ler o arquivo de perfis: {path}.") from exc
    except (tomllib.TOMLDecodeError, UnicodeDecodeError, ValidationError) as exc:
        raise AccessPolicyError(f"Arquivo de perfis mal formado: {path}.") from exc

    profile = profiles.get(name)
    if profile is None:
        available = ", ".join(sorted(profiles)) or "(nenhum)"
        raise AccessPolicyError(f"Perfil desconhecido: '{name}'. Disponíveis: {available}.")
    # Uma vírgula dentro de um item seria lida como separador por `parse`.
    if any("," in item for item in profile.tabelas_bloqueadas + profile.colunas_bloqueadas):
        raise AccessPolicyError(f"Perfil '{name}': use um item da lista para cada nome.")
    return AccessPolicy.parse(
        ",".join(profile.tabelas_bloqueadas), ",".join(profile.colunas_bloqueadas)
    )
