"""T0.02：訪客 JWT 簽發與驗證。"""

from __future__ import annotations

import uuid

import pytest

from app.core.jwt import TokenError, create_token, verify_token

SECRET = "test-secret"


def test_roundtrip(user_id: uuid.UUID) -> None:
    token = create_token(user_id, secret=SECRET, expires_in=60)
    claims = verify_token(token, secret=SECRET)
    assert claims.user_id == user_id
    assert claims.is_guest is True


def test_expired_token_rejected(user_id: uuid.UUID) -> None:
    token = create_token(user_id, secret=SECRET, expires_in=-10)
    with pytest.raises(TokenError):
        verify_token(token, secret=SECRET)


def test_wrong_secret_rejected(user_id: uuid.UUID) -> None:
    token = create_token(user_id, secret=SECRET, expires_in=60)
    with pytest.raises(TokenError):
        verify_token(token, secret="other-secret")


def test_tampered_token_rejected(user_id: uuid.UUID) -> None:
    token = create_token(user_id, secret=SECRET, expires_in=60)
    with pytest.raises(TokenError):
        verify_token(token[:-2] + ("aa" if token[-2:] != "aa" else "bb"), secret=SECRET)


def test_non_guest_flag_preserved(user_id: uuid.UUID) -> None:
    token = create_token(user_id, secret=SECRET, expires_in=60, is_guest=False)
    claims = verify_token(token, secret=SECRET)
    assert claims.is_guest is False
