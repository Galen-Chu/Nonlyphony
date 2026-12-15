-- Nonlyphony 不只譯 — PostgreSQL 16 初始綱要
-- 對應 docs/03-data-model.md。實作時請轉為 Alembic 初始遷移。

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 語言設定（由 data/seed/languages.json 匯入）
CREATE TABLE language (
    lang_code          TEXT PRIMARY KEY,              -- BCP-47：en, ja, ko, es, fr, de, zh-Hant
    name_en            TEXT NOT NULL,
    name_zh_hant       TEXT NOT NULL,
    family             TEXT NOT NULL,                 -- 例：germanic, romance, japonic, koreanic, sinitic
    branch             TEXT,                          -- 語支，用於干擾提示
    script             TEXT NOT NULL,                 -- Latn, Jpan, Kore, Hant
    romanization       TEXT,                          -- hepburn, revised, ipa, NULL
    is_target          BOOLEAN NOT NULL DEFAULT FALSE,
    is_native_ui       BOOLEAN NOT NULL DEFAULT FALSE,
    tts_supported      BOOLEAN NOT NULL DEFAULT FALSE,
    asr_supported      BOOLEAN NOT NULL DEFAULT FALSE,
    pronounce_supported BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE app_user (
    user_id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    device_id_hash     TEXT UNIQUE,                   -- 訪客：裝置匿名 ID 的雜湊
    email              TEXT UNIQUE,                   -- 選填；訪客為 NULL
    auth_provider      TEXT,                          -- email, google, apple, NULL
    native_lang        TEXT NOT NULL REFERENCES language(lang_code),
    role               TEXT NOT NULL DEFAULT 'user'   -- user, content_admin, system_admin
                       CHECK (role IN ('user','content_admin','system_admin')),
    research_consent   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at         TIMESTAMPTZ
);

CREATE TABLE user_language (
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    lang_code          TEXT NOT NULL REFERENCES language(lang_code),
    position           SMALLINT NOT NULL,             -- 顯示與和聲播放順序
    active             BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (user_id, lang_code)
);

CREATE TABLE phrase (
    phrase_id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_text        TEXT NOT NULL CHECK (char_length(source_text) BETWEEN 1 AND 200),
    source_lang        TEXT NOT NULL,                 -- 可為任何語言，不必在 language 表
    lang_confidence    REAL,
    text_hash          TEXT NOT NULL,                 -- sha256(normalize(source_text) || source_lang)
    origin             TEXT NOT NULL DEFAULT 'user',
    CHECK (origin IN ('user','official','community')), -- community＝社群貢獻（T3.04，CC0）
    topic              TEXT,                          -- 句庫主題：travel, work, daily
    active             BOOLEAN NOT NULL DEFAULT TRUE, -- 停用後 App 端句庫不再顯示（FR-23）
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
    is_source          BOOLEAN NOT NULL DEFAULT FALSE, -- 輸入語言即目標語言時為 TRUE（FR-04.AC-4）
    provider           TEXT NOT NULL,                 -- madlad400-3b, opus-mt, human ...
    reviewed           BOOLEAN NOT NULL DEFAULT FALSE,
    alignment          JSONB,                         -- 詞對齊（FR-10）
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    superseded_by      UUID REFERENCES phrase_variant(variant_id)
);
CREATE UNIQUE INDEX uq_variant_current
    ON phrase_variant (phrase_id, lang_code, register) WHERE superseded_by IS NULL;

CREATE TABLE community_contribution (
    contribution_id  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_text      TEXT NOT NULL CHECK (char_length(source_text) BETWEEN 1 AND 200),
    source_lang      TEXT NOT NULL,                   -- 貢獻者母語（句庫以母語呈現，FR-20）
    text_hash        TEXT NOT NULL,                   -- 同 phrase.text_hash 公式
    topic            TEXT,                            -- travel, work, daily；NULL＝不指定
    status           TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','rejected')),
    submitted_by     UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    cc0_consented_at TIMESTAMPTZ NOT NULL,            -- 貢獻者同意 CC0 的時間戳（ADR-014）
    phrase_id        UUID REFERENCES phrase(phrase_id), -- 審核通過後建立的社群句
    reviewed_by      UUID REFERENCES app_user(user_id),
    review_note      TEXT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    reviewed_at      TIMESTAMPTZ,
    UNIQUE (text_hash)                                -- 同一句只收一次貢獻
);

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
    explain_lang       TEXT NOT NULL,                 -- 解說語言 = 使用者母語
    langs              TEXT[] NOT NULL,               -- 涵蓋的目標語言組合（排序後）
    content            JSONB NOT NULL,                -- 結構見 docs/05 §4
    provider           TEXT NOT NULL,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (phrase_id, explain_lang, langs)
);

