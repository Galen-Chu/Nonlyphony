"""asr 服務 mock 契約測試。"""

from __future__ import annotations

import base64

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_infer_shape() -> None:
    audio_b64 = base64.b64encode(b"0123456789").decode()
    resp = client.post("/infer", json={"audio_b64": audio_b64})
    assert resp.status_code == 200
    body = resp.json()
    assert body == {"text": "[mock-asr] 10 bytes", "lang": "en", "confidence": 0.9}


def test_infer_requires_audio() -> None:
    resp = client.post("/infer", json={})
    assert resp.status_code == 422


def test_health() -> None:
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["service"] == "asr"
    assert resp.json()["healthy"] is True
