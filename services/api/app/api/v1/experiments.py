"""GET /v1/experiments/assignment（T1.16、FR-24）。"""

from __future__ import annotations

import hashlib
from typing import Any

from fastapi import APIRouter, Response
from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert as pg_insert

from app.api.deps import CurrentUser, SessionDep
from app.db import tables

router = APIRouter(tags=["experiments"])

# docs/07 §時程：延遲測驗 7 天後（排程與推播於 T1.18）
DELAYED_TEST_AFTER_DAYS = 7


@router.get("/experiments/assignment")
async def get_assignment(user: CurrentUser, session: SessionDep) -> Any:
    # FR-24.AC-4：未同意研究參與 → 不分組、不上傳
    if not user["research_consent"]:
        return Response(status_code=204)

    exp = (
        (
            await session.execute(
                select(tables.experiment)
                .where(tables.experiment.c.active.is_(True))
                .order_by(
                    tables.experiment.c.started_at.desc().nulls_last(), tables.experiment.c.exp_id
                )
                .limit(1)
            )
        )
        .mappings()
        .first()
    )
    if exp is None:
        return Response(status_code=204)

    row = (
        (
            await session.execute(
                select(tables.experiment_assignment).where(
                    tables.experiment_assignment.c.exp_id == exp["exp_id"],
                    tables.experiment_assignment.c.user_id == user["user_id"],
                )
            )
        )
        .mappings()
        .first()
    )
    if row is None:
        # FR-24.AC-1：以 exp_id＋user_id 雜湊穩定分組，寫入後不變
        digest = hashlib.sha256(f"{exp['exp_id']}:{user['user_id']}".encode()).digest()
        group_key = "A" if digest[0] < 128 else "B"
        await session.execute(
            pg_insert(tables.experiment_assignment)
            .values(exp_id=exp["exp_id"], user_id=user["user_id"], group_key=group_key)
            .on_conflict_do_nothing()
        )
        await session.commit()
        row = (
            (
                await session.execute(
                    select(tables.experiment_assignment).where(
                        tables.experiment_assignment.c.exp_id == exp["exp_id"],
                        tables.experiment_assignment.c.user_id == user["user_id"],
                    )
                )
            )
            .mappings()
            .first()
        )

    groups: dict[str, Any] = exp["groups"]
    if row is None:  # pragma: no cover — on_conflict_do_nothing 後必存在
        return Response(status_code=204)
    config = groups.get(row["group_key"], {})
    max_langs = int(config.get("max_langs", 6))
    min_langs = int(config.get("min_langs", max_langs))
    return {
        "exp_id": exp["exp_id"],
        "group": row["group_key"],
        "min_langs": min_langs,
        "max_langs": max_langs,
        "delayed_test_after_days": DELAYED_TEST_AFTER_DAYS,
    }
