"""資料表定義（SQLAlchemy Core），欄位對應 db/schema.sql（單一來源）。"""

from __future__ import annotations

from sqlalchemy import (
    Boolean,
    Column,
    Date,
    DateTime,
    Float,
    Integer,
    MetaData,
    SmallInteger,
    Table,
    Text,
    Uuid,
    text,
)
from sqlalchemy.dialects.postgresql import ARRAY, JSONB

metadata = MetaData()

language = Table(
    "language",
    metadata,
    Column("lang_code", Text, primary_key=True),
    Column("name_en", Text, nullable=False),
    Column("name_zh_hant", Text, nullable=False),
    Column("family", Text, nullable=False),
    Column("branch", Text),
    Column("script", Text, nullable=False),
    Column("romanization", Text),
    Column("is_target", Boolean, nullable=False, server_default=text("false")),
    Column("is_native_ui", Boolean, nullable=False, server_default=text("false")),
    Column("tts_supported", Boolean, nullable=False, server_default=text("false")),
    Column("asr_supported", Boolean, nullable=False, server_default=text("false")),
    Column("pronounce_supported", Boolean, nullable=False, server_default=text("false")),
)

app_user = Table(
    "app_user",
    metadata,
    Column("user_id", Uuid, primary_key=True),
    Column("device_id_hash", Text, unique=True),
    Column("email", Text, unique=True),
    Column("auth_provider", Text),
    Column("native_lang", Text, nullable=False),
    Column("role", Text, nullable=False, server_default="user"),
    Column("research_consent", Boolean, nullable=False, server_default=text("false")),
    Column("created_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
    Column("deleted_at", DateTime(timezone=True)),
)

user_language = Table(
    "user_language",
    metadata,
    Column("user_id", Uuid, primary_key=True),
    Column("lang_code", Text, primary_key=True),
    Column("position", SmallInteger, nullable=False),
    Column("active", Boolean, nullable=False, server_default=text("true")),
)

phrase = Table(
    "phrase",
    metadata,
    Column("phrase_id", Uuid, primary_key=True),
    Column("source_text", Text, nullable=False),
    Column("source_lang", Text, nullable=False),
    Column("lang_confidence", Float),
    Column("text_hash", Text, nullable=False),
    Column("origin", Text, nullable=False, server_default="user"),
    Column("topic", Text),
    Column("active", Boolean, nullable=False, server_default=text("true")),
    Column("created_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
)

phrase_variant = Table(
    "phrase_variant",
    metadata,
    Column("variant_id", Uuid, primary_key=True),
    Column("phrase_id", Uuid, nullable=False),
    Column("lang_code", Text, nullable=False),
    Column("register", Text, nullable=False, server_default="neutral"),
    Column("text", Text, nullable=False),
    Column("romanization", Text),
    Column("ipa", Text),
    Column("is_source", Boolean, nullable=False, server_default=text("false")),
    Column("provider", Text, nullable=False),
    Column("reviewed", Boolean, nullable=False, server_default=text("false")),
    Column("alignment", JSONB),
    Column("created_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
    Column("superseded_by", Uuid),
)

variant_audio = Table(
    "variant_audio",
    metadata,
    Column("variant_id", Uuid, primary_key=True),
    Column("speed", Float, primary_key=True),
    Column("voice", Text, primary_key=True),
    Column("object_key", Text, nullable=False),
    Column("duration_ms", Integer),
    Column("created_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
)

community_contribution = Table(
    "community_contribution",
    metadata,
    Column("contribution_id", Uuid, primary_key=True),
    Column("source_text", Text, nullable=False),
    Column("source_lang", Text, nullable=False),
    Column("text_hash", Text, nullable=False),
    Column("topic", Text),
    Column("status", Text, nullable=False, server_default="pending"),
    Column("submitted_by", Uuid, nullable=False),
    Column(
        "cc0_consented_at", DateTime(timezone=True), nullable=False, server_default=text("now()")
    ),
    Column("phrase_id", Uuid),
    Column("reviewed_by", Uuid),
    Column("review_note", Text),
    Column("created_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
    Column("reviewed_at", DateTime(timezone=True)),
)

contrast_note = Table(
    "contrast_note",
    metadata,
    Column("note_id", Uuid, primary_key=True),
    Column("phrase_id", Uuid, nullable=False),
    Column("explain_lang", Text, nullable=False),
    Column("langs", ARRAY(Text), nullable=False),
    Column("content", JSONB, nullable=False),
    Column("provider", Text, nullable=False),
    Column("created_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
)

pronunciation_attempt = Table(
    "pronunciation_attempt",
    metadata,
    Column("attempt_id", Uuid, primary_key=True),
    Column("user_id", Uuid, nullable=False),
    Column("variant_id", Uuid, nullable=False),
    Column("score", Float),
    Column("grade", Text),
    Column("word_scores", JSONB),
    Column("audio_kept", Boolean, nullable=False, server_default=text("false")),
    Column("audio_object_key", Text),
    Column("model", Text, nullable=False),
    Column("created_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
)

translation_report = Table(
    "translation_report",
    metadata,
    Column("report_id", Uuid, primary_key=True),
    Column("variant_id", Uuid, nullable=False),
    Column("user_id", Uuid, nullable=False),
    Column("category", Text, nullable=False),
    Column("note", Text),
    Column("status", Text, nullable=False, server_default=text("'open'")),
    Column("resolved_by", Uuid),
    Column("created_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
)

experiment = Table(
    "experiment",
    metadata,
    Column("exp_id", Text, primary_key=True),
    Column("name", Text, nullable=False),
    Column("groups", JSONB, nullable=False),
    Column("active", Boolean, nullable=False, server_default=text("true")),
    Column("started_at", DateTime(timezone=True)),
    Column("ended_at", DateTime(timezone=True)),
)

experiment_assignment = Table(
    "experiment_assignment",
    metadata,
    Column("exp_id", Text, primary_key=True),
    Column("user_id", Uuid, primary_key=True),
    Column("group_key", Text, nullable=False),
    Column("assigned_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
)

card = Table(
    "card",
    metadata,
    Column("card_id", Uuid, primary_key=True),
    Column("user_id", Uuid, nullable=False),
    Column("variant_id", Uuid, nullable=False),
    Column("stability", Float, nullable=False, server_default=text("0")),
    Column("difficulty", Float, nullable=False, server_default=text("0")),
    Column("reps", Integer, nullable=False, server_default=text("0")),
    Column("lapses", Integer, nullable=False, server_default=text("0")),
    Column("state", Text, nullable=False, server_default=text("'new'")),
    Column("due_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
    Column("deleted", Boolean, nullable=False, server_default=text("false")),
    Column("updated_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
)

review_log = Table(
    "review_log",
    metadata,
    Column("log_id", Uuid, primary_key=True),
    Column("card_id", Uuid, nullable=False),
    Column("question_type", Text, nullable=False),
    Column("rating", Integer, nullable=False),
    Column("correct", Boolean, nullable=False),
    Column("confused_with_lang", Text),
    Column("pronunciation_grade", Text),
    Column("is_delayed_test", Boolean, nullable=False, server_default=text("false")),
    Column("reviewed_at", DateTime(timezone=True), nullable=False),
)

confusion_rule = Table(
    "confusion_rule",
    metadata,
    Column("rule_id", Text, primary_key=True),
    Column("type", Text, nullable=False),
    Column("lang_a", Text, nullable=False),
    Column("lang_b", Text),
    Column("pattern", JSONB, nullable=False),
    Column("explanation", JSONB, nullable=False),
    Column("enabled", Boolean, nullable=False, server_default=text("true")),
    Column("reviewed_by", Text),
    Column("updated_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
)

usage_daily = Table(
    "usage_daily",
    metadata,
    Column("user_id", Uuid, primary_key=True),
    Column("day", Date, primary_key=True),
    Column("translations", Integer, nullable=False, server_default=text("0")),
    Column("pronunciation_checks", Integer, nullable=False, server_default=text("0")),
    Column("tutor_questions", Integer, nullable=False, server_default=text("0")),
)

# 後台可調整的執行設定（FR-23）：admin.daily_limits、admin.implementations
app_setting = Table(
    "app_setting",
    metadata,
    Column("key", Text, primary_key=True),
    Column("value", JSONB, nullable=False),
    Column("updated_at", DateTime(timezone=True), nullable=False, server_default=text("now()")),
)
