"""tts 服務 mock 契約測試。"""

from __future__ import annotations

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_infer_returns_mpeg() -> None:
    resp = client.post("/infer", json={"text": "hello", "lang": "en", "speed": 1.0})
    assert resp.status_code == 200
    assert resp.headers["content-type"] == "audio/mpeg"
    assert resp.content[:2] == b"\xff\xfb"


def test_infer_ko_supported_on_primary_mock() -> None:
    resp = client.post("/infer", json={"text": "안녕", "lang": "ko"})
    assert resp.status_code == 200


def test_infer_unsupported_lang_503() -> None:
    resp = client.post("/infer", json={"text": "你好", "lang": "zh-Hant"})
    assert resp.status_code == 503


def test_speed_bounds_validation() -> None:
    resp = client.post("/infer", json={"text": "x", "lang": "en", "speed": 2.0})
    assert resp.status_code == 422


def test_health() -> None:
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["service"] == "tts"
    assert resp.json()["healthy"] is True
