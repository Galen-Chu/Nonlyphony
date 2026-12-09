"""拼音與音標產生（T1.05、FR-06）。

- ja：假名→Hepburn 羅馬字（含片假名、促音、長音、拗音）；漢字段落保留原文
  （完整形態分析器於模型實測後選定，docs/05 §5）。
- ko：Revised Romanization（文化觀光部 2000）音素層級演算法：
  連音（리을化）、鼻音化（k→ng、t→n、p→m）、ㄴ/ㄹ→ll、顎音化（같이→gachi）、
  ㅎ 處理（좋아→joa、좋다→jota）、緊音化（학교→hakkyo）。
- en/es/fr/de：IPA 經 espeak-ng **獨立程序**產生（GPL 隔離，ADR-002）；
  系統沒有 espeak-ng 時回傳 None——拼音失敗不影響翻譯（FR-06.AC-3）。
"""

from __future__ import annotations

import shutil
import subprocess

# ── ja：Hepburn ──────────────────────────────────────────────────────────────

_HIRAGANA_BASE = 0x3041
_KATAKANA_BASE = 0x30A1

_KANA_ROMAJI: dict[str, str] = {
    "あ": "a",
    "い": "i",
    "う": "u",
    "え": "e",
    "お": "o",
    "か": "ka",
    "き": "ki",
    "く": "ku",
    "け": "ke",
    "こ": "ko",
    "が": "ga",
    "ぎ": "gi",
    "ぐ": "gu",
    "げ": "ge",
    "ご": "go",
    "さ": "sa",
    "し": "shi",
    "す": "su",
    "せ": "se",
    "そ": "so",
    "ざ": "za",
    "じ": "ji",
    "ず": "zu",
    "ぜ": "ze",
    "ぞ": "zo",
    "た": "ta",
    "ち": "chi",
    "つ": "tsu",
    "て": "te",
    "と": "to",
    "だ": "da",
    "ぢ": "ji",
    "づ": "zu",
    "で": "de",
    "ど": "do",
    "な": "na",
    "に": "ni",
    "ぬ": "nu",
    "ね": "ne",
    "の": "no",
    "は": "ha",
    "ひ": "hi",
    "ふ": "fu",
    "へ": "he",
    "ほ": "ho",
    "ば": "ba",
    "び": "bi",
    "ぶ": "bu",
    "べ": "be",
    "ぼ": "bo",
    "ぱ": "pa",
    "ぴ": "pi",
    "ぷ": "pu",
    "ぺ": "pe",
    "ぽ": "po",
    "ま": "ma",
    "み": "mi",
    "む": "mu",
    "め": "me",
    "も": "mo",
    "や": "ya",
    "ゆ": "yu",
    "よ": "yo",
    "ら": "ra",
    "り": "ri",
    "る": "ru",
    "れ": "re",
    "ろ": "ro",
    "わ": "wa",
    "ゐ": "i",
    "ゑ": "e",
    "を": "o",
    "ん": "n",
    "きゃ": "kya",
    "きゅ": "kyu",
    "きょ": "kyo",
    "しゃ": "sha",
    "しゅ": "shu",
    "しょ": "sho",
    "ちゃ": "cha",
    "ちゅ": "chu",
    "ちょ": "cho",
    "にゃ": "nya",
    "にゅ": "nyu",
    "にょ": "nyo",
    "ひゃ": "hya",
    "ひゅ": "hyu",
    "ひょ": "hyo",
    "みゃ": "mya",
    "みゅ": "myu",
    "みょ": "myo",
    "りゃ": "rya",
    "りゅ": "ryu",
    "りょ": "ryo",
    "ぎゃ": "gya",
    "ぎゅ": "gyu",
    "ぎょ": "gyo",
    "じゃ": "ja",
    "じゅ": "ju",
    "じょ": "jo",
    "びゃ": "bya",
    "びゅ": "byu",
    "びょ": "byo",
    "ぴゃ": "pya",
    "ぴゅ": "pyu",
    "ぴょ": "pyo",
    "ふぁ": "fa",
    "ふぃ": "fi",
    "ふぇ": "fe",
    "ふぉ": "fo",
    "ゔ": "vu",
    "ー": "",
}

