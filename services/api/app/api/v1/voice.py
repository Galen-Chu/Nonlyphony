"""和聲語音端點（T1.09 FR-12 TTS；T1.11 FR-14 跟讀評分）。"""

from __future__ import annotations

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
    daily_limit_dependency,
)
from app.core.errors import ApiError
from app.db import tables

router = APIRouter(tags=["voice"])

PronounceLimit = Annotated[
    None, Depends(daily_limit_dependency("pronunciation_checks", "daily_limit_pronunciation"))
]

ALLOWED_SPEEDS = {0.5, 0.75, 1.0, 1.25, 1.5}
DEFAULT_VOICE = "default"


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


class PronunciationResultOut(BaseModel):
    attempt_id: str
    score: float
    grade: str
    words: list[WordScoreOut]
    audio_kept: bool


@router.get("/variants/{variant_id}/audio")
async def variant_audio(
    variant_id: UUID,
    request: Request,
    user: CurrentUser,
    session: SessionDep,
    adapters: AdaptersDep,
    speed: float = 1.0,
) -> Response:
    """FR-12：TTS 音檔（302 → 物件儲存簽名網址；同 variant+speed 由快取回傳）。"""
    if speed not in ALLOWED_SPEEDS:
        raise ApiError(422, "validation_error", "speed 須為 0.5/0.75/1.0/1.25/1.5。")
    variant = (
        await session.execute(
            select(tables.phrase_variant).where(tables.phrase_variant.c.variant_id == variant_id)
        )
    ).first()
    if variant is None:
        raise ApiError(404, "not_found", "variant 不存在。")
    store = request.app.state.audio_store
    audio_row = (
        await session.execute(
            select(tables.variant_audio).where(
                tables.variant_audio.c.variant_id == variant_id,
                tables.variant_audio.c.speed == speed,
                tables.variant_audio.c.voice == DEFAULT_VOICE,
            )
        )
    ).first()
    if audio_row is None:
        try:
            audio_bytes, _impl = await adapters["tts"].execute(
                lambda impl: impl.synthesize(variant.text, variant.lang_code, DEFAULT_VOICE, speed)
            )
        except AllImplementationsFailedError as exc:
            raise ApiError(503, "tts_unavailable", "語音合成暫時無法使用。") from exc
        object_key = f"audio/{variant_id}/{DEFAULT_VOICE}/{speed}.mp3"
        store.put(object_key, audio_bytes)
        await session.execute(
            pg_insert(tables.variant_audio)
            .values(variant_id=variant_id, speed=speed, voice=DEFAULT_VOICE, object_key=object_key)
            .on_conflict_do_nothing()
        )
        await session.commit()
    else:
        object_key = audio_row.object_key
    return Response(status_code=302, headers={"Location": store.presigned_url(object_key)})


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
    )
