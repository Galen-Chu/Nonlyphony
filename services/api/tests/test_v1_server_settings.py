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
    # 評估模式（mock）：端點可試用，如實宣告
    assert body["features"]["tutor"] is True
    assert body["features"]["asr"] is True
    assert "en" in body["features"]["pronunciation"]
    assert body["daily_limits"] is None  # 自架／開發預設不設限


def test_server_info_正式模式只宣告真實模型(client: tuple[TestClient, FakeRedis]) -> None:
    from app.adapters.router import build_routers
    from app.core.settings import Settings

    tc, _ = client
    app = tc.app
    original = (app.state.settings, app.state.adapters)  # type: ignore[attr-defined]
    try:
        for llm_model, expect_tutor in (("", False), ("some-llm", True)):
            settings = Settings(
                inference_profile="cpu",
                llm_model=llm_model,
                _env_file=None,  # type: ignore[call-arg]
            )
            app.state.settings = settings  # type: ignore[attr-defined]
            app.state.adapters = build_routers(settings)  # type: ignore[attr-defined]
            features = tc.get("/v1/server/info").json()["features"]
            assert features["tutor"] is expect_tutor
            assert features["contrast"] is expect_tutor
            assert features["asr"] is True  # 預設接 Whisper 服務
            assert features["pronunciation"] == []  # 評分模型未設定：不給假分數
    finally:
        app.state.settings, app.state.adapters = original  # type: ignore[attr-defined]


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
    resp = tc.put("/v1/me/consent", json={"research": True}, headers=auth_headers)
    assert resp.status_code == 204
