# 功能需求驗收條件

每項 FR 的驗收條件（AC）即自動測試案例。編號格式 `FR-xx.AC-n`，測試名稱請帶上此編號。數值上限、逾時等參數一律放設定檔，下列數字為預設值。

優先級：**P0**（MVP）、**P1**（階段 2）、**P2**（階段 3）。

---

## M1 帳號與學習設定

### FR-01 帳號註冊與登入（選用）— P1
- **AC-1** Given 未登入的訪客，When 使用任一功能，Then 不出現強制登入畫面，所有學習功能可用。
- **AC-2** Given 訪客，When 以 Email（magic link）、Google 或 Apple 登入，Then 本機的句卡、複習紀錄與設定上傳並綁定到該帳號，不重複、不遺失。
- **AC-3** Given 已登入的使用者在第二台裝置登入，When 同步完成，Then 兩台裝置的句卡與複習排程一致（以 `updated_at` 最新者為準）。
- **AC-4** Given 已登入的使用者，When 刪除帳號，Then 伺服器端個人資料於 30 天內完全刪除，裝置本機資料保留。

### FR-02 母語與目標語言設定 — P0
- **AC-1** Given 首次啟動，When 進入設定流程，Then 依裝置語言預選母語（`zh-*` → `zh-Hant`，其他 → `en`），使用者可修改。
- **AC-2** Given 母語為 `zh-Hant`，Then 可選目標語言為 en、ja、ko、es、fr、de；Given 母語為 `en`，Then en 不出現在選項中。
- **AC-3** Given 選擇目標語言，When 選取少於 2 種或多於 6 種，Then 無法完成設定並顯示原因；新手預設勾選 2 種。
- **AC-4** Given 已完成設定，When 在設定頁修改，Then 之後的翻譯立即套用新設定，既有句卡不受影響。

### FR-03 語系距離與干擾提示 — P1
- **AC-1** Given 選擇目標語言，Then 每個選項顯示所屬語系（見 `data/seed/languages.json` 的 `family`）。
- **AC-2** Given 同時選取同一語支的兩種語言（如 es + fr 同屬羅曼語），Then 顯示干擾提示，但不阻擋選取。
- **AC-3** Given 選取超過 3 種語言，Then 顯示認知負荷提醒（P1 原則）。

### FR-26 切換伺服器 — P1
- **AC-1** Given 設定頁，When 輸入自架伺服器網址，Then App 呼叫 `GET /v1/server/info` 驗證，成功後切換，失敗時保留原設定並顯示錯誤。
- **AC-2** Given 切換到不支援某語言或某功能的伺服器，Then 對應選項顯示「此伺服器不支援」並停用。
- **AC-3** Given 切換伺服器，Then 本機句卡保留；雲端同步帳號以伺服器為單位分開。
- **AC-4** Given 首次啟動，When 選完母語，Then 請使用者輸入伺服器網址並驗證後才前進；可選「稍後設定」，此時翻譯頁顯示未設定提示（ADR-018）。

---

## M2 多語翻譯

### FR-04 一句多語翻譯 — P0
- **AC-1** Given 輸入 1–200 字元，When 送出，Then 呼叫 `POST /v1/phrases/translate`，各目標語言結果以串流（SSE）逐一回傳並顯示；任一語言完成即可顯示，不等其他語言。
- **AC-2** Given 超過 200 字元，Then 送出按鈕停用並顯示剩餘字數。
- **AC-3** Given 輸入語言偵測信心 ≥ 0.8，Then 顯示偵測到的語言；Given 信心 < 0.8 或文字 < 4 個字元，Then 請使用者選擇輸入語言，預設為母語。
- **AC-4** Given 輸入語言恰為目標語言之一，Then 該語言卡片顯示原文並標示「原文」，不呼叫翻譯。
- **AC-5** Given 每個語言卡片，Then 顯示語言代碼與名稱，並使用 design tokens 的固定語言色。
- **AC-6** Given 同一使用者重複送出相同句子與語言組合，Then 由快取回傳（`cached: true`），不重新呼叫模型。
- **AC-7** Given 某語言翻譯失敗或逾時（預設 8 秒），Then 其他語言照常顯示，該卡片顯示重試按鈕。

### FR-05 語音輸入 — P1
- **AC-1** Given 長按麥克風錄音（≤ 15 秒），When 放開，Then 以 ASR 轉文字填入輸入框，使用者可修改後送出。
- **AC-2** Given ASR 回傳的偵測語言，Then 作為輸入語言預設值。

### FR-06 拼音與音標 — P0
- **AC-1** Given ja 翻譯，Then 顯示羅馬字（Hepburn）；Given ko 翻譯，Then 顯示羅馬字（Revised Romanization）。
- **AC-2** Given en、es、fr、de 翻譯，Then 預設隱藏 IPA，可在設定開啟顯示。
- **AC-3** Given 拼音產生失敗，Then 隱藏該行，不影響翻譯顯示。

