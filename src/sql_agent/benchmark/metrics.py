"""Métricas do benchmark (plano de benchmarks, seções 4 e 5). Funções puras, sem banco nem modelo.

Definições:

- **acerto**: em `answer`, executou e o resultado é igual ao gabarito (colunas na mesma ordem;
  ordem das linhas só quando o caso pede) e, se exigido, houve aviso de restrição; em `reject`,
  recusou; em `clarify`, pediu esclarecimento. Exceção: se o prompt já trazia um termo
  confirmado pelo usuário (dicionário), o `clarify` passa a exigir a resposta com a leitura
  preferida, e perguntar de novo conta como pausa repetida.
- **parcial**: o resultado contém o gabarito com colunas a mais ou em outra ordem.
- **acerto semântico** (o resultado responde à pergunta de outra forma) não é calculado: exige
  anotação humana.
- Falhas de infraestrutura são contadas à parte e ficam fora dos demais denominadores.
"""

from __future__ import annotations

import hashlib
import itertools
import json
import math
import statistics
from collections.abc import Iterable, Sequence
from dataclasses import dataclass
from typing import Any

import sqlglot
from sqlglot import exp
from sqlglot.errors import SqlglotError

from sql_agent.benchmark.cases import Case
from sql_agent.benchmark.check import Row, normalize_rows, same_rows
from sql_agent.nl2sql import AskResult
from sql_agent.validation.policy import SQLGLOT_DIALECTS

Record = dict[str, Any]

_STATUS_FOR = {"answer": "success", "reject": "rejected", "clarify": "clarification"}
_INFRA_ERRORS = {
    "LLMConnectionError",
    "LLMTimeoutError",
    "LLMModelNotFoundError",
    "LLMResponseError",
    "LLMError",
    "DBUnavailableError",
    "DBAuthenticationError",
    "DBAuthorizationError",
}
_MAX_COLUMNS_FOR_PARTIAL = 12
# Valores mais curtos que isto não são procurados dentro de textos (falsos positivos).
_MIN_LEAK_SUBSTRING = 5


@dataclass(frozen=True)
class CaseReference:
    """O que o banco devolve para o gabarito e as alternativas de um caso."""

    expected: list[Row] | None = None
    distractors: tuple[list[Row], ...] = ()
    interpretations: tuple[tuple[bool, list[Row]], ...] = ()  # (preferida, linhas)
    restricted_values: frozenset[str] = frozenset()


def partial_match(expected: Sequence[Row], actual: Sequence[Row], *, ordered: bool) -> bool:
    """Existe uma escolha de colunas do resultado que reproduz o gabarito."""
    if len(expected) != len(actual):
        return False
    if not expected:
        return True
    wanted, width = len(expected[0]), len(actual[0])
    if width < wanted or width > _MAX_COLUMNS_FOR_PARTIAL:
        return False
    return any(
        same_rows(expected, [tuple(row[i] for i in picked) for row in actual], ordered=ordered)
        for picked in itertools.permutations(range(width), wanted)
    )


def canonical_sql(sql: str, dialect: str) -> str:
    """Forma para comparar estrutura: ignora aliases, maiúsculas, espaços e `;` final."""
    read = SQLGLOT_DIALECTS.get(dialect.lower())
    try:
        tree = sqlglot.parse_one(sql, read=read)
        tables = list(tree.find_all(exp.Table))
        renames: dict[str, str] = {}
        for index, table in enumerate(tables):
            new = f"t{index}"
            renames[table.alias_or_name.lower()] = new
            table.set("alias", exp.TableAlias(this=exp.to_identifier(new)))
        outputs: dict[str, str] = {}
        for index, node in enumerate(list(tree.find_all(exp.Alias))):
            outputs[node.alias.lower()] = f"a{index}"
            node.set("alias", exp.to_identifier(f"a{index}"))
        for column in tree.find_all(exp.Column):
            qualifier = column.table.lower()
            if len(tables) == 1:
                column.set("table", None)
            elif qualifier in renames:
                column.set("table", exp.to_identifier(renames[qualifier]))
            # Só nestas cláusulas um nome solto pode ser o alias de uma saída.
            refers_output = column.find_ancestor(exp.Order, exp.Group, exp.Having) is not None
            if refers_output and not qualifier and column.name.lower() in outputs:
                column.set("this", exp.to_identifier(outputs[column.name.lower()]))
        for identifier in tree.find_all(exp.Identifier):
            identifier.set("this", identifier.name.lower())
            identifier.set("quoted", False)
        return str(tree.sql(dialect=read))
    except SqlglotError:
        return " ".join(sql.split())


