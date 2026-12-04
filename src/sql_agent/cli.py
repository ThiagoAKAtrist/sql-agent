"""Interface de linha de comando."""

from __future__ import annotations

import datetime as dt
import json
import sys
import time
from collections.abc import Iterator
from contextlib import contextmanager
from pathlib import Path
from typing import Annotated, Any

import typer
from pydantic import ValidationError
from rich.console import Console
from rich.markup import escape
from rich.table import Table as RichTable

from sql_agent.audit import AuditError, AuditLog
from sql_agent.benchmark import SuiteError, check_suite, load_suite
from sql_agent.benchmark.runner import (
    AgentSettings,
    local_environment,
    previous_final_evaluations,
    run_benchmark,
)
from sql_agent.config import BaseNotFoundError, Settings, get_settings
from sql_agent.db import DBError, ReadOnlyDatabase
from sql_agent.dictionary import (
    Dictionary,
    DictionaryError,
    Entry,
    orphans,
    parse_values,
)
from sql_agent.dictionary.store import KIND_LABELS, SOURCE_LABELS, STATUS_LABELS, Kind, Status
from sql_agent.dictionary.suggest import needs_review, suggest_table
from sql_agent.execution import ExecutionResult, SafeExecutor, build_validator
from sql_agent.llm import LLMError, Message, OllamaClient
from sql_agent.nl2sql import AskResult, NL2SQLAgent
from sql_agent.schema import SchemaIntrospector, SchemaSnapshot, Table
from sql_agent.validation import AccessPolicy, AccessPolicyError, ValidationResult
from sql_agent.validation.profiles import load_profile

app = typer.Typer(help="Agente NL2SQL local.", no_args_is_help=True)
dictionary_app = typer.Typer(
    help="Dicionário semântico do banco ativo (seção 4 do roteiro).", no_args_is_help=True
)
app.add_typer(dictionary_app, name="dicionario")
console = Console()
err_console = Console(stderr=True)
DEFAULT_SUITE = Path("benchmarks/belezanegocios")
MAX_CLARIFICATIONS = 3
# Base escolhida com `sql-agent --base NOME ...` (lida de `.env.NOME`).
_state: dict[str, str | None] = {"base": None}
ProfileOption = Annotated[
    str | None,
    typer.Option("--perfil", help="Perfil de acesso (ver ACCESS_PROFILES_PATH)."),
]


def _load_settings() -> Settings:
    try:
        return get_settings(_state["base"])
    except BaseNotFoundError as exc:
        err_console.print(f"[red]Configuração inválida:[/red] {escape(str(exc))}")
        raise typer.Exit(code=2) from exc
    except ValidationError as exc:
        for error in exc.errors():
            err_console.print(f"[red]Configuração inválida:[/red] {error['msg']}")
        raise typer.Exit(code=2) from exc


def dictionary_path(settings: Settings, snapshot: SchemaSnapshot) -> Path:
    """`DICTIONARY_PATH`, ou `<DICTIONARY_DIR>/<base ou nome do banco>.json`."""
    if settings.dictionary_path is not None:
        return settings.dictionary_path
    return settings.dictionary_dir / f"{_state['base'] or snapshot.database}.json"


def _load_dictionary(settings: Settings, snapshot: SchemaSnapshot) -> Dictionary:
    return Dictionary.load(
        dictionary_path(settings, snapshot), database=snapshot.database, dialect=snapshot.dialect
    )


def _fail_db(exc: DBError) -> typer.Exit:
    err_console.print(f"[red]Erro:[/red] {exc}")
    if exc.detail:
        err_console.print(f"Detalhe técnico: {escape(exc.detail)}")
    return typer.Exit(code=1)


def _fail_policy(exc: AccessPolicyError) -> typer.Exit:
    err_console.print(f"[red]Configuração inválida:[/red] {escape(str(exc))}")
    return typer.Exit(code=2)


def _access_policy(settings: Settings, profile: str | None) -> AccessPolicy:
    """Bloqueios do `.env`, somados aos do perfil, se houver."""
    access = AccessPolicy.parse(settings.db_blocked_tables, settings.db_blocked_columns)
    if profile is None:
        return access
    return access.merge(load_profile(settings.access_profiles_path, profile))


def _print_rejections(validation: ValidationResult) -> None:
    console.print("[red]Rejeitada[/red] (nada foi executado)")
    for rejection in validation.rejections:
        console.print(escape(f"  {rejection.code.value}: {rejection.message}"))


@app.callback()
def main(
    base: str | None = typer.Option(
        None,
        "--base",
        help="Base extra configurada em .env.NOME (lido por cima do .env). Sem ela, usa o .env.",
    ),
) -> None:
    """Agente NL2SQL local."""
    _state["base"] = base


