# AGENTS.md — Nonlyphony 不只譯 開發守則

給在本倉庫工作的開發 Agent（人或 AI）。規格的唯一依據是 `docs/`（SA、需求驗收、
架構、路線圖）；本檔補充執行規則與實務知識。兩者衝突時以規格為準並回報衝突。

## 1. 專案概要

- 多語對比學習 App：一句輸入（任何語言）→ 2–6 種目標語言翻譯 + 拼音／音標 +
  對比解說 + TTS 朗讀 + 跟讀發音評分 + 交錯間隔複習。
- 免費開源（MIT），不得加入付費、廣告、追蹤式分析等商業化設計（ADR-001）。
- 首批目標語言：`en` `ja` `ko` `es` `fr` `de`；介面語言：`zh-Hant` `en`。
- 核心假設需由 A/B 測試驗證（`docs/07-ab-test-plan.md`），埋點與分組是 P0。

**現況（2026-12-27 更正）**：SA 13 節階段 0–3 的 App、API、管理後台與模型轉接層已完成，
但**真實模型多數尚未接上**：TTS、LLM、發音評分的推論實作未完成，ASR、發音評分、
語言偵測在 API 端固定用 mock；CI 只驗證 mock 模式。缺口清單見
`docs/manual-acceptance.md` §0。其餘為 🧑 人工項（同檔）：
T2.16 上架（規劃在 `docs/launch/`）、T0.11 母語者校對、T2.08 規則複審、
T3.04 CC0 文案法律確認、實機人工驗收。

## 2. 儲存庫結構（monorepo）

```
apps/mobile/       Flutter App（iOS、Android）
apps/admin/        React 管理後台（Vite + TypeScript）
services/api/      Python 3.12 + FastAPI（業務邏輯、模型轉接層；venv 在 .venv/）
services/inference/ 各模型推論服務（translate/tts/asr/pronounce/llm，一能力一容器）
packages/api-client/ 由 docs/api/openapi.yaml 產生的 Dart(dart-dio) 與 TS(typescript-axios) 客戶端
db/schema.sql      DDL 單一來源（遷移的內嵌 SQL 必須逐行涵蓋它）
data/seed/         種子資料
deploy/            docker-compose、自架部署說明
docs/              規格（SA、01 需求驗收、03 資料模型、08 路線圖、09 ADR、manual-acceptance）
```

## 3. 技術慣例

- **API 先行**：`docs/api/openapi.yaml` 是契約。改 API 先改規格，再改實作與客戶端。
- **後端**：FastAPI + SQLAlchemy 2.x + Alembic + Pydantic v2；`mypy --strict`；`ruff`（check＋format）。
- **模型轉接層**：業務程式只能呼叫 `services/api/app/adapters/` 的介面（見 `docs/06`），
  不得直接呼叫推論服務或第三方 API。每個能力至少可切換 2 個實作。
- **App**：Flutter 3.x、Riverpod、go_router；本機資料庫 drift；所有文字走 `l10n`
  （`zh-Hant`、`en`），不得寫死字串。
- **語言色彩**：只從 `design/design-tokens.json` 讀；顏色不可作為辨識語言的唯一依據（NFR-12）。
- **隱私**：錄音一律評分後刪除（ADR-011，不提供保存選項）；不得記錄輸入原文到
  分析事件；訪客資料只存裝置（ADR-007）。
- **授權**：新增相依或模型前，確認 MIT／BSD／Apache 2.0／CC-BY 等可商用授權，
  記入 `THIRD_PARTY_LICENSES.md`。GPL 只能獨立程序呼叫；非商業授權一律不用。
- **資料庫**：改 schema 要同時改 `db/schema.sql` 與新增 Alembic 遷移（內嵌 SQL），
  `test_schema_matches_schema_sql` 會逐行驗證兩者一致。

## 4. 常用指令

