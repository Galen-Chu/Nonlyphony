"""T1.05：拼音（FR-06）。"""

from __future__ import annotations

import pytest

from app.services.romanize import ipa_for, romanize, romanize_ja, romanize_ko


class TestJa:
    @pytest.mark.parametrize(
        ("text", "expected"),
        [
            ("こんにちは", "konnichiwa"),
            ("ありがとう", "arigatō"),
            ("さようなら", "sayōnara"),
            ("きって", "kitte"),  # 促音
            ("がっこう", "gakkō"),  # 促音＋長音
            ("しゅくだい", "shukudai"),  # 拗音
            ("ジャズ", "jazu"),  # 片假名
            ("チェック", "chekku"),
        ],
    )
    def test_kana(self, text: str, expected: str) -> None:
        assert romanize_ja(text) == expected

    def test_kanji_preserved(self) -> None:
        out = romanize_ja("今日はいい天気")
        assert "今日" in out and "天気" in out  # 漢字段落保留（形態分析器後續導入）

    def test_romanize_dispatch(self) -> None:
        assert romanize("こんにちは", "ja") == "konnichiwa"


class TestKo:
    @pytest.mark.parametrize(
        ("text", "expected"),
        [
            ("안녕하세요", "annyeonghaseyo"),
            ("감사합니다", "gamsahamnida"),
            ("김치", "gimchi"),  # RR：ㄱ 初聲＝g（gimchi，非慣用拼法 kimchi）
            ("한글", "hangeul"),
            ("한국어", "hangugeo"),
            ("부산", "busan"),
            ("대구", "daegu"),
            ("좋아요", "joayo"),  # ㅎ 終聲＋母音 → 消失
            ("좋다", "jota"),  # ㅎ 終聲＋ㄷ → ㅌ
            ("학교", "hakgyo"),  # 緊音化不反映於書寫（發音 [핵꾜]）
            ("같이", "gachi"),  # 顎音化：ㅅ＋이 → 치
            ("굳이", "guji"),  # 顎音化：ㄷ＋이 → 지
            ("신라", "silla"),  # ㄴ＋ㄹ → ll
            ("설날", "seollal"),  # 鼻音化＋ㄹ＋ㄴ → ll
            ("눈이", "nuni"),  # 連音
            ("음악", "eumak"),  # ㅁ 終聲連音
        ],
    )
    def test_revised_romanization(self, text: str, expected: str) -> None:
        assert romanize_ko(text) == expected

    def test_non_hangul_passthrough(self) -> None:
        assert romanize_ko("abc") == "abc"


class TestIpa:
    def test_unsupported_lang_none(self) -> None:
        assert romanize("hello", "en") is None

    def test_ipa_none_without_espeak(self, monkeypatch: pytest.MonkeyPatch) -> None:
        monkeypatch.setattr("app.services.romanize._espeak_available", lambda: False)
        assert ipa_for("hello", "en") is None

    def test_ipa_none_for_ja_ko(self) -> None:
        assert ipa_for("こんにちは", "ja") is None
