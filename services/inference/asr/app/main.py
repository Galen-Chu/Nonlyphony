"""asr 推論服務（T0.08）：Whisper（MIT），含語音語言偵測。

POST /infer  {audio_b64} → {text, lang, confidence}
GET  /health → {service, impl, healthy}
"""

from __future__ import annotations

import logging
import os

from fastapi import FastAPI
from pydantic import BaseModel, Field

from app.backends import ASRBackend, get_backend

logger = logging.getLogger("nonlyphony.inference.asr")


class InferRequest(BaseModel):
    audio_b64: str = Field(min_length=1)


class InferResponse(BaseModel):
    text: str
    lang: str
    confidence: float


def create_app() -> FastAPI:
    app = FastAPI(title="Nonlyphony asr 服務")
    backend: ASRBackend = get_backend()

    @app.post("/infer")
    async def infer(req: InferRequest) -> InferResponse:
        import base64

        audio = base64.b64decode(req.audio_b64)
        text, lang, confidence = await backend.transcribe(audio)
        return InferResponse(text=text, lang=lang, confidence=confidence)

    @app.get("/health")
    async def health() -> dict[str, object]:
        return {"service": "asr", "impl": backend.name, "healthy": await backend.healthcheck()}

    return app


app = create_app()
