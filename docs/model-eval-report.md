# 模型實測報告（model-eval-report）

> 狀態：**待實測（已降級為未來選項）**——ADR-013（2026-12-15）：正式支援定位為 CPU 自架
> （T2.14 無 GPU 模式，CI `deploy-smoke` 已驗證全棧），NFR-01～03 以 CPU 模式結案（量測的是 mock 推論，**未含真實模型延遲**）；
> GPU 選型（T0.14）與本報告的 GPU 實測改為**未來擴充評估**，不再是上線前置。
> 原始規劃（T0.12 腳本已備妥；T0.11 母語者校對與志工錄音為前置 🧑）保留如下。

## 1. 方法

- 測試集與評估材料：`data/eval/`（100 句 × 六語言參考譯文、人工評估表、發音錄音腳本）。
- 指標與通過門檻：見 `docs/06-model-adapters-and-evaluation.md` §4
  （翻譯 chrF++＋人工 ≥3.5；TTS MOS ≥3.5；發音 AUC ≥0.8；LLM JSON 合格率 ≥95%、正確性 ≥4.0）。
- 腳本：
  - `scripts/eval/mt_chrf.py --testset data/eval/mt-testset.jsonl --service <translate URL>`
  - `scripts/eval/latency_probe.py --base <服務 URL> --capability <能力> -n 20`
  - `scripts/eval/build_eval_sheets.py`（重新產生評估表）

## 2. 前置檢查清單（🧑 人類維護者）

- [ ] 各語言母語者校對 `data/eval/mt-testset.jsonl` 參考譯文
- [ ] 招募錄音志工（每語言母語者 3 人＋學習者 3 人），依 `data/eval/pronunciation/` 規範錄音
- [ ] 開源模型授權法務確認（OPUS-MT 出處標示、espeak-ng GPL、wav2vec2 授權）
- [ ] GPU 規格與推論框架選定（T0.14）

## 3. 翻譯（MADLAD-400-3B / OPUS-MT）

| 語言 | chrF++ | n | 人工正確性（1–5） | 人工自然度（1–5） | P95（秒） | GPU 記憶體（GB） | 判定 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| en | 待測 | | | | | | |
| ja | 待測 | | | | | | |
| ko | 待測 | | | | | | |
| es | 待測 | | | | | | |
| fr | 待測 | | | | | | |
| de | 待測 | | | | | | |

## 4. TTS（Qwen3-TTS / Kokoro-82M）

| 語言 | Whisper 回轉 CER | MOS（1–5） | P95（秒） | 判定 |
| --- | --- | --- | --- | --- |
| en | 待測 | | | |
| ja | 待測 | | | |
| ko | 待測（無備援） | | | |
| es | 待測 | | | |
| fr | 待測 | | | |
| de | 待測（無備援） | | | |

## 5. 發音評分（wav2vec2 + GOP）

| 語言 | AUC（母語者 vs 學習者） | P95（秒） | 判定 |
| --- | --- | --- | --- |
| en–de | 待測 | | |

門檻 AUC ≥ 0.8；門檻校準（docs/05 §6 等級對應）依本節結果調整。

## 6. LLM 對比解說

| 指標 | 結果 | 門檻 |
| --- | --- | --- |
| JSON 合格率 | 待測 | ≥ 95% |
| 正確性（人工 1–5） | 待測 | ≥ 4.0 |
| 首字延遲 P95 | 待測 | ≤ 3 秒（NFR） |

## 7. 選型建議（實測後填寫）

- 翻譯主要／備援：
- TTS 主要／備援：
- LLM 模型與框架：
- 發音評分是否可用／需校準：

未通過的「能力 × 語言」處置（換備援、升級模型、關閉功能並回報 `/v1/server/info`）：