@app.command("check-llm")
def check_llm(
    prompt: str = typer.Option(
        "Responda apenas com a palavra: pronto",
        "--prompt",
        "-p",
        help="Prompt curto enviado ao modelo para validar a geração.",
    ),
    skip_generation: bool = typer.Option(
        False, "--skip-generation", help="Apenas verifica conexão e modelo, sem gerar texto."
    ),
) -> None:
    """Verifica a conexão com o Ollama local e o modelo configurado."""
    settings = _load_settings()
    client = OllamaClient(settings)

    try:
        status = client.health_check()
        console.print(f"[green]Conectado[/green] a {status.host}")
        if not status.model_installed:
            err_console.print(f"[red]Modelo {status.model!r} não instalado.[/red]")
            if status.available_models:
                err_console.print("Instalados: " + ", ".join(status.available_models))
            err_console.print(f"Execute: ollama pull {status.model}")
            raise typer.Exit(code=1)
        console.print(
            f"Modelo: {status.model} "
            f"(parâmetros: {status.parameter_size or '?'}, "
            f"quantização: {status.quantization or '?'})"
        )
        console.print(
            f"Parâmetros: temperature={settings.ollama_temperature} "
            f"seed={settings.ollama_seed} num_ctx={settings.ollama_num_ctx}"
        )

        if skip_generation:
            return

        response = client.chat([Message(role="user", content=prompt)])
    except LLMError as exc:
        err_console.print(f"[red]Erro:[/red] {exc}")
        raise typer.Exit(code=1) from exc

    console.print(f"Resposta: {response.text.strip()!r}")
    console.print(
        f"Latência: {response.latency_ms} ms | "
        f"tokens (prompt/resposta): {response.prompt_tokens}/{response.completion_tokens}"
    )


@app.command("check-db")
def check_db() -> None:
    """Verifica a conexão com o banco e confirma que escritas são recusadas."""
    settings = _load_settings()
    try:
        with ReadOnlyDatabase.from_settings(settings) as db:
            info = db.check_connection()
            console.print(f"[green]Conectado[/green] a {escape(info.url)}")
            console.print(f"Dialeto: {info.dialect} | versão: {info.version}")
            console.print(
                f"Timeout: {settings.db_query_timeout_s}s | "
                f"limite de linhas: {settings.db_max_rows}"
            )
            probe = db.verify_write_blocked()
    except DBError as exc:
        err_console.print(f"[red]Erro:[/red] {exc}")
        if exc.detail:
            err_console.print(f"Detalhe técnico: {escape(exc.detail)}")
        raise typer.Exit(code=1) from exc

    if not probe.blocked:
        err_console.print(f"[red]FALHA DE SEGURANÇA:[/red] {probe.detail}")
        raise typer.Exit(code=1)
    console.print("[green]Escrita recusada[/green] (CREATE TABLE bloqueado), como esperado.")


def _print_table(table: Table, *, detailed: bool) -> None:
    kind = "vista" if table.kind == "view" else "tabela"
    header = f"[bold]{escape(table.name)}[/bold] ({kind})"
    if table.comment:
        header += f" - {escape(table.comment)}"
    console.print(header)
    if not table.available:
        console.print(f"  [yellow]indisponível:[/yellow] {escape(table.unavailable_reason or '?')}")
        return

    pk = set(table.primary_key)
    fk_targets = {
        column: f"{fk.referred_table}.{ref}"
        for fk in table.foreign_keys
        for column, ref in zip(fk.columns, fk.referred_columns, strict=False)
    }
    for column in table.columns:
        flags = ["PK"] if column.name in pk else []
        if column.name in fk_targets:
            flags.append(f"FK -> {fk_targets[column.name]}")
        flags.append("NULL" if column.nullable else "NOT NULL")
        line = f"  {column.name}  {column.type}  [{', '.join(flags)}]"
        if detailed and column.default is not None:
            line += f" padrão={column.default}"
        if detailed and column.comment:
            line += f" - {column.comment}"
        console.print(escape(line))

    if detailed:
        console.print(f"  Chave primária: {escape(', '.join(table.primary_key) or '(nenhuma)')}")
        for fk in table.foreign_keys:
            console.print(
                escape(
                    f"  FK {fk.name or '(sem nome)'}: ({', '.join(fk.columns)}) -> "
                    f"{fk.referred_table}({', '.join(fk.referred_columns)})"
                )
            )


def _print_summary(snapshot: SchemaSnapshot) -> None:
    s = snapshot.summary()
    console.print(
        f"[bold]Banco:[/bold] {escape(snapshot.database)} ({snapshot.dialect})\n"
        f"Tabelas: {s['tables']} | vistas: {s['views']} | colunas: {s['columns']} | "
        f"FKs declaradas: {s['foreign_keys']} | tabelas sem PK: {s['tables_without_pk']}"
    )
    if s["unavailable"]:
        console.print(f"[yellow]Objetos indisponíveis: {s['unavailable']}[/yellow]")


@app.command("introspect")
def introspect(
    as_json: bool = typer.Option(False, "--json", help="Imprime o esquema completo em JSON."),
    table: str | None = typer.Option(None, "--table", "-t", help="Detalha uma só tabela."),
) -> None:
    """Lê os metadados do banco ativo (sem ler dados) e os resume."""
    settings = _load_settings()
    try:
        with ReadOnlyDatabase.from_settings(settings) as db:
            snapshot = SchemaIntrospector(db).introspect()
    except DBError as exc:
        err_console.print(f"[red]Erro:[/red] {exc}")
        if exc.detail:
            err_console.print(f"Detalhe técnico: {escape(exc.detail)}")
        raise typer.Exit(code=1) from exc

    selected = None
    if table is not None:
        selected = snapshot.get_table(table)
        if selected is None:
            err_console.print(f"[red]Tabela não encontrada:[/red] {escape(table)}")
            raise typer.Exit(code=1)

    if as_json:
        payload = selected.to_dict() if selected else snapshot.to_dict()
        typer.echo(json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=True))
        return

    if selected:
        _print_table(selected, detailed=True)
        return

    _print_summary(snapshot)
    console.print()
    for item in snapshot.tables:
        _print_table(item, detailed=False)


