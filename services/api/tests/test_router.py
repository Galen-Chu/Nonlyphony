"""T0.05：能力 Router（順序、逾時、切換、健康彙整）。"""

from __future__ import annotations

import asyncio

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
