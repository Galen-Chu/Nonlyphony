"""AI 家教追問（T2.10、FR-21）：POST /v1/tutor/ask 以母語串流回答。"""

from __future__ import annotations

import json
from collections.abc import AsyncIterator
from typing import Annotated, Any, Literal
from uuid import UUID

from fastapi import APIRouter, Depends
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field
from sqlalchemy import select

from app.adapters.router import AllImplementationsFailedError
from app.api.deps import AdaptersDep, CurrentUser, SessionDep, daily_limit_dependency
from app.core.errors import ApiError
from app.db import tables

router = APIRouter(tags=["tutor"])

TutorLimit = Annotated[
    None, Depends(daily_limit_dependency("tutor_questions", "daily_limit_tutor"))
]

# FR-21.AC-1（以母語回答）＋AC-2（離題婉拒並引導回學習）
TUTOR_SYSTEM = (
    "You are a patient multilingual language tutor inside a translation-learning app. "
    "Always write your answer in the learner's native language. Base every answer on "
    "the given source sentence and its translations, quoting their words in the "
    "original languages when useful. Keep answers short (under 150 words) and concrete. "
    "If the question is unrelated to these sentences or to language learning, politely "
    "decline in one sentence and steer the learner back to a language question."
)


class TutorHistoryItem(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(min_length=1, max_length=2000)


class TutorAskRequest(BaseModel):
    variant_id: UUID
    question: str = Field(min_length=1, max_length=300)
    history: list[TutorHistoryItem] = Field(default_factory=list, max_length=6)


def _sse(event: str, data: dict[str, Any]) -> str:
    return f"event: {event}\ndata: {json.dumps(data, ensure_ascii=False)}\n\n"


async def _stream_with_failover(impls: list[Any], system: str, user: str) -> AsyncIterator[str]:
    """依序嘗試各 LLM 實作；首塊前失敗可切換，開始串流後錯誤向上拋。"""
    causes: dict[str, str] = {}
    for impl in impls:
        name = getattr(impl, "name", str(impl))
        try:
            iterator = impl.stream(system, user)
            first: str | None = None
            async for chunk in iterator:
                first = chunk
                break
            if first is None:
                causes[name] = "empty stream"
                continue
            yield first
            async for chunk in iterator:
                yield chunk
            return
        except Exception as exc:  # 首塊前失敗 → 下一個實作
            causes[name] = f"{type(exc).__name__}: {exc}"
    raise AllImplementationsFailedError("llm", causes)


@router.post("/tutor/ask")
async def tutor_ask(
    req: TutorAskRequest,
    user: CurrentUser,
    session: SessionDep,
    adapters: AdaptersDep,
    _: TutorLimit,
) -> StreamingResponse:
    """FR-21.AC-1：以母語串流回答（delta→done；服務不可用回 error 事件）。"""
    variant = (
        await session.execute(
            select(tables.phrase_variant).where(
                tables.phrase_variant.c.variant_id == req.variant_id,
                tables.phrase_variant.c.superseded_by.is_(None),
            )
        )
    ).first()
    if variant is None:
        raise ApiError(404, "not_found", "譯文不存在。")
    phrase = (
        await session.execute(
            select(tables.phrase).where(tables.phrase.c.phrase_id == variant.phrase_id)
        )
    ).first()
    assert phrase is not None, "variant 存在時所屬 phrase 必存在（FK）"

    history = "\n".join(
        f"{'Learner' if h.role == 'user' else 'Tutor'}: {h.content}" for h in req.history
    )
    user_prompt = (
        f"Source sentence ({phrase.source_lang}): {phrase.source_text}\n"
        f"Translation ({variant.lang_code}): {variant.text}\n"
        f"Learner's native language: {user['native_lang']}\n"
        + (f"Conversation so far:\n{history}\n" if history else "")
        + f"Question: {req.question}"
    )

    async def stream() -> Any:
        try:
            impls = list(adapters["llm"].impls)
            async for chunk in _stream_with_failover(impls, TUTOR_SYSTEM, user_prompt):
                yield _sse("delta", {"text": chunk})
            yield _sse("done", {})
        except AllImplementationsFailedError:
            yield _sse("error", {"code": "tutor_unavailable", "retryable": True})

    return StreamingResponse(
        stream(), media_type="text/event-stream", headers={"Cache-Control": "no-cache"}
    )
