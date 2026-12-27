"""文字語言偵測的正式實作（FR-04、ADR-015）：文字種類判斷＋py3langid，行程內執行。"""

from __future__ import annotations

from functools import lru_cache
from typing import Any

# py3langid 代碼 → 本系統代碼；限定在支援語言內比較，避免誤判成其他語言
_LANG_CODES = {
    "en": "en",
    "ja": "ja",
    "ko": "ko",
    "es": "es",
    "fr": "fr",
    "de": "de",
    "zh": "zh-Hant",
}
# 低於此信心等同猜測（多為單字）：退回英文，由呼叫端請使用者確認
_MIN_CONFIDENCE = 0.5


@lru_cache(maxsize=1)
def _identifier() -> Any:
    """載入模型（約 0.4 秒，整個行程共用一份）。"""
    from py3langid.langid import MODEL_FILE, LanguageIdentifier

    identifier = LanguageIdentifier.from_model_file(MODEL_FILE, norm_probs=True)
    identifier.set_languages(list(_LANG_CODES))
    return identifier


def _detect_by_script(text: str) -> tuple[str, float] | None:
    """諺文、假名、漢字佔字母半數以上時直接判定；其餘回 None。"""
    letters = [ch for ch in text if ch.isalpha()]
    hangul = sum("가" <= ch <= "힣" for ch in letters)
    kana = sum("ぁ" <= ch <= "ヿ" for ch in letters)
    han = sum("一" <= ch <= "鿿" for ch in letters)
    if not letters or (hangul + kana + han) * 2 < len(letters):
        return None
    if hangul > kana + han:
        return "ko", 0.99
    if kana:
        return "ja", 0.99
    # 只有漢字時無法完全排除日文（如「営業中」），信心略低
    return "zh-Hant", 0.90


class Py3LangIdentifier:
    """中日韓以文字種類判定，其餘交給 py3langid。"""

    name = "py3langid"

    def __init__(self) -> None:
        _identifier()  # 啟動時載入，避免第一個請求等待

    async def detect(self, text: str) -> tuple[str, float]:
        if not text.strip():
            return "en", 0.0
        by_script = _detect_by_script(text)
        if by_script is not None:
            return by_script
        code, probability = _identifier().classify(text)
        confidence = round(float(probability), 4)
        if confidence < _MIN_CONFIDENCE:
            return "en", confidence
        return _LANG_CODES[code], confidence

    async def healthcheck(self) -> bool:
        return True
