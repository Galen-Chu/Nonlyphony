"""T2.08：混淆點規則比對（FR-11）——移植 tests/confusion_rules/matcher.py，
必須通過 data/seed/confusion-rules.tests.json 同一組案例。
"""

from __future__ import annotations

import json
from pathlib import Path

import pytest

from app.services.confusion import find_spans, is_triggered, match

REPO_ROOT = Path(__file__).resolve().parents[3]
RULES = json.loads((REPO_ROOT / "data/seed/confusion-rules.json").read_text(encoding="utf-8"))[
    "rules"
]
CASES = json.loads((REPO_ROOT / "data/seed/confusion-rules.tests.json").read_text(encoding="utf-8"))
BY_ID = {r["rule_id"]: r for r in RULES}


def _rule_for_case(rule: dict) -> dict:
    """比對用規則（與 DB 載入形狀一致：含 enabled）。"""
    return {**rule, "enabled": True}


@pytest.mark.parametrize("case_id", sorted(CASES["cases"]))
def test_same_cases_as_reference(case_id: str) -> None:
    case = CASES["cases"][case_id]
    rule = _rule_for_case(BY_ID[case_id])
    for text in case["should_match"]:
        spans = find_spans(rule["rule_id"], rule["pattern"], text)
        assert spans, f"{case_id} 應命中：{text}"
    for text in case["should_not_match"]:
        spans = find_spans(rule["rule_id"], rule["pattern"], text)
        assert not spans, f"{case_id} 不應命中：{text}"


def test_word_order_rules_skipped() -> None:
    """word_order 不以規則比對（docs/05 §3）。"""
    wo_rules = [r for r in RULES if r["type"] == "word_order"]
    for r in wo_rules:
        text = "任意文字" * 3
        assert match([_rule_for_case(r)], r["lang_a"], text, ["zh-Hant"]) == []


def test_trigger_conditions() -> None:
    rule = _rule_for_case(next(r for r in RULES if r.get("lang_b")))
    # 譯文語言 ≠ lang_a → 不觸發
    assert not is_triggered(rule, "xx", [rule["lang_b"]])
    # lang_b 不在使用者語言 → 不觸發
    assert not is_triggered(rule, rule["lang_a"], ["zh-Hant"])
    # lang_b 在使用者語言 → 觸發
    assert is_triggered(rule, rule["lang_a"], ["zh-Hant", rule["lang_b"]])
    # 停用 → 不觸發（FR-11.AC-2）
    assert not is_triggered({**rule, "enabled": False}, rule["lang_a"], [rule["lang_b"]])


def test_lang_b_null_triggers_for_any_user() -> None:
    rule = next((_rule_for_case(r) for r in RULES if r.get("lang_b") is None), None)
    if rule is None:
        pytest.skip("種子規則皆含 lang_b")
    assert is_triggered(rule, rule["lang_a"], ["zh-Hant"])


def test_match_sorted_and_explained() -> None:
    rule = _rule_for_case(BY_ID["es-en-false-friend-embarazada"])
    hits = match([rule], "es", "Estoy embarazada y muy embarazada.", ["zh-Hant", "en"])
    assert len(hits) == 2
    assert hits == sorted(hits, key=lambda h: (h.start, h.rule_id))
    assert hits[0].explanation  # 以母語（zh-Hant）說明
    assert "embarazada" in hits[0].explanation or "懷孕" in hits[0].explanation
