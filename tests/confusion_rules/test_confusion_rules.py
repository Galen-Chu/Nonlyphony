"""混淆點規則自動測試。執行：pytest tests/confusion_rules -q"""
from __future__ import annotations

import json
import re
from pathlib import Path

import pytest

from matcher import find_spans, match

ROOT = Path(__file__).resolve().parents[2]
RULES = json.loads((ROOT / "data/seed/confusion-rules.json").read_text(encoding="utf-8"))["rules"]
CASES = json.loads((ROOT / "data/seed/confusion-rules.tests.json").read_text(encoding="utf-8"))
BY_ID = {r["rule_id"]: r for r in RULES}
LANGS = {l["lang_code"] for l in json.loads((ROOT / "data/seed/languages.json").read_text(encoding="utf-8"))}


def test_rule_ids_unique():
    assert len(BY_ID) == len(RULES)


@pytest.mark.parametrize("rule", RULES, ids=lambda r: r["rule_id"])
def test_rule_schema(rule):
    assert rule["type"] in {"pronunciation", "false_friend", "spelling", "word_order"}
    assert rule["lang_a"] in LANGS
    assert rule.get("lang_b") is None or rule["lang_b"] in LANGS
    assert rule["lang_a"] != rule.get("lang_b")
    assert rule["pattern"]["lang"] == rule["lang_a"]
    assert set(rule["explanation"]) == {"zh-Hant", "en"}
    assert all(v.strip() for v in rule["explanation"].values())
    if "regex" in rule["pattern"]:
        re.compile(rule["pattern"]["regex"])


@pytest.mark.parametrize("rule", RULES, ids=lambda r: r["rule_id"])
def test_every_rule_has_cases(rule):
    case = CASES["cases"].get(rule["rule_id"])
    assert case, "每條規則都必須有測試案例"
    assert len(case["should_match"]) >= 2 and len(case["should_not_match"]) >= 2


POSITIVE = [(rid, t) for rid, c in CASES["cases"].items() for t in c["should_match"]]
NEGATIVE = [(rid, t) for rid, c in CASES["cases"].items() for t in c["should_not_match"]]


@pytest.mark.parametrize("rule_id,text", POSITIVE)
def test_should_match(rule_id, text):
    assert find_spans(BY_ID[rule_id], text), f"{rule_id} 應命中：{text}"


@pytest.mark.parametrize("rule_id,text", NEGATIVE)
def test_should_not_match(rule_id, text):
    assert not find_spans(BY_ID[rule_id], text), f"{rule_id} 不應命中：{text}"


@pytest.mark.parametrize("case", CASES["trigger_cases"], ids=lambda c: c["why"])
def test_trigger_preconditions(case):
    hits = match([BY_ID[case["rule_id"]]], case["variant_lang"], case["text"], case["user_langs"])
    assert bool(hits) is case["expect"]


def test_disabled_rule_never_triggers():
    rule = dict(BY_ID["es-en-false-friend-embarazada"], enabled=False)
    assert not match([rule], "es", "Está embarazada.", ["es", "en"])


def test_spans_are_code_point_indices():
    text = "新しいマンションです"
    (hit,) = match([BY_ID["ja-en-false-friend-mansion"]], "ja", text, ["ja", "en"])
    assert text[hit.start:hit.end] == "マンション"
