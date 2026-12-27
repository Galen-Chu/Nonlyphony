# Nonlyphony 不只譯

> 多語音翻譯學習系統｜免費開源（MIT）｜多語並排＝對比學習，而不是混淆

輸入任何語言的一句話，系統同時產生英、日、韓、西、法、德等目標語言的翻譯、拼音或音標、對比解說與標準發音，並以跟讀錄音回饋訓練發音；以「控制語言干擾」的學習設計，讓多語並排成為對比學習。

> **目前狀態（2026-12-27）**：開發暫停。功能可用模擬模型（mock）完整試用，真實 AI 模型尚未接好，不適合正式使用。進度與接續順序見 [`docs/manual-acceptance.md`](docs/manual-acceptance.md) §7。

- 需求與規格：[`docs/`](docs/)（系統分析 `docs/00-SA-v1.0.md`、驗收條件 `docs/01-requirements-acceptance.md`、任務清單 `docs/08-roadmap-and-tasks.md`）
- 開發守則：[`CLAUDE.md`](CLAUDE.md)
- 貢獻指南：[`CONTRIBUTING.md`](CONTRIBUTING.md)

## 儲存庫結構

```
apps/
  mobile/          # Flutter App（iOS、Android）
  admin/           # React 管理後台（Vite + TypeScript）
services/
  api/             # Python 3.12+ FastAPI：業務邏輯、模型轉接層
  inference/       # 推論服務（每個能力一個容器：translate/tts/asr/pronounce/llm）
packages/
  api-client/      # 由 docs/api/openapi.yaml 產生的 Dart 與 TS 客戶端
db/                # schema.sql（綱要來源）＋ services/api/migrations（Alembic）
data/seed/         # 語言設定、入門句庫、混淆點規則
deploy/            # 自架部署（docker-compose）
docs/              # 規格與設計（含 docs/design/）
tests/confusion_rules/  # 混淆點規則參考實作與測試（78 項）
scripts/eval/      # 階段 0 模型實測腳本
```

## 快速開發

需求：Python 3.12+、Node 20+、Flutter stable、Docker。

```bash
# 後端（services/api）
cd services/api
python -m venv .venv && . .venv/bin/activate   # Windows: .venv\Scripts\Activate.ps1
pip install --require-hashes -r requirements-dev.lock && pip install --no-deps -e .

# 本機一鍵環境（mock 推論模式，不需 GPU）
make dev

# 驗證
make lint           # ruff、mypy --strict、dart analyze
make test           # pytest（含 tests/confusion_rules）＋ flutter test
make openapi-check  # 驗證 openapi.yaml 並重新產生客戶端，確認無差異
make seed           # 匯入 data/seed/ 到資料庫
```

各子專案的細節見其目錄內的 README。

## 授權

MIT（見 [`LICENSE`](LICENSE)）。AI 模型皆採權重授權可商用之開源模型；第三方授權清單見 [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md)。
