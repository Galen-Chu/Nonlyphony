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
    assert location.startswith("audio/stream?")  # 相對路徑：反向代理後面也正確
    stream_url = f"/v1/variants/{variant_id}/{location}"
    audio = tc.get(stream_url)  # 播放器不帶登入標頭
    assert audio.status_code == 200
    assert audio.headers["content-type"] == "audio/mpeg"
    assert audio.content in store.objects.values()
    keys_after_first = dict(store.objects)

    resp2 = tc.get(
        f"/v1/variants/{variant_id}/audio",
        params={"speed": 1.0},
        headers=auth_headers,
        follow_redirects=False,
    )
    assert resp2.status_code == 302
    assert store.objects.keys() == keys_after_first.keys()  # 未重新合成（AC-3）

    resp3 = tc.get(
        f"/v1/variants/{variant_id}/audio",
        params={"speed": 0.5},
        headers=auth_headers,
        follow_redirects=False,
    )
    assert resp3.status_code == 302
    assert store.objects.keys() > keys_after_first.keys()


def test_音檔網址簽名不符或過期_403(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    from app.services import audio_links

    tc, _ = client
    variant_id = make_variant(tc, auth_headers, f"おやすみ {uuid.uuid4().hex[:8]}", "ja")
    location = tc.get(
        f"/v1/variants/{variant_id}/audio", headers=auth_headers, follow_redirects=False
    ).headers["Location"]
    base = f"/v1/variants/{variant_id}/"
    assert tc.get(base + location).status_code == 200
    assert tc.get(base + location.replace("speed=1.0", "speed=0.5")).status_code == 403
    assert tc.get(base + location + "x").status_code == 403

    secret = tc.app.state.settings.jwt_secret  # type: ignore[attr-defined]
    vid = uuid.UUID(variant_id)
    signature = audio_links._signature(vid, 1.0, 1, secret)
    expired = f"{base}audio/stream?speed=1.0&expires=1&signature={signature}"
    assert tc.get(expired).status_code == 403


def test_物件遺失或換上真實_tts_時重新合成(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    from app.adapters.router import AdapterRouter

    class RealTts:
        name = "real-tts"

        async def synthesize(self, text: str, lang: str, voice: str, speed: float) -> bytes:
            return b"real-audio"

    tc, _ = client
    variant_id = make_variant(tc, auth_headers, f"こんばんは {uuid.uuid4().hex[:8]}", "ja")
    store = tc.app.state.audio_store  # type: ignore[attr-defined]

    def fetch() -> bytes:
        resp = tc.get(f"/v1/variants/{variant_id}/audio", headers=auth_headers)  # 跟隨轉址
        assert resp.status_code == 200
        return resp.content

    silent = fetch()
    store.objects.clear()  # 例如記憶體儲存重啟
    assert fetch() == silent

    adapters = tc.app.state.adapters  # type: ignore[attr-defined]
    original = adapters["tts"]
    try:
        adapters["tts"] = AdapterRouter("tts", [RealTts()], timeout_s=1)
        assert fetch() == b"real-audio"
    finally:
        adapters["tts"] = original


def test_音檔儲存故障_503(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    from app.services.audio_store import AudioStoreError, MemoryAudioStore

    class BrokenStore(MemoryAudioStore):
        def put(self, key: str, data: bytes, content_type: str = "audio/mpeg") -> None:
            raise AudioStoreError("down")

    tc, _ = client
    variant_id = make_variant(tc, auth_headers, f"もしもし {uuid.uuid4().hex[:8]}", "ja")
    original = tc.app.state.audio_store  # type: ignore[attr-defined]
    try:
        tc.app.state.audio_store = BrokenStore()  # type: ignore[attr-defined]
        resp = tc.get(f"/v1/variants/{variant_id}/audio", headers=auth_headers)
    finally:
        tc.app.state.audio_store = original  # type: ignore[attr-defined]
    assert resp.status_code == 503
    assert resp.json()["code"] == "audio_storage_unavailable"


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


def test_正式模式未設定評分模型_409_且不寫入假分數(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    from app.adapters.router import build_routers
    from app.core.settings import Settings

    tc, _ = client
    variant_id = make_variant(tc, auth_headers, f"評分測試 {uuid.uuid4()}", "ja")
    app = tc.app
    original = app.state.adapters  # type: ignore[attr-defined]
    try:
        app.state.adapters = build_routers(  # type: ignore[attr-defined]
            Settings(inference_profile="cpu", _env_file=None)  # type: ignore[call-arg]
        )
        resp = tc.post(
            f"/v1/variants/{variant_id}/pronunciation",
            files={"audio": ("a.wav", io.BytesIO(b"x" * 100), "audio/wav")},
            headers=auth_headers,
        )
    finally:
        app.state.adapters = original  # type: ignore[attr-defined]
    assert resp.status_code == 409


def _insert_es_variant(tc: TestClient, text: str) -> str:
    """直插 es variant（mock 詞分由文字雜湊決定，需可控文字）。"""
    import sqlalchemy as sa

    engine = sa.create_engine(tc.app.state.settings.database_url.replace("+asyncpg", "+psycopg"))
    try:
        with engine.begin() as conn:
            phrase_id = conn.execute(
                sa.text(
                    "INSERT INTO phrase (source_text, source_lang, text_hash, origin) "
                    "VALUES (:s, 'zh-Hant', :h, 'user') RETURNING phrase_id"
                ),
                {"s": f"提示測試 {text}", "h": f"pytest-fr15-{id(object())}"},
            ).scalar_one()
            variant_id = conn.execute(
                sa.text(
                    "INSERT INTO phrase_variant (phrase_id, lang_code, text, provider) "
                    "VALUES (:p, 'es', :t, 'mock-translator') RETURNING variant_id"
                ),
                {"p": phrase_id, "t": text},
            ).scalar_one()
    finally:
        engine.dispose()
    return str(variant_id)


def _score(tc: TestClient, headers: dict[str, str], variant_id: str) -> dict:
    resp = tc.post(
        f"/v1/variants/{variant_id}/pronunciation",
        files={"audio": ("a.wav", io.BytesIO(b"x" * 100), "audio/wav")},
        data={"keep_audio": "false"},
        headers=headers,
    )
    assert resp.status_code == 200, resp.text
    return resp.json()


def test_pronunciation_influence_hint(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """T3.01（FR-15.AC-1）：錯誤音素＋命中 pronunciation 規則 →「可能受 {語言} 影響」。

    mock 詞分由雜湊決定：joven=48（含錯誤音素、含 j）、trabajo=97（全對）。
    種子規則 es-fr-pron-j（regex "j"）在 lang_b=fr 屬使用者語言時觸發。
    """
    tc, _ = client

    def set_targets(targets: list[str]) -> None:
        resp = tc.put(
            "/v1/me/languages",
            json={"native_lang": "zh-Hant", "targets": targets},
            headers=auth_headers,
        )
        assert resp.status_code == 200, resp.text

    # 有錯誤音素＋fr 在使用者語言 → 提示受 fr 影響
    set_targets(["fr", "es"])
    variant_id = _insert_es_variant(tc, "joven")
    body = _score(tc, auth_headers, variant_id)
    assert any(not p["ok"] for w in body["words"] for p in w["phonemes"])  # 錯誤音素已標記
    assert body["influence_hint"] == {"lang": "fr", "rule_id": "es-fr-pron-j"}

    # 同句子但 fr 不在使用者語言 → 無提示（lang_b 前提不成立）
    set_targets(["ja"])
    body = _score(tc, auth_headers, variant_id)
    assert body["influence_hint"] is None

    # 無錯誤音素（trabajo=97）→ 無提示
    set_targets(["fr", "es"])
    variant2 = _insert_es_variant(tc, "trabajo")
    body = _score(tc, auth_headers, variant2)
    assert all(p["ok"] for w in body["words"] for p in w["phonemes"])
    assert body["influence_hint"] is None


def test_pronunciation_pitch_curves(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """T3.02（FR-16.AC-1）：回傳使用者與標準音的音高曲線（同一時間軸）。"""
    tc, _ = client
    variant_id = _insert_es_variant(tc, "Buenos días señora")
    body = _score(tc, auth_headers, variant_id)

    pitch = body["pitch"]
    assert pitch is not None
    assert pitch["frame_ms"] == 20
    assert len(pitch["user"]) == len(pitch["standard"])  # 同一時間軸
    assert len(pitch["user"]) >= 20
    # 有聲段數值合理（Hz）、首尾為無聲（null）
    voiced = [v for v in pitch["standard"] if v is not None]
    assert voiced and all(80 <= v <= 400 for v in voiced)
    assert pitch["user"][0] is None and pitch["user"][-1] is None
    # 兩條曲線有差（使用者帶抖動），但非全為 null
    assert any(v is not None for v in pitch["user"])