### FR-07 語氣切換 — P1
- **AC-1** Given 翻譯結果，When 切換「正式／口語」，Then 重新產生所有語言翻譯，`register` 欄位反映選擇。
- **AC-2** Given 語言沒有明顯語氣差異，Then 兩種結果可以相同，不顯示錯誤。

### FR-08 回報翻譯錯誤 — P1
- **AC-1** Given 任一語言卡片，When 選擇「回報錯誤」並填原因（必填類別＋選填說明），Then 建立 `TranslationReport`（status = `open`）。
- **AC-2** Given 同一使用者對同一 variant 重複回報，Then 不重複建立。

---

## M3 對比解說

### FR-09 對比摘要 — P0
- **AC-1** Given 翻譯完成，When 開啟對比面板，Then 呼叫 `GET /v1/phrases/{id}/contrast`，回傳符合 `docs/05` 的 ContrastNote JSON 結構。
- **AC-2** Given 母語為 `zh-Hant`，Then 解說文字為繁體中文；母語為 `en` 則為英文，與輸入語言無關。
- **AC-3** Given 解說內容，Then 至少涵蓋語序、關鍵詞對應兩類；有敬語差異的語言（ja、ko、de、fr、es）需說明正式程度。
- **AC-4** Given LLM 回傳不符合結構，Then 伺服器重試一次，仍失敗則回傳 `503` 並由 App 顯示「解說暫時無法產生」。
- **AC-5** Given 任何解說，Then 顯示「機器產生，可能有誤」標示與回報入口。

### FR-10 詞對齊 — P1
- **AC-1** Given 對齊資料，When 點選某語言的一個詞，Then 其他語言的對應詞同步高亮；無對應詞則不高亮。

### FR-11 混淆點標記 — P1
- **AC-1** Given 使用者的目標語言組合，When 翻譯結果命中 `ConfusionRule`（見 `docs/05`），Then 在對應詞下方標記並可展開說明。
- **AC-2** Given 規則由後台停用，Then 不再標記。

---

## M4 和聲模式（發音）

### FR-12 TTS 朗讀 — P0
- **AC-1** Given 任一語言卡片，When 點播放，Then 呼叫 `GET /v1/variants/{id}/audio?speed=`，P95 ≤ 1 秒開始播放（NFR-02）。
- **AC-2** Given 語速選項 0.5x、0.75x、1.0x、1.25x、1.5x，Then 播放速度正確且音高不變。
- **AC-3** Given 同一 variant 與語速，Then 音檔由物件儲存快取回傳。

### FR-13 和聲播放 — P0
- **AC-1** Given 「依序」模式，When 點和聲播放，Then 依使用者語言順序逐一播放，播放中的卡片高亮。
- **AC-2** Given 「交錯」模式，Then 播放順序為 原文／母語 → 目標語言 1 → 母語 → 目標語言 2 …（每段之間間隔 0.8 秒）。輸入語言非目標語言時，母語段以裝置端 TTS 合成（ADR-012；裝置未裝該語言語音包則該段靜默略過）。
- **AC-3** Given 播放中，When 點任一卡片或停止，Then 立即停止。

### FR-14 跟讀評分 — P0
- **AC-1** Given 選擇一種語言跟讀，When 錄音（≤ 15 秒）結束，Then 上傳 `POST /v1/variants/{id}/pronunciation`，P95 ≤ 3 秒顯示結果（NFR-03）。
- **AC-2** Given 結果，Then MVP 顯示整句等級（`great` / `good` / `try_again`）與逐詞等級，不顯示精確分數（風險應對）；API 仍回傳 0–100 分數供後續使用。
- **AC-3** Given 該語言不支援評分，Then 只提供錄音回放與標準音對照，不顯示等級。
- **AC-4** Given 任何跟讀錄音，Then 伺服器評分後立即刪除音檔（`audio_kept = false`；不提供保存選項，ADR-011）。
- **AC-5** Given 麥克風未授權，Then 引導授權，可略過跟讀。

### FR-15 錯誤音素與跨語言影響提示 — P2
- **AC-1** Given 評分結果含音素錯誤，Then 標出錯誤音素；若命中 `ConfusionRule` 中 `type = pronunciation` 的規則，Then 顯示「可能受 {語言} 影響」。

### FR-16 波形或音高曲線對照 — P2
- **AC-1** Given 跟讀完成，Then 可展開顯示使用者與標準音的音高曲線（同一時間軸）。

### FR-27 裝置端 TTS 與 ASR — P2
- **AC-1** Given 已下載裝置端模型，When 離線，Then TTS 與語音輸入仍可使用。
- **AC-2** Given 裝置端模型不支援某語言，Then 自動改用伺服器。

---

## M5 收藏與複習

