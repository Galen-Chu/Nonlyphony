"""T1.04：POST /v1/phrases/translate（FR-04，SSE）；T1.07：對比解說（FR-09）。"""

from __future__ import annotations

import json

from fakeredis.aioredis import FakeRedis
from fastapi.testclient import TestClient


def parse_sse(text: str) -> list[tuple[str, dict]]:
    events = []
    for block in text.strip().split("\n\n"):
        if not block.strip():
            continue
        event = ""
        data = ""
        for line in block.split("\n"):
            if line.startswith("event:"):
                event = line.removeprefix("event:").strip()
            elif line.startswith("data:"):
                data = line.removeprefix("data:").strip()
        events.append((event, json.loads(data)))
    return events


def do_translate(
    tc: TestClient, headers: dict[str, str], body: dict
) -> tuple[int, list[tuple[str, dict]]]:
    with tc.stream("POST", "/v1/phrases/translate", json=body, headers=headers) as resp:
        status = resp.status_code
        text = "".join(resp.iter_text())
    return status, parse_sse(text)


def test_sse_flow_detected_variants_done(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-04.AC-1：各語言以 SSE 逐一回傳；AC-4 輸入即目標語言 → 原文標示。"""
    tc, _ = client
    status, events = do_translate(
        tc, auth_headers, {"text": "今天天氣很好", "targets": ["ja", "en", "es"]}
    )
    assert status == 200
    names = [e for e, _ in events]
    assert names[0] == "detected"
    assert names[-1] == "done"
    assert sorted(names[1:-1]) == ["variant", "variant", "variant"]

    detected = events[0][1]
    assert detected["lang"] == "zh-Hant"
    assert detected["needs_confirmation"] is False

    variants = {d["lang"]: d for _, d in events[1:-1]}
    phrase_id = events[-1][1]["phrase_id"]
    for lang in ("ja", "en", "es"):
        v = variants[lang]
        assert v["phrase_id"] == phrase_id
        assert v["variant_id"]
        assert v["cached"] is False
        assert v["is_source"] is False
    assert variants["ja"]["romanization"]  # FR-06：ja 拼音（假名情況）


def test_source_lang_equal_target_is_source(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-04.AC-4：輸入語言即目標語言 → 顯示原文、不呼叫翻譯。"""
    tc, _ = client
    status, events = do_translate(
        tc, auth_headers, {"text": "Nice to meet you", "targets": ["en", "ja"]}
    )
    assert status == 200
    variants = {d["lang"]: d for _, d in events[1:-1]}
    assert variants["en"]["is_source"] is True
    assert variants["en"]["text"] == "Nice to meet you"
    assert variants["en"]["provider"] == "source"
    assert variants["ja"]["is_source"] is False


def test_cache_hit_second_call(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-04.AC-6：相同句子與語言組合由快取回傳（cached: true）。"""
    tc, _ = client
    body = {"text": "請問車站怎麼走", "targets": ["ja"]}
    _, events1 = do_translate(tc, auth_headers, body)
    _, events2 = do_translate(tc, auth_headers, body)
    assert events1[1][1]["cached"] is False
    assert events2[1][1]["cached"] is True
    assert events1[1][1]["variant_id"] == events2[1][1]["variant_id"]  # 同一 variant
    assert events1[-1][1]["phrase_id"] == events2[-1][1]["phrase_id"]  # 同一 phrase


def test_provider_failure_emits_variant_error(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-04.AC-7：某語言失敗 → variant_error，其他語言照常。"""
    tc, _ = client
    from app.adapters.router import AdapterRouter

    class Broken:
        name = "broken"

        def supports(self, src: str, tgt: str) -> bool:
            return True

        async def translate(self, text: str, src: str, tgt: str, register: str = "neutral") -> str:
            raise RuntimeError("boom")

        async def healthcheck(self) -> bool:
            return False

    tc.app.state.adapters["translate"] = AdapterRouter("translate", [Broken()], timeout_s=1)
    status, events = do_translate(tc, auth_headers, {"text": "你好", "targets": ["ja"]})
    assert status == 200
    assert events[1][0] == "variant_error"
    assert events[1][1]["lang"] == "ja"
    assert events[1][1]["retryable"] is True
    assert events[-1][0] == "done"


def test_register_switch_retranslates(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-07.AC-1/AC-2：切換 register → 重新產生、欄位反映選擇、不報錯。"""
    tc, _ = client
    body = {"text": "謝謝你", "targets": ["ja"]}
    _, ev_neutral = do_translate(tc, auth_headers, body)
    _, ev_formal = do_translate(tc, auth_headers, {**body, "register": "formal"})
    _, ev_casual = do_translate(tc, auth_headers, {**body, "register": "casual"})
    v_n, v_f, v_c = ev_neutral[1][1], ev_formal[1][1], ev_casual[1][1]
    assert v_n["register"] == "neutral"
    assert v_f["register"] == "formal"
    assert v_c["register"] == "casual"
    # 各 register 為獨立 variant（重新產生所有語言）
    assert len({v_n["variant_id"], v_f["variant_id"], v_c["variant_id"]}) == 3
    # mock 轉接層把 register 反映在譯文（可驗證切換確實重譯）
    assert v_f["text"] != v_n["text"]
    # AC-2：切換本身不產生錯誤事件（語氣無差異的語言結果可以相同）
    assert [e for e, _ in ev_formal if e == "variant_error"] == []


def test_validation_422(client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]) -> None:
    tc, _ = client
    resp = tc.post(
        "/v1/phrases/translate",
        json={"text": "", "targets": ["ja"]},
        headers=auth_headers,
    )
    assert resp.status_code == 422
    resp = tc.post(
        "/v1/phrases/translate",
        json={"text": "x" * 201, "targets": ["ja"]},
        headers=auth_headers,
    )
    assert resp.status_code == 422


def test_contrast_note_flow(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-09.AC-1/AC-2：contrast 回傳符合結構；AC-4 失敗重試一次後 503。"""
    tc, _ = client
    _, events = do_translate(
        tc, auth_headers, {"text": "我喜歡在早上喝咖啡。", "targets": ["ja", "es"]}
    )
    phrase_id = events[-1][1]["phrase_id"]

    resp = tc.get(
        f"/v1/phrases/{phrase_id}/contrast", params={"langs": "ja,es"}, headers=auth_headers
    )
    assert resp.status_code == 200
    note = resp.json()
    assert note["machine_generated"] is True
    assert note["explain_lang"] == "zh-Hant"  # 母語為 zh-Hant（AC-2）
    section_types = {s["type"] for s in note["sections"]}
    assert {"word_order", "key_words"} <= section_types  # docs/05：必含兩類
    assert len(note["sections"]) >= 2

    # 快取：第二次回傳同一份（contrast_note 命中）
    resp2 = tc.get(
        f"/v1/phrases/{phrase_id}/contrast", params={"langs": "ja,es"}, headers=auth_headers
    )
    assert resp2.status_code == 200
    assert resp2.json() == note

    # 確保改過的 id 必不相同（原句 id 可能正好以 0 結尾 → 撞回原句回 200）
    last = phrase_id[-1]
    mutated_last = "1" if last != "1" else "2"
    resp404 = tc.get(
        f"/v1/phrases/{phrase_id[:-1]}{mutated_last}/contrast",
        params={"langs": "ja"},
        headers=auth_headers,
    )
    assert resp404.status_code in (404, 422)


def test_contrast_alignment_roundtrip(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-10（T2.07）：LLM 產出的詞對齊隨對比解說回傳並進快取。"""
    import uuid

    tc, _ = client
    # 唯一文字：避免本機 persistent DB 命中前次執行的 contrast_note 快取
    unique_text = f"我喜歡貓{uuid.uuid4().hex[:6]}。"
    _, events = do_translate(tc, auth_headers, {"text": unique_text, "targets": ["ja", "en"]})
    phrase_id = events[-1][1]["phrase_id"]

    from app.adapters.router import AdapterRouter

    class AlignedLLM:
        name = "aligned-llm"
        calls = 0

        async def complete_json(self, system: str, user: str, schema: dict) -> dict:
            AlignedLLM.calls += 1
            return {
                "explain_lang": "zh-Hant",
                "langs": ["en", "ja"],
                "summary": "動詞位置不同。",
                "sections": [
                    {"type": "word_order", "title": "語序", "body": "ja 為 SOV。"},
                    {"type": "key_words", "title": "關鍵詞", "body": "「貓」對應 cat。"},
                ],
                "alignment": [
                    {
                        "gloss": "喜歡",
                        "spans": [
                            {"lang": "ja", "start": 2, "end": 4},
                            {"lang": "en", "start": 0, "end": 4},
                        ],
                    }
                ],
            }

        def stream(self, system: str, user: str):  # pragma: no cover
            raise NotImplementedError

        async def healthcheck(self) -> bool:
            return True

    tc.app.state.adapters["llm"] = AdapterRouter("llm", [AlignedLLM()], timeout_s=5)
    resp = tc.get(
        f"/v1/phrases/{phrase_id}/contrast", params={"langs": "ja,en"}, headers=auth_headers
    )
    assert resp.status_code == 200
    note = resp.json()
    assert note["alignment"] == [
        {
            "gloss": "喜歡",
            "spans": [
                {"lang": "ja", "start": 2, "end": 4},
                {"lang": "en", "start": 0, "end": 4},
            ],
        }
    ]

    # 快取命中：同一份（含 alignment）且不再呼叫 LLM
    resp2 = tc.get(
        f"/v1/phrases/{phrase_id}/contrast", params={"langs": "ja,en"}, headers=auth_headers
    )
    assert resp2.json() == note
    assert AlignedLLM.calls == 1


def test_contrast_llm_failure_503(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-09.AC-4：LLM 不合格 → 重試一次 → 仍失敗 503。"""
    tc, _ = client
    _, events = do_translate(tc, auth_headers, {"text": "我們明天見。", "targets": ["ja"]})
    phrase_id = events[-1][1]["phrase_id"]

    from app.adapters.router import AdapterRouter

    class BadLLM:
        name = "bad-llm"
        calls = 0

        async def complete_json(self, system: str, user: str, schema: dict) -> dict:
            BadLLM.calls += 1
            return {"wrong": "shape"}  # 不符合 schema

        def stream(self, system: str, user: str):  # pragma: no cover
            raise NotImplementedError

        async def healthcheck(self) -> bool:
            return True

    tc.app.state.adapters["llm"] = AdapterRouter("llm", [BadLLM()], timeout_s=5)
    resp = tc.get(f"/v1/phrases/{phrase_id}/contrast", params={"langs": "ja"}, headers=auth_headers)
    assert resp.status_code == 503
    assert resp.json()["code"] == "contrast_unavailable"
    assert BadLLM.calls == 2  # 重試一次


def _translate_one_variant(tc: TestClient, headers: dict[str, str]) -> tuple[str, str]:
    _, events = do_translate(tc, headers, {"text": "這個說法很自然。", "targets": ["ja"]})
    variant = events[1][1]
    return events[-1][1]["phrase_id"], variant["variant_id"]


def test_report_variant_created_and_idempotent(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-08.AC-1：建立 TranslationReport（201）；AC-2 同人不重複（200）。"""
    tc, _ = client
    _, variant_id = _translate_one_variant(tc, auth_headers)

    resp = tc.post(
        f"/v1/variants/{variant_id}/reports",
        json={"category": "wrong_meaning", "note": "語感不對"},
        headers=auth_headers,
    )
    assert resp.status_code == 201
    assert resp.json()["report_id"]

    # 同一使用者同一 variant 重複回報 → 不重複建立
    resp2 = tc.post(
        f"/v1/variants/{variant_id}/reports",
        json={"category": "other"},
        headers=auth_headers,
    )
    assert resp2.status_code == 200
    assert resp2.json()["status"] == "already_reported"


def test_report_validation_and_not_found(
    client: tuple[TestClient, FakeRedis], auth_headers: dict[str, str]
) -> None:
    """FR-08：類別必填且為枚舉、note ≤ 500、未知 variant 404。"""
    tc, _ = client
    _, variant_id = _translate_one_variant(tc, auth_headers)

    resp = tc.post(
        f"/v1/variants/{variant_id}/reports",
        json={"category": "not_a_category"},
        headers=auth_headers,
    )
    assert resp.status_code == 422

    resp = tc.post(
        f"/v1/variants/{variant_id}/reports",
        json={"category": "other", "note": "x" * 501},
        headers=auth_headers,
    )
    assert resp.status_code == 422

    unknown = "00000000-0000-0000-0000-000000000000"
    resp = tc.post(
        f"/v1/variants/{unknown}/reports",
        json={"category": "other"},
        headers=auth_headers,
    )
    assert resp.status_code == 404

    # 未攜帶 Token → 401（回報需身分才能去重）
    resp = tc.post(f"/v1/variants/{variant_id}/reports", json={"category": "other"})
    assert resp.status_code in (401, 403)
