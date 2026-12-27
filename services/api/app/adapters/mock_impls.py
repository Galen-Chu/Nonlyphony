"""mock 實作：回傳固定／確定性結果，讓前端與測試不依賴 GPU（docs/06 §1）。"""

from __future__ import annotations

import hashlib
import math
from collections.abc import AsyncIterator
from typing import Any

from app.adapters.base import (
    Grade,
    PhonemeFeedback,
    PitchCurves,
    PronunciationResult,
    Register,
    WordScore,
    grade_from_score,
)

TARGET_LANGS = frozenset({"en", "ja", "ko", "es", "fr", "de"})


class MockTranslator:
    name = "mock-translator"

    def supports(self, src: str, tgt: str) -> bool:
        return tgt in TARGET_LANGS and src != tgt

    async def translate(self, text: str, src: str, tgt: str, register: Register = "neutral") -> str:
        return f"[mock:{src}->{tgt}:{register}] {text}"

    async def healthcheck(self) -> bool:
        return True


class MockLanguageIdentifier:
    """確定性的文字 LID 啟發法（正式實作見 lid_impls，此處為備援）。"""

    name = "mock-lid"

    async def detect(self, text: str) -> tuple[str, float]:
        if not text.strip():
            return "en", 0.0
        if any("가" <= ch <= "힣" for ch in text):
            return "ko", 0.99
        if any("぀" <= ch <= "ヿ" for ch in text):  # 平假名／片假名
            return "ja", 0.99
        if any("一" <= ch <= "鿿" for ch in text):  # 漢字
            return "zh-Hant", 0.90
        lowered = text.lower()
        if any(ch in text for ch in "ñ¿¡"):
            return "es", 0.70
        if any(ch in text for ch in "éèêàçùâôî"):
            return "fr", 0.70
        if any(ch in text for ch in "äöüß"):
            return "de", 0.70
        if lowered in {"der", "die", "das", "und", "nicht", "ich"} or " der " in f" {lowered} ":
            return "de", 0.60
        return "en", 0.60

    async def healthcheck(self) -> bool:
        return True


def _silent_mp3(frames: int = 5) -> bytes:
    """產生靜音 MPEG-1 Layer III 位元組（128 kbps、44.1 kHz、每框 417 bytes）。"""
    out = bytearray()
    for _ in range(frames):
        out += b"\xff\xfb\x90\x00" + b"\x00" * 413
    return bytes(out)


class MockTTS:
    name = "mock-tts"

    def supports(self, lang: str) -> bool:
        return lang in TARGET_LANGS

    async def synthesize(self, text: str, lang: str, voice: str, speed: float) -> bytes:
        # 長度隨文字與語速變化，模擬時長；內容為靜音
        frames = max(5, int(len(text) * 2 * speed))
        return _silent_mp3(frames)

    async def healthcheck(self) -> bool:
        return True


class MockASR:
    name = "mock-asr"

    async def transcribe(self, audio: bytes) -> tuple[str, str, float]:
        return f"[mock-asr] {len(audio)} bytes", "en", 0.9

    async def healthcheck(self) -> bool:
        return True


def _stable_uint(seed: str) -> int:
    return int.from_bytes(hashlib.sha256(seed.encode("utf-8")).digest()[:8], "big")


class MockPronunciationScorer:
    """分數由（音檔、參考文字、語言）雜湊決定，同一輸入永遠同一分數。"""

    name = "mock-pronounce"

    def supports(self, lang: str) -> bool:
        return lang in TARGET_LANGS

    async def score(self, audio: bytes, reference_text: str, lang: str) -> PronunciationResult:
        overall = 55 + _stable_uint(f"{lang}:{hashlib.sha256(audio).hexdigest()}") % 42  # 55–96
        words: list[WordScore] = []
        for word in reference_text.split():
            wscore = 40 + _stable_uint(f"{lang}:{word}") % 60  # 40–99
            # 低分詞帶一個錯誤音素（FR-15：供錯誤標記與影響提示的測試路徑）
            phonemes = [
                PhonemeFeedback(expected="m", heard="m", ok=True)
                if wscore >= 60
                else PhonemeFeedback(expected="m", heard="n", ok=False)
            ]
            words.append(
                WordScore(
                    word=word,
                    score=float(wscore),
                    grade=grade_from_score(float(wscore)),
                    phonemes=phonemes,
                )
            )
        return PronunciationResult(
            score=float(overall),
            grade=grade_from_score(float(overall)),
            words=words,
            pitch=_mock_pitch_curves(reference_text),
        )


