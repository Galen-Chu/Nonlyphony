"""共用測試fixtures。"""

from __future__ import annotations

import os
import uuid

import pytest

# 固定測試用秘密，避免受環境影響
os.environ.setdefault("JWT_SECRET", "test-secret")


@pytest.fixture
def user_id() -> uuid.UUID:
    return uuid.uuid4()
