"""T2.10：AI 家教（FR-21）。"""

from __future__ import annotations

import json
import os
import uuid
from typing import ClassVar

from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient

from tests.test_v1_translate_contrast import do_translate


def parse_sse(text: str) -> list[tuple[str, dict]]:
    events = []
    for block in text.strip().split("\n\n"):
        if not block.strip():
            continue
        event = ""
        data = ""
        for line in block.split("\n"):
            if line.startswith("event:"):
                event = line.removeprefix("event:").strip()
            elif line.startswith("data:"):
                data = line.removeprefix("data:").strip()
        events.append((event, json.loads(data) if data else {}))
    return events


def make_variant(tc: TestClient, headers: dict[str, str]) -> str:
    _, events = do_translate(
        tc, headers, {"text": f"你好{uuid.uuid4().hex[:4]}", "targets": ["ja"]}
    )
    return events[1][1]["variant_id"]


class _SpyLLM:
    """記錄提示詞並回放固定串流（驗證 AC-1/AC-2 的提示詞內容）。"""

    name = "spy-llm"
    calls: ClassVar[list[tuple[str, str]]] = []

    async def complete_json(self, system: str, user: str, schema: dict) -> dict:  # pragma: no cover
        raise NotImplementedError

    def stream(self, system: str, user: str):
        _SpyLLM.calls.append((system, user))

        async def gen():
            for token in ["這是 ", "以母語 ", "串流的回答。"]:
                yield token

        return gen()

    async def healthcheck(self) -> bool:
        return True


def test_tutor_ask_streams_deltas(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-21.AC-1：SSE delta→done，回答為母語（mock 串流）。"""
    tc, _ = client
    variant_id = make_variant(tc, auth_headers)

    with tc.stream(
        "POST",
        "/v1/tutor/ask",
        json={"variant_id": variant_id, "question": "為什麼日文的語序是這樣？"},
        headers=auth_headers,
    ) as resp:
        assert resp.status_code == 200
        events = parse_sse("".join(resp.iter_text()))
    names = [e for e, _ in events]
    assert names[0] == "delta"
    assert names[-1] == "done"
    answer = "".join(d["text"] for e, d in events if e == "delta")
    assert answer  # 非空回答


def test_tutor_prompt_carries_context_and_guardrails(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-21.AC-1/AC-2：提示詞含原文/譯文/母語/歷史；系統提示含離題婉拒。"""
    tc, _ = client
    variant_id = make_variant(tc, auth_headers)

    from app.adapters.router import AdapterRouter

    tc.app.state.adapters["llm"] = AdapterRouter("llm", [_SpyLLM()], timeout_s=5)
    with tc.stream(
        "POST",
        "/v1/tutor/ask",
        json={
            "variant_id": variant_id,
            "question": "は 和 が 有什麼不同？",
            "history": [
                {"role": "user", "content": "上一個問題"},
                {"role": "assistant", "content": "上一個回答"},
            ],
        },
        headers=auth_headers,
    ) as resp:
        assert resp.status_code == 200

    system, user_prompt = _SpyLLM.calls[-1]
    # AC-2：離題婉拒＋引導回學習（系統提示）
    assert "politely decline" in system
    # AC-1：以學習者母語回答
    assert "native language" in system
    # 上下文：原文、譯文、母語、歷史與問題
    assert "Source sentence (zh-Hant)" in user_prompt
    assert "Translation (ja)" in user_prompt
    assert "Learner's native language: zh-Hant" in user_prompt
    assert "Learner: 上一個問題" in user_prompt
    assert "Tutor: 上一個回答" in user_prompt
    assert "Question: は 和 が 有什麼不同？" in user_prompt


def test_tutor_validation_and_not_found(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    tc, _ = client
    variant_id = make_variant(tc, auth_headers)

    unknown = "00000000-0000-0000-0000-000000000000"
    resp = tc.post(
        "/v1/tutor/ask", json={"variant_id": unknown, "question": "？"}, headers=auth_headers
    )
    assert resp.status_code == 404

    resp = tc.post(
        "/v1/tutor/ask",
        json={"variant_id": variant_id, "question": "x" * 301},
        headers=auth_headers,
    )
    assert resp.status_code == 422

    resp = tc.post(
        "/v1/tutor/ask",
        json={
            "variant_id": variant_id,
            "question": "？",
            "history": [{"role": "user", "content": "h"} for _ in range(7)],  # 上限 6
        },
        headers=auth_headers,
    )
    assert resp.status_code == 422

    resp = tc.post("/v1/tutor/ask", json={"variant_id": variant_id, "question": "？"})
    assert resp.status_code in (401, 403)


def test_tutor_daily_limit_429(client: tuple[TestClient, FakeRedis]) -> None:
    """FR-21／FR-26：tutor_questions 超過每日上限 → 429＋Retry-After。"""
    _tc, fake = client
    from fastapi.testclient import TestClient as TC

    from app.api import deps
    from app.core.settings import Settings
    from app.main import create_isolated_app

    settings = Settings(
        database_url=os.environ.get("DATABASE_URL_TEST", "").replace("+psycopg", "+asyncpg"),
        inference_profile="mock",
        daily_limit_tutor=1,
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
        _, events = do_translate(tc2, headers, {"text": "你好", "targets": ["ja"]})
        variant_id = events[1][1]["variant_id"]

        with tc2.stream(
            "POST",
            "/v1/tutor/ask",
            json={"variant_id": variant_id, "question": "第一問"},
            headers=headers,
        ) as r1:
            assert r1.status_code == 200
        r2 = tc2.post(
            "/v1/tutor/ask",
            json={"variant_id": variant_id, "question": "第二問"},
            headers=headers,
        )
        assert r2.status_code == 429
        assert r2.json()["code"] == "daily_limit_exceeded"
        assert int(r2.headers["Retry-After"]) >= 1
    deps.set_redis_singleton(fake)  # type: ignore[arg-type]


def test_tutor_all_impls_failed_emits_error(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """LLM 全掛 → SSE error 事件（App 可重試）。"""
    tc, _ = client
    variant_id = make_variant(tc, auth_headers)

    from app.adapters.router import AdapterRouter

    class BrokenLLM:
        name = "broken-llm"

        async def complete_json(
            self, system: str, user: str, schema: dict
        ) -> dict:  # pragma: no cover
            raise NotImplementedError

        def stream(self, system: str, user: str):
            async def gen():
                raise RuntimeError("boom")
                yield ""  # pragma: no cover

            return gen()

        async def healthcheck(self) -> bool:
            return False

    tc.app.state.adapters["llm"] = AdapterRouter("llm", [BrokenLLM()], timeout_s=1)
    with tc.stream(
        "POST",
        "/v1/tutor/ask",
        json={"variant_id": variant_id, "question": "？"},
        headers=auth_headers,
    ) as resp:
        assert resp.status_code == 200  # SSE 已開始
        events = parse_sse("".join(resp.iter_text()))
    assert ("error", {"code": "tutor_unavailable", "retryable": True}) in events
