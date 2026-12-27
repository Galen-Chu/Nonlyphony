"""FR-04：文字語言偵測（文字種類判斷＋py3langid）。"""

from __future__ import annotations

import json
from pathlib import Path

import pytest

from app.adapters.lid_impls import Py3LangIdentifier
from app.adapters.router import build_routers
from app.core.settings import Settings

TESTSET = Path(__file__).resolve().parents[3] / "data" / "eval" / "mt-testset.jsonl"


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ("謝謝", "zh-Hant"),
        ("我想喝 coffee", "zh-Hant"),
        ("お茶", "ja"),
        ("ありがとう OK", "ja"),
        ("안녕", "ko"),
        ("I love this café", "en"),
        ("I want to eat 寿司 tonight", "en"),
        ("Hola, buenos dias", "es"),
        ("Me gustaría un café", "es"),
        ("Bonjour, je voudrais un pain", "fr"),
        ("Guten Morgen, wie geht es Ihnen", "de"),
    ],
)
async def test_各語言與混用文字(text: str, expected: str) -> None:
    assert (await Py3LangIdentifier().detect(text))[0] == expected


@pytest.mark.parametrize("text", ["", "  ", "12345", "!!!", "😀", "Hello", "OK"])
async def test_無法判斷時退回英文且信心不足(text: str) -> None:
    lang, confidence = await Py3LangIdentifier().detect(text)
    assert lang == "en"
    assert confidence < 0.8  # 端點據此要求使用者確認（FR-04.AC-3）


async def test_評估集正確率() -> None:
    pairs: list[tuple[str, str]] = []
    for line in TESTSET.read_text(encoding="utf-8").splitlines():
        if line.strip():
            row = json.loads(line)
            pairs += [(row["src_lang"], row["src"]), *row["ref"].items()]
    lid = Py3LangIdentifier()
    wrong = [(lang, text) for lang, text in pairs if (await lid.detect(text))[0] != lang]
    assert len(pairs) >= 600  # 防止評估集讀取失敗仍通過
    assert len(wrong) / len(pairs) <= 0.02, wrong


@pytest.mark.parametrize("profile", ["mock", "cpu"])
def test_所有模式都優先使用正式實作(profile: str) -> None:
    settings = Settings(inference_profile=profile, _env_file=None)  # type: ignore[call-arg]
    assert build_routers(settings)["lid"].all_names() == ["py3langid", "mock-lid"]
