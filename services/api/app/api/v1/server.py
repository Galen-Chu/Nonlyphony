"""GET /v1/server/info 與 GET /v1/languages（T1.02、FR-03／FR-26）。"""

from __future__ import annotations

from typing import Any

from fastapi import APIRouter
from pydantic import BaseModel
from sqlalchemy import select

from app.api.deps import SessionDep, SettingsDep
from app.db import tables

router = APIRouter(tags=["server"])


class DailyLimits(BaseModel):
    translations: int
    pronunciation_checks: int
    tutor_questions: int


class ServerInfo(BaseModel):
    name: str
    api_version: str
    target_languages: list[str]
    native_languages: list[str]
    features: dict[str, Any]
    daily_limits: DailyLimits | None


class Language(BaseModel):
    lang_code: str
    name_en: str
    name_zh_hant: str
    family: str
    branch: str | None
    script: str
    romanization: str | None
    tts_supported: bool
    asr_supported: bool
    pronounce_supported: bool


async def _language_rows(session: SessionDep) -> list[Any]:
    return list(
        (
            await session.execute(select(tables.language).order_by(tables.language.c.lang_code))
        ).mappings()
    )


@router.get("/server/info", response_model=ServerInfo)
async def server_info(session: SessionDep, settings: SettingsDep) -> ServerInfo:
    rows = await _language_rows(session)
    targets = [r["lang_code"] for r in rows if r["is_target"]]
    natives = [r["lang_code"] for r in rows if r["is_native_ui"]]
    limits = (
        DailyLimits(
            translations=settings.daily_limit_translations or 0,
            pronunciation_checks=settings.daily_limit_pronunciation or 0,
            tutor_questions=settings.daily_limit_tutor or 0,
        )
        if any(
            (
                settings.daily_limit_translations,
                settings.daily_limit_pronunciation,
                settings.daily_limit_tutor,
            )
        )
        else None
    )
    return ServerInfo(
        name=settings.server_name,
        api_version=settings.api_version,
        target_languages=targets,
        native_languages=natives,
        features={
            "contrast": True,  # P0（T1.07）
            "tutor": False,  # P1（T2.10）
            "asr": False,  # P1（T2.04）
            "pronunciation": [r["lang_code"] for r in rows if r["pronounce_supported"]],
        },
        daily_limits=limits,
    )


@router.get("/languages", response_model=list[Language])
async def languages(session: SessionDep) -> list[Language]:
    rows = await _language_rows(session)
    return [Language(**dict(r)) for r in rows]
