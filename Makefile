# Nonlyphony 不只譯 — 開發指令（定義見 CLAUDE.md §4）
# Windows 建議於 Git Bash / WSL 執行；或直接執行各 target 內的同等命令。

API_DIR := services/api
MOBILE_DIR := apps/mobile
COMPOSE_DEV := docker compose -f docker-compose.dev.yml

# 虛擬環境 Python（POSIX 與 Windows 兩種路徑）
VENV_PY := $(API_DIR)/.venv/bin/python
ifeq ($(OS),Windows_NT)
VENV_PY := $(API_DIR)/.venv/Scripts/python.exe
endif

# 開發資料庫（docker-compose.dev.yml 的 postgres 對外埠）
DEV_DB_URL ?= postgresql+psycopg://nonlyphony:nonlyphony@localhost:55433/nonlyphony
DEV_DB_URL_ASYNC ?= postgresql+asyncpg://nonlyphony:nonlyphony@localhost:55433/nonlyphony

# OpenAPI 產生器（固定版本，確保產出可重現）
GENERATOR_IMAGE := openapitools/openapi-generator-cli:v7.28.0
GENERATOR := docker run --rm -v $(CURDIR):/local $(GENERATOR_IMAGE)

.PHONY: dev dev-down test lint openapi-check seed fmt api-setup

## api-setup：建立後端虛擬環境並安裝相依
api-setup:
	python -m venv $(API_DIR)/.venv
	$(VENV_PY) -m pip install --require-hashes -r $(API_DIR)/requirements-dev.lock
	$(VENV_PY) -m pip install --no-deps -e $(API_DIR)

## dev：本機一鍵環境（api、postgres、redis、minio、推論服務 mock 模式）
dev:
	$(COMPOSE_DEV) up --build

dev-down:
	$(COMPOSE_DEV) down -v

## test：後端 pytest（含 tests/confusion_rules、DB 整合測試）＋ App flutter test
test: test-db-up
	cd $(API_DIR) && DATABASE_URL_TEST="$(DEV_DB_URL)" $(VENV_PY) -m pytest
	$(VENV_PY) -m pytest tests/confusion_rules
	cd $(MOBILE_DIR) && flutter test

# 起開發資料庫供整合測試（已啟動則無動作）
test-db-up:
	$(COMPOSE_DEV) up -d --wait postgres

## lint：ruff、mypy --strict、dart analyze
lint:
	cd $(API_DIR) && $(VENV_PY) -m ruff check . && $(VENV_PY) -m ruff format --check .
	cd $(API_DIR) && $(VENV_PY) -m mypy app
	cd $(MOBILE_DIR) && flutter analyze --no-fatal-infos

fmt:
	cd $(API_DIR) && $(VENV_PY) -m ruff format . && $(VENV_PY) -m ruff check --fix .

## openapi-check：驗證 openapi.yaml、重新產生客戶端、確認無差異
openapi-check:
	$(GENERATOR) validate -i /local/docs/api/openapi.yaml
	$(GENERATOR) generate -i /local/docs/api/openapi.yaml -g typescript-axios \
		-o /local/packages/api-client/ts \
		--additional-properties=npmName=@nonlyphony/api-client,supportsES6=true,withSeparateModelsAndApi=true,apiPackage=apis,modelPackage=models
	$(GENERATOR) generate -i /local/docs/api/openapi.yaml -g dart-dio \
		-o /local/packages/api-client/dart \
		--additional-properties=pubName=nonlyphony_api,serializableModels=false,nullSafe=true
	git diff --exit-code -- packages/api-client
	@echo "openapi-check OK：客戶端與規格一致"

## seed：遷移到最新版並匯入 data/seed/
seed:
	cd $(API_DIR) && DATABASE_URL="$(DEV_DB_URL)" $(VENV_PY) -m alembic upgrade head
	cd $(API_DIR) && DATABASE_URL="$(DEV_DB_URL)" $(VENV_PY) -m app.seed
