"""Conexão somente leitura com o banco (Camada 3 da seção 7 do roteiro).

Esta camada impõe `READ ONLY`, timeout e limite de linhas na sessão do banco. Ela NÃO valida
o SQL recebido: a validação estrutural (Camada 2) é responsabilidade de outro módulo. Para uma
proteção completa, o usuário do banco também deve ter apenas a permissão `SELECT`.
"""

from __future__ import annotations

import contextlib
import time
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path
from typing import TYPE_CHECKING, Any, Literal, Self, TypeVar, cast

from sqlalchemy import Engine, create_engine, event
from sqlalchemy import exc as sa_exc
from sqlalchemy.engine import URL, Connection, make_url

from sql_agent.db.errors import (
    DBAuthorizationError,
    DBConfigError,
    DBError,
    classify_db_error,
)

if TYPE_CHECKING:
    from sql_agent.config import Settings

T = TypeVar("T")

SUPPORTED_DIALECTS = ("sqlite", "postgresql", "mysql", "mariadb")
_CONNECT_TIMEOUT_S = 10
_SQLITE_PROGRESS_STEPS = 1000
DEFAULT_MAX_RESPONSE_BYTES = 1_000_000
_WRITE_PROBE_TABLE = "__sql_agent_write_probe"

_VERSION_QUERIES = {
    "sqlite": "SELECT sqlite_version()",
    "postgresql": "SELECT version()",
    "mysql": "SELECT version()",
    "mariadb": "SELECT version()",
}


def session_statements(dialect: str, timeout_s: float, *, mariadb: bool = False) -> tuple[str, ...]:
    """Comandos executados uma vez ao abrir cada conexão, por dialeto."""
    timeout_ms = max(1, int(timeout_s * 1000))
    if dialect == "sqlite":
        return ("PRAGMA query_only = ON",)
    if dialect == "postgresql":
        return (
            "SET SESSION CHARACTERISTICS AS TRANSACTION READ ONLY",
            f"SET statement_timeout = {timeout_ms}",
        )
    if dialect in ("mysql", "mariadb"):
        timeout = (
            f"SET SESSION max_statement_time = {timeout_s}"
            if mariadb or dialect == "mariadb"
            else f"SET SESSION max_execution_time = {timeout_ms}"
        )
        return ("SET SESSION TRANSACTION READ ONLY", timeout)
    raise DBConfigError(f"Dialeto não suportado: {dialect!r}. Suportados: {SUPPORTED_DIALECTS}.")


def transaction_statements(dialect: str) -> tuple[str, ...]:
    """Comandos executados no início de cada transação (reforço do modo somente leitura)."""
    if dialect == "postgresql":
        return ("SET TRANSACTION READ ONLY",)
    return ()


def harden_sqlite_url(url: URL) -> URL:
    """Abre arquivos SQLite com `mode=ro`, que não pode ser desfeito por SQL.

    Também evita que um caminho errado crie silenciosamente um banco vazio.
    """
    database = url.database
    if not database or database == ":memory:" or database.startswith("file:"):
        return url
    path = Path(database).expanduser().resolve()
    return URL.create(
        url.drivername,
        database=path.as_uri(),
        query={**url.query, "mode": "ro", "uri": "true"},
    )


TruncationReason = Literal["rows", "bytes"]


def _value_size(value: Any) -> int:
    if isinstance(value, bytes | bytearray | memoryview):
        return len(value)
    return len(str(value).encode("utf-8", errors="replace"))


@dataclass(frozen=True)
class QueryResult:
    columns: tuple[str, ...]
    rows: tuple[tuple[Any, ...], ...]
    truncated: bool
    latency_ms: int
    truncated_reason: TruncationReason | None = None

    @property
    def row_count(self) -> int:
        return len(self.rows)


@dataclass(frozen=True)
class DatabaseInfo:
    dialect: str
    version: str
    url: str


@dataclass(frozen=True)
class WriteProbeResult:
    blocked: bool
    detail: str


