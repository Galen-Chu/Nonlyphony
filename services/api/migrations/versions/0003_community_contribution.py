"""社群句庫貢獻（T3.04、ADR-014 CC0）：phrase.origin 加 community、貢獻審核表

Revision ID: 0003
Revises: 0002
Create Date: 2026-12-15
"""

from __future__ import annotations

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0003"
down_revision: str | None = "0002"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

# 與 db/schema.sql 同步（test_schema_matches_schema_sql 逐行驗證所有遷移的串接 SQL）
SQL = sa.text(
    """
ALTER TABLE phrase DROP CONSTRAINT phrase_origin_check;
ALTER TABLE phrase ADD CONSTRAINT phrase_origin_check
    CHECK (origin IN ('user','official','community'));

CREATE TABLE community_contribution (
    contribution_id  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_text      TEXT NOT NULL CHECK (char_length(source_text) BETWEEN 1 AND 200),
    source_lang      TEXT NOT NULL,
    text_hash        TEXT NOT NULL,
    topic            TEXT,
    status           TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','rejected')),
    submitted_by     UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    cc0_consented_at TIMESTAMPTZ NOT NULL,
    phrase_id        UUID REFERENCES phrase(phrase_id),
    reviewed_by      UUID REFERENCES app_user(user_id),
    review_note      TEXT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    reviewed_at      TIMESTAMPTZ,
    UNIQUE (text_hash)
);
"""
)


def upgrade() -> None:
    op.execute(SQL)


def downgrade() -> None:
    op.execute(
        sa.text(
            """
DROP TABLE community_contribution;
ALTER TABLE phrase DROP CONSTRAINT phrase_origin_check;
ALTER TABLE phrase ADD CONSTRAINT phrase_origin_check
    CHECK (origin IN ('user','official'));
"""
        )
    )
