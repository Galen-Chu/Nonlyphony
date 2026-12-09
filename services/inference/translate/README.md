# translate 推論服務（T0.06）

機器翻譯。主要 MADLAD-400-3B（Apache 2.0）、備援 OPUS-MT（CC-BY 4.0，App 須標示出處）。

## 契約

- `POST /infer`：`{text, src, tgt, register}` → `{text}`；不支援的語言對回 `503`。
- `GET /health`：`{service: "translate", impl, healthy}`。

## 模式

- `INFERENCE_PROFILE=mock`（預設）：確定性輸出，無 GPU、無重相依。
- `INFERENCE_PROFILE=cpu|gpu` + `MODEL_IMPL=madlad400-3b|opus-mt`：載入模型
  （需 `pip install .[model]`；checkpoint 由 `MODELS_DIR` 載入）。

## 測試

```bash
pip install -e ".[dev]" && pytest
```
