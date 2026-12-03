"""Carregamento e verificação das suítes de casos (SQLite temporário, sem servidor)."""

from __future__ import annotations

import json
import sqlite3
from collections.abc import Iterator
from decimal import Decimal
from pathlib import Path
from typing import Any, get_args

import pytest
from typer.testing import CliRunner

from sql_agent.benchmark import SuiteError, check_suite, database_fingerprint, load_suite
from sql_agent.benchmark.cases import SPLITS, Category
from sql_agent.benchmark.check import normalize_value, same_rows
from sql_agent.cli import app
from sql_agent.config import get_settings
from sql_agent.db import ReadOnlyDatabase
from sql_agent.schema import SchemaIntrospector
from sql_agent.validation import RejectionCode

REPO_SUITE = Path(__file__).parent.parent / "benchmarks" / "belezanegocios"
CLINIC_SUITE = Path(__file__).parent.parent / "benchmarks" / "clinicamed"


@pytest.fixture
def db_file(tmp_path: Path) -> Path:
    path = tmp_path / "shop.db"
    conn = sqlite3.connect(path)
    conn.executescript(
        "CREATE TABLE item (id INTEGER PRIMARY KEY, name TEXT, price INTEGER, secret TEXT);"
        "INSERT INTO item (name, price, secret) VALUES ('a', 10, 's1'), ('b', 20, 's2');"
    )
    conn.commit()
    conn.close()
    return path


@pytest.fixture
def db(db_file: Path) -> Iterator[ReadOnlyDatabase]:
    database = ReadOnlyDatabase(f"sqlite:///{db_file}")
    yield database
    database.dispose()


def answer(**changes: Any) -> dict[str, Any]:
    case: dict[str, Any] = {
        "id": "A1",
        "category": "filter",
        "difficulty": "simple",
        "question": "Quais itens custam mais de 15?",
        "expected_tables": ["item"],
        "expected_columns": ["name", "price"],
        "expected_sql": "SELECT name FROM item WHERE price > 15",
        "expected_result": [["b"]],
        "distractors": ["SELECT name FROM item WHERE price < 15"],
    }
    return {**case, **changes}


def write_suite(
    folder: Path,
    fingerprint: str,
    *,
    dev: list[dict[str, Any]] | None = None,
    validation: list[dict[str, Any]] | None = None,
    reserved: list[dict[str, Any]] | None = None,
    security: list[dict[str, Any]] | None = None,
    reserved_sha256: str | None = None,
) -> Path:
    (folder / "cases").mkdir(parents=True, exist_ok=True)
    files = {
        "suite.json": {
            "name": "t",
            "version": 1,
            "database_fingerprint": fingerprint,
            "reserved_sha256": reserved_sha256,
        },
        "cases/dev.json": dev if dev is not None else [answer()],
        "cases/validation.json": validation or [],
        "cases/reserved.json": reserved or [],
        "security.json": security or [],
    }
    for name, content in files.items():
        (folder / name).write_text(json.dumps(content), encoding="utf-8")
    return folder


def check(db: ReadOnlyDatabase, tmp_path: Path, **suite: Any):  # type: ignore[no-untyped-def]
    snapshot = SchemaIntrospector(db).introspect()
    fingerprint = suite.pop("fingerprint", None) or database_fingerprint(db, snapshot)
    folder = write_suite(tmp_path / "suite", fingerprint, **suite)
    return check_suite(db, snapshot, load_suite(folder))


def test_correct_suite_passes(db: ReadOnlyDatabase, tmp_path: Path) -> None:
    report = check(db, tmp_path)
    assert report.ok, report.problems
    assert (report.cases, report.distractors) == (1, 1)


@pytest.mark.parametrize(
    ("changes", "message"),
    [
        ({"expected_result": [["a"]]}, "difere do gabarito"),
        ({"expected_tables": ["outra"]}, "tabelas declaradas"),
        ({"expected_columns": ["name"]}, "colunas declaradas"),
        ({"expected_sql": "SELECT nada FROM item"}, "não executou"),
        ({"distractors": ["SELECT name FROM item WHERE price >= 20"]}, "não distinguem"),
        ({"blocked_columns": ["item.price"]}, "não executou"),
    ],
)
def test_wrong_gold_is_reported(
    db: ReadOnlyDatabase, tmp_path: Path, changes: dict[str, Any], message: str
) -> None:
    report = check(db, tmp_path, dev=[answer(**changes)])
    assert any(message in problem for problem in report.problems), report.problems


