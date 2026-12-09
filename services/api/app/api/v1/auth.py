"""POST /v1/auth/anonymous：以裝置匿名 ID 取得訪客 Token（T1.01、FR-01 匿名部分）。"""

from __future__ import annotations

import hashlib
from typing import Literal
from uuid import UUID, uuid4

from fastapi import APIRouter
from pydantic import BaseModel, Field
from sqlalchemy.dialects.postgresql import insert as pg_insert

from app.api.deps import SessionDep, SettingsDep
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
