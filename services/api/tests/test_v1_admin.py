"""T2.12：管理後台 API（FR-23 AC-1～4）。"""

from __future__ import annotations

import json
import uuid
from typing import Any, ClassVar

import pytest
from sqlalchemy import create_engine, text

pytestmark = pytest.mark.db

from tests.conftest import DB_URL  # noqa: E402


def _headers_for_role(role: str) -> dict[str, str]:
    """直接在 DB 建立指定角色的使用者並簽發 JWT。"""
    from app.core.jwt import create_token

    uid = uuid.uuid4()
    engine = create_engine(DB_URL)
    try:
        with engine.begin() as conn:
            conn.execute(
                text(
                    "INSERT INTO app_user (user_id, native_lang, role) VALUES (:u, 'zh-Hant', :r)"
                ),
                {"u": str(uid), "r": role},
            )
    finally:
        engine.dispose()
    token = create_token(
        uid, secret="test-secret", algorithm="HS256", expires_in=3600, is_guest=False
    )
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture()
def content_admin() -> dict[str, str]:
    return _headers_for_role("content_admin")


@pytest.fixture()
def system_admin() -> dict[str, str]:
    return _headers_for_role("system_admin")


def _sse_events(resp: Any) -> list[tuple[str, dict[str, Any]]]:
    events: list[tuple[str, dict[str, Any]]] = []
    for line in resp.text.splitlines():
        if line.startswith("data:"):
            payload = json.loads(line[len("data:") :].strip())
            events.append((payload.get("event", ""), payload))
    return events


def _delete_rows(table: str, col: str, value: str) -> None:
    """清理測試資料（persistent DB：離開前刪除自己造的列）。"""
    engine = create_engine(DB_URL)
    try:
        with engine.begin() as conn:
            conn.execute(text(f"DELETE FROM {table} WHERE {col} = :v"), {"v": value})
    finally:
        engine.dispose()


# ── AC-4：非管理員一律 403 ────────────────────────────────────────────────────


class TestNonAdminForbidden:
    ENDPOINTS: ClassVar[list[tuple[str, str, Any]]] = [
        ("GET", "/v1/admin/confusion-rules", None),
        (
            "POST",
            "/v1/admin/confusion-rules",
            {
                "rule_id": "x-type",
                "type": "spelling",
                "lang_a": "es",
                "pattern": {},
                "explanation": {"zh-Hant": "x", "en": "x"},
            },
        ),
        ("PATCH", "/v1/admin/confusion-rules/no-such", {"enabled": False}),
        ("GET", "/v1/admin/phrasebook", None),
        (
            "POST",
            "/v1/admin/phrasebook",
            {"source_text": "x", "source_lang": "zh-Hant", "topic": "daily"},
        ),
        ("PATCH", "/v1/admin/phrasebook/00000000-0000-0000-0000-000000000000", {"active": False}),
        ("GET", "/v1/admin/reports", None),
        ("PATCH", "/v1/admin/reports/00000000-0000-0000-0000-000000000000", {"status": "rejected"}),
        ("GET", "/v1/admin/settings", None),
        ("PUT", "/v1/admin/settings", {}),
        ("GET", "/v1/admin/health", None),
    ]

    def _call(self, tc: Any, method: str, url: str, body: Any, headers: dict[str, str]) -> Any:
        if method == "GET":
            return tc.get(url, headers=headers)
        return getattr(tc, method.lower())(url, json=body, headers=headers)

    def test_guest_gets_403_everywhere(self, client, auth_headers) -> None:
        tc, _ = client
        for method, url, body in self.ENDPOINTS:
            resp = self._call(tc, method, url, body, auth_headers)
            assert resp.status_code == 403, f"{method} {url} → {resp.status_code}"

    def test_content_admin_cannot_touch_system_endpoints(self, client, content_admin) -> None:
        tc, _ = client
        for method, url, body in [
            ("GET", "/v1/admin/settings", None),
            ("PUT", "/v1/admin/settings", {"daily_limits": {"translations": 5}}),
            ("GET", "/v1/admin/health", None),
        ]:
            resp = self._call(tc, method, url, body, content_admin)
            assert resp.status_code == 403, f"{method} {url} → {resp.status_code}"


