"""社群句庫貢獻（T3.04、FR-20 擴充、ADR-014）。

貢獻流程：使用者以母語提交一句（必須明確同意 CC0）→ pending →
content_admin 審核（admin.py）→ 通過後建立 `origin='community'` 的句子並
以機器翻譯補齊各目標語言 variants。句子以貢獻者母語呈現（句庫過濾條件
與官方句一致，見 phrases.phrasebook）。
"""

from __future__ import annotations

from datetime import UTC, datetime
from typing import Any, Literal

from fastapi import APIRouter, status
from pydantic import BaseModel, Field
from sqlalchemy import Date, func, select
from sqlalchemy.dialects.postgresql import insert as pg_insert

from app.api.deps import CurrentUser, SessionDep
from app.api.v1.phrases import text_hash
from app.core.errors import ApiError
from app.db import tables

router = APIRouter(tags=["community"])

# 防灌水上限：同一使用者每日貢獻筆數（拒絕由後台處理，正常使用遠低於此）
DAILY_LIMIT = 20


class ContributionRequest(BaseModel):
    source_text: str = Field(min_length=1, max_length=200)
    topic: Literal["travel", "work", "daily"] | None = None
    # ADR-014：貢獻內容以 CC0 1.0 釋出——必須明確同意（false／缺漏皆 422）
    cc0: Literal[True]


@router.post("/community/contributions", status_code=status.HTTP_201_CREATED)
async def submit_contribution(
    body: ContributionRequest, user: CurrentUser, session: SessionDep
) -> dict[str, Any]:
    source_lang = user["native_lang"]  # 句庫以使用者母語呈現（FR-20）
    thash = text_hash(body.source_text, source_lang)

    # 已在句庫（official／community）→ 不重複收
    in_library = (
        await session.execute(
            select(tables.phrase.c.phrase_id).where(
                tables.phrase.c.text_hash == thash,
                tables.phrase.c.origin.in_(["official", "community"]),
            )
        )
    ).scalar_one_or_none()
    if in_library is not None:
        raise ApiError(409, "already_in_library", "這個句子已經在句庫中了。")

    # 每日上限（UTC 日；自架小型實例的防灌水措施）
    today = datetime.now(UTC).date()
    submitted_today = (
        await session.execute(
            select(func.count())
            .select_from(tables.community_contribution)
            .where(
                tables.community_contribution.c.submitted_by == user["user_id"],
                func.cast(tables.community_contribution.c.created_at, Date) == today,
            )
        )
    ).scalar_one()
    if submitted_today >= DAILY_LIMIT:
        raise ApiError(429, "daily_limit", "今日的貢獻次數已達上限，明天再試。")

    row = (
        await session.execute(
            pg_insert(tables.community_contribution)
            .values(
                source_text=body.source_text,
                source_lang=source_lang,
                text_hash=thash,
                topic=body.topic,
                status="pending",
                submitted_by=user["user_id"],
                cc0_consented_at=func.now(),
            )
            .on_conflict_do_nothing(index_elements=["text_hash"])
            .returning(tables.community_contribution.c.contribution_id)
        )
    ).scalar_one_or_none()
    if row is None:  # UNIQUE(text_hash)：同句已有人貢獻（含審核中／已拒絕）
        raise ApiError(409, "duplicate_contribution", "這個句子已經有人貢獻過了。")
    await session.commit()
    return {"contribution_id": str(row), "status": "pending"}
