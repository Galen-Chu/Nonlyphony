# 學習引擎規格

涵蓋複習排程（FR-18）、交錯出題（FR-18、FR-19）、混淆點規則（FR-11、FR-15）、對比解說格式與 LLM 提示詞（FR-09、FR-21）。

## 1. 複習排程：FSRS

- 採 FSRS（Free Spaced Repetition Scheduler）。**在 App 端計算**，讓訪客可完全離線；伺服器只同步結果。
- 實作：Dart 端使用 open-spaced-repetition 的 FSRS 實作（MIT，使用前確認版本與授權）；後端測試用 Python 版 `py-fsrs` 做交叉驗證。
- 參數：使用 FSRS 預設參數；目標保留率 `desired_retention = 0.9`；最大間隔 365 天。
- 評分對應（FSRS rating）：

| 題型結果 | rating |
| --- | --- |
| 忘記／答錯 | 1 Again |
| 模糊（答對但自評模糊，或發音等級 `try_again`） | 2 Hard |
| 記得（答對，發音 `good`） | 3 Good |
| 記得且輕鬆（答對，發音 `great`，自評「很簡單」） | 4 Easy |

- 新卡每日上限預設 10 張，到期複習上限 100 張（設定可調）。

## 2. 交錯出題（原則 P3）

輸入：今日到期卡片集合 `D`（每張卡屬於一種語言 `lang` 與一個 `phrase_id`）。

```
1. 依 lang 分組，各組依 due_at 排序（最早到期在前）。
2. 以輪轉方式從各組取卡：每次選「與上一題不同語言」且「剩餘最多」的組。
3. 若候選卡與上一題同 phrase_id，改取該組下一張；都不行才放寬。
4. 只剩一種語言時，依序出完。
```

- 驗收：相鄰兩題不同語言（可行時）；同一 phrase 的不同語言卡不連續（FR-18.AC-2）。
- A/B 的 A 組只有單一語言，交錯規則自然不作用。

## 3. 混淆點規則（ConfusionRule）

`pattern` 為 JSON，比對對象是翻譯結果（variant）或使用者發音結果：

```json
{
  "rule_id": "es-fr-false-friend-embarazada",
  "type": "false_friend",
  "lang_a": "es",
  "lang_b": "en",
  "pattern": { "target": "variant_text", "lang": "es", "regex": "\\bembarazad[ao]s?\\b", "flags": "i" },
  "explanation": {
    "zh-Hant": "西班牙文 embarazada 是「懷孕的」，不是英文 embarrassed（尷尬的）。",
    "en": "Spanish 'embarazada' means 'pregnant', not 'embarrassed'."
  }
}
```

| `type` | 觸發條件 | `pattern.target` |
| --- | --- | --- |
| `pronunciation` | 使用者同時學 `lang_a`、`lang_b`，且 variant 含特定字母組合 | `variant_text` |
| `false_friend` | variant 含特定詞，且使用者母語或其他目標語言含 `lang_b` | `variant_text` |
| `spelling` | 相近語言的易錯拼字 | `variant_text` |
| `word_order` | 由對比解說產生，不以規則比對（保留類型供後台手動標記） | — |

- 比對方式二擇一：`regex`（+ `flags`）或 `contains`（純字串包含，用於日文、韓文等不以空白分詞的語言）。
- 觸發前提：`lang_b` 為 NULL，或 `lang_b` 屬於使用者的母語或目標語言。
- 規則由內容管理員維護；種子資料見 `data/seed/confusion-rules.json`：10 條規則已完成 AI 語言學初審並啟用，`reviewed_by` 標示「待母語者複審」，公開上架前須由母語者複審。
- 每條規則必須在 `data/seed/confusion-rules.tests.json` 有至少 2 個正例與 2 個反例；`tests/confusion_rules/matcher.py` 是參考實作，`services/api` 的正式實作必須通過同一組測試。
- 比對使用 Python `re` 語法（含固定長度 lookbehind）；若在 Dart 或 JS 端比對，需確認語法相容。

## 4. 對比解說（ContrastNote）

### 輸出結構

依 `docs/api/openapi.yaml` 的 `ContrastNote`：`summary`（一句話重點）＋ `sections`（`word_order`、`key_words`、`politeness`、`grammar`、`culture`）＋ `alignment`（詞對齊）。

規則：
- 必含 `word_order` 與 `key_words`；有敬語差異時含 `politeness`。
- 每個 `section.body` ≤ 120 字（中文）或 80 words（英文）。
- `alignment.spans` 的 `start`、`end` 是該語言 variant 文字的字元索引（UTF-16 不可用，一律用 Unicode code point 索引）。
- 伺服器以 JSON Schema 驗證；不合格重試 1 次，仍失敗回 `503`（FR-09.AC-4）。

### 提示詞範本（contrast）

```text
[system]
You are a precise multilingual linguistics tutor. Output ONLY JSON that matches the provided JSON Schema.
Write every explanation in {explain_lang_name}. Do not translate the example sentences themselves.
Be factual; if unsure about a nuance, omit it rather than guess.

[user]
Source sentence ({source_lang}): {source_text}
Translations:
{for each lang: "- {lang}: {text}"}
Learner's native language: {explain_lang}
Task:
1. summary: one sentence on the most useful difference to notice.
2. sections: word_order and key_words are required; add politeness if formality differs; grammar/culture only if clearly useful.
3. alignment: group words with the same meaning across languages; spans are code-point indices into each translation.
JSON Schema:
{contrast_json_schema}
```

### 提示詞範本（tutor，FR-21）

```text
[system]
You are a friendly language tutor inside the Nonlyphony app. Answer in {explain_lang_name}, in at most 150 words.
Only discuss language learning related to the given sentence and its translations. If the question is unrelated,
politely decline and suggest a related question. Never claim certainty you do not have.

[context]
Sentence: {source_text} ({source_lang})
Translation in focus ({lang}): {text}
Other translations: {others}

[user]
{question}
```

## 5. 拼音與音標（FR-06）

| 語言 | 方式 | 建議工具（需確認授權） |
| --- | --- | --- |
| ja | Hepburn 羅馬字 | 日文形態分析器＋羅馬字轉換（選 MIT／BSD／Apache 授權者） |
| ko | Revised Romanization | 開源韓文羅馬字轉換套件（同上） |
| en、es、fr、de | IPA（預設隱藏） | 音素轉換；若用 espeak-ng（GPL）須以獨立程序呼叫 |

拼音由 api 在翻譯完成後產生並存入 `phrase_variant.romanization` / `ipa`；失敗不影響翻譯（FR-06.AC-3）。

## 6. 發音等級對應（FR-14）

| 分數（0–100） | 等級 |
| --- | --- |
| ≥ 80 | `great` |
| 60–79 | `good` |
| < 60 | `try_again` |

門檻為初值，於階段 0 以母語者與學習者錄音校準（見 `docs/06` §4）。
