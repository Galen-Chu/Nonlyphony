"""管理後台 API（T2.12、FR-23）：句庫、混淆規則、回報審核、用量與模型。

- AC-1 內容管理員（content_admin／system_admin）：官方句庫與 ConfusionRule
  的新增、編輯、停用。
- AC-2 翻譯回報：檢視、修正（寫入新 variant，provider=human）與關閉。
- AC-3 系統管理員（system_admin）：每日上限、模型實作啟停、健康狀態。
- AC-4 非管理員一律 403。
- 管理碼登入（POST /admin/auth/token）：自架部署用，須設定 ADMIN_CODE。
"""

from __future__ import annotations

import asyncio
import csv
import hashlib
import hmac
import io
from typing import Any, Literal
from uuid import UUID, uuid4

from fastapi import APIRouter, Request
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field
from sqlalchemy import Integer, func, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import AdaptersDep, CurrentUser, SessionDep, SettingsDep
from app.api.v1.phrases import text_hash
from app.core.errors import ApiError
from app.core.jwt import create_token
from app.db import tables
from app.services import admin_settings

router = APIRouter(tags=["admin"])

CONTENT_ROLES = ("content_admin", "system_admin")
ADMIN_EMAIL = "admin@local"


def _require_content(user: CurrentUser) -> None:
    if user["role"] not in CONTENT_ROLES:
        raise ApiError(403, "forbidden", "需要內容管理員權限。")


def _require_system(user: CurrentUser) -> None:
    if user["role"] != "system_admin":
        raise ApiError(403, "forbidden", "需要系統管理員權限。")


# ── 管理碼登入（自架部署） ───────────────────────────────────────────────────


class AdminAuthRequest(BaseModel):
    admin_code: str = Field(min_length=8, max_length=256)


_AUTH_FAIL_KEY = "admin-auth-fail"
_AUTH_FAIL_LIMIT = 5
_AUTH_FAIL_WINDOW_S = 900


