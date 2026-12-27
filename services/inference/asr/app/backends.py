"""asr 後端：mock 與 Whisper（faster-whisper）。"""

from __future__ import annotations

import asyncio
import logging
import os
import threading
from typing import Protocol, runtime_checkable

logger = logging.getLogger("nonlyphony.inference.asr")


@runtime_checkable
class ASRBackend(Protocol):
    name: str

    async def transcribe(self, audio: bytes) -> tuple[str, str, float]: ...

    async def healthcheck(self) -> bool: ...


class MockBackend:
    name = "mock"

    async def transcribe(self, audio: bytes) -> tuple[str, str, float]:
        return f"[mock-asr] {len(audio)} bytes", "en", 0.9

    async def healthcheck(self) -> bool:
        return True


class ModelBackend:
    """faster-whisper（CTranslate2）；模型大小由 WHISPER_MODEL 指定。

    載入與辨識都在執行緒中進行，期間 /health 仍可回應。"""

    def __init__(self, impl: str = "whisper") -> None:
        self.name = impl
        self.models_dir = os.environ.get("MODELS_DIR", "/models")
        self._model: object | None = None
        self._load_lock = threading.Lock()

    def _load(self) -> object:
        with self._load_lock:
            if self._model is None:
                try:
                    from faster_whisper import WhisperModel
                except ImportError as exc:  # pragma: no cover - 需 model extra
                    raise RuntimeError(
                        "模型模式需要 pip install .[model]（faster-whisper）"
                    ) from exc
                size = os.environ.get("WHISPER_MODEL") or "large-v3"
                self._model = WhisperModel(size, download_root=self.models_dir)
            return self._model

    async def warm_up(self) -> None:
        """啟動時先載入模型，避免第一個請求等待下載而逾時；失敗時留待下次請求重試。"""
        try:
            await asyncio.to_thread(self._load)
        except Exception:
            logger.exception("Whisper 載入失敗")

    def _transcribe(self, audio: bytes) -> tuple[str, str, float]:
        import io

        model = self._load()
        segments, info = model.transcribe(io.BytesIO(audio))  # type: ignore[attr-defined]
        text = " ".join(s.text.strip() for s in segments)
        return text, info.language, float(info.language_probability)

    async def transcribe(self, audio: bytes) -> tuple[str, str, float]:
        return await asyncio.to_thread(self._transcribe, audio)

    async def healthcheck(self) -> bool:
        return self._model is not None


def get_backend() -> ASRBackend:
    profile = os.environ.get("INFERENCE_PROFILE", "mock")
    if profile == "mock":
        return MockBackend()
    return ModelBackend(os.environ.get("MODEL_IMPL", "whisper"))
