"""Nonlyphony API 應用進入點。

- ``GET /healthz``：存活探針（不碰相依服務）。
- ``GET /readyz``：就緒探針（檢查 PostgreSQL 與 Redis）。
- ``/v1``：業務端點（docs/api/openapi.yaml；階段 1 起逐任務掛上）。
"""

from __future__ import annotations

import logging

from fastapi import FastAPI
from fastapi.responses import JSONResponse
from redis.asyncio import Redis
from redis.exceptions import RedisError
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.ext.asyncio import async_sessionmaker, create_async_engine

from app.adapters.router import build_routers
from app.api import deps
from app.api.v1 import admin, auth, community, experiments, learning, phrases, server, tutor, voice
from app.api.v1 import settings as settings_api
from app.core.body_limit import BodyLimitMiddleware
from app.core.errors import error_body, install_error_handlers
from app.core.settings import Settings, get_settings

logger = logging.getLogger("nonlyphony.api")


async def apply_persisted_admin_settings(app: FastAPI) -> None:
    """FR-23.AC-3：啟動時套用後台保存的模型實作設定（best effort）。

    失敗只記警告（例如暫時連不上 DB）——上限覆寫由限流相依每次即時查詢，
    不需在此套用。
    """
    from app.services import admin_settings

    try:
        async with app.state.sessionmaker() as session:
            impls = await admin_settings.get_implementations(session)
        if impls:
            admin_settings.apply_implementations(app.state.adapters, impls)
            logger.info("已套用後台模型實作設定：%s", impls)
    except Exception:  # pragma: no cover - 取決於環境
        logger.warning("套用後台設定失敗（沿用環境設定）", exc_info=True)


def create_app(settings: Settings | None = None) -> FastAPI:
    settings = settings or get_settings()
    settings.ensure_safe_secrets()

    from collections.abc import AsyncIterator
    from contextlib import asynccontextmanager

    @asynccontextmanager
    async def _lifespan(_app: FastAPI) -> AsyncIterator[None]:
        await apply_persisted_admin_settings(_app)
        yield

    app = FastAPI(
        title="Nonlyphony 不只譯 API",
        version=settings.api_version,
        description="多語音翻譯學習系統後端。規格：docs/api/openapi.yaml",
        lifespan=_lifespan,
    )
    install_error_handlers(app)
    app.add_middleware(BodyLimitMiddleware, max_bytes=settings.max_request_mb * 1024 * 1024)

    app.state.settings = settings
    app.state.engine = create_async_engine(settings.database_url, pool_pre_ping=True)
    app.state.sessionmaker = async_sessionmaker(app.state.engine, expire_on_commit=False)
    app.state.adapters = build_routers(settings)
    redis = Redis.from_url(settings.redis_url)
    app.state.redis = redis
    deps.set_redis_singleton(redis)
    from app.services.audio_store import build_audio_store

    app.state.audio_store = build_audio_store(settings)

    @app.get("/healthz", tags=["infra"])
    async def healthz() -> dict[str, str]:
        return {"status": "ok", "version": settings.api_version}

    @app.get("/readyz", tags=["infra"])
    async def readyz() -> JSONResponse:
        checks: dict[str, bool] = {}
        try:
            async with app.state.engine.connect() as conn:
                await conn.execute(text("SELECT 1"))
            checks["postgres"] = True
        except (SQLAlchemyError, OSError):  # pragma: no cover - 取決於環境
            checks["postgres"] = False
        try:
            await app.state.redis.ping()
            checks["redis"] = True
        except (RedisError, OSError):  # pragma: no cover - 取決於環境
            checks["redis"] = False

        if all(checks.values()):
            return JSONResponse({"status": "ready", "checks": checks})
        return JSONResponse(
            status_code=503,
            content=error_body("not_ready", "相依服務未就緒。", {"checks": checks}),
        )

    app.include_router(auth.router, prefix="/v1")
    app.include_router(server.router, prefix="/v1")
    app.include_router(settings_api.router, prefix="/v1")
    app.include_router(phrases.router, prefix="/v1")
    app.include_router(community.router, prefix="/v1")
    app.include_router(voice.router, prefix="/v1")
    app.include_router(tutor.router, prefix="/v1")
    app.include_router(experiments.router, prefix="/v1")
    app.include_router(learning.router, prefix="/v1")
    app.include_router(admin.router, prefix="/v1")
    return app


app = create_app()


def get_app() -> FastAPI:
    """ASGI 工廠（測試用）。"""
    return app


def create_isolated_app(settings: Settings) -> FastAPI:
    """測試用：獨立 state 的應用實例。"""
    return create_app(settings)
