"""應用設定。

變數名對應 ``deploy/.env.example``（大小寫不敏感對應，如 ``JWT_SECRET`` → ``jwt_secret``）。
驗收條件中的數值上限、逾時等參數一律放這裡（docs/01 前言）。
"""

from __future__ import annotations

from functools import lru_cache

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

DEV_JWT_SECRET = "dev-secret"
# 公開在 repo 內的佔位值：拿來簽 Token 等於任何人都能偽造管理員身分
PLACEHOLDER_JWT_SECRETS = frozenset({"", "change-me"})


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "Nonlyphony API"
    api_version: str = "1.0.0"
    server_name: str = "Nonlyphony Dev"

    # 認證（訪客 JWT；端點於階段 1 T1.01 實作）
    jwt_secret: str = DEV_JWT_SECRET  # 正式環境必須覆寫（ensure_safe_secrets 把關）
    jwt_algorithm: str = "HS256"
    jwt_expire_seconds: int = 60 * 60 * 24 * 30  # 30 天

    # 儲存
    database_url: str = "postgresql+asyncpg://nonlyphony:nonlyphony@localhost:55433/nonlyphony"
    redis_url: str = "redis://localhost:6379/0"
    s3_endpoint: str = ""  # 留空＝音檔只存記憶體（重啟後重新合成）
    s3_bucket: str = "nonlyphony-audio"
    s3_access_key: str = "minioadmin"
    s3_secret_key: str = "minioadmin"

    # 模型轉接層（docs/06）
    inference_profile: str = "mock"  # mock | cpu | gpu
    translate_impls: str = "madlad400-3b,opus-mt"
    tts_impls: str = "qwen3-tts-0.6b,kokoro-82m"
    asr_impls: str = "whisper"
    pronounce_impls: str = ""  # 評分模型尚未完成；留空＝不評分，App 改為錄音回放對照
    llm_model: str = ""
    models_dir: str = "/models"

    # 每日用量上限（自架預設不設限；後台 PUT /admin/settings 可覆寫）
    daily_limit_translations: int | None = None
    daily_limit_pronunciation: int | None = None
    daily_limit_tutor: int | None = None
    daily_limit_voice: int | None = None  # 語音輸入
    # 每個 IP 每日可建立的新訪客數；留空＝不限（反向代理後方須先設 FORWARDED_ALLOW_IPS）
    daily_limit_new_guests_per_ip: int | None = None

    # 單一請求內容上限（錄音 ≤15 秒約數百 KB；同步紀錄可能達數 MB）
    max_request_mb: int = 10

    @field_validator(
        "daily_limit_translations",
        "daily_limit_pronunciation",
        "daily_limit_tutor",
        "daily_limit_voice",
        "daily_limit_new_guests_per_ip",
        mode="before",
    )
    @classmethod
    def _blank_is_unlimited(cls, value: object) -> object:
        """.env 範本以留空表示不設限；環境變數會是空字串而非 None。"""
        return None if isinstance(value, str) and not value.strip() else value

    # 管理後台登入碼（FR-23；未設定＝停用管理碼登入）
    admin_code: str | None = None

    # 逾時（docs/06 §1：translate 8 秒、tts 5 秒、pronounce 6 秒、asr 30 秒、llm 首字 3 秒）
    translate_timeout_s: float = 8.0
    tts_timeout_s: float = 5.0
    asr_timeout_s: float = 30.0  # CPU 上辨識 15 秒錄音需要較久
    pronounce_timeout_s: float = 6.0
    llm_first_token_timeout_s: float = 3.0

    def ensure_safe_secrets(self) -> None:
        """啟動前檢查 JWT_SECRET；佔位值一律拒絕，開發預設值只准用於 mock 模式。"""
        secret = self.jwt_secret.strip()
        if secret in PLACEHOLDER_JWT_SECRETS or (
            secret == DEV_JWT_SECRET and self.inference_profile != "mock"
        ):
            raise RuntimeError(
                "JWT_SECRET 未設定或仍是範本值，拒絕啟動。"
                "請以 `openssl rand -hex 32` 產生後填入 .env。"
            )


@lru_cache
def get_settings() -> Settings:
    return Settings()
