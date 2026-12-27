# Nonlyphony 不只譯 — 自架部署指南（T2.14，無 GPU 也可運轉）

開源（MIT）多語對比學習服務的自架說明。一台 2C4G 以上的 Linux 主機＋Docker 即可起步。

## 1. 選擇推論模式

| 模式 | `INFERENCE_PROFILE` | 需求 | 適合 |
| --- | --- | --- | --- |
| 評估試用 | `mock` | 無（不需 GPU、不下載模型） | 快速體驗全流程；輸出為假推論 |
| CPU 正式 | `cpu` | 4C8G 以上；首次啟動下載模型（數 GB，存於 `models` volume） | 小型自架、無 GPU |
| GPU 正式 | `gpu` | NVIDIA GPU＋`nvidia-container-toolkit` | 完整效能 |

> **現況（2026-12-27）**：`cpu`／`gpu` 模式尚不完整——translate 可接真實模型但未經實測；asr 已接上 Whisper，同樣未經實測；tts、llm、發音評分的推論實作未完成（朗讀改用手機內建語音，跟讀改為錄音回放對照）。目前請以 `mock` 模式評估，缺口清單見 `docs/manual-acceptance.md` §0。`cpu`／`gpu` 模式下，`.env` 的 `*_IMPLS` 清單留空＝停用該能力，不會用假結果頂替（ADR-019）。

## 2. 快速開始

```bash
git clone https://github.com/Galen-Chu/Nonlyphony.git
cd Nonlyphony/deploy
cp .env.example .env
# 編輯 .env：至少更換 JWT_SECRET、POSTGRES_PASSWORD、S3_ACCESS_KEY/SECRET_KEY
docker compose up -d --build        # 無 GPU
docker compose -f docker-compose.yml -f docker-compose.gpu.yml up -d --build   # 有 GPU
```

首次啟動：api 容器會自動執行資料庫遷移（Alembic）與種子匯入（語言、混淆點規則、入門句庫——冪等，重啟安全），然後啟動服務。

驗證：

```bash
curl -fsS http://localhost:8000/healthz
curl -fsS http://localhost:8000/v1/server/info   # 名稱、支援語言、功能
```

## 3. App 連接（FR-26 切換伺服器）

首次開啟 App 時會請你輸入伺服器網址；之後可在「設定 → 伺服器 → 切換伺服器」更改。輸入 `https://你的網域/v1`（或 `http://主機IP:8000/v1`），App 會呼叫 `/v1/server/info` 驗證後切換。本機句卡保留；同步帳號以伺服器為單位分開。

## 4. 必填秘密（`.env`）

- `JWT_SECRET`：請以 `openssl rand -hex 32` 產生（未設定或保留範本值 `change-me` 時，api 會拒絕啟動）
- `POSTGRES_PASSWORD`：資料庫密碼（同步更新 `DATABASE_URL` 內的同一段）
- `S3_ACCESS_KEY`／`S3_SECRET_KEY`：物件儲存憑證（自訂任意字串，兩處一致即可）
- 對外提供服務時務必以反向代理加上 TLS（例如 Caddy／nginx），不要裸露 `http://`

## 5. 用量上限與管理後台（可選）

`DAILY_LIMIT_TRANSLATIONS`／`DAILY_LIMIT_PRONUNCIATION`／`DAILY_LIMIT_TUTOR`／`DAILY_LIMIT_VOICE` 留空＝不設限（自架預設）。超限時 API 回 429＋`Retry-After`。

上限以訪客計算，換一個裝置 ID 就會取得新額度。公開的伺服器請一併設定 `DAILY_LIMIT_NEW_GUESTS_PER_IP`（例如 20）：同一個 IP 每天只能建立這麼多新訪客，已使用過的裝置不受影響。

- 反向代理後方**必須先設定** `FORWARDED_ALLOW_IPS`，填 API 看到的代理位址（可從 `docker compose logs api` 的連線來源查得），否則所有使用者會共用一個 IP 的額度。
- 不要填 `*`，除非 API 的連接埠只有代理連得到；否則任何人都能偽造來源 IP。
- 學校或公司共用一個對外 IP 時，請調高數值。

單一請求超過 `MAX_REQUEST_MB`（預設 10 MB）時回 413。

**管理後台**（T2.12、FR-23）：在 `.env` 設定 `ADMIN_CODE`（建議 `openssl rand -hex 16`；留空＝停用管理碼登入）後，本機跑起來：

```bash
cd apps/admin
npm install && npm run dev     # http://localhost:5173，API 指向 http://localhost:8000/v1
VITE_API_BASE=https://你的網域/v1 npm run dev   # 或明確指定後端
```

以管理碼登入後可：新增／編輯／停用官方句庫與混淆點規則、審核翻譯回報（修正寫入 `provider=human` 的新譯文）、調整每日上限與啟停模型實作、檢視各模型服務健康狀態。上限與實作設定存於資料庫（`app_setting`），重啟後仍生效；連續輸錯管理碼 5 次會鎖 15 分鐘。

## 6. 資料與備份

| Volume | 內容 |
| --- | --- |
| `pgdata` | 帳號、句庫、混淆點規則、回報 |
| `objects` | TTS 音檔物件 |
| `models` | 推論模型權重（可刪除重下） |

備份：`docker compose exec postgres pg_dump -U nonlyphony nonlyphony > backup.sql`；還原後重啟即可。

使用者可在 App 刪除自己的伺服器資料（立即生效），但備份檔不會跟著更新：請只保留 30 天內的備份，並避免用舊備份還原已刪除的資料。

## 7. 更新

```bash
git pull
docker compose up -d --build      # 遷移於啟動時自動套用
```

## 8. 常見問題

- **推論服務一直重啟**：先以 `mock` 模式驗證其餘元件正常，再切 `cpu`／`gpu`；CPU 模式首次載入模型需數分鐘。
- **GPU 模式啟動失敗**：確認 `nvidia-smi` 可用、已安裝 `nvidia-container-toolkit`，且使用 `-f docker-compose.gpu.yml`。
- **忘記密碼**：`POSTGRES_PASSWORD` 僅在 `pgdata` volume 初建時生效；變更既有部署需另行 `ALTER USER`。
