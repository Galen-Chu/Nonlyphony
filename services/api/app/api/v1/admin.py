"""GET /v1/admin/experiments/{exp_id}/export（T1.18、FR-24.AC-5）。

CSV 僅含假名化 ID（user_id 的 SHA-256 前 16 碼）與 docs/07 §3 指標，
不含任何可識別個人的資料。
"""

from __future__ import annotations

import csv
import hashlib
import io
from typing import Any

from fastapi import APIRouter
from fastapi.responses import StreamingResponse
from sqlalchemy import Integer, func, select

from app.api.deps import CurrentUser, SessionDep
from app.core.errors import ApiError
from app.db import tables

router = APIRouter(tags=["admin"])


@router.get("/admin/experiments/{exp_id}/export")
async def export_experiment(exp_id: str, user: CurrentUser, session: SessionDep) -> Any:
    # FR-23.AC-4：非管理員 403
    if user["role"] not in ("content_admin", "system_admin"):
        raise ApiError(403, "forbidden", "需要管理員權限。")

    exp = (
        (
            await session.execute(
                select(tables.experiment).where(tables.experiment.c.exp_id == exp_id)
            )
        )
        .mappings()
        .first()
    )
    if exp is None:
        raise ApiError(404, "not_found", "實驗不存在。")

    assignments = (
        (
            await session.execute(
                select(tables.experiment_assignment).where(
                    tables.experiment_assignment.c.exp_id == exp_id
                )
            )
        )
        .mappings()
        .all()
    )

    buf = io.StringIO()
    writer = csv.writer(buf)
    writer.writerow(
        [
            "pseudonym",
            "group",
            "cards",
            "delayed_total",
            "delayed_correct",
            "wrong_total",
            "confused_total",
            "first_activity",
            "last_activity",
        ]
    )

    for a in assignments:
        user_id = a["user_id"]
        pseudonym = hashlib.sha256(f"ab:{user_id}".encode()).hexdigest()[:16]

        cards_n = (
            await session.execute(
                select(func.count())
                .select_from(tables.card)
                .where(tables.card.c.user_id == user_id)
            )
        ).scalar_one()

        delayed = (
            (
                await session.execute(
                    select(
                        func.count().label("total"),
                        func.sum(func.cast(tables.review_log.c.correct, Integer)).label("correct"),
                    )
                    .select_from(tables.review_log)
                    .join(tables.card, tables.card.c.card_id == tables.review_log.c.card_id)
                    .where(
                        tables.card.c.user_id == user_id,
                        tables.review_log.c.is_delayed_test.is_(True),
                    )
                )
            )
            .mappings()
            .first()
        )

        wrong = (
            await session.execute(
                select(func.count())
                .select_from(tables.review_log)
                .join(tables.card, tables.card.c.card_id == tables.review_log.c.card_id)
                .where(tables.card.c.user_id == user_id, tables.review_log.c.correct.is_(False))
            )
        ).scalar_one()

        confused = (
            await session.execute(
                select(func.count())
                .select_from(tables.review_log)
                .join(tables.card, tables.card.c.card_id == tables.review_log.c.card_id)
                .where(
                    tables.card.c.user_id == user_id,
                    tables.review_log.c.confused_with_lang.isnot(None),
                )
            )
        ).scalar_one()

        activity = (
            (
                await session.execute(
                    select(
                        func.min(tables.review_log.c.reviewed_at).label("first"),
                        func.max(tables.review_log.c.reviewed_at).label("last"),
                    )
                    .select_from(tables.review_log)
                    .join(tables.card, tables.card.c.card_id == tables.review_log.c.card_id)
                    .where(tables.card.c.user_id == user_id)
                )
            )
            .mappings()
            .first()
        )

        writer.writerow(
            [
                pseudonym,
                a["group_key"],
                cards_n,
                delayed["total"] or 0,
                int(delayed["correct"] or 0),
                wrong,
                confused,
                (activity["first"] or "") if activity is not None else "",
                (activity["last"] or "") if activity is not None else "",
            ]
        )

    return StreamingResponse(
        iter([buf.getvalue()]),
        media_type="text/csv",
        headers={"Content-Disposition": f'attachment; filename="{exp_id}.csv"'},
    )
