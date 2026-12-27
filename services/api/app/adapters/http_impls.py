"""HTTP 實作：呼叫各推論服務容器（T0.06–T0.10，介面見各服務 README 的 /infer 契約）。

推論服務只在內網監聽（NFR-08）；僅 api 可呼叫。音檔以 base64 包在 JSON 中傳遞。
"""

from __future__ import annotations

import base64
import json
from collections.abc import AsyncIterator
from typing import Any

import httpx

from app.adapters.base import (
    PhonemeFeedback,
    PronunciationResult,
    Register,
    WordScore,
)


class _HttpClientMixin:
    def __init__(self, name: str, base_url: str) -> None:
        self.name = name
        self.base_url = base_url.rstrip("/")
        self._client: httpx.AsyncClient | None = None

    def client(self) -> httpx.AsyncClient:
        if self._client is None or self._client.is_closed:
            self._client = httpx.AsyncClient(base_url=self.base_url, timeout=30.0)
        return self._client

    async def aclose(self) -> None:
        if self._client is not None and not self._client.is_closed:
            await self._client.aclose()

    async def healthcheck(self) -> bool:
        try:
            resp = await self.client().get("/health")
            return resp.status_code == 200
        except httpx.HTTPError:
            return False


class HttpTranslator(_HttpClientMixin):
    async def translate(self, text: str, src: str, tgt: str, register: Register = "neutral") -> str:
        resp = await self.client().post(
            "/infer", json={"text": text, "src": src, "tgt": tgt, "register": register}
        )
        resp.raise_for_status()
        text_out: str = resp.json()["text"]
        return text_out

    def supports(self, src: str, tgt: str) -> bool:
        return True  # 語言支援由推論服務端判斷並以錯誤回報


class HttpTTS(_HttpClientMixin):
    async def synthesize(self, text: str, lang: str, voice: str, speed: float) -> bytes:
        resp = await self.client().post(
            "/infer", json={"text": text, "lang": lang, "voice": voice, "speed": speed}
        )
        resp.raise_for_status()
        return resp.content  # audio/mpeg

    def supports(self, lang: str) -> bool:
        return True


class HttpASR(_HttpClientMixin):
    async def transcribe(self, audio: bytes) -> tuple[str, str, float]:
        audio_b64 = base64.b64encode(audio).decode()
        resp = await self.client().post("/infer", json={"audio_b64": audio_b64})
        resp.raise_for_status()
        data = resp.json()
        # Whisper 不分繁簡，一律回 zh；本系統只用 zh-Hant
        lang = "zh-Hant" if data["lang"] == "zh" else data["lang"]
        return data["text"], lang, data["confidence"]


class HttpPronunciationScorer(_HttpClientMixin):
    async def score(self, audio: bytes, reference_text: str, lang: str) -> PronunciationResult:
        audio_b64 = base64.b64encode(audio).decode()
        resp = await self.client().post(
            "/infer",
            json={"audio_b64": audio_b64, "reference_text": reference_text, "lang": lang},
        )
        resp.raise_for_status()
        data = resp.json()
        words = [
            WordScore(
                word=w["word"],
                score=float(w["score"]),
                grade=w["grade"],
                phonemes=[PhonemeFeedback(**p) for p in w.get("phonemes", [])],
            )
            for w in data["words"]
        ]
        return PronunciationResult(
            score=float(data.get("score", 0.0)),
            grade=data["grade"],
            words=words,
        )


class HttpLLM(_HttpClientMixin):
    async def complete_json(self, system: str, user: str, schema: dict[str, Any]) -> dict[str, Any]:
        payload = {"system": system, "user": user, "schema": schema}
        resp = await self.client().post("/infer", json=payload)
        resp.raise_for_status()
        result: dict[str, Any] = resp.json()["json"]
        return result

    def stream(self, system: str, user: str) -> AsyncIterator[str]:
        return self._stream(system, user)

    async def _stream(self, system: str, user: str) -> AsyncIterator[str]:
        payload = {"system": system, "user": user}
        async with self.client().stream("POST", "/stream", json=payload) as resp:
            resp.raise_for_status()
            async for line in resp.aiter_lines():
                if not line.startswith("data:"):
                    continue
                body = line.removeprefix("data:").strip()
                if body == "[DONE]":
                    break
                try:
                    yield json.loads(body)["delta"]
                except (json.JSONDecodeError, KeyError):
                    continue
