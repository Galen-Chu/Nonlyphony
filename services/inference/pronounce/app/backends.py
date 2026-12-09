"""pronounce 後端：mock 與 wav2vec2-lv-60-espeak-cv-ft + GOP。

模型：wav2vec2 音素辨識（授權於階段 0 確認，docs/06 §2）＋ GOP 評分；
音素轉換使用 espeak-ng 子程序（GPL，僅獨立程序呼叫——ADR-002）。
等級對應（docs/05 §6）：≥80 great、60–79 good、<60 try_again。
"""

from __future__ import annotations

import hashlib
import os
from dataclasses import dataclass, field
from typing import Protocol, runtime_checkable

ALL_LANGS = frozenset({"en", "ja", "ko", "es", "fr", "de"})


def grade_from_score(score: float) -> str:
    if score >= 80:
        return "great"
    if score >= 60:
        return "good"
    return "try_again"


@dataclass(frozen=True)
class PhonemeFeedback:
    expected: str
    heard: str
    ok: bool


@dataclass(frozen=True)
class WordScore:
    word: str
    score: float
    grade: str
    phonemes: list[PhonemeFeedback] = field(default_factory=list)


@dataclass(frozen=True)
class PronunciationResult:
    score: float
    grade: str
    words: list[WordScore]


@runtime_checkable
class PronounceBackend(Protocol):
    name: str

    def supports(self, lang: str) -> bool: ...

    async def score(self, audio: bytes, reference_text: str, lang: str) -> PronunciationResult: ...

    async def healthcheck(self) -> bool: ...


def _stable_uint(seed: str) -> int:
    return int.from_bytes(hashlib.sha256(seed.encode("utf-8")).digest()[:8], "big")


class MockBackend:
    name = "mock"

    def supports(self, lang: str) -> bool:
        return lang in ALL_LANGS

    async def score(self, audio: bytes, reference_text: str, lang: str) -> PronunciationResult:
        overall = 55 + _stable_uint(f"{lang}:{hashlib.sha256(audio).hexdigest()}") % 42
        words = [
            WordScore(
                word=word,
                score=float(40 + _stable_uint(f"{lang}:{word}") % 60),
                grade=grade_from_score(float(40 + _stable_uint(f"{lang}:{word}") % 60)),
                phonemes=[PhonemeFeedback("m", "m", True)],
            )
            for word in reference_text.split()
        ]
        return PronunciationResult(float(overall), grade_from_score(float(overall)), words)

    async def healthcheck(self) -> bool:
        return True


class ModelBackend:
    """wav2vec2 音素辨識 + GOP（參考 OpenPronounce 流程）。

    流程：espeak-ng 子程序產生參考音素序列 → wav2vec2 對輸入音檔做音素辨識 →
    逐音素 GOP 計分 → 彙整為整句與逐詞分數。於 T0.12 實測環境定案細節。
    """

    def __init__(self, impl: str = "wav2vec2-gop") -> None:
        self.name = impl
        self.models_dir = os.environ.get("MODELS_DIR", "/models")
        self._model: object | None = None

    def supports(self, lang: str) -> bool:
        return lang in ALL_LANGS

    def _espeak_phonemes(self, text: str, lang: str) -> list[str]:
        """以獨立程序呼叫 espeak-ng（GPL 隔離，ADR-002）。"""
        import subprocess

        proc = subprocess.run(
            ["espeak-ng", "-q", "--ipa", "-v", lang, text],
            capture_output=True,
            text=True,
            check=True,
        )
        return proc.stdout.split()

    def _load(self) -> object:
        if self._model is not None:
            return self._model
        try:
            from transformers import AutoModelForCTC, Wav2Vec2Processor  # noqa: PLC0415
        except ImportError as exc:  # pragma: no cover - 需 model extra
            raise RuntimeError("模型模式需要 pip install .[model]（torch/transformers）") from exc
        repo = "facebook/wav2vec2-lv-60-espeak-cv-ft"
        self._model = (
            Wav2Vec2Processor.from_pretrained(repo, cache_dir=self.models_dir),
            AutoModelForCTC.from_pretrained(repo, cache_dir=self.models_dir),
        )
        return self._model

    async def score(self, audio: bytes, reference_text: str, lang: str) -> PronunciationResult:
        self._load()  # pragma: no cover - 需 GPU 環境
        raise NotImplementedError("GOP 評分管線於 T0.12 實測環境定案")

    async def healthcheck(self) -> bool:
        try:
            self._load()
            return True
        except Exception:  # noqa: BLE001
            return False


def get_backend() -> PronounceBackend:
    profile = os.environ.get("INFERENCE_PROFILE", "mock")
    if profile == "mock":
        return MockBackend()
    return ModelBackend(os.environ.get("MODEL_IMPL", "wav2vec2-gop"))