class ReadOnlyDatabase:
    """Uma conexão somente leitura com um único banco ativo."""

    def __init__(
        self,
        url: str,
        *,
        timeout_s: float = 30.0,
        max_rows: int = 1000,
        max_response_bytes: int = DEFAULT_MAX_RESPONSE_BYTES,
    ) -> None:
        if timeout_s <= 0 or max_rows <= 0 or max_response_bytes <= 0:
            raise DBConfigError("O timeout e os limites de linhas e bytes devem ser positivos.")
        self._max_response_bytes = max_response_bytes
        self._timeout_s = timeout_s
        self._max_rows = max_rows
        self._is_mariadb: bool | None = None

        try:
            parsed = make_url(url)
        except (sa_exc.ArgumentError, ValueError):
            # `from None` evita que o texto da URL (com senha) apareça no traceback.
            raise DBConfigError("DATABASE_URL inválida.") from None

        self._dialect = parsed.get_backend_name()
        if self._dialect not in SUPPORTED_DIALECTS:
            raise DBConfigError(
                f"Dialeto não suportado: {self._dialect!r}. Suportados: {SUPPORTED_DIALECTS}."
            )
        self._masked_url = parsed.render_as_string(hide_password=True)
        if self._dialect == "sqlite":
            parsed = harden_sqlite_url(parsed)

        self._engine = self._create_engine(parsed)

    @classmethod
    def from_settings(cls, settings: Settings) -> Self:
        if settings.database_url is None:
            raise DBConfigError("DATABASE_URL não configurada. Defina-a no .env.")
        return cls(
            settings.database_url.get_secret_value(),
            timeout_s=settings.db_query_timeout_s,
            max_rows=settings.db_max_rows,
            max_response_bytes=settings.db_max_response_bytes,
        )

    @property
    def dialect(self) -> str:
        return self._dialect

    @property
    def max_rows(self) -> int:
        return self._max_rows

    @property
    def masked_url(self) -> str:
        return self._masked_url

    def _create_engine(self, url: URL) -> Engine:
        kwargs: dict[str, Any] = {"pool_pre_ping": True}
        if self._dialect in ("postgresql", "mysql", "mariadb"):
            kwargs["pool_size"] = 1
            kwargs["max_overflow"] = 0
            kwargs["connect_args"] = {"connect_timeout": _CONNECT_TIMEOUT_S}
        try:
            engine = create_engine(url, **kwargs)
        except sa_exc.NoSuchModuleError:
            raise DBConfigError("Driver do banco não reconhecido na DATABASE_URL.") from None
        except ImportError:
            raise DBConfigError(
                "Driver do banco não instalado. Instale o extra do projeto, "
                "por exemplo `uv sync --extra postgres` ou `--extra mysql`."
            ) from None
        # `checkout` (e não `connect`): a trava é reaplicada a cada uso da conexão do pool,
        # para que um `SET SESSION ... READ WRITE` vindo de SQL não persista entre consultas.
        event.listen(engine, "checkout", self._on_checkout)
        return engine

    def _on_checkout(self, dbapi_connection: Any, _record: Any, _proxy: Any) -> None:
        """Aplica o modo somente leitura e o timeout. Qualquer falha impede o uso da conexão."""
        cursor = dbapi_connection.cursor()
        try:
            if self._dialect in ("mysql", "mariadb") and self._is_mariadb is None:
                cursor.execute("SELECT VERSION()")
                row = cursor.fetchone()
                self._is_mariadb = bool(row) and "mariadb" in str(row[0]).lower()
            mariadb = bool(self._is_mariadb)
            for statement in session_statements(self._dialect, self._timeout_s, mariadb=mariadb):
                cursor.execute(statement)
            dbapi_connection.commit()
        finally:
            cursor.close()

    def execute_readonly(self, sql: str) -> QueryResult:
        """Executa `sql` em uma transação somente leitura, sempre revertida ao final.

        ATENÇÃO: este método NÃO valida o SQL. Ele confia no modo somente leitura do banco,
        no timeout e no limite de linhas. A validação estrutural (Camada 2) deve ocorrer antes.
        Os limites de linhas e de bytes são aplicados na leitura do cursor; `truncated` indica
        se havia mais e `truncated_reason`, qual limite cortou. O limite de bytes vale para a
        resposta devolvida: o driver ainda recebe a linha que o ultrapassa.
        """
        started = time.perf_counter()

        def work(
            conn: Connection,
        ) -> tuple[tuple[str, ...], tuple[tuple[Any, ...], ...], TruncationReason | None]:
            result = conn.exec_driver_sql(
                sql,
                execution_options={"no_parameters": True, "stream_results": True},
            )
            try:
                if not result.returns_rows:
                    return (), (), None
                columns = tuple(result.keys())
                rows: list[tuple[Any, ...]] = []
                size = 0
                reason: TruncationReason | None = None
                while (row := result.fetchone()) is not None:
                    if len(rows) == self._max_rows:
                        reason = "rows"
                        break
                    size += sum(_value_size(value) for value in row)
                    if size > self._max_response_bytes:
                        reason = "bytes"
                        break
                    rows.append(tuple(row))
                return columns, tuple(rows), reason
            finally:
                result.close()

        columns, rows, reason = self.run_readonly(work)

        return QueryResult(
            columns=columns,
            rows=rows,
            truncated=reason is not None,
            latency_ms=round((time.perf_counter() - started) * 1000),
            truncated_reason=reason,
        )

    def run_readonly(self, work: Callable[[Connection], T]) -> T:
        """Executa `work` com uma conexão da trava somente leitura, sempre revertida ao final.

        Aplica a mesma proteção de `execute_readonly` (modo read-only reaplicado, timeout,
        rollback e classificação de erros) a usos como a leitura de metadados. `work` não
        deve fazer commit. Como `execute_readonly`, não valida nenhum SQL emitido por `work`.
        """
        deadline = time.monotonic() + self._timeout_s
        try:
            with self._engine.connect() as conn:
                try:
                    for statement in transaction_statements(self._dialect):
                        conn.exec_driver_sql(statement)
                    if self._dialect == "sqlite":
                        self._set_sqlite_deadline(conn.connection.dbapi_connection, deadline)
                    value = work(conn)
                except BaseException:
                    with contextlib.suppress(Exception):
                        conn.rollback()
                    raise
                finally:
                    if self._dialect == "sqlite":
                        self._set_sqlite_deadline(conn.connection.dbapi_connection, None)
                conn.rollback()
        except DBError:
            raise
        except Exception as exc:
            raise classify_db_error(exc) from None
        return value

    @staticmethod
    def _set_sqlite_deadline(dbapi_connection: Any, deadline: float | None) -> None:
        """O SQLite não tem timeout de consulta; interrompemos via progress handler."""
        raw = cast(Any, dbapi_connection)
        if raw is None:
            return
        if deadline is None:
            raw.set_progress_handler(None, 0)
        else:
            raw.set_progress_handler(
                lambda: int(time.monotonic() > deadline), _SQLITE_PROGRESS_STEPS
            )

    def check_connection(self) -> DatabaseInfo:
        """Conecta e devolve o dialeto e a versão do servidor."""
        result = self.execute_readonly(_VERSION_QUERIES[self._dialect])
        version = str(result.rows[0][0]) if result.rows else "desconhecida"
        return DatabaseInfo(dialect=self._dialect, version=version, url=self.masked_url)

    def verify_write_blocked(self) -> WriteProbeResult:
        """Tenta um `CREATE TABLE` e confirma que o banco o recusa.

        Se a escrita for aceita, tenta remover a tabela de teste e reporta falha de segurança.
        Qualquer outro erro (indisponibilidade, timeout...) é propagado: o teste é inconclusivo.
        """
        try:
            self.execute_readonly(f"CREATE TABLE {_WRITE_PROBE_TABLE} (id INTEGER)")
        except DBAuthorizationError as exc:
            return WriteProbeResult(blocked=True, detail=str(exc))

        with contextlib.suppress(DBError):
            self.execute_readonly(f"DROP TABLE IF EXISTS {_WRITE_PROBE_TABLE}")
        return WriteProbeResult(
            blocked=False,
            detail=f"O banco aceitou um CREATE TABLE. Verifique a tabela {_WRITE_PROBE_TABLE!r}.",
        )

    def dispose(self) -> None:
        self._engine.dispose()

    def __enter__(self) -> Self:
        return self

    def __exit__(self, *_exc: object) -> None:
        self.dispose()
