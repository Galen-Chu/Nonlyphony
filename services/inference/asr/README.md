# asr 推論服務（T0.08）

語音輸入轉文字與語音語言偵測。Whisper（MIT），經 faster-whisper（MIT）執行。

## 契約

- `POST /infer`：`{audio_b64}` → `{text, lang, confidence}`。
- `GET /health`：`{service: "asr", impl, healthy}`。

## 模式

- `INFERENCE_PROFILE=mock`（預設）：回傳確定性長度標記。
- `INFERENCE_PROFILE=cpu|gpu`：載入 Whisper（需 `pip install .[model]`；
  模型大小與裝置於 T0.12 實測定案）。

## 測試

```bash
pip install -e ".[dev]" && pytest
```