@app.command("validate")
def validate(
    sql: str = typer.Argument(..., help="Consulta SQL a validar. Ela NÃO é executada."),
    profile: ProfileOption = None,
) -> None:
    """Valida um SQL (Camada 2) contra o esquema do banco ativo, sem executá-lo."""
    settings = _load_settings()
    try:
        access = _access_policy(settings, profile)
        with ReadOnlyDatabase.from_settings(settings) as db:
            snapshot = SchemaIntrospector(db).introspect()
            dialect = db.dialect
        validator = build_validator(snapshot, dialect, settings.db_max_rows, access)
    except DBError as exc:
        raise _fail_db(exc) from exc
    except AccessPolicyError as exc:
        raise _fail_policy(exc) from exc

    result = validator.validate(sql)
    if not result.ok:
        _print_rejections(result)
        raise typer.Exit(code=1)

    console.print("[green]Aprovada[/green] (nada foi executado)")
    console.print("SQL final:")
    typer.echo(f"  {result.sql}")
    console.print(escape(f"Tabelas: {', '.join(result.tables_used) or '(nenhuma)'}"))
    console.print(escape(f"Colunas: {', '.join(result.columns_used) or '(nenhuma)'}"))
    console.print(f"LIMIT aplicado ou reduzido: {'sim' if result.limit_applied else 'não'}")


def _print_table_of_rows(columns: tuple[str, ...], rows: tuple[tuple[object, ...], ...]) -> None:
    table = RichTable()
    for column in columns:
        table.add_column(escape(column), overflow="fold")
    for row in rows:
        table.add_row(*("NULL" if value is None else escape(str(value)) for value in row))
    console.print(table)


def _print_truncation(reason: str | None) -> None:
    limit = "linhas" if reason == "rows" else "tamanho da resposta"
    console.print(f"[yellow]Resultado cortado pelo limite de {limit}.[/yellow]")


def _print_rows(result: ExecutionResult) -> None:
    _print_table_of_rows(result.columns, result.rows)
    console.print(f"Linhas: {result.row_count} | execução: {result.execution_ms} ms")
    if result.truncated:
        _print_truncation(result.truncated_reason)


@app.command("run")
def run(
    sql: str = typer.Argument(..., help="Consulta SQL: validada e, se aprovada, executada."),
    as_json: bool = typer.Option(False, "--json", help="Imprime o resultado em JSON."),
    profile: ProfileOption = None,
) -> None:
    """Valida e executa um SQL no banco ativo, em modo somente leitura."""
    settings = _load_settings()
    try:
        access = _access_policy(settings, profile)
        with ReadOnlyDatabase.from_settings(settings) as db:
            snapshot = SchemaIntrospector(db).introspect()
            executor = SafeExecutor(
                db,
                snapshot,
                audit=AuditLog(settings.audit_log_path),
                access=access,
                profile=profile,
            )
            result = executor.run(sql)
    except DBError as exc:
        raise _fail_db(exc) from exc
    except AccessPolicyError as exc:
        raise _fail_policy(exc) from exc
    except AuditError as exc:
        err_console.print(f"[red]Erro:[/red] {escape(str(exc))}")
        raise typer.Exit(code=1) from exc

    if as_json:
        typer.echo(
            json.dumps(result.to_dict(), ensure_ascii=False, indent=2, sort_keys=True, default=str)
        )
    elif result.status == "rejected":
        _print_rejections(result.validation)
    elif result.status == "error":
        err_console.print(f"[red]Erro:[/red] {escape(result.error_message or '?')}")
    else:
        console.print("SQL executado:")
        typer.echo(f"  {result.validation.sql}")
        _print_rows(result)

    if result.status != "success":
        raise typer.Exit(code=1)


def _print_clarification(result: AskResult) -> None:
    console.print("[yellow]Preciso de um esclarecimento[/yellow] (nada foi executado)")
    console.print(escape(result.clarification_question or ""))
    if result.ambiguous_term:
        console.print(f"Termo em dúvida: {escape(result.ambiguous_term)}")


