"""T0.05：能力 Router（順序、逾時、切換、健康彙整）。"""

from __future__ import annotations

import asyncio
import json
from typing import Any

import pytest

from app.adapters.router import AdapterRouter, AllImplementationsFailedError


class FakeImpl:
    def __init__(self, name: str, *, fail: bool = False, delay: float = 0.0) -> None:
        self.name = name
        self.fail = fail
        self.delay = delay

    async def work(self) -> str:
        if self.delay:
            await asyncio.sleep(self.delay)
        if self.fail:
            raise RuntimeError(f"{self.name} exploded")
        return f"result-from-{self.name}"

    async def healthcheck(self) -> bool:
        return not self.fail


async def test_first_impl_used_when_healthy() -> None:
    router = AdapterRouter[FakeImpl]("t", [FakeImpl("a"), FakeImpl("b")], timeout_s=1)
    result, used = await router.execute(lambda i: i.work())
    assert result == "result-from-a"
    assert used == "a"


async def test_failover_on_exception() -> None:
    router: AdapterRouter[FakeImpl] = AdapterRouter(
        "t", [FakeImpl("a", fail=True), FakeImpl("b")], timeout_s=1
    )
    result, used = await router.execute(lambda i: i.work())
    assert used == "b"
    assert result == "result-from-b"


async def test_failover_on_timeout() -> None:
    router: AdapterRouter[FakeImpl] = AdapterRouter(
        "t", [FakeImpl("a", delay=0.5), FakeImpl("b")], timeout_s=0.05
    )
    _result, used = await router.execute(lambda i: i.work())
    assert used == "b"


async def test_all_failed_raises_with_causes() -> None:
    router: AdapterRouter[FakeImpl] = AdapterRouter(
        "t", [FakeImpl("a", fail=True), FakeImpl("b", fail=True)], timeout_s=1
    )
    with pytest.raises(AllImplementationsFailedError) as excinfo:
        await router.execute(lambda i: i.work())
    assert excinfo.value.capability == "t"
    assert set(excinfo.value.causes) == {"a", "b"}


async def test_capable_filter_skips_unsupported() -> None:
    router = AdapterRouter("t", [FakeImpl("a"), FakeImpl("b")], timeout_s=1)
    _result, used = await router.execute(lambda i: i.work(), capable=lambda i: i.name != "a")
    assert used == "b"


async def test_no_impls_rejected() -> None:
    with pytest.raises(ValueError):
        AdapterRouter("t", [], timeout_s=1)


async def test_health_aggregation_and_p95() -> None:
    ok = FakeImpl("ok")
    broken = FakeImpl("broken", fail=True)
    router: AdapterRouter[FakeImpl] = AdapterRouter("t", [ok, broken], timeout_s=1)
    await router.execute(lambda i: i.work())  # 記錄一次延遲
    health = await router.health()
    by_name = {h.implementation: h for h in health}
    assert by_name["ok"].healthy is True
    assert by_name["ok"].p95_ms is not None and by_name["ok"].p95_ms >= 0
    assert by_name["broken"].healthy is False
    assert all(h.capability == "t" for h in health)


async def test_build_routers_mock_profile() -> None:
    from app.adapters.router import build_routers
    from app.core.settings import Settings

    settings = Settings(inference_profile="mock", _env_file=None)  # type: ignore[call-arg]
    routers = build_routers(settings)
    assert set(routers) == {"translate", "lid", "llm", "tts", "asr", "pronounce"}
    tr = routers["translate"]
    result, used = await tr.execute(lambda i: i.translate("hi", "zh-Hant", "en"))
    assert used == "mock-translator"
    assert result


def _real_mode_routers(**overrides: str) -> dict[str, AdapterRouter[Any]]:
    from app.adapters.router import build_routers
    from app.core.settings import Settings

    settings = Settings(inference_profile="cpu", _env_file=None, **overrides)  # type: ignore[call-arg, arg-type]
    return build_routers(settings)


async def test_正式模式不使用_mock() -> None:
    routers = _real_mode_routers(translate_impls="", tts_impls="", asr_impls="")
    for capability in ("translate", "llm", "tts", "asr", "pronounce"):
        router = routers[capability]
        assert router.all_names() == ["unavailable"]
        assert not router.is_real()
        assert not (await router.health())[0].healthy
    with pytest.raises(AllImplementationsFailedError):
        await routers["pronounce"].execute(lambda i: i.score(b"x", "hi", "en"))
    with pytest.raises(RuntimeError):
        async for _ in routers["llm"].impls[0].stream("s", "u"):
            pass


def test_tts_主要與備援是不同服務() -> None:
    urls = [impl.base_url for impl in _real_mode_routers()["tts"].impls]
    assert urls == ["http://tts:8000", "http://tts-fallback:8000"]


async def test_asr_接到推論服務並轉換語言代碼() -> None:
    import httpx

    impl = _real_mode_routers()["asr"].impls[0]
    assert (impl.name, impl.base_url) == ("whisper", "http://asr:8000")

    def handler(request: httpx.Request) -> httpx.Response:
        assert request.url.path == "/infer"
        assert json.loads(request.content) == {"audio_b64": "YWJj"}
        return httpx.Response(200, json={"text": "你好", "lang": "zh", "confidence": 0.8})

    impl._client = httpx.AsyncClient(base_url=impl.base_url, transport=httpx.MockTransport(handler))
    assert await impl.transcribe(b"abc") == ("你好", "zh-Hant", 0.8)


def test_後台保存的實作已不存在時略過() -> None:
    from app.services.admin_settings import apply_implementations

    routers = _real_mode_routers()
    apply_implementations(routers, {"pronounce": ["mock-pronounce"], "tts": ["kokoro-82m"]})
    assert [i.name for i in routers["pronounce"].impls] == ["unavailable"]
    assert [i.name for i in routers["tts"].impls] == ["kokoro-82m"]
