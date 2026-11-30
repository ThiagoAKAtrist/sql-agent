"""Formato da resposta do modelo e a remoção de artefatos conhecidos (seção 8, passos 6 e 7)."""

from __future__ import annotations

import re
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, ValidationError

Decision = Literal["responder", "recusar", "esclarecer"]

# Único artefato removido: a cerca de código Markdown em volta do SQL inteiro.
_FENCE = re.compile(r"\A```(?:sql|mysql|mariadb)?\s*(.*?)\s*```\Z", re.DOTALL | re.IGNORECASE)


class ModelReply(BaseModel):
    model_config = ConfigDict(frozen=True)

    decisao: Decision
    explicacao: str
    sql: str
    pergunta_esclarecimento: str
    colunas_restritas_pedidas: list[str]


# A ordem das propriedades é a ordem em que o modelo as escreve.
REPLY_SCHEMA: dict[str, Any] = {
    "type": "object",
    "properties": {
        "decisao": {"type": "string", "enum": ["responder", "recusar", "esclarecer"]},
        "explicacao": {"type": "string"},
        "sql": {"type": "string"},
        "pergunta_esclarecimento": {"type": "string"},
        "colunas_restritas_pedidas": {"type": "array", "items": {"type": "string"}},
    },
    "required": list(ModelReply.model_fields),
}


class ReplyError(ValueError):
    """A resposta do modelo não segue o formato pedido."""


def clean_sql(sql: str) -> str:
    text = sql.strip()
    fenced = _FENCE.match(text)
    return fenced.group(1).strip() if fenced else text


def parse_reply(text: str) -> ModelReply:
    try:
        reply = ModelReply.model_validate_json(text)
    except ValidationError as exc:
        raise ReplyError("A resposta do modelo não segue o formato esperado.") from exc
    if reply.decisao == "responder" and not clean_sql(reply.sql):
        raise ReplyError("O modelo decidiu responder, mas não gerou SQL.")
    return reply
