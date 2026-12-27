"""和聲語音端點（T1.09 FR-12 TTS；T1.11 FR-14 跟讀評分）。"""

from __future__ import annotations

import asyncio
import logging
from typing import Annotated, Any
from uuid import UUID, uuid4

from fastapi import APIRouter, Depends, File, Form, Request, Response, UploadFile
from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert as pg_insert

from app.adapters.router import AllImplementationsFailedError
from app.api.deps import (
    AdaptersDep,
    CurrentUser,
    SessionDep,
    SettingsDep,
    daily_limit_dependency,
)
from app.core.errors import ApiError
from app.db import tables
from app.services import audio_links
from app.services.audio_store import AudioStore, AudioStoreError

logger = logging.getLogger("nonlyphony.api")

router = APIRouter(tags=["voice"])

PronounceLimit = Annotated[None, Depends(daily_limit_dependency("pronunciation_checks"))]

VoiceInputLimit = Annotated[None, Depends(daily_limit_dependency("voice_inputs"))]

ALLOWED_SPEEDS = {0.5, 0.75, 1.0, 1.25, 1.5}
DEFAULT_VOICE = "default"
MOCK_KEY_PREFIX = "mock/audio/"


class WordScoreOut(BaseModel):
    word: str
    score: float
    grade: str
    phonemes: list[dict[str, Any]] = []


class AsrResultOut(BaseModel):
    text: str
    detected_lang: str
    confidence: float


@router.post("/asr", response_model=AsrResultOut)
async def asr(
    user: CurrentUser,
    adapters: AdaptersDep,
    audio: UploadFile = File(...),
    _: VoiceInputLimit = None,
) -> AsrResultOut:
    """FR-05：語音輸入轉文字（AC-2 偵測語言；錄音不落盤、即用即棄）。"""
    audio_bytes = await audio.read()
    if not audio_bytes:
        raise ApiError(422, "validation_error", "audio 不可為空。")
    try:
        (text, lang, confidence), _impl = await adapters["asr"].execute(
            lambda impl: impl.transcribe(audio_bytes)
        )
    except AllImplementationsFailedError as exc:
        raise ApiError(503, "asr_unavailable", "語音辨識暫時無法使用。") from exc
    return AsrResultOut(text=text, detected_lang=lang, confidence=confidence)


class InfluenceHintOut(BaseModel):
    lang: str
    rule_id: str


class PitchOut(BaseModel):
    frame_ms: int
    user: list[float | None]
    standard: list[float | None]


class PronunciationResultOut(BaseModel):
    attempt_id: str
    score: float
    grade: str
    words: list[WordScoreOut]
    audio_kept: bool
    influence_hint: InfluenceHintOut | None = None
    pitch: PitchOut | None = None


@router.get("/variants/{variant_id}/audio")
async def variant_audio(
    variant_id: UUID,
    request: Request,
    user: CurrentUser,
    session: SessionDep,
    adapters: AdaptersDep,
    settings: SettingsDep,
    speed: float = 1.0,
) -> Response:
    """FR-12：TTS 音檔（302 → 限時簽名的串流網址；同 variant+speed 由快取回傳）。"""
    if speed not in ALLOWED_SPEEDS:
        raise ApiError(422, "validation_error", "speed 須為 0.5/0.75/1.0/1.25/1.5。")
    variant = (
        await session.execute(
            select(tables.phrase_variant).where(tables.phrase_variant.c.variant_id == variant_id)
        )
    ).first()
    if variant is None:
        raise ApiError(404, "not_found", "variant 不存在。")
    store: AudioStore = request.app.state.audio_store
    object_key = await _audio_object_key(session, variant_id, speed)
    try:
        # mock 靜音檔不可在換上真實 TTS 後繼續沿用；物件遺失（換儲存、重啟）也要重新合成
        reusable = object_key is not None and not (
            object_key.startswith(MOCK_KEY_PREFIX) and adapters["tts"].is_real()
        )
        if (
            object_key is None
            or not reusable
            or not await asyncio.to_thread(store.exists, object_key)
        ):
            await _synthesize_audio(session, adapters, store, variant, speed)
    except AudioStoreError as exc:
        logger.warning("音檔儲存失敗：%s", exc)
        raise ApiError(503, "audio_storage_unavailable", "音檔暫時無法使用。") from exc
    location = audio_links.stream_location(variant_id, speed, settings.jwt_secret)
    return Response(status_code=302, headers={"Location": location})


async def _audio_object_key(session: SessionDep, variant_id: UUID, speed: float) -> str | None:
    key: str | None = await session.scalar(
        select(tables.variant_audio.c.object_key).where(
            tables.variant_audio.c.variant_id == variant_id,
            tables.variant_audio.c.speed == speed,
            tables.variant_audio.c.voice == DEFAULT_VOICE,
        )
    )
    return key


async def _synthesize_audio(
    session: SessionDep, adapters: AdaptersDep, store: AudioStore, variant: Any, speed: float
) -> None:
    try:
        audio_bytes, impl = await adapters["tts"].execute(
            lambda impl: impl.synthesize(variant.text, variant.lang_code, DEFAULT_VOICE, speed)
        )
    except AllImplementationsFailedError as exc:
        raise ApiError(503, "tts_unavailable", "語音合成暫時無法使用。") from exc
    prefix = MOCK_KEY_PREFIX if impl.startswith("mock-") else "audio/"
    object_key = f"{prefix}{variant.variant_id}/{DEFAULT_VOICE}/{speed}.mp3"
    await asyncio.to_thread(store.put, object_key, audio_bytes)
    await session.execute(
        pg_insert(tables.variant_audio)
        .values(
            variant_id=variant.variant_id, speed=speed, voice=DEFAULT_VOICE, object_key=object_key
        )
        .on_conflict_do_update(
            index_elements=["variant_id", "speed", "voice"], set_={"object_key": object_key}
        )
    )
    await session.commit()


