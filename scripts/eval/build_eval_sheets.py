"""由 data/eval/mt-testset.jsonl 產生人工評估表與錄音腳本。

用法：python scripts/eval/build_eval_sheets.py
輸出：data/eval/human-eval/*.csv、data/eval/pronunciation/recording-script-*.csv
抽樣固定（依題號），重跑結果相同。
"""
from __future__ import annotations

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EVAL = ROOT / "data" / "eval"
LANGS = ["en", "ja", "ko", "es", "fr", "de"]
QUOTA = {"daily": 15, "travel": 9, "work": 6}          # 人工翻譯評估：每語言 30 句
REC_QUOTA = {"daily": 10, "travel": 6, "work": 4}       # 錄音：每語言 20 句
CONTRAST_PAIRS = [("ja", "es"), ("ko", "fr"), ("de", "ja"), ("es", "fr"), ("en", "ko"), ("fr", "de")]


def load() -> list[dict]:
    with (EVAL / "mt-testset.jsonl").open(encoding="utf-8") as f:
        return [json.loads(line) for line in f if line.strip()]


def text_in(item: dict, lang: str) -> str | None:
    if item["src_lang"] == lang:
        return item["src"]
    return item["ref"].get(lang)


def pick(items: list[dict], quota: dict[str, int], lang: str | None = None, src_lang: str | None = None) -> list[dict]:
    """依主題等距抽樣；lang 有值時只取該語言有參考譯文（非原文）的題目。"""
    chosen: list[dict] = []
    for topic, n in quota.items():
        pool = [i for i in items if i["topic"] == topic
                and (lang is None or lang in i["ref"])
                and (src_lang is None or i["src_lang"] == src_lang)]
        step = max(1, len(pool) // n)
        chosen += pool[::step][:n]
    return chosen


def write(path: Path, header: list[str], rows: list[list]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8-sig", newline="") as f:   # BOM：讓 Excel 正確顯示中日韓文
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"wrote {path.relative_to(ROOT)} ({len(rows)} rows)")


def main() -> None:
    items = load()
    assert len(items) == 100, len(items)

    # 1) 翻譯人工評估
    rows = []
    for lang in LANGS:
        for it in pick(items, QUOTA, lang=lang):
            rows.append([it["id"], lang, it["src_lang"], it["src"], it["ref"][lang], "", "", "", "", "", ""])
    write(EVAL / "human-eval" / "mt-rating.csv",
          ["item_id", "target_lang", "src_lang", "src", "reference", "model", "system_output",
           "adequacy_1to5", "fluency_1to5", "rater_id", "comment"], rows)

    # 2) TTS MOS
    rows = []
    for lang in LANGS:
        for it in pick(items, REC_QUOTA):
            rows.append([it["id"], lang, text_in(it, lang), "", f"tts/{lang}/{it['id']}.mp3", "", "", "", ""])
    write(EVAL / "human-eval" / "tts-mos.csv",
          ["item_id", "lang", "text", "model", "audio_file", "naturalness_1to5", "intelligibility_1to5",
           "rater_id", "comment"], rows)

    # 3) 對比解說人工評估：30 則，解說語言繁中 20、英文 10
    rows = []
    for k, it in enumerate(pick(items, QUOTA)):
        a, b = CONTRAST_PAIRS[k % len(CONTRAST_PAIRS)]
        explain = "zh-Hant" if k % 3 else "en"
        rows.append([it["id"], explain, f"{a},{b}", it["src"], f"contrast/{it['id']}_{a}_{b}_{explain}.json",
                     "", "", "", "", ""])
    write(EVAL / "human-eval" / "contrast-rating.csv",
          ["item_id", "explain_lang", "langs", "src", "contrast_json_file", "json_valid_yn",
           "correctness_1to5", "usefulness_1to5", "rater_id", "comment"], rows)

    # 4) 發音錄音腳本（每語言 20 句）
    for lang in LANGS:
        rows = [[n, it["id"], text_in(it, lang), f"{lang}_{{speaker_id}}_{it['id']}.wav"]
                for n, it in enumerate(pick(items, REC_QUOTA), start=1)]
        write(EVAL / "pronunciation" / f"recording-script-{lang}.csv",
              ["seq", "item_id", "text", "file_name"], rows)


if __name__ == "__main__":
    main()
