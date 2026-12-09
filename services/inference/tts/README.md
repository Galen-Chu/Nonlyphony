# tts 推論服務（T0.07）

朗讀合成。主要 Qwen3-TTS（Apache 2.0）、備援 Kokoro-82M（Apache 2.0，僅 en/ja/es/fr）；
ko、de 無備援，上層退回「暫無朗讀」並記錄。

## 契約

- `POST /infer`：`{text, lang, voice, speed}` → `audio/mpeg` 位元組；不支援語言回 `503`。
- `GET /health`：`{service: "tts", impl, healthy}`。

## 模式

- `INFERENCE_PROFILE=mock`（預設）：靜音 MP3（框數隨文字長度與語速），無 GPU。
- `INFERENCE_PROFILE=cpu|gpu` + `MODEL_IMPL=qwen3-tts-0.6b|kokoro-82m`：載入模型
  （需 `pip install .[model]`；合成管線於 T0.12 實測定案）。

## 測試

```bash
pip install -e ".[dev]" && pytest
```