CREATE TABLE confusion_rule (
    rule_id            TEXT PRIMARY KEY,              -- 例：es-fr-false-friend-embarazada
    type               TEXT NOT NULL CHECK (type IN ('pronunciation','false_friend','spelling','word_order')),
    lang_a             TEXT NOT NULL REFERENCES language(lang_code),
    lang_b             TEXT REFERENCES language(lang_code),
    pattern            JSONB NOT NULL,                -- 比對條件，見 docs/05 §3
    explanation        JSONB NOT NULL,                -- {"zh-Hant": "...", "en": "..."}
    enabled            BOOLEAN NOT NULL DEFAULT TRUE,
    reviewed_by        TEXT,
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 以下為「登入者同步」或「A/B 參與者上傳」的資料；訪客資料預設只在裝置本機（drift）
CREATE TABLE card (
    card_id            UUID PRIMARY KEY,              -- 由裝置產生，同步時沿用
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    variant_id         UUID NOT NULL REFERENCES phrase_variant(variant_id),
    stability          REAL NOT NULL DEFAULT 0,       -- FSRS
    difficulty         REAL NOT NULL DEFAULT 0,       -- FSRS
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
    rating             SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 4), -- FSRS：1 Again 2 Hard 3 Good 4 Easy
    correct            BOOLEAN NOT NULL,
    confused_with_lang TEXT REFERENCES language(lang_code),
    pronunciation_grade TEXT CHECK (pronunciation_grade IN ('great','good','try_again')),
    is_delayed_test    BOOLEAN NOT NULL DEFAULT FALSE, -- A/B 7 日延遲測驗
    reviewed_at        TIMESTAMPTZ NOT NULL
);

CREATE TABLE pronunciation_attempt (
    attempt_id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    variant_id         UUID NOT NULL REFERENCES phrase_variant(variant_id),
    score              REAL,                          -- 0–100
    grade              TEXT CHECK (grade IN ('great','good','try_again')),
    word_scores        JSONB,                         -- [{word, score, grade, phonemes:[...]}]
    audio_kept         BOOLEAN NOT NULL DEFAULT FALSE,
    audio_object_key   TEXT,                          -- 只有 audio_kept = TRUE 時有值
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
    exp_id             TEXT PRIMARY KEY,              -- 例：ab-2027-mono-vs-multi
    name               TEXT NOT NULL,
    groups             JSONB NOT NULL,                -- {"A": {"max_langs":1}, "B": {"min_langs":2,"max_langs":3}}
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

-- 用量計數以 Redis 為主；此表保存每日彙總供後台檢視
CREATE TABLE usage_daily (
    user_id            UUID NOT NULL REFERENCES app_user(user_id) ON DELETE CASCADE,
    day                DATE NOT NULL,
    translations       INTEGER NOT NULL DEFAULT 0,
    pronunciation_checks INTEGER NOT NULL DEFAULT 0,
    tutor_questions    INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (user_id, day)
);

-- 後台可調整的執行設定（FR-23：每日上限、模型實作順序）；value 為 JSON
CREATE TABLE app_setting (
    key                TEXT PRIMARY KEY,
    value              JSONB NOT NULL,
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);
