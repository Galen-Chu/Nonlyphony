"""T3.04：社群句庫貢獻（ADR-014 CC0）——提交、防重、每日上限與審核生命週期。"""

from __future__ import annotations

import uuid
from typing import Any

import pytest
from sqlalchemy import create_engine, text

pytestmark = pytest.mark.db

from tests.conftest import DB_URL  # noqa: E402
from tests.test_v1_admin import _headers_for_role  # noqa: E402


@pytest.fixture()
def content_admin() -> dict[str, str]:
    return _headers_for_role("content_admin")


@pytest.fixture()
def prefix() -> str:
    """每個測試用獨一前綴，離開時清理自己造的貢獻與句子。"""
    return f"T304-{uuid.uuid4().hex[:8]}"


@pytest.fixture(autouse=True)
def _cleanup(prefix: str) -> Any:
    yield
    engine = create_engine(DB_URL)
    try:
        with engine.begin() as conn:
            conn.execute(
                text("DELETE FROM community_contribution WHERE source_text LIKE :p"),
                {"p": f"{prefix}%"},
            )
            conn.execute(
                text("DELETE FROM phrase WHERE source_text LIKE :p"),
                {"p": f"{prefix}%"},
            )
    finally:
        engine.dispose()


def _submit(tc: Any, headers: dict[str, str], prefix: str, i: int = 0, **over: Any) -> Any:
    body: dict[str, Any] = {
        "source_text": f"{prefix} 想學的第 {i} 句",
        "topic": "daily",
        "cc0": True,
    }
    body.update(over)
    return tc.post("/v1/community/contributions", json=body, headers=headers)


class TestSubmit:
    def test_ac_建立待審貢獻並記錄_cc0(
        self, client: Any, auth_headers: dict[str, str], prefix: str
    ) -> None:
        tc, _ = client
        resp = _submit(tc, auth_headers, prefix)
        assert resp.status_code == 201, resp.text
        body = resp.json()
        assert body["status"] == "pending"
        assert uuid.UUID(body["contribution_id"])

        # cc0 缺漏 → 422（必須明確同意）
        resp = _submit(tc, auth_headers, prefix, i=1, cc0=False)
        assert resp.status_code == 422

    def test_ac_同句重複貢獻_409(
        self, client: Any, auth_headers: dict[str, str], prefix: str
    ) -> None:
        tc, _ = client
        assert _submit(tc, auth_headers, prefix, i=0).status_code == 201
        resp = _submit(tc, auth_headers, prefix, i=0)
        assert resp.status_code == 409
        assert resp.json()["error"]["code"] == "duplicate_contribution"

    def test_ac_每日上限_429(self, client: Any, auth_headers: dict[str, str], prefix: str) -> None:
        tc, _ = client
        for i in range(20):
            assert _submit(tc, auth_headers, prefix, i=i).status_code == 201
        resp = _submit(tc, auth_headers, prefix, i=20)
        assert resp.status_code == 429
        assert resp.json()["error"]["code"] == "daily_limit"


class TestReview:
    def test_ac_審核通過_上架社群句並產生六語_variants(
        self, client: Any, auth_headers: dict[str, str], content_admin: dict[str, str], prefix: str
    ) -> None:
        tc, _ = client
        cid = _submit(tc, auth_headers, prefix).json()["contribution_id"]

        listed = tc.get("/v1/admin/community/contributions", headers=content_admin).json()
        assert [c["contribution_id"] for c in listed] == [cid]

        resp = tc.patch(
            f"/v1/admin/community/contributions/{cid}",
            json={"action": "approve"},
            headers=content_admin,
        )
        assert resp.status_code == 200, resp.text
        body = resp.json()
        assert body["status"] == "approved"
        phrase_id = body["phrase_id"]
        assert phrase_id is not None

        # 句庫可見（origin=community、帶六語機器譯文）
        entries = tc.get(
            "/v1/phrasebook", params={"langs": "ja,en"}, headers=auth_headers
        ).json()
        mine = [e for e in entries if e["phrase_id"] == phrase_id]
        assert len(mine) == 1
        assert mine[0]["origin"] == "community"
        assert {v["lang"] for v in mine[0]["variants"]} == {"ja", "en"}

        # 重複審核 → 409
        resp = tc.patch(
            f"/v1/admin/community/contributions/{cid}",
            json={"action": "reject"},
            headers=content_admin,
        )
        assert resp.status_code == 409

    def test_ac_駁回_不建立句子(
        self, client: Any, auth_headers: dict[str, str], content_admin: dict[str, str], prefix: str
    ) -> None:
        tc, _ = client
        cid = _submit(tc, auth_headers, prefix).json()["contribution_id"]
        resp = tc.patch(
            f"/v1/admin/community/contributions/{cid}",
            json={"action": "reject", "note": "不適合"},
            headers=content_admin,
        )
        assert resp.status_code == 200
        assert resp.json()["status"] == "rejected"
        assert resp.json()["phrase_id"] is None

        rejected = tc.get(
            "/v1/admin/community/contributions",
            params={"status": "rejected"},
            headers=content_admin,
        ).json()
        row = [c for c in rejected if c["contribution_id"] == cid][0]
        assert row["review_note"] == "不適合"

    def test_ac_非管理員_403(
        self, client: Any, auth_headers: dict[str, str], prefix: str
    ) -> None:
        tc, _ = client
        assert (
            tc.get("/v1/admin/community/contributions", headers=auth_headers).status_code == 403
        )
        cid = _submit(tc, auth_headers, prefix).json()["contribution_id"]
        resp = tc.patch(
            f"/v1/admin/community/contributions/{cid}",
            json={"action": "approve"},
            headers=auth_headers,
        )
        assert resp.status_code == 403
