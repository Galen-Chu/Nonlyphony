"""統一錯誤格式（openapi.yaml components.schemas.Error）。

所有錯誤回應皆為 ``{"code": str, "message": str, "details": object}``；
超過每日用量回傳 429 與 Retry-After（階段 1 T1.01 接上）。
"""

from __future__ import annotations

import logging
from typing import Any

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse

logger = logging.getLogger("nonlyphony.api.errors")


class ApiError(Exception):
    """帶有統一欄位的 API 錯誤。"""

    def __init__(
        self,
        status_code: int,
        code: str,
        message: str,
        details: Any | None = None,
        headers: dict[str, str] | None = None,
    ) -> None:
        super().__init__(message)
        self.status_code = status_code
        self.code = code
        self.message = message
        self.details = details
        self.headers = headers


def error_body(code: str, message: str, details: Any | None = None) -> dict[str, Any]:
    body: dict[str, Any] = {"code": code, "message": message}
    if details is not None:
        body["details"] = details
    return body


def install_error_handlers(app: FastAPI) -> None:
    @app.exception_handler(ApiError)
    async def _api_error(_: Request, exc: ApiError) -> JSONResponse:
        return JSONResponse(
            status_code=exc.status_code,
            content=error_body(exc.code, exc.message, exc.details),
            headers=exc.headers,
        )

    @app.exception_handler(RequestValidationError)
    async def _validation_error(_: Request, exc: RequestValidationError) -> JSONResponse:
        return JSONResponse(
            status_code=422,
            content=error_body(
                "validation_error",
                "請求內容不符合規格。",
                {"errors": [{"loc": e["loc"], "msg": e["msg"]} for e in exc.errors()]},
            ),
        )

    @app.exception_handler(Exception)
    async def _unhandled(_: Request, exc: Exception) -> JSONResponse:
        # 不外洩內部細節；記錄供除錯
        logger.exception("未處理的例外", exc_info=exc)
        return JSONResponse(
            status_code=500,
            content=error_body("internal_error", "伺服器內部錯誤。"),
        )
