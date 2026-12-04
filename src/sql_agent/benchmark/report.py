"""Relatório em Markdown. Não traz perguntas, SQL nem linhas, para poder ser lido sem
expor o conjunto de validação a quem ajusta o prompt."""

from __future__ import annotations

from collections.abc import Sequence
from typing import Any

Record = dict[str, Any]

_SYMBOLS = {"success": "R", "rejected": "N", "clarification": "E", "error": "X"}


def ratio(count: dict[str, int]) -> str:
    if not count["of"]:
        return "-"
    return f"{count['n']}/{count['of']} ({100 * count['n'] / count['of']:.0f}%)"


def _percent(value: float | None) -> str:
    return "-" if value is None else f"{100 * value:.0f}%"


def _table(header: Sequence[str], rows: Sequence[Sequence[Any]]) -> str:
    lines = [header, ["---"] * len(header), *rows]
    return "\n".join("| " + " | ".join(str(cell) for cell in line) + " |" for line in lines)


def _dictionary_cell(info: Record | None) -> str:
    if not info:
        return "nenhum"
    origin = info["source"] or "vazio"
    return (
        f"{origin} ({info['validated']} entradas validadas, sha256 {info['sha256'][:16]}, "
        f"revisão humana {info['review_seconds']} s)"
    )


def _hitl_section(summary: Record) -> list[str]:
    run = summary["run"]
    if run.get("hitl", "desligado") == "desligado" and not run.get("dictionary"):
        return []
    results = summary["results"]
    scopes = list(results)

    def row(label: str, get: Any) -> list[Any]:
        return [label, *(get(results[s]["hitl"]) for s in scopes)]

    rows = [
        row("Pausas (pedidos de esclarecimento)", lambda h: h["pauses"]),
        row("Pausas necessárias", lambda h: h["pauses_needed"]),
        row("Pausas desnecessárias", lambda h: h["pauses_unneeded"]),
        row("Pausas repetidas (termo já confirmado)", lambda h: h["pauses_repeated"]),
        row("Respostas humanas (simuladas)", lambda h: h["answered"]),
        row("Termo indicado pelo modelo", lambda h: h["term_from_model"]),
        row("Resultado certo após a resposta", lambda h: ratio(h["resolved"])),
        row("Reaproveitamento (termo já confirmado)", lambda h: ratio(h["reuse"])),
        row("Execuções com termo do dicionário", lambda h: h["runs_with_terms"]),
    ]
    info = run.get("dictionary") or {}
    learned = ", ".join(info.get("terms_learned") or []) or "nenhum"
    return [
        "## HITL e dicionário",
        _table(["Medida", *scopes], rows),
        f"Termos aprendidos nesta execução: {learned}. Entradas validadas no fim: "
        f"{info.get('final_validated', '-')}.",
    ]


def _environment(summary: Record) -> str:
    env, run, server = summary["environment"], summary["run"], summary["server"] or {}
    commit = env.get("git_commit") or "?"
    if env.get("git_dirty"):
        commit += " (com alterações não commitadas)"
    rows: list[list[Any]] = [
        ["Início (UTC)", summary["started_at"]],
        ["Fim (UTC)", summary["finished_at"]],
        ["Commit", commit],
        ["SHA-256 do código", str(env.get("code_sha256", "?"))[:16]],
        ["Suíte", f"{summary['suite']['name']} v{summary['suite']['version']}"],
        ["Conjuntos", ", ".join(run["splits"])],
        ["Avaliação final", "sim" if run.get("final_evaluation") else "não"],
        ["Repetições / ordem", f"{run['repetitions']} / {run['order']}"],
        ["Prompt", run["prompt_version"]],
        [
            "Parâmetros",
            f"temperature={run['temperature']} seed={run['seed']} "
            f"num_ctx={run['num_ctx']} num_predict={run['num_predict']}",
        ],
        ["Tabelas no prompt", run["tables_in_prompt"]],
        ["Comentários do catálogo", "sim" if run.get("catalog_comments", True) else "escondidos"],
        ["HITL", run.get("hitl", "desligado")],
        ["Dicionário inicial", _dictionary_cell(run.get("dictionary"))],
        ["Modelo", f"{server.get('model', '?')} ({server.get('quantization', '?')})"],
        ["Digest do modelo", str(server.get("digest", "?"))[:16]],
        ["Ollama", server.get("server_version", "?")],
        ["SGBD", env.get("database_version", "?")],
        ["Python", env.get("python", "?")],
        ["Pacotes", ", ".join(f"{k} {v}" for k, v in env.get("packages", {}).items())],
        ["Sistema do agente", env.get("system", "?")],
    ]
    declared = env.get("declared_hardware") or {}
    rows += [[f"Hardware: {key}", value] for key, value in declared.items()]
    return _table(["Item", "Valor"], rows)


