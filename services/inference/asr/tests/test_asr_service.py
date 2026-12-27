"""asr 服務 mock 契約測試。"""

from __future__ import annotations

import base64
import sys
import time
from types import SimpleNamespace

import pytest
from fastapi.testclient import TestClient

from app.main import app, create_app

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


def test_模型模式_啟動時載入並辨識(monkeypatch: pytest.MonkeyPatch) -> None:
    loaded: list[str] = []

    class FakeWhisper:
        def __init__(self, size: str, download_root: str) -> None:
            loaded.append(size)

        def transcribe(self, audio: object) -> tuple[object, object]:
            segments = (SimpleNamespace(text=t) for t in (" hello", " world"))
            return segments, SimpleNamespace(language="en", language_probability=0.75)

    monkeypatch.setitem(sys.modules, "faster_whisper", SimpleNamespace(WhisperModel=FakeWhisper))
    monkeypatch.setenv("INFERENCE_PROFILE", "cpu")
    monkeypatch.setenv("WHISPER_MODEL", "small")
    with TestClient(create_app()) as tc:
        deadline = time.monotonic() + 5
        while not tc.get("/health").json()["healthy"] and time.monotonic() < deadline:
            time.sleep(0.01)
        assert tc.get("/health").json()["healthy"] is True
        body = tc.post("/infer", json={"audio_b64": base64.b64encode(b"x").decode()}).json()
    assert body == {"text": "hello world", "lang": "en", "confidence": 0.75}
    assert loaded == ["small"]
