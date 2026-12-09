"""llm 推論服務（T0.10）：開源 LLM（JSON 輸出＋串流）。

POST /infer   {system, user, schema} → {json}（依 JSON Schema 的結構化輸出）
POST /stream  {system, user} → SSE：data: {"delta": "..."} ... data: [DONE]
GET  /health  → {service, impl, healthy}
"""

from __future__ import annotations

import json
import logging
import os
from collections.abc import AsyncIterator
from typing import Any

from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field

from app.backends import LLMBackend, get_backend

logger = logging.getLogger("nonlyphony.inference.llm")


class InferRequest(BaseModel):
    system: str
    user: str
    schema: dict[str, Any]


class InferResponse(BaseModel):
    json: dict[str, Any]


class StreamRequest(BaseModel):
    system: str
    user: str


def create_app() -> FastAPI:
    app = FastAPI(title="Nonlyphony llm 服務")
    backend: LLMBackend = get_backend()

    @app.post("/infer")
    async def infer(req: InferRequest) -> InferResponse:
        return InferResponse(json=await backend.complete_json(req.system, req.user, req.schema))

    @app.post("/stream")
    async def stream(req: StreamRequest) -> StreamingResponse:
        async def events() -> AsyncIterator[str]:
            async for delta in backend.stream(req.system, req.user):
                yield f"data: {json.dumps({'delta': delta}, ensure_ascii=False)}\n\n"
            yield "data: [DONE]\n\n"

        return StreamingResponse(events(), media_type="text/event-stream")

    @app.get("/health")
    async def health() -> dict[str, object]:
        return {"service": "llm", "impl": backend.name, "healthy": await backend.healthcheck()}

    return app


app = create_app()
