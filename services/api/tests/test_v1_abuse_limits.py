"""ADR-021：請求大小上限、語音輸入每日上限與新訪客限流。"""

from __future__ import annotations

import uuid
from collections.abc import Iterator
from typing import Any

import pytest
from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient

pytestmark = pytest.mark.db

from tests.conftest import DB_URL  # noqa: E402

GUEST = "/v1/auth/anonymous"


@pytest.fixture()
def make_client(migrated_db: None) -> Iterator[Any]:
    from app.api import deps
    from app.core.settings import Settings
    from app.main import create_isolated_app

    opened: list[TestClient] = []

    def make(ip: str = "203.0.113.1", redis: FakeRedis | None = None, **over: Any) -> TestClient:
        app = create_isolated_app(
            Settings(
                database_url=DB_URL.replace("+psycopg", "+asyncpg"),
                inference_profile="mock",
                _env_file=None,  # type: ignore[call-arg]
                **over,
            )
        )
        app.state.redis = redis or FakeRedis()
        tc = TestClient(app, client=(ip, 5000))
        tc.__enter__()
        opened.append(tc)
        return tc

    yield make
    for tc in opened:
        tc.__exit__(None, None, None)
    deps.set_redis_singleton(None)


def _guest(tc: TestClient, device: str | None = None) -> Any:
    return tc.post(
        GUEST, json={"device_id": device or f"device-{uuid.uuid4()}", "native_lang": "en"}
    )


def _headers(tc: TestClient) -> dict[str, str]:
    return {"Authorization": f"Bearer {_guest(tc).json()['access_token']}"}


def test_過大的錄音回_413(make_client: Any) -> None:
    tc = make_client(max_request_mb=1)
    headers = _headers(tc)
    ok = tc.post("/v1/asr", files={"audio": ("a.m4a", b"x" * 500_000)}, headers=headers)
    assert ok.status_code == 200
    big = tc.post("/v1/asr", files={"audio": ("a.m4a", b"x" * 1_100_000)}, headers=headers)
    assert big.status_code == 413
    assert big.json()["code"] == "payload_too_large"


def test_分塊上傳也受限(make_client: Any) -> None:
    """沒有 Content-Length 時邊收邊計算；JSON 與表單端點都適用。"""
    tc = make_client(max_request_mb=1)
    sent = 0

    def chunks() -> Iterator[bytes]:
        nonlocal sent
        for _ in range(40):
            sent += 1
            yield b" " * 100_000

    resp = tc.post(GUEST, content=chunks(), headers={"Content-Type": "application/json"})
    assert resp.status_code == 413
    boundary = {"Content-Type": "multipart/form-data; boundary=b", **_headers(tc)}

    def form() -> Iterator[bytes]:
        yield b'--b\r\nContent-Disposition: form-data; name="audio"; filename="a"\r\n\r\n'
        yield from chunks()

    assert tc.post("/v1/asr", content=form(), headers=boundary).status_code == 413


def test_語音輸入每日上限(make_client: Any) -> None:
    tc = make_client(daily_limit_voice=1)
    headers = _headers(tc)
    codes = [
        tc.post("/v1/asr", files={"audio": ("a.m4a", b"x")}, headers=headers).status_code
        for _ in range(2)
    ]
    assert codes == [200, 429]


def test_換裝置_id_受同一_ip_限制(make_client: Any) -> None:
    redis = FakeRedis()
    tc = make_client(redis=redis, daily_limit_new_guests_per_ip=2)
    first = f"device-{uuid.uuid4()}"
    assert [_guest(tc, first).status_code, _guest(tc).status_code] == [200, 200]
    blocked = _guest(tc)
    assert blocked.status_code == 429
    assert int(blocked.headers["Retry-After"]) >= 1
    # 已有帳號的裝置不受影響；其他 IP 各自計算
    assert _guest(tc, first).status_code == 200
    other = make_client(ip="203.0.113.2", redis=redis, daily_limit_new_guests_per_ip=2)
    assert _guest(other).status_code == 200


def test_預設不限制新訪客(make_client: Any) -> None:
    tc = make_client()
    assert {_guest(tc).status_code for _ in range(5)} == {200}


def test_ip_正規化() -> None:
    from app.api.v1.auth import _network_of

    assert _network_of("2001:db8:1:2:3::4") == _network_of("2001:db8:1:2:ffff::1")
    assert _network_of("2001:db8:1:2::1") != _network_of("2001:db8:1:3::1")
    assert _network_of("::ffff:203.0.113.9") == "203.0.113.9"


def test_未設定語言回_404(make_client: Any) -> None:
    tc = make_client()
    headers = _headers(tc)
    resp = tc.get("/v1/me/languages", headers=headers)
    assert (resp.status_code, resp.json()["code"]) == (404, "languages_not_set")
    body = {"native_lang": "zh-Hant", "targets": ["ja", "en"]}
    tc.put("/v1/me/languages", json=body, headers=headers)
    assert tc.get("/v1/me/languages", headers=headers).json()["targets"] == ["ja", "en"]
