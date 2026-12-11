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
    from app.services import admin_settings

    rows = await _language_rows(session)
    targets = [r["lang_code"] for r in rows if r["is_target"]]
    natives = [r["lang_code"] for r in rows if r["is_native_ui"]]
    # FR-23.AC-3：後台覆寫優先，其次環境設定（全部未設＝不設限）
    overrides = await admin_settings.get_daily_limits(session)
    effective = {
        "translations": (
            overrides["translations"]
            if overrides is not None
            else settings.daily_limit_translations
        ),
        "pronunciation_checks": (
            overrides["pronunciation_checks"]
            if overrides is not None
            else settings.daily_limit_pronunciation
        ),
        "tutor_questions": (
            overrides["tutor_questions"] if overrides is not None else settings.daily_limit_tutor
        ),
    }
    limits = (
        DailyLimits(
            translations=effective["translations"] or 0,
            pronunciation_checks=effective["pronunciation_checks"] or 0,
            tutor_questions=effective["tutor_questions"] or 0,
        )
        if any(v is not None for v in effective.values())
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
