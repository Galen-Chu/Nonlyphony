"""translate 服務 mock 契約測試。"""

from __future__ import annotations

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_infer_mock_deterministic() -> None:
    body = {"text": "你好", "src": "zh-Hant", "tgt": "ja", "register": "neutral"}
    r1 = client.post("/infer", json=body)
    r2 = client.post("/infer", json=body)
    assert r1.status_code == 200
    assert r1.json() == r2.json()
    assert r1.json()["text"] == "[mock:zh-Hant->ja:neutral] 你好"


def test_infer_unsupported_pair_503() -> None:
    resp = client.post("/infer", json={"text": "hi", "src": "en", "tgt": "en"})
    assert resp.status_code == 503


def test_infer_validation() -> None:
    resp = client.post("/infer", json={"src": "en", "tgt": "ja"})
    assert resp.status_code == 422


def test_health() -> None:
    resp = client.get("/health")
    assert resp.status_code == 200
    body = resp.json()
    assert body["service"] == "translate"
    assert body["healthy"] is True