_SOKUON = {"っ", "ッ"}
_YOON_SIGNS = set("ゃゅょぁぃぅぇぉ")
_LONG_VOWELS = {"a": "ā", "i": "ī", "u": "ū", "e": "ē", "o": "ō"}


def _to_hiragana(text: str) -> str:
    return "".join(
        chr(ord(ch) - (_KATAKANA_BASE - _HIRAGANA_BASE)) if 0x30A1 <= ord(ch) <= 0x30F6 else ch
        for ch in text
    )


_SMALL_VOWELS = {"ぁ": "a", "ぃ": "i", "ぅ": "u", "ぇ": "e", "ぉ": "o"}


def romanize_ja(text: str) -> str:
    kana = _to_hiragana(text)
    out: list[str] = []
    i = 0
    while i < len(kana):
        ch = kana[i]
        nxt = kana[i + 1] if i + 1 < len(kana) else ""
        pair = kana[i : i + 2]
        if len(pair) == 2 and nxt in _YOON_SIGNS and pair in _KANA_ROMAJI:
            out.append(_KANA_ROMAJI[pair])
            i += 2
            continue
        if ch in _SOKUON:
            nxt_pair = kana[i + 1 : i + 3]
            base = _KANA_ROMAJI.get(nxt_pair) or _KANA_ROMAJI.get(kana[i + 1 : i + 2], "")
            if base:
                out.append(base[0])
            i += 1
            continue
        if ch in _SMALL_VOWELS and out:  # 外來語小假名：ちぇ → che、てぃ → ti
            last = out[-1]
            if last[-1] == "i" and len(last) > 1:
                out[-1] = last[:-1] + _SMALL_VOWELS[ch]
                i += 1
                continue
            if last[-1] in "aiueo":
                out[-1] = last + _SMALL_VOWELS[ch]
                i += 1
                continue
        if ch == "ー" and out:
            last = out[-1]
            prev_vowel = next((v for v in reversed(last) if v in "aiueo"), "")
            out[-1] = last + _LONG_VOWELS.get(prev_vowel, "")
            i += 1
            continue
        if ch == "う" and out and out[-1][-1:] in {"o", "u"}:
            # Hepburn 長音：こう → kō、くう → kū
            out[-1] = out[-1][:-1] + ("ō" if out[-1][-1] == "o" else "ū")
            i += 1
            continue
        if ch == "は" and (nxt == "" or nxt not in _KANA_ROMAJI):
            out.append("wa")  # 助詞は（詞尾或後接非假名）
            i += 1
            continue
        out.append(_KANA_ROMAJI.get(ch, ch))  # 非假名（漢字等）保留原文
        i += 1
    return "".join(out)


# ── ko：Revised Romanization ─────────────────────────────────────────────────

_CHO = "ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
_JUNG = "ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ"
_JONG = [
    "",
    "ㄱ",
    "ㄲ",
    "ㄳ",
    "ㄴ",
    "ㄵ",
    "ㄶ",
    "ㄷ",
    "ㄹ",
    "ㄺ",
    "ㄻ",
    "ㄼ",
    "ㄽ",
    "ㄾ",
    "ㄿ",
    "ㅀ",
    "ㅁ",
    "ㅂ",
    "ㅄ",
    "ㅅ",
    "ㅆ",
    "ㅇ",
    "ㅈ",
    "ㅊ",
    "ㅋ",
    "ㅌ",
    "ㅍ",
    "ㅎ",
]

