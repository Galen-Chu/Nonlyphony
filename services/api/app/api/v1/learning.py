"""POST /v1/sync（T1.17、FR-24.AC-3/4）：A/B 參與者的假名化句卡與複習紀錄上傳。"""

from __future__ import annotations

from datetime import UTC, datetime
from typing import Any, Literal

from fastapi import APIRouter
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert as pg_insert

from app.api.deps import CurrentUser, SessionDep
from app.core.errors import ApiError
from app.db import tables

router = APIRouter(tags=["learning"])


class CardSync(BaseModel):
    card_id: str
    variant_id: str
    stability: float = 0
    difficulty: float = 0
    reps: int = 0
    lapses: int = 0
    state: Literal["new", "learning", "review", "relearning"] = "new"
    due_at: datetime
    deleted: bool = False
    updated_at: datetime


class ReviewLogSync(BaseModel):
    log_id: str
    card_id: str
    question_type: Literal["speak_from_native", "listen_choose", "cloze"]
    rating: int = Field(ge=1, le=4)
    correct: bool
    confused_with_lang: str | None = None
    pronunciation_grade: Literal["great", "good", "try_again"] | None = None
    is_delayed_test: bool = False
    reviewed_at: datetime


class SyncRequest(BaseModel):
    since: datetime | None = None
    cards: list[CardSync] = []
    review_logs: list[ReviewLogSync] = []


@router.post("/sync")
async def sync(body: SyncRequest, user: CurrentUser, session: SessionDep) -> dict[str, Any]:
    # FR-24.AC-4：未同意研究參與不上傳（階段 1 僅 A/B 參與者；FR-01 登入同步於 T2.02）
    if not user["research_consent"]:
        raise ApiError(403, "not_participating", "未同意研究參與，不上傳學習紀錄。")

    user_id = user["user_id"]

    # card：以 card_id 為鍵、updated_at 較新者為準
    for c in body.cards:
        existing = (
            await session.execute(
                select(tables.card.c.updated_at).where(
                    tables.card.c.card_id == c.card_id, tables.card.c.user_id == user_id
                )
            )
        ).scalar_one_or_none()
        if existing is not None and existing >= c.updated_at:
            continue
        await session.execute(
            pg_insert(tables.card)
            .values(
                card_id=c.card_id,
                user_id=user_id,
                variant_id=c.variant_id,
                stability=c.stability,
                difficulty=c.difficulty,
                reps=c.reps,
                lapses=c.lapses,
                state=c.state,
                due_at=c.due_at,
                deleted=c.deleted,
                updated_at=c.updated_at,
            )
            .on_conflict_do_update(
                index_elements=["card_id"],
                set_={
                    "stability": c.stability,
                    "difficulty": c.difficulty,
                    "reps": c.reps,
                    "lapses": c.lapses,
                    "state": c.state,
                    "due_at": c.due_at,
                    "deleted": c.deleted,
                    "updated_at": c.updated_at,
                },
            )
        )

    # review_log：只增不改（歸屬經 card.user_id）
    for log in body.review_logs:
        await session.execute(
            pg_insert(tables.review_log)
            .values(
                log_id=log.log_id,
                card_id=log.card_id,
                question_type=log.question_type,
                rating=log.rating,
                correct=log.correct,
                confused_with_lang=log.confused_with_lang,
                pronunciation_grade=log.pronunciation_grade,
                is_delayed_test=log.is_delayed_test,
                reviewed_at=log.reviewed_at,
            )
            .on_conflict_do_nothing()
        )
    await session.commit()

    # 回傳伺服器端較新的資料（供日後雙向同步；階段 1 參與者單向為主）
    server_time = datetime.now(UTC)
    card_rows = (
        (
            await session.execute(
                select(tables.card).where(
                    tables.card.c.user_id == user_id,
                    tables.card.c.updated_at > (body.since or datetime.min.replace(tzinfo=UTC)),
                )
            )
        )
        .mappings()
        .all()
    )
    log_rows = (
        (
            await session.execute(
                select(tables.review_log)
                .join(tables.card, tables.card.c.card_id == tables.review_log.c.card_id)
                .where(
                    tables.card.c.user_id == user_id,
                    tables.review_log.c.reviewed_at
                    > (body.since or datetime.min.replace(tzinfo=UTC)),
                )
            )
        )
        .mappings()
        .all()
    )

    return {
        "server_time": server_time,
        "cards": [
            {
                "card_id": str(r["card_id"]),
                "variant_id": str(r["variant_id"]),
                "stability": r["stability"],
                "difficulty": r["difficulty"],
                "reps": r["reps"],
                "lapses": r["lapses"],
                "state": r["state"],
                "due_at": r["due_at"],
                "deleted": r["deleted"],
                "updated_at": r["updated_at"],
            }
            for r in card_rows
        ],
        "review_logs": [
            {
                "log_id": str(r["log_id"]),
                "card_id": str(r["card_id"]),
                "question_type": r["question_type"],
                "rating": r["rating"],
                "correct": r["correct"],
                "confused_with_lang": r["confused_with_lang"],
                "pronunciation_grade": r["pronunciation_grade"],
                "is_delayed_test": r["is_delayed_test"],
                "reviewed_at": r["reviewed_at"],
            }
            for r in log_rows
        ],
    }
