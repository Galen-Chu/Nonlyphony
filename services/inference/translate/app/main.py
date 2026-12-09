"""translate 推論服務（T0.06）。

POST /infer  {text, src, tgt, register} → {text}
GET  /health → {service, impl, healthy}

模型：MADLAD-400-3B（主要）／OPUS-MT（備援）；權重授權可商用（ADR-003）。
INFERENCE_PROFILE=mock 時回傳確定性結果，不載入模型、不安裝推論相依。
"""

from __future__ import annotations

import logging
import os

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

from app.backends import TranslateBackend, Unsupported, get_backend

logger = logging.getLogger("nonlyphony.inference.translate")


class InferRequest(BaseModel):
    text: str = Field(min_length=1, max_length=2000)
    src: str
    tgt: str
    register: str = "neutral"


class InferResponse(BaseModel):
    text: str


def create_app() -> FastAPI:
    app = FastAPI(title="Nonlyphony translate 服務")
    backend: TranslateBackend = get_backend()

    @app.post("/infer")
    async def infer(req: InferRequest) -> InferResponse:
        try:
            out = await backend.translate(req.text, req.src, req.tgt, req.register)
        except Unsupported as exc:
            raise HTTPException(status_code=503, detail=str(exc)) from exc
        return InferResponse(text=out)

    @app.get("/health")
    async def health() -> dict[str, object]:
        return {
            "service": "translate",
            "impl": backend.name,
            "healthy": await backend.healthcheck(),
        }

    return app


app = create_app()
