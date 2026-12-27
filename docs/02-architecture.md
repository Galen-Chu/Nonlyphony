# 系統架構

## 1. 總覽

App 只連自家後端；所有 AI 能力以開源模型自架，經後端「模型轉接層」呼叫。後端先以模組化單體實作，推論服務依能力各自一個容器。

```mermaid
flowchart TB
  subgraph Clients
    APP[Flutter App<br/>iOS / Android]
    ADMIN[React 管理後台]
  end
  GW[API Gateway<br/>TLS・驗證・限流]
  subgraph API[services/api — FastAPI 模組化單體]
    ACC[帳號與設定]
    TRN[翻譯與對比]
    VOI[和聲語音]
    REV[複習排程]
    ANA[學習分析與實驗]
    ADP[模型轉接層<br/>快取・切換・用量]
  end
  subgraph INF[推論服務（內網、GPU）]
    MT[translate<br/>MADLAD-400 / OPUS-MT]
    LLM[llm<br/>開源 LLM]
    TTS[tts<br/>Qwen3-TTS / Kokoro]
    ASR[asr<br/>Whisper]
    PRO[pronounce<br/>wav2vec2 + GOP]
  end
  PG[(PostgreSQL)]
  RD[(Redis)]
  S3[(S3 相容儲存<br/>音檔)]
  APP --> GW
  ADMIN --> GW
  GW --> API
  TRN --> ADP
  VOI --> ADP
  ADP --> MT & LLM & TTS & ASR & PRO
  API --> PG
  ADP --> RD
  VOI --> S3
```

## 2. 元件職責

| 元件 | 職責 | 技術 |
| --- | --- | --- |
| Flutter App | 學習介面、錄音、本機資料庫（訪客資料）、離線句卡 | Flutter 3.x、Riverpod、go_router、drift、just_audio、record |
| 管理後台 | 句庫、混淆點規則、回報審核、用量與模型設定 | React + Vite + TypeScript |
| API Gateway | TLS 終結、JWT 驗證、每日用量限流 | 雲端託管或 Nginx / Traefik（自架版） |
| services/api | 業務邏輯；翻譯以 SSE 串流 | Python 3.12、FastAPI、SQLAlchemy 2、Alembic、Pydantic v2 |
| 模型轉接層 | 統一介面、快取、健康檢查、失敗切換、用量計算 | services/api 內部模組（`app/adapters/`） |
| 推論服務 | 每個能力一個 HTTP 服務，介面見 `docs/06` | Python；推論框架待階段 0 選定 |
| PostgreSQL | 主資料 | 16+ |
| Redis | 翻譯快取、限流計數、工作佇列 | 7+ |
| S3 相容儲存 | TTS 音檔（由 API 讀出串流，不對外公開，ADR-017） | MinIO（自架）或雲端物件儲存 |

## 3. 關鍵流程

### 翻譯（FR-04）

```mermaid
sequenceDiagram
  participant A as App
  participant API as api
  participant C as Redis 快取
  participant D as 語言偵測
  participant T as translate
  A->>API: POST /v1/phrases/translate (text, targets)
  API->>D: 偵測輸入語言（文字 LID）
  API-->>A: SSE event: detected {lang, confidence}
  loop 每個目標語言（並行）
    API->>C: GET hash(text, src, tgt, register)
    alt 命中
      C-->>API: 譯文
    else 未命中
      API->>T: translate(text, src, tgt)
      T-->>API: 譯文
      API->>C: SET
    end
    API-->>A: SSE event: variant {lang, text, romanization}
  end
  API-->>A: SSE event: done {phrase_id}
```

### 跟讀評分（FR-14）

App 錄音（16 kHz mono WAV/Opus）→ `POST /v1/variants/{id}/pronunciation`（multipart）→ api 呼叫 pronounce（參考文字＋語言＋音檔）→ 回傳整句與逐詞分數 → 未同意保存則刪除暫存音檔。

## 4. 部署拓撲

| 環境 | 內容 |
| --- | --- |
| 開發 | `docker compose`：api、postgres、redis、minio、推論服務以 CPU 小模型或 mock 執行 |
| 官方服務（階段 1） | 單一 GPU 節點跑全部推論服務；api 與資料庫可在同機或分機 |
| 自架版本（階段 2） | `deploy/docker-compose.yml` 一鍵啟動；GPU 選用，無 GPU 時改用較小模型並放寬效能目標 |

## 5. 安全與隱私

- 推論服務只監聽內網；只有 api 可以呼叫。
- JWT：訪客以 `POST /v1/auth/anonymous`（裝置 ID）取得；登入者以 OAuth／magic link 取得。
- 每日用量上限在 Gateway 或 api 以 Redis 計數；自架版本預設關閉。
- 錄音暫存最長 10 分鐘，評分後刪除；分析事件不得含原文。

## 6. 擴充新語言（NFR-06）

1. `data/seed/languages.json` 新增語言設定（代碼、語系、文字系統、拼音方式、各能力支援）。
2. 確認各模型實作支援該語言，更新 `docs/06` 支援矩陣。
3. `design/design-tokens.json` 指定語言色。
4. 不需改程式碼。