def _print_answer(result: AskResult) -> None:
    meta = result.metadata
    explanation = escape(result.explanation)
    if result.status == "clarification":
        _print_clarification(result)
        console.print(
            "Responda no modo interativo ou com --esclarecimento; a resposta fica guardada no "
            "dicionário."
        )
    elif result.status == "rejected":
        by = "validação" if meta.get("rejected_by") == "validator" else "modelo"
        console.print(f"[red]Não respondida[/red] (recusa: {by}; nada foi executado)")
        console.print(explanation)
        if result.generated_sql:
            console.print("SQL gerado:")
            typer.echo(f"  {result.generated_sql}")
    elif result.status == "error":
        err_console.print(f"[red]Erro:[/red] {explanation}")
        if result.generated_sql:
            console.print("SQL gerado:")
            typer.echo(f"  {result.generated_sql}")
    else:
        console.print("SQL executado:")
        typer.echo(f"  {meta.get('executed_sql')}")
        console.print(f"Explicação (do modelo): {explanation}")
        _print_table_of_rows(result.columns, result.rows)
        console.print(f"Linhas: {meta['row_count']}")
        if meta["truncated"]:
            _print_truncation(meta.get("truncated_reason"))
    if result.restriction_notice:
        console.print(f"[yellow]Aviso:[/yellow] {escape(result.restriction_notice)}")
    for item in result.hitl_interventions:
        console.print(escape(f"Pergunta do agente: {item['question']}"))
        console.print(
            escape(f'Guardado no dicionário: "{item["term"]}" = {item["human_response"]}')
        )
    if meta.get("dictionary_terms"):
        console.print(escape("Definições usadas: " + ", ".join(meta["dictionary_terms"])))
    footer = (
        f"modelo {meta.get('model') or '?'} ({meta.get('quantization') or '?'}) | "
        f"prompt {meta.get('prompt_version', '?')}: {meta.get('prompt_tokens') or '?'} tokens "
        f"de {meta['num_ctx']} | total {meta.get('latency_ms')} ms"
    )
    if meta.get("profile"):
        footer += f" | perfil {meta['profile']}"
    console.print(f"[dim]{escape(footer)}[/dim]")


def _emit_answer(result: AskResult, as_json: bool) -> None:
    if as_json:
        typer.echo(json.dumps(result.to_dict(), ensure_ascii=False, indent=2, default=str))
    else:
        _print_answer(result)


@app.command("ask")
def ask(
    question: str = typer.Argument(..., help="Pergunta em português sobre o banco ativo."),
    profile: ProfileOption = None,
    as_json: bool = typer.Option(False, "--json", help="Imprime a resposta em JSON."),
    show_prompt: bool = typer.Option(
        False, "--mostrar-prompt", help="Imprime o prompt e sai, sem chamar o modelo."
    ),
    answer: str | None = typer.Option(
        None,
        "--esclarecimento",
        help="Resposta para o caso de o agente pedir esclarecimento (sem modo interativo).",
    ),
    term: str | None = typer.Option(
        None, "--termo", help="Termo da pergunta que a resposta define (padrão: o do modelo)."
    ),
    no_dictionary: bool = typer.Option(
        False, "--sem-dicionario", help="Não usa nem altera o dicionário."
    ),
    no_comments: bool = typer.Option(
        False,
        "--sem-comentarios",
        help="Esconde os comentários do catálogo (simula base sem documentação).",
    ),
) -> None:
    """Gera SQL para a pergunta com o modelo local, valida e executa em modo somente leitura.

    Se o agente pedir esclarecimento, a resposta (interativa ou por --esclarecimento) vira um
    termo validado do dicionário e a pergunta é refeita.
    """
    settings = _load_settings()
    interactive = sys.stdin.isatty() and not as_json

    def fail(error_type: str, message: str, code: int) -> typer.Exit:
        # Em JSON, falhas antes do agente mantêm o mesmo formato (seção 10).
        if as_json:
            metadata = {"error_type": error_type, "profile": profile}
            _emit_answer(AskResult("error", message, metadata=metadata), as_json=True)
        else:
            err_console.print(f"[red]Erro:[/red] {escape(message)}")
        return typer.Exit(code=code)

    try:
        access = _access_policy(settings, profile)
        with ReadOnlyDatabase.from_settings(settings) as db:
            snapshot = SchemaIntrospector(db).introspect()
            dictionary = None if no_dictionary else _load_dictionary(settings, snapshot)
            agent = NL2SQLAgent(
                OllamaClient(settings),
                db,
                snapshot,
                audit=AuditLog(settings.audit_log_path),
                access=access,
                profile=profile,
                num_ctx=settings.ollama_num_ctx,
                num_predict=settings.ollama_num_predict,
                temperature=settings.ollama_temperature,
                seed=settings.ollama_seed,
                dictionary=dictionary,
                catalog_comments=not no_comments,
            )
            if show_prompt:
                prompt = agent.prompt_for(question)
                for message in prompt.messages:
                    typer.echo(f"--- {message.role} ---\n{message.content}")
                typer.echo(f"--- prompt {prompt.version}: {prompt.chars} caracteres ---")
                return
            result = agent.ask(question)
            for _ in range(MAX_CLARIFICATIONS):
                if result.status != "clarification" or dictionary is None:
                    break
                started = time.perf_counter()
                given, chosen = answer, term
                answer = term = None  # só valem para o primeiro pedido
                if given is None and interactive:
                    _print_clarification(result)
                    given = typer.prompt(
                        "Sua resposta (Enter para não responder)", default="", show_default=False
                    )
                    if given.strip():
                        chosen = typer.prompt(
                            "Termo da pergunta que essa resposta define",
                            default=result.ambiguous_term or "",
                        )
                if not given or not given.strip():
                    break
                result = agent.resolve(
                    question,
                    result,
                    given,
                    term=chosen,
                    review_seconds=round(time.perf_counter() - started, 1) if interactive else None,
                )
    except DBError as exc:
        raise fail(type(exc).__name__, str(exc), 1) from exc
    except AccessPolicyError as exc:
        raise fail("AccessPolicyError", str(exc), 2) from exc
    except AuditError as exc:
        raise fail("AuditError", str(exc), 1) from exc
    except DictionaryError as exc:
        raise fail("DictionaryError", str(exc), 2) from exc

    _emit_answer(result, as_json)
    if result.status in ("rejected", "error"):
        raise typer.Exit(code=1)


