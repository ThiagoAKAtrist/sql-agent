"""Interface de linha de comando."""

from __future__ import annotations

import typer
from pydantic import ValidationError
from rich.console import Console
from rich.markup import escape

from sql_agent.config import Settings, get_settings
from sql_agent.db import DBError, ReadOnlyDatabase
from sql_agent.llm import LLMError, Message, OllamaClient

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


if __name__ == "__main__":
    app()
