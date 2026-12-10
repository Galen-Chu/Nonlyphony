"""T2.09：官方主題句庫（FR-20）。"""

from __future__ import annotations

from uuid import uuid4

from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, text

from tests.conftest import DB_URL


def test_phrasebook_lists_official_by_native_lang(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-20.AC-1：依主題列出官方句（母語 zh-Hant 版本）。"""
    tc, _ = client
    resp = tc.get("/v1/phrasebook", params={"langs": "ja"}, headers=auth_headers)
    assert resp.status_code == 200
    entries = resp.json()
    assert len(entries) >= 20  # 種子 30 句（zh-Hant 與 en 各一列）
    assert {e["topic"] for e in entries} == {"travel", "work", "daily"}
    for e in entries:
        assert e["phrase_id"]
        assert e["source_text"]
        assert e["variants"] == []  # 尚未有人工校對譯文

    resp_t = tc.get(
        "/v1/phrasebook", params={"langs": "ja", "topic": "travel"}, headers=auth_headers
    )
    assert resp_t.status_code == 200
    travel = resp_t.json()
    assert travel
    assert all(e["topic"] == "travel" for e in travel)
    assert len(travel) < len(entries)


def test_phrasebook_reviewed_variant_flag(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-20.AC-2：人工校對譯文（reviewed=true）隨句回傳供標示。"""
    tc, _ = client
    resp = tc.get("/v1/phrasebook", params={"langs": "ja"}, headers=auth_headers)
    first = resp.json()[0]
    phrase_id = first["phrase_id"]

    assert DB_URL is not None
    engine = create_engine(DB_URL)
    variant_id = uuid4()
    try:
        with engine.begin() as conn:
            conn.execute(
                text(
                    """
                    INSERT INTO phrase_variant
                        (variant_id, phrase_id, lang_code, register, text, romanization,
                         ipa, is_source, reviewed, provider)
                    VALUES
                        (:vid, CAST(:pid AS uuid), 'ja', 'neutral', :body, NULL, NULL,
                         false, true, 'official')
                    """
                ),
                {"vid": str(variant_id), "pid": phrase_id, "body": "校對过的訳文"},
            )

        resp2 = tc.get("/v1/phrasebook", params={"langs": "ja"}, headers=auth_headers)
        entry = next(e for e in resp2.json() if e["phrase_id"] == phrase_id)
        assert entry["variants"], "插入的校對譯文未回傳"
        reviewed = [v for v in entry["variants"] if v["variant_id"] == str(variant_id)]
        assert len(reviewed) == 1
        assert reviewed[0]["reviewed"] is True  # AC-2 標示依據
        assert reviewed[0]["lang"] == "ja"
    finally:
        # persistent DB 重跑防護：清除本測試插入的列
        with engine.begin() as conn:
            conn.execute(
                text("DELETE FROM phrase_variant WHERE variant_id = :vid"),
                {"vid": str(variant_id)},
            )
        engine.dispose()


def test_phrasebook_validation(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    tc, _ = client
    resp = tc.get("/v1/phrasebook", params={"langs": " , "}, headers=auth_headers)
    assert resp.status_code == 422
    resp = tc.get("/v1/phrasebook", params={"langs": "ja", "topic": "sports"}, headers=auth_headers)
    assert resp.status_code == 422
    resp = tc.get("/v1/phrasebook", params={"langs": "ja"})
    assert resp.status_code in (401, 403)
