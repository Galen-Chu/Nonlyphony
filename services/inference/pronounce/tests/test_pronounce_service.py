"""pronounce 服務 mock 契約測試。"""

from __future__ import annotations

import base64

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_infer_shape_and_grades() -> None:
    audio_b64 = base64.b64encode(b"fake").decode()
    resp = client.post(
        "/infer",
        json={"audio_b64": audio_b64, "reference_text": "hello world", "lang": "en"},
    )
    assert resp.status_code == 200
    body = resp.json()
    assert 0 <= body["score"] <= 100
    assert body["grade"] in {"great", "good", "try_again"}
    assert [w["word"] for w in body["words"]] == ["hello", "world"]
    for w in body["words"]:
        assert w["grade"] in {"great", "good", "try_again"}


def test_deterministic() -> None:
    audio_b64 = base64.b64encode(b"fake").decode()
    req = {"audio_b64": audio_b64, "reference_text": "hi", "lang": "ja"}
    assert client.post("/infer", json=req).json() == client.post("/infer", json=req).json()


def test_unsupported_lang_409() -> None:
    audio_b64 = base64.b64encode(b"x").decode()
    resp = client.post(
        "/infer", json={"audio_b64": audio_b64, "reference_text": "x", "lang": "zh-Hant"}
    )
    assert resp.status_code == 409


def test_health() -> None:
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["service"] == "pronounce"
    assert resp.json()["healthy"] is True
