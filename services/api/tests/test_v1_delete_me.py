"""FR-01.AC-4、ADR-020：DELETE /v1/me 立即刪除伺服器端個人資料。"""

from __future__ import annotations

import uuid
from collections.abc import Iterator
from typing import Any

import pytest
from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient
from sqlalchemy import Connection, create_engine, text

pytestmark = pytest.mark.db

from tests.conftest import DB_URL  # noqa: E402
from tests.test_v1_admin import _headers_for_role  # noqa: E402


@pytest.fixture()
def db(migrated_db: None) -> Iterator[Connection]:
    engine = create_engine(DB_URL, isolation_level="AUTOCOMMIT")
    try:
        with engine.connect() as conn:
            yield conn
    finally:
        engine.dispose()


def _guest(tc: TestClient) -> tuple[str, dict[str, str], str]:
    device = f"device-{uuid.uuid4()}"
    body = tc.post(
        "/v1/auth/anonymous", json={"device_id": device, "native_lang": "zh-Hant"}
    ).json()
    return body["user_id"], {"Authorization": f"Bearer {body['access_token']}"}, device


def _seed(db: Connection, user_id: str) -> dict[str, str]:
    """在每張與使用者關聯的表各放一筆，並建立一句已公開的社群句。"""
    ids = {k: str(uuid.uuid4()) for k in ("phrase", "variant", "card", "log", "contribution")}
    params: dict[str, Any] = {**ids, "u": user_id, "hash": uuid.uuid4().hex}
    params["exp"] = f"exp-{params['hash']}"
    for sql in (
        "INSERT INTO phrase (phrase_id, source_text, source_lang, text_hash, origin)"
        " VALUES (:phrase, '刪除測試', 'zh-Hant', :hash, 'community')",
        "INSERT INTO phrase_variant (variant_id, phrase_id, lang_code, text, provider)"
        " VALUES (:variant, :phrase, 'ja', 'テスト', 'mock')",
        "INSERT INTO experiment (exp_id, name, groups, active) VALUES (:exp, 't', '{}', false)",
        "INSERT INTO user_language (user_id, lang_code, position) VALUES (:u, 'ja', 0)",
        "INSERT INTO card (card_id, user_id, variant_id) VALUES (:card, :u, :variant)",
        "INSERT INTO review_log (log_id, card_id, question_type, rating, correct, reviewed_at)"
        " VALUES (:log, :card, 'cloze', 3, true, now())",
        "INSERT INTO pronunciation_attempt (user_id, variant_id, model)"
        " VALUES (:u, :variant, 'mock')",
        "INSERT INTO translation_report (variant_id, user_id, category)"
        " VALUES (:variant, :u, 'other')",
        "INSERT INTO experiment_assignment (exp_id, user_id, group_key) VALUES (:exp, :u, 'A')",
        "INSERT INTO usage_daily (user_id, day) VALUES (:u, current_date)",
        "INSERT INTO community_contribution (contribution_id, source_text, source_lang,"
        " text_hash, status, submitted_by, cc0_consented_at, phrase_id)"
        " VALUES (:contribution, '刪除測試', 'zh-Hant', :hash, 'approved', :u, now(), :phrase)",
    ):
        db.execute(text(sql), params)
    return {**ids, "exp": params["exp"], "u": user_id}


def _user_columns(db: Connection) -> list[tuple[str, str]]:
    """所有參照 app_user 的欄位——日後新增資料表時，這個測試會一併涵蓋。"""
    rows = db.execute(
        text(
            "SELECT conrelid::regclass::text, attname FROM pg_constraint"
            " JOIN pg_attribute ON attrelid = conrelid AND attnum = conkey[1]"
            " WHERE contype = 'f' AND confrelid = 'app_user'::regclass"
        )
    )
    return [(r[0], r[1]) for r in rows]


def _count(db: Connection, table: str, column: str, value: str) -> int:
    sql = f"SELECT count(*) FROM {table} WHERE {column} = :v"
    return int(db.execute(text(sql), {"v": value}).scalar_one())


def _drop_seed(db: Connection, ids: dict[str, str]) -> None:
    # 先刪使用者：關聯資料由外鍵串聯移除，句子與實驗才刪得掉
    db.execute(text("DELETE FROM app_user WHERE user_id = :u"), ids)
    db.execute(text("DELETE FROM phrase WHERE phrase_id = :phrase"), ids)
    db.execute(text("DELETE FROM experiment WHERE exp_id = :exp"), ids)


def test_刪除後所有關聯資料都不存在(client: tuple[TestClient, FakeRedis], db: Connection) -> None:
    tc, _ = client
    user_id, headers, device = _guest(tc)
    other_id, other_headers, _ = _guest(tc)
    ids = _seed(db, user_id)
    try:
        columns = _user_columns(db)
        owned = [(t, c) for t, c in columns if c in ("user_id", "submitted_by")]
        for table, column in owned:
            assert _count(db, table, column, user_id) == 1, f"{table} 未放入測試資料"

        assert tc.delete("/v1/me", headers=headers).status_code == 204

        assert _count(db, "app_user", "user_id", user_id) == 0
        for table, column in columns:
            assert _count(db, table, column, user_id) == 0, table
        assert _count(db, "review_log", "log_id", ids["log"]) == 0
        # 已公開的句子保留；其他使用者不受影響
        assert _count(db, "phrase", "phrase_id", ids["phrase"]) == 1
        assert _count(db, "app_user", "user_id", other_id) == 1
        assert tc.get("/v1/experiments/assignment", headers=other_headers).status_code == 204

        # 原 Token 失效；同一裝置再次使用時是全新的身分
        assert tc.get("/v1/experiments/assignment", headers=headers).status_code == 401
        again = tc.post(
            "/v1/auth/anonymous", json={"device_id": device, "native_lang": "zh-Hant"}
        ).json()
        assert again["user_id"] != user_id
    finally:
        _drop_seed(db, ids)


def test_審核者刪除後保留審核過的資料(client: tuple[TestClient, FakeRedis], db: Connection) -> None:
    tc, _ = client
    user_id, _, _ = _guest(tc)
    ids = _seed(db, user_id)
    try:
        headers = _headers_for_role("content_admin")
        params = {
            **ids,
            "a": db.execute(
                text(
                    "SELECT user_id FROM app_user WHERE role = 'content_admin'"
                    " ORDER BY created_at DESC LIMIT 1"
                )
            ).scalar_one(),
        }
        db.execute(
            text(
                "UPDATE community_contribution SET reviewed_by = :a"
                " WHERE contribution_id = :contribution"
            ),
            params,
        )
        db.execute(
            text("UPDATE translation_report SET resolved_by = :a WHERE variant_id = :variant"),
            params,
        )
        assert tc.delete("/v1/me", headers=headers).status_code == 204
        assert _count(db, "community_contribution", "submitted_by", user_id) == 1
        assert _count(db, "translation_report", "user_id", user_id) == 1
    finally:
        _drop_seed(db, ids)


def test_未帶_token_不能刪除(client: tuple[TestClient, FakeRedis]) -> None:
    tc, _ = client
    assert tc.delete("/v1/me").status_code == 401
