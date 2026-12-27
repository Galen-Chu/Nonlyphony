"""JWT_SECRET 啟動防呆：範本值與開發預設值不得用於正式部署。"""

from __future__ import annotations

from pathlib import Path

import pytest

from app.core.settings import Settings
from app.main import create_app


def _settings(secret: str, profile: str) -> Settings:
    return Settings(
        jwt_secret=secret,
        inference_profile=profile,
        _env_file=None,  # type: ignore[call-arg]
    )


@pytest.mark.parametrize(
    ("secret", "profile"),
    [
        ("change-me", "cpu"),
        ("change-me", "mock"),
        ("", "mock"),
        ("  ", "cpu"),
        ("dev-secret", "cpu"),
    ],
)
def test_不安全的_jwt_secret_拒絕啟動(secret: str, profile: str) -> None:
    with pytest.raises(RuntimeError, match="JWT_SECRET"):
        create_app(_settings(secret, profile))


@pytest.mark.parametrize(("secret", "profile"), [("dev-secret", "mock"), ("a-real-secret", "cpu")])
def test_合法的_jwt_secret_可啟動(secret: str, profile: str) -> None:
    assert create_app(_settings(secret, profile)).title


def test_環境範本留空的項目可載入(monkeypatch: pytest.MonkeyPatch) -> None:
    """compose 會把 .env 留空的項目傳成空字串；照範本部署必須能啟動。"""
    template = Path(__file__).resolve().parents[3] / "deploy" / ".env.example"
    for line in template.read_text(encoding="utf-8").splitlines():
        if line and not line.startswith("#"):
            key, _, value = line.partition("=")
            monkeypatch.setenv(key, value.split(" #")[0].strip())
    settings = Settings(_env_file=None)  # type: ignore[call-arg]
    assert settings.daily_limit_translations is None
    assert settings.daily_limit_new_guests_per_ip is None
    assert settings.max_request_mb == 10
