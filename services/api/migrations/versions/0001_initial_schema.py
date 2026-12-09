"""初始綱要（對應 db/schema.sql）

Revision ID: 0001
Revises:
Create Date: 2026-12-09
"""

from __future__ import annotations

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0001"
down_revision: str | None = None
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

# 與 db/schema.sql 完全一致（測試 test_migration_matches_schema_sql 會驗證兩者同步）
SCHEMA_SQL = sa.text(
    """
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 語言設定（由 data/seed/languages.json 匯入）
CREATE TABLE language (
    lang_code          TEXT PRIMARY KEY,
    name_en            TEXT NOT NULL,
    name_zh_hant       TEXT NOT NULL,
    family             TEXT NOT NULL,
    branch             TEXT,
    script             TEXT NOT NULL,
    romanization       TEXT,
    is_target          BOOLEAN NOT NULL DEFAULT FALSE,
    is_native_ui       BOOLEAN NOT NULL DEFAULT FALSE,
    tts_supported      BOOLEAN NOT NULL DEFAULT FALSE,
    asr_supported      BOOLEAN NOT NULL DEFAULT FALSE,
    pronounce_supported BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE app_user (
    user_id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    device_id_hash     TEXT UNIQUE,
    email              TEXT UNIQUE,
    auth_provider      TEXT,
    native_lang        TEXT NOT NULL REFERENCES language(lang_code),
    role               TEXT NOT NULL DEFAULT 'user'
                       CHECK (role IN ('user','content_admin','system_admin')),
    research_consent   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at         TIMESTAMPTZ
);

CREATE TABLE user_language (
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    lang_code          TEXT NOT NULL REFERENCES language(lang_code),
    position           SMALLINT NOT NULL,
    active             BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (user_id, lang_code)
);

CREATE TABLE phrase (
    phrase_id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_text        TEXT NOT NULL CHECK (char_length(source_text) BETWEEN 1 AND 200),
    source_lang        TEXT NOT NULL,
    lang_confidence    REAL,
    text_hash          TEXT NOT NULL,
    origin             TEXT NOT NULL DEFAULT 'user' CHECK (origin IN ('user','official')),
    topic              TEXT,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (text_hash, origin)
);

CREATE TABLE phrase_variant (
    variant_id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phrase_id          UUID NOT NULL REFERENCES phrase(phrase_id) ON DELETE CASCADE,
    lang_code          TEXT NOT NULL REFERENCES language(lang_code),
    register           TEXT NOT NULL DEFAULT 'neutral' CHECK (register IN ('neutral','formal','casual')),
    text               TEXT NOT NULL,
    romanization       TEXT,
    ipa                TEXT,
    is_source          BOOLEAN NOT NULL DEFAULT FALSE,
    provider           TEXT NOT NULL,
    reviewed           BOOLEAN NOT NULL DEFAULT FALSE,
    alignment          JSONB,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    superseded_by      UUID REFERENCES phrase_variant(variant_id)
);
CREATE UNIQUE INDEX uq_variant_current
    ON phrase_variant (phrase_id, lang_code, register) WHERE superseded_by IS NULL;

CREATE TABLE variant_audio (
    variant_id         UUID NOT NULL REFERENCES phrase_variant(variant_id) ON DELETE CASCADE,
    speed              NUMERIC(3,2) NOT NULL CHECK (speed IN (0.50,0.75,1.00,1.25,1.50)),
    voice              TEXT NOT NULL,
    object_key         TEXT NOT NULL,
    duration_ms        INTEGER,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (variant_id, speed, voice)
);

CREATE TABLE contrast_note (
    note_id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phrase_id          UUID NOT NULL REFERENCES phrase(phrase_id) ON DELETE CASCADE,
    explain_lang       TEXT NOT NULL,
    langs              TEXT[] NOT NULL,
    content            JSONB NOT NULL,
    provider           TEXT NOT NULL,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (phrase_id, explain_lang, langs)
);

CREATE TABLE confusion_rule (
    rule_id            TEXT PRIMARY KEY,
    type               TEXT NOT NULL CHECK (type IN ('pronunciation','false_friend','spelling','word_order')),
    lang_a             TEXT NOT NULL REFERENCES language(lang_code),
    lang_b             TEXT REFERENCES language(lang_code),
    pattern            JSONB NOT NULL,
    explanation        JSONB NOT NULL,
    enabled            BOOLEAN NOT NULL DEFAULT TRUE,
    reviewed_by        TEXT,
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE card (
    card_id            UUID PRIMARY KEY,
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    variant_id         UUID NOT NULL REFERENCES phrase_variant(variant_id),
    stability          REAL NOT NULL DEFAULT 0,
    difficulty         REAL NOT NULL DEFAULT 0,
    reps               INTEGER NOT NULL DEFAULT 0,
    lapses             INTEGER NOT NULL DEFAULT 0,
    state              TEXT NOT NULL DEFAULT 'new' CHECK (state IN ('new','learning','review','relearning')),
    due_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted            BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (user_id, variant_id)
);
CREATE INDEX ix_card_due ON card (user_id, due_at) WHERE deleted = FALSE;

CREATE TABLE review_log (
    log_id             UUID PRIMARY KEY,
    card_id            UUID NOT NULL REFERENCES card(card_id) ON DELETE CASCADE,
    question_type      TEXT NOT NULL CHECK (question_type IN ('speak_from_native','listen_choose','cloze')),
    rating             SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 4),
    correct            BOOLEAN NOT NULL,
    confused_with_lang TEXT REFERENCES language(lang_code),
    pronunciation_grade TEXT CHECK (pronunciation_grade IN ('great','good','try_again')),
    is_delayed_test    BOOLEAN NOT NULL DEFAULT FALSE,
    reviewed_at        TIMESTAMPTZ NOT NULL
);

CREATE TABLE pronunciation_attempt (
    attempt_id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    variant_id         UUID NOT NULL REFERENCES phrase_variant(variant_id),
    score              REAL,
    grade              TEXT CHECK (grade IN ('great','good','try_again')),
    word_scores        JSONB,
    audio_kept         BOOLEAN NOT NULL DEFAULT FALSE,
    audio_object_key   TEXT,
    model              TEXT NOT NULL,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE translation_report (
    report_id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    variant_id         UUID NOT NULL REFERENCES phrase_variant(variant_id),
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    category           TEXT NOT NULL CHECK (category IN ('wrong_meaning','unnatural','wrong_romanization','offensive','other')),
    note               TEXT,
    status             TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','fixed','rejected')),
    resolved_by        UUID REFERENCES app_user(user_id),
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (variant_id, user_id)
);

CREATE TABLE experiment (
    exp_id             TEXT PRIMARY KEY,
    name               TEXT NOT NULL,
    groups             JSONB NOT NULL,
    active             BOOLEAN NOT NULL DEFAULT TRUE,
    started_at         TIMESTAMPTZ,
    ended_at           TIMESTAMPTZ
);

CREATE TABLE experiment_assignment (
    exp_id             TEXT NOT NULL REFERENCES experiment(exp_id),
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    group_key          TEXT NOT NULL,
    assigned_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (exp_id, user_id)
);

CREATE TABLE usage_daily (
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    day                DATE NOT NULL,
    translations       INTEGER NOT NULL DEFAULT 0,
    pronunciation_checks INTEGER NOT NULL DEFAULT 0,
    tutor_questions    INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (user_id, day)
);
"""
)


def upgrade() -> None:
    op.execute(SCHEMA_SQL)


def downgrade() -> None:
    op.execute(
        """
DROP TABLE IF EXISTS usage_daily, experiment_assignment, experiment,
  translation_report, pronunciation_attempt, review_log, card,
  confusion_rule, contrast_note, variant_audio, phrase_variant,
  phrase, user_language, app_user, language CASCADE;
DROP EXTENSION IF EXISTS pgcrypto;
        """
    )