# ── 管理碼登入 ────────────────────────────────────────────────────────────────


class TestAdminCodeAuth:
    def _client_with_code(self, code: str | None) -> Any:
        from fakeredis.aioredis import FakeRedis
        from fastapi.testclient import TestClient

        from app.core.settings import Settings
        from app.main import create_isolated_app

        settings = Settings(
            database_url=DB_URL.replace("+psycopg", "+asyncpg"),  # type: ignore[arg-type]
            inference_profile="mock",
            admin_code=code,
            _env_file=None,  # type: ignore[call-arg]
        )
        app = create_isolated_app(settings)
        app.state.redis = FakeRedis()
        return TestClient(app)

    def test_no_admin_code_configured_503(self, client) -> None:
        tc, _ = client
        resp = tc.post("/v1/admin/auth/token", json={"admin_code": "whatever-code"})
        assert resp.status_code == 503

    def test_wrong_code_403_then_lockout_429(self, migrated_db) -> None:
        with self._client_with_code("correct-horse-code") as tc:
            for _ in range(5):
                resp = tc.post("/v1/admin/auth/token", json={"admin_code": "wrong-code-xxx"})
                assert resp.status_code == 403
            resp = tc.post("/v1/admin/auth/token", json={"admin_code": "correct-horse-code"})
            assert resp.status_code == 429

    def test_correct_code_yields_system_admin_token(self, migrated_db) -> None:
        with self._client_with_code("correct-horse-code") as tc:
            resp = tc.post("/v1/admin/auth/token", json={"admin_code": "correct-horse-code"})
            assert resp.status_code == 200, resp.text
            body = resp.json()
            assert body["is_guest"] is False
            # 拿到的 Token 可直接操作系統管理端點
            headers = {"Authorization": f"Bearer {body['access_token']}"}
            info = tc.get("/v1/admin/settings", headers=headers)
            assert info.status_code == 200
            # 重複登入：同一個 admin@local 帳號（不會重複建立）
            again = tc.post("/v1/admin/auth/token", json={"admin_code": "correct-horse-code"})
            assert again.status_code == 200
            assert again.json()["user_id"] == body["user_id"]


# ── AC-1：混淆規則與官方句庫 ─────────────────────────────────────────────────


class TestConfusionRules:
    def test_list_contains_seeded_rules(self, client, content_admin) -> None:
        tc, _ = client
        resp = tc.get("/v1/admin/confusion-rules", headers=content_admin)
        assert resp.status_code == 200
        rules = resp.json()
        assert len(rules) >= 10
        first = rules[0]
        assert {"rule_id", "type", "lang_a", "pattern", "explanation", "enabled"} <= set(first)

    def test_create_and_disable_rule(self, client, content_admin) -> None:
        tc, _ = client
        rule_id = f"test-rule-{uuid.uuid4().hex[:8]}"
        try:
            resp = tc.post(
                "/v1/admin/confusion-rules",
                json={
                    "rule_id": rule_id,
                    "type": "false_friend",
                    "lang_a": "es",
                    "lang_b": "en",
                    "pattern": {"kind": "contains", "text": "actual"},
                    "explanation": {"zh-Hant": "actual≠現在", "en": "actual (current)"},
                },
                headers=content_admin,
            )
            assert resp.status_code == 201, resp.text
            dup = tc.post(
                "/v1/admin/confusion-rules",
                json={
                    "rule_id": rule_id,
                    "type": "false_friend",
                    "lang_a": "es",
                    "pattern": {"kind": "contains", "text": "actual"},
                    "explanation": {"zh-Hant": "x", "en": "x"},
                },
                headers=content_admin,
            )
            assert dup.status_code == 409

            off = tc.patch(
                f"/v1/admin/confusion-rules/{rule_id}",
                json={"enabled": False},
                headers=content_admin,
            )
            assert off.status_code == 200
            rules = {
                r["rule_id"]: r
                for r in tc.get("/v1/admin/confusion-rules", headers=content_admin).json()
            }
            assert rules[rule_id]["enabled"] is False

            missing = tc.patch(
                "/v1/admin/confusion-rules/no-such-rule",
                json={"enabled": True},
                headers=content_admin,
            )
            assert missing.status_code == 404
        finally:
            _delete_rows("confusion_rule", "rule_id", rule_id)


