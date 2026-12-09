# CLAUDE.md — Nonlyphony 不只譯 開發守則

本檔是開發 Agent 每次工作的起點。規格以 `docs/` 為準；本檔與規格衝突時，以規格為準並回報衝突。

## 1. 專案概要

- 多語對比學習 App：一句輸入（任何語言）→ 2–6 種目標語言翻譯 + 拼音／音標 + 對比解說 + TTS 朗讀 + 跟讀發音評分 + 交錯間隔複習。
- 免費開源（MIT），不得加入付費、廣告、追蹤式分析等商業化設計。
- 首批目標語言：`en` `ja` `ko` `es` `fr` `de`；介面語言：`zh-Hant` `en`。
- 核心假設需由 A/B 測試驗證（`docs/07-ab-test-plan.md`），埋點與分組是 P0。

## 2. 儲存庫結構（monorepo）

```
apps/
  mobile/          # Flutter App（iOS、Android）
  admin/           # React 管理後台（Vite + TypeScript）
services/
  api/             # Python 3.12 + FastAPI：業務邏輯、模型轉接層
  inference/       # 各模型推論服務（每個能力一個容器）
    translate/     # MADLAD-400-MT（備援 OPUS-MT）
    tts/           # Qwen3-TTS（備援 Kokoro-82M）
    asr/           # Whisper（含語言偵測）
    pronounce/     # wav2vec2 音素辨識 + GOP 評分
    llm/           # 開源 LLM（對比解說、AI 家教）
packages/
  api-client/      # 由 docs/api/openapi.yaml 產生的 Dart 與 TS 客戶端
db/
  migrations/      # Alembic 遷移，初始版本對應 db/schema.sql
data/seed/         # 種子資料
deploy/            # docker-compose、自架部署說明
docs/              # 規格（本交付包的 docs/ 與 design/ 放這裡）
```

## 3. 技術慣例

- **API 先行**：`docs/api/openapi.yaml` 是契約。改 API 先改規格，再改實作與客戶端。
- **後端**：FastAPI + SQLAlchemy 2.x + Alembic + Pydantic v2；型別檢查 `mypy --strict`；格式 `ruff`。
- **模型轉接層**：業務程式只能呼叫 `services/api/app/adapters/` 的介面（見 `docs/06`），不得直接呼叫推論服務或第三方 API。每個能力至少可切換 2 個實作。
- **App**：Flutter 3.x、Riverpod 狀態管理、go_router；本機資料庫 drift（SQLite）；所有文字走 `l10n`（`zh-Hant`、`en`），不得寫死字串。
- **語言色彩**：只從 `design/design-tokens.json` 讀；顏色不可作為辨識語言的唯一依據，必須同時顯示語言代碼或名稱（NFR-12）。
- **隱私**：錄音預設評分後刪除；不得記錄輸入原文到分析事件；訪客資料只存裝置（見 `docs/03`）。
- **授權**：新增任何相依套件或模型前，確認授權為 MIT、BSD、Apache 2.0、CC-BY 等可商用授權。GPL 元件只能以獨立程序或獨立服務呼叫，不得連結進主程式。非商業授權（如 NLLB-200、XTTS-v2）一律不得使用。

## 4. 常用指令（建立專案骨架時一併實作）

```bash
make dev            # docker compose up：api、postgres、redis、minio、推論服務（CPU 模式）
make test           # 後端 pytest（含 tests/confusion_rules）+ App flutter test + 後台 vitest
make lint           # ruff、mypy、dart analyze、eslint
make openapi-check  # 驗證 openapi.yaml 並重新產生客戶端，確認無差異
make seed           # 匯入 data/seed/
```

## 5. 工作流程

1. 從 `docs/08-roadmap-and-tasks.md` 取下一個未完成、相依已完成的任務。
2. 讀對應 FR 的驗收條件（`docs/01`）。驗收條件不清楚時，提出問題，不自行猜測產品行為。
3. 先寫測試（驗收條件即測試案例），再實作。
4. 每個合併請求只處理 1–2 項需求，標題含任務編號與 FR 編號，例如 `T1.04 FR-04 多語翻譯串流`。
5. 合併請求說明列出：完成的驗收條件、未完成項目、需要人類決定的事。

## 6. 完成定義（Definition of Done）

- 對應 FR 的所有驗收條件都有自動測試且通過。
- `make lint`、`make test`、`make openapi-check` 全部通過。
- 新增 UI 已支援 `zh-Hant` 與 `en`、深色模式、系統字型放大。
- 新增相依套件的授權已記錄在 `THIRD_PARTY_LICENSES.md`。
- 若改動資料庫，附 Alembic 遷移並更新 `docs/03-data-model.md`。

## 7. 必須停下來問人類的情況

- 規格之間互相矛盾，或驗收條件無法實作。
- 需要引入新的模型、或改變模型選型。
- 任何涉及授權、隱私、使用者資料保存期限的決定。
- 需要付費服務、帳號申請、金鑰或雲端資源。
