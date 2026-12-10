"""T1.16：GET /v1/experiments/assignment（FR-24 AC-1/2/4）與同意（consent）。"""

from __future__ import annotations

import json
import os

import pytest
from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, text


@pytest.fixture()
def seeded_experiment(client: tuple[TestClient, FakeRedis]) -> None:
    """CI 的 pytest 只跑遷移不跑 seed：本模組自行補上實驗列（冪等）。"""
    url = os.environ["DATABASE_URL_TEST"].replace("+asyncpg", "+psycopg")
    engine = create_engine(url)
    try:
        with engine.begin() as conn:
            conn.execute(
                text(
                    """
                    INSERT INTO experiment (exp_id, name, groups, active)
                    VALUES ('ab-2027-mono-vs-multi', '單語 vs 多語對比學習（docs/07）',
                            CAST(:g AS jsonb), true)
                    ON CONFLICT (exp_id) DO UPDATE SET groups = EXCLUDED.groups, active = true
                    """
                ),
                {"g": json.dumps({"A": {"max_langs": 1}, "B": {"min_langs": 2, "max_langs": 3}})},
            )
    finally:
        engine.dispose()


def _set_consent(tc: TestClient, headers: dict[str, str], research: bool) -> None:
    resp = tc.put(
        "/v1/me/consent",
        json={"research": research, "keep_recordings": False},
        headers=headers,
    )
    assert resp.status_code == 204


def test_assignment_requires_consent_204(
    client: tuple[TestClient, FakeRedis],
    auth_headers: dict[str, str],
    seeded_experiment: None,
) -> None:
    """FR-24.AC-4：未同意 → 不分組（204）。"""
    tc, _ = client
    _set_consent(tc, auth_headers, research=False)
    resp = tc.get("/v1/experiments/assignment", headers=auth_headers)
    assert resp.status_code == 204


def test_assignment_stable_group_and_bounds(
    client: tuple[TestClient, FakeRedis],
    auth_headers: dict[str, str],
    seeded_experiment: None,
) -> None:
    """FR-24.AC-1：分組穩定不變；AC-2：A=1 種、B=2–3 種。"""
    tc, _ = client
    _set_consent(tc, auth_headers, research=True)

    r1 = tc.get("/v1/experiments/assignment", headers=auth_headers)
    assert r1.status_code == 200
    a1 = r1.json()
    assert a1["exp_id"] == "ab-2027-mono-vs-multi"
    assert a1["group"] in ("A", "B")
    assert a1["delayed_test_after_days"] == 7
    if a1["group"] == "A":
        assert (a1["min_langs"], a1["max_langs"]) == (1, 1)
    else:
        assert (a1["min_langs"], a1["max_langs"]) == (2, 3)

    # 再次呼叫 → 同組（寫入 experiment_assignment 後不變）
    r2 = tc.get("/v1/experiments/assignment", headers=auth_headers)
    assert r2.status_code == 200
    assert r2.json()["group"] == a1["group"]


def test_assignment_distribution_covers_both_groups(
    client: tuple[TestClient, FakeRedis], seeded_experiment: None
) -> None:
    """雜湊分組：跨多個使用者應同時出現 A 與 B（單調測試，非統計保證）。"""
    tc, _ = client
    groups = set()
    for i in range(24):
        resp = tc.post(
            "/v1/auth/anonymous",
            json={"device_id": f"exp-dist-{i}", "native_lang": "zh-Hant"},
        )
        headers = {"Authorization": f"Bearer {resp.json()['access_token']}"}
        tc.put(
            "/v1/me/consent",
            json={"research": True, "keep_recordings": False},
            headers=headers,
        )
        a = tc.get("/v1/experiments/assignment", headers=headers)
        assert a.status_code == 200
        groups.add(a.json()["group"])
    assert groups == {"A", "B"}


def test_consent_persists_research_flag(
    client: tuple[TestClient, FakeRedis],
    auth_headers: dict[str, str],
    seeded_experiment: None,
) -> None:
    """PUT /me/consent 更新 research_consent（keep_recordings 為規格缺口，暫不儲存）。"""
    tc, _ = client
    _set_consent(tc, auth_headers, research=True)
    resp = tc.get("/v1/experiments/assignment", headers=auth_headers)
    assert resp.status_code == 200
    _set_consent(tc, auth_headers, research=False)
    resp = tc.get("/v1/experiments/assignment", headers=auth_headers)
    assert resp.status_code == 204
