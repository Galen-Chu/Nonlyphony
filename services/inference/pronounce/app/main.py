"""pronounce 推論服務（T0.09）：wav2vec2 音素辨識 + GOP 評分。

POST /infer  {audio_b64, reference_text, lang} → {score, grade, words[]}
GET  /health → {service, impl, healthy}

espeak-ng（GPL-3.0）只以獨立程序呼叫（ADR-002），不連結進主程式。
"""

from __future__ import annotations

import logging
import os

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

from app.backends import PronounceBackend, get_backend

logger = logging.getLogger("nonlyphony.inference.pronounce")


class PhonemeFeedback(BaseModel):
    expected: str
    heard: str
    ok: bool


class WordScore(BaseModel):
    word: str
    score: float
    grade: str
    phonemes: list[PhonemeFeedback] = []


class InferRequest(BaseModel):
    audio_b64: str = Field(min_length=1)
    reference_text: str
    lang: str


class InferResponse(BaseModel):
    score: float
    grade: str
    words: list[WordScore]


def create_app() -> FastAPI:
    app = FastAPI(title="Nonlyphony pronounce 服務")
    backend: PronounceBackend = get_backend()

    @app.post("/infer")
    async def infer(req: InferRequest) -> InferResponse:
        import base64

        if not backend.supports(req.lang):
            raise HTTPException(status_code=409, detail=f"不支援 {req.lang} 的評分")
        audio = base64.b64decode(req.audio_b64)
        result = await backend.score(audio, req.reference_text, req.lang)
        return InferResponse(
            score=result.score,
            grade=result.grade,
            words=[
                WordScore(
                    word=w.word,
                    score=w.score,
                    grade=w.grade,
                    phonemes=[PhonemeFeedback(**p.__dict__) for p in w.phonemes],
                )
                for w in result.words
            ],
        )

    @app.get("/health")
    async def health() -> dict[str, object]:
        return {
            "service": "pronounce",
            "impl": backend.name,
            "healthy": await backend.healthcheck(),
        }

    return app


app = create_app()