def _mock_pitch_curves(text: str) -> PitchCurves:
    """FR-16：合成可視別的音高曲線——標準音三段起伏、使用者帶 ±20Hz 抖動。"""
    frames = max(20, min(200, len(text) * 6))
    base = 150 + _stable_uint(f"pitch:{text}") % 80  # 150–229 Hz
    standard: list[float | None] = []
    user: list[float | None] = []
    for i in range(frames):
        phase = i / max(1, frames - 1)
        std = base + 60 * math.sin(phase * math.pi * 3)
        usr = std + (_stable_uint(f"u:{text}:{i}") % 41) - 20
        voiced = 2 <= i < frames - 2  # 首尾留無聲段
        standard.append(round(std, 1) if voiced else None)
        user.append(round(usr, 1) if voiced else None)
    return PitchCurves(frame_ms=20, user=user, standard=standard)

    async def healthcheck(self) -> bool:
        return True


def synthesize_from_schema(schema: dict[str, Any], depth: int = 0, enum_offset: int = 0) -> Any:
    """由 JSON Schema 合成一個最小合法實例（供 mock 與測試使用）。

    支援本專案規格用到的子集：object/required、enum（可輪替取值）、const、
    type 清單、array（含 minItems 展開）、string/number/integer/boolean、
    anyOf/oneOf（取第一支）。
    """
    if depth > 12:
        raise ValueError("schema 太深，疑似循環")
    if "const" in schema:
        return schema["const"]
    if "enum" in schema:
        values = schema["enum"]
        return values[enum_offset % len(values)]
    if "anyOf" in schema:
        return synthesize_from_schema(schema["anyOf"][0], depth + 1, enum_offset)
    if "oneOf" in schema:
        return synthesize_from_schema(schema["oneOf"][0], depth + 1, enum_offset)
    if "type" in schema:
        types = schema["type"] if isinstance(schema["type"], list) else [schema["type"]]
        chosen = next((t for t in types if t != "null"), "object")
        return _synthesize_typed(chosen, schema, depth, enum_offset)
    if "properties" in schema or "required" in schema:
        return _synthesize_object(schema, depth, enum_offset)
    return None


def _synthesize_typed(chosen: str, schema: dict[str, Any], depth: int, enum_offset: int) -> Any:
    if chosen == "object":
        return _synthesize_object(schema, depth, enum_offset)
    if chosen == "array":
        item = schema.get("items", {})
        count = max(1, int(schema.get("minItems", 1)))
        return [synthesize_from_schema(item, depth + 1, enum_offset=i) for i in range(count)]
    if chosen == "string":
        fmt = schema.get("format")
        if fmt == "uuid":
            return "00000000-0000-0000-0000-000000000000"
        if fmt == "date-time":
            return "2026-01-01T00:00:00Z"
        if "maxLength" in schema:
            return "x" * min(3, int(schema["maxLength"]))
        return "mock"
    if chosen == "integer":
        return int(schema.get("minimum", 0))
    if chosen == "number":
        return float(schema.get("minimum", 0))
    if chosen == "boolean":
        return True
    return None


def _synthesize_object(schema: dict[str, Any], depth: int, enum_offset: int) -> dict[str, Any]:
    out: dict[str, Any] = {}
    for key in schema.get("required", []):
        prop = schema.get("properties", {}).get(key, {})
        out[key] = synthesize_from_schema(prop, depth + 1, enum_offset)
    return out


class MockLLM:
    name = "mock-llm"

    async def complete_json(self, system: str, user: str, schema: dict[str, Any]) -> dict[str, Any]:
        synthesized = synthesize_from_schema(schema)
        if isinstance(synthesized, dict):
            return synthesized
        return {"value": synthesized}

    def stream(self, system: str, user: str) -> AsyncIterator[str]:
        return _word_stream("[mock-llm] " + user)

    async def healthcheck(self) -> bool:
        return True


async def _word_stream(text: str) -> AsyncIterator[str]:
    for chunk in text.split(" "):
        yield chunk + " "


def grade_label(grade: Grade) -> str:
    """等級 → 標籤（design tokens pronunciationGrade；App 端亦同）。"""
    return {"great": "很棒", "good": "不錯", "try_again": "再試一次"}[grade]
