"""混淆點規則的參考實作（FR-11）。

services/api 的正式實作必須與本檔行為一致，並沿用 test_confusion_rules.py 的案例。
規格：docs/05-learning-engine.md §3。
"""
from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Iterable

_FLAG_MAP = {"i": re.IGNORECASE, "m": re.MULTILINE, "s": re.DOTALL}


@dataclass(frozen=True)
class Hit:
    rule_id: str
    start: int  # Unicode code point 索引（含）
    end: int    # Unicode code point 索引（不含）


def _flags(spec: str) -> int:
    value = 0
    for ch in spec or "":
        if ch not in _FLAG_MAP:
            raise ValueError(f"unsupported regex flag: {ch!r}")
        value |= _FLAG_MAP[ch]
    return value


def find_spans(rule: dict, text: str) -> list[tuple[int, int]]:
    """只比對文字，不檢查觸發前提。"""
    pattern = rule["pattern"]
    if "regex" in pattern and "contains" in pattern:
        raise ValueError(f"{rule['rule_id']}: use either regex or contains, not both")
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
    raise ValueError(f"{rule['rule_id']}: pattern needs regex or contains")


def is_triggered(rule: dict, variant_lang: str, user_langs: Iterable[str]) -> bool:
    """觸發前提：規則啟用、譯文語言 = lang_a，且 lang_b 為空或屬於使用者的母語／目標語言。"""
    if not rule.get("enabled", False):
        return False
    if rule["lang_a"] != variant_lang:
        return False
    lang_b = rule.get("lang_b")
    return lang_b is None or lang_b in set(user_langs)


def match(rules: Iterable[dict], variant_lang: str, text: str, user_langs: Iterable[str]) -> list[Hit]:
    langs = list(user_langs)
    hits: list[Hit] = []
    for rule in rules:
        if rule.get("type") == "word_order":
            continue  # 不以規則比對（docs/05 §3）
        if not is_triggered(rule, variant_lang, langs):
            continue
        hits.extend(Hit(rule["rule_id"], s, e) for s, e in find_spans(rule, text))
    return sorted(hits, key=lambda h: (h.start, h.rule_id))
