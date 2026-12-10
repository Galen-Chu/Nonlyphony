"""T1.17：POST /v1/sync（FR-24 AC-3/4）——假名化上傳、最新者勝、log 只增不改。"""

from __future__ import annotations

from datetime import UTC, datetime, timedelta

from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient


def _consent(tc: TestClient, headers: dict[str, str]) -> None:
    resp = tc.put(
        "/v1/me/consent",
        json={"research": True, "keep_recordings": False},
        headers=headers,
    )
    assert resp.status_code == 204


def _card(
    card_id: str,
    updated_at: datetime,
    reps: int = 1,
    deleted: bool = False,
    variant_id: str = "00000000-0000-0000-0000-0000000000aa",
) -> dict:
    return {
        "card_id": card_id,
        "variant_id": variant_id,
        "stability": 3.5,
        "difficulty": 4.2,
        "reps": reps,
        "lapses": 0,
        "state": "learning",
        "due_at": (datetime.now(UTC) + timedelta(days=1)).isoformat(),
        "deleted": deleted,
        "updated_at": updated_at.isoformat(),
    }


def _log(log_id: str, reviewed_at: datetime, card_id: str) -> dict:
    return {
        "log_id": log_id,
        "card_id": card_id,
        "question_type": "listen_choose",
        "rating": 3,
        "correct": True,
        "confused_with_lang": "es",
        "pronunciation_grade": None,
        "is_delayed_test": False,
        "reviewed_at": reviewed_at.isoformat(),
    }


def test_sync_requires_consent(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-24.AC-4：未同意 → 403 不上傳。"""
    tc, _ = client
    resp = tc.post("/v1/sync", json={"cards": [], "review_logs": []}, headers=auth_headers)
    assert resp.status_code == 403


def test_sync_upload_and_newer_wins(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-24.AC-3：上傳成功；card 以 updated_at 較新者為準；log 只增不改。"""
    tc, _ = client
    _consent(tc, auth_headers)

    # 建立真實 variant（card.variant_id 有 FK）
    with tc.stream(
        "POST",
        "/v1/phrases/translate",
        json={"text": "同步測試句子。", "targets": ["ja"]},
        headers=auth_headers,
    ) as resp_stream:
        sse = "".join(resp_stream.iter_text())
    variant_id = ""
    for line in sse.splitlines():
        if line.startswith("data:") and "variant_id" in line:
            import json as _json

            variant_id = _json.loads(line.removeprefix("data:").strip())["variant_id"]
            break
    assert variant_id

    card_id = "11111111-1111-1111-1111-111111111111"
    t0 = datetime.now(UTC) - timedelta(minutes=10)
    resp = tc.post(
        "/v1/sync",
        json={
            "since": None,
            "cards": [_card(card_id, t0, reps=1, variant_id=variant_id)],
            "review_logs": [_log("22222222-2222-2222-2222-222222222222", t0, card_id=card_id)],
        },
        headers=auth_headers,
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["server_time"]
    assert len(body["cards"]) == 1
    assert body["cards"][0]["reps"] == 1
    assert len(body["review_logs"]) == 1
    # 假名化：回傳不含任何原文（Card/ReviewLog 結構本來就沒有文字欄位，NFR-10）
    assert "source_text" not in body["cards"][0]
    assert "variant_text" not in body["cards"][0]

    # 舊資料不覆蓋新資料（updated_at 較舊 → 忽略）
    older = t0 - timedelta(minutes=5)
    resp2 = tc.post(
        "/v1/sync",
        json={"cards": [_card(card_id, older, reps=99, variant_id=variant_id)]},
        headers=auth_headers,
    )
    assert resp2.json()["cards"][0]["reps"] == 1

    # 新資料覆蓋（updated_at 較新）
    newer = t0 + timedelta(minutes=5)
    resp3 = tc.post(
        "/v1/sync",
        json={"cards": [_card(card_id, newer, reps=2, variant_id=variant_id)]},
        headers=auth_headers,
    )
    assert resp3.json()["cards"][0]["reps"] == 2

    # 重複的 review_log 不重複建立（on conflict do nothing；計數由 since 過濾）
    resp4 = tc.post(
        "/v1/sync",
        json={"review_logs": [_log("22222222-2222-2222-2222-222222222222", t0, card_id=card_id)]},
        headers=auth_headers,
    )
    assert len(resp4.json()["review_logs"]) == 1

    # since 過濾：晚於 t0 之後無新 log → 空清單
    resp5 = tc.post(
        "/v1/sync",
        json={"since": (t0 + timedelta(minutes=1)).isoformat()},
        headers=auth_headers,
    )
    assert resp5.json()["review_logs"] == []
