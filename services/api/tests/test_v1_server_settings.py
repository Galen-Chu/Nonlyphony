"""T1.02：GET /v1/server/info、GET /v1/languages（FR-03／FR-26）。"""

from __future__ import annotations

from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient


def test_server_info_shape(client: tuple[TestClient, FakeRedis]) -> None:
    tc, _ = client
    resp = tc.get("/v1/server/info")
    assert resp.status_code == 200
    body = resp.json()
    assert body["api_version"]
    assert sorted(body["target_languages"]) == ["de", "en", "es", "fr", "ja", "ko"]
    assert set(body["native_languages"]) == {"zh-Hant", "en"}
    assert body["features"]["contrast"] is True
    assert body["features"]["tutor"] is False
    assert "en" in body["features"]["pronunciation"]
    assert body["daily_limits"] is None  # 自架／開發預設不設限


def test_languages_list(client: tuple[TestClient, FakeRedis]) -> None:
    tc, _ = client
    resp = tc.get("/v1/languages")
    assert resp.status_code == 200
    langs = resp.json()
    assert len(langs) == 7
    by_code = {row["lang_code"]: row for row in langs}
    ja = by_code["ja"]
    assert ja["romanization"] == "hepburn"
    assert ja["family"] == "japonic"
    assert ja["tts_supported"] is True
    # is_target 不在 openapi Language 契約中（App 由 /server/info 取得）


def test_me_languages_roundtrip(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """T1.03（後端）：PUT/GET /v1/me/languages。"""
    tc, _ = client
    put = tc.put(
        "/v1/me/languages",
        json={"native_lang": "zh-Hant", "targets": ["ja", "es", "en"]},
        headers=auth_headers,
    )
    assert put.status_code == 200
    got = tc.get("/v1/me/languages", headers=auth_headers)
    assert got.status_code == 200
    body = got.json()
    assert body["native_lang"] == "zh-Hant"
    assert body["targets"] == ["ja", "es", "en"]  # 順序＝顯示與播放順序


def test_me_languages_rejects_duplicates(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    tc, _ = client
    resp = tc.put(
        "/v1/me/languages",
        json={"native_lang": "zh-Hant", "targets": ["ja", "ja"]},
        headers=auth_headers,
    )
    assert resp.status_code == 422
    assert resp.json()["code"] == "duplicate_targets"


def test_me_consent_204(client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]) -> None:
    tc, _ = client
    resp = tc.put(
        "/v1/me/consent", json={"research": True, "keep_recordings": False}, headers=auth_headers
    )
    assert resp.status_code == 204
