#!/usr/bin/env python3
"""推論服務延遲探測（T0.12；NFR-01–03 的 P95 量測）。

對各推論服務發 N 次最小請求，回報 P50/P95 延遲（秒）。

用法：
  python latency_probe.py --base http://localhost:55810 --capability translate -n 20
"""

from __future__ import annotations

import argparse
import base64
import json
import sys
import time
import urllib.request

SAMPLES: dict[str, dict] = {
    "translate": {"text": "你好", "src": "zh-Hant", "tgt": "ja"},
    "tts": {"text": "hello", "lang": "en", "speed": 1.0},
    "asr": {"audio_b64": base64.b64encode(b"\x00" * 16000).decode()},
    "pronounce": {
        "audio_b64": base64.b64encode(b"\x00" * 16000).decode(),
        "reference_text": "hello world",
        "lang": "en",
    },
    "llm": {"system": "s", "user": "u", "schema": {"type": "object"}},
}


def probe(base: str, capability: str, n: int) -> dict[str, float]:
    payload = json.dumps(SAMPLES[capability]).encode("utf-8")
    latencies: list[float] = []
    for _ in range(n):
        req = urllib.request.Request(
            f"{base.rstrip('/')}/infer", data=payload, headers={"Content-Type": "application/json"}
        )
        started = time.perf_counter()
        with urllib.request.urlopen(req, timeout=60) as resp:
            resp.read()
        latencies.append(time.perf_counter() - started)
    latencies.sort()

    def pct(p: float) -> float:
        return round(latencies[max(0, round(p * (len(latencies) - 1)))], 3)

    return {"n": float(n), "p50_s": pct(0.50), "p95_s": pct(0.95), "max_s": round(latencies[-1], 3)}


def main() -> int:
    parser = argparse.ArgumentParser(description="推論服務延遲探測")
    parser.add_argument("--base", required=True, help="服務 URL（如 http://localhost:55810）")
    parser.add_argument("--capability", required=True, choices=sorted(SAMPLES))
    parser.add_argument("-n", type=int, default=20)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()

    result = probe(args.base, args.capability, args.n)
    if args.json:
        print(json.dumps({"capability": args.capability, **result}, indent=2))
    else:
        print(f"{args.capability}: n={int(result['n'])} p50={result['p50_s']}s p95={result['p95_s']}s max={result['max_s']}s")
    return 0


if __name__ == "__main__":
    sys.exit(main())