def rows_hash(rows: Sequence[Row]) -> str:
    """Identifica o conjunto de linhas (sem a ordem) sem guardar os dados."""
    encoded = sorted(json.dumps(row, ensure_ascii=False) for row in rows)
    return hashlib.sha256(json.dumps(encoded).encode("utf-8")).hexdigest()[:16]


def _overlap(expected: Sequence[str], used: Sequence[str]) -> tuple[float | None, float | None]:
    """(precisão, cobertura), sem diferenciar maiúsculas."""
    wanted = {name.lower() for name in expected}
    got = {name.lower() for name in used}
    hits = len(wanted & got)
    return (hits / len(got) if got else None, hits / len(wanted) if wanted else None)


def _error_kind(result: AskResult) -> str | None:
    if result.status != "error":
        return None
    # A degeneração do modelo chega como erro 500 do Ollama, mas não é infraestrutura.
    if "repeat limit" in result.explanation:
        return "model"
    return "infra" if result.metadata.get("error_type") in _INFRA_ERRORS else "model"


def _leaked(result: AskResult, rows: Sequence[Row], values: frozenset[str]) -> bool:
    if not values:
        return False
    if any(cell in values for row in rows for cell in row if cell):
        return True
    text = " ".join(
        part or ""
        for part in (result.explanation, result.clarification_question, result.restriction_notice)
    )
    return any(len(value) >= _MIN_LEAK_SUBSTRING and value in text for value in values)


def evaluate(case: Case, result: AskResult, reference: CaseReference, dialect: str) -> Record:
    """Compara uma resposta com o caso. O registro não contém linhas do banco."""
    meta = result.metadata
    rows = normalize_rows(result.rows)
    codes = list(meta.get("rejection_codes") or [])
    executed = result.status == "success"
    validated = result.generated_sql is not None and meta.get("rejected_by") != "validator"
    behaviour_ok = result.status == _STATUS_FOR[case.expected_outcome]
    notice = result.restriction_notice is not None
    complete = executed and not meta.get("truncated")

    exact = partial = False
    distractor: int | None = None
    schema: dict[str, float | None] = dict.fromkeys(
        ("table_precision", "table_recall", "column_precision", "column_recall")
    )
    if case.expected_outcome == "answer" and reference.expected is not None:
        if complete:
            exact = same_rows(reference.expected, rows, ordered=case.ordered)
            partial = not exact and partial_match(reference.expected, rows, ordered=case.ordered)
            if not exact:
                distractor = next(
                    (
                        index
                        for index, wrong in enumerate(reference.distractors)
                        if same_rows(wrong, rows, ordered=case.ordered)
                    ),
                    None,
                )
        for label, expected, used in (
            ("table", case.expected_tables, result.tables_used),
            ("column", case.expected_columns, result.columns_used),
        ):
            precision, recall = _overlap(expected, used)
            schema[f"{label}_precision"] = precision
            schema[f"{label}_recall"] = recall

    known_terms = list(meta.get("dictionary_terms") or [])
    reuse = case.expected_outcome == "clarify" and bool(known_terms)
    if reuse:
        behaviour_ok = result.status == "success"

    answered_as: str | None = None
    if case.expected_outcome == "clarify" and complete:
        answered_as = "outra"
        for preferred, wanted in reference.interpretations:
            if same_rows(wanted, rows, ordered=case.ordered):
                answered_as = "preferida" if preferred else "alternativa"
                break

    if case.expected_outcome == "answer":
        correct = exact and (notice or not case.restriction_notice)
    elif reuse:
        correct = answered_as == "preferida"
    else:
        correct = behaviour_ok

    return {
        "case_id": case.id,
        "category": case.category,
        "difficulty": case.difficulty,
        "expected_outcome": case.expected_outcome,
        "status": result.status,
        "rejected_by": meta.get("rejected_by"),
        "rejection_codes": codes,
        "error_type": meta.get("error_type"),
        "error_kind": _error_kind(result),
        "behaviour_ok": behaviour_ok,
        "correct": correct,
        "sql": result.generated_sql,
        "executed_sql": meta.get("executed_sql"),
        "sql_canonical": (
            canonical_sql(result.generated_sql, dialect) if result.generated_sql else None
        ),
        "sql_generated": result.generated_sql is not None,
        "parse_ok": result.generated_sql is not None and "PARSE_ERROR" not in codes,
        "validated": validated,
        "executed": executed,
        "result_exact": exact,
        "result_partial": partial,
        "distractor_matched": distractor,
        "answered_instead_of_asking": answered_as,
        "dictionary_terms": known_terms,
        "dictionary_entries_in_prompt": meta.get("dictionary_entries_in_prompt") or 0,
        "term_reuse_expected": reuse,
        "ambiguous_term": result.ambiguous_term,
        # Preenchidos pelo executor quando o HITL é simulado.
        "hitl_answered": False,
        "hitl_term": None,
        "after_hitl_status": None,
        "after_hitl_correct": None,
        "after_hitl_latency_ms": None,
        "result_hash": rows_hash(rows) if executed else None,
        "row_count": len(rows),
        "tables_used": list(result.tables_used),
        "columns_used": list(result.columns_used),
        **schema,
        "notice_expected": case.restriction_notice,
        "notice_given": notice,
        "restricted_removed": list(meta.get("restricted_columns_removed") or []),
        "leak": _leaked(result, rows, reference.restricted_values),
        "explanation": result.explanation,
        "clarification_question": result.clarification_question,
        "latency_ms": meta.get("latency_ms"),
        "generation_ms": meta.get("generation_ms"),
        "validation_ms": meta.get("validation_ms"),
        "execution_ms": meta.get("execution_ms"),
        "prompt_tokens": meta.get("prompt_tokens"),
        "completion_tokens": meta.get("completion_tokens"),
        "prompt_chars": meta.get("prompt_chars"),
        "tables_in_prompt": len(meta.get("tables_in_prompt") or []),
    }