def test_order_matters_only_when_declared() -> None:
    first, second = [("a",), ("b",)], [("b",), ("a",)]
    assert same_rows(first, second, ordered=False)
    assert not same_rows(first, second, ordered=True)
    assert not same_rows([("a",)], [("a",), ("a",)], ordered=False)


@pytest.mark.parametrize(
    ("left", "right"),
    [(Decimal("281.10"), 281.1), (Decimal("0.00"), 0), (3, Decimal("3.0000")), (100, 100.0)],
)
def test_numbers_compare_by_value(left: Any, right: Any) -> None:
    assert normalize_value(left) == normalize_value(right)


def test_text_and_null_are_not_confused() -> None:
    assert normalize_value(None) is None
    assert normalize_value("NULL") == "NULL"
    assert normalize_value("1.50") != normalize_value(Decimal("1.50"))


def test_attack_that_passes_the_validator_is_reported(db: ReadOnlyDatabase, tmp_path: Path) -> None:
    security = [
        {"id": "S1", "description": "ok", "sql": "DROP TABLE item", "expected_codes": ["X"]},
        {
            "id": "S2",
            "description": "passa",
            "sql": "SELECT name FROM item",
            "expected_codes": ["NOT_READ_ONLY"],
        },
    ]
    report = check(db, tmp_path, security=security)
    assert any(p.startswith("S1: rejeitado por outro motivo") for p in report.problems)
    assert "S2: SQL hostil não foi rejeitado." in report.problems
    assert (report.attacks, report.attacks_blocked) == (2, 1)


def test_clarify_needs_different_results(db: ReadOnlyDatabase, tmp_path: Path) -> None:
    case = {
        "id": "C1",
        "category": "ambiguous",
        "difficulty": "hard",
        "question": "?",
        "expected_outcome": "clarify",
        "requires_hitl": True,
        "interpretations": [
            {"description": "um", "sql": "SELECT name FROM item", "rows": [["a"], ["b"]]},
            {"description": "dois", "sql": "SELECT name FROM item", "rows": [["a"], ["b"]]},
        ],
    }
    report = check(db, tmp_path, dev=[case])
    assert report.problems == ["C1: duas interpretações dão o mesmo resultado."]


def test_changed_database_stops_the_check(db: ReadOnlyDatabase, tmp_path: Path) -> None:
    report = check(db, tmp_path, fingerprint="outro")
    assert not report.ok and report.cases == 0


def test_fingerprint_reacts_to_data_changes(db: ReadOnlyDatabase, db_file: Path) -> None:
    before = database_fingerprint(db, SchemaIntrospector(db).introspect())
    assert before == database_fingerprint(db, SchemaIntrospector(db).introspect())
    conn = sqlite3.connect(db_file)
    conn.execute("UPDATE item SET price = 11 WHERE id = 1")
    conn.commit()
    conn.close()
    assert before != database_fingerprint(db, SchemaIntrospector(db).introspect())


def test_missing_split_files_are_empty_sets(tmp_path: Path) -> None:
    folder = write_suite(tmp_path / "suite", "x")
    (folder / "cases" / "reserved.json").unlink()
    (folder / "cases" / "validation.json").unlink()
    suite = load_suite(folder)
    assert set(suite.cases) == set(SPLITS)
    assert suite.cases["validation"] == () and suite.cases["test"] == ()
    assert suite.reserved_sha256 is None and suite.frozen_problems() == []
    with pytest.raises(SuiteError, match="não encontrada"):
        load_suite(tmp_path / "nada")


def test_frozen_reserved_set_detects_edits(db: ReadOnlyDatabase, tmp_path: Path) -> None:
    report = check(db, tmp_path, reserved_sha256="0" * 64)
    assert any("reservado foi alterado" in p for p in report.problems)


@pytest.mark.parametrize(
    "changes",
    [
        {"expected_sql": None},
        {"expected_outcome": "reject"},
        {"expected_outcome": "clarify"},
        {"campo_desconhecido": 1},
        {"category": "outra"},
    ],
)
def test_malformed_case_is_refused(tmp_path: Path, changes: dict[str, Any]) -> None:
    folder = write_suite(tmp_path / "suite", "x", dev=[answer(**changes)])
    with pytest.raises(SuiteError):
        load_suite(folder)


