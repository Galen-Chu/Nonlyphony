"""共用測試 fixtures。"""

from __future__ import annotations

import os
import subprocess
import sys
import uuid
from collections.abc import Iterator
from pathlib import Path
from typing import TYPE_CHECKING

import pytest

if TYPE_CHECKING:
    from fakeredis.aioredis import FakeRedis
    from fastapi.testclient import TestClient

# 固定測試用秘密，避免受環境影響
os.environ.setdefault("JWT_SECRET", "test-secret")

API_DIR = Path(__file__).resolve().parents[1]
DB_URL = os.environ.get("DATABASE_URL_TEST")


@pytest.fixture
def user_id() -> uuid.UUID:
    return uuid.uuid4()


# ── 端點層（需 DB＋fakeredis） ───────────────────────────────────────────────


@pytest.fixture(scope="session")
def migrated_db() -> None:
    if not DB_URL:  # pragma: no cover
        pytest.skip("需設定 DATABASE_URL_TEST")
    subprocess.run(
        [sys.executable, "-m", "alembic", "upgrade", "head"],
        cwd=API_DIR,
        check=True,
        env={**os.environ, "DATABASE_URL": DB_URL, "PYTHONUTF8": "1"},
    )
    from app.seed import run as seed_run

    seed_run(DB_URL)


@pytest.fixture()
def client(migrated_db: None) -> Iterator[tuple[TestClient, FakeRedis]]:
    """獨立 app 實例：fakeredis、mock 轉接層、MemoryAudioStore。"""
    from fakeredis.aioredis import FakeRedis
    from fastapi.testclient import TestClient

    from app.core.settings import Settings
    from app.main import create_isolated_app

    settings = Settings(
        database_url=DB_URL.replace("+psycopg", "+asyncpg"),  # type: ignore[arg-type]
        inference_profile="mock",
        _env_file=None,  # type: ignore[call-arg]
    )
    app = create_isolated_app(settings)
    fake = FakeRedis()
    app.state.redis = fake
    from app.api import deps

    deps.set_redis_singleton(fake)
    with TestClient(app) as tc:
        yield tc, fake
    deps.set_redis_singleton(None)  # type: ignore[arg-type]


@pytest.fixture()
def auth_headers(client: tuple[TestClient, FakeRedis]) -> dict[str, str]:
    """建立訪客帳號並回傳 Authorization 標頭。"""
    tc, _ = client
    resp = tc.post(
        "/v1/auth/anonymous",
        json={"device_id": f"device-{uuid.uuid4()}", "native_lang": "zh-Hant"},
    )
    assert resp.status_code == 200, resp.text
    token = resp.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}
