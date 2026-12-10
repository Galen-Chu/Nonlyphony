"""匯入 data/seed/ 到資料庫（make seed；T0.03）。

同步引擎（psycopg）執行；先以 Alembic 遷移建立綱要後再執行。
冪等：語言與句片 ON CONFLICT DO NOTHING；混淆點規則 ON CONFLICT DO UPDATE。

入門句庫（phrases-starter.json）每筆以 zh-Hant 與 en 各建一列 phrase
（origin='official'、topic 帶主題；僅原文，不產生 variant——譯文須經系統產生
並人工校對後才標記 reviewed，見該檔 _note 與 FR-20）。
"""

from __future__ import annotations

import argparse
import hashlib
import json
import unicodedata
from pathlib import Path
from typing import Any

from sqlalchemy import create_engine, text


def default_seed_dir() -> Path:
    """repo 檢出時為 <repo>/data/seed；容器內找不到時退回 /srv/data/seed（由 --data-dir 或掛載提供）。"""
    for parent in Path(__file__).resolve().parents:
        if (parent / "data" / "seed" / "languages.json").is_file():
            return parent / "data" / "seed"
    return Path("/srv/data/seed")


def normalize(s: str) -> str:
    """docs/03 快取鍵的 normalize：NFC、去首尾空白、連續空白合一；不改大小寫與標點。"""
    s = unicodedata.normalize("NFC", s).strip()
    return " ".join(s.split())


def text_hash(source_text: str, source_lang: str) -> str:
    return hashlib.sha256(f"{normalize(source_text)}{source_lang}".encode()).hexdigest()


def to_sync_url(url: str) -> str:
    return url.replace("+asyncpg", "+psycopg")


def load_seed(
    seed_dir: Path,
) -> tuple[list[dict[str, Any]], list[dict[str, Any]], list[dict[str, Any]], list[dict[str, Any]]]:
    languages = json.loads((seed_dir / "languages.json").read_text(encoding="utf-8"))
    rules = json.loads((seed_dir / "confusion-rules.json").read_text(encoding="utf-8"))["rules"]
    phrases = json.loads((seed_dir / "phrases-starter.json").read_text(encoding="utf-8"))["phrases"]
    experiments = json.loads((seed_dir / "experiments.json").read_text(encoding="utf-8"))[
        "experiments"
    ]
    return languages, rules, phrases, experiments


def run(db_url: str, seed_dir: Path | None = None) -> dict[str, int]:
    seed_dir = seed_dir or default_seed_dir()
    languages, rules, phrases, experiments = load_seed(seed_dir)
    engine = create_engine(to_sync_url(db_url))
    counts: dict[str, int] = {}
    with engine.begin() as conn:
        for lang in languages:
            conn.execute(
                text(
                    """
                    INSERT INTO language (lang_code, name_en, name_zh_hant, family, branch, script,
                                          romanization, is_target, is_native_ui, tts_supported,
                                          asr_supported, pronounce_supported)
                    VALUES (:lang_code, :name_en, :name_zh_hant, :family, :branch, :script,
                            :romanization, :is_target, :is_native_ui, :tts_supported,
                            :asr_supported, :pronounce_supported)
                    ON CONFLICT (lang_code) DO UPDATE SET
                        name_en = EXCLUDED.name_en, name_zh_hant = EXCLUDED.name_zh_hant,
                        family = EXCLUDED.family, branch = EXCLUDED.branch, script = EXCLUDED.script,
                        romanization = EXCLUDED.romanization, is_target = EXCLUDED.is_target,
                        is_native_ui = EXCLUDED.is_native_ui, tts_supported = EXCLUDED.tts_supported,
                        asr_supported = EXCLUDED.asr_supported,
                        pronounce_supported = EXCLUDED.pronounce_supported
                    """
                ),
                lang,
            )
        counts["languages"] = len(languages)

        for rule in rules:
            conn.execute(
                text(
                    """
                    INSERT INTO confusion_rule (rule_id, type, lang_a, lang_b, pattern,
                                                explanation, enabled, reviewed_by)
                    VALUES (:rule_id, :type, :lang_a, :lang_b, CAST(:pattern AS jsonb),
                            CAST(:explanation AS jsonb), :enabled, :reviewed_by)
                    ON CONFLICT (rule_id) DO UPDATE SET
                        type = EXCLUDED.type, lang_a = EXCLUDED.lang_a, lang_b = EXCLUDED.lang_b,
                        pattern = EXCLUDED.pattern, explanation = EXCLUDED.explanation,
                        enabled = EXCLUDED.enabled, reviewed_by = EXCLUDED.reviewed_by,
                        updated_at = now()
                    """
                ),
                {
                    "rule_id": rule["rule_id"],
                    "type": rule["type"],
                    "lang_a": rule["lang_a"],
                    "lang_b": rule.get("lang_b"),
                    "pattern": json.dumps(rule["pattern"], ensure_ascii=False),
                    "explanation": json.dumps(rule["explanation"], ensure_ascii=False),
                    "enabled": rule.get("enabled", True),
                    "reviewed_by": rule.get("reviewed_by"),
                },
            )
        counts["confusion_rules"] = len(rules)

        phrase_rows: list[dict[str, Any]] = []
        for p in phrases:
            for lang_field, source_lang in (("zh-Hant", "zh-Hant"), ("en", "en")):
                source_text = p[lang_field]
                phrase_rows.append(
                    {
                        "source_text": source_text,
                        "source_lang": source_lang,
                        "text_hash": text_hash(source_text, source_lang),
                        "origin": "official",
                        "topic": p["topic"],
                    }
                )
        conn.execute(
            text(
                """
                INSERT INTO phrase (source_text, source_lang, text_hash, origin, topic)
                VALUES (:source_text, :source_lang, :text_hash, :origin, :topic)
                ON CONFLICT (text_hash, origin) DO NOTHING
                """
            ),
            phrase_rows,
        )
        counts["phrases"] = len(phrase_rows)

        for exp in experiments:
            conn.execute(
                text(
                    """
                    INSERT INTO experiment (exp_id, name, groups, active)
                    VALUES (:exp_id, :name, CAST(:groups AS jsonb), :active)
                    ON CONFLICT (exp_id) DO UPDATE SET
                        name = EXCLUDED.name, groups = EXCLUDED.groups, active = EXCLUDED.active
                    """
                ),
                {
                    "exp_id": exp["exp_id"],
                    "name": exp["name"],
                    "groups": json.dumps(exp["groups"], ensure_ascii=False),
                    "active": exp.get("active", True),
                },
            )
        counts["experiments"] = len(experiments)
    engine.dispose()
    return counts


def main() -> None:
    parser = argparse.ArgumentParser(description="匯入 data/seed/（冪等）")
    parser.add_argument(
        "--db",
        default="postgresql+psycopg://nonlyphony:nonlyphony@localhost:55433/nonlyphony",
        help="資料庫 URL（同步驅動或 asyncpg 形式皆可）",
    )
    parser.add_argument("--data-dir", type=Path, default=None, help="seed 目錄（預設自動偵測）")
    args = parser.parse_args()
    counts = run(args.db, args.data_dir)
    print(f"seed 完成：{counts}")


if __name__ == "__main__":
    main()
