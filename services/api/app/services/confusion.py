"""混淆點規則比對（T2.08、FR-11；docs/05 §3）。

自 tests/confusion_rules/matcher.py 移植，行為必須與參考實作一致，
並通過 data/seed/confusion-rules.tests.json 的同一組案例。
"""

from __future__ import annotations

import re
from collections.abc import Iterable
from dataclasses import dataclass
from typing import Any

_FLAG_MAP = {"i": re.IGNORECASE, "m": re.MULTILINE, "s": re.DOTALL}


@dataclass(frozen=True)
class ConfusionHitResult:
    rule_id: str
    rule_type: str
    start: int  # Unicode code point 索引（含）
    end: int  # Unicode code point 索引（不含）
    explanation: str


def _flags(spec: str) -> int:
    value = 0
    for ch in spec or "":
        if ch not in _FLAG_MAP:
            raise ValueError(f"unsupported regex flag: {ch!r}")
        value |= _FLAG_MAP[ch]
    return value


def find_spans(rule_id: str, pattern: dict[str, Any], text: str) -> list[tuple[int, int]]:
    """只比對文字，不檢查觸發前提。"""
    if "regex" in pattern and "contains" in pattern:
        raise ValueError(f"{rule_id}: use either regex or contains, not both")
    if "regex" in pattern:
        rx = re.compile(pattern["regex"], _flags(pattern.get("flags", "")))
        return [(m.start(), m.end()) for m in rx.finditer(text)]
    if "contains" in pattern:
        needle = pattern["contains"]
        spans, start = [], text.find(needle)
        while start != -1:
            spans.append((start, start + len(needle)))
            start = text.find(needle, start + len(needle))
        return spans
    raise ValueError(f"{rule_id}: pattern needs regex or contains")


def is_triggered(rule: dict[str, Any], variant_lang: str, user_langs: Iterable[str]) -> bool:
    """觸發前提：規則啟用、譯文語言 = lang_a，且 lang_b 為空或屬於使用者母語／目標語言。"""
    if not rule.get("enabled", False):
        return False
    if rule["lang_a"] != variant_lang:
        return False
    lang_b = rule.get("lang_b")
    return lang_b is None or lang_b in set(user_langs)


def match(
    rules: Iterable[dict[str, Any]],
    variant_lang: str,
    text: str,
    user_langs: Iterable[str],
    explain_lang: str = "zh-Hant",
) -> list[ConfusionHitResult]:
    langs = list(user_langs)
    hits: list[ConfusionHitResult] = []
    for rule in rules:
        if rule.get("type") == "word_order":
            continue  # 不以規則比對（docs/05 §3）
        if not is_triggered(rule, variant_lang, langs):
            continue
        explanation = rule.get("explanation") or {}
        text_expl = explanation.get(explain_lang) or explanation.get("en") or ""
        hits.extend(
            ConfusionHitResult(rule["rule_id"], rule["type"], s, e, text_expl)
            for s, e in find_spans(rule["rule_id"], rule["pattern"], text)
        )
    return sorted(hits, key=lambda h: (h.start, h.rule_id))
