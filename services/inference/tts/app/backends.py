"""tts 後端：mock 與模型（Qwen3-TTS／Kokoro-82M）。"""

from __future__ import annotations

import os
from typing import Protocol, runtime_checkable

KOKORO_LANGS = frozenset({"en", "ja", "es", "fr"})  # 備援模型支援語言（docs/06 §3）
ALL_LANGS = frozenset({"en", "ja", "ko", "es", "fr", "de"})


@runtime_checkable
class TTSBackend(Protocol):
    name: str

    def supports(self, lang: str) -> bool: ...

    async def synthesize(self, text: str, lang: str, voice: str, speed: float) -> bytes: ...

    async def healthcheck(self) -> bool: ...


def _silent_mp3(frames: int) -> bytes:
    """靜音 MPEG-1 Layer III（128 kbps、44.1 kHz、每框 417 bytes）。"""
    out = bytearray()
    for _ in range(frames):
        out += b"\xff\xfb\x90\x00" + b"\x00" * 413
    return bytes(out)


class MockBackend:
    name = "mock"

    def supports(self, lang: str) -> bool:
        return lang in ALL_LANGS

    async def synthesize(self, text: str, lang: str, voice: str, speed: float) -> bytes:
        frames = max(5, int(len(text) * 2 * speed))
        return _silent_mp3(frames)

    async def healthcheck(self) -> bool:
        return True


class ModelBackend:
    """Qwen3-TTS 或 Kokoro-82M（MODEL_IMPL 指定；T0.12 實測後定案載入細節）。"""

    def __init__(self, impl: str = "qwen3-tts-0.6b") -> None:
        if impl not in {"qwen3-tts-0.6b", "qwen3-tts-1.7b", "kokoro-82m"}:
            raise ValueError(f"未知 tts 實作：{impl}")
        self.name = impl
        self.models_dir = os.environ.get("MODELS_DIR", "/models")
        self._model: object | None = None

    def supports(self, lang: str) -> bool:
        if self.name.startswith("qwen3"):
            return lang in ALL_LANGS
        return lang in KOKORO_LANGS

    def _load(self) -> object:
        if self._model is not None:
            return self._model
        try:
            from transformers import AutoModelForTextToWaveform  # noqa: PLC0415
        except ImportError as exc:  # pragma: no cover - 需 model extra
            raise RuntimeError("模型模式需要 pip install .[model]（torch/transformers）") from exc
        repo = {"kokoro-82m": "hexgrad/Kokoro-82M"}.get(self.name, "Qwen/Qwen3-TTS-0.6B")
        self._model = AutoModelForTextToWaveform.from_pretrained(repo, cache_dir=self.models_dir)
        return self._model

    async def synthesize(self, text: str, lang: str, voice: str, speed: float) -> bytes:
        model = self._load()  # pragma: no cover - 需 GPU 環境
        raise NotImplementedError(
            f"{self.name} 的合成管線於 T0.12 實測環境定案（model={type(model).__name__}）"
        )

    async def healthcheck(self) -> bool:
        try:
            self._load()
            return True
        except Exception:  # noqa: BLE001
            return False


def get_backend() -> TTSBackend:
    profile = os.environ.get("INFERENCE_PROFILE", "mock")
    if profile == "mock":
        return MockBackend()
    return ModelBackend(os.environ.get("MODEL_IMPL", "qwen3-tts-0.6b"))
