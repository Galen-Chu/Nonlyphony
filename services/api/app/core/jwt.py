"""訪客／登入者 JWT（openapi：Bearer JWT；訪客以 POST /v1/auth/anonymous 取得）。

階段 0 提供簽發與驗證基礎；對應端點於階段 1 T1.01 實作。
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from typing import Any
from uuid import UUID

import jwt


class TokenError(Exception):
    """Token 無效、過期或簽章不符。"""


@dataclass(frozen=True)
class TokenClaims:
    user_id: UUID
    is_guest: bool
    expires_at: datetime


def create_token(
    user_id: UUID,
    *,
    secret: str,
    algorithm: str = "HS256",
    expires_in: int = 60 * 60 * 24 * 30,
    is_guest: bool = True,
) -> str:
    now = datetime.now(UTC)
    payload: dict[str, Any] = {
        "sub": str(user_id),
        "is_guest": is_guest,
        "iat": int(now.timestamp()),
        "exp": int((now + timedelta(seconds=expires_in)).timestamp()),
    }
    return jwt.encode(payload, secret, algorithm=algorithm)


def verify_token(token: str, *, secret: str, algorithm: str = "HS256") -> TokenClaims:
    try:
        payload: dict[str, Any] = jwt.decode(
            token, secret, algorithms=[algorithm], options={"require": ["sub", "exp"]}
        )
    except jwt.PyJWTError as exc:
        raise TokenError(str(exc)) from exc
    try:
        user_id = UUID(str(payload["sub"]))
    except (KeyError, ValueError) as exc:
        raise TokenError("invalid subject") from exc
    exp = int(payload["exp"])
    return TokenClaims(
        user_id=user_id,
        is_guest=bool(payload.get("is_guest", True)),
        expires_at=datetime.fromtimestamp(exp, tz=UTC),
    )
