"""Interface de linha de comando."""

from __future__ import annotations

import json

import typer
from pydantic import ValidationError
from rich.console import Console
from rich.markup import escape

from sql_agent.config import Settings, get_settings
from sql_agent.db import DBError, ReadOnlyDatabase
from sql_agent.llm import LLMError, Message, OllamaClient
from sql_agent.schema import SchemaIntrospector, SchemaSnapshot, Table
from sql_agent.validation import SqlValidator

app = typer.Typer(help="Agente NL2SQL local.", no_args_is_help=True)
console = Console()
err_console = Console(stderr=True)


def _load_settings() -> Settings:
    try:
        return get_settings()
    except ValidationError as exc:
        for error in exc.errors():
            err_console.print(f"[red]Configuração inválida:[/red] {error['msg']}")
        raise typer.Exit(code=2) from exc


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
) -> None:
    """Valida um SQL (Camada 2) contra o esquema do banco ativo, sem executá-lo."""
    settings = _load_settings()
    try:
        with ReadOnlyDatabase.from_settings(settings) as db:
            snapshot = SchemaIntrospector(db).introspect()
            dialect = db.dialect
    except DBError as exc:
        err_console.print(f"[red]Erro:[/red] {exc}")
        if exc.detail:
            err_console.print(f"Detalhe técnico: {escape(exc.detail)}")
        raise typer.Exit(code=1) from exc

    result = SqlValidator(snapshot, dialect, settings.db_max_rows).validate(sql)
    if not result.ok:
        console.print("[red]Rejeitada[/red] (nada foi executado)")
        for rejection in result.rejections:
            console.print(escape(f"  {rejection.code.value}: {rejection.message}"))
        raise typer.Exit(code=1)

    console.print("[green]Aprovada[/green] (nada foi executado)")
    console.print("SQL final:")
    typer.echo(f"  {result.sql}")
    console.print(escape(f"Tabelas: {', '.join(result.tables_used) or '(nenhuma)'}"))
    console.print(escape(f"Colunas: {', '.join(result.columns_used) or '(nenhuma)'}"))
    console.print(f"LIMIT aplicado ou reduzido: {'sim' if result.limit_applied else 'não'}")


if __name__ == "__main__":
    app()
