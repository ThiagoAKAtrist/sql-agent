"""Interface de linha de comando."""

from __future__ import annotations

import datetime as dt
import json
from pathlib import Path
from typing import Annotated

import typer
from pydantic import ValidationError
from rich.console import Console
from rich.markup import escape
from rich.table import Table as RichTable

from sql_agent.audit import AuditError, AuditLog
from sql_agent.benchmark import SuiteError, check_suite, load_suite
from sql_agent.benchmark.runner import (
    BENCHMARK_SPLITS,
    AgentSettings,
    local_environment,
    run_benchmark,
)
from sql_agent.config import Settings, get_settings
from sql_agent.db import DBError, ReadOnlyDatabase
from sql_agent.execution import ExecutionResult, SafeExecutor, build_validator
from sql_agent.llm import LLMError, Message, OllamaClient
from sql_agent.nl2sql import AskResult, NL2SQLAgent
from sql_agent.schema import SchemaIntrospector, SchemaSnapshot, Table
from sql_agent.validation import AccessPolicy, AccessPolicyError, ValidationResult
from sql_agent.validation.profiles import load_profile

app = typer.Typer(help="Agente NL2SQL local.", no_args_is_help=True)
console = Console()
err_console = Console(stderr=True)
DEFAULT_SUITE = Path("benchmarks/kibeleza")
ProfileOption = Annotated[
    str | None,
    typer.Option("--perfil", help="Perfil de acesso (ver ACCESS_PROFILES_PATH)."),
]


def _load_settings() -> Settings:
    try:
        return get_settings()
    except ValidationError as exc:
        for error in exc.errors():
            err_console.print(f"[red]Configuração inválida:[/red] {error['msg']}")
        raise typer.Exit(code=2) from exc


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
def main() -> None:
    """Agente NL2SQL local."""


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


def _print_answer(result: AskResult) -> None:
    meta = result.metadata
    explanation = escape(result.explanation)
    if result.status == "clarification":
        console.print("[yellow]Preciso de um esclarecimento[/yellow] (nada foi executado)")
        console.print(escape(result.clarification_question or ""))
        console.print("Refaça a pergunta já com a resposta. Ela ainda não é guardada.")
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
) -> None:
    """Gera SQL para a pergunta com o modelo local, valida e executa em modo somente leitura."""
    settings = _load_settings()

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
            )
            if show_prompt:
                prompt = agent.prompt_for(question)
                for message in prompt.messages:
                    typer.echo(f"--- {message.role} ---\n{message.content}")
                typer.echo(f"--- prompt {prompt.version}: {prompt.chars} caracteres ---")
                return
            result = agent.ask(question)
    except DBError as exc:
        raise fail(type(exc).__name__, str(exc), 1) from exc
    except AccessPolicyError as exc:
        raise fail("AccessPolicyError", str(exc), 2) from exc
    except AuditError as exc:
        raise fail("AuditError", str(exc), 1) from exc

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
    typer.echo(f"SHA-256 do conjunto reservado: {suite.reserved_sha256}")
    console.print(
        "Casos por conjunto: "
        + " | ".join(f"{split}: {len(group)}" for split, group in suite.cases.items())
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
        list(BENCHMARK_SPLITS), "--conjunto", help="dev ou validation (pode repetir)."
    ),
    order: str = typer.Option(
        "fixa", "--ordem", help="fixa, ou variada (embaralha a cada repetição)."
    ),
    label: str = typer.Option("linha-de-base", "--rotulo", help="Nome da execução."),
    out: Path | None = typer.Option(  # noqa: B008
        None, "--saida", help="Pasta nova para os resultados."
    ),
) -> None:
    """Mede o agente nos casos rotulados. O conjunto reservado não é executado."""
    settings = _load_settings()
    if order not in ("fixa", "variada"):
        err_console.print("[red]Erro:[/red] --ordem aceita 'fixa' ou 'variada'.")
        raise typer.Exit(code=2)
    stamp = dt.datetime.now().strftime("%Y%m%d-%H%M%S")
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
                splits=splits,
                repetitions=repetitions,
                order="variada" if order == "variada" else "fixa",
                label=label,
                environment=environment,
                server_info=client.runtime_info,
                progress=typer.echo,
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


if __name__ == "__main__":
    app()
