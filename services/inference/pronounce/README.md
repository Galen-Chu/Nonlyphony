# pronounce 推論服務（T0.09）

跟讀發音評分。wav2vec2-lv-60-espeak-cv-ft 音素辨識（授權階段 0 確認）＋ GOP；
espeak-ng（GPL-3.0）只以**獨立程序**呼叫，不連結進主程式（ADR-002）。

## 契約

- `POST /infer`：`{audio_b64, reference_text, lang}` → `{score, grade, words[]}`；
  不支援評分的語言回 `409`（App 改為錄音回放對照，FR-14.AC-3）。
- `GET /health`：`{service: "pronounce", impl, healthy}`。

等級對應（docs/05 §6，門檻初值）：≥80 `great`、60–79 `good`、<60 `try_again`。

## 模式

- `INFERENCE_PROFILE=mock`（預設）：確定性分數（雜湊決定）。
- `INFERENCE_PROFILE=cpu|gpu`：載入模型（`pip install .[model]`；GOP 管線於 T0.12 定案）。

## 測試

```bash
pip install -e ".[dev]" && pytest
```
