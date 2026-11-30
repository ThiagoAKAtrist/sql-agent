"""Política do validador: todas as listas e constantes ficam centralizadas aqui.

Os nomes de funções são comparados em maiúsculas. Uma função perigosa nunca é liberada pela
allowlist: a lista de bloqueio sempre vence.
"""

from __future__ import annotations

from sqlglot import exp

# Dialeto do projeto -> dialeto do sqlglot. Qualquer outro valor é UNSUPPORTED_DIALECT.
SQLGLOT_DIALECTS: dict[str, str] = {
    "mysql": "mysql",
    "mariadb": "mysql",
    "postgresql": "postgres",
    "postgres": "postgres",
    "sqlite": "sqlite",
}

# Nomes de tabela diferenciam maiúsculas e minúsculas? (MariaDB/MySQL em Linux: sim.)
# No PostgreSQL, identificadores sem aspas são convertidos para minúsculas antes da busca.
TABLE_NAMES_CASE_SENSITIVE: dict[str, bool] = {"mysql": True, "postgres": True, "sqlite": False}

MAX_SQL_LENGTH = 20_000

# Funções que o sqlglot não conhece (`exp.Anonymous`) só passam se estiverem aqui, por dialeto.
# Falha fechada: dialeto sem entrada, ou com entrada vazia, não libera nenhuma. Preencha
# conscientemente, função a função, e só para dialetos que foram revisados.
DEFAULT_ALLOWED_FUNCTIONS: dict[str, frozenset[str]] = {
    # Revisadas para o MariaDB/MySQL (alvo atual). Todas são de leitura e sem efeito colateral.
    # NOW, SYSDATE e CURTIME dependem do relógio: execuções repetidas podem diferir por isso,
    # o que deve ser considerado na análise de estabilidade (seção 9 do roteiro).
    # Funções que revelam o servidor (como VERSION) estão em SERVER_INFO_FUNCTIONS.
    "mysql": frozenset(
        {
            "NOW",
            "SYSDATE",
            "CURTIME",
            "UNIX_TIMESTAMP",
            "WEEKDAY",
            "YEARWEEK",
            "TIMESTAMPADD",
            "TRUNCATE",
            "FIND_IN_SET",
            "SEC_TO_TIME",
            "JSON_UNQUOTE",
        }
    ),
    "postgres": frozenset(),
    "sqlite": frozenset(),
}

_SEQUENCE_WRITES = {"NEXTVAL", "SETVAL"}

DANGEROUS_FUNCTIONS: dict[str, frozenset[str]] = {
    "mysql": frozenset(
        {
            "LOAD_FILE",
            "SLEEP",
            "BENCHMARK",
            "GET_LOCK",
            "RELEASE_LOCK",
            "RELEASE_ALL_LOCKS",
            "IS_FREE_LOCK",
            "IS_USED_LOCK",
            "MASTER_POS_WAIT",
            "SOURCE_POS_WAIT",
            "MASTER_GTID_WAIT",
            "WAIT_FOR_EXECUTED_GTID_SET",
            "WAIT_UNTIL_SQL_THREAD_AFTER_GTIDS",
            *_SEQUENCE_WRITES,
        }
    ),
    "postgres": frozenset(
        {
            "SET_CONFIG",
            "PG_TERMINATE_BACKEND",
            "PG_CANCEL_BACKEND",
            "PG_NOTIFY",
            "PG_RELOAD_CONF",
            "PG_ROTATE_LOGFILE",
            "PG_FILE_WRITE",
            "PG_STAT_FILE",
            "PG_SWITCH_WAL",
            "PG_PROMOTE",
            "COPY",
            *_SEQUENCE_WRITES,
        }
    ),
    "sqlite": frozenset(
        {
            "LOAD_EXTENSION",
            "READFILE",
            "WRITEFILE",
            "FTS3_TOKENIZER",
            "EDIT",
            "FSDIR",
            "LSMODE",
            "ZIPFILE",
            # Alocam memória arbitrária (negação de serviço).
            "RANDOMBLOB",
            "ZEROBLOB",
        }
    ),
}