@router.get("/variants/{variant_id}/audio/stream")
async def variant_audio_stream(
    variant_id: UUID,
    request: Request,
    session: SessionDep,
    settings: SettingsDep,
    speed: float,
    expires: int,
    signature: str,
) -> Response:
    """FR-12：以簽名網址取得音檔內容（不需登入標頭；簽名逾時或不符回 403）。"""
    if not audio_links.is_valid(variant_id, speed, expires, signature, settings.jwt_secret):
        raise ApiError(403, "invalid_signature", "音檔網址無效或已過期。")
    object_key = await _audio_object_key(session, variant_id, speed)
    store: AudioStore = request.app.state.audio_store
    try:
        data = await asyncio.to_thread(store.get, object_key) if object_key else None
    except AudioStoreError as exc:
        logger.warning("音檔讀取失敗：%s", exc)
        raise ApiError(503, "audio_storage_unavailable", "音檔暫時無法使用。") from exc
    if data is None:
        raise ApiError(404, "not_found", "音檔不存在。")
    return Response(
        data, media_type="audio/mpeg", headers={"Cache-Control": "private, max-age=3600"}
    )


@router.post("/variants/{variant_id}/pronunciation", response_model=PronunciationResultOut)
async def pronunciation(
    variant_id: UUID,
    user: CurrentUser,
    session: SessionDep,
    adapters: AdaptersDep,
    audio: UploadFile = File(...),
    keep_audio: bool = Form(False),
    _: PronounceLimit = None,
) -> PronunciationResultOut:
    """FR-14：跟讀評分。錄音評分後即棄（永不落盤；audio_kept 一律 false——見 MR 說明）。"""
    variant = (
        await session.execute(
            select(tables.phrase_variant).where(tables.phrase_variant.c.variant_id == variant_id)
        )
    ).first()
    if variant is None:
        raise ApiError(404, "not_found", "variant 不存在。")
    lang = variant.lang_code
    scorer = adapters["pronounce"]
    impls: list[Any] = list(getattr(scorer, "impls", []))
    if not any(impl.supports(lang) for impl in impls):
        raise ApiError(409, "pronounce_unsupported", f"{lang} 不支援評分。")
    audio_bytes = await audio.read()
    if not audio_bytes:
        raise ApiError(422, "validation_error", "audio 不可為空。")
    try:
        result, model = await scorer.execute(
            lambda impl: impl.score(audio_bytes, variant.text, lang)
        )
    except AllImplementationsFailedError as exc:
        raise ApiError(503, "pronounce_unavailable", "評分服務暫時無法使用。") from exc

    attempt_id = uuid4()
    words_json = [
        {
            "word": w.word,
            "score": w.score,
            "grade": w.grade,
            "phonemes": [
                {"expected": p.expected, "heard": p.heard, "ok": p.ok} for p in w.phonemes
            ],
        }
        for w in result.words
    ]
    await session.execute(
        pg_insert(tables.pronunciation_attempt)
        .values(
            attempt_id=attempt_id,
            user_id=user["user_id"],
            variant_id=variant_id,
            score=result.score,
            grade=result.grade,
            word_scores=words_json,
            audio_kept=False,  # NFR-09：保存同意的儲存位置為規格缺口，未定案前一律不保存
            model=model,
        )
        .on_conflict_do_nothing()
    )
    await session.commit()
    return PronunciationResultOut(
        attempt_id=str(attempt_id),
        score=result.score,
        grade=result.grade,
        words=[WordScoreOut(**w) for w in words_json],
        audio_kept=False,
        influence_hint=await _influence_hint(session, user, lang, variant.text, result),
        pitch=(
            PitchOut(
                frame_ms=result.pitch.frame_ms,
                user=result.pitch.user,
                standard=result.pitch.standard,
            )
            if result.pitch is not None
            else None
        ),
    )


async def _influence_hint(
    session: SessionDep,
    user: CurrentUser,
    variant_lang: str,
    variant_text: str,
    result: Any,
) -> InfluenceHintOut | None:
    """T3.01（FR-15.AC-1）：有錯誤音素且譯文命中 pronunciation 型 ConfusionRule
    時，提示「可能受 {lang_b} 影響」（lang_b 須屬於使用者的母語／目標語言）。"""
    if not any(not p.ok for w in result.words for p in w.phonemes):
        return None

    from app.services import confusion as confusion_svc

    rule_rows = (
        (
            await session.execute(
                select(tables.confusion_rule).where(tables.confusion_rule.c.enabled.is_(True))
            )
        )
        .mappings()
        .all()
    )
    rules = [
        {
            "rule_id": r["rule_id"],
            "type": r["type"],
            "lang_a": r["lang_a"],
            "lang_b": r["lang_b"],
            "pattern": r["pattern"],
            "explanation": r["explanation"],
            "enabled": r["enabled"],
        }
        for r in rule_rows
    ]
    target_rows = (
        await session.execute(
            select(tables.user_language.c.lang_code).where(
                tables.user_language.c.user_id == user["user_id"],
                tables.user_language.c.active.is_(True),
            )
        )
    ).scalars()
    user_langs = {user["native_lang"], *target_rows}

    hits = [
        h
        for h in confusion_svc.match(rules, variant_lang, variant_text or "", user_langs)
        if h.rule_type == "pronunciation"
    ]
    if not hits:
        return None
    lang_b = next((r["lang_b"] for r in rules if r["rule_id"] == hits[0].rule_id), None)
    if not lang_b:
        return None  # 通用規則（無 lang_b）無法指向特定影響語言
    return InfluenceHintOut(lang=lang_b, rule_id=hits[0].rule_id)
