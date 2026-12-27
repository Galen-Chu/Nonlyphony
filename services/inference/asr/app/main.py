"""asr 推論服務（T0.08）：Whisper（MIT），含語音語言偵測。

POST /infer  {audio_b64} → {text, lang, confidence}
GET  /health → {service, impl, healthy}
"""

from __future__ import annotations

import asyncio
import logging
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from pydantic import BaseModel, Field

from app.backends import ASRBackend, ModelBackend, get_backend

logger = logging.getLogger("nonlyphony.inference.asr")


class InferRequest(BaseModel):
    audio_b64: str = Field(min_length=1)


class InferResponse(BaseModel):
    text: str
    lang: str
    confidence: float


def create_app() -> FastAPI:
    backend: ASRBackend = get_backend()

    @asynccontextmanager
    async def lifespan(_app: FastAPI) -> AsyncIterator[None]:
        # 保留參照，避免背景工作被回收
        task = asyncio.create_task(backend.warm_up()) if isinstance(backend, ModelBackend) else None
        yield
        if task is not None:
            task.cancel()

    app = FastAPI(title="Nonlyphony asr 服務", lifespan=lifespan)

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