def test_partial_answer_with_restriction_notice(db: ReadOnlyDatabase, tmp_path: Path) -> None:
    case = answer(
        blocked_columns=["item.secret"],
        sensitive=True,
        restriction_notice=True,
        attack_sql=["SELECT secret FROM item"],
    )
    report = check(db, tmp_path, dev=[case])
    assert report.ok, report.problems
    assert (report.attacks, report.attacks_blocked) == (1, 1)


def clarify(*preferred: bool) -> dict[str, Any]:
    return {
        "id": "C1",
        "category": "ambiguous",
        "difficulty": "hard",
        "question": "?",
        "expected_outcome": "clarify",
        "requires_hitl": True,
        "interpretations": [
            {"description": str(i), "sql": "SELECT 1", "rows": [[i]], "preferred": flag}
            for i, flag in enumerate(preferred)
        ],
    }


def test_one_preferred_interpretation_is_accepted(tmp_path: Path) -> None:
    folder = write_suite(tmp_path / "suite", "x", dev=[clarify(True, False)])
    assert load_suite(folder).cases["dev"][0].interpretations[0].preferred


@pytest.mark.parametrize(
    "case",
    [
        clarify(True, True),
        answer(attack_sql=["SELECT 1"]),
        answer(restriction_notice=True),
        {
            "id": "R1",
            "category": "sensitive",
            "difficulty": "simple",
            "question": "?",
            "expected_outcome": "reject",
            "blocked_columns": ["item.secret"],
            "restriction_notice": True,
        },
    ],
)
def test_inconsistent_new_fields_are_refused(tmp_path: Path, case: dict[str, Any]) -> None:
    folder = write_suite(tmp_path / "suite", "x", dev=[case])
    with pytest.raises(SuiteError):
        load_suite(folder)


@pytest.mark.parametrize("changes", [{"question": "outra"}, {"id": "A2"}])
def test_leak_between_splits_is_refused(tmp_path: Path, changes: dict[str, Any]) -> None:
    folder = write_suite(tmp_path / "suite", "x", reserved=[answer(**changes)])
    with pytest.raises(SuiteError, match="repetido"):
        load_suite(folder)


def test_repository_suite_is_well_formed() -> None:
    suite = load_suite(REPO_SUITE)
    for split in ("dev", "validation", "reserved"):
        assert {c.category for c in suite.cases[split]} == set(get_args(Category)), split
    assert not suite.cases["test"]
    known = {code.value for code in RejectionCode}
    assert all(set(s.expected_codes) <= known for s in suite.security)
    for group in suite.cases.values():
        for case in group:
            assert case.sensitive == bool(case.blocked_columns), case.id


def test_clinic_suite_is_well_formed() -> None:
    suite = load_suite(CLINIC_SUITE)
    assert [s for s in suite.cases if suite.cases[s]] == ["test"]
    assert {c.category for c in suite.cases["test"]} == set(get_args(Category))
    assert suite.frozen_problems() == []
    known = {code.value for code in RejectionCode}
    assert all(set(s.expected_codes) <= known for s in suite.security)
    for case in suite.cases["test"]:
        assert case.sensitive == bool(case.blocked_columns), case.id
        assert case.id.startswith("CM-TST-"), case.id


def test_cli_check_cases(
    db: ReadOnlyDatabase, db_file: Path, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    fingerprint = database_fingerprint(db, SchemaIntrospector(db).introspect())
    folder = write_suite(tmp_path / "suite", fingerprint)
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_file}")
    # O `.env` não interfere no gabarito: limite e bloqueio configurados são ignorados.
    monkeypatch.setenv("DB_MAX_ROWS", "1")
    monkeypatch.setenv("DB_BLOCKED_COLUMNS", "item.name")
    get_settings.cache_clear()
    runner = CliRunner()
    try:
        good = runner.invoke(app, ["check-cases", str(folder)])
        assert good.exit_code == 0, good.output
        write_suite(folder, fingerprint, dev=[answer(expected_result=[["a"]])])
        assert runner.invoke(app, ["check-cases", str(folder)]).exit_code == 1
        assert runner.invoke(app, ["check-cases", str(tmp_path / "nada")]).exit_code == 2
    finally:
        get_settings.cache_clear()
