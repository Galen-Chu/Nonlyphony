"""asr 後端：mock 與 Whisper（faster-whisper）。"""

from __future__ import annotations

import os
from typing import Protocol, runtime_checkable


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
    """faster-whisper（CTranslate2）；模型大小與裝置於 T0.12 實測定案。"""

    def __init__(self, impl: str = "whisper") -> None:
        self.name = impl
        self.models_dir = os.environ.get("MODELS_DIR", "/models")
        self._model: object | None = None

    def _load(self) -> object:
        if self._model is not None:
            return self._model
        try:
            from faster_whisper import WhisperModel  # noqa: PLC0415
        except ImportError as exc:  # pragma: no cover - 需 model extra
            raise RuntimeError("模型模式需要 pip install .[model]（faster-whisper）") from exc
        self._model = WhisperModel("large-v3", download_root=self.models_dir)
        return self._model

    async def transcribe(self, audio: bytes) -> tuple[str, str, float]:
        import io

        model = self._load()  # pragma: no cover - 需 GPU 環境
        segments, info = model.transcribe(io.BytesIO(audio))  # type: ignore[attr-defined]
        text = " ".join(s.text for s in segments).strip()
        return text, info.language, float(info.language_probability)

    async def healthcheck(self) -> bool:
        try:
            self._load()
            return True
        except Exception:  # noqa: BLE001
            return False


def get_backend() -> ASRBackend:
    profile = os.environ.get("INFERENCE_PROFILE", "mock")
    if profile == "mock":
        return MockBackend()
    return ModelBackend(os.environ.get("MODEL_IMPL", "whisper"))
