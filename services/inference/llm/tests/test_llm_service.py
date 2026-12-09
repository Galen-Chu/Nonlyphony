"""llm 服務 mock 契約測試。"""

from __future__ import annotations

import json

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)

SCHEMA = {
    "type": "object",
    "required": ["explain_lang", "sections"],
    "properties": {
        "explain_lang": {"type": "string"},
        "sections": {
            "type": "array",
            "items": {
                "type": "object",
                "required": ["type", "title", "body"],
                "properties": {
                    "type": {"type": "string", "enum": ["word_order", "key_words"]},
                    "title": {"type": "string"},
                    "body": {"type": "string"},
                },
            },
        },
    },
}


def test_infer_json_schema_instance() -> None:
    resp = client.post("/infer", json={"system": "s", "user": "u", "schema": SCHEMA})
    assert resp.status_code == 200
    out = resp.json()["json"]
    assert out["explain_lang"]
    section = out["sections"][0]
    assert section["type"] in {"word_order", "key_words"}
    assert {"type", "title", "body"} <= set(section)


def test_stream_sse_format() -> None:
    with client.stream("POST", "/stream", json={"system": "s", "user": "hello there"}) as resp:
        assert resp.status_code == 200
        assert resp.headers["content-type"].startswith("text/event-stream")
        lines = [line for line in resp.iter_lines() if line.startswith("data:")]
    assert lines, "應有 SSE data 行"
    assert lines[-1] == "data: [DONE]"
    deltas = [json.loads(line.removeprefix("data: ").strip())["delta"] for line in lines[:-1]]
    assert all(d for d in deltas)
    assert "hello" in "".join(deltas)


def test_health() -> None:
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["service"] == "llm"
    assert resp.json()["healthy"] is True
