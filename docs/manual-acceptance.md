# 人工與實機驗收清單（結案歸檔）

可自動化驗收的項目由 GitHub Actions 的 11 個 job 把關（見 `.github/workflows/ci.yml`，含 Android 打包與 iOS 建置）。以下項目**無法以 CI 自動驗收**，或還缺少外部條件。專案於 2026-12-27 暫停開發，接續順序見 §7。

## 0. 真實模型缺口（2026-12-27 盤點，🧑 以外的開發項）

CI 全綠只代表 mock 模式正確；下列能力在 `INFERENCE_PROFILE=cpu`／`gpu` 下**尚不可用或未經實測**，上架前必須補齊：

| 能力 | 推論服務（`services/inference/`） | API 轉接（`adapters/router.py`） |
| --- | --- | --- |
| 翻譯 | MADLAD 已實作、未實測；OPUS-MT 未實作 | 已接，但主要與備援指向同一服務，備援無效 |
| TTS | 未實作（`NotImplementedError`） | 已接；主要與備援為不同容器，皆失敗時 App 改用手機內建語音 |
| LLM（對比解說、家教） | 未實作（`NotImplementedError`） | 已接；`LLM_MODEL` 留空時停用 |
| 發音評分 | 未實作（`NotImplementedError`） | 已接；`PRONOUNCE_IMPLS` 預設留空＝不評分，App 改為錄音回放對照 |
| ASR | Whisper 已實作、未實測（需確認 CPU 延遲在 30 秒內，以及中文輸出是否為繁體） | 已接 |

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
| 複習提醒（ADR-022） | FR-18 | 設定頁開啟「複習提醒」→ 首次詢問通知權限；拒絕時開關維持關閉並提示。提醒時間設為幾分鐘後、關閉 App → 收到通知（Android 可能晚幾分鐘），點擊後進入複習頁；Android 重新開機後仍會提醒。App（iOS）建置已由 CI 把關，實機行為需人工確認 |
| 離線複習音檔（T2.15） | NFR-13／FR-17.AC-3 | 連線時收藏數句 → 開飛航模式 → 複習（聽音選句、跟讀對照的「聽標準音」）1.0x 仍可播放（本機快取）；非 1.0x 語速離線時靜默略過 |
| 管理後台瀏覽器實測（T2.12） | FR-23 | API 層已由 CI `deploy-smoke` job 覆蓋（登入、權限、句庫生命週期）；剩餘人工：瀏覽器 UI 走查五面板（含 T3.04 社群審核：貢獻→核可→句庫出現、駁回→備註；`npm run dev`＋ADMIN_CODE），與 App 端顯示「修正後譯文」的端到端確認 |
| 社群貢獻流程實機（T3.04） | FR-28 | 實機 App：句庫頁「貢獻句子」→ 未勾 CC0 不能送出 → 勾選送出 → SnackBar「已送出」；後台核可後句庫頁出現該句（標示「社群貢獻」）且可一鍵收藏（機器譯文） |
| 裝置端 TTS／ASR 離線後備（T3.03） | FR-27 | 實機（Android/iOS）且裝置已安裝對應語言的語音包：①開飛航模式 → 跟讀對照「聽標準音」與複習仍可發音（裝置端合成）；②飛航模式下翻譯頁長按麥克風 → live 邊聽邊轉、放開填入輸入框；③裝置未裝該語言語音包 → 線上時自動走伺服器、離線時靜默不可用。單元測試已覆蓋分流邏輯（fake 注入），OS 引擎實際行為需實機 |

## 2. 🧑 需人類執行的任務（docs/08）

- **T0.11**：母語者校對參考譯文、招募錄音志工（`data/eval/` 的腳本與同意書已備妥）。
- **T0.14**：GPU 選型與實測——**已降級為未來選項（ADR-013，2026-12-15）**，CPU 自架結案。
- **T2.08 🧑 母語者複審**：`data/seed/confusion-rules.json` 的 78 條規則與說明文案（zh-Hant/en）。比對邏輯已移植並以 `confusion-rules.tests.json` 案例全數自動驗證；規則內容本身的語言學正確性需人工複審（新增/修訂規則日後經管理後台維護，T2.12）。
- **T3.04 🧑 CC0 文案法律確認**：App 貢獻對話框與後台的 CC0 同意文字（zh-Hant/en，`lib/l10n/*.arb` 的 `communityCc0`）——措辭是否足以構成明確同意，建議由具法律背景者過目；流程與時間戳記錄已自動化（ADR-014）。
- **T2.16 🧑 上架執行**：規劃與隱私政策草稿已備妥（`docs/launch/`：README 步驟＋費用、雙語隱私政策，🧑 標記處待填）。需本人辦理：商標查名、Apple Developer Program（US$99／年）與 Google Play（US$25 一次性）帳號、政策上線與提審。

