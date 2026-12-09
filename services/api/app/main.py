"""Nonlyphony API 應用進入點（T0.02 骨架）。

- ``GET /healthz``：存活探針（不碰相依服務）。
- ``GET /readyz``：就緒探針（檢查 PostgreSQL 與 Redis）。
- 業務端點依 ``docs/api/openapi.yaml`` 於階段 1 起逐任務掛上（T1.01…）。
"""

from __future__ import annotations

import logging

from fastapi import FastAPI
from fastapi.responses import JSONResponse
from redis.exceptions import RedisError
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from app.core.errors import error_body, install_error_handlers
from app.core.settings import get_settings

logger = logging.getLogger("nonlyphony.api")


def create_app() -> FastAPI:
    settings = get_settings()
    app = FastAPI(
        title="Nonlyphony 不只譯 API",
        version=settings.api_version,
        description="多語音翻譯學習系統後端。規格：docs/api/openapi.yaml",
    )
    install_error_handlers(app)

    @app.get("/healthz", tags=["infra"])
    async def healthz() -> dict[str, str]:
        return {"status": "ok", "version": settings.api_version}

    @app.get("/readyz", tags=["infra"])
    async def readyz() -> JSONResponse:
        checks: dict[str, bool] = {}
        try:
            from app.db.engine import get_engine

            async with get_engine().connect() as conn:
                await conn.execute(text("SELECT 1"))
            checks["postgres"] = True
        except (SQLAlchemyError, OSError):  # pragma: no cover - 取決於環境
            checks["postgres"] = False
        try:
            from app.db.engine import get_redis

            await get_redis().ping()
            checks["redis"] = True
        except (RedisError, OSError):  # pragma: no cover - 取決於環境
            checks["redis"] = False

        if all(checks.values()):
            return JSONResponse({"status": "ready", "checks": checks})
        return JSONResponse(
            status_code=503,
            content=error_body("not_ready", "相依服務未就緒。", {"checks": checks}),
        )

    return app


app = create_app()
