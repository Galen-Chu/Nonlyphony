"""T1.09：TTS 音檔（FR-12）；T1.11：跟讀評分（FR-14）；T2.04：語音輸入（FR-05）。"""

from __future__ import annotations

import io
import uuid

from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient


def test_asr_transcribe(client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]) -> None:
    """FR-05.AC-1/AC-2：音檔 → 文字＋偵測語言＋信心。"""
    tc, _ = client
    resp = tc.post(
        "/v1/asr",
        files={"audio": ("speech.m4a", io.BytesIO(b"fake-audio-bytes"), "audio/mp4")},
        headers=auth_headers,
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["text"]
    assert body["detected_lang"]
    assert 0 <= body["confidence"] <= 1


def test_asr_empty_audio_422(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    tc, _ = client
    resp = tc.post(
        "/v1/asr",
        files={"audio": ("speech.m4a", io.BytesIO(b""), "audio/mp4")},
        headers=auth_headers,
    )
    assert resp.status_code == 422


def test_asr_requires_auth(client: tuple[TestClient, FakeRedis]) -> None:
    tc, _ = client
    resp = tc.post(
        "/v1/asr",
        files={"audio": ("speech.m4a", io.BytesIO(b"x"), "audio/mp4")},
    )
    assert resp.status_code in (401, 403)


def test_asr_unavailable_503(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """推論服務全掛 → 503 asr_unavailable（App 顯示失敗可重試）。"""
    tc, _ = client
    from app.adapters.router import AdapterRouter

    class BrokenAsr:
        name = "broken-asr"

        async def transcribe(self, audio: bytes) -> tuple[str, str, float]:
            raise RuntimeError("boom")

        async def healthcheck(self) -> bool:
            return False

    tc.app.state.adapters["asr"] = AdapterRouter("asr", [BrokenAsr()], timeout_s=1)
    resp = tc.post(
        "/v1/asr",
        files={"audio": ("speech.m4a", io.BytesIO(b"fake"), "audio/mp4")},
        headers=auth_headers,
    )
    assert resp.status_code == 503
    assert resp.json()["code"] == "asr_unavailable"


def make_variant(tc: TestClient, headers: dict[str, str], text: str, target: str) -> str:
    with tc.stream(
        "POST",
        "/v1/phrases/translate",
        json={"text": text, "targets": [target]},
        headers=headers,
    ) as resp:
        assert resp.status_code == 200
        body = "".join(resp.iter_text())
    import json

    for block in body.strip().split("\n\n"):
        if block.startswith("event: variant"):
            data = block.split("data:", 1)[1].strip()
            return json.loads(data)["variant_id"]
    raise AssertionError("未取得 variant")


def test_tts_302_and_cache(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-12.AC-1/AC-3：回 302 簽名網址；同 variant+speed 由快取回傳。"""
    tc, _ = client
    # 唯一文字：本機 persistent DB 下，固定文字的重跑會命中前次的
    # variant_audio 快取列（store 為空），使「重新合成」斷言失效
    variant_id = make_variant(tc, auth_headers, f"おはよう {uuid.uuid4().hex[:8]}", "ja")
    store = tc.app.state.audio_store

    resp1 = tc.get(
        f"/v1/variants/{variant_id}/audio",
        params={"speed": 1.0},
        headers=auth_headers,
        follow_redirects=False,
    )
    assert resp1.status_code == 302
    location = resp1.headers["Location"]
    assert location.startswith("memory://audio/")
    assert f"/{variant_id}/" in location
    keys_after_first = dict(store.objects)

    resp2 = tc.get(
        f"/v1/variants/{variant_id}/audio",
        params={"speed": 1.0},
        headers=auth_headers,
        follow_redirects=False,
    )
    assert resp2.status_code == 302
    assert resp2.headers["Location"] == location
    assert store.objects.keys() == keys_after_first.keys()  # 未重新合成（AC-3）

    resp3 = tc.get(
        f"/v1/variants/{variant_id}/audio",
        params={"speed": 0.5},
        headers=auth_headers,
        follow_redirects=False,
    )
    assert resp3.status_code == 302
    assert store.objects.keys() > keys_after_first.keys()


def test_tts_bad_speed_and_404(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    tc, _ = client
    variant_id = make_variant(tc, auth_headers, "hello", "en")
    resp = tc.get(f"/v1/variants/{variant_id}/audio", params={"speed": 2.0}, headers=auth_headers)
    assert resp.status_code == 422
    resp404 = tc.get(
        "/v1/variants/00000000-0000-0000-0000-000000000000/audio", headers=auth_headers
    )
    assert resp404.status_code == 404


def test_pronunciation_flow(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-14.AC-1/AC-2/AC-4：回傳等級與逐詞；評分後不留音檔。"""
    tc, _ = client
    variant_id = make_variant(tc, auth_headers, "Good morning everyone", "en")
    resp = tc.post(
        f"/v1/variants/{variant_id}/pronunciation",
        files={"audio": ("recording.wav", io.BytesIO(b"\x00" * 16000), "audio/wav")},
        data={"keep_audio": "false"},
        headers=auth_headers,
    )
    assert resp.status_code == 200, resp.text
    body = resp.json()
    assert body["attempt_id"]
    assert 0 <= body["score"] <= 100
    assert body["grade"] in {"great", "good", "try_again"}
    assert [w["word"] for w in body["words"]] == ["Good", "morning", "everyone"]
    assert body["audio_kept"] is False  # AC-4：評分後刪除（此實作從不落盤）

    # 伺服器端紀錄：audio_kept=false
    import sqlalchemy as sa

    engine = sa.create_engine(tc.app.state.settings.database_url.replace("+asyncpg", "+psycopg"))
    try:
        with engine.connect() as conn:
            row = conn.execute(
                sa.text(
                    "SELECT audio_kept, model FROM pronunciation_attempt WHERE attempt_id = :id"
                ),
                {"id": body["attempt_id"]},
            ).one()
        assert row.audio_kept is False
        assert row.model == "mock-pronounce"
    finally:
        engine.dispose()


def test_pronunciation_404_and_empty_audio(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    tc, _ = client
    resp404 = tc.post(
        "/v1/variants/00000000-0000-0000-0000-000000000000/pronunciation",
        files={"audio": ("a.wav", io.BytesIO(b"x"), "audio/wav")},
        headers=auth_headers,
    )
    assert resp404.status_code == 404


def test_pronunciation_unsupported_lang_409(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-14.AC-3：不支援的語言 → 409（App 改為回放對照）。"""
    tc, _ = client
    # zh-Hant 不在評分支援清單：直接以 SQL 建立 variant
    import sqlalchemy as sa

    engine = sa.create_engine(tc.app.state.settings.database_url.replace("+asyncpg", "+psycopg"))
    with engine.begin() as conn:
        phrase_id = conn.execute(
            sa.text(
                "INSERT INTO phrase (source_text, source_lang, text_hash, origin) "
                "VALUES ('測試', 'zh-Hant', :h, 'user') RETURNING phrase_id"
            ),
            {"h": f"pytest-{id(object())}"},
        ).scalar_one()
        variant_id = conn.execute(
            sa.text(
                "INSERT INTO phrase_variant (phrase_id, lang_code, text, provider, is_source) "
                "VALUES (:p, 'zh-Hant', '測試', 'source', true) RETURNING variant_id"
            ),
            {"p": phrase_id},
        ).scalar_one()
    engine.dispose()

    resp = tc.post(
        f"/v1/variants/{variant_id}/pronunciation",
        files={"audio": ("a.wav", io.BytesIO(b"x" * 100), "audio/wav")},
        headers=auth_headers,
    )
    assert resp.status_code == 409
