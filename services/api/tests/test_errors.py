"""T0.02：統一錯誤格式（openapi Error schema）。"""

from __future__ import annotations

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.core.errors import ApiError, install_error_handlers


def make_app() -> FastAPI:
    app = FastAPI()
    install_error_handlers(app)

    @app.get("/boom")
    async def boom() -> None:
        raise ApiError(
            429, "daily_limit_exceeded", "已達今日用量上限。", {"reset_at": "2026-01-01T00:00:00Z"}
        )

    @app.get("/echo")
    async def echo(q: int) -> dict[str, int]:
        return {"q": q}

    return app


def test_api_error_shape() -> None:
    with TestClient(make_app(), raise_server_exceptions=False) as client:
        resp = client.get("/boom")
    assert resp.status_code == 429
    body = resp.json()
    assert body["code"] == "daily_limit_exceeded"
    assert body["message"]
    assert body["details"]["reset_at"]


def test_validation_error_shape() -> None:
    with TestClient(make_app(), raise_server_exceptions=False) as client:
        resp = client.get("/echo", params={"q": "not-a-number"})
    assert resp.status_code == 422
    body = resp.json()
    assert body["code"] == "validation_error"
    assert body["message"]
    assert body["details"]["errors"]