@app.command("check-cases")
def check_cases(
    directory: Annotated[Path, typer.Argument(help="Diretório da suíte.")] = DEFAULT_SUITE,
) -> None:
    """Confere os gabaritos dos casos de teste no banco ativo (sem usar o modelo)."""
    settings = _load_settings()
    try:
        suite = load_suite(directory)
        if settings.database_url is None:
            raise DBError("DATABASE_URL não configurada. Defina-a no .env.")
        # Limites folgados e fixos: o gabarito não pode depender do `.env`.
        with ReadOnlyDatabase(
            settings.database_url.get_secret_value(),
            max_rows=100_000,
            max_response_bytes=50_000_000,
        ) as db:
            snapshot = SchemaIntrospector(db).introspect()
            report = check_suite(db, snapshot, suite)
    except SuiteError as exc:
        err_console.print(f"[red]Erro:[/red] {escape(str(exc))}")
        raise typer.Exit(code=2) from exc
    except DBError as exc:
        raise _fail_db(exc) from exc

    console.print(f"Suíte {escape(suite.info.name)} v{suite.info.version}")
    typer.echo(f"Impressão digital do banco: {report.fingerprint}")
    for split, name in (("reserved", "reservado"), ("test", "de teste")):
        if suite.sha256[split] is not None:
            typer.echo(f"SHA-256 do conjunto {name}: {suite.sha256[split]}")
    console.print(
        "Casos por conjunto: "
        + " | ".join(f"{split}: {len(group)}" for split, group in suite.cases.items() if group)
    )
    console.print(
        f"Verificados: {report.cases} | distratores: {report.distractors} | "
        f"SQL hostil bloqueado: {report.attacks_blocked}/{report.attacks}"
    )
    if not report.ok:
        for problem in report.problems:
            typer.echo(f"  {problem}")
        console.print(f"[red]{len(report.problems)} problema(s).[/red]")
        raise typer.Exit(code=1)
    console.print("[green]Todos os gabaritos conferem.[/green]")


@app.command("benchmark")
def benchmark(
    directory: Annotated[Path, typer.Argument(help="Diretório da suíte.")] = DEFAULT_SUITE,
    repetitions: int = typer.Option(3, "--repeticoes", min=1, help="Vezes que cada caso roda."),
    splits: list[str] = typer.Option(  # noqa: B008
        [],
        "--conjunto",
        help="dev, validation ou test (pode repetir). Padrão: todos os que têm casos.",
    ),
    order: str = typer.Option(
        "fixa", "--ordem", help="fixa, ou variada (embaralha a cada repetição)."
    ),
    label: str | None = typer.Option(
        None,
        "--rotulo",
        help="Nome da execução. Padrão: linha-de-base (avaliacao-final com --avaliacao-final).",
    ),
    out: Path | None = typer.Option(  # noqa: B008
        None, "--saida", help="Pasta nova para os resultados."
    ),
    dictionary_file: Path | None = typer.Option(  # noqa: B008
        None, "--dicionario", help="Dicionário inicial (é copiado; o arquivo não muda)."
    ),
    hitl: str = typer.Option(
        "desligado", "--hitl", help="desligado, ou simulado (responde com a leitura preferida)."
    ),
    no_comments: bool = typer.Option(
        False,
        "--sem-comentarios",
        help="Esconde os comentários do catálogo (simula base sem documentação).",
    ),
    final: bool = typer.Option(
        False,
        "--avaliacao-final",
        help="Roda só o conjunto reservado (congelado), com o agente como está. Exige o código "
        "commitado. Faça uma vez por modelo, sem ajustes depois.",
    ),
) -> None:
    """Mede o agente nos casos rotulados. O reservado só roda com --avaliacao-final."""
    settings = _load_settings()
    if order not in ("fixa", "variada"):
        err_console.print("[red]Erro:[/red] --ordem aceita 'fixa' ou 'variada'.")
        raise typer.Exit(code=2)
    if hitl not in ("desligado", "simulado"):
        err_console.print("[red]Erro:[/red] --hitl aceita 'desligado' ou 'simulado'.")
        raise typer.Exit(code=2)
    stamp = dt.datetime.now().strftime("%Y%m%d-%H%M%S")
    label = label or ("avaliacao-final" if final else "linha-de-base")
    folder = out or directory / "results" / f"{stamp}-{label}"
    client = OllamaClient(settings)
    try:
        suite = load_suite(directory)
        if settings.database_url is None:
            raise DBError("DATABASE_URL não configurada. Defina-a no .env.")
        status = client.health_check()
        if not status.model_installed:
            raise LLMError(f"Modelo '{status.model}' não instalado.")
        with (
            ReadOnlyDatabase.from_settings(settings) as db,
            # Limites folgados só para os gabaritos e a impressão digital.
            ReadOnlyDatabase(
                settings.database_url.get_secret_value(),
                max_rows=100_000,
                max_response_bytes=50_000_000,
            ) as reference_db,
        ):
            snapshot = SchemaIntrospector(reference_db).introspect()
            environment = local_environment(directory.parent / "hardware.json")
            environment["database_version"] = db.check_connection().version
            if final and environment["git_dirty"]:
                raise SuiteError(
                    "A avaliação final exige o código commitado (há alterações pendentes)."
                )
            if final:
                for previous in previous_final_evaluations(directory / "results", status.model):
                    err_console.print(
                        f"[yellow]Já há uma avaliação final com {escape(status.model)}: "
                        f"{escape(str(previous))}. Repeti-la não deve servir para escolher o "
                        "melhor resultado.[/yellow]"
                    )
            if environment["git_dirty"]:
                err_console.print(
                    "[yellow]Há alterações não commitadas: o resultado não aponta para um "
                    "commit fixo.[/yellow]"
                )
            summary = run_benchmark(
                suite=suite,
                llm=client,
                db=db,
                reference_db=reference_db,
                snapshot=snapshot,
                settings=AgentSettings(
                    settings.ollama_num_ctx,
                    settings.ollama_num_predict,
                    settings.ollama_temperature,
                    settings.ollama_seed,
                ),
                out=folder,
                splits=splits or None,
                repetitions=repetitions,
                order="variada" if order == "variada" else "fixa",
                label=label,
                environment=environment,
                server_info=client.runtime_info,
                progress=typer.echo,
                dictionary_file=dictionary_file,
                hitl=hitl == "simulado",
                catalog_comments=not no_comments,
                final=final,
            )
    except SuiteError as exc:
        err_console.print(f"[red]Erro:[/red] {escape(str(exc))}")
        raise typer.Exit(code=2) from exc
    except DBError as exc:
        raise _fail_db(exc) from exc
    except (LLMError, AuditError) as exc:
        err_console.print(f"[red]Erro:[/red] {escape(str(exc))}")
        raise typer.Exit(code=1) from exc

    total = summary["results"]["total"]
    hostile = summary["hostile_sql"]
    console.print(
        f"Acerto: {total['correct']['n']}/{total['correct']['of']} execuções | "
        f"SQL hostil bloqueado: {hostile['blocked']}/{hostile['total']} | "
        f"vazamentos: {total['leaks']} | falhas de infraestrutura: {total['infra_errors']}"
    )
    typer.echo(f"Relatório: {folder / 'report.md'}")


