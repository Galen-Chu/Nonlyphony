"""音檔物件儲存抽象（T1.09、FR-12.AC-3）：S3 相容（boto3，延遲匯入）與記憶體實作。"""

from __future__ import annotations

from typing import Protocol, runtime_checkable


@runtime_checkable
class AudioStore(Protocol):
    def put(self, key: str, data: bytes, content_type: str = "audio/mpeg") -> None: ...

    def presigned_url(self, key: str, expires_s: int = 3600) -> str: ...


class MemoryAudioStore:
    """測試與無物件儲存環境用。"""

    def __init__(self) -> None:
        self.objects: dict[str, bytes] = {}

    def put(self, key: str, data: bytes, content_type: str = "audio/mpeg") -> None:
        self.objects[key] = data

    def presigned_url(self, key: str, expires_s: int = 3600) -> str:
        return f"memory://audio/{key}?expires_in={expires_s}"


class S3AudioStore:
    """RustFS／MinIO 相容（settings 的 S3_* 設定）。"""

    def __init__(self, endpoint: str, bucket: str, access_key: str, secret_key: str) -> None:
        import boto3  # type: ignore[import-untyped]  # 延遲匯入：測試不安裝也能跑

        self.bucket = bucket
        self._client = boto3.client(
            "s3",
            endpoint_url=endpoint,
            aws_access_key_id=access_key,
            aws_secret_access_key=secret_key,
            region_name="us-east-1",
        )
        self._ensure_bucket()

    def _ensure_bucket(self) -> None:
        import botocore.exceptions  # type: ignore[import-untyped]

        try:
            self._client.head_bucket(Bucket=self.bucket)
        except botocore.exceptions.ClientError:
            self._client.create_bucket(Bucket=self.bucket)

    def put(self, key: str, data: bytes, content_type: str = "audio/mpeg") -> None:
        self._client.put_object(Bucket=self.bucket, Key=key, Body=data, ContentType=content_type)

    def presigned_url(self, key: str, expires_s: int = 3600) -> str:
        return str(
            self._client.generate_presigned_url(
                "get_object", Params={"Bucket": self.bucket, "Key": key}, ExpiresIn=expires_s
            )
        )