class TestPhrasebookAdmin:
    def test_create_edit_disable_official_sentence(
        self, client, content_admin, auth_headers
    ) -> None:
        tc, _ = client
        sentence = f"測試句 {uuid.uuid4().hex[:6]}"
        phrase_id = ""
        try:
            # 新增（附人工校對譯文）
            created = tc.post(
                "/v1/admin/phrasebook",
                json={
                    "source_text": sentence,
                    "source_lang": "zh-Hant",
                    "topic": "travel",
                    "variants": [{"lang": "ja", "text": "テスト文です", "romanization": "tesuto"}],
                },
                headers=content_admin,
            )
            assert created.status_code == 201, created.text
            phrase_id = created.json()["phrase_id"]

            dup = tc.post(
                "/v1/admin/phrasebook",
                json={"source_text": sentence, "source_lang": "zh-Hant", "topic": "travel"},
                headers=content_admin,
            )
            assert dup.status_code == 409

            # 後台清單看得到（含 provider=human、reviewed）
            entries = tc.get("/v1/admin/phrasebook", headers=content_admin).json()
            entry = next(e for e in entries if e["phrase_id"] == phrase_id)
            assert entry["active"] is True
            assert entry["variants"][0]["provider"] == "human"
            assert entry["variants"][0]["reviewed"] is True

            # App 端句庫看得到
            public = tc.get("/v1/phrasebook?langs=ja", headers=auth_headers).json()
            assert any(p["phrase_id"] == phrase_id for p in public)

            # 編輯譯文：舊 variant 被 superseded
            edited = tc.patch(
                f"/v1/admin/phrasebook/{phrase_id}",
                json={"variants": [{"lang": "ja", "text": "修正後のテスト文"}]},
                headers=content_admin,
            )
            assert edited.status_code == 200
            entries = tc.get("/v1/admin/phrasebook", headers=content_admin).json()
            entry = next(e for e in entries if e["phrase_id"] == phrase_id)
            assert entry["variants"][0]["text"] == "修正後のテスト文"

            # 停用：App 端句庫不再顯示、後台仍可見
            disabled = tc.patch(
                f"/v1/admin/phrasebook/{phrase_id}", json={"active": False}, headers=content_admin
            )
            assert disabled.status_code == 200
            public = tc.get("/v1/phrasebook?langs=ja", headers=auth_headers).json()
            assert not any(p["phrase_id"] == phrase_id for p in public)
            entries = tc.get("/v1/admin/phrasebook", headers=content_admin).json()
            assert next(e for e in entries if e["phrase_id"] == phrase_id)["active"] is False

            missing = tc.patch(
                "/v1/admin/phrasebook/00000000-0000-0000-0000-000000000000",
                json={"active": True},
                headers=content_admin,
            )
            assert missing.status_code == 404
        finally:
            if phrase_id:
                _delete_rows("phrase", "phrase_id", phrase_id)  # variants 串聯刪除


# ── AC-2：翻譯回報審核 ────────────────────────────────────────────────────────


