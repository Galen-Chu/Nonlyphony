# 資料模型

完整 DDL 見 `db/schema.sql`。核心是「一句原文（phrase）對應多筆語言版本（phrase_variant）」；句卡、複習與發音紀錄都掛在語言版本上，以便按語言分別追蹤成效。

## ER 圖

```mermaid
erDiagram
  app_user ||--o{ user_language : sets
  language ||--o{ user_language : ""
  phrase ||--o{ phrase_variant : has
  language ||--o{ phrase_variant : ""
  phrase_variant ||--o{ variant_audio : has
  phrase ||--o{ contrast_note : has
  language ||--o{ confusion_rule : ""
  app_user ||--o{ card : owns
  phrase_variant ||--o{ card : ""
  card ||--o{ review_log : has
  app_user ||--o{ pronunciation_attempt : makes
  phrase_variant ||--o{ pronunciation_attempt : ""
  phrase_variant ||--o{ translation_report : ""
  experiment ||--o{ experiment_assignment : ""
  app_user ||--o{ experiment_assignment : ""
  app_user ||--o{ usage_daily : ""
```

## 資料放在哪裡

| 資料 | 訪客 | 登入者 | A/B 參與者（同意後） |
| --- | --- | --- | --- |
| 設定（母語、目標語言） | 裝置 | 裝置＋伺服器 | 裝置＋伺服器 |
| phrase、phrase_variant、音檔 | 伺服器（共用快取，不綁使用者） | 同左 | 同左 |
| card、review_log | **只在裝置** | 裝置＋伺服器同步 | 裝置＋伺服器（假名化） |
| pronunciation_attempt | 不保存（僅回傳結果） | 伺服器保存分數，錄音預設刪除 | 同左 |
| 用量計數 | 伺服器（以匿名 user_id） | 同左 | 同左 |

- 訪客以裝置匿名 ID 建立 `app_user`（`email` 為 NULL，`device_id_hash` 有值），只用於 Token 與用量計算。
- phrase 與 variant 是共用翻譯快取，不記錄是誰輸入；分析事件不得含原文（NFR-10）。
- App 本機以 drift（SQLite）保存 card、review_log 與設定，欄位與伺服器一致，以 `card_id`（UUID，裝置產生）為同步鍵。

## 與 SA 的差異（已定稿調整）

- 複習排程採 FSRS，`card` 以 `stability`、`difficulty`、`reps`、`lapses`、`state`、`due_at` 取代 SA 中的 `ease`、`interval`。
- 新增 `variant_audio`（多語速快取）、`experiment_assignment`、`usage_daily`、`app_user.role`、`app_user.research_consent`。
- T2.12（FR-23）新增 `app_setting`（鍵值表，無關聯邊）：`admin.daily_limits` 與 `admin.implementations` 兩個鍵保存後台可調整的每日上限與模型實作順序（DB 覆寫優先於環境變數）；`phrase.active`（預設 true）供後台停用官方句庫句子。
- 2026-12-15（ADR-011）：`PUT /v1/me/consent` 移除 `keep_recordings`——錄音一律評分後刪除，`app_user` 不新增保存同意欄位。
- 2026-12-15（T3.04、ADR-014）：`phrase.origin` 加入 `community`；新增 `community_contribution`（貢獻審核表：狀態 pending/approved/rejected、CC0 同意時間戳、審核者與備註、核可後連結建立的 `phrase_id`；`UNIQUE(text_hash)` 同句只收一次貢獻）。遷移 `0003`。
- `phrase_variant.is_source` 對應 FR-04.AC-4（輸入語言即目標語言時標示「原文」）。
- `review_log.is_delayed_test` 標記 A/B 7 日延遲測驗的作答。

## 快取鍵

- 翻譯：`tr:{sha256(normalize(text))}:{src}:{tgt}:{register}:{model_version}`，TTL 30 天；同時寫入 `phrase_variant`。
- 音檔：`variant_audio` 以 `(variant_id, speed, voice)` 為鍵，存在物件儲存 `audio/{variant_id}/{voice}/{speed}.mp3`。
- `normalize`：Unicode NFC、去除首尾空白、連續空白合一；不改大小寫與標點。

## 刪除與保存期限

- 刪除伺服器端資料（`DELETE /v1/me`，訪客也適用；ADR-020）：立即刪除 `app_user`，並串聯刪除 user_language、card、review_log、attempt、report、contribution、assignment 與用量。翻譯快取與已公開的 CC0 社群句不連結身分，予以保留。
- 刪除本機資料：App 設定頁清除句卡、複習紀錄與離線音檔，保留學習設定。
- 錄音：未同意保存者評分後立即刪除；暫存最長 10 分鐘。
- A/B 匯出資料只含假名化 ID 與統計欄位。