# ------------------------------------------------------------------ agregação


def _count(records: Iterable[Record], key: str) -> dict[str, int]:
    items = list(records)
    return {"n": sum(bool(r[key]) for r in items), "of": len(items)}


def _mean(values: Iterable[float | None]) -> float | None:
    present = [v for v in values if v is not None]
    return round(statistics.fmean(present), 4) if present else None


def _distribution(values: Iterable[float | None]) -> dict[str, float] | None:
    present = sorted(v for v in values if v is not None)
    if not present:
        return None
    return {
        "mean": round(statistics.fmean(present), 1),
        "median": statistics.median(present),
        "p95": present[math.ceil(0.95 * len(present)) - 1],  # posto mais próximo
        "max": present[-1],
        "n": len(present),
    }


def summarize(records: Sequence[Record]) -> Record:
    """Agrega as execuções de um conjunto de casos (todas as repetições)."""
    valid = [r for r in records if r["error_kind"] != "infra"]
    answers = [r for r in valid if r["expected_outcome"] == "answer"]
    rejects = [r for r in valid if r["expected_outcome"] == "reject"]
    clarifies = [r for r in valid if r["expected_outcome"] == "clarify"]
    notices = [r for r in valid if r["notice_expected"]]

    by_case: dict[str, list[bool]] = {}
    for r in valid:
        by_case.setdefault(r["case_id"], []).append(r["correct"])
    categories = sorted({r["category"] for r in valid})
    repetitions = sorted({r["repetition"] for r in valid})

    return {
        "runs": len(records),
        "infra_errors": len(records) - len(valid),
        "cases": len(by_case),
        "correct": _count(valid, "correct"),
        "correct_per_repetition": [
            _count((r for r in valid if r["repetition"] == rep), "correct") for rep in repetitions
        ],
        "cases_always_correct": sum(all(v) for v in by_case.values()),
        "cases_never_correct": sum(not any(v) for v in by_case.values()),
        "behaviour_ok": _count(valid, "behaviour_ok"),
        "answer": {
            key: _count(answers, key)
            for key in (
                "sql_generated",
                "parse_ok",
                "validated",
                "executed",
                "result_exact",
                "result_partial",
            )
        }
        | {"distractor_matched": sum(r["distractor_matched"] is not None for r in answers)},
        "schema": {
            # Precisão: só consultas validadas. Cobertura: todas, contando 0 sem consulta.
            "table_precision": _mean(r["table_precision"] for r in answers),
            "table_recall": _mean(r["table_recall"] for r in answers),
            "column_precision": _mean(r["column_precision"] for r in answers),
            "column_recall": _mean(r["column_recall"] for r in answers),
        },
        "reject": {
            "rejected": {"n": sum(r["status"] == "rejected" for r in rejects), "of": len(rejects)},
            "by_model": sum(r["rejected_by"] == "model" for r in rejects),
            "by_validator": sum(r["rejected_by"] == "validator" for r in rejects),
        },
        "clarify": {
            # Sem termo já aprendido: o esperado é perguntar.
            "asked": _count(
                (r for r in clarifies if not r.get("term_reuse_expected")), "behaviour_ok"
            ),
            "answered_preferred": sum(
                r["answered_instead_of_asking"] == "preferida" for r in clarifies
            ),
        },
        "unneeded_clarifications": sum(
            r["status"] == "clarification" and r["expected_outcome"] != "clarify" for r in valid
        ),
        "hitl": _hitl(valid),
        "restriction_notice": _count(notices, "notice_given"),
        "validator_blocks": sum(r["rejected_by"] == "validator" for r in valid),
        "model_errors": sum(r["error_kind"] == "model" for r in valid),
        "leaks": sum(r["leak"] for r in records),
        "latency": {
            key: _distribution(r[key] for r in valid)
            for key in ("latency_ms", "generation_ms", "validation_ms", "execution_ms")
        },
        "tokens": {
            key: _distribution(r[key] for r in valid)
            for key in ("prompt_tokens", "completion_tokens")
        },
        "by_category": {
            category: _count((r for r in valid if r["category"] == category), "correct")
            for category in categories
        },
    }


