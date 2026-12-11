"""後台設定表與官方句庫停用欄（T2.12、FR-23）

Revision ID: 0002
Revises: 0001
Create Date: 2026-12-11
"""

from __future__ import annotations

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0002"
down_revision: str | None = "0001"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

# 與 db/schema.sql 同步（test_schema_matches_schema_sql 逐行驗證所有遷移的串接 SQL）
SQL = sa.text(
    """
ALTER TABLE phrase ADD COLUMN
    active             BOOLEAN NOT NULL DEFAULT TRUE;

CREATE TABLE app_setting (
    key                TEXT PRIMARY KEY,
    value              JSONB NOT NULL,
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);
"""
)


def upgrade() -> None:
    op.execute(SQL)


def downgrade() -> None:
    op.execute(
        """
ALTER TABLE phrase DROP COLUMN IF EXISTS active;
DROP TABLE IF EXISTS app_setting;
        """
    )
