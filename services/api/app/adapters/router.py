"""能力 Router：依設定順序嘗試實作，失敗或逾時自動切換下一個（NFR-05、ADR-005）。

逾時值由設定檔提供（docs/01 前言）：translate 8s、tts 5s、pronounce 6s、llm 首字 3s。
``llm_first_token_timeout_s`` 於串流端點（T1.07/T1.10）以首字逾時的形式套用；
``complete_json`` 於階段 0 先以同一逾時約束整體呼叫。
"""

from __future__ import annotations

import asyncio
import time
from collections import deque
from collections.abc import AsyncIterator, Awaitable, Callable, Sequence
from dataclasses import dataclass
from typing import Any, TypeVar

ImplT = TypeVar("ImplT")
ResultT = TypeVar("ResultT")


class AllImplementationsFailedError(Exception):
    """所有實作皆失敗或逾時。"""

    def __init__(self, capability: str, causes: dict[str, str]) -> None:
        self.capability = capability
        self.causes = causes
        detail = "; ".join(f"{name}: {reason}" for name, reason in causes.items())
        super().__init__(f"capability {capability} 的全部實作失敗：{detail}")


@dataclass(frozen=True)
class ImplHealth:
    capability: str
    implementation: str
    healthy: bool
    p95_ms: int | None


class UnavailableImpl:
    """正式模式下未設定模型的能力：一律失敗，不以假結果頂替（ADR-019）。"""

    name = "unavailable"

    def supports(self, *_langs: str) -> bool:
        return False

    async def _fail(self, *_args: Any, **_kwargs: Any) -> Any:
        raise RuntimeError("此能力未設定模型")

    translate = complete_json = synthesize = transcribe = score = _fail

    async def stream(self, _system: str, _user: str) -> AsyncIterator[str]:
        raise RuntimeError("此能力未設定模型")
        yield ""  # 使本方法成為非同步產生器

    async def healthcheck(self) -> bool:
        return False


class AdapterRouter[ImplT]:
    """單一能力的實作路由器。"""

    def __init__(
        self,
        capability: str,
        impls: Sequence[ImplT],
        timeout_s: float,
        latency_window: int = 50,
    ) -> None:
        if not impls:
            raise ValueError(f"capability {capability} 至少需要一個實作")
        self.capability = capability
        self._all_impls = list(impls)  # 完整清單（含被後台停用的實作，供重新啟用）
        self.impls = list(impls)
        self.timeout_s = timeout_s
        self._latencies: dict[str, deque[float]] = {
            getattr(i, "name", str(i)): deque(maxlen=latency_window) for i in impls
        }

    async def execute(
        self,
        op: Callable[[ImplT], Awaitable[ResultT]],
        *,
        capable: Callable[[ImplT], bool] | None = None,
    ) -> tuple[ResultT, str]:
        """依序嘗試各實作；回傳 (結果, 實作名稱)。

        任一實作例外或逾時即切換下一個；全部失敗拋出 AllImplementationsFailedError。
        """
        causes: dict[str, str] = {}
        for impl in self.impls:
            name = getattr(impl, "name", str(impl))
            if capable is not None and not capable(impl):
                continue
            started = time.monotonic()
            try:
                result = await asyncio.wait_for(op(impl), timeout=self.timeout_s)
            except TimeoutError:
                causes[name] = f"timeout after {self.timeout_s}s"
                continue
            except Exception as exc:
                causes[name] = f"{type(exc).__name__}: {exc}"
                continue
            self._latencies[name].append(time.monotonic() - started)
            return result, name
        raise AllImplementationsFailedError(self.capability, causes)

    def all_names(self) -> list[str]:
        """完整實作清單（含被後台停用者，供重新啟用與後台驗證）。"""
        return [getattr(i, "name", str(i)) for i in self._all_impls]

    def is_real(self) -> bool:
        """目前啟用的實作中是否有真實模型（排除 mock 與未設定的佔位）。"""
        return any(
            not isinstance(i, UnavailableImpl)
            and not getattr(i, "name", str(i)).startswith("mock-")
            for i in self.impls
        )

    def reorder(self, impl_names: Sequence[str]) -> None:
        """FR-23.AC-3：以名稱清單重排並啟用實作（未列入＝停用）。

        自完整清單挑選（停用者可重新啟用）；至少須命中一個（Router
        不可沒有實作）；未知名稱直接忽略（API 層負責先驗證）。
        """
        by_name = {getattr(i, "name", str(i)): i for i in self._all_impls}
        ordered = [by_name[n] for n in impl_names if n in by_name]
        if not ordered:
            raise ValueError(f"capability {self.capability} 至少需要一個有效實作")
        self.impls = ordered

    def p95_ms(self, impl: ImplT) -> int | None:
        name = getattr(impl, "name", str(impl))
        samples = sorted(self._latencies[name])
        if not samples:
            return None
        return int(samples[max(0, round(0.95 * (len(samples) - 1)))] * 1000)

    async def health(self) -> list[ImplHealth]:
        """各實作健康狀態與 P95 延遲（/v1/admin/health 用）。"""
        results: list[ImplHealth] = []
        for impl in self.impls:
            name = getattr(impl, "name", str(impl))
            check = getattr(impl, "healthcheck", None)
            healthy = False
            if callable(check):
                try:
                    healthy = bool(await asyncio.wait_for(check(), timeout=self.timeout_s))
                except (TimeoutError, Exception):
                    healthy = False
            results.append(ImplHealth(self.capability, name, healthy, self.p95_ms(impl)))
        return results


