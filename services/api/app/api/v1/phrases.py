"""翻譯（SSE）、對比解說與回報（T1.04 FR-04；T1.07 FR-09；FR-08）。"""

from __future__ import annotations

import asyncio
import hashlib
import json
import unicodedata
from typing import Annotated, Any, Literal
from uuid import UUID, uuid4

from fastapi import APIRouter, Depends
from fastapi.responses import JSONResponse, StreamingResponse
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert as pg_insert

from app.adapters.router import AllImplementationsFailedError
from app.api.deps import (
    AdaptersDep,
    CurrentUser,
    SessionDep,
    daily_limit_dependency,
)
from app.core.errors import ApiError
from app.db import tables
from app.services import confusion as confusion_svc
from app.services import romanize as romanize_svc

router = APIRouter(tags=["phrases"])

TranslateLimit = Annotated[
    None, Depends(daily_limit_dependency("translations", "daily_limit_translations"))
]


class TranslateRequest(BaseModel):
    model_config = ConfigDict(populate_by_name=True)

    text: str = Field(min_length=1, max_length=200)
    source_lang: str | None = None
    targets: list[Literal["en", "ja", "ko", "es", "fr", "de"]] = Field(min_length=1, max_length=6)
    register_: Literal["neutral", "formal", "casual"] = Field(default="neutral", alias="register")


def normalize(s: str) -> str:
    """docs/03 快取鍵 normalize：NFC、去首尾空白、連續空白合一。"""
    return " ".join(unicodedata.normalize("NFC", s).strip().split())


def text_hash(source_text: str, source_lang: str) -> str:
    return hashlib.sha256(f"{normalize(source_text)}{source_lang}".encode()).hexdigest()


def _sse(event: str, data: dict[str, Any]) -> str:
    return f"event: {event}\ndata: {json.dumps(data, ensure_ascii=False)}\n\n"


async def _get_or_create_phrase(
    session: Any, text: str, source_lang: str, confidence: float | None
) -> UUID:
    thash = text_hash(text, source_lang)
    stmt = (
        pg_insert(tables.phrase)
        .values(
            phrase_id=uuid4(),
            source_text=text,
            source_lang=source_lang,
            lang_confidence=confidence,
            text_hash=thash,
            origin="user",
        )
        .on_conflict_do_nothing(index_elements=["text_hash", "origin"])
    )
    await session.execute(stmt)
    await session.commit()
    row = (
        await session.execute(
            select(tables.phrase.c.phrase_id).where(
                tables.phrase.c.text_hash == thash, tables.phrase.c.origin == "user"
            )
        )
    ).scalar_one()
    found: UUID = row
    return found


async def _get_or_create_variant(
    session: Any,
    phrase_id: UUID,
    lang: str,
    register: str,
    text: str,
    provider: str,
    *,
    is_source: bool,
    romanization: str | None,
    ipa: str | None,
) -> UUID:
    row = (
        await session.execute(
            select(tables.phrase_variant.c.variant_id).where(
                tables.phrase_variant.c.phrase_id == phrase_id,
                tables.phrase_variant.c.lang_code == lang,
                tables.phrase_variant.c.register == register,
                tables.phrase_variant.c.superseded_by.is_(None),
            )
        )
    ).scalar_one_or_none()
    if row is not None:
        found: UUID = row
        return found
    variant_id = uuid4()
    await session.execute(
        pg_insert(tables.phrase_variant)
        .values(
            variant_id=variant_id,
            phrase_id=phrase_id,
            lang_code=lang,
            register=register,
            text=text,
            romanization=romanization,
            ipa=ipa,
            is_source=is_source,
            provider=provider,
        )
        .on_conflict_do_nothing()
    )
    await session.commit()
    created: UUID = variant_id
    return created


