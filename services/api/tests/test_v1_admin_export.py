"""T1.18：GET /v1/admin/experiments/{exp_id}/export（FR-24.AC-5、FR-23.AC-4）。"""

from __future__ import annotations

import csv
import io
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


def _seed_participant_data(tc: TestClient, headers: dict[str, str]) -> None:
    """建立 variant＋card＋review_log（含延遲測驗與混淆紀錄）。"""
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

    now = datetime.now(UTC)
    card_id = "33333333-3333-3333-3333-333333333333"
    tc.post(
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
                    "log_id": "44444444-4444-4444-4444-444444444441",
                    "card_id": card_id,
                    "question_type": "speak_from_native",
                    "rating": 3,
                    "correct": True,
                    "reviewed_at": now.isoformat(),
                },
                {
                    "log_id": "44444444-4444-4444-4444-444444444442",
                    "card_id": card_id,
                    "question_type": "listen_choose",
                    "rating": 1,
                    "correct": False,
                    "confused_with_lang": "es",
                    "reviewed_at": now.isoformat(),
                },
                {
                    "log_id": "44444444-4444-4444-4444-444444444443",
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
    _seed_participant_data(tc, auth_headers)

    resp = tc.get("/v1/admin/experiments/ab-2027-mono-vs-multi/export", headers=auth_headers)
    assert resp.status_code == 200
    assert resp.headers["content-type"].startswith("text/csv")

    rows = list(csv.DictReader(io.StringIO(resp.text)))
    # 其他測試可能已在同實驗建立分組：以「有卡片資料」定位本使用者
    mine = [r for r in rows if r["cards"] != "0"]
    assert len(mine) == 1
    row = mine[0]
    assert row["group"] in ("A", "B")
    assert row["cards"] == "1"
    assert row["delayed_total"] == "1"
    assert row["delayed_correct"] == "1"
    assert row["wrong_total"] == "1"
    assert row["confused_total"] == "1"
    # 假名化： pseudonym 非完整 UUID，且輸出不含原文欄位
    assert len(row["pseudonym"]) == 16
    assert "-" not in row["pseudonym"]
    assert "source_text" not in row
    assert "variant_text" not in row
