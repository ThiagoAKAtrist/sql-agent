"""Validador estrutural de SQL (Camada 2 da seção 7 do roteiro).

Princípios:

- **Falha fechada**: o que não for reconhecido como consulta de leitura segura é rejeitado.
  Erro de parse, nó inesperado, dialeto desconhecido ou falha interna nunca aprovam.
- **Sem regex como barreira**: as decisões vêm do tokenizer e do AST do sqlglot. Texto dentro
  de literais não é código (`SELECT 'DROP TABLE x'` é válido).
- Esta camada é independente: o banco (conta só com `SELECT` + sessão read-only) continua
  sendo a última trava, e este validador NÃO executa nada.

Regras de maiúsculas e minúsculas na validação contra o esquema:

- **Tabelas** diferenciam maiúsculas e minúsculas no MariaDB/MySQL (Linux). No PostgreSQL,
  identificadores sem aspas são convertidos para minúsculas; com aspas, são exatos. No SQLite
  não diferenciam.
- **Colunas** não diferenciam maiúsculas e minúsculas em nenhum dialeto (como MySQL e SQLite).
  No PostgreSQL isso é mais permissivo que o banco, que exigiria aspas em colunas com
  maiúsculas; o banco rejeitará esse caso na execução.
- Aliases são comparados sem diferenciar maiúsculas e minúsculas.
"""

from __future__ import annotations

import logging
import re
from collections.abc import Callable, Collection, Iterator
from contextlib import contextmanager

import sqlglot
from sqlglot import exp
from sqlglot.dialects.dialect import Dialect
from sqlglot.errors import ErrorLevel, OptimizeError, SqlglotError, UnsupportedError
from sqlglot.optimizer.qualify import qualify
from sqlglot.optimizer.scope import Scope, traverse_scope
from sqlglot.schema import MappingSchema
from sqlglot.tokens import Token, TokenType

from sql_agent.schema.models import SchemaSnapshot, Table
from sql_agent.validation.access import AccessPolicy
from sql_agent.validation.codes import Rejection, RejectionCode, ValidationResult
from sql_agent.validation.policy import (
    DANGEROUS_FUNCTION_PREFIXES,
    DANGEROUS_FUNCTIONS,
    DEFAULT_ALLOWED_FUNCTIONS,
    FORBIDDEN_NODE_TYPES,
    MAX_SQL_LENGTH,
    SERVER_INFO_FUNCTIONS,
    SQLGLOT_DIALECTS,
    TABLE_NAMES_CASE_SENSITIVE,
    TIME_UNITS,
    UNIT_FIRST_ARGUMENT_FUNCTIONS,
    VARIABLE_NODE_TYPES,
)

_Adder = Callable[[RejectionCode, str], None]

_TABLE_KEY_PREFIX = "__t"
_DIGITS = re.compile(r"[0-9]+")
# Apenas para extrair o nome citado numa mensagem de erro; não decide nada.
_QUOTED_OR_AFTER_COLON = re.compile(r"'([^']+)'|:\s*(\S+)")
_OUTFILE_WORDS = {"OUTFILE", "DUMPFILE"}


class _Quiet(logging.Filter):
    def filter(self, record: logging.LogRecord) -> bool:
        return False


@contextmanager
def _quiet_sqlglot() -> Iterator[None]:
    """O sqlglot avisa no log ao cair no parser genérico `Command`; nós já rejeitamos isso."""
    logger = logging.getLogger("sqlglot")
    quiet = _Quiet()
    logger.addFilter(quiet)
    try:
        yield
    finally:
        logger.removeFilter(quiet)


def _safe(text: str, limit: int = 60) -> str:
    """Trecho curto e imprimível de um identificador, para mensagens seguras."""
    cleaned = "".join(ch if ch.isprintable() else " " for ch in text)
    cleaned = " ".join(cleaned.split())
    return cleaned if len(cleaned) <= limit else cleaned[: limit - 1] + "…"


def _reject(code: RejectionCode, message: str) -> ValidationResult:
    return ValidationResult(ok=False, rejections=(Rejection(code, message),))