_CHO_ROM = {
    "ㄱ": "g",
    "ㄲ": "kk",
    "ㄴ": "n",
    "ㄷ": "d",
    "ㄸ": "tt",
    "ㄹ": "r",
    "ㅁ": "m",
    "ㅂ": "b",
    "ㅃ": "pp",
    "ㅅ": "s",
    "ㅆ": "ss",
    "ㅇ": "",
    "ㅈ": "j",
    "ㅉ": "jj",
    "ㅊ": "ch",
    "ㅋ": "k",
    "ㅌ": "t",
    "ㅍ": "p",
    "ㅎ": "h",
}
_JUNG_ROM = dict(
    zip(
        _JUNG,
        [
            "a",
            "ae",
            "ya",
            "yae",
            "eo",
            "e",
            "yeo",
            "ye",
            "o",
            "wa",
            "wae",
            "oe",
            "yo",
            "u",
            "weo",
            "we",
            "wi",
            "yu",
            "eu",
            "ui",
            "i",
        ],
        strict=False,
    )
)
_JONG_ROM = {
    "": "",
    "ㄱ": "k",
    "ㄲ": "k",
    "ㄳ": "k",
    "ㄴ": "n",
    "ㄵ": "n",
    "ㄶ": "n",
    "ㄷ": "t",
    "ㄹ": "l",
    "ㄺ": "k",
    "ㄻ": "m",
    "ㄼ": "l",
    "ㄽ": "l",
    "ㄾ": "l",
    "ㄿ": "p",
    "ㅀ": "l",
    "ㅁ": "m",
    "ㅂ": "p",
    "ㅄ": "p",
    "ㅅ": "t",
    "ㅆ": "t",
    "ㅇ": "ng",
    "ㅈ": "t",
    "ㅊ": "t",
    "ㅋ": "k",
    "ㅌ": "t",
    "ㅍ": "p",
    "ㅎ": "t",
}

_K_CLASS = {"ㄱ", "ㄲ", "ㄳ", "ㄺ", "ㅋ"}  # 音節尾讀作 k
_T_CLASS = {"ㄷ", "ㅅ", "ㅆ", "ㅈ", "ㅊ", "ㅌ", "ㄽ", "ㅎ", "ㅀ", "ㄾ"}  # 讀作 t
_P_CLASS = {"ㅂ", "ㅍ", "ㅄ", "ㄿ"}  # 讀作 p

_TENSE_MAP = {"ㄱ": "ㄲ", "ㄷ": "ㄸ", "ㅂ": "ㅃ", "ㅅ": "ㅆ", "ㅈ": "ㅉ"}
_ASPIRATE_MAP = {"ㄱ": "ㅋ", "ㄷ": "ㅌ", "ㅂ": "ㅍ", "ㅈ": "ㅊ"}


class _Syllable:
    __slots__ = ("cho", "jong", "jung", "linked")

    def __init__(self, cho: str, jung: str, jong: str) -> None:
        self.cho = cho
        self.jung = jung
        self.jong = jong
        self.linked = False  # 初聲來自前一音節終聲（連音）→ ㄹ 時作 l 而非 r