async def _translate_one(
    adapters: AdaptersDep, redis: Any, req: TranslateRequest, src: str, tgt: str, text: str
) -> dict[str, Any]:
    """單一目標語言：快取 → 模型 →拼音 → variant 持久化。"""
    digest = hashlib.sha256(normalize(text).encode()).hexdigest()
    cache_key = f"tr:{digest}:{src}:{tgt}:{req.register_}:v1"
    cached = await redis.get(cache_key)
    if cached is not None:
        variant: dict[str, Any] = dict(json.loads(cached))
        variant["cached"] = True
        return variant

    if src == tgt:
        translated = text
        provider = "source"
    else:
        tr_router = adapters["translate"]

        async def call_translate(impl: Any) -> str:
            result: str = await impl.translate(text, src, tgt, req.register_)
            return result

        def supports_pair(impl: Any) -> bool:
            return bool(impl.supports(src, tgt))

        translated, provider = await tr_router.execute(call_translate, capable=supports_pair)
    roma = romanize_svc.romanize(translated, tgt)
    ipa = romanize_svc.ipa_for(translated, tgt) if tgt in {"en", "es", "fr", "de"} else None
    variant = {
        "lang": tgt,
        "text": translated,
        "romanization": roma,
        "ipa": ipa,
        "register": req.register_,
        "is_source": src == tgt,
        "reviewed": False,
        "provider": provider,
    }
    await redis.set(cache_key, json.dumps(variant, ensure_ascii=False), ex=60 * 60 * 24 * 30)
    variant["cached"] = False
    return variant


@router.post("/phrases/translate")
async def translate(
    req: TranslateRequest,
    user: CurrentUser,
    _: TranslateLimit,
    session: SessionDep,
    adapters: AdaptersDep,
) -> StreamingResponse:
    redis = _redis_from(adapters)
    text = req.text

    # 語言偵測（FR-04.AC-3：信心 <0.8 或 <4 字元時 needs_confirmation）
    if req.source_lang:
        src, confidence, needs_confirmation = req.source_lang, 1.0, False
    else:
        detected, _lid_impl = await adapters["lid"].execute(lambda impl: impl.detect(text))
        src, confidence = detected
        needs_confirmation = confidence < 0.8 or len(text) < 4

    async def stream() -> Any:
        detected = {"lang": src, "confidence": confidence, "needs_confirmation": needs_confirmation}
        yield _sse("detected", detected)
        phrase_id = await _get_or_create_phrase(session, text, src, confidence)

        # 並行只做「快取／模型」呼叫；DB 寫入在完成迴圈中序列執行
        # （AsyncSession 不可並行共用）
        async def run_target(tgt: str) -> tuple[str, dict[str, Any] | None, dict[str, Any] | None]:
            try:
                variant = await _translate_one(adapters, redis, req, src, tgt, text)
            except AllImplementationsFailedError as exc:
                reason = "timeout" if "timeout" in str(exc) else "provider_failed"
                return tgt, None, {"lang": tgt, "code": reason, "retryable": True}
            return tgt, variant, None

        results = [asyncio.create_task(run_target(t)) for t in req.targets]
        for fut in asyncio.as_completed(results):
            _tgt, variant, error = await fut
            if error is not None or variant is None:
                yield _sse("variant_error", error or {"lang": _tgt, "code": "unknown"})
                continue
            variant["phrase_id"] = str(phrase_id)
            variant["variant_id"] = str(
                await _get_or_create_variant(
                    session,
                    phrase_id,
                    variant["lang"],
                    req.register_,
                    variant["text"],
                    variant["provider"],
                    is_source=variant["is_source"],
                    romanization=variant["romanization"],
                    ipa=variant["ipa"],
                )
            )
            yield _sse("variant", variant)
        yield _sse("done", {"phrase_id": str(phrase_id)})

    return StreamingResponse(
        stream(), media_type="text/event-stream", headers={"Cache-Control": "no-cache"}
    )


def _redis_from(adapters: AdaptersDep) -> Any:
    # redis 經可覆寫的單例取得（測試以 fakeredis 注入）。
    from app.api.deps import get_redis_singleton

    return get_redis_singleton()


# ── 對比解說（T1.07、FR-09） ─────────────────────────────────────────────────