```bash
make dev            # docker compose up：api、postgres、redis、minio、推論服務（CPU 模式）
make test-db-up     # 只起開發 postgres（埠 55433）供整合測試
make test           # 後端 pytest（含 tests/confusion_rules）+ App flutter test + 後台 vitest
make lint           # ruff check ＋ ruff format --check ＋ mypy --strict ＋ flutter analyze
make openapi-check  # 驗證 openapi.yaml 並重新產生客戶端，確認無差異（需 Docker）
make seed           # 匯入 data/seed/
```

- 後端測試帶 DB：`DATABASE_URL_TEST=postgresql+psycopg://nonlyphony:nonlyphony@localhost:55433/nonlyphony`
  （未設定時 DB 整合測試自動 skip，CI 才跑）。
- **改了 openapi.yaml 就必須再生客戶端**（CI 會 regenerate＋diff）：
  Docker 可用時 `make openapi-check`；不可用時下載
  `Maven Central 的 openapi-generator-cli 7.28.0 jar`（本機放 `.tools/`）以同參數
  `java -jar ... generate` 兩種語言，並刪除 `packages/api-client/*/doc/`。

## 5. 工作流程

1. 從 `docs/08-roadmap-and-tasks.md` 取下一個未完成、相依已完成的任務；讀對應 FR
   的驗收條件（`docs/01`）。驗收條件不清楚時，提出問題，不自行猜測產品行為。
2. 先寫測試（驗收條件即測試案例），再實作。
3. commit 標題帶任務編號與 FR 編號（如 `T3.04 FR-28 社群句庫貢獻流程`），
   直接 push 到 main（本專案實務；說明列出完成的驗收條件、未完成項、需人類決定的事）。
4. 做了規格沒寫的決定 → 記入 `docs/09-decisions-adr.md`（ADR 編號延續）。

## 6. 完成定義（DoD）與驗證鐵律

- 對應 FR 的所有驗收條件都有自動測試且通過；`make lint`、`make test`、
  `make openapi-check` 全部通過。
- 新增 UI 已支援 `zh-Hant` 與 `en`、深色模式、系統字型放大。
- **驗證鐵律（2026-12-15 三次 CI 敗的教訓）**：
  - **用 `make lint`／`make test` 當門檻，不要手動挑工具跑**——`make lint` 含
    `ruff format --check`，手動跑 ruff check 最容易漏掉它。
  - **門檻命令絕不可管過 `tail`/`head`**——pipe 會吃掉非零退出碼（「1 unsafe fix
    available」實為 Found 1 error）。一律 `; echo EXIT=$?` 明確確認。
  - CI 的 ruff 版本隨 PyPI 最新浮動（新版本會新增判定）；本地與 CI 不一致時，
    以容器重現 CI 環境：`docker run --rm -v <repo>:/repo -w /repo/services/api
    python:3.12-slim` 內 `pip install -e ".[dev]"` 後逐項跑（Git Bash 要
    `MSYS_NO_PATHCONV=1`）。

## 7. 必須停下來問人類的情況

- 規格之間互相矛盾，或驗收條件無法實作。
- 需要引入新的模型、或改變模型選型。
- 任何涉及授權、隱私、使用者資料保存期限的決定。
- 需要付費服務、帳號申請、金鑰或雲端資源。

## 8. 環境備忘（本機）

- Flutter SDK 在 `D:\flutter`（3.50.2）——**Git Bash 無 PATH，用完整路徑或 PowerShell**。
- 後端 venv：`services/api/.venv`（本機 Python 3.14；CI 用 3.12——見 §6 容器重現）。
- 本機 Docker 非必要（CI `deploy-smoke` 已涵蓋全棧冒煙）；跑 DB 整合測試才需要
  `make test-db-up`。
- push 用 Bash 工具（PowerShell 下 GCM 憑證會失敗；GCM OAuth 偶爾失效需人類重認證）。
- GitHub API 未認證限 60/hr——背景輪詢 CI 會耗盡額度，改看公開網頁
  （WebFetch actions/run 頁；注意其 15 分鐘快取要換 URL）。