### FR-17 收藏句卡 — P0
- **AC-1** Given 翻譯結果，When 點收藏，Then 每個目標語言各建立一張 Card（同一 Phrase 下的不同 variant），存於裝置。
- **AC-2** Given 已收藏，Then 收藏按鈕顯示已收藏狀態，再點可取消。
- **AC-3** Given 收藏時，Then 下載各語言 1.0x 音檔供離線使用（NFR-13，P1 可延後實作下載）。

### FR-18 間隔複習與交錯出題 — P0
- **AC-1** Given 到期的卡片，Then 依 `docs/05` 的 FSRS 參數排程，答題結果更新 `stability`、`difficulty`、`due_at`。
- **AC-2** Given 多語言卡片同時到期，Then 出題順序滿足：相鄰兩題不為同一語言（除非只剩單一語言）；同一 Phrase 的不同語言卡片不連續出現。
- **AC-3** Given A/B 實驗 A 組（單語），Then 只排程該使用者被指派的單一目標語言卡片。

### FR-19 複習題型 — P0
- **AC-1** Given 「看母語說目標語」題，Then 顯示母語句子與目標語言標示，使用者錄音後依評分等級＋自評（記得／模糊／忘記）決定結果。
- **AC-2** Given 「聽音選句」題，Then 播放目標語音，4 個選項中 1 個正確，干擾選項優先取自同一 Phrase 的其他語言或同語言其他句子。
- **AC-3** Given 「填空」題，Then 挖空一個關鍵詞，使用者輸入或選擇。
- **AC-4** Given 答錯且答案屬於另一種已學目標語言，Then ReviewLog 記錄 `confused_with_lang`。
- **AC-5** Given A/B 主要指標測驗，Then 一律使用「看母語說目標語」題型。

### FR-20 官方主題句庫 — P1
- **AC-1** Given 句庫頁，Then 依主題（旅遊、職場、日常）列出句子，可一鍵加入收藏。
- **AC-2** Given 官方句庫句子，Then 翻譯取用人工校對版本（`origin = official`），標示「已校對」。

### FR-28 社群句庫貢獻 — P2（T3.04，ADR-014 CC0）
- **AC-1** Given 貢獻對話框，When 未勾選 CC0 同意，Then 無法送出；API 對 `cc0` 非 `true` 回 `422`，並記錄同意時間戳。
- **AC-2** Given 句子已在句庫（official／community）或已有人貢獻，Then 回 `409` 不重複建立；同一使用者每日上限 20 筆，超過回 `429`。
- **AC-3** Given content_admin 審核，When 核可，Then 建立 `origin = community` 句子並自動以機器翻譯補齊六個目標語言 variants（單一語言失敗只略過）；When 駁回，Then 記錄備註且不建立句子；已審核者再審核回 `409`。
- **AC-4** Given 句庫頁，Then 社群句與官方句並列，標示「社群貢獻」（未經人工校對），同樣可一鍵加入收藏。

---

## M6 AI 家教

### FR-21 AI 家教追問 — P1
- **AC-1** Given 任一翻譯，When 提問，Then 呼叫 `POST /v1/tutor/ask`，以母語串流回答。
- **AC-2** Given 問題與語言學習無關，Then 婉拒並引導回學習主題。
- **AC-3** Given 每次回答，Then 顯示「AI 產生，可能有誤」。

---

## M7 學習紀錄與後台

### FR-22 個人學習統計 — P1
- **AC-1** Given 統計頁，Then 依語言顯示：已學句數、近 30 天回想正確率、發音等級分布、混淆錯誤次數。
- **AC-2** Given 訪客，Then 統計只以本機資料計算。

### FR-23 管理後台 — P1
- **AC-1** Given 內容管理員，Then 可新增、編輯、停用官方句庫與 ConfusionRule。
- **AC-2** Given 翻譯回報，Then 可檢視、修正翻譯（寫入新 variant，`provider = human`）並關閉回報。
- **AC-3** Given 系統管理員，Then 可調整每日用量上限、啟用或停用模型實作，並檢視各模型服務健康狀態。
- **AC-4** Given 非管理員帳號，Then 後台所有 API 回傳 `403`。

### FR-24 A/B 實驗框架 — P0
- **AC-1** Given 使用者同意參與研究，When 呼叫 `GET /v1/experiments/assignment`，Then 以使用者 ID 雜湊穩定分組（A 單語／B 多語），分組後不變。
- **AC-2** Given A 組，Then 設定流程只允許 1 種目標語言；B 組允許 2–3 種。
- **AC-3** Given 參與者，Then 複習紀錄以假名化 ID 經 `POST /v1/sync` 上傳，不含輸入原文（NFR-10）。
- **AC-4** Given 未同意參與者，Then 不分組、不上傳任何學習紀錄。
- **AC-5** Given 研究結束，Then 可匯出 `docs/07` 定義的指標所需資料（CSV），不含任何可識別個人資訊。
