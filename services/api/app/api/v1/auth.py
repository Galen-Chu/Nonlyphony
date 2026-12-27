"""POST /v1/auth/anonymous：以裝置匿名 ID 取得訪客 Token（T1.01、FR-01 匿名部分）；
DELETE /v1/me：刪除伺服器端個人資料（FR-01.AC-4）。"""

from __future__ import annotations

import hashlib
from typing import Literal
from uuid import UUID, uuid4

from fastapi import APIRouter, Response, status
from pydantic import BaseModel, Field
from sqlalchemy import delete, update
from sqlalchemy.dialects.postgresql import insert as pg_insert

from app.api.deps import CurrentUser, SessionDep, SettingsDep
from app.core.jwt import create_token
from app.db import tables

router = APIRouter(tags=["auth"])


class AnonymousRequest(BaseModel):
    device_id: str = Field(min_length=8, max_length=64)
    native_lang: Literal["zh-Hant", "en"]


class TokenResponse(BaseModel):
    access_token: str
    expires_in: int
    user_id: str
    is_guest: bool


def hash_device_id(device_id: str, secret: str) -> str:
    """伺服器只存裝置 ID 的雜湊（openapi 註記）。"""
    return hashlib.sha256(f"{secret}:{device_id}".encode()).hexdigest()


@router.post("/auth/anonymous", response_model=TokenResponse)
async def anonymous_auth(
    req: AnonymousRequest, session: SessionDep, settings: SettingsDep
) -> TokenResponse:
    device_hash = hash_device_id(req.device_id, settings.jwt_secret)
    stmt = (
        pg_insert(tables.app_user)
        .values(
            user_id=uuid4(),
            device_id_hash=device_hash,
            native_lang=req.native_lang,
        )
        .on_conflict_do_update(
            index_elements=[tables.app_user.c.device_id_hash],
            set_={"native_lang": req.native_lang},
        )
        .returning(tables.app_user.c.user_id)
    )
    user_id = (await session.execute(stmt)).scalar_one()
    await session.commit()
    token = create_token(
        user_id if isinstance(user_id, UUID) else UUID(str(user_id)),
        secret=settings.jwt_secret,
        algorithm=settings.jwt_algorithm,
        expires_in=settings.jwt_expire_seconds,
        is_guest=True,
    )
    return TokenResponse(
        access_token=token,
        expires_in=settings.jwt_expire_seconds,
        user_id=str(user_id),
        is_guest=True,
    )


@router.delete("/me", status_code=status.HTTP_204_NO_CONTENT)
async def delete_me(user: CurrentUser, session: SessionDep) -> Response:
    """立即刪除（ADR-020）；個人資料由外鍵 ON DELETE CASCADE 一併移除。

    翻譯快取與已公開的 CC0 社群句不連結身分，不在刪除範圍。"""
    user_id = user["user_id"]
    # 管理員審核過的資料保留，只移除審核者關聯
    await session.execute(
        update(tables.community_contribution)
        .where(tables.community_contribution.c.reviewed_by == user_id)
        .values(reviewed_by=None)
    )
    await session.execute(
        update(tables.translation_report)
        .where(tables.translation_report.c.resolved_by == user_id)
        .values(resolved_by=None)
    )
    await session.execute(delete(tables.app_user).where(tables.app_user.c.user_id == user_id))
    await session.commit()
    return Response(status_code=status.HTTP_204_NO_CONTENT)
