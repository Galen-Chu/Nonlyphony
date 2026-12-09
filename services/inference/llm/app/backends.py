"""llm 後端：mock 與開源 LLM（Qwen 系列，JSON 輸出）。

提示詞範本（contrast／tutor）見 docs/05 §4；本服務只提供原始能力，
範本組裝在 services/api 業務層。
"""

from __future__ import annotations

import os
from collections.abc import AsyncIterator
from typing import Any, Protocol, runtime_checkable


@runtime_checkable
class LLMBackend(Protocol):
    name: str

    async def complete_json(self, system: str, user: str, schema: dict[str, Any]) -> dict[str, Any]: ...

    def stream(self, system: str, user: str) -> AsyncIterator[str]: ...

    async def healthcheck(self) -> bool: ...


def synthesize_from_schema(schema: dict[str, Any], depth: int = 0) -> Any:
    """由 JSON Schema 合成最小合法實例（與 services/api mock 相同策略）。"""
    if depth > 12:
        raise ValueError("schema 太深，疑似循環")
    if "const" in schema:
        return schema["const"]
    if "enum" in schema:
        return schema["enum"][0]
    if "anyOf" in schema:
        return synthesize_from_schema(schema["anyOf"][0], depth + 1)
    if "oneOf" in schema:
        return synthesize_from_schema(schema["oneOf"][0], depth + 1)
    if "type" in schema:
        types = schema["type"] if isinstance(schema["type"], list) else [schema["type"]]
        chosen = next((t for t in types if t != "null"), "object")
        return _typed(chosen, schema, depth)
    if "properties" in schema or "required" in schema:
        return {
            key: synthesize_from_schema(schema.get("properties", {}).get(key, {}), depth + 1)
            for key in schema.get("required", [])
        }
    return None


def _typed(chosen: str, schema: dict[str, Any], depth: int) -> Any:
    if chosen == "object":
        return {
            key: synthesize_from_schema(schema.get("properties", {}).get(key, {}), depth + 1)
            for key in schema.get("required", [])
        }
    if chosen == "array":
        return [synthesize_from_schema(schema.get("items", {}), depth + 1)]
    if chosen == "string":
        fmt = schema.get("format")
        if fmt == "uuid":
            return "00000000-0000-0000-0000-000000000000"
        if fmt == "date-time":
            return "2026-01-01T00:00:00Z"
        return "mock"
    if chosen == "integer":
        return int(schema.get("minimum", 0))
    if chosen == "number":
        return float(schema.get("minimum", 0))
    if chosen == "boolean":
        return True
    return None


class MockBackend:
    name = "mock"

    async def complete_json(self, system: str, user: str, schema: dict[str, Any]) -> dict[str, Any]:
        synthesized = synthesize_from_schema(schema)
        if isinstance(synthesized, dict):
            return synthesized
        return {"value": synthesized}

    def stream(self, system: str, user: str) -> AsyncIterator[str]:
        return self._stream(user)

    async def _stream(self, user: str) -> AsyncIterator[str]:
        for word in f"[mock-llm] {user}".split(" "):
            yield word + " "

    async def healthcheck(self) -> bool:
        return True


class ModelBackend:
    """Apache 2.0 開源 LLM（如 Qwen 系列）；LLM_MODEL 環境變數指定。

    於 T0.12 實測後定案推論框架（vLLM／transformers）與量化設定。
    JSON 輸出以 response_format／guided decoding 保證符合 schema。
    """

    def __init__(self, impl: str = "qwen") -> None:
        self.name = impl
        self.models_dir = os.environ.get("MODELS_DIR", "/models")
        self._model: object | None = None

    def _load(self) -> object:
        if self._model is not None:
            return self._model
        try:
            from transformers import AutoModelForCausalLM, AutoTokenizer  # noqa: PLC0415
        except ImportError as exc:  # pragma: no cover - 需 model extra
            raise RuntimeError("模型模式需要 pip install .[model]（torch/transformers）") from exc
        repo = os.environ.get("LLM_MODEL", "Qwen/Qwen3-8B")
        self._model = (
            AutoTokenizer.from_pretrained(repo, cache_dir=self.models_dir),
            AutoModelForCausalLM.from_pretrained(repo, cache_dir=self.models_dir),
        )
        return self._model

    async def complete_json(self, system: str, user: str, schema: dict[str, Any]) -> dict[str, Any]:
        self._load()  # pragma: no cover - 需 GPU 環境
        raise NotImplementedError("guided decoding 於 T0.12 實測環境定案")

    def stream(self, system: str, user: str) -> AsyncIterator[str]:
        return self._stream(system, user)

    async def _stream(self, system: str, user: str) -> AsyncIterator[str]:  # pragma: no cover
        raise NotImplementedError("串流於 T0.12 實測環境定案")

    async def healthcheck(self) -> bool:
        try:
            self._load()
            return True
        except Exception:  # noqa: BLE001
            return False


def get_backend() -> LLMBackend:
    profile = os.environ.get("INFERENCE_PROFILE", "mock")
    if profile == "mock":
        return MockBackend()
    return ModelBackend(os.environ.get("MODEL_IMPL", "qwen"))