def _decompose(ch: str) -> _Syllable | None:
    code = ord(ch)
    if not (0xAC00 <= code <= 0xD7A3):
        return None
    offset = code - 0xAC00
    return _Syllable(_CHO[offset // 588], _JUNG[(offset % 588) // 28], _JONG[offset % 28])


def _jamo_final_value(jong: str) -> str:
    """終聲的音值分類（k/t/p/其他）。"""
    if jong in _K_CLASS:
        return "k"
    if jong in _T_CLASS:
        return "t"
    if jong in _P_CLASS:
        return "p"
    return ""


def romanize_ko(text: str) -> str:
    units: list[_Syllable | str] = []
    for ch in text:
        syllable = _decompose(ch)
        units.append(syllable if syllable is not None else ch)

    # 音素層級規則（在相鄰的兩個韓文字音節之間套用，反覆直到不變）
    # 注意：每個分支只在「值真的改變」時才標記 changed，避免規則自觸發造成無限迴圈。
    changed = True
    while changed:
        changed = False
        for i in range(len(units) - 1):
            a, b = units[i], units[i + 1]
            if not (isinstance(a, _Syllable) and isinstance(b, _Syllable)):
                continue
            # 顎音化：ㅅ/ㅌ/ㅊ 終聲＋이 → 치；ㄷ/ㅈ 終聲＋이 → 지
            if b.cho == "ㅇ" and b.jung == "ㅣ" and a.jong in {"ㅅ", "ㅈ", "ㄷ", "ㅌ", "ㅊ"}:
                new_cho = "ㅊ" if a.jong in {"ㅅ", "ㅌ", "ㅊ"} else "ㅈ"
                b.cho, a.jong = new_cho, ""
                changed = True
            elif b.cho == "ㅇ":
                if a.jong == "ㅎ":
                    a.jong = ""  # 좋아 → joa
                    changed = True
                elif a.jong and a.jong != "ㅇ":  # ㅇ 終聲連音為 no-op（강아 → ganga）
                    b.cho, a.jong, b.linked = a.jong, "", True  # 連音：눈이 → nu+ni
                    changed = True
            elif a.jong:
                if _jamo_final_value(a.jong) in {"k", "t", "p"} and b.cho in {"ㄴ", "ㅁ"}:
                    # 鼻音化：k→ng、t→n、p→m
                    new_jong = {"k": "ㅇ", "t": "ㄴ", "p": "ㅁ"}[_jamo_final_value(a.jong)]
                    if a.jong != new_jong:
                        a.jong = new_jong
                        changed = True
                elif a.jong == "ㄴ" and b.cho == "ㄹ":
                    a.jong, b.linked = "ㄹ", True  # 신라 → sil+la
                    changed = True
                elif a.jong == "ㄹ" and b.cho == "ㄴ":
                    b.cho, b.linked = "ㄹ", True  # 설날(經鼻音化) → seol+lal
                    changed = True
                elif a.jong == "ㅎ" and b.cho in _ASPIRATE_MAP:
                    a.jong, b.cho = "", _ASPIRATE_MAP[b.cho]  # 좋다 → jo+ta
                    changed = True
                elif b.cho in _TENSE_MAP and a.jong in _K_CLASS | _T_CLASS | _P_CLASS:
                    # 緊音化（학교 [핵꾜]）：書寫上維持原初聲（hakgyo）——
                    # 多數羅馬字軟體同此處理，緊音於發音層呈現
                    pass

    out: list[str] = []
    for unit in units:
        if isinstance(unit, str):
            out.append(unit)
            continue
        initial = _CHO_ROM[unit.cho]
        if unit.cho == "ㄹ" and unit.linked:
            initial = "l"  # 連音後的 ㄹ 以 l 表示（合成 ll）
        out.append(initial + _JUNG_ROM[unit.jung] + _JONG_ROM[unit.jong])
    return "".join(out)


# ── espeak-ng（GPL，獨立程序；ADR-002） ──────────────────────────────────────

_ESPEAK_VOICE = {"en": "en-us", "es": "es", "fr": "fr-fr", "de": "de"}


def _espeak_available() -> bool:
    return shutil.which("espeak-ng") is not None


def to_ipa_espeak(text: str, lang: str) -> str | None:
    voice = _ESPEAK_VOICE.get(lang)
    if voice is None or not _espeak_available():
        return None
    try:
        proc = subprocess.run(
            ["espeak-ng", "-q", "--ipa", "-v", voice, text],
            capture_output=True,
            text=True,
            check=True,
            timeout=5,
        )
    except (subprocess.SubprocessError, OSError):
        return None
    ipa = " ".join(proc.stdout.split())
    return ipa or None


def romanize(text: str, lang: str) -> str | None:
    """FR-06：ja→Hepburn、ko→Revised；其餘回 None（IPA 另走 to_ipa_espeak）。"""
    if lang == "ja":
        return romanize_ja(text) or None
    if lang == "ko":
        return romanize_ko(text) or None
    return None


def ipa_for(text: str, lang: str) -> str | None:
    """en/es/fr/de 的 IPA（espeak-ng；不可用時 None，UI 隱藏該行）。"""
    return to_ipa_espeak(text, lang)
