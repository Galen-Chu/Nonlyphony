#!/usr/bin/env python3
"""chrF++ 機器翻譯評分（T0.12；docs/06 §4）。

兩種模式：
1. 評分既有輸出：--hypotheses hyp.jsonl（格式：{"id": "d01", "lang": "ja", "text": "..."}）
2. 線上產生再評分：--service http://localhost:55810（translate 服務 /infer）

注意：data/eval/mt-testset.jsonl 的參考譯文為 AI 草稿，須由母語者校對後
分數才有意義（README 狀態表 ⚠️）。

用法：
  python mt_chrf.py --testset ../../data/eval/mt-testset.jsonl --service http://localhost:55810
  python mt_chrf.py --testset ../../data/eval/mt-testset.jsonl --hypotheses hyp.jsonl --langs ja,es
"""

from __future__ import annotations

import argparse
import json
import statistics
import sys
import time
import urllib.request
from collections.abc import Sequence
from pathlib import Path

from sacrebleu.metrics import CHRF

LANGS = ("en", "ja", "ko", "es", "fr", "de")


def load_testset(path: Path) -> list[dict]:
    with path.open(encoding="utf-8") as f:
        return [json.loads(line) for line in f if line.strip()]


def translate_via_service(service: str, text: str, src: str, tgt: str) -> str:
    payload = json.dumps({"text": text, "src": src, "tgt": tgt}).encode("utf-8")
    req = urllib.request.Request(
        f"{service.rstrip('/')}/infer", data=payload, headers={"Content-Type": "application/json"}
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read())["text"]


def load_hypotheses(path: Path) -> dict[tuple[str, str], str]:
    out: dict[tuple[str, str], str] = {}
    with path.open(encoding="utf-8") as f:
        for line in f:
            if not line.strip():
                continue
            row = json.loads(line)
            out[(row["id"], row["lang"])] = row["text"]
    return out


def chrfpp(hyps: Sequence[str], refs: Sequence[str]) -> float:
    """chrF++（word_order=2）；回傳 0–100。"""
    return CHRF(word_order=2).corpus_score(list(hyps), [list(refs)]).score


def main() -> int:
    parser = argparse.ArgumentParser(description="chrF++ 評分")
    parser.add_argument("--testset", type=Path, required=True)
    parser.add_argument("--hypotheses", type=Path, help="既有系統輸出 JSONL")
    parser.add_argument("--service", help="translate 服務 URL（線上產生）")
    parser.add_argument("--langs", default="en,ja,ko,es,fr,de")
    parser.add_argument("--json", action="store_true", help="以 JSON 輸出")
    args = parser.parse_args()

    if not args.hypotheses and not args.service:
        parser.error("需指定 --hypotheses 或 --service")

    items = load_testset(args.testset)
    langs = [lang for lang in args.langs.split(",") if lang]
    results: dict[str, dict[str, float]] = {}
    hyp_file: dict[tuple[str, str], str] = load_hypotheses(args.hypotheses) if args.hypotheses else {}

    for lang in langs:
        hyps: list[str] = []
        refs: list[str] = []
        latencies: list[float] = []
        for item in items:
            ref = item.get("ref", {}).get(lang)
            if ref is None:  # 原文即該語言時無參考譯文
                continue
            if args.service:
                started = time.perf_counter()
                hyp = translate_via_service(args.service, item["src"], item["src_lang"], lang)
                latencies.append(time.perf_counter() - started)
            else:
                hyp = hyp_file.get((item["id"], lang))
                if hyp is None:
                    continue
            hyps.append(hyp)
            refs.append(ref)
        if not hyps:
            results[lang] = {"chrfpp": 0.0, "n": 0}
            continue
        entry: dict[str, float] = {"chrfpp": round(chrfpp(hyps, refs), 2), "n": float(len(hyps))}
        if latencies:
            lat_sorted = sorted(latencies)
            entry["p95_s"] = round(lat_sorted[max(0, round(0.95 * (len(lat_sorted) - 1)))], 3)
            entry["mean_s"] = round(statistics.fmean(latencies), 3)
        results[lang] = entry

    if args.json:
        print(json.dumps(results, ensure_ascii=False, indent=2))
    else:
        print(f"{'lang':6} {'chrF++':>8} {'n':>4} {'p95_s':>7} {'mean_s':>7}")
        for lang, entry in results.items():
            print(
                f"{lang:6} {entry['chrfpp']:8.2f} {int(entry['n']):4d} "
                f"{entry.get('p95_s', float('nan')):7.3f} {entry.get('mean_s', float('nan')):7.3f}"
            )
    return 0


if __name__ == "__main__":
    sys.exit(main())
