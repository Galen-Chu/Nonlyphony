"""應用設定。

變數名對應 ``deploy/.env.example``（大小寫不敏感對應，如 ``JWT_SECRET`` → ``jwt_secret``）。
驗收條件中的數值上限、逾時等參數一律放這裡（docs/01 前言）。
"""

from __future__ import annotations

from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "Nonlyphony API"
    api_version: str = "1.0.0"
    server_name: str = "Nonlyphony Dev"

    # 認證（訪客 JWT；端點於階段 1 T1.01 實作）
    jwt_secret: str = "dev-secret"  # 生產環境必須以環境變數覆寫
    jwt_algorithm: str = "HS256"
    jwt_expire_seconds: int = 60 * 60 * 24 * 30  # 30 天

    # 儲存
    database_url: str = "postgresql+asyncpg://nonlyphony:nonlyphony@localhost:55433/nonlyphony"
    redis_url: str = "redis://localhost:6379/0"
    s3_endpoint: str = "http://localhost:9000"
    s3_bucket: str = "nonlyphony-audio"
    s3_access_key: str = "minioadmin"
    s3_secret_key: str = "minioadmin"

    # 模型轉接層（docs/06）
    inference_profile: str = "mock"  # mock | cpu | gpu
    translate_impls: str = "madlad400-3b,opus-mt"
    tts_impls: str = "qwen3-tts-0.6b,kokoro-82m"
    llm_model: str = ""
    models_dir: str = "/models"

    # 每日用量上限（自架預設不設限；後台 PUT /admin/settings 可覆寫）
    daily_limit_translations: int | None = None
    daily_limit_pronunciation: int | None = None
    daily_limit_tutor: int | None = None

    # 管理後台登入碼（FR-23；未設定＝停用管理碼登入）
    admin_code: str | None = None

    # 逾時（docs/06 §1：translate 8 秒、tts 5 秒、pronounce 6 秒、llm 首字 3 秒）
    translate_timeout_s: float = 8.0
    tts_timeout_s: float = 5.0
    pronounce_timeout_s: float = 6.0
    llm_first_token_timeout_s: float = 3.0


@lru_cache
def get_settings() -> Settings:
    return Settings()
