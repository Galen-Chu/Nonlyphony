"""GET/PUT /v1/me/languages 與 PUT /v1/me/consent（T1.03 後端、FR-02／NFR-09）。"""

from __future__ import annotations

from typing import Literal

from fastapi import APIRouter, Response, status
from pydantic import BaseModel, Field
from sqlalchemy import delete, select

from app.api.deps import CurrentUser, SessionDep
from app.core.errors import ApiError
from app.db import tables

router = APIRouter(tags=["settings"])

TARGET_LANGS = ("en", "ja", "ko", "es", "fr", "de")


class LanguageSettings(BaseModel):
    native_lang: Literal["zh-Hant", "en"]
    targets: list[Literal["en", "ja", "ko", "es", "fr", "de"]] = Field(min_length=1, max_length=6)
    show_ipa: bool = False


class ConsentRequest(BaseModel):
    research: bool


@router.get("/me/languages", response_model=LanguageSettings)
async def get_languages(user: CurrentUser, session: SessionDep) -> LanguageSettings:
    rows = (
        (
            await session.execute(
                select(tables.user_language)
                .where(
                    tables.user_language.c.user_id == user["user_id"],
                    tables.user_language.c.active.is_(True),
                )
                .order_by(tables.user_language.c.position)
            )
        )
        .mappings()
        .all()
    )
    if not rows:
        raise ApiError(404, "languages_not_set", "尚未設定目標語言。")
    return LanguageSettings(
        native_lang=user["native_lang"],
        targets=[r["lang_code"] for r in rows],
        show_ipa=False,  # 訪客的顯示設定只在裝置（docs/03）；登入者同步於 T2.02
    )


@router.put("/me/languages", response_model=LanguageSettings)
async def put_languages(
    body: LanguageSettings, user: CurrentUser, session: SessionDep
) -> LanguageSettings:
    if len(set(body.targets)) != len(body.targets):
        raise ApiError(422, "duplicate_targets", "目標語言不得重複。")
    await session.execute(
        delete(tables.user_language).where(tables.user_language.c.user_id == user["user_id"])
    )
    for position, code in enumerate(body.targets):
        await session.execute(
            tables.user_language.insert().values(
                user_id=user["user_id"], lang_code=code, position=position
            )
        )
    await session.execute(
        tables.app_user.update()
        .where(tables.app_user.c.user_id == user["user_id"])
        .values(native_lang=body.native_lang)
    )
    await session.commit()
    return body


@router.put("/me/consent", status_code=status.HTTP_204_NO_CONTENT)
async def put_consent(body: ConsentRequest, user: CurrentUser, session: SessionDep) -> Response:
    # 錄音一律評分後刪除（NFR-09）——不提供保存選項，故僅儲存研究參與同意。
    await session.execute(
        tables.app_user.update()
        .where(tables.app_user.c.user_id == user["user_id"])
        .values(research_consent=body.research)
    )
    await session.commit()
    return Response(status_code=204)
