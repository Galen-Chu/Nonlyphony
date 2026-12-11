"""T1.18：GET /v1/admin/experiments/{exp_id}/export（FR-24.AC-5、FR-23.AC-4）。"""

from __future__ import annotations

import csv
import io
import uuid
from datetime import UTC, datetime, timedelta

from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, text


def _promote_to_admin(db_url: str, headers: dict[str, str]) -> None:
    """從 token 取 user，直接在 DB 提升為 system_admin（角色管理為 FR-23 後台範圍）。"""
    import jwt as pyjwt

    token = headers["Authorization"].removeprefix("Bearer ")
    payload = pyjwt.decode(token, "test-secret", algorithms=["HS256"])
    engine = create_engine(db_url)
    try:
        with engine.begin() as conn:
            conn.execute(
                text("UPDATE app_user SET role = 'system_admin' WHERE user_id = :uid"),
                {"uid": payload["sub"]},
            )
    finally:
        engine.dispose()


def _seed_participant_data(tc: TestClient, headers: dict[str, str]) -> tuple[str, str]:
    """建立 variant＋card＋review_log（含延遲測驗與混淆紀錄）＋跟讀分數。

    回傳 (user_id, card_id)。card/log 使用隨機 ID——固定 ID 在 persistent DB
    重跑時會撞 PK，讓本使用者的 sync 靜默失敗（曾使「以 cards 定位」誤判）。
    """
    with tc.stream(
        "POST",
        "/v1/phrases/translate",
        json={"text": "匯出測試句子。", "targets": ["ja"]},
        headers=headers,
    ) as resp:
        sse = "".join(resp.iter_text())
    import json as _json

    variant_id = ""
    for line in sse.splitlines():
        if line.startswith("data:") and "variant_id" in line:
            variant_id = _json.loads(line.removeprefix("data:").strip())["variant_id"]
            break
    assert variant_id

    import jwt as pyjwt

    user_id = pyjwt.decode(
        headers["Authorization"].removeprefix("Bearer "), "test-secret", algorithms=["HS256"]
    )["sub"]
    now = datetime.now(UTC)
    engine = create_engine(tc.app.state.settings.database_url.replace("+asyncpg", "+psycopg"))
    try:
        with engine.begin() as conn:
            for offset, score in ((0, 0.4), (3600, 0.8)):
                conn.execute(
                    text(
                        "INSERT INTO pronunciation_attempt"
                        " (attempt_id, user_id, variant_id, score, grade, model, created_at)"
                        " VALUES (:a, :u, :v, :s, 'good', 'mock-pronounce', :c)"
                    ),
                    {
                        "a": str(uuid.uuid4()),
                        "u": user_id,
                        "v": variant_id,
                        "s": score,
                        "c": (now + timedelta(seconds=offset)).isoformat(),
                    },
                )
    finally:
        engine.dispose()

    card_id = str(uuid.uuid4())
    sync_resp = tc.post(
        "/v1/sync",
        json={
            "cards": [
                {
                    "card_id": card_id,
                    "variant_id": variant_id,
                    "state": "review",
                    "due_at": (now + timedelta(days=1)).isoformat(),
                    "updated_at": now.isoformat(),
                }
            ],
            "review_logs": [
                {
                    "log_id": str(uuid.uuid4()),
                    "card_id": card_id,
                    "question_type": "speak_from_native",
                    "rating": 3,
                    "correct": True,
                    "reviewed_at": now.isoformat(),
                },
                {
                    "log_id": str(uuid.uuid4()),
                    "card_id": card_id,
                    "question_type": "listen_choose",
                    "rating": 1,
                    "correct": False,
                    "confused_with_lang": "es",
                    "reviewed_at": now.isoformat(),
                },
                {
                    "log_id": str(uuid.uuid4()),
                    "card_id": card_id,
                    "question_type": "speak_from_native",
                    "rating": 3,
                    "correct": True,
                    "is_delayed_test": True,
                    "reviewed_at": now.isoformat(),
                },
            ],
        },
        headers=headers,
    )
    assert sync_resp.status_code == 200, sync_resp.text
    return user_id, card_id


def _cleanup_participant_data(tc: TestClient, user_id: str, card_id: str) -> None:
    engine = create_engine(tc.app.state.settings.database_url.replace("+asyncpg", "+psycopg"))
    try:
        with engine.begin() as conn:
            conn.execute(text("DELETE FROM review_log WHERE card_id = :c"), {"c": card_id})
            conn.execute(text("DELETE FROM card WHERE card_id = :c"), {"c": card_id})
            conn.execute(
                text("DELETE FROM pronunciation_attempt WHERE user_id = :u"), {"u": user_id}
            )
    finally:
        engine.dispose()


def test_export_forbidden_for_regular_user(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-23.AC-4：非管理員 403。"""
    tc, _ = client
    resp = tc.get("/v1/admin/experiments/ab-2027-mono-vs-multi/export", headers=auth_headers)
    assert resp.status_code == 403


def test_export_csv_pseudonymized(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-24.AC-5：CSV 含分組與指標、假名化無 user_id/原文。"""
    tc, _ = client
    db_url = client[0].app.state.settings.database_url.replace("+asyncpg", "+psycopg")
    _promote_to_admin(db_url, auth_headers)

    # 同意參與（取得分組）
    tc.put(
        "/v1/me/consent",
        json={"research": True, "keep_recordings": False},
        headers=auth_headers,
    )
    tc.get("/v1/experiments/assignment", headers=auth_headers)
    user_id, card_id = _seed_participant_data(tc, auth_headers)
    try:
        resp = tc.get("/v1/admin/experiments/ab-2027-mono-vs-multi/export", headers=auth_headers)
        assert resp.status_code == 200
        assert resp.headers["content-type"].startswith("text/csv")

        rows = list(csv.DictReader(io.StringIO(resp.text)))
        # 以假名精準定位本使用者（persistent DB 可能有其他測試留下的分組）
        import hashlib

        pseudonym = hashlib.sha256(f"ab:{user_id}".encode()).hexdigest()[:16]
        mine = [r for r in rows if r["pseudonym"] == pseudonym]
        assert len(mine) == 1
        row = mine[0]
        assert row["group"] in ("A", "B")
        assert row["cards"] == "1"
        assert row["delayed_total"] == "1"
        assert row["delayed_correct"] == "1"
        assert row["wrong_total"] == "1"
        assert row["confused_total"] == "1"
        # 發音進步幅度（docs/07 §3 延後項）：同句兩次跟讀 0.4→0.8，平均差 = 0.4
        assert row["pron_progress"] == "0.4"
        # 假名化： pseudonym 非完整 UUID，且輸出不含原文欄位
        assert len(row["pseudonym"]) == 16
        assert "-" not in row["pseudonym"]
        assert "source_text" not in row
        assert "variant_text" not in row
    finally:
        _cleanup_participant_data(tc, user_id, card_id)
