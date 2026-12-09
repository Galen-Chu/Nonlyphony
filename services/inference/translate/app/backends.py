"""translate 後端：mock（開發／測試）與模型（MADLAD-400／OPUS-MT）。

模型後端的推論相依（torch、transformers）只在 ``pip install .[model]`` 後可用，
並以延遲匯入隔離——mock 模式完全不需要它們（docs/06 §1）。
"""

from __future__ import annotations

import os
from typing import Protocol, runtime_checkable

TARGET_LANGS = frozenset({"en", "ja", "ko", "es", "fr", "de"})


class Unsupported(Exception):
    """語言對不受此模型支援。"""


@runtime_checkable
class TranslateBackend(Protocol):
    name: str

    async def translate(self, text: str, src: str, tgt: str, register: str) -> str: ...

    async def healthcheck(self) -> bool: ...


class MockBackend:
    name = "mock"

    async def translate(self, text: str, src: str, tgt: str, register: str) -> str:
        if tgt not in TARGET_LANGS or src == tgt:
            raise Unsupported(f"mock 不支援 {src}->{tgt}")
        return f"[mock:{src}->{tgt}:{register}] {text}"

    async def healthcheck(self) -> bool:
        return True


class ModelBackend:
    """MADLAD-400-3B 或 OPUS-MT（MODEL_IMPL 指定；checkpoint 由 MODELS_DIR 載入）。

    階段 0 實測（T0.12）時於 GPU 環境安裝 ``.[model]`` 後使用；
    mock 模式的行為測試見 tests/。
    """

    def __init__(self, impl: str = "madlad400-3b") -> None:
        if impl not in {"madlad400-3b", "madlad400-7b", "opus-mt"}:
            raise ValueError(f"未知 translate 實作：{impl}")
        self.name = impl
        self.models_dir = os.environ.get("MODELS_DIR", "/models")
        self._pipeline: object | None = None  # 延遲載入

    def _load(self) -> object:
        if self._pipeline is not None:
            return self._pipeline
        try:
            from transformers import AutoModelForSeq2SeqLM, AutoTokenizer  # noqa: PLC0415
        except ImportError as exc:  # pragma: no cover - 需 model extra
            raise RuntimeError(
                "模型模式需要 pip install .[model]（torch/transformers）"
            ) from exc
        checkpoint = {
            "madlad400-3b": "google/madlad400-3b-mt",
            "madlad400-7b": "google/madlad400-7b-mt",
            "opus-mt": None,  # 逐語言對：Helsinki-NLP/opus-mt-{src}-{tgt}
        }[self.name]
        if checkpoint is None:
            raise Unsupported("opus-mt 需依語言對載入 checkpoint（於 T0.12 實測定案）")
        tokenizer = AutoTokenizer.from_pretrained(checkpoint, cache_dir=self.models_dir)
        model = AutoModelForSeq2SeqLM.from_pretrained(checkpoint, cache_dir=self.models_dir)
        self._pipeline = (tokenizer, model)
        return self._pipeline

    async def translate(self, text: str, src: str, tgt: str, register: str) -> str:
        tokenizer, model = self._load()  # pragma: no cover - 需 GPU 環境
        import torch  # noqa: PLC0415

        inputs = tokenizer(f"<2{tgt}> {text}", return_tensors="pt")  # type: ignore[attr-defined]
        with torch.no_grad():
            outputs = model.generate(**inputs, max_new_tokens=256)  # type: ignore[attr-defined]
        return str(tokenizer.decode(outputs[0], skip_special_tokens=True))  # type: ignore[attr-defined]

    async def healthcheck(self) -> bool:
        try:
            self._load()
            return True
        except Exception:  # noqa: BLE001
            return False


def get_backend() -> TranslateBackend:
    profile = os.environ.get("INFERENCE_PROFILE", "mock")
    if profile == "mock":
        return MockBackend()
    return ModelBackend(os.environ.get("MODEL_IMPL", "madlad400-3b"))