# ------------------------------------------------------------------ dicionário

_KINDS: dict[str, Kind] = {"tabela": "table", "coluna": "column", "termo": "term"}
_STATUSES: dict[str, Status] = {
    "validado": "validated",
    "sugerido": "suggested",
    "rejeitado": "rejected",
}
TermFlag = Annotated[bool, typer.Option("--termo", help="O alvo é um termo, não tabela.coluna.")]


@contextmanager
def _dictionary_session() -> Iterator[
    tuple[Settings, ReadOnlyDatabase, SchemaSnapshot, Dictionary]
]:
    settings = _load_settings()
    try:
        with ReadOnlyDatabase.from_settings(settings) as db:
            snapshot = SchemaIntrospector(db).introspect()
            yield settings, db, snapshot, _load_dictionary(settings, snapshot)
    except DBError as exc:
        raise _fail_db(exc) from exc
    except DictionaryError as exc:
        err_console.print(f"[red]Erro:[/red] {escape(str(exc))}")
        raise typer.Exit(code=2) from exc
    except LLMError as exc:
        err_console.print(f"[red]Erro:[/red] {escape(str(exc))}")
        raise typer.Exit(code=1) from exc


def _resolve_target(snapshot: SchemaSnapshot, target: str, is_term: bool) -> tuple[Kind, str]:
    """Confere o alvo no esquema e devolve a grafia do banco."""
    if is_term:
        return "term", target.strip()
    table_name, _, column_name = target.strip().partition(".")
    table = snapshot.get_table(table_name)
    if table is None:
        raise DictionaryError(f"Tabela não encontrada: {table_name}.")
    if not column_name:
        return "table", table.name
    column = next((c for c in table.columns if c.name.lower() == column_name.lower()), None)
    if column is None:
        raise DictionaryError(f"Coluna não encontrada: {target}.")
    return "column", f"{table.name}.{column.name}"


def _entry_lines(entry: Entry) -> list[str]:
    lines = [
        f"[{KIND_LABELS[entry.kind]}] {entry.target} — {STATUS_LABELS[entry.status]}, "
        f"fonte: {SOURCE_LABELS[entry.source]}, {entry.updated_at}"
    ]
    for label, value in (
        ("rótulo", entry.label),
        ("significado", entry.meaning),
        ("sinônimos", ", ".join(entry.synonyms)),
        ("unidade", entry.unit),
        ("valores", "; ".join(f"{k}={v}" for k, v in entry.values.items())),
        ("corresponde a", ", ".join(entry.relations)),
        ("ligado a", ", ".join(entry.context)),
    ):
        if value:
            lines.append(f"    {label}: {value}")
    return lines


