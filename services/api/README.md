# services/api — Nonlyphony API

Python 3.12+ FastAPI 模組化單體。規格：`docs/api/openapi.yaml`（契約）、`docs/02-architecture.md`。

## 結構

```
app/
  main.py          # create_app、/healthz、/readyz、統一錯誤處理
  core/            # settings（env）、jwt、errors
  adapters/        # 模型轉接層（docs/06 §1）：介面、Router、mock 與 HTTP 實作
  db/              # async engine / session（SQLAlchemy 2）
  seed.py          # data/seed/ 匯入（冪等）
migrations/        # Alembic（初始版本對應 repo 根目錄 db/schema.sql）
tests/             # pytest（含 db 標記的整合測試）
```

> 綱要單一來源是 repo 根目錄的 `db/schema.sql`；Alembic 檔放在 `services/api/migrations/`
> 讓 api 容器自足（遷移不需整個 repo）。`tests/test_migration_seed.py` 會驗證兩者同步。

## 開發

```bash
python -m venv .venv && . .venv/bin/activate   # Windows: .venv\Scripts\Activate.ps1
pip install --require-hashes -r requirements-dev.lock && pip install --no-deps -e .

pytest                      # 單元測試
DATABASE_URL_TEST=postgresql+psycopg://nonlyphony:nonlyphony@localhost:55433/nonlyphony pytest
                            # 含 db 整合測試（先 make dev 或 docker compose up -d postgres）
ruff check . && ruff format --check .
mypy app
```

## 轉接層

- 業務程式只能依賴 `app/adapters/base.py` 的 Protocol（CLAUDE.md §3）。
- `AdapterRouter`：依設定順序嘗試實作、逾時切換（NFR-05）；逾時值在 `app/core/settings.py`。
- 開發環境 `INFERENCE_PROFILE=mock` 使用 mock 實作；`cpu|gpu` 改走 HTTP 實作呼叫
  `services/inference/*` 容器（服務位址目前固定為 compose 服務名，階段 1 隨 T1.04 上設定化）。

## 更新相依套件

版本固定在 `requirements.lock`（正式）與 `requirements-dev.lock`（含測試工具），含雜湊驗證。
修改 `pyproject.toml` 後，或要更新套件時（加上 `--upgrade`），依序執行：

```bash
uv pip compile pyproject.toml --universal --python-version 3.12 --generate-hashes --no-header -o requirements.lock
```

```bash
uv pip compile pyproject.toml --extra dev --universal --python-version 3.12 --generate-hashes --no-header -c requirements.lock -o requirements-dev.lock
```
