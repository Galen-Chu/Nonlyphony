# llm 推論服務（T0.10）

對比解說（FR-09）與 AI 家教（FR-21）的 LLM 能力。Apache 2.0 開源 LLM（如 Qwen 系列）；
提示詞範本在 services/api 業務層組裝（docs/05 §4），本服務只提供原始能力。

## 契約

- `POST /infer`：`{system, user, schema}` → `{json}`（結構化輸出，須符合 schema）。
- `POST /stream`：`{system, user}` → SSE `data: {"delta": "…"}…` 結尾 `data: [DONE]`。
- `GET /health`：`{service: "llm", impl, healthy}`。

## 模式

- `INFERENCE_PROFILE=mock`（預設）：合成符合 schema 的最小實例；串流回放輸入。
- `INFERENCE_PROFILE=cpu|gpu`：載入 LLM（`LLM_MODEL` 指定 repo；guided decoding
  於 T0.12 實測定案）。

## 測試

```bash
pip install -e ".[dev]" && pytest
```
