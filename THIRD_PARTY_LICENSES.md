# 第三方授權清單（THIRD_PARTY_LICENSES.md）

新增任何相依套件、模型或資料時，必須同步更新本清單（CLAUDE.md §6）。授權政策見 `CONTRIBUTING.md`：只接受可商用授權；GPL 元件只能以獨立程序或服務呼叫；非商業授權一律不得使用。

## services/api（Python）

| 套件 | 授權 | 用途 |
| --- | --- | --- |
| fastapi | MIT | Web 框架 |
| uvicorn | BSD-3-Clause | ASGI 伺服器 |
| pydantic | MIT | 資料驗證 |
| pydantic-settings | MIT | 設定 |
| SQLAlchemy | MIT | ORM |
| alembic | MIT | 資料庫遷移 |
| asyncpg | Apache-2.0 | PostgreSQL 異步驅動 |
| psycopg | LGPL-3.0 | PostgreSQL 同步驅動（僅供 Alembic 遷移使用） |
| PyJWT | MIT | 訪客 JWT |
| httpx | BSD-3-Clause | 呼叫推論服務 |
| redis | MIT | 快取與用量計數 |
| jsonschema | MIT | 對比解說 JSON Schema 驗證（FR-09.AC-4） |
| boto3 | Apache-2.0 | S3 相容物件儲存（TTS 音檔，FR-12） |
| python-multipart | Apache-2.0 | 跟讀評分 multipart 上傳（FR-14） |
| py3langid | BSD-3-Clause | 文字語言偵測（FR-04，含內建模型） |
| numpy | BSD-3-Clause（內含 0BSD、MIT、Zlib、CC0-1.0 元件） | py3langid 的相依套件 |

開發相依：pytest（MIT）、pytest-asyncio（Apache-2.0）、ruff（MIT）、mypy（MIT）、fakeredis（BSD-3-Clause）、types-jsonschema（Apache-2.0）。

## scripts/eval（模型實測）

| 套件 | 授權 | 用途 |
| --- | --- | --- |
| sacrebleu | Apache-2.0 | chrF++ 機器翻譯評分 |

> psycopg 授權為 LGPL-3.0：以獨立安裝的套件形式使用、不修改其原始碼，不構成連結進主程式；若未來造成疑慮，可改用 pg8000（BSD-3-Clause）作為遷移驅動。

## services/inference/*（Python）

mock 模式僅使用 fastapi、uvicorn、pydantic。模型模式（GPU）的相依於階段 0 實測後定案並登錄於此。

## apps/mobile（Flutter/Dart）

| 套件 | 授權 | 用途 |
| --- | --- | --- |
| flutter_riverpod | MIT | 狀態管理 |
| go_router | BSD-3-Clause | 路由 |
| drift | MIT | 本機資料庫（SQLite） |
| sqlite3_flutter_libs | MIT | SQLite 原生函式庫 |
| shared_preferences | BSD-3-Clause | 簡單設定 |
| http | BSD-3-Clause | API 客戶端／SSE 串流（T1.06） |
| just_audio | MIT | TTS 音檔播放，變速不變調（T1.10） |
| fsrs | MIT | 間隔複習排程（open-spaced-repetition Dart 實作，T1.14） |
| record | BSD-2-Clause | 跟讀錄音（T1.12） |
| uuid | MIT | 裝置匿名 ID（FR-01） |
| path | BSD-3-Clause | 路徑處理 |
| path_provider | BSD-3-Clause | 本機檔案路徑 |
| intl | BSD-3-Clause | l10n 訊息（由 Flutter SDK 帶入） |
| flutter_tts | MIT | 裝置端 TTS 合成（FR-27 離線後備，T3.03） |
| flutter_local_notifications | BSD-3-Clause | 複習提醒（ADR-022） |
| timezone | BSD-2-Clause | 提醒排程的時間型別（ADR-022） |
| desugar_jdk_libs | GPL-2.0 with Classpath Exception | Android 建置時的 Java API 相容（flutter_local_notifications 需要） |
| speech_to_text | BSD-3-Clause | 裝置端語音辨識（FR-27 離線後備，T3.03） |
| material_ui | BSD-3-Clause | Material 元件庫官方後繼套件（flutter/material.dart 3.47 起凍結；import 遷移 2026-12-15） |

## apps/admin（React 管理後台）

| 套件 | 授權 | 用途 |
| --- | --- | --- |
| react | MIT | UI（T2.12） |
| react-dom | MIT | UI 渲染 |

開發相依：vite（MIT）、@vitejs/plugin-react（MIT）、typescript（Apache-2.0）、vitest（MIT）、jsdom（MIT）、@testing-library/react（MIT）、@types/react／@types/react-dom（MIT）。

## 基礎設施容器

| 元件 | 授權 | 用途 | 備註 |
| --- | --- | --- | --- |
| PostgreSQL 16 | PostgreSQL License | 主資料庫 | |
| Redis 7 | RSALv2/SSPLv1 | 快取、限流、佇列 | 獨立服務、以協定互動，不連結程式 |
| RustFS | Apache-2.0 | S3 相容物件儲存（TTS 音檔） | MinIO 已於 2025 年轉閉源並撤出公開映像庫，故改用 RustFS |

## 模型（權重授權，階段 0 實測後選定）

| 模型 | 授權 | 能力 | 備註 |
| --- | --- | --- | --- |
| MADLAD-400-MT | Apache-2.0 | 翻譯（主要） | |
| OPUS-MT | CC-BY 4.0 | 翻譯（備援） | App「關於」頁須標示出處 |
| Qwen3-TTS | Apache-2.0 | TTS（主要） | |
| Kokoro-82M | Apache-2.0 | TTS（備援，僅 en/ja/es/fr） | ko、de 無備援時退回「暫無朗讀」 |
| Whisper | MIT | ASR、語音語言偵測 | |
| wav2vec2-lv-60-espeak-cv-ft | 待確認 | 發音評分 | 階段 0 確認（docs/06 §2） |
| espeak-ng | GPL-3.0 | 音素轉換（發音評分用） | 僅以獨立程序呼叫（ADR-002） |

**明確排除**（非商業授權，ADR-003）：NLLB-200（CC-BY-NC 4.0）、Coqui XTTS-v2（Coqui Public Model License）。