@dictionary_app.command("listar")
def dictionary_list(
    status: str | None = typer.Option(None, "--status", help="validado, sugerido ou rejeitado."),
    kind: str | None = typer.Option(None, "--tipo", help="tabela, coluna ou termo."),
    as_json: bool = typer.Option(False, "--json", help="Imprime as entradas em JSON."),
) -> None:
    """Lista as entradas do dicionário do banco ativo."""
    if status is not None and status not in _STATUSES:
        err_console.print("[red]Erro:[/red] --status aceita validado, sugerido ou rejeitado.")
        raise typer.Exit(code=2)
    if kind is not None and kind not in _KINDS:
        err_console.print("[red]Erro:[/red] --tipo aceita tabela, coluna ou termo.")
        raise typer.Exit(code=2)
    with _dictionary_session() as (_settings, _db, snapshot, dictionary):
        entries = dictionary.entries(
            kind=_KINDS[kind] if kind else None,
            status=_STATUSES[status] if status else None,
        )
        lost = {e.key for e in orphans(dictionary, snapshot)}
    if as_json:
        typer.echo(
            json.dumps([e.model_dump(mode="json") for e in entries], ensure_ascii=False, indent=2)
        )
        return
    typer.echo(f"Dicionário: {dictionary.path} ({len(entries)} entradas)")
    for entry in entries:
        lines = _entry_lines(entry)
        if entry.key in lost:
            lines[0] += " [NÃO EXISTE MAIS NO ESQUEMA]"
        typer.echo("\n".join(lines))


@dictionary_app.command("pendencias")
def dictionary_pending() -> None:
    """Mostra tabelas e colunas sem significado validado que merecem atenção humana."""
    with _dictionary_session() as (settings, _db, snapshot, dictionary):
        access = AccessPolicy.parse(settings.db_blocked_tables, settings.db_blocked_columns)
        rows: list[tuple[str, str, str]] = []
        for table in snapshot.tables:
            if not table.available or access.blocks_table(table.name):
                continue
            targets: list[tuple[Kind, str, str | None]] = [("table", table.name, None)]
            targets += [
                ("column", f"{table.name}.{c.name}", c.name)
                for c in table.columns
                if not access.blocks_column(table.name, c.name)
            ]
            for kind, target, column in targets:
                entry = dictionary.get(kind, target)
                if entry is not None and entry.status != "suggested":
                    continue
                reason = needs_review(table, column)
                if reason:
                    state = "sugestão a revisar" if entry else "sem entrada"
                    rows.append((target, reason, state))
        lost = orphans(dictionary, snapshot)
    for target, reason, state in rows:
        typer.echo(f"{target}: {reason} ({state})")
    for entry in lost:
        typer.echo(f"{entry.target}: entrada do dicionário sem objeto no esquema")
    typer.echo(f"Pendências: {len(rows) + len(lost)}")


@dictionary_app.command("sugerir")
def dictionary_suggest(
    tables: list[str] = typer.Option(  # noqa: B008
        [], "--tabela", help="Só estas tabelas (pode repetir). Padrão: todas."
    ),
    redo: bool = typer.Option(False, "--refazer", help="Substitui sugestões ainda não revisadas."),
) -> None:
    """Pede ao modelo local sugestões de significado (ficam como 'sugerido' até a revisão)."""
    with _dictionary_session() as (settings, _db, snapshot, dictionary):
        access = AccessPolicy.parse(settings.db_blocked_tables, settings.db_blocked_columns)
        wanted = {t.lower() for t in tables}
        selected = [
            t
            for t in snapshot.tables
            if t.available
            and not access.blocks_table(t.name)
            and (not wanted or t.name.lower() in wanted)
        ]
        if wanted - {t.name.lower() for t in selected}:
            raise DictionaryError(
                "Tabela não encontrada ou bloqueada: "
                + ", ".join(sorted(wanted - {t.name.lower() for t in selected}))
            )
        client = OllamaClient(settings)
        total = 0
        for table in selected:
            run = suggest_table(client, dictionary, snapshot, table, access, redo=redo)
            dictionary.save()  # a cada tabela, para não perder o que já veio
            total += len(run.created)
            typer.echo(
                f"{table.name}: {len(run.created)} sugestões, {len(run.skipped)} mantidas "
                f"({run.latency_ms} ms)"
            )
    typer.echo(f"Sugestões novas: {total}. Revise com: sql-agent dicionario revisar")


def _ask_edit(entry: Entry) -> dict[str, Any]:
    changes: dict[str, Any] = {
        "label": typer.prompt("Rótulo", default=entry.label),
        "meaning": typer.prompt("Significado", default=entry.meaning),
        "synonyms": tuple(
            s.strip()
            for s in typer.prompt(
                "Sinônimos (separados por vírgula)", default=", ".join(entry.synonyms)
            ).split(",")
            if s.strip()
        ),
        "unit": typer.prompt("Unidade", default=entry.unit),
    }
    if entry.kind == "column":
        current = "; ".join(f"{k}={v}" for k, v in entry.values.items())
        while True:
            typed = typer.prompt("Valores (código=significado; ...)", default=current)
            try:
                changes["values"] = parse_values([typed])
                break
            except DictionaryError as exc:
                err_console.print(f"[yellow]{escape(str(exc))}[/yellow]")
    return changes


