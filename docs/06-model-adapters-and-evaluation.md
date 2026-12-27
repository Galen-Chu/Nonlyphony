# 模型轉接層與模型實測

## 1. 轉接層介面

業務程式只依賴以下介面（`services/api/app/adapters/`）。每個能力有一個 `Router`，依後台設定的順序嘗試實作，失敗或逾時自動切換下一個（NFR-05）。

```python
class Translator(Protocol):
    name: str
    def supports(self, src: str, tgt: str) -> bool: ...
    async def translate(self, text: str, src: str, tgt: str, register: Literal["neutral","formal","casual"]) -> str: ...

class LanguageIdentifier(Protocol):
    async def detect(self, text: str) -> tuple[str, float]: ...          # (BCP-47, confidence)

class LLM(Protocol):
    async def complete_json(self, system: str, user: str, schema: dict) -> dict: ...
    def stream(self, system: str, user: str) -> AsyncIterator[str]: ...

class TTS(Protocol):
    def supports(self, lang: str) -> bool: ...
    async def synthesize(self, text: str, lang: str, voice: str, speed: float) -> bytes: ...   # mp3

class ASR(Protocol):
    async def transcribe(self, audio: bytes) -> tuple[str, str, float]: ...   # (text, lang, confidence)

class PronunciationScorer(Protocol):
    def supports(self, lang: str) -> bool: ...
    async def score(self, audio: bytes, reference_text: str, lang: str) -> PronunciationResult: ...
```

- 每個實作附 `healthcheck()`，`/v1/admin/health` 彙整。
- 每個推論服務為獨立 HTTP 服務（`POST /infer`），轉接層的實作只是 HTTP 客戶端；開發環境提供 `mock` 實作，回傳固定結果，讓前端與測試不依賴 GPU。
- 逾時預設：translate 8 秒、tts 5 秒、pronounce 6 秒、asr 30 秒、llm 首字 3 秒。

## 2. 模型清單（權重授權皆可商用）

| 能力 | 主要 | 備援 | 授權 | 備註 |
| --- | --- | --- | --- | --- |
| 機器翻譯 | MADLAD-400-MT（3B，視品質升 7B） | OPUS-MT（逐語言對） | Apache 2.0；OPUS-MT CC-BY 4.0 | OPUS-MT 需在 App「關於」頁標示出處 |
| 語言偵測（文字） | py3langid（BSD-3-Clause，ADR-015） | 內建字元規則 | — | 短句信心不足時請使用者確認 |
| 對比解說、AI 家教 | Apache 2.0 開源 LLM（如 Qwen 系列） | 同系列較小模型 | 依模型確認 | 需支援 JSON 輸出與繁中 |
| TTS | Qwen3-TTS（0.6B／1.7B） | Kokoro-82M（僅 en、ja、es、fr） | Apache 2.0 | ko、de 無備援時，退回「暫無朗讀」並記錄 |
| ASR、語音語言偵測 | Whisper | — | MIT | |
| 發音評分 | wav2vec2 音素辨識（wav2vec2-lv-60-espeak-cv-ft）＋ GOP | 錄音回放對照（不評分） | 需確認；espeak-ng 為 GPL | 參考 OpenPronounce 的流程 |

**不得使用**：NLLB-200（CC-BY-NC 4.0）、Coqui XTTS-v2（Coqui Public Model License，非商業）。

## 3. 語言支援矩陣（階段 0 實測後更新）

| 能力 | en | ja | ko | es | fr | de |
| --- | --- | --- | --- | --- | --- | --- |
| 翻譯 | 待測 | 待測 | 待測 | 待測 | 待測 | 待測 |
| TTS 主要 | 待測 | 待測 | 待測 | 待測 | 待測 | 待測 |
| TTS 備援 | ✓ | ✓ | ✗ | ✓ | ✓ | ✗ |
| 發音評分 | 待測 | 待測 | 待測 | 待測 | 待測 | 待測 |

## 4. 階段 0 實測方法

產出：`docs/model-eval-report.md`，含每個能力 × 語言的分數、延遲、GPU 記憶體，以及選型建議。

### 測試集

- 100 句測試句與六語言參考譯文：`data/eval/mt-testset.jsonl`（日常 50、旅遊 30、職場 20；原文繁中 60、英文 40）。參考譯文為 AI 草稿，計算 chrF++ 前須由母語者校對。
- 人工評估表：`data/eval/human-eval/`（翻譯 180 列、TTS 120 列、對比解說 30 列）。
- 發音：每種語言 20 句（`data/eval/pronunciation/recording-script-{lang}.csv`）× 母語者 3 人 ＋ 學習者 3 人；錄音規範、同意書與受試者資料表在同一資料夾。

### 指標

| 能力 | 自動指標 | 人工評估 | 通過門檻（初值） |
| --- | --- | --- | --- |
| 翻譯 | chrF++（對照人工參考譯文） | 每語言 30 句，1–5 分正確性與自然度 | 人工平均 ≥ 3.5 |
| TTS | 以 Whisper 轉回文字算字元錯誤率 | 每語言 20 句 MOS 1–5 分 | MOS ≥ 3.5 |
| 發音評分 | 母語者 vs 學習者錄音的分數區分度（AUC） | — | AUC ≥ 0.8 |
| LLM 解說 | JSON 合格率 | 30 則解說的正確性 1–5 分 | 合格率 ≥ 95%、正確性 ≥ 4.0 |
| 全部 | P95 延遲、GPU 記憶體 | — | 符合 NFR-01～03 |

未通過的「能力 × 語言」：改用備援、換大一級模型，或在該語言關閉功能並於 `/v1/server/info` 回報。