def _seed_phrase_with_variant(lang: str = "ja", register: str = "neutral") -> tuple[str, str]:
    """直接寫 DB：phrase＋machine variant，回傳 (variant_id, phrase_id)。"""
    pid, vid = uuid.uuid4(), uuid.uuid4()
    sentence = f"回報測試 {uuid.uuid4().hex[:6]}"
    engine = create_engine(DB_URL)
    try:
        with engine.begin() as conn:
            conn.execute(
                text(
                    "INSERT INTO phrase (phrase_id, source_text, source_lang, text_hash, origin)"
                    " VALUES (:p, :s, 'zh-Hant', :h, 'user')"
                ),
                {"p": str(pid), "s": sentence, "h": uuid.uuid4().hex},
            )
            conn.execute(
                text(
                    "INSERT INTO phrase_variant"
                    " (variant_id, phrase_id, lang_code, register, text, provider)"
                    " VALUES (:v, :p, :l, :r, :t, 'madlad400-3b')"
                ),
                {"v": str(vid), "p": str(pid), "l": lang, "r": register, "t": "機械訳文"},
            )
    finally:
        engine.dispose()
    return str(vid), str(pid)


class TestReports:
    def test_list_and_fix_report_writes_human_variant(
        self, client, content_admin, auth_headers
    ) -> None:
        tc, _ = client
        variant_id, phrase_id = _seed_phrase_with_variant()
        report_id = ""
        try:
            report = tc.post(
                f"/v1/variants/{variant_id}/reports",
                json={"category": "wrong_meaning", "note": "語意不對"},
                headers=auth_headers,
            )
            assert report.status_code == 201, report.text
            report_id = report.json()["report_id"]

            listed = tc.get("/v1/admin/reports?status=open", headers=content_admin).json()
            item = next(r for r in listed if r["report_id"] == report_id)
            assert item["variant"]["text"] == "機械訳文"
            assert item["source_text"].startswith("回報測試")

            # 修正必須帶 corrected_text
            no_text = tc.patch(
                f"/v1/admin/reports/{report_id}", json={"status": "fixed"}, headers=content_admin
            )
            assert no_text.status_code == 422

            fixed = tc.patch(
                f"/v1/admin/reports/{report_id}",
                json={"status": "fixed", "corrected_text": "修正後の訳文"},
                headers=content_admin,
            )
            assert fixed.status_code == 200, fixed.text

            engine = create_engine(DB_URL)
            try:
                with engine.connect() as conn:
                    old = conn.execute(
                        text("SELECT superseded_by FROM phrase_variant WHERE variant_id = :v"),
                        {"v": variant_id},
                    ).scalar_one()
                    new = conn.execute(
                        text(
                            "SELECT provider, reviewed, text FROM phrase_variant"
                            " WHERE variant_id = :v"
                        ),
                        {"v": old},
                    ).fetchone()
            finally:
                engine.dispose()
            assert old is not None
            assert new.provider == "human"  # FR-23.AC-2
            assert new.reviewed is True
            assert new.text == "修正後の訳文"

            # 回報已關閉；重複處理 → 409
            assert not [
                r
                for r in tc.get("/v1/admin/reports?status=open", headers=content_admin).json()
                if r["report_id"] == report_id
            ]
            again = tc.patch(
                f"/v1/admin/reports/{report_id}", json={"status": "rejected"}, headers=content_admin
            )
            assert again.status_code == 409
        finally:
            if report_id:
                _delete_rows("translation_report", "report_id", report_id)
            _delete_rows("phrase", "phrase_id", phrase_id)

    def test_reject_report(self, client, content_admin, auth_headers) -> None:
        tc, _ = client
        variant_id, phrase_id = _seed_phrase_with_variant()
        report_id = ""
        try:
            report_id = tc.post(
                f"/v1/variants/{variant_id}/reports",
                json={"category": "unnatural"},
                headers=auth_headers,
            ).json()["report_id"]
            resp = tc.patch(
                f"/v1/admin/reports/{report_id}", json={"status": "rejected"}, headers=content_admin
            )
            assert resp.status_code == 200
            assert [
                r
                for r in tc.get("/v1/admin/reports?status=rejected", headers=content_admin).json()
                if r["report_id"] == report_id
            ]
        finally:
            if report_id:
                _delete_rows("translation_report", "report_id", report_id)
            _delete_rows("phrase", "phrase_id", phrase_id)