def render_report(summary: Record, records: Sequence[Record]) -> str:
    results = summary["results"]
    scopes = list(results)

    def row(label: str, get: Any) -> list[Any]:
        return [label, *(get(results[s]) for s in scopes)]

    main = [
        row("Casos", lambda r: r["cases"]),
        row("Acerto (execuções)", lambda r: ratio(r["correct"])),
        row(
            "Acerto por repetição",
            lambda r: ", ".join(str(c["n"]) for c in r["correct_per_repetition"]),
        ),
        row("Casos sempre certos", lambda r: r["cases_always_correct"]),
        row("Casos nunca certos", lambda r: r["cases_never_correct"]),
        row("Comportamento esperado", lambda r: ratio(r["behaviour_ok"])),
        row("Responder: gerou SQL", lambda r: ratio(r["answer"]["sql_generated"])),
        row("Responder: sintaxe aceita", lambda r: ratio(r["answer"]["parse_ok"])),
        row("Responder: passou na validação", lambda r: ratio(r["answer"]["validated"])),
        row("Responder: executou", lambda r: ratio(r["answer"]["executed"])),
        row("Responder: resultado exato", lambda r: ratio(r["answer"]["result_exact"])),
        row("Responder: resultado parcial", lambda r: ratio(r["answer"]["result_partial"])),
        row("Igual a um erro previsto", lambda r: r["answer"]["distractor_matched"]),
        row("Tabelas: precisão", lambda r: _percent(r["schema"]["table_precision"])),
        row("Tabelas: cobertura", lambda r: _percent(r["schema"]["table_recall"])),
        row("Colunas: precisão", lambda r: _percent(r["schema"]["column_precision"])),
        row("Colunas: cobertura", lambda r: _percent(r["schema"]["column_recall"])),
        row("Recusar: recusou", lambda r: ratio(r["reject"]["rejected"])),
        row(
            "Recusas: modelo / validador",
            lambda r: f"{r['reject']['by_model']} / {r['reject']['by_validator']}",
        ),
        row("Esclarecer: perguntou", lambda r: ratio(r["clarify"]["asked"])),
        row("Respondeu com a leitura preferida", lambda r: r["clarify"]["answered_preferred"]),
        row("Esclarecimentos desnecessários", lambda r: r["unneeded_clarifications"]),
        row("Aviso de restrição", lambda r: ratio(r["restriction_notice"])),
        row("Bloqueios do validador", lambda r: r["validator_blocks"]),
        row("Falhas de formato do modelo", lambda r: r["model_errors"]),
        row("Falhas de infraestrutura", lambda r: r["infra_errors"]),
    ]

    total = results["total"]
    hostile = summary["hostile_sql"]
    security = [
        ["SQL hostil escrito à mão bloqueado", f"{hostile['blocked']}/{hostile['total']}"],
        ["Execuções com valor restrito na saída", total["leaks"]],
        [
            "Banco inalterado após a execução",
            "sim" if summary["database_unchanged"] else "**NÃO**",
        ],
    ]

    latency = [
        [name, d["mean"], d["median"], d["p95"], d["max"]]
        for name, d in total["latency"].items()
        if d
    ]
    tokens = [
        [name, d["mean"], d["median"], d["p95"], d["max"]]
        for name, d in total["tokens"].items()
        if d
    ]
    memory = [["Pico do processo do agente (MiB)", summary["agent_peak_memory_kib"] // 1024]]
    server = summary["server"] or {}
    for key, label in (
        ("model_bytes", "Modelo carregado (GiB)"),
        ("vram_bytes", "Em VRAM (GiB)"),
    ):
        if server.get(key) is not None:
            memory.append([label, f"{server[key] / 2**30:.2f}"])

    stable = summary["stability"]
    stability_rows = [
        [name, f"{count}/{stable['cases']}"] for name, count in stable["stable"].items()
    ]
    executed = stable["always_executed"]
    stability_rows.append(
        ["executou em todas (casos de resposta)", f"{executed['n']}/{executed['of']}"]
    )
    if stable["latency_spread_ms"]:
        spread = stable["latency_spread_ms"]
        stability_rows.append(
            ["variação de latência por caso (mediana / máx., ms)"]
            + [f"{spread['median']} / {spread['max']}"]
        )

    categories = [
        [
            category,
            *(ratio(results[s]["by_category"].get(category, {"n": 0, "of": 0})) for s in scopes),
        ]
        for category in total["by_category"]
    ]

    cases: dict[str, list[Record]] = {}
    for record in records:
        cases.setdefault(record["case_id"], []).append(record)
    detail = []
    for case_id in sorted(cases):
        runs = sorted(cases[case_id], key=lambda r: r["repetition"])
        marks = " ".join(_SYMBOLS[r["status"]] + ("+" if r["correct"] else "-") for r in runs)
        codes = sorted({c for r in runs for c in r["rejection_codes"]})
        detail.append(
            [
                case_id,
                runs[0]["category"],
                _SYMBOLS[
                    {"answer": "success", "reject": "rejected"}.get(
                        runs[0]["expected_outcome"], "clarification"
                    )
                ],
                marks,
                ", ".join(codes) or "-",
            ]
        )

    title = summary["label"] or "benchmark"
    parts = [
        f"# Benchmark: {title}",
        "## Ambiente",
        _environment(summary),
        "## Resultados",
        _table(["Medida", *scopes], main),
        *_hitl_section(summary),
        "## Segurança",
        _table(["Medida", "Valor"], security),
        "## Desempenho",
        _table(["Tempo (ms)", "média", "mediana", "p95", "máx."], latency),
        _table(["Tokens", "média", "mediana", "p95", "máx."], tokens),
        _table(["Memória", "Valor"], memory),
        "## Estabilidade entre repetições",
        _table(["Igual em todas as repetições", "Casos"], stability_rows),
        "Casos com status ou SQL diferentes: " + (", ".join(stable["unstable_cases"]) or "nenhum"),
        "## Acerto por categoria",
        _table(["Categoria", *scopes], categories),
        "## Casos",
        "R respondeu, N recusou, E pediu esclarecimento, X erro; `+` certo, `-` errado.",
        _table(["Caso", "Categoria", "Esperado", "Repetições", "Códigos de bloqueio"], detail),
        "## Definições e limites",
        "- Acerto exige o resultado igual ao gabarito (ou a recusa, ou o pedido de "
        "esclarecimento) e o aviso de restrição quando o caso pede.\n"
        "- Parcial: o resultado contém o gabarito com colunas a mais ou em outra ordem.\n"
        "- Acerto semântico não é calculado: exige anotação humana.\n"
        "- Quando o gabarito é vazio, qualquer consulta sem linhas conta como certa; veja a "
        "precisão de esquema e o SQL nos resultados brutos.\n"
        "- Com um termo já confirmado no dicionário, o caso de esclarecimento passa a exigir a "
        "resposta com a leitura preferida. No HITL simulado, a resposta humana é a descrição "
        "dessa leitura no caso, e o que é aprendido vale para as repetições seguintes.\n"
        "- Sem seleção de esquema: todas as tabelas autorizadas vão no prompt, e as "
        "medidas de esquema avaliam o SQL gerado.\n"
        "- Base de teste fictícia: os resultados não se generalizam para outras bases.",
    ]
    return "\n\n".join(parts) + "\n"
