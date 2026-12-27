"""音檔限時簽名網址（FR-12、ADR-017）：播放器不帶登入標頭也能取檔。"""

from __future__ import annotations

import hashlib
import hmac
import time
from uuid import UUID

EXPIRES_S = 3600


def _signature(variant_id: UUID, speed: float, expires: int, secret: str) -> str:
    message = f"variant-audio:{variant_id}:{speed}:{expires}"
    return hmac.new(secret.encode(), message.encode(), hashlib.sha256).hexdigest()


def stream_location(variant_id: UUID, speed: float, secret: str) -> str:
    """相對於 ``/variants/{id}/audio`` 的轉址位置。

    用相對路徑：API 在反向代理後面時不知道自己的對外網址。
    """
    expires = int(time.time()) + EXPIRES_S
    signature = _signature(variant_id, speed, expires, secret)
    return f"audio/stream?speed={speed}&expires={expires}&signature={signature}"


def is_valid(variant_id: UUID, speed: float, expires: int, signature: str, secret: str) -> bool:
    if expires < time.time():
        return False
    expected = _signature(variant_id, speed, expires, secret)
    return hmac.compare_digest(expected.encode(), signature.encode())
