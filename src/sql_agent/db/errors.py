"""Erros de acesso ao banco, separados por causa, e a classificação de erros de driver.

As mensagens (`str(exc)`) são seguras para exibir: não contêm URL, credenciais nem dados.
O texto original do driver, útil apenas para diagnóstico técnico interno, fica em `detail`.
"""

from __future__ import annotations

from sqlalchemy import exc as sa_exc


class DBError(Exception):
    """Erro base de acesso ao banco."""

    def __init__(self, message: str, *, detail: str | None = None) -> None:
        super().__init__(message)
        self.detail = detail


class DBConfigError(DBError):
    """Configuração do banco ausente, inválida ou não suportada."""


class DBUnavailableError(DBError):
    """Banco indisponível ou inacessível."""


class DBTimeoutError(DBError):
    """A consulta excedeu o tempo máximo."""


class DBSyntaxError(DBError):
    """Erro de sintaxe ou referência a objeto inexistente."""


class DBAuthorizationError(DBError):
    """Operação negada por permissão ou pelo modo somente leitura."""


class DBAuthenticationError(DBError):
    """Login recusado: usuário, senha ou método de autenticação inválidos."""


_TIMEOUT_SQLSTATES = {"57014"}
_TIMEOUT_MYSQL_CODES = {1317, 1969, 3024}
_TIMEOUT_MESSAGES = (
    "interrupted",
    "maximum statement execution time exceeded",
    "query execution was interrupted",
    "canceling statement due to statement timeout",
)

_AUTHN_MYSQL_CODES = {1045, 1698}
_AUTHN_MESSAGES = ("password authentication failed", "authentication failed")

_AUTH_SQLSTATES = {"25006", "42501"}
_AUTH_MYSQL_CODES = {1044, 1142, 1143, 1227, 1290, 1370, 1792}
_AUTH_MESSAGES = (
    "readonly database",
    "read-only",
    "not authorized",
    "permission denied",
    "access denied",
    "command denied",
)

_SYNTAX_MYSQL_CODES = {1052, 1054, 1064, 1109, 1146}
_SYNTAX_MESSAGES = (
    "syntax error",
    "no such table",
    "no such column",
    "incomplete input",
    "unrecognized token",
)

_UNAVAILABLE_SQLSTATES = {"57P01", "57P02", "57P03"}
_UNAVAILABLE_MYSQL_CODES = {1040, 2002, 2003, 2006, 2013, 2055}
_UNAVAILABLE_MESSAGES = (
    "unable to open database file",
    "connection refused",
    "connection failed",
    "could not connect",
    "can't connect",
    "server closed the connection",
    "name or service not known",
    "timed out",
)


def _first_line(text: str, limit: int = 300) -> str:
    return text.strip().splitlines()[0][:limit] if text.strip() else ""


def classify_db_error(exc: Exception) -> DBError:
    """Converte uma exceção de driver/SQLAlchemy em um `DBError` específico."""
    if isinstance(exc, DBError):
        return exc

    orig = getattr(exc, "orig", None) or exc
    text = str(orig)
    message = text.lower()
    detail = _first_line(text) or None

    raw_state = getattr(orig, "sqlstate", None) or getattr(orig, "pgcode", None)
    sqlstate = raw_state if isinstance(raw_state, str) else None
    first_arg = orig.args[0] if getattr(orig, "args", None) else None
    code = first_arg if isinstance(first_arg, int) else None

    if (
        sqlstate in _TIMEOUT_SQLSTATES
        or code in _TIMEOUT_MYSQL_CODES
        or any(m in message for m in _TIMEOUT_MESSAGES)
    ):
        return DBTimeoutError("A consulta excedeu o tempo máximo de execução.", detail=detail)

    if (
        (sqlstate is not None and sqlstate.startswith("28"))
        or code in _AUTHN_MYSQL_CODES
        or any(m in message for m in _AUTHN_MESSAGES)
    ):
        return DBAuthenticationError(
            "Login recusado: verifique usuário, senha e método de autenticação do banco.",
            detail=detail,
        )

    if (
        sqlstate in _AUTH_SQLSTATES
        or code in _AUTH_MYSQL_CODES
        or any(m in message for m in _AUTH_MESSAGES)
    ):
        return DBAuthorizationError(
            "Operação negada: o banco está em modo somente leitura ou o acesso não é permitido.",
            detail=detail,
        )

    if (
        (sqlstate is not None and sqlstate.startswith("42"))
        or code in _SYNTAX_MYSQL_CODES
        or any(m in message for m in _SYNTAX_MESSAGES)
    ):
        return DBSyntaxError("Erro de sintaxe ou objeto inexistente na consulta.", detail=detail)

    if (
        (sqlstate is not None and sqlstate.startswith("08"))
        or sqlstate in _UNAVAILABLE_SQLSTATES
        or code in _UNAVAILABLE_MYSQL_CODES
        or any(m in message for m in _UNAVAILABLE_MESSAGES)
        or (isinstance(exc, sa_exc.DBAPIError) and exc.connection_invalidated)
        or isinstance(exc, sa_exc.OperationalError)
    ):
        return DBUnavailableError("Banco de dados indisponível ou inacessível.", detail=detail)

    return DBError("Falha inesperada ao acessar o banco de dados.", detail=detail)
