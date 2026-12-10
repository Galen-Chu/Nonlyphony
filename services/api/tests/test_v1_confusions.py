"""T2.08：GET /v1/phrases/{phrase_id}/confusions（FR-11）。"""

from __future__ import annotations

import json
import os
from collections.abc import Iterator
from typing import TYPE_CHECKING

import pytest
from sqlalchemy import create_engine, text

if TYPE_CHECKING:
    from fakeredis.aioredis import FakeRedis
    from fastapi.testclient import TestClient

RULE_ID = "es-en-false-friend-embarazada"
SENTENCE = "Estoy embarazada y muy cansada."
DB_URL = os.environ.get("DATABASE_URL_TEST")


def _translate_es(tc: TestClient, headers: dict[str, str]) -> str:
    """source_lang=es、目標 es → 原文透傳，建立 phrase 與 es variant。"""
    resp = tc.post(
        "/v1/phrases/translate",
        json={"text": SENTENCE, "source_lang": "es", "targets": ["es"]},
        headers=headers,
    )
    assert resp.status_code == 200
    done = [
        json.loads(line.removeprefix("data:").strip())
        for line in resp.text.splitlines()
        if line.startswith("data:") and '"phrase_id"' in line and '"detected"' not in line
    ]
    phrase_id = done[-1]["phrase_id"]
    assert isinstance(phrase_id, str)
    return phrase_id


def _set_targets(tc: TestClient, headers: dict[str, str]) -> None:
    """母語 zh-Hant、目標 es＋en → user_langs 含規則的 lang_b=en。"""
    resp = tc.put(
        "/v1/me/languages",
        json={"native_lang": "zh-Hant", "targets": ["es", "en"], "show_ipa": False},
        headers=headers,
    )
    assert resp.status_code == 200


@pytest.fixture()
def rule_enabled_restored() -> Iterator[None]:
    """AC-2 測試停用規則後還原啟用狀態（seed 為 ON CONFLICT DO UPDATE）。"""
    if not DB_URL:  # pragma: no cover
        pytest.skip("需設定 DATABASE_URL_TEST")
    engine = create_engine(DB_URL)
    with engine.begin() as conn:
        original = conn.execute(
            text("SELECT enabled FROM confusion_rule WHERE rule_id = :rid"), {"rid": RULE_ID}
        ).scalar_one()
    yield
    with engine.begin() as conn:
        conn.execute(
            text("UPDATE confusion_rule SET enabled = :v, updated_at = now() WHERE rule_id = :rid"),
            {"v": original, "rid": RULE_ID},
        )
    engine.dispose()


def test_confusions_hit_for_enabled_rule(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-11.AC-1：命中啟用中的規則 → 回傳標記（含位置與母語說明）。"""
    tc, _ = client
    _set_targets(tc, auth_headers)
    phrase_id = _translate_es(tc, auth_headers)

    resp = tc.get(
        f"/v1/phrases/{phrase_id}/confusions", params={"langs": "es"}, headers=auth_headers
    )
    assert resp.status_code == 200
    hits = resp.json()
    assert len(hits) >= 1
    hit = hits[0]
    assert hit["rule_id"] == RULE_ID
    assert hit["type"] == "false_friend"
    assert hit["lang"] == "es"
    assert 0 <= hit["start"] < hit["end"] <= len(SENTENCE)
    assert "embarazada" in SENTENCE[hit["start"] : hit["end"]].lower()
    assert hit["explanation"]  # 以母語（zh-Hant）呈現


def test_confusions_disabled_rule_yields_no_hit(
    client: tuple[TestClient, FakeRedis],
    auth_headers: dict[str, str],
    rule_enabled_restored: None,
) -> None:
    """FR-11.AC-2：規則停用 → 不標記。"""
    tc, _ = client
    _set_targets(tc, auth_headers)
    phrase_id = _translate_es(tc, auth_headers)

    engine = create_engine(DB_URL) if DB_URL else None
    assert engine is not None, "需設定 DATABASE_URL_TEST"
    with engine.begin() as conn:
        conn.execute(
            text("UPDATE confusion_rule SET enabled = false WHERE rule_id = :rid"),
            {"rid": RULE_ID},
        )
    engine.dispose()

    resp = tc.get(
        f"/v1/phrases/{phrase_id}/confusions", params={"langs": "es"}, headers=auth_headers
    )
    assert resp.status_code == 200
    assert all(h["rule_id"] != RULE_ID for h in resp.json())


def test_confusions_requires_lang_b_in_user_langs(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """docs/05 §3：lang_b=en 不在使用者語言集合（僅 zh-Hant＋es）→ 不觸發。"""
    tc, _ = client
    resp = tc.put(
        "/v1/me/languages",
        json={"native_lang": "zh-Hant", "targets": ["es"], "show_ipa": False},
        headers=auth_headers,
    )
    assert resp.status_code == 200
    phrase_id = _translate_es(tc, auth_headers)

    resp = tc.get(
        f"/v1/phrases/{phrase_id}/confusions", params={"langs": "es"}, headers=auth_headers
    )
    assert resp.status_code == 200
    assert resp.json() == []


def test_confusions_not_found_and_validation(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """未知 phrase → 404；格式錯誤 → 422；langs 空 → 422。"""
    tc, _ = client
    _set_targets(tc, auth_headers)
    phrase_id = _translate_es(tc, auth_headers)

    unknown = "00000000-0000-0000-0000-000000000000"
    resp = tc.get(f"/v1/phrases/{unknown}/confusions", params={"langs": "es"}, headers=auth_headers)
    assert resp.status_code == 404

    resp = tc.get("/v1/phrases/not-a-uuid/confusions", params={"langs": "es"}, headers=auth_headers)
    assert resp.status_code == 422

    resp = tc.get(
        f"/v1/phrases/{phrase_id}/confusions", params={"langs": " , "}, headers=auth_headers
    )
    assert resp.status_code == 422