@router.post("/admin/auth/token")
async def admin_auth_token(
    req: AdminAuthRequest, request: Request, session: SessionDep, settings: SettingsDep
) -> dict[str, Any]:
    if not settings.admin_code:
        raise ApiError(503, "admin_auth_disabled", "未設定 ADMIN_CODE，管理碼登入已停用。")

    redis = request.app.state.redis
    fails = await redis.get(_AUTH_FAIL_KEY)
    if fails is not None and int(fails) >= _AUTH_FAIL_LIMIT:
        raise ApiError(
            429,
            "too_many_attempts",
            "管理碼錯誤次數過多，請稍後再試。",
            headers={"Retry-After": str(_AUTH_FAIL_WINDOW_S)},
        )

    if not hmac.compare_digest(req.admin_code, settings.admin_code):
        count = await redis.incr(_AUTH_FAIL_KEY)
        if count == 1:
            await redis.expire(_AUTH_FAIL_KEY, _AUTH_FAIL_WINDOW_S)
        raise ApiError(403, "invalid_admin_code", "管理碼不正確。")
    await redis.delete(_AUTH_FAIL_KEY)

    stmt = (
        pg_insert(tables.app_user)
        .values(
            user_id=uuid4(),
            email=ADMIN_EMAIL,
            native_lang="zh-Hant",
            role="system_admin",
            auth_provider="admin_code",
        )
        .on_conflict_do_update(
            index_elements=[tables.app_user.c.email],
            set_={"role": "system_admin", "deleted_at": None},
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
        is_guest=False,
    )
    return {
        "access_token": token,
        "expires_in": settings.jwt_expire_seconds,
        "user_id": str(user_id),
        "is_guest": False,
    }


# ── 混淆點規則（FR-23.AC-1） ─────────────────────────────────────────────────


RuleType = Literal["pronunciation", "false_friend", "spelling", "word_order"]


class ConfusionRuleIn(BaseModel):
    rule_id: str = Field(min_length=3, max_length=128)
    type: RuleType
    lang_a: str = Field(min_length=2, max_length=16)
    lang_b: str | None = Field(default=None, max_length=16)
    pattern: dict[str, Any]
    explanation: dict[str, str]
    enabled: bool = True


class ConfusionRulePatch(BaseModel):
    type: RuleType | None = None
    lang_a: str | None = Field(default=None, min_length=2, max_length=16)
    lang_b: str | None = Field(default=None, max_length=16)
    pattern: dict[str, Any] | None = None
    explanation: dict[str, str] | None = None
    enabled: bool | None = None


def _rule_dict(row: Any) -> dict[str, Any]:
    return {
        "rule_id": row["rule_id"],
        "type": row["type"],
        "lang_a": row["lang_a"],
        "lang_b": row["lang_b"],
        "pattern": row["pattern"],
        "explanation": row["explanation"],
        "enabled": row["enabled"],
    }


@router.get("/admin/confusion-rules")
async def list_confusion_rules(user: CurrentUser, session: SessionDep) -> list[dict[str, Any]]:
    _require_content(user)
    rows = (
        (
            await session.execute(
                select(tables.confusion_rule).order_by(tables.confusion_rule.c.rule_id)
            )
        )
        .mappings()
        .all()
    )
    return [_rule_dict(r) for r in rows]


@router.post("/admin/confusion-rules", status_code=201)
async def create_confusion_rule(
    rule: ConfusionRuleIn, user: CurrentUser, session: SessionDep
) -> dict[str, Any]:
    _require_content(user)
    exists = (
        await session.execute(
            select(tables.confusion_rule.c.rule_id).where(
                tables.confusion_rule.c.rule_id == rule.rule_id
            )
        )
    ).first()
    if exists is not None:
        raise ApiError(409, "conflict", "rule_id 已存在。")
    await session.execute(
        pg_insert(tables.confusion_rule).values(
            rule_id=rule.rule_id,
            type=rule.type,
            lang_a=rule.lang_a,
            lang_b=rule.lang_b,
            pattern=rule.pattern,
            explanation=rule.explanation,
            enabled=rule.enabled,
        )
    )
    await session.commit()
    return {"rule_id": rule.rule_id}


@router.patch("/admin/confusion-rules/{rule_id}")
async def update_confusion_rule(
    rule_id: str,
    patch: ConfusionRulePatch,
    user: CurrentUser,
    session: SessionDep,
) -> dict[str, Any]:
    _require_content(user)
    existing = (
        await session.execute(
            select(tables.confusion_rule).where(tables.confusion_rule.c.rule_id == rule_id)
        )
    ).first()
    if existing is None:
        raise ApiError(404, "not_found", "規則不存在。")
    values = {k: v for k, v in patch.model_dump(exclude_unset=True).items() if v is not None}
    if not values:
        raise ApiError(422, "validation_error", "沒有可更新的欄位。")
    values["updated_at"] = func.now()
    await session.execute(
        update(tables.confusion_rule)
        .where(tables.confusion_rule.c.rule_id == rule_id)
        .values(**values)
    )
    await session.commit()
    return {"rule_id": rule_id}


# ── 官方句庫（FR-23.AC-1） ───────────────────────────────────────────────────


class PhrasebookVariantIn(BaseModel):
    lang: str = Field(min_length=2, max_length=16)
    text: str = Field(min_length=1, max_length=500)
    romanization: str | None = Field(default=None, max_length=500)


class PhrasebookCreate(BaseModel):
    source_text: str = Field(min_length=1, max_length=200)
    source_lang: str = Field(min_length=2, max_length=16)
    topic: Literal["travel", "work", "daily"]
    variants: list[PhrasebookVariantIn] = Field(default_factory=list)


class PhrasebookPatch(BaseModel):
    source_text: str | None = Field(default=None, min_length=1, max_length=200)
    topic: Literal["travel", "work", "daily"] | None = None
    active: bool | None = None
    variants: list[PhrasebookVariantIn] | None = None


def _variant_dict(v: Any) -> dict[str, Any]:
    return {
        "variant_id": str(v["variant_id"]),
        "lang": v["lang_code"],
        "text": v["text"],
        "romanization": v["romanization"],
        "provider": v["provider"],
        "reviewed": v["reviewed"],
    }


async def _phrasebook_entries(
    session: AsyncSession, *, topic: str | None = None, active_only: bool = False
) -> list[dict[str, Any]]:
    stmt = select(tables.phrase).where(tables.phrase.c.origin == "official")
    if topic is not None:
        stmt = stmt.where(tables.phrase.c.topic == topic)
    if active_only:
        stmt = stmt.where(tables.phrase.c.active.is_(True))
    rows = (await session.execute(stmt.order_by(tables.phrase.c.source_text))).mappings().all()
    if not rows:
        return []
    vrows = (
        (
            await session.execute(
                select(tables.phrase_variant)
                .where(
                    tables.phrase_variant.c.phrase_id.in_([r["phrase_id"] for r in rows]),
                    tables.phrase_variant.c.superseded_by.is_(None),
                )
                .order_by(tables.phrase_variant.c.lang_code)
            )
        )
        .mappings()
        .all()
    )
    by_phrase: dict[Any, list[dict[str, Any]]] = {}
    for v in vrows:
        by_phrase.setdefault(v["phrase_id"], []).append(_variant_dict(v))
    return [
        {
            "phrase_id": str(r["phrase_id"]),
            "source_text": r["source_text"],
            "source_lang": r["source_lang"],
            "topic": r["topic"],
            "active": r["active"],
            "variants": by_phrase.get(r["phrase_id"], []),
        }
        for r in rows
    ]


@router.get("/admin/phrasebook")
async def admin_list_phrasebook(
    user: CurrentUser, session: SessionDep, topic: str | None = None
) -> list[dict[str, Any]]:
    _require_content(user)
    if topic is not None and topic not in {"travel", "work", "daily"}:
        raise ApiError(422, "validation_error", "topic 須為 travel/work/daily。")
    return await _phrasebook_entries(session, topic=topic)


async def _upsert_variants(
    session: AsyncSession, phrase_id: UUID, variants: list[PhrasebookVariantIn]
) -> None:
    """以語言為鍵新增或取代譯文：舊 variant 標記 superseded_by，新 variant
    為人工校對（provider=human、reviewed=true；FR-23.AC-1 編輯、AC-2 同模式）。"""
    for v in variants:
        old = (
            await session.execute(
                select(tables.phrase_variant)
                .where(
                    tables.phrase_variant.c.phrase_id == phrase_id,
                    tables.phrase_variant.c.lang_code == v.lang,
                    tables.phrase_variant.c.superseded_by.is_(None),
                )
                .order_by(tables.phrase_variant.c.created_at.desc())
                .limit(1)
            )
        ).first()
        register = old.register if old is not None else "neutral"
        romanization = (
            v.romanization
            if v.romanization is not None
            else (old.romanization if old is not None else None)
        )
        new_id = uuid4()
        # uq_variant_current（phrase＋lang＋register 現行唯一）與 superseded_by
        # 外鍵互相箝制：同一交易內先讓舊 variant 暫時 self-reference 融出 slot，
        # 插入新列後再改指向新 variant（原子，失敗整筆回滾）。
        if old is not None:
            await session.execute(
                update(tables.phrase_variant)
                .where(tables.phrase_variant.c.variant_id == old.variant_id)
                .values(superseded_by=old.variant_id)
            )
        await session.execute(
            pg_insert(tables.phrase_variant).values(
                variant_id=new_id,
                phrase_id=phrase_id,
                lang_code=v.lang,
                register=register,
                text=v.text,
                romanization=romanization,
                is_source=False,
                provider="human",
                reviewed=True,
            )
        )
        if old is not None:
            await session.execute(
                update(tables.phrase_variant)
                .where(tables.phrase_variant.c.variant_id == old.variant_id)
                .values(superseded_by=new_id)
            )


@router.post("/admin/phrasebook", status_code=201)
async def create_phrasebook_sentence(
    req: PhrasebookCreate, user: CurrentUser, session: SessionDep
) -> dict[str, Any]:
    _require_content(user)
    thash = text_hash(req.source_text, req.source_lang)
    exists = (
        await session.execute(
            select(tables.phrase.c.phrase_id).where(
                tables.phrase.c.text_hash == thash, tables.phrase.c.origin == "official"
            )
        )
    ).first()
    if exists is not None:
        raise ApiError(409, "conflict", "相同句子已存在於官方句庫。")
    phrase_id = uuid4()
    await session.execute(
        pg_insert(tables.phrase).values(
            phrase_id=phrase_id,
            source_text=req.source_text,
            source_lang=req.source_lang,
            text_hash=thash,
            origin="official",
            topic=req.topic,
            active=True,
        )
    )
    await _upsert_variants(session, phrase_id, req.variants)
    await session.commit()
    return {"phrase_id": str(phrase_id)}


# ── 社群句庫貢獻審核（T3.04、ADR-014 CC0） ────────────────────────────────────


class ContributionReview(BaseModel):
    action: Literal["approve", "reject"]
    note: str | None = None


def _contribution_out(r: Any) -> dict[str, Any]:
    return {
        "contribution_id": str(r.contribution_id),
        "source_text": r.source_text,
        "source_lang": r.source_lang,
        "topic": r.topic,
        "status": r.status,
        "submitted_by": str(r.submitted_by),
        "created_at": r.created_at.isoformat(),
        "phrase_id": str(r.phrase_id) if r.phrase_id is not None else None,
        "review_note": r.review_note,
        "reviewed_at": r.reviewed_at.isoformat() if r.reviewed_at is not None else None,
    }


@router.get("/admin/community/contributions")
async def admin_list_contributions(
    user: CurrentUser, session: SessionDep, status: str = "pending"
) -> list[dict[str, Any]]:
    _require_content(user)
    if status not in {"pending", "approved", "rejected"}:
        raise ApiError(422, "validation_error", "status 須為 pending/approved/rejected。")
    rows = (
        await session.execute(
            select(tables.community_contribution)
            .where(tables.community_contribution.c.status == status)
            .order_by(tables.community_contribution.c.created_at)
        )
    ).all()
    return [_contribution_out(r) for r in rows]


@router.patch("/admin/community/contributions/{contribution_id}")
async def admin_review_contribution(
    contribution_id: UUID,
    body: ContributionReview,
    user: CurrentUser,
    session: SessionDep,
    adapters: AdaptersDep,
) -> dict[str, Any]:
    _require_content(user)
    row = (
        await session.execute(
            select(tables.community_contribution).where(
                tables.community_contribution.c.contribution_id == contribution_id
            )
        )
    ).first()
    if row is None:
        raise ApiError(404, "not_found", "貢獻不存在。")
    if row.status != "pending":
        raise ApiError(409, "already_reviewed", "此貢獻已審核完畢。")

    phrase_id: UUID | None = None
    if body.action == "approve":
        phrase_id = await _publish_community_phrase(session, adapters, row)
    await session.execute(
        update(tables.community_contribution)
        .where(tables.community_contribution.c.contribution_id == contribution_id)
        .values(
            status="approved" if body.action == "approve" else "rejected",
            reviewed_by=user["user_id"],
            review_note=body.note,
            reviewed_at=func.now(),
            phrase_id=phrase_id,
        )
    )
    await session.commit()
    return {
        "contribution_id": str(contribution_id),
        "status": "approved" if body.action == "approve" else "rejected",
        "phrase_id": str(phrase_id) if phrase_id is not None else None,
    }


async def _publish_community_phrase(session: AsyncSession, adapters: AdaptersDep, row: Any) -> UUID:
    """審核通過：建立 origin='community' 的句子，並以機器翻譯補齊六個目標語言
    variants（best-effort——單一語言失敗只略過該語言，不阻擋上架；缺少的譯文
    之後可由後台以人工校對補上，FR-23.AC-1 同流程）。"""
    from app.api.deps import get_redis_singleton
    from app.api.v1.phrases import TranslateRequest, _get_or_create_variant, _translate_one
    from app.api.v1.settings import TARGET_LANGS

    await session.execute(
        pg_insert(tables.phrase)
        .values(
            phrase_id=uuid4(),
            source_text=row.source_text,
            source_lang=row.source_lang,
            text_hash=row.text_hash,
            origin="community",
            topic=row.topic,
            active=True,
        )
        .on_conflict_do_nothing(index_elements=["text_hash", "origin"])
    )
    pid: UUID = (
        await session.execute(
            select(tables.phrase.c.phrase_id).where(
                tables.phrase.c.text_hash == row.text_hash,
                tables.phrase.c.origin == "community",
            )
        )
    ).scalar_one()

    redis = get_redis_singleton()
    for tgt in TARGET_LANGS:
        req = TranslateRequest(text=row.source_text, source_lang=row.source_lang, targets=[tgt])
        try:
            variant = await _translate_one(
                adapters, redis, req, row.source_lang, tgt, row.source_text
            )
            await _get_or_create_variant(
                session,
                pid,
                tgt,
                req.register_,
                variant["text"],
                variant["provider"],
                is_source=variant["is_source"],
                romanization=variant["romanization"],
                ipa=variant["ipa"],
            )
        except Exception:  # 單一語言翻譯失敗：略過，不阻擋上架
            continue
    return pid


@router.patch("/admin/phrasebook/{phrase_id}")
async def update_phrasebook_sentence(
    phrase_id: UUID,
    patch: PhrasebookPatch,
    user: CurrentUser,
    session: SessionDep,
) -> dict[str, Any]:
    _require_content(user)
    existing = (
        await session.execute(
            select(tables.phrase).where(
                tables.phrase.c.phrase_id == phrase_id, tables.phrase.c.origin == "official"
            )
        )
    ).first()
    if existing is None:
        raise ApiError(404, "not_found", "句子不存在。")

    values = {k: v for k, v in patch.model_dump(exclude_unset=True).items() if k != "variants"}
    if "source_text" in values:
        values["text_hash"] = text_hash(values["source_text"], existing.source_lang)
        clash = (
            await session.execute(
                select(tables.phrase.c.phrase_id).where(
                    tables.phrase.c.text_hash == values["text_hash"],
                    tables.phrase.c.origin == "official",
                    tables.phrase.c.phrase_id != phrase_id,
                )
            )
        ).first()
        if clash is not None:
            raise ApiError(409, "conflict", "修改後的句子與既有官方句重複。")
    if values:
        await session.execute(
            update(tables.phrase).where(tables.phrase.c.phrase_id == phrase_id).values(**values)
        )
    if patch.variants is not None:
        await _upsert_variants(session, phrase_id, patch.variants)
    await session.commit()
    return {"phrase_id": str(phrase_id)}


# ── 翻譯回報（FR-23.AC-2） ───────────────────────────────────────────────────


@router.get("/admin/reports")
async def list_reports(
    user: CurrentUser,
    session: SessionDep,
    status: str = "open",
) -> list[dict[str, Any]]:
    _require_content(user)
    if status not in {"open", "fixed", "rejected"}:
        raise ApiError(422, "validation_error", "status 須為 open/fixed/rejected。")
    rows = (
        (
            await session.execute(
                select(
                    tables.translation_report,
                    tables.phrase.c.phrase_id,
                    tables.phrase_variant.c.lang_code,
                    tables.phrase_variant.c.text,
                    tables.phrase_variant.c.romanization,
                    tables.phrase.c.source_text,
                )
                .join(
                    tables.phrase_variant,
                    tables.phrase_variant.c.variant_id == tables.translation_report.c.variant_id,
                )
                .join(tables.phrase, tables.phrase.c.phrase_id == tables.phrase_variant.c.phrase_id)
                .where(tables.translation_report.c.status == status)
                .order_by(tables.translation_report.c.created_at.desc())
            )
        )
        .mappings()
        .all()
    )
    return [
        {
            "report_id": str(r["report_id"]),
            "variant_id": str(r["variant_id"]),
            "phrase_id": str(r["phrase_id"]),
            "source_text": r["source_text"],
            "category": r["category"],
            "note": r["note"],
            "status": r["status"],
            "variant": {
                "lang": r["lang_code"],
                "text": r["text"],
                "romanization": r["romanization"],
            },
            "created_at": r["created_at"],
        }
        for r in rows
    ]


class ReportPatch(BaseModel):
    status: Literal["fixed", "rejected"]
    corrected_text: str | None = Field(default=None, min_length=1, max_length=500)
    corrected_romanization: str | None = Field(default=None, max_length=500)


@router.patch("/admin/reports/{report_id}")
async def resolve_report(
    report_id: UUID, patch: ReportPatch, user: CurrentUser, session: SessionDep
) -> dict[str, Any]:
    _require_content(user)
    report = (
        await session.execute(
            select(tables.translation_report).where(
                tables.translation_report.c.report_id == report_id
            )
        )
    ).first()
    if report is None:
        raise ApiError(404, "not_found", "回報不存在。")
    if report.status != "open":
        raise ApiError(409, "conflict", "回報已處理。")

    if patch.status == "fixed":
        if not patch.corrected_text:
            raise ApiError(422, "validation_error", "修正回報時 corrected_text 為必填。")
        variant = (
            await session.execute(
                select(tables.phrase_variant).where(
                    tables.phrase_variant.c.variant_id == report.variant_id
                )
            )
        ).first()
        if variant is None:
            raise ApiError(404, "not_found", "回報對應的 variant 不存在。")
        new_id = uuid4()
        # 先暫時 self-reference 融出唯一索引 slot，插入後再指向新 variant（同交易）
        await session.execute(
            update(tables.phrase_variant)
            .where(tables.phrase_variant.c.variant_id == variant.variant_id)
            .values(superseded_by=variant.variant_id)
        )
        await session.execute(
            pg_insert(tables.phrase_variant).values(
                variant_id=new_id,
                phrase_id=variant.phrase_id,
                lang_code=variant.lang_code,
                register=variant.register,
                text=patch.corrected_text,
                romanization=(
                    patch.corrected_romanization
                    if patch.corrected_romanization is not None
                    else variant.romanization
                ),
                is_source=False,
                provider="human",  # FR-23.AC-2
                reviewed=True,
            )
        )
        await session.execute(
            update(tables.phrase_variant)
            .where(tables.phrase_variant.c.variant_id == variant.variant_id)
            .values(superseded_by=new_id)
        )

    await session.execute(
        update(tables.translation_report)
        .where(tables.translation_report.c.report_id == report_id)
        .values(status=patch.status, resolved_by=user["user_id"])
    )
    await session.commit()
    return {"report_id": str(report_id), "status": patch.status}


# ── 用量與模型（FR-23.AC-3） ─────────────────────────────────────────────────


class DailyLimitsIn(BaseModel):
    translations: int | None = Field(default=None, ge=0)
    pronunciation_checks: int | None = Field(default=None, ge=0)
    tutor_questions: int | None = Field(default=None, ge=0)


class AdminSettingsModel(BaseModel):
    daily_limits: DailyLimitsIn | None = None
    implementations: dict[str, list[str]] | None = None


def _active_implementations(adapters: dict[str, Any]) -> dict[str, list[str]]:
    return {
        capability: [getattr(i, "name", str(i)) for i in r.impls]
        for capability, r in adapters.items()
    }


def _all_impl_names(adapters: dict[str, Any], capability: str) -> list[str]:
    router = adapters.get(capability)
    if router is None:
        return []
    names: list[str] = router.all_names()
    return names


@router.get("/admin/settings")
async def get_admin_settings(
    request: Request, user: CurrentUser, session: SessionDep, settings: SettingsDep
) -> dict[str, Any]:
    _require_system(user)
    overrides = await admin_settings.get_daily_limits(session)
    effective = {
        cap: (overrides[cap] if overrides is not None else getattr(settings, attr))
        for cap, attr in admin_settings.LIMIT_ATTRS.items()
    }
    return {
        "daily_limits": effective,
        "implementations": _active_implementations(request.app.state.adapters),
    }


@router.put("/admin/settings")
async def put_admin_settings(
    request: Request,
    body: AdminSettingsModel,
    user: CurrentUser,
    session: SessionDep,
    settings: SettingsDep,
) -> dict[str, Any]:
    _require_system(user)
    adapters: dict[str, Any] = request.app.state.adapters

    if body.implementations is not None:
        for capability, names in body.implementations.items():
            if capability not in adapters:
                raise ApiError(422, "validation_error", f"未知的能力：{capability}")
            known = _all_impl_names(adapters, capability)
            unknown = [n for n in names if n not in known]
            if unknown:
                raise ApiError(
                    422, "validation_error", f"{capability} 的未知實作：{', '.join(unknown)}"
                )
            if not any(n in known for n in names):
                raise ApiError(422, "validation_error", f"{capability} 至少須啟用一個實作")

    if body.daily_limits is not None:
        await admin_settings.put_daily_limits(session, body.daily_limits.model_dump())
    else:
        await admin_settings.clear_daily_limits(session)

    if body.implementations is not None:
        await admin_settings.put_implementations(session, body.implementations)
        admin_settings.apply_implementations(adapters, body.implementations)

    effective = await admin_settings.get_daily_limits(session)
    return {
        "daily_limits": (
            effective
            if effective is not None
            else {cap: getattr(settings, attr) for cap, attr in admin_settings.LIMIT_ATTRS.items()}
        ),
        "implementations": _active_implementations(adapters),
    }


@router.get("/admin/health")
async def admin_health(request: Request, user: CurrentUser) -> list[dict[str, Any]]:
    _require_system(user)
    adapters: dict[str, Any] = request.app.state.adapters
    results = await asyncio.gather(*(r.health() for r in adapters.values()))
    return [
        {
            "capability": h.capability,
            "implementation": h.implementation,
            "healthy": h.healthy,
            "p95_ms": h.p95_ms,
        }
        for per_capability in results
        for h in per_capability
    ]


# ── A/B 指標匯出（T1.18、FR-24.AC-5） ────────────────────────────────────────


@router.get("/admin/experiments/{exp_id}/export")
async def export_experiment(exp_id: str, user: CurrentUser, session: SessionDep) -> Any:
    # FR-23.AC-4：非管理員 403
    _require_content(user)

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
            "pron_progress",
            "first_activity",
            "last_activity",
        ]
    )

    # 發音進步幅度（docs/07 §3）：每句（variant）第一次與最後一次跟讀分數差的平均
    progress_by_user: dict[str, list[float]] = {}
    if assignments:
        attempt_rows = (
            await session.execute(
                select(
                    tables.pronunciation_attempt.c.user_id,
                    tables.pronunciation_attempt.c.variant_id,
                    tables.pronunciation_attempt.c.score,
                    tables.pronunciation_attempt.c.created_at,
                ).where(
                    tables.pronunciation_attempt.c.user_id.in_([a["user_id"] for a in assignments])
                )
            )
        ).all()
        first_last: dict[tuple[str, str], tuple[Any, float, Any, float]] = {}
        for uid, vid, score, created in attempt_rows:
            if score is None:
                continue
            key = (str(uid), str(vid))
            current = first_last.get(key)
            if current is None:
                first_last[key] = (created, score, created, score)
                continue
            if created < current[0]:
                current = (created, score, current[2], current[3])
            if created > current[2]:
                current = (current[0], current[1], created, score)
            first_last[key] = current
        for (uid, _vid), (_fc, first_score, _lc, last_score) in first_last.items():
            progress_by_user.setdefault(uid, []).append(last_score - first_score)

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

        diffs = progress_by_user.get(str(user_id))
        writer.writerow(
            [
                pseudonym,
                a["group_key"],
                cards_n,
                (delayed["total"] or 0) if delayed is not None else 0,
                int(delayed["correct"] or 0) if delayed is not None else 0,
                wrong,
                confused,
                round(sum(diffs) / len(diffs), 4) if diffs else "",
                (activity["first"] or "") if activity is not None else "",
                (activity["last"] or "") if activity is not None else "",
            ]
        )

    return StreamingResponse(
        iter([buf.getvalue()]),
        media_type="text/csv",
        headers={"Content-Disposition": f'attachment; filename="{exp_id}.csv"'},
    )