# ── AC-3：用量上限、模型實作、健康狀態 ───────────────────────────────────────


class TestSettingsAndHealth:
    def test_get_settings_shape(self, client, system_admin) -> None:
        tc, _ = client
        resp = tc.get("/v1/admin/settings", headers=system_admin)
        assert resp.status_code == 200
        body = resp.json()
        assert set(body["daily_limits"]) == {
            "translations",
            "pronunciation_checks",
            "tutor_questions",
            "voice_inputs",
        }
        assert "translate" in body["implementations"]

    def test_put_daily_limits_enforced_by_translate(
        self, client, system_admin, auth_headers
    ) -> None:
        tc, _ = client
        try:
            put = tc.put(
                "/v1/admin/settings",
                json={"daily_limits": {"translations": 3}},
                headers=system_admin,
            )
            assert put.status_code == 200, put.text
            assert put.json()["daily_limits"]["translations"] == 3

            # /v1/server/info 反映有效上限
            info = tc.get("/v1/server/info").json()
            assert info["daily_limits"]["translations"] == 3

            for i in range(3):
                resp = tc.post(
                    "/v1/phrases/translate",
                    json={"text": f"限流測試 {uuid.uuid4().hex[:6]} {i}", "targets": ["ja"]},
                    headers=auth_headers,
                )
                assert resp.status_code == 200
            fourth = tc.post(
                "/v1/phrases/translate",
                json={"text": f"限流超過 {uuid.uuid4().hex[:6]}", "targets": ["ja"]},
                headers=auth_headers,
            )
            assert fourth.status_code == 429
            assert fourth.json()["code"] == "daily_limit_exceeded"
        finally:
            tc.put("/v1/admin/settings", json={"daily_limits": None}, headers=system_admin)

    def test_put_implementations_validates_and_applies(self, client, system_admin) -> None:
        tc, _ = client
        names = tc.get("/v1/admin/settings", headers=system_admin).json()["implementations"][
            "translate"
        ]
        try:
            unknown = tc.put(
                "/v1/admin/settings",
                json={"implementations": {"translate": ["no-such-impl"]}},
                headers=system_admin,
            )
            assert unknown.status_code == 422
            empty = tc.put(
                "/v1/admin/settings",
                json={"implementations": {"translate": []}},
                headers=system_admin,
            )
            assert empty.status_code == 422
            bad_cap = tc.put(
                "/v1/admin/settings",
                json={"implementations": {"teleport": ["x"]}},
                headers=system_admin,
            )
            assert bad_cap.status_code == 422

            # mock 設定檔只有一個實作：以現有名單重排即可驗證套用
            ok = tc.put(
                "/v1/admin/settings",
                json={"implementations": {"translate": names}},
                headers=system_admin,
            )
            assert ok.status_code == 200
            assert ok.json()["implementations"]["translate"] == names
            # 持久化：新 app 實例啟動時套用（app_setting 有列）
            engine = create_engine(DB_URL)
            try:
                with engine.connect() as conn:
                    saved = conn.execute(
                        text("SELECT value FROM app_setting WHERE key = 'admin.implementations'")
                    ).scalar_one()
            finally:
                engine.dispose()
            assert saved == {"translate": names}
        finally:
            _delete_rows("app_setting", "key", "admin.implementations")

    def test_health_lists_all_capabilities(self, client, system_admin) -> None:
        tc, _ = client
        resp = tc.get("/v1/admin/health", headers=system_admin)
        assert resp.status_code == 200
        items = resp.json()
        caps = {i["capability"] for i in items}
        assert {"translate", "llm", "tts", "asr", "pronounce", "lid"} <= caps
        for item in items:
            assert set(item) == {"capability", "implementation", "healthy", "p95_ms"}
