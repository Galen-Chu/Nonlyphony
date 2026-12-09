# db/ — 資料庫綱要來源

- `schema.sql`：PostgreSQL 16 初始綱要（docs/03-data-model.md 的完整 DDL）。
- Alembic 遷移位於 `services/api/migrations/`（初始版本內嵌本檔內容；api 容器自足）。
  `services/api/tests/test_migration_seed.py` 驗證兩者保持同步。