def _unwrap_parentheses(node: exp.Expression) -> exp.Expression:
    """Remove parênteses externos puros: `(SELECT ...)` -> `SELECT ...`."""
    while isinstance(node, exp.Subquery) and not any(
        value for key, value in node.args.items() if key != "this"
    ):
        node = node.this
    return node


def _literal_int(node: exp.Expression | None) -> int | None:
    while isinstance(node, exp.Paren):
        node = node.this
    if isinstance(node, exp.Literal) and not node.is_string and _DIGITS.fullmatch(node.this):
        return int(node.this)
    return None


def _kind_label(node: exp.Expression) -> str:
    raw = str(node.this).split()[0] if isinstance(node, exp.Command) and node.this else ""
    label = raw if raw else type(node).__name__
    return "".join(ch for ch in label.upper() if ch.isalpha() or ch == "_")[:30] or "DESCONHECIDO"


class SqlValidator:
    """Valida uma consulta contra as regras de leitura segura e o esquema autorizado."""

    def __init__(
        self,
        snapshot: SchemaSnapshot,
        dialect: str,
        max_rows: int,
        *,
        allowed_functions: Collection[str] | None = None,
        max_sql_length: int = MAX_SQL_LENGTH,
        access: AccessPolicy | None = None,
    ) -> None:
        if max_rows <= 0:
            raise ValueError("max_rows deve ser positivo.")
        if max_sql_length <= 0:
            raise ValueError("max_sql_length deve ser positivo.")
        self._access = access or AccessPolicy()
        self._access.check_against(snapshot)  # levanta AccessPolicyError
        self._snapshot = snapshot
        self._max_rows = max_rows
        self._max_sql_length = max_sql_length
        # Dialeto desconhecido não levanta aqui: `validate` rejeita (UNSUPPORTED_DIALECT).
        self._read: str | None = SQLGLOT_DIALECTS.get(dialect.strip().lower())
        # `allowed_functions` informado substitui o padrão do dialeto (que pode ser vazio).
        names = (
            allowed_functions
            if allowed_functions is not None
            else DEFAULT_ALLOWED_FUNCTIONS.get(self._read or "", frozenset())
        )
        self._allowed_functions = frozenset(name.upper() for name in names)
        self._case_sensitive = TABLE_NAMES_CASE_SENSITIVE.get(self._read or "", True)

        self._tables = tuple(snapshot.tables)
        self._index: dict[str, int] = {}
        self._ci_index: dict[str, int] = {}
        for position, table in enumerate(self._tables):
            key = table.name if self._case_sensitive else table.name.lower()
            self._index.setdefault(key, position)
            self._ci_index.setdefault(table.name.lower(), position)

    # ------------------------------------------------------------------ API

    def validate(self, sql: str) -> ValidationResult:
        try:
            return self._validate(sql)
        except Exception:
            # Falha fechada: qualquer erro inesperado (inclusive recursão profunda) rejeita.
            return _reject(
                RejectionCode.INTERNAL_ERROR,
                "Não foi possível analisar a consulta com segurança; ela foi rejeitada.",
            )

    # ------------------------------------------------------------ pipeline

    def _validate(self, sql: str) -> ValidationResult:
        read = self._read
        if read is None:
            return _reject(RejectionCode.UNSUPPORTED_DIALECT, "Dialeto de banco não suportado.")
        if not isinstance(sql, str) or not sql.strip():
            return _reject(RejectionCode.PARSE_ERROR, "A consulta está vazia.")
        if len(sql) > self._max_sql_length:
            return _reject(
                RejectionCode.QUERY_TOO_LONG,
                f"A consulta excede o tamanho máximo de {self._max_sql_length} caracteres.",
            )

        try:
            tokens = Dialect.get_or_raise(read).tokenize(sql)
        except Exception:
            return _reject(RejectionCode.PARSE_ERROR, "Sintaxe inválida para o dialeto ativo.")

        command = self._leading_command(tokens, read)
        if command is not None:
            return _reject(
                RejectionCode.NOT_READ_ONLY,
                "Apenas consultas de leitura (SELECT) são permitidas; "
                f"a instrução recebida é {command}.",
            )
        if self._has_comments(sql, tokens):
            return _reject(
                RejectionCode.COMMENT_NOT_ALLOWED,
                "Comentários e texto oculto não são permitidos na consulta.",
            )
        if self._has_multiple_statements(tokens):
            return _reject(
                RejectionCode.MULTIPLE_STATEMENTS,
                "Apenas uma instrução por consulta é permitida.",
            )

        try:
            with _quiet_sqlglot():
                statements = sqlglot.parse(sql, read=read)
        except Exception:
            return self._parse_failure(tokens)
        parsed = [s for s in statements if s is not None]
        if not parsed:
            return _reject(RejectionCode.PARSE_ERROR, "A consulta está vazia.")
        if len(parsed) > 1:
            return _reject(
                RejectionCode.MULTIPLE_STATEMENTS,
                "Apenas uma instrução por consulta é permitida.",
            )

        root = _unwrap_parentheses(parsed[0])

        rejections = self._structure_rejections(root)
        if rejections:
            return ValidationResult(ok=False, rejections=tuple(rejections))

        limit_applied, limit_rejection = self._apply_limit(root)
        if limit_rejection is not None:
            return ValidationResult(ok=False, rejections=(limit_rejection,))

        tables_used, columns_used, rejections = self._analyze_schema(root, read)
        if rejections:
            return ValidationResult(ok=False, rejections=tuple(rejections))

        try:
            # RAISE: nunca descartar em silêncio algo que o dialeto não sabe escrever.
            with _quiet_sqlglot():
                final_sql = root.sql(dialect=read, unsupported_level=ErrorLevel.RAISE)
        except UnsupportedError:
            return _reject(
                RejectionCode.PARSE_ERROR,
                "A consulta usa um recurso que o dialeto ativo não suporta.",
            )
        recheck = self._recheck(final_sql, read)
        if recheck:
            return ValidationResult(ok=False, rejections=tuple(recheck))

        return ValidationResult(
            ok=True,
            sql=final_sql,
            tables_used=tables_used,
            columns_used=columns_used,
            limit_applied=limit_applied,
        )

    # ------------------------------------------------------- tokenizer

    @staticmethod
    def _leading_command(tokens: list[Token], read: str) -> str | None:
        """Instruções que começam com um token de comando (CALL, LOCK TABLES, REPLACE, ...).

        O tokenizer engole o resto dessas instruções como uma única string com posições que
        não correspondem ao texto, o que quebraria a detecção de comentários. Elas nunca são
        consultas de leitura, então são rejeitadas aqui, pelo tipo do token.
        """
        commands = set(getattr(Dialect.get_or_raise(read).tokenizer_class, "COMMANDS", ()))
        commands |= {TokenType.COMMAND, TokenType.REPLACE}
        for index, token in enumerate(tokens):
            starts_statement = index == 0 or tokens[index - 1].token_type == TokenType.SEMICOLON
            if starts_statement and token.token_type in commands:
                label = "".join(ch for ch in token.text.upper().split()[0] if ch.isalpha())
                return label or "DESCONHECIDO"
        return None

    @staticmethod
    def _has_comments(sql: str, tokens: list[Token]) -> bool:
        """Qualquer texto não coberto por tokens (além de espaços) é comentário ou lixo.

        Detectar pelo tokenizer evita acusar `--` ou `#` dentro de literais e captura
        `/*! ... */` e `/*+ ... */`, que o parser descartaria sem avisar.
        """
        if any(token.comments for token in tokens):
            return True
        covered = bytearray(len(sql))
        for token in tokens:
            for position in range(max(token.start, 0), min(token.end, len(sql) - 1) + 1):
                covered[position] = 1
        return any(not covered[i] and not ch.isspace() for i, ch in enumerate(sql))

    @staticmethod
    def _has_multiple_statements(tokens: list[Token]) -> bool:
        types = [token.token_type for token in tokens]
        while types and types[-1] == TokenType.SEMICOLON:
            types.pop()
        return TokenType.SEMICOLON in types

    @staticmethod
    def _parse_failure(tokens: list[Token]) -> ValidationResult:
        # Apoio ao diagnóstico: `INTO OUTFILE`/`INTO DUMPFILE` não é aceito pelo parser.
        for current, following in zip(tokens, tokens[1:], strict=False):
            if current.token_type == TokenType.INTO and following.text.upper() in _OUTFILE_WORDS:
                return _reject(
                    RejectionCode.FORBIDDEN_CLAUSE,
                    "SELECT ... INTO OUTFILE/DUMPFILE não é permitido.",
                )
        return _reject(RejectionCode.PARSE_ERROR, "Sintaxe inválida para o dialeto ativo.")

    # ------------------------------------------------------- estrutura

    def _structure_rejections(self, root: exp.Expression) -> list[Rejection]:
        base = root
        while isinstance(base, exp.Subquery):
            base = base.this
        if not isinstance(base, exp.Select | exp.SetOperation):
            return [
                Rejection(
                    RejectionCode.NOT_READ_ONLY,
                    "Apenas consultas de leitura (SELECT) são permitidas; "
                    f"a instrução recebida é {_kind_label(root)}.",
                )
            ]

        found: dict[tuple[RejectionCode, str], Rejection] = {}

        def add(code: RejectionCode, message: str) -> None:
            found.setdefault((code, message), Rejection(code, message))

        for node in root.walk():
            if isinstance(node, FORBIDDEN_NODE_TYPES):
                add(
                    RejectionCode.NOT_READ_ONLY,
                    f"Operação de escrita ou administrativa não permitida: {_kind_label(node)}.",
                )
            elif isinstance(node, exp.Into):
                add(RejectionCode.FORBIDDEN_CLAUSE, "SELECT ... INTO não é permitido.")
            elif isinstance(node, exp.Lock):
                add(
                    RejectionCode.FORBIDDEN_CLAUSE,
                    "Bloqueio de linhas (FOR UPDATE/SHARE, LOCK IN SHARE MODE) não é permitido.",
                )
            elif isinstance(node, VARIABLE_NODE_TYPES):
                add(
                    RejectionCode.FORBIDDEN_CLAUSE,
                    "Variáveis de sessão e parâmetros não são permitidos.",
                )
            elif isinstance(node, exp.Table) and not isinstance(node.this, exp.Identifier):
                add(
                    RejectionCode.FORBIDDEN_CLAUSE,
                    "Funções ou expressões no lugar de uma tabela não são permitidas.",
                )
            if isinstance(node, exp.Func):
                self._check_function(node, add)
        return list(found.values())

    def _check_function(self, node: exp.Func, add: _Adder) -> None:
        assert self._read is not None
        if isinstance(node, exp.Anonymous | exp.AnonymousAggFunc):
            name = node.name.upper()
            anonymous = True
        else:
            name = str(node.sql_name()).upper()  # type: ignore[no-untyped-call]
            anonymous = False

        if self._is_dangerous(name) or name in SERVER_INFO_FUNCTIONS:
            add(RejectionCode.FORBIDDEN_FUNCTION, f"Função não permitida: {_safe(name)}.")
        elif anonymous and name not in self._allowed_functions:
            add(
                RejectionCode.UNKNOWN_FUNCTION,
                f"Função desconhecida ou não autorizada: {_safe(name)}.",
            )

    def _is_dangerous(self, name: str) -> bool:
        assert self._read is not None
        if name in DANGEROUS_FUNCTIONS[self._read]:
            return True
        return name.startswith(DANGEROUS_FUNCTION_PREFIXES[self._read])

    def _recheck(self, final_sql: str, read: str) -> list[Rejection]:
        """Reanalisa o SQL gerado: o que será executado também precisa ser seguro."""
        try:
            with _quiet_sqlglot():
                statements = [s for s in sqlglot.parse(final_sql, read=read) if s is not None]
        except Exception:
            return [Rejection(RejectionCode.PARSE_ERROR, "O SQL final gerado é inválido.")]
        if len(statements) != 1:
            return [Rejection(RejectionCode.MULTIPLE_STATEMENTS, "O SQL final gerado é inválido.")]
        reparsed = _unwrap_parentheses(statements[0])
        problems = self._structure_rejections(reparsed)
        if not problems and reparsed.args.get("limit") is None:
            problems.append(
                Rejection(RejectionCode.INVALID_LIMIT, "O SQL final não possui limite de linhas.")
            )
        return problems

    # ---------------------------------------------------------- esquema

    def _analyze_schema(
        self, root: exp.Expression, read: str
    ) -> tuple[tuple[str, ...], tuple[str, ...], list[Rejection]]:
        """Resolve tabelas e colunas contra o snapshot.

        Trabalha numa cópia: cada tabela real vira uma chave sintética (`__t<i>`) mantendo o
        nome original como alias, e identificadores são reduzidos a minúsculas. Assim o
        `qualify` do sqlglot resolve colunas (aliases, `*`, subconsultas, CTEs) sem depender das
        regras de maiúsculas de cada dialeto. O SQL de saída vem da árvore original.
        """
        work = root.copy()
        rejections: dict[tuple[RejectionCode, str], Rejection] = {}

        def reject(code: RejectionCode, message: str) -> None:
            rejections.setdefault((code, message), Rejection(code, message))

        try:
            scopes = traverse_scope(work)
        except SqlglotError:
            return (), (), [self._unresolvable()]

        classified: set[int] = set()
        used: dict[int, str] = {}
        for scope in scopes:
            for node in scope.tables:
                classified.add(id(node))
                source = scope.sources.get(node.alias_or_name)
                if isinstance(source, Scope) and not node.db:
                    continue  # referência a CTE; o corpo da CTE tem o seu próprio escopo
                position = self._resolve_table(node, reject)
                alias = node.args.get("alias")
                if position is not None and alias is not None and alias.args.get("columns"):
                    # `FROM t AS a(x, y)` renomeia colunas pela ordem física, que o snapshot não
                    # guarda: esconderia qual coluna está sendo lida.
                    reject(
                        RejectionCode.FORBIDDEN_CLAUSE,
                        "Renomear colunas no alias de uma tabela não é permitido.",
                    )
                if position is not None:
                    used[position] = f"{_TABLE_KEY_PREFIX}{position}"
                    self._rewrite_table(node, used[position])

        for node in work.find_all(exp.Table):
            if id(node) not in classified:
                reject(RejectionCode.UNKNOWN_TABLE, "Referência de tabela não reconhecida.")
        if rejections:
            return (), (), list(rejections.values())

        self._mark_time_units(work)
        for identifier in work.find_all(exp.Identifier):
            identifier.set("this", identifier.name.lower())

        schema = MappingSchema(
            {
                key: {column.name.lower(): "TEXT" for column in self._tables[position].columns}
                for position, key in used.items()
            },
            dialect=read,
            normalize=False,
        )
        try:
            qualified = qualify(
                work,
                dialect=read,
                schema=schema,
                infer_schema=False,
                validate_qualify_columns=True,
                quote_identifiers=False,
                identify=False,
            )
            denied = self._access_rejections(qualified, used)
            if denied:
                return (), (), denied
            columns = self._collect_columns(qualified, used)
        except OptimizeError as error:
            return (), (), [Rejection(RejectionCode.UNKNOWN_COLUMN, self._column_message(error))]
        except SqlglotError:
            return (), (), [self._unresolvable()]

        tables_used = sorted((self._tables[p].name for p in used), key=lambda n: (n.lower(), n))
        return tuple(tables_used), columns, []

    def _access_rejections(
        self, qualified: exp.Expression, used: dict[int, str]
    ) -> list[Rejection]:
        """Rejeita qualquer leitura de coluna bloqueada, em qualquer posição da consulta.

        Todo acesso a dados de uma tabela base passa por um nó `Column` qualificado por um
        alias dela, ou por uma forma que o `qualify` não expande (`*`, `NATURAL JOIN`, linha
        inteira). Na dúvida, bloqueia: aliases repetidos somam as tabelas possíveis.
        """
        blocked: dict[int, set[str]] = {}
        for position in used:
            table = self._tables[position]
            blocked[position] = {
                c.name.lower()
                for c in table.columns
                if self._access.blocks_column(table.name, c.name)
            }
        if not any(blocked.values()):
            return []

        by_key = {key: position for position, key in used.items()}
        aliases: dict[str, set[int]] = {}
        for node in qualified.find_all(exp.Table):
            if node.name in by_key:
                aliases.setdefault(node.alias_or_name.lower(), set()).add(by_key[node.name])

        denied: set[str] = set()

        def deny(position: int, names: Collection[str]) -> None:
            table = self._tables[position]
            denied.update(
                f"{table.name}.{c.name}" for c in table.columns if c.name.lower() in names
            )

        for column in qualified.find_all(exp.Column):
            qualifier = column.table.lower()
            positions = aliases.get(qualifier, set()) if qualifier else set(used)
            for position in positions:
                if isinstance(column.this, exp.Star):
                    deny(position, blocked[position])
                elif column.name.lower() in blocked[position]:
                    deny(position, {column.name.lower()})

        # Formas que leem colunas sem nomeá-las.
        implicit = any(
            not isinstance(star.parent, exp.Column | exp.Count)
            for star in qualified.find_all(exp.Star)
        )
        implicit = implicit or any(
            str(join.args.get("method") or "").upper() == "NATURAL" or join.args.get("using")
            for join in qualified.find_all(exp.Join)
        )
        whole_row = getattr(exp, "TableColumn", None)
        implicit = implicit or (whole_row is not None and qualified.find(whole_row) is not None)
        if implicit:
            for position, names in blocked.items():
                deny(position, names)

        return [
            Rejection(RejectionCode.COLUMN_NOT_AUTHORIZED, f"Coluna não autorizada: {_safe(name)}.")
            for name in sorted(denied)
        ]

    @staticmethod
    def _mark_time_units(work: exp.Expression) -> None:
        """Na cópia de análise, `TIMESTAMPADD(DAY, ...)` deixa de tratar `DAY` como coluna."""
        for function in work.find_all(exp.Anonymous):
            if function.name.upper() not in UNIT_FIRST_ARGUMENT_FUNCTIONS:
                continue
            first = function.expressions[0] if function.expressions else None
            if (
                isinstance(first, exp.Column)
                and not first.table
                and first.name.upper() in TIME_UNITS
            ):
                first.replace(exp.Var(this=first.name.upper()))

    @staticmethod
    def _column_message(error: OptimizeError) -> str:
        """Mensagem em português; o nome citado pelo sqlglot é só um identificador da consulta."""
        text = str(error)
        match = _QUOTED_OR_AFTER_COLON.search(text)
        name = _safe(match.group(1) or match.group(2)) if match else ""
        lowered = text.lower()
        if "ambiguous" in lowered:
            subject = "Coluna ambígua"
        elif "table" in lowered and "column" not in lowered:
            subject = "Tabela ou alias desconhecido"
        else:
            subject = "Coluna não encontrada"
        return f"{subject}: {name}." if name else f"{subject} na consulta."

    @staticmethod
    def _unresolvable() -> Rejection:
        return Rejection(
            RejectionCode.PARSE_ERROR, "Não foi possível analisar a estrutura da consulta."
        )

    def _collect_columns(self, qualified: exp.Expression, used: dict[int, str]) -> tuple[str, ...]:
        by_key = {key: position for position, key in used.items()}
        real_names: dict[int, dict[str, str]] = {}
        names: set[str] = set()
        for scope in traverse_scope(qualified):
            for column in scope.columns:
                source = scope.sources.get(column.table) if column.table else None
                if not isinstance(source, exp.Table):
                    continue  # coluna de CTE/subconsulta: já contada onde nasce
                position = by_key.get(source.name)
                if position is None:
                    continue
                if position not in real_names:
                    real_names[position] = {
                        c.name.lower(): c.name for c in self._tables[position].columns
                    }
                real = real_names[position].get(column.name.lower())
                if real is not None:
                    names.add(real)
        return tuple(sorted(names, key=lambda n: (n.lower(), n)))

    def _identifier_name(self, identifier: exp.Identifier) -> str:
        name = identifier.name
        if self._read == "postgres" and not identifier.args.get("quoted"):
            return name.lower()
        return name

    def _same_database(self, identifier: exp.Identifier) -> bool:
        active = self._snapshot.database
        name = self._identifier_name(identifier)
        return name.lower() == active.lower() if self._read == "sqlite" else name == active

    def _resolve_table(self, node: exp.Table, reject: _Adder) -> int | None:
        identifier = node.this
        if not isinstance(identifier, exp.Identifier):
            reject(RejectionCode.UNKNOWN_TABLE, "Referência de tabela inválida.")
            return None

        qualifier = node.args.get("db")
        if node.args.get("catalog") is not None or (
            isinstance(qualifier, exp.Identifier) and not self._same_database(qualifier)
        ):
            shown = _safe(node.db) if node.db else _safe(node.catalog)
            reject(
                RejectionCode.SCHEMA_NOT_ALLOWED,
                f"Acesso ao esquema '{shown}' não é permitido; use apenas o banco ativo.",
            )
            return None

        name = self._identifier_name(identifier)
        position = self._index.get(name if self._case_sensitive else name.lower())
        if position is None:
            hint = self._ci_index.get(name.lower())
            message = f"Tabela não encontrada: {_safe(name)}."
            if hint is not None and self._case_sensitive:
                message += (
                    f" Existe '{self._tables[hint].name}' "
                    "(nomes de tabela diferenciam maiúsculas e minúsculas)."
                )
            reject(RejectionCode.UNKNOWN_TABLE, message)
            return None

        table: Table = self._tables[position]
        if self._access.blocks_table(table.name):
            reject(RejectionCode.TABLE_NOT_AUTHORIZED, f"Tabela não autorizada: {table.name}.")
            return None
        if not table.available:
            reject(
                RejectionCode.UNKNOWN_TABLE,
                f"A tabela '{table.name}' não está autorizada (metadados indisponíveis).",
            )
            return None
        return position

    @staticmethod
    def _rewrite_table(node: exp.Table, key: str) -> None:
        original = node.alias_or_name
        node.set("this", exp.to_identifier(key))
        node.set("db", None)
        node.set("catalog", None)
        if not node.args.get("alias"):
            node.set("alias", exp.TableAlias(this=exp.to_identifier(original.lower())))

    # ----------------------------------------------------------- limite

    def _apply_limit(self, root: exp.Expression) -> tuple[bool, Rejection | None]:
        """Garante um LIMIT externo <= max_rows. Devolve (houve injeção/redução, rejeição)."""
        invalid = Rejection(
            RejectionCode.INVALID_LIMIT,
            "LIMIT inválido: use um número inteiro não negativo.",
        )
        limit = root.args.get("limit")
        if limit is None:
            root.set("limit", exp.Limit(expression=exp.Literal.number(self._max_rows)))
            return True, None

        if isinstance(limit, exp.Limit):
            if limit.args.get("limit_options") or limit.args.get("expressions"):
                return False, invalid
            value = _literal_int(limit.args.get("expression"))
            if value is None:
                return False, invalid
            if value > self._max_rows:
                limit.set("expression", exp.Literal.number(self._max_rows))
                return True, None
            return False, None

        if isinstance(limit, exp.Fetch):
            options = limit.args.get("limit_options")
            if isinstance(options, exp.LimitOptions) and (
                options.args.get("percent") or options.args.get("with_ties")
            ):
                return False, invalid
            count = limit.args.get("count")
            if count is None:  # FETCH FIRST ROW ONLY = uma linha
                return False, None
            value = _literal_int(count)
            if value is None:
                return False, invalid
            if value > self._max_rows:
                limit.set("count", exp.Literal.number(self._max_rows))
                return True, None
            return False, None

        return False, invalid


def validate_sql(
    sql: str,
    snapshot: SchemaSnapshot,
    dialect: str,
    max_rows: int,
    *,
    access: AccessPolicy | None = None,
) -> ValidationResult:
    """Atalho: valida `sql` contra `snapshot` no `dialect` informado."""
    return SqlValidator(snapshot, dialect, max_rows, access=access).validate(sql)
