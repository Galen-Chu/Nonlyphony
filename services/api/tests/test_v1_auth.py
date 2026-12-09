"""T1.01：POST /v1/auth/anonymous（FR-01 匿名部分）與 FR-26 每日限流。"""

from __future__ import annotations

import os
import uuid

from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient


def test_anonymous_token_shape(client: tuple[TestClient, FakeRedis]) -> None:
    tc, _ = client
    resp = tc.post(
        "/v1/auth/anonymous",
        json={"device_id": f"device-{uuid.uuid4()}", "native_lang": "zh-Hant"},
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["is_guest"] is True
    assert body["expires_in"] > 0
    assert body["access_token"]
    uuid.UUID(body["user_id"])  # 合法 UUID


def test_same_device_same_user(client: tuple[TestClient, FakeRedis]) -> None:
    tc, _ = client
    device = f"device-{uuid.uuid4()}"
    r1 = tc.post("/v1/auth/anonymous", json={"device_id": device, "native_lang": "en"})
    r2 = tc.post("/v1/auth/anonymous", json={"device_id": device, "native_lang": "en"})
    assert r1.json()["user_id"] == r2.json()["user_id"]


def test_invalid_native_lang_422(client: tuple[TestClient, FakeRedis]) -> None:
    tc, _ = client
    resp = tc.post("/v1/auth/anonymous", json={"device_id": "device-12345678", "native_lang": "ja"})
    assert resp.status_code == 422
    assert resp.json()["code"] == "validation_error"


def test_protected_endpoint_requires_token(client: tuple[TestClient, FakeRedis]) -> None:
    tc, _ = client
    resp = tc.get("/v1/me/languages")
    assert resp.status_code == 401
    assert resp.json()["code"] == "unauthorized"


def test_invalid_token_401(client: tuple[TestClient, FakeRedis]) -> None:
    tc, _ = client
    resp = tc.get("/v1/me/languages", headers={"Authorization": "Bearer not-a-token"})
    assert resp.status_code == 401


def test_daily_limit_429_with_retry_after(client: tuple[TestClient, FakeRedis]) -> None:
    """FR-26：超過每日上限回 429＋Retry-After。"""
    _tc, fake = client
    from fastapi.testclient import TestClient as TC

    from app.api import deps
    from app.core.settings import Settings
    from app.main import create_isolated_app

    settings = Settings(
        database_url=os.environ.get("DATABASE_URL_TEST", "").replace("+psycopg", "+asyncpg"),
        inference_profile="mock",
        daily_limit_translations=1,
        _env_file=None,  # type: ignore[call-arg]
    )
    app = create_isolated_app(settings)
    fake2 = FakeRedis()
    app.state.redis = fake2
    deps.set_redis_singleton(fake2)
    with TC(app) as tc2:
        device = f"device-{uuid.uuid4()}"
        token = tc2.post(
            "/v1/auth/anonymous", json={"device_id": device, "native_lang": "zh-Hant"}
        ).json()["access_token"]
        headers = {"Authorization": f"Bearer {token}"}
        body = {"text": "你好", "targets": ["ja"]}

        with tc2.stream("POST", "/v1/phrases/translate", json=body, headers=headers) as r1:
            assert r1.status_code == 200
        r2 = tc2.post("/v1/phrases/translate", json=body, headers=headers)
        assert r2.status_code == 429
        assert r2.json()["code"] == "daily_limit_exceeded"
        assert int(r2.headers["Retry-After"]) >= 1
    deps.set_redis_singleton(fake)