# 主要與備援模型各跑一個容器，其中一個故障時另一個才接得上
_TTS_URLS = {"kokoro-82m": "http://tts-fallback:8000"}


def build_routers(settings: Any) -> dict[str, AdapterRouter[Any]]:
    """依設定組立各能力的 Router（實作清單 → mock 或 HTTP 實作）。

    只有 mock 模式使用假實作；正式模式未設定模型的能力回報無法使用（ADR-019）。
    """
    from app.adapters import http_impls, lid_impls, mock_impls

    profile = settings.inference_profile

    def impls_for(capability: str, mock_factory: Any, http_factory: Any) -> list[Any]:
        if profile == "mock":
            return [mock_factory()]
        names = getattr(settings, capability, "")
        out: list[Any] = []
        for n in filter(None, (s.strip() for s in names.split(","))):
            out.append(http_factory(n))
        return out or [UnavailableImpl()]

    return {
        "translate": AdapterRouter(
            "translate",
            impls_for(
                "translate_impls",
                mock_impls.MockTranslator,
                lambda n: http_impls.HttpTranslator(n, "http://translate:8000"),
            ),
            timeout_s=settings.translate_timeout_s,
        ),
        "lid": AdapterRouter(
            "lid",
            # 行程內函式庫、不需推論服務，所有模式都用正式實作；規則法為備援
            [lid_impls.Py3LangIdentifier(), mock_impls.MockLanguageIdentifier()],
            timeout_s=settings.translate_timeout_s,
        ),
        "llm": AdapterRouter(
            "llm",
            impls_for(
                "llm_model",
                mock_impls.MockLLM,
                lambda n: http_impls.HttpLLM(n, "http://llm:8000"),
            ),
            timeout_s=settings.llm_first_token_timeout_s,
        ),
        "tts": AdapterRouter(
            "tts",
            impls_for(
                "tts_impls",
                mock_impls.MockTTS,
                lambda n: http_impls.HttpTTS(n, _TTS_URLS.get(n, "http://tts:8000")),
            ),
            timeout_s=settings.tts_timeout_s,
        ),
        "asr": AdapterRouter(
            "asr",
            impls_for(
                "asr_impls",
                mock_impls.MockASR,
                lambda n: http_impls.HttpASR(n, "http://asr:8000"),
            ),
            timeout_s=settings.asr_timeout_s,
        ),
        "pronounce": AdapterRouter(
            "pronounce",
            impls_for(
                "pronounce_impls",
                mock_impls.MockPronunciationScorer,
                lambda n: http_impls.HttpPronunciationScorer(n, "http://pronounce:8000"),
            ),
            timeout_s=settings.pronounce_timeout_s,
        ),
    }