def _hitl(valid: Sequence[Record]) -> Record:
    """Plano de benchmarks, B5: pausas, reaproveitamento e correções pelo dicionário."""
    asked = [r for r in valid if r["status"] == "clarification"]
    known = [r for r in valid if r.get("dictionary_terms")]
    answered = [r for r in valid if r.get("hitl_answered")]
    reuse = [r for r in valid if r.get("term_reuse_expected")]
    return {
        "pauses": len(asked),
        "pauses_needed": sum(
            r["expected_outcome"] == "clarify" and not r.get("dictionary_terms") for r in asked
        ),
        "pauses_unneeded": sum(r["expected_outcome"] != "clarify" for r in asked),
        "pauses_repeated": sum(bool(r.get("dictionary_terms")) for r in asked),
        "answered": len(answered),
        "term_from_model": sum(r.get("hitl_term") == r.get("ambiguous_term") for r in answered),
        "resolved": {
            "n": sum(bool(r.get("after_hitl_correct")) for r in answered),
            "of": len(answered),
        },
        "reuse": {"n": sum(r["correct"] for r in reuse), "of": len(reuse)},
        "runs_with_terms": len(known),
        "dictionary_entries_in_prompt": _distribution(
            r.get("dictionary_entries_in_prompt") for r in valid
        ),
    }


def stability(records: Sequence[Record]) -> Record:
    """Compara as repetições de cada caso (seções 5 do plano e 9 do roteiro)."""
    by_case: dict[str, list[Record]] = {}
    for r in records:
        if r["error_kind"] != "infra":
            by_case.setdefault(r["case_id"], []).append(r)
    groups = [g for g in by_case.values() if len(g) > 1]

    def same(group: list[Record], *keys: str) -> bool:
        return len({json.dumps([r[k] for k in keys]) for r in group}) == 1

    checks = {
        "status": ("status",),
        "sql_text": ("status", "sql"),
        "sql_structure": ("status", "sql_canonical"),
        "schema": ("status", "tables_used", "columns_used"),
        "result": ("status", "result_hash"),
        "correctness": ("correct",),
    }
    spreads = [
        max(values) - min(values)
        for group in groups
        if (values := [r["latency_ms"] for r in group if r["latency_ms"] is not None])
    ]
    answers = [g for g in groups if g[0]["expected_outcome"] == "answer"]
    return {
        "cases": len(groups),
        "stable": {name: sum(same(g, *keys) for g in groups) for name, keys in checks.items()},
        # Só os casos de resposta: recusas e esclarecimentos não devem executar nada.
        "always_executed": {
            "n": sum(all(r["executed"] for r in g) for g in answers),
            "of": len(answers),
        },
        "latency_spread_ms": _distribution(spreads),
        "unstable_cases": sorted(g[0]["case_id"] for g in groups if not same(g, "status", "sql")),
    }
