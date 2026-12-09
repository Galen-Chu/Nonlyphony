"""T0.05：mock 實作行為（確定性、語言支援、等級對應）。"""

from __future__ import annotations

import pytest

from app.adapters.base import grade_from_score
from app.adapters.mock_impls import (
    MockASR,
    MockLanguageIdentifier,
    MockLLM,
    MockPronunciationScorer,
    MockTranslator,
    MockTTS,
    synthesize_from_schema,
)


class TestMockTranslator:
    async def test_deterministic_output(self) -> None:
        t = MockTranslator()
        a = await t.translate("你好", "zh-Hant", "ja")
        b = await t.translate("你好", "zh-Hant", "ja")
        assert a == b == "[mock:zh-Hant->ja:neutral] 你好"

    async def test_register_reflected(self) -> None:
        t = MockTranslator()
        out = await t.translate("hi", "en", "es", "formal")
        assert "formal" in out

    def test_supports(self) -> None:
        t = MockTranslator()
        assert t.supports("zh-Hant", "en")
        assert not t.supports("en", "en")
        assert not t.supports("zh-Hant", "zh-Hant")

    async def test_healthcheck(self) -> None:
        assert await MockTranslator().healthcheck() is True


class TestMockLID:
    @pytest.mark.parametrize(
        ("text", "expected"),
        [
            ("안녕하세요", "ko"),
            ("こんにちは", "ja"),
            ("今天天氣很好", "zh-Hant"),
            ("¿Dónde está el baño?", "es"),
            ("Où est la gare ?", "fr"),
            ("Ich möchte zwei Karten", "de"),
            ("Nice to meet you", "en"),
        ],
    )
    async def test_detect(self, text: str, expected: str) -> None:
        lang, confidence = await MockLanguageIdentifier().detect(text)
        assert lang == expected
        assert 0.0 <= confidence <= 1.0

    async def test_empty_text_low_confidence(self) -> None:
        _lang, confidence = await MockLanguageIdentifier().detect("  ")
        assert confidence == 0.0


class TestMockTTS:
    async def test_returns_mpeg_frames(self) -> None:
        audio = await MockTTS().synthesize("hello world", "en", "default", 1.0)
        assert audio[:2] == b"\xff\xfb"  # MPEG-1 Layer III frame sync

    async def test_longer_text_longer_audio(self) -> None:
        t = MockTTS()
        short = await t.synthesize("hi", "en", "v", 1.0)
        long = await t.synthesize("hi " * 10, "en", "v", 1.0)
        assert len(long) > len(short)

    def test_supports(self) -> None:
        tts = MockTTS()
        assert tts.supports("ja")
        assert not tts.supports("zh-Hant")


class TestMockPronunciationScorer:
    async def test_deterministic_and_grades(self) -> None:
        s = MockPronunciationScorer()
        r1 = await s.score(b"fake-audio", "hello world", "en")
        r2 = await s.score(b"fake-audio", "hello world", "en")
        assert r1 == r2
        assert 0 <= r1.score <= 100
        assert r1.grade == grade_from_score(r1.score)
        assert [w.word for w in r1.words] == ["hello", "world"]
        for w in r1.words:
            assert w.grade == grade_from_score(w.score)

    def test_supports(self) -> None:
        s = MockPronunciationScorer()
        assert s.supports("ko")
        assert not s.supports("zh-Hant")


class TestMockASR:
    async def test_transcribe_shape(self) -> None:
        text, lang, confidence = await MockASR().transcribe(b"1234567890")
        assert isinstance(text, str) and text
        assert lang == "en"
        assert 0.0 <= confidence <= 1.0


class TestMockLLM:
    async def test_complete_json_matches_schema(self) -> None:
        schema = {
            "type": "object",
            "required": ["explain_lang", "sections"],
            "properties": {
                "explain_lang": {"type": "string"},
                "sections": {
                    "type": "array",
                    "items": {
                        "type": "object",
                        "required": ["type", "title", "body"],
                        "properties": {
                            "type": {"type": "string", "enum": ["word_order", "key_words"]},
                            "title": {"type": "string"},
                            "body": {"type": "string"},
                        },
                    },
                },
            },
        }
        out = await MockLLM().complete_json("sys", "usr", schema)
        assert out["explain_lang"]
        section = out["sections"][0]
        assert section["type"] in {"word_order", "key_words"}
        assert set(("type", "title", "body")) <= set(section)

    async def test_stream_yields_text(self) -> None:
        chunks = [c async for c in MockLLM().stream("sys", "hello world question")]
        assert "".join(chunks).strip()


class TestSynthesizeFromSchema:
    def test_const_and_enum(self) -> None:
        assert synthesize_from_schema({"const": True}) is True
        assert synthesize_from_schema({"enum": ["a", "b"]}) == "a"

    def test_nullable_type_list(self) -> None:
        out = synthesize_from_schema({"type": ["string", "null"]})
        assert isinstance(out, str)

    def test_formats(self) -> None:
        uuid_zero = "00000000-0000-0000-0000-000000000000"
        assert synthesize_from_schema({"type": "string", "format": "uuid"}) == uuid_zero
        assert synthesize_from_schema({"type": "integer", "minimum": 3}) == 3


class TestGradeFromScore:
    @pytest.mark.parametrize(
        ("score", "expected"),
        [
            (100, "great"),
            (80, "great"),
            (79.9, "good"),
            (60, "good"),
            (59.9, "try_again"),
            (0, "try_again"),
        ],
    )
    def test_thresholds(self, score: float, expected: str) -> None:
        assert grade_from_score(score) == expected
