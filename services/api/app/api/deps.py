"""API 相依注入：設定、DB 工作階段、認證、轉接層、每日限流。"""

from __future__ import annotations

import collections.abc
from datetime import UTC, datetime, timedelta
from typing import Annotated, Any

from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.ext.asyncio import AsyncSession

from app.adapters.router import AdapterRouter
from app.core.errors import ApiError
from app.core.jwt import TokenError, verify_token
from app.core.settings import Settings

_bearer = HTTPBearer(auto_error=False)

_redis_singleton: Any = None


def set_redis_singleton(redis: Any) -> None:
    """測試注入 fakeredis 用；main() 以真實連線設定。"""
    global _redis_singleton
    _redis_singleton = redis


def get_redis_singleton() -> Any:
    if _redis_singleton is None:
        from app.db.engine import get_redis

        return get_redis()
    return _redis_singleton


def get_settings_dep(request: Request) -> Settings:
    settings: Settings = request.app.state.settings
    return settings


async def get_session(request: Request) -> Any:
    async with request.app.state.sessionmaker() as session:
        yield session


SessionDep = Annotated[AsyncSession, Depends(get_session)]
SettingsDep = Annotated[Settings, Depends(get_settings_dep)]


async def get_current_user(
    request: Request,
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
    session: SessionDep,
) -> dict[str, Any]:
    """驗證 Bearer JWT 並載入未刪除的使用者。"""
    if credentials is None:
        raise ApiError(401, "unauthorized", "需要 Bearer Token。")
    settings: Settings = request.app.state.settings
    try:
        claims = verify_token(
            credentials.credentials, secret=settings.jwt_secret, algorithm=settings.jwt_algorithm
        )
    except TokenError as exc:
        raise ApiError(401, "invalid_token", "Token 無效或已過期。") from exc
    from sqlalchemy import select

    from app.db import tables

    row = (
        await session.execute(
            select(tables.app_user).where(
                tables.app_user.c.user_id == str(claims.user_id),
                tables.app_user.c.deleted_at.is_(None),
            )
        )
    ).first()
    if row is None:
        raise ApiError(401, "invalid_token", "使用者不存在。")
    return dict(row._mapping)


CurrentUser = Annotated[dict[str, Any], Depends(get_current_user)]


def get_adapters(request: Request) -> dict[str, AdapterRouter[Any]]:
    adapters: dict[str, AdapterRouter[Any]] = request.app.state.adapters
    return adapters


AdaptersDep = Annotated[dict[str, AdapterRouter[Any]], Depends(get_adapters)]


def _seconds_until_midnight_utc(now: datetime) -> int:
    tomorrow = (now + timedelta(days=1)).replace(hour=0, minute=0, second=0, microsecond=0)
    return max(1, int((tomorrow - now).total_seconds()))


def daily_limit_dependency(
    capability: str, limit_attr: str
) -> collections.abc.Callable[..., collections.abc.Awaitable[None]]:
    """FR-26：每日用量限流（Redis 計數；自架上限為 NULL 時不設限）。

    上限來源：後台覆寫（app_setting，FR-23.AC-3）優先，其次環境設定。
    超限回 429 daily_limit_exceeded 並附 Retry-After（至 UTC 午夜）。
    """

    async def _check(request: Request, user: CurrentUser, session: SessionDep) -> None:
        from app.services import admin_settings

        settings: Settings = request.app.state.settings
        limit: int | None = await admin_settings.effective_limit(session, settings, limit_attr)
        if limit is None:
            return
        redis = request.app.state.redis
        key = f"rl:{user['user_id']}:{capability}:{datetime.now(UTC):%Y%m%d}"
        count = await redis.incr(key)
        if count == 1:
            await redis.expire(key, _seconds_until_midnight_utc(datetime.now(UTC)))
        if count > limit:
            raise ApiError(
                429,
                "daily_limit_exceeded",
                f"已達今日 {capability} 用量上限。",
                {"limit": limit},
                headers={"Retry-After": str(_seconds_until_midnight_utc(datetime.now(UTC)))},
            )

    return _check
