# 人工與實機驗收清單（結案歸檔）

階段 1（T1.01–T1.18）開發完成：所有可自動化驗收的項目由 GitHub Actions CI 七個 job 把關（API pytest/ruff/mypy、混淆點規則、推論服務、openapi-check、App analyze/test、容器建置、全棧冒煙），全數綠燈。以下項目**無法以 CI 自動驗收**，集結於此供收尾時逐一處理。（階段 2 起新完成任務的人工項持續累積於各節。）

## 1. 實機驗收（需 Android/iOS 實機或模擬器）

| 項目 | 對照 | 驗收方式 |
| --- | --- | --- |
| TTS 播放與變速不變調 | FR-12.AC-1/2 | 任一譯文卡播放；切 0.5x–1.5x 聽音高不變 |
| 和聲播放（依序／交錯、0.8 秒間隔、點卡停止） | FR-13.AC-1/2/3 | 多語結果頁工具列；交錯模式需輸入語言＝目標之一 |
| 跟讀錄音（權限引導、≤15 秒倒數、音量條） | FR-14.AC-1/5 | S05 跟讀頁；未授權時顯示引導可略過 |
| 發音評分實音（等級徽章＋逐詞色點） | FR-14.AC-2 | 實際說話評分；409 語言退回回放對照 |
| 錄音回放與標準音對照 | FR-14.AC-3 | 不支援評分的語言（如 ko 無備援時） |
| 深色模式、系統字型放大 200% | CLAUDE.md §6 | 設定 → 外觀；無障礙 → 字型放大 |
| 麥克風權限流程（拒絕→引導→設定） | FR-14.AC-5 | 拒絕權限後重進跟讀頁 |
| 混淆點標記觸控與說明面板（虛線點擊、深色對比） | FR-11.AC-1 | es＋en 目標翻譯含 embarazada 的句子；點詞下虛線展開「易混淆」說明 |
| 自架全棧實機啟動（T2.14） | FR-26／NFR-08 | 記憶體足夠時於主機跑 `deploy/` compose（mock→cpu）驗證 healthz／server/info／App 切換；本輪因主機記憶體不足中止，compose 設定檔驗證已過（base＋gpu override） |
| 離線複習音檔（T2.15） | NFR-13／FR-17.AC-3 | 連線時收藏數句 → 開飛航模式 → 複習（聽音選句、跟讀對照的「聽標準音」）1.0x 仍可播放（本機快取）；非 1.0x 語速離線時靜默略過 |
| 管理後台瀏覽器實測（T2.12） | FR-23 | dev compose 起後端（設 ADMIN_CODE）＋`apps/admin` 的 `npm run dev`；管理碼登入後走過四面板：句庫新增／編輯譯文／停用、混淆規則開關、回報修正（App 端顯示修正後譯文）、每日上限與模型實作設定（server/info 與 429 生效）、健康狀態 |

## 2. 🧑 需人類執行的任務（docs/08）

- **T0.11**：母語者校對參考譯文、招募錄音志工（`data/eval/` 的腳本與同意書已備妥）。
- **T0.14**：GPU 選型與實測（`docs/model-eval-report.md` 全為「待測」）。
- **T2.08 🧑 母語者複審**：`data/seed/confusion-rules.json` 的 78 條規則與說明文案（zh-Hant/en）。比對邏輯已移植並以 `confusion-rules.tests.json` 案例全數自動驗證；規則內容本身的語言學正確性需人工複審（新增/修訂規則日後經管理後台維護，T2.12）。

## 3. 需要金鑰／帳號的外部服務（CLAUDE.md §7：不得自行申請）

- **推播通知**（T1.18 範疇）：FCM／APNs 金鑰與專案設定。延遲測驗的本地排程與入口已實作；僅「推播提醒」待金鑰。備選：`flutter_local_notifications` 本地通知不需金鑰，可於導入時評估。
- **T2.01 登入**：Email magic link 需 SMTP 寄信服務；Google／Apple 需開發者帳號與 OAuth 憑證。取得前訪客模式為唯一身分機制。

## 4. 規格缺口（待產品決策）

| 缺口 | 現況 | 需要的決定 |
| --- | --- | --- |
| `PUT /v1/me/consent` 的 `keep_recordings` 無 DB 欄位 | 一律評分後刪除（`audio_kept=false`，NFR-09 預設） | 是否於 `app_user` 加欄位 |
| FR-13.AC-2 交錯播放的「母語」段 | 輸入語言＝目標之一才有原文卡可交錯，否則退回依序 | 是否新增 phrase 層級 TTS 端點（zh-Hant/en 輸入非目標語言時無音可播）——屬 openapi 契約變更 |
| 混淆點規則後台維護（openapi 已定義） | `/v1/admin/confusion-rules` CRUD 在契約中；實作與 UI 屬 T2.12 | 無需決策，僅記錄範圍切分 |

## 5. 已知延後項

- **發音進步幅度指標**（docs/07 §3）：`pronunciation_attempt` 已落分數，匯出 CSV 尚未含此欄位，補於階段 2。
- **App material_ui 遷移**：flutter analyze 餘 ~33 個 deprecation info（`--no-fatal-infos`），跟進項不影響功能。
- **效能 NFR（NFR-01～03）**：需 GPU 模型模式實測（依賴 T0.14）。

## 6. 環境備忘

- 本機 Docker 非必要：CI 已涵蓋全棧冒煙（compose-smoke job）。
- 本機跑 DB 整合測試：`docker compose -f docker-compose.dev.yml up -d postgres redis` 後
  `DATABASE_URL_TEST=postgresql+psycopg://nonlyphony:nonlyphony@localhost:55433/nonlyphony`。