CONTRAST_SCHEMA: dict[str, Any] = {
    "type": "object",
    "required": ["explain_lang", "langs", "sections"],
    "properties": {
        "explain_lang": {"type": "string", "enum": ["zh-Hant", "en"]},
        "langs": {"type": "array", "items": {"type": "string"}},
        "summary": {"type": "string"},
        "sections": {
            "type": "array",
            "minItems": 2,
            "items": {
                "type": "object",
                "required": ["type", "title", "body"],
                "properties": {
                    "type": {
                        "type": "string",
                        "enum": ["word_order", "key_words", "politeness", "grammar", "culture"],
                    },
                    "title": {"type": "string"},
                    "body": {"type": "string"},
                },
            },
        },
        # FR-10（T2.07）：詞對齊群組——每組為各語言中同義詞的 code point 索引
        "alignment": {
            "type": "array",
            "items": {
                "type": "object",
                "required": ["gloss", "spans"],
                "properties": {
                    "gloss": {"type": "string"},
                    "spans": {
                        "type": "array",
                        "items": {
                            "type": "object",
                            "required": ["lang", "start", "end"],
                            "properties": {
                                "lang": {"type": "string"},
                                "start": {"type": "integer", "minimum": 0},
                                "end": {"type": "integer", "minimum": 0},
                            },
                        },
                    },
                },
            },
        },
        "machine_generated": {"const": True},
    },
}


@router.get("/phrases/{phrase_id}/contrast")
async def contrast(
    phrase_id: str,
    langs: str,
    user: CurrentUser,
    session: SessionDep,
    adapters: AdaptersDep,
) -> dict[str, Any]:
    from jsonschema import ValidationError, validate

    target_langs = [lang.strip() for lang in langs.split(",") if lang.strip()]
    if not target_langs:
        raise ApiError(422, "validation_error", "langs 不可為空。")
    phrase_row = (
        await session.execute(select(tables.phrase).where(tables.phrase.c.phrase_id == phrase_id))
    ).first()
    if phrase_row is None:
        raise ApiError(404, "not_found", "phrase 不存在。")

    explain_lang = user["native_lang"]
    sorted_langs = sorted(target_langs)

    # 快取：contrast_note（UNIQUE phrase_id, explain_lang, langs）
    row = (
        await session.execute(
            select(tables.contrast_note).where(
                tables.contrast_note.c.phrase_id == phrase_id,
                tables.contrast_note.c.explain_lang == explain_lang,
                tables.contrast_note.c.langs == sorted_langs,
            )
        )
    ).first()
    if row is not None:
        content = row.content
        return dict(content) if not isinstance(content, dict) else content

    # 組提示詞（docs/05 §4 範本）
    variants = (
        await session.execute(
            select(tables.phrase_variant).where(
                tables.phrase_variant.c.phrase_id == phrase_id,
                tables.phrase_variant.c.lang_code.in_(target_langs),
                tables.phrase_variant.c.superseded_by.is_(None),
            )
        )
    ).mappings()
    variant_lines = "\n".join(f"- {v['lang_code']}: {v['text']}" for v in variants)
    system = (
        "You are a precise multilingual linguistics tutor. Output ONLY JSON that matches "
        "the provided JSON Schema. Write every explanation in the learner's native language. "
        "Do not translate the example sentences themselves. Be factual; if unsure about a "
        "nuance, omit it rather than guess."
    )
    user_prompt = (
        f"Source sentence ({phrase_row.source_lang}): {phrase_row.source_text}\n"
        f"Translations:\n{variant_lines}\n"
        f"Learner's native language: {explain_lang}\n"
        "Task:\n1. summary: one sentence on the most useful difference to notice.\n"
        "2. sections: word_order and key_words are required; add politeness if formality "
        "differs; grammar/culture only if clearly useful.\n"
        "3. alignment: group words with the same meaning across languages; each group has "
        "a short gloss in the learner's native language and, per language, the character "
        "indexes (start inclusive, end exclusive, counting Unicode code points) of the "
        "matching word in that language's translation above. Cover only content words.\n"
        f"JSON Schema:\n{json.dumps(CONTRAST_SCHEMA, ensure_ascii=False)}"
    )

    llm_router = adapters["llm"]
    last_error: Exception | None = None
    result: dict[str, Any] | None = None
    for _attempt in range(2):  # FR-09.AC-4：不合格重試一次
        try:
            raw, _provider = await llm_router.execute(
                lambda impl: impl.complete_json(system, user_prompt, CONTRAST_SCHEMA)
            )
            validate(instance=raw, schema=CONTRAST_SCHEMA)
            result = raw
            break
        except (ValidationError, AllImplementationsFailedError, ValueError) as exc:
            last_error = exc
            result = None
    if result is None:
        raise ApiError(503, "contrast_unavailable", "解說暫時無法產生。") from last_error

    content = {**result, "machine_generated": True}
    await session.execute(
        pg_insert(tables.contrast_note)
        .values(
            note_id=uuid4(),
            phrase_id=phrase_id,
            explain_lang=explain_lang,
            langs=sorted_langs,
            content=content,
            provider="llm",
        )
        .on_conflict_do_nothing()
    )
    await session.commit()
    return content