# Funções liberadas cujo primeiro argumento é uma unidade de tempo (`TIMESTAMPADD(DAY, 1, x)`).
# O sqlglot lê essa unidade como coluna; na análise de esquema ela é tratada como palavra-chave,
# mas somente se for uma destas unidades. Qualquer outro nome continua sendo uma coluna.
UNIT_FIRST_ARGUMENT_FUNCTIONS: frozenset[str] = frozenset({"TIMESTAMPADD"})
TIME_UNITS: frozenset[str] = frozenset(
    {
        "MICROSECOND",
        "SECOND",
        "MINUTE",
        "HOUR",
        "DAY",
        "WEEK",
        "MONTH",
        "QUARTER",
        "YEAR",
    }
)

# Funções que revelam usuário, banco ou servidor. Proibidas em todos os dialetos, mesmo quando o
# sqlglot as conhece; a allowlist não as libera.
SERVER_INFO_FUNCTIONS: frozenset[str] = frozenset(
    {
        "VERSION",
        "SQLITE_VERSION",
        "SQLITE_SOURCE_ID",
        "USER",
        "CURRENT_USER",
        "SESSION_USER",
        "SYSTEM_USER",
        "CURRENT_ROLE",
        "DATABASE",
        "CURRENT_DATABASE",
        "SCHEMA",
        "CURRENT_SCHEMA",
        "CURRENT_CATALOG",
        "CONNECTION_ID",
        "CURRENT_SETTING",
        "INET_SERVER_ADDR",
        "INET_SERVER_PORT",
        "INET_CLIENT_ADDR",
        "PG_BACKEND_PID",
    }
)

# Prefixos que cobrem famílias inteiras de funções (comparação em maiúsculas).
DANGEROUS_FUNCTION_PREFIXES: dict[str, tuple[str, ...]] = {
    "mysql": ("SYS_",),  # UDFs lib_mysqludf_sys: sys_exec, sys_eval, sys_bineval...
    "postgres": (
        "PG_SLEEP",
        "PG_READ_",
        "PG_LS_",
        "PG_ADVISORY",
        "PG_TRY_ADVISORY",
        "PG_LOGICAL_",
        "PG_REPLICATION_",
        "PG_BACKUP_",
        "PG_CREATE_",
        "PG_DROP_",
        "LO_",
        "DBLINK",
        "QUERY_TO_XML",
        "TABLE_TO_XML",
        "CURSOR_TO_XML",
        "SCHEMA_TO_XML",
        "DATABASE_TO_XML",
    ),
    "sqlite": (),
}

# Nós do AST que nunca podem aparecer em uma consulta de leitura, em qualquer posição
# (inclusive dentro de CTEs e subconsultas). Resolvidos por nome para tolerar versões do sqlglot.
_FORBIDDEN_NODE_NAMES = (
    "Insert",
    "Update",
    "Delete",
    "Merge",
    "Create",
    "Alter",
    "Drop",
    "TruncateTable",
    "Command",
    "Set",
    "SetItem",
    "Use",
    "Show",
    "Describe",
    "Pragma",
    "Attach",
    "Detach",
    "Copy",
    "Transaction",
    "Commit",
    "Rollback",
    "Grant",
    "Revoke",
    "LockingStatement",
    "Kill",
    "Analyze",
    "Declare",
    "Refresh",
    "Cache",
    "Uncache",
    "Comment",
    "Install",
    "LoadData",
    "Export",
    "Summarize",
)

FORBIDDEN_NODE_TYPES: tuple[type[exp.Expression], ...] = (
    exp.DML,
    exp.DDL,
    *(getattr(exp, name) for name in _FORBIDDEN_NODE_NAMES if hasattr(exp, name)),
)

# Variáveis de sessão e parâmetros (`@x`, `@@x`, `$1`, `?`): o SQL é executado sem parâmetros.
VARIABLE_NODE_TYPES: tuple[type[exp.Expression], ...] = (
    exp.Parameter,
    exp.SessionParameter,
    exp.Placeholder,
)
