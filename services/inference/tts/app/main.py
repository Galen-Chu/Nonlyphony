"""tts 推論服務（T0.07）。

POST /infer  {text, lang, voice, speed} → audio/mpeg（原始位元組）
GET  /health → {service, impl, healthy}

模型：Qwen3-TTS（0.6B／1.7B，主要）／Kokoro-82M（備援，僅 en/ja/es/fr）。
ko、de 無備援時，上層退回「暫無朗讀」並記錄（docs/06 §2）。
"""

from __future__ import annotations

import logging
import os

from fastapi import FastAPI, HTTPException, Response
from pydantic import BaseModel, Field

from app.backends import TTSBackend, get_backend

logger = logging.getLogger("nonlyphony.inference.tts")


class InferRequest(BaseModel):
    text: str = Field(min_length=1, max_length=500)
    lang: str
    voice: str = "default"
    speed: float = Field(default=1.0, ge=0.5, le=1.5)


def create_app() -> FastAPI:
    app = FastAPI(title="Nonlyphony tts 服務")
    backend: TTSBackend = get_backend()

    @app.post(
        "/infer",
        responses={200: {"content": {"audio/mpeg": {}}}, 503: {"description": "語言不支援"}},
        response_class=Response,
    )
    async def infer(req: InferRequest) -> Response:
        if not backend.supports(req.lang):
            raise HTTPException(status_code=503, detail=f"tts 不支援 {req.lang}")
        audio = await backend.synthesize(req.text, req.lang, req.voice, req.speed)
        return Response(content=audio, media_type="audio/mpeg")

    @app.get("/health")
    async def health() -> dict[str, object]:
        return {"service": "tts", "impl": backend.name, "healthy": await backend.healthcheck()}

    return app


app = create_app()
