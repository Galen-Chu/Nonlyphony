"""TTS 音檔儲存抽象（T1.09、FR-12.AC-3、ADR-017）：S3 相容與記憶體實作。

音檔一律由 API 讀出後回傳（簽名網址見 ``audio_links``），物件儲存不必對外公開。
"""

from __future__ import annotations

from typing import TYPE_CHECKING, Any, Protocol, runtime_checkable

if TYPE_CHECKING:
    from app.core.settings import Settings


class AudioStoreError(Exception):
    """物件儲存無法使用（連線、權限等）。"""


@runtime_checkable
class AudioStore(Protocol):
    """同步介面；端點內以 ``asyncio.to_thread`` 呼叫。"""

    def put(self, key: str, data: bytes, content_type: str = "audio/mpeg") -> None: ...

    def get(self, key: str) -> bytes | None:
        """讀出音檔；不存在回 None。"""
        ...

    def exists(self, key: str) -> bool: ...


class MemoryAudioStore:
    """測試與未設定 ``S3_ENDPOINT`` 的環境用；重啟後清空。"""

    def __init__(self) -> None:
        self.objects: dict[str, bytes] = {}

    def put(self, key: str, data: bytes, content_type: str = "audio/mpeg") -> None:
        self.objects[key] = data

    def get(self, key: str) -> bytes | None:
        return self.objects.get(key)

    def exists(self, key: str) -> bool:
        return key in self.objects


class S3AudioStore:
    """RustFS／MinIO 相容（settings 的 S3_* 設定）。

    bucket 於第一次寫入時才檢查：S3 可能比 API 晚啟動，不可讓 API 起不來。
    """

    def __init__(
        self,
        endpoint: str,
        bucket: str,
        access_key: str,
        secret_key: str,
        client: Any | None = None,
    ) -> None:
        self.bucket = bucket
        self._bucket_ready = False
        self._client = client or self._connect(endpoint, access_key, secret_key)

    @staticmethod
    def _connect(endpoint: str, access_key: str, secret_key: str) -> Any:
        import boto3  # type: ignore[import-untyped]
        from botocore.config import Config  # type: ignore[import-untyped]

        return boto3.client(
            "s3",
            endpoint_url=endpoint,
            aws_access_key_id=access_key,
            aws_secret_access_key=secret_key,
            region_name="us-east-1",
            config=Config(
                connect_timeout=3,
                read_timeout=10,
                retries={"max_attempts": 2},
                # 自架 S3 沒有萬用子網域，且不一定支援新版預設的檢查碼
                s3={"addressing_style": "path"},
                request_checksum_calculation="when_required",
                response_checksum_validation="when_required",
            ),
        )

    def _call(self, operation: str, **params: Any) -> Any | None:
        """呼叫 S3；物件或 bucket 不存在回 None，其餘錯誤轉 AudioStoreError。"""
        from botocore.exceptions import (  # type: ignore[import-untyped]
            BotoCoreError,
            ClientError,
        )

        try:
            return getattr(self._client, operation)(Bucket=self.bucket, **params)
        except ClientError as exc:
            if exc.response.get("Error", {}).get("Code") in {"404", "NoSuchKey", "NoSuchBucket"}:
                return None
            raise AudioStoreError(str(exc)) from exc
        except BotoCoreError as exc:
            raise AudioStoreError(str(exc)) from exc

    def put(self, key: str, data: bytes, content_type: str = "audio/mpeg") -> None:
        if not self._bucket_ready:
            if self._call("head_bucket") is None:
                self._call("create_bucket")
            self._bucket_ready = True
        if self._call("put_object", Key=key, Body=data, ContentType=content_type) is None:
            self._bucket_ready = False  # bucket 被刪除：下次重建
            raise AudioStoreError(f"bucket {self.bucket} 不存在")

    def get(self, key: str) -> bytes | None:
        from botocore.exceptions import BotoCoreError

        response = self._call("get_object", Key=key)
        if response is None:
            return None
        try:
            return bytes(response["Body"].read())
        except BotoCoreError as exc:
            raise AudioStoreError(str(exc)) from exc

    def exists(self, key: str) -> bool:
        return self._call("head_object", Key=key) is not None


def build_audio_store(settings: Settings) -> AudioStore:
    """有設定 ``S3_ENDPOINT`` 用 S3，否則用記憶體。"""
    if not settings.s3_endpoint:
        return MemoryAudioStore()
    return S3AudioStore(
        settings.s3_endpoint, settings.s3_bucket, settings.s3_access_key, settings.s3_secret_key
    )
