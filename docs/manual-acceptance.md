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
| 自架全棧啟動（T2.14） | FR-26／NFR-08 | **已自動化**：CI `deploy-smoke` job 以 `deploy/` 正式 compose（mock＋ADMIN_CODE）在雲端驗證啟動時自動遷移＋種子、healthz／readyz／server/info、訪客翻譯 SSE、管理碼登入（錯碼 403）、後台 API（AC-1/3/4 實測）。剩餘人工：真實主機部署（含 cpu 模式模型下載）與瀏覽器 UI 走查 |
| 離線複習音檔（T2.15） | NFR-13／FR-17.AC-3 | 連線時收藏數句 → 開飛航模式 → 複習（聽音選句、跟讀對照的「聽標準音」）1.0x 仍可播放（本機快取）；非 1.0x 語速離線時靜默略過 |
| 管理後台瀏覽器實測（T2.12） | FR-23 | API 層已由 CI `deploy-smoke` job 覆蓋（登入、權限、句庫生命週期）；剩餘人工：瀏覽器 UI 走查四面板（`npm run dev`＋ADMIN_CODE），與 App 端顯示「修正後譯文」的端到端確認 |
| 裝置端 TTS／ASR 離線後備（T3.03） | FR-27 | 實機（Android/iOS）且裝置已安裝對應語言的語音包：①開飛航模式 → 跟讀對照「聽標準音」與複習仍可發音（裝置端合成）；②飛航模式下翻譯頁長按麥克風 → live 邊聽邊轉、放開填入輸入框；③裝置未裝該語言語音包 → 線上時自動走伺服器、離線時靜默不可用。單元測試已覆蓋分流邏輯（fake 注入），OS 引擎實際行為需實機 |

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

（原第三列「混淆點規則後台維護」已於 T2.12 落地——`/v1/admin/confusion-rules` CRUD 端點（`services/api`，`test_v1_admin.py` 覆蓋）與後台 `RulesPanel` UI 皆已實作，openapi 契約同步，不再列為缺口。）

## 5. 已知延後項

- **App material_ui 遷移（部分完成，2026-12-15）**：Radio API 遷移至 `RadioGroup`（onboarding／settings）與 11 項一般 lint 已清零，flutter analyze 由 48 降至 33 個 info；剩餘 33 項全為 `flutter/material.dart` → `material_ui` 的 import 替換（31 檔＋`GlobalMaterialLocalizations`），**需新增 `material_ui` 相依**（Flutter 官方後繼套件），待核准後一次完成（授權須記入 `THIRD_PARTY_LICENSES.md`）。
- **效能 NFR（NFR-01～03）**：需 GPU 模型模式實測（依賴 T0.14）。

## 6. 環境備忘

- 本機 Docker 非必要：CI 已涵蓋全棧冒煙（compose-smoke job）。
- 本機跑 DB 整合測試：`docker compose -f docker-compose.dev.yml up -d postgres redis` 後
  `DATABASE_URL_TEST=postgresql+psycopg://nonlyphony:nonlyphony@localhost:55433/nonlyphony`。
