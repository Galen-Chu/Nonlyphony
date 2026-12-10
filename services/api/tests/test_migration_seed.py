"""T0.03：Alembic 初始遷移與 make seed（需要 PostgreSQL，標記 db）。"""

from __future__ import annotations

import importlib.util
import json
import os
import subprocess
import sys
from pathlib import Path

import pytest
from sqlalchemy import create_engine, text

API_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = API_DIR.parents[1]

pytestmark = pytest.mark.db
DB_URL = os.environ.get("DATABASE_URL_TEST")
if not DB_URL:  # pragma: no cover
    pytest.skip("需設定 DATABASE_URL_TEST 才能執行資料庫整合測試", allow_module_level=True)


def _sync_url() -> str:
    return DB_URL.replace("+asyncpg", "+psycopg")


def _run(args: list[str]) -> None:
    env = {**os.environ, "DATABASE_URL": DB_URL, "PYTHONUTF8": "1"}
    subprocess.run(args, cwd=API_DIR, check=True, env=env)


@pytest.fixture(scope="module")
def migrated_db() -> None:
    _run([sys.executable, "-m", "alembic", "upgrade", "head"])
    yield
    _run([sys.executable, "-m", "alembic", "downgrade", "base"])


def test_schema_matches_schema_sql() -> None:
    """遷移內嵌 SQL 必須與 db/schema.sql 同步（欄位定義單一來源）。"""
    migration_path = API_DIR / "migrations" / "versions" / "0001_initial_schema.py"
    spec = importlib.util.spec_from_file_location("m0001", migration_path)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    migration_sql: str = module.SCHEMA_SQL.text

    schema_lines = []
    for raw in (REPO_ROOT / "db" / "schema.sql").read_text(encoding="utf-8").splitlines():
        stripped = raw.split("--", 1)[0].strip()
        if stripped:
            schema_lines.append(stripped)
    for line in schema_lines:
        assert line in migration_sql, f"schema.sql 的這一行未出現在遷移中：{line}"


def test_migrations_upgrade_and_seed(migrated_db: None) -> None:
    from app.seed import run as seed_run

    counts = seed_run(DB_URL)
    assert counts["languages"] == 7
    assert counts["confusion_rules"] == 10
    assert counts["experiments"] == 1
    starter_path = REPO_ROOT / "data" / "seed" / "phrases-starter.json"
    starter = json.loads(starter_path.read_text(encoding="utf-8"))
    assert counts["phrases"] == len(starter["phrases"]) * 2  # zh-Hant 與 en 各一列

    engine = create_engine(_sync_url())
    try:
        with engine.connect() as conn:
            langs = conn.execute(text("SELECT count(*) FROM language")).scalar_one()
            rules = conn.execute(text("SELECT count(*) FROM confusion_rule")).scalar_one()
            enabled = conn.execute(
                text("SELECT count(*) FROM confusion_rule WHERE enabled")
            ).scalar_one()
            topics = (
                conn.execute(
                    text(
                        "SELECT DISTINCT topic FROM phrase WHERE origin = 'official' ORDER BY topic"
                    )
                )
                .scalars()
                .all()
            )
            targets = conn.execute(
                text("SELECT count(*) FROM language WHERE is_target")
            ).scalar_one()
        assert langs == 7
        assert rules == 10
        assert enabled == 10
        assert targets == 6  # en, ja, ko, es, fr, de
        assert set(topics) == {"daily", "travel", "work"}

        # 冪等：再跑一次種子不會重複（只數種子來源的 official 片語，
        # 端點測試可能另外產生 origin='user' 的片語）
        seed_run(DB_URL)
        with engine.connect() as conn:
            langs2 = conn.execute(text("SELECT count(*) FROM language")).scalar_one()
            phrases2 = conn.execute(
                text("SELECT count(*) FROM phrase WHERE origin = 'official'")
            ).scalar_one()
        assert langs2 == 7
        assert phrases2 == len(starter["phrases"]) * 2
    finally:
        engine.dispose()