## 3. 需要金鑰／帳號的外部服務（CLAUDE.md §7：不得自行申請）

- ~~**推播通知**（T1.18 範疇）~~：改採本機通知（ADR-022），不需要 FCM／APNs 金鑰。剩餘人工：實機確認，見 §1。
- **T2.01 登入**：Email magic link 需 SMTP 寄信服務；Google／Apple 需開發者帳號與 OAuth 憑證。取得前訪客模式為唯一身分機制。

## 4. 規格缺口（待產品決策）

| 缺口 | 現況 | 需要的決定 |
| --- | --- | --- |
| ~~`PUT /v1/me/consent` 的 `keep_recordings` 無 DB 欄位~~ | **已決策結案（ADR-011，2026-12-15）**：自契約移除，錄音一律評分後刪除 | 無 |
| ~~FR-13.AC-2 交錯播放的「母語」段~~ | **已決策結案（ADR-012，2026-12-15）**：母語段以裝置端 TTS 合成，不新增 phrase 端點 | 無 |

（原第三列「混淆點規則後台維護」已於 T2.12 落地——`/v1/admin/confusion-rules` CRUD 端點（`services/api`，`test_v1_admin.py` 覆蓋）與後台 `RulesPanel` UI 皆已實作，openapi 契約同步，不再列為缺口。）

## 5. 已知延後項

- ~~**App material_ui 遷移**~~ **已完成（2026-12-15）**：Radio API 遷移 `RadioGroup`、11 項一般 lint、33 項 `flutter/material.dart` → `material_ui` import 替換（32 檔，l10n 生成檔隨 gen-l10n 再生一致）全部落地，flutter analyze **0 issue**；`material_ui` ^1.14.0（BSD-3-Clause）已記入 `THIRD_PARTY_LICENSES.md`。
- ~~**效能 NFR（NFR-01～03）**~~ **已決策結案（ADR-013，2026-12-15）**：CPU 自架為正式支援，以 `deploy-smoke` 雲端實測結案；GPU 模式（T0.14）降級為未來選項。

## 6. 環境備忘

- 本機 Docker 非必要：CI 已涵蓋全棧冒煙（compose-smoke job）。
- 本機跑 DB 整合測試：`docker compose -f docker-compose.dev.yml up -d postgres redis` 後
  `DATABASE_URL_TEST=postgresql+psycopg://nonlyphony:nonlyphony@localhost:55433/nonlyphony`。

## 7. 暫停時的狀態與接續順序（2026-12-27）

2026-12-27 完成五批修正（PR #1–#5），內容見各 PR 說明與 ADR-018～022。不需要外部條件的開發項已做完，恢復時依序進行：

| 順序 | 項目 | 需要先備妥 |
| --- | --- | --- |
| 1 | 實測翻譯（MADLAD）與 ASR（Whisper）；修正翻譯備援 | 開發環境可連 `huggingface.co` |
| 2 | 實作 TTS、發音評分 | 同上；確認 `wav2vec2-lv-60-espeak-cv-ft` 授權（`THIRD_PARTY_LICENSES.md`） |
| 3 | 實作對比解說與 AI 家教 | 🧑 選定開源 LLM |
| 4 | 登入與跨裝置同步（T2.01、T2.02） | 🧑 SMTP 與 Google／Apple 登入憑證 |
| 5 | 實機驗收（§1） | 🧑 Android、iOS 手機 |
| 6 | 上架（T2.16） | 🧑 App 圖示、商標與法務、開發者帳號、簽署金鑰 |

恢復時留意：

- CI 的 Flutter 用 stable 最新版、App 的 `pubspec.lock` 未納入版控，隔一段時間後 App 相關 job 可能因新版而失敗，先跑一次 CI 再動工。
- `flutter_tts` 尚未支援 iOS 的 Swift Package Manager，未來的 Flutter 版本會視為錯誤，屆時須更新或更換。
- 對外公開伺服器前，依 `deploy/README.md` §5 啟用新訪客限流（預設關閉）。