# ── 官方主題句庫（T2.09、FR-20） ──────────────────────────────────────────────


@router.get("/phrasebook")
async def phrasebook(
    user: CurrentUser,
    session: SessionDep,
    langs: str,
    topic: str | None = None,
) -> list[dict[str, Any]]:
    """FR-20：句庫（官方 origin=official＋社群 origin=community，T3.04）——句子以
    使用者母語呈現（AC-1），variants 帶 reviewed 供 App 標示「已校對」（AC-2，
    官方句）；社群句標示「社群貢獻」（未經人工校對）。"""
    lang_list = [s.strip() for s in langs.split(",") if s.strip()]
    if not lang_list:
        raise ApiError(422, "validation_error", "langs 不可為空。")
    if topic is not None and topic not in {"travel", "work", "daily"}:
        raise ApiError(422, "validation_error", "topic 須為 travel/work/daily。")

    stmt = select(tables.phrase).where(
        tables.phrase.c.origin.in_(["official", "community"]),
        tables.phrase.c.source_lang == user["native_lang"],
        tables.phrase.c.active.is_(True),  # FR-23.AC-1：後台停用的句子不顯示
    )
    if topic is not None:
        stmt = stmt.where(tables.phrase.c.topic == topic)
    rows = (await session.execute(stmt.order_by(tables.phrase.c.source_text))).mappings().all()

    variants_by_phrase: dict[Any, list[dict[str, Any]]] = {}
    if rows:
        vrows = (
            (
                await session.execute(
                    select(tables.phrase_variant)
                    .where(
                        tables.phrase_variant.c.phrase_id.in_([r["phrase_id"] for r in rows]),
                        tables.phrase_variant.c.lang_code.in_(lang_list),
                        tables.phrase_variant.c.superseded_by.is_(None),
                    )
                    .order_by(tables.phrase_variant.c.lang_code)
                )
            )
            .mappings()
            .all()
        )
        for v in vrows:
            variants_by_phrase.setdefault(v["phrase_id"], []).append(
                {
                    "variant_id": str(v["variant_id"]),
                    "phrase_id": str(v["phrase_id"]),
                    "lang": v["lang_code"],
                    "text": v["text"],
                    "romanization": v["romanization"],
                    "ipa": v["ipa"],
                    "register": v["register"],
                    "is_source": v["is_source"],
                    "reviewed": v["reviewed"],  # FR-20.AC-2
                    "cached": False,
                    "provider": v["provider"],
                }
            )
    return [
        {
            "phrase_id": str(r["phrase_id"]),
            "source_text": r["source_text"],
            "topic": r["topic"],
            "origin": r["origin"],  # official＝已校對；community＝社群貢獻（T3.04）
            "variants": variants_by_phrase.get(r["phrase_id"], []),
        }
        for r in rows
    ]


# ── 混淆點標記（T2.08、FR-11） ────────────────────────────────────────────────