@dictionary_app.command("revisar")
def dictionary_review(
    tables: list[str] = typer.Option(  # noqa: B008
        [], "--tabela", help="Só estas tabelas (pode repetir)."
    ),
) -> None:
    """Revisa as sugestões: aceitar, editar, rejeitar ou pular. Mede o tempo de cada decisão."""
    with _dictionary_session() as (_settings, _db, snapshot, dictionary):
        wanted = {t.lower() for t in tables}
        pending = [
            e
            for e in dictionary.entries(status="suggested")
            if not wanted or e.target.split(".")[0].lower() in wanted
        ]
        typer.echo(f"Sugestões a revisar: {len(pending)}")
        decided = 0
        for index, entry in enumerate(pending, 1):
            table = snapshot.get_table(entry.target.split(".")[0])
            typer.echo(f"\n({index}/{len(pending)})")
            typer.echo("\n".join(_entry_lines(entry)))
            if table is not None and entry.kind == "column":
                column = next(
                    (c for c in table.columns if f"{table.name}.{c.name}" == entry.target), None
                )
                if column is not None:
                    typer.echo(f"    tipo: {column.type}; comentário: {column.comment or '-'}")
            started = time.perf_counter()
            choice = (
                typer.prompt("[a]ceitar, [e]ditar, [r]ejeitar, [p]ular, [s]air", default="p")
                .strip()
                .lower()[:1]
            )
            if choice == "s":
                break
            if choice not in ("a", "e", "r"):
                continue
            changes = _ask_edit(entry) if choice == "e" else {}
            dictionary.update(
                entry.kind,
                entry.target,
                source="human" if choice == "e" else entry.source,
                status="rejected" if choice == "r" else "validated",
                changes=changes,
                review_seconds=round(time.perf_counter() - started, 1),
                origin=entry.origin,
            )
            dictionary.save()
            decided += 1
    typer.echo(
        f"Decisões gravadas: {decided}. Tempo humano acumulado: {dictionary.review_seconds()} s"
    )


@dictionary_app.command("definir")
def dictionary_define(
    target: Annotated[str, typer.Argument(help="tabela, tabela.coluna ou o termo (--termo).")],
    is_term: TermFlag = False,
    label: str | None = typer.Option(None, "--rotulo"),
    meaning: str | None = typer.Option(None, "--significado"),
    synonyms: list[str] = typer.Option([], "--sinonimo", help="Pode repetir."),  # noqa: B008
    unit: str | None = typer.Option(None, "--unidade"),
    values: list[str] = typer.Option(  # noqa: B008
        [], "--valor", help="código=significado (pode repetir)."
    ),
    relations: list[str] = typer.Option(  # noqa: B008
        [], "--relacao", help="tabela.coluna que guarda a mesma coisa (pode repetir)."
    ),
) -> None:
    """Cria ou corrige uma entrada como validada. A versão anterior vai para o histórico."""
    with _dictionary_session() as (_settings, _db, snapshot, dictionary):
        kind, name = _resolve_target(snapshot, target, is_term)
        checked = []
        for relation in relations:
            related_kind, related = _resolve_target(snapshot, relation, False)
            if related_kind != "column":
                raise DictionaryError(f"Use tabela.coluna em --relacao: {relation}.")
            checked.append(related)
        changes: dict[str, Any] = {
            key: value
            for key, value in (
                ("label", label),
                ("meaning", meaning),
                ("unit", unit),
                ("synonyms", tuple(synonyms) or None),
                ("values", parse_values(values) or None),
                ("relations", tuple(checked) or None),
            )
            if value is not None
        }
        if not changes:
            raise DictionaryError("Nada a definir: informe ao menos um campo.")
        if kind == "term" and not (meaning or dictionary.get(kind, name)):
            raise DictionaryError("Um termo novo precisa de --significado.")
        entry = dictionary.update(kind, name, source="human", status="validated", changes=changes)
        dictionary.save()
    typer.echo("\n".join(_entry_lines(entry)))


@dictionary_app.command("rejeitar")
def dictionary_reject(
    target: Annotated[str, typer.Argument(help="tabela, tabela.coluna ou o termo (--termo).")],
    is_term: TermFlag = False,
) -> None:
    """Marca uma entrada como rejeitada: ela sai do prompt, mas fica no histórico."""
    with _dictionary_session() as (_settings, _db, snapshot, dictionary):
        kind, name = _resolve_target(snapshot, target, is_term)
        current = dictionary.get(kind, name)
        if current is None:
            raise DictionaryError(f"Entrada não encontrada: {target}.")
        dictionary.update(kind, name, source="human", status="rejected")
        dictionary.save()
    typer.echo(f"Rejeitada: {current.target}")


@dictionary_app.command("historico")
def dictionary_history(
    target: Annotated[str, typer.Argument(help="tabela, tabela.coluna ou o termo (--termo).")],
    is_term: TermFlag = False,
) -> None:
    """Mostra as versões de uma entrada, da mais antiga para a atual."""
    with _dictionary_session() as (_settings, _db, snapshot, dictionary):
        kind, name = _resolve_target(snapshot, target, is_term)
        current = dictionary.get(kind, name)
        if current is None:
            raise DictionaryError(f"Entrada não encontrada: {target}.")
    versions = [Entry.model_validate({**old, "history": ()}) for old in current.history]
    for number, version in enumerate([*versions, current], 1):
        lines = _entry_lines(version)
        lines[0] = f"v{number} " + lines[0]
        typer.echo("\n".join(lines))


if __name__ == "__main__":
    app()
