"""Erros do provedor de LLM, separados por causa para tratamento específico."""


class LLMError(Exception):
    """Erro base do provedor de LLM."""


class LLMConnectionError(LLMError):
    """Servidor do LLM inacessível."""


class LLMTimeoutError(LLMError):
    """A requisição excedeu o tempo limite."""


class LLMModelNotFoundError(LLMError):
    """O modelo configurado não está instalado no servidor."""


class LLMResponseError(LLMError):
    """O servidor respondeu com erro."""
