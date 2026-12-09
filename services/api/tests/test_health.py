"""T0.02：健康檢查端點。"""

from __future__ import annotations

from fastapi.testclient import TestClient

from app.main import app


def test_healthz_ok() -> None:
    with TestClient(app) as client:
        resp = client.get("/healthz")
    assert resp.status_code == 200
    body = resp.json()
    assert body["status"] == "ok"
    assert body["version"]


def test_readyz_reports_shape() -> None:
    """就緒探針回傳結構正確；無相依服務時應為 503 而非 500。"""
    with TestClient(app, raise_server_exceptions=False) as client:
        resp = client.get("/readyz")
    assert resp.status_code in (200, 503)
    body = resp.json()
    assert body["code"] == "ready" if resp.status_code == 200 else body["code"] == "not_ready"
    assert set(body.get("details", body).get("checks", {})) <= {"postgres", "redis"}
