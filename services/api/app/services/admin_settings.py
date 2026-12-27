"""後台執行設定（T2.12、FR-23.AC-3）：每日上限與模型實作順序。

存於 ``app_setting`` 表（跨重啟生效）；環境設定為後備值——資料庫無覆寫時
沿用 Settings（自架預設不設限、依 inference_profile 組實作）。
"""

from __future__ import annotations

from datetime import UTC, datetime
from typing import Any

from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.adapters.router import AdapterRouter
from app.db import tables

KEY_DAILY_LIMITS = "admin.daily_limits"
KEY_IMPLEMENTATIONS = "admin.implementations"

# AdminSettings.daily_limits 欄位 ↔ Settings 環境屬性
LIMIT_ATTRS = {
    "translations": "daily_limit_translations",
    "pronunciation_checks": "daily_limit_pronunciation",
    "tutor_questions": "daily_limit_tutor",
    "voice_inputs": "daily_limit_voice",
}


async def _read(session: AsyncSession, key: str) -> Any | None:
    row = (
        await session.execute(select(tables.app_setting).where(tables.app_setting.c.key == key))
    ).first()
    return None if row is None else row.value


async def _write(session: AsyncSession, key: str, value: Any) -> None:
    stmt = (
        pg_insert(tables.app_setting)
        .values(key=key, value=value)
        .on_conflict_do_update(
            index_elements=[tables.app_setting.c.key],
            set_={"value": value, "updated_at": datetime.now(UTC)},
        )
    )
    await session.execute(stmt)


async def get_daily_limits(session: AsyncSession) -> dict[str, int | None] | None:
    """後台覆寫的上限（None = 未覆寫）；升級前保存的資料可能缺少新增的項目。"""
    value = await _read(session, KEY_DAILY_LIMITS)
    if value is None:
        return None
    return {cap: value[cap] for cap in LIMIT_ATTRS if cap in value}


async def put_daily_limits(session: AsyncSession, limits: dict[str, int | None]) -> None:
    await _write(session, KEY_DAILY_LIMITS, {cap: limits.get(cap) for cap in LIMIT_ATTRS})
    await session.commit()


async def clear_daily_limits(session: AsyncSession) -> None:
    """清除覆寫，回到環境設定。"""
    from sqlalchemy import delete

    await session.execute(
        delete(tables.app_setting).where(tables.app_setting.c.key == KEY_DAILY_LIMITS)
    )
    await session.commit()


async def effective_limits(session: AsyncSession, settings: Any) -> dict[str, int | None]:
    """各項有效上限：DB 覆寫優先，其次環境設定；None = 不設限。"""
    overrides = await get_daily_limits(session) or {}
    return {
        cap: overrides[cap] if cap in overrides else getattr(settings, attr)
        for cap, attr in LIMIT_ATTRS.items()
    }


async def get_implementations(session: AsyncSession) -> dict[str, list[str]] | None:
    value = await _read(session, KEY_IMPLEMENTATIONS)
    if value is None:
        return None
    return {cap: list(names) for cap, names in value.items()}


async def put_implementations(session: AsyncSession, impls: dict[str, list[str]]) -> None:
    await _write(session, KEY_IMPLEMENTATIONS, impls)
    await session.commit()


def available_implementations(adapters: dict[str, AdapterRouter[Any]]) -> dict[str, list[str]]:
    """各能力目前可用的實作清單（GET /admin/settings 的基準與 PUT 的驗證用）。"""
    return {
        capability: [getattr(i, "name", str(i)) for i in router.impls]
        for capability, router in adapters.items()
    }


def apply_implementations(
    adapters: dict[str, AdapterRouter[Any]], impls_by_capability: dict[str, list[str]]
) -> None:
    """把後台設定的實作順序套用到 Router（啟用＝列入、停用＝移除）。"""
    for capability, names in impls_by_capability.items():
        router = adapters.get(capability)
        # 保存的實作可能在升級後已不存在：略過該能力，不影響其他能力
        if router is None or not set(names) & set(router.all_names()):
            continue
        router.reorder(names)


def parse_env_impls(settings: Any) -> dict[str, list[str]]:
    """啟動時的環境設定實作順序（未覆寫時的預設值）。"""
    available = {
        "translate": settings.translate_impls,
        "tts": settings.tts_impls,
        "asr": settings.asr_impls,
        "pronounce": settings.pronounce_impls,
        "llm": settings.llm_model,
    }
    return {
        cap: [s.strip() for s in names.split(",") if s.strip()]
        for cap, names in available.items()
        if names
    }