@router.get("/phrases/{phrase_id}/confusions")
async def confusions(
    phrase_id: str,
    langs: str,
    user: CurrentUser,
    session: SessionDep,
) -> list[dict[str, Any]]:
    """FR-11.AC-1：翻譯結果命中啟用中的 ConfusionRule；AC-2 停用即不標記。"""
    try:
        phrase_uuid = UUID(phrase_id)
    except ValueError as exc:
        raise ApiError(422, "validation_error", "phrase_id 格式錯誤。") from exc

    phrase_row = (
        await session.execute(
            select(tables.phrase.c.phrase_id).where(tables.phrase.c.phrase_id == phrase_uuid)
        )
    ).first()
    if phrase_row is None:
        raise ApiError(404, "not_found", "phrase 不存在。")

    lang_list = [s.strip() for s in langs.split(",") if s.strip()]
    if not lang_list:
        raise ApiError(422, "validation_error", "langs 不可為空。")

    # 使用者母語＋目標語言＝觸發前提的 lang_b 集合（docs/05 §3）
    target_rows = (
        await session.execute(
            select(tables.user_language.c.lang_code).where(
                tables.user_language.c.user_id == user["user_id"],
                tables.user_language.c.active.is_(True),
            )
        )
    ).scalars()
    user_langs = {user["native_lang"], *target_rows}

    rule_rows = (
        (
            await session.execute(
                select(tables.confusion_rule).where(tables.confusion_rule.c.enabled.is_(True))
            )
        )
        .mappings()
        .all()
    )
    rules = [
        {
            "rule_id": r["rule_id"],
            "type": r["type"],
            "lang_a": r["lang_a"],
            "lang_b": r["lang_b"],
            "pattern": r["pattern"],
            "explanation": r["explanation"],
            "enabled": r["enabled"],
        }
        for r in rule_rows
    ]

    variants = (
        (
            await session.execute(
                select(tables.phrase_variant).where(
                    tables.phrase_variant.c.phrase_id == phrase_uuid,
                    tables.phrase_variant.c.lang_code.in_(lang_list),
                    tables.phrase_variant.c.superseded_by.is_(None),
                )
            )
        )
        .mappings()
        .all()
    )

    explain_lang = user["native_lang"]
    hits: list[dict[str, Any]] = []
    for v in variants:
        for hit in confusion_svc.match(
            rules, v["lang_code"], v["text"] or "", user_langs, explain_lang=explain_lang
        ):
            hits.append(
                {
                    "rule_id": hit.rule_id,
                    "type": hit.rule_type,
                    "lang": v["lang_code"],
                    "start": hit.start,
                    "end": hit.end,
                    "explanation": hit.explanation,
                }
            )
    return hits


# ── 回報翻譯錯誤（FR-08） ─────────────────────────────────────────────────────


class ReportRequest(BaseModel):
    category: Literal["wrong_meaning", "unnatural", "wrong_romanization", "offensive", "other"]
    note: str | None = Field(default=None, max_length=500)


@router.post("/variants/{variant_id}/reports", status_code=201)
async def report_variant(
    variant_id: UUID,
    req: ReportRequest,
    user: CurrentUser,
    session: SessionDep,
) -> Any:
    variant_row = (
        await session.execute(
            select(tables.phrase_variant.c.variant_id).where(
                tables.phrase_variant.c.variant_id == variant_id
            )
        )
    ).first()
    if variant_row is None:
        raise ApiError(404, "not_found", "譯文不存在。")

    # UNIQUE (variant_id, user_id)：同一人同一譯文不重複建立（FR-08.AC-2）
    stmt = (
        pg_insert(tables.translation_report)
        .values(
            report_id=uuid4(),
            variant_id=variant_id,
            user_id=user["user_id"],
            category=req.category,
            note=req.note,
        )
        .on_conflict_do_nothing(index_elements=["variant_id", "user_id"])
        .returning(tables.translation_report.c.report_id)
    )
    row = (await session.execute(stmt)).first()
    await session.commit()
    if row is None:
        return JSONResponse({"status": "already_reported"}, status_code=200)
    return {"report_id": str(row[0])}
