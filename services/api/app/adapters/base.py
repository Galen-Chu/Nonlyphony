"""模型轉接層介面（docs/06 §1）。

業務程式只能依賴本模組的 Protocol；不得直接呼叫推論服務或第三方 API（CLAUDE.md §3）。
每個實作附 ``healthcheck()``，由 ``/v1/admin/health`` 彙整（階段 1）。
"""

from __future__ import annotations

from collections.abc import AsyncIterator
from dataclasses import dataclass, field
from typing import Any, Literal, Protocol, runtime_checkable

Grade = Literal["great", "good", "try_again"]
Register = Literal["neutral", "formal", "casual"]


@dataclass(frozen=True)
class PhonemeFeedback:
    expected: str
    heard: str
    ok: bool


@dataclass(frozen=True)
class WordScore:
    word: str
    score: float
    grade: Grade
    phonemes: list[PhonemeFeedback] = field(default_factory=list)


@dataclass(frozen=True)
class PitchCurves:
    """FR-16：使用者與標準音的音高曲線（同時間軸；None＝無聲段）。"""

    frame_ms: int
    user: list[float | None] = field(default_factory=list)
    standard: list[float | None] = field(default_factory=list)


@dataclass(frozen=True)
class PronunciationResult:
    score: float  # 0–100
    grade: Grade
    words: list[WordScore]
    pitch: PitchCurves | None = None


@runtime_checkable
class Translator(Protocol):
    name: str

    def supports(self, src: str, tgt: str) -> bool: ...

    async def translate(
        self, text: str, src: str, tgt: str, register: Register = "neutral"
    ) -> str: ...

    async def healthcheck(self) -> bool: ...


@runtime_checkable
class LanguageIdentifier(Protocol):
    name: str

    async def detect(self, text: str) -> tuple[str, float]:
        """回傳 (BCP-47 語言代碼, 信心 0–1)。"""
        ...

    async def healthcheck(self) -> bool: ...


@runtime_checkable
class LLM(Protocol):
    name: str

    async def complete_json(self, system: str, user: str, schema: dict[str, Any]) -> dict[str, Any]:
        """依 JSON Schema 產生結構化輸出（對比解說 FR-09）。"""
        ...

    def stream(self, system: str, user: str) -> AsyncIterator[str]: ...

    async def healthcheck(self) -> bool: ...


@runtime_checkable
class TTS(Protocol):
    name: str

    def supports(self, lang: str) -> bool: ...

    async def synthesize(self, text: str, lang: str, voice: str, speed: float) -> bytes:
        """回傳 mp3 音檔位元組。"""
        ...

    async def healthcheck(self) -> bool: ...


@runtime_checkable
class ASR(Protocol):
    name: str

    async def transcribe(self, audio: bytes) -> tuple[str, str, float]:
        """回傳 (text, lang, confidence)。"""
        ...

    async def healthcheck(self) -> bool: ...


@runtime_checkable
class PronunciationScorer(Protocol):
    name: str

    def supports(self, lang: str) -> bool: ...

    async def score(self, audio: bytes, reference_text: str, lang: str) -> PronunciationResult: ...

    async def healthcheck(self) -> bool: ...


def grade_from_score(score: float) -> Grade:
    """分數 → 等級（docs/05 §6：≥80 great、60–79 good、<60 try_again；門檻為初值）。"""
    if score >= 80:
        return "great"
    if score >= 60:
        return "good"
    return "try_again"
