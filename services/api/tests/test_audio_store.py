"""FR-12.AC-3：音檔儲存（S3 相容與記憶體）的選擇與錯誤處理。"""

from __future__ import annotations

import io
from typing import Any

import pytest
from botocore.exceptions import ClientError, EndpointConnectionError

from app.core.settings import Settings
from app.services.audio_store import (
    AudioStoreError,
    MemoryAudioStore,
    S3AudioStore,
    build_audio_store,
)


class FakeS3:
    """只模擬本專案用到的行為；真實 S3 相容性由 CI 冒煙測試驗證。"""

    def __init__(self) -> None:
        self.buckets: dict[str, dict[str, bytes]] = {}

    def _bucket(self, name: str, operation: str) -> dict[str, bytes]:
        if name not in self.buckets:
            code = "404" if operation.startswith("Head") else "NoSuchBucket"
            raise ClientError({"Error": {"Code": code}}, operation)
        return self.buckets[name]

    def head_bucket(self, Bucket: str) -> dict[str, Any]:
        self._bucket(Bucket, "HeadBucket")
        return {}

    def create_bucket(self, Bucket: str) -> dict[str, Any]:
        self.buckets[Bucket] = {}
        return {}

    def put_object(self, Bucket: str, Key: str, Body: bytes, ContentType: str) -> dict[str, Any]:
        self._bucket(Bucket, "PutObject")[Key] = Body
        return {}

    def get_object(self, Bucket: str, Key: str) -> dict[str, Any]:
        objects = self._bucket(Bucket, "GetObject")
        if Key not in objects:
            raise ClientError({"Error": {"Code": "NoSuchKey"}}, "GetObject")
        return {"Body": io.BytesIO(objects[Key])}

    def head_object(self, Bucket: str, Key: str) -> dict[str, Any]:
        if Key not in self._bucket(Bucket, "HeadObject"):
            raise ClientError({"Error": {"Code": "404"}}, "HeadObject")
        return {}


def test_s3_首次寫入才建立_bucket_並可讀回() -> None:
    fake = FakeS3()
    store = S3AudioStore("http://s3", "bucket", "key", "secret", client=fake)
    assert fake.buckets == {}  # 建構時不連線：S3 可能比 API 晚啟動
    assert store.exists("a.mp3") is False
    assert store.get("a.mp3") is None

    store.put("a.mp3", b"data")
    assert store.exists("a.mp3") is True
    assert store.get("a.mp3") == b"data"
    assert store.get("missing.mp3") is None


def test_s3_錯誤轉為_audio_store_error() -> None:
    class Down(FakeS3):
        def head_object(self, Bucket: str, Key: str) -> dict[str, Any]:
            raise EndpointConnectionError(endpoint_url="http://s3")

        def head_bucket(self, Bucket: str) -> dict[str, Any]:
            raise ClientError({"Error": {"Code": "403"}}, "HeadBucket")

    store = S3AudioStore("http://s3", "bucket", "key", "secret", client=Down())
    with pytest.raises(AudioStoreError):
        store.exists("a.mp3")
    with pytest.raises(AudioStoreError):
        store.put("a.mp3", b"data")


def test_依_s3_endpoint_選擇儲存() -> None:
    def settings(endpoint: str) -> Settings:
        return Settings(s3_endpoint=endpoint, _env_file=None)  # type: ignore[call-arg]

    assert isinstance(build_audio_store(settings("")), MemoryAudioStore)
    assert isinstance(build_audio_store(settings("http://s3:9000")), S3AudioStore)
