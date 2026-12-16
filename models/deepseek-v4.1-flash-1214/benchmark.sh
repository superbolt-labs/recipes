#!/usr/bin/env bash
# SuperBolt Labs — Quick OpenAI-compatible smoke + throughput check for DeepSeek-V4.1-Flash-1214
set -euo pipefail

BASE_URL="${BASE_URL:-http://127.0.0.1:8041}"
MODEL_NAME="${MODEL_NAME:-deepseek-v4.1-flash-1214}"

echo "=== 1. Checking /v1/models on ${BASE_URL} ==="
curl -sf "${BASE_URL}/v1/models" | python3 -m json.tool

echo "=== 2. Single-stream decode smoke test (256 tokens) ==="
python3 - "$BASE_URL" "$MODEL_NAME" <<'PY'
import json, sys, time, urllib.request

base_url, model = sys.argv[1], sys.argv[2]
payload = json.dumps({
    "model": model,
    "messages": [{"role": "user", "content": "Explain how FP4 KV cache quantization preserves long-context recall in hybrid MoE models. Be concise and technical."}],
    "max_tokens": 256,
    "temperature": 0.0,
    "stream": True,
}).encode()

req = urllib.request.Request(
    f"{base_url}/v1/chat/completions",
    data=payload,
    headers={"Content-Type": "application/json"},
)
t0 = time.perf_counter()
t_first = None
chunks = 0
with urllib.request.urlopen(req, timeout=180) as resp:
    for raw in resp:
        line = raw.decode("utf-8", errors="ignore").strip()
        if not line.startswith("data:") or line == "data: [DONE]":
            continue
        if t_first is None:
            t_first = time.perf_counter()
        chunks += 1
t1 = time.perf_counter()
ttft_ms = ((t_first or t1) - t0) * 1000.0
gen_s = max(t1 - (t_first or t0), 1e-6)
print(f"Chunks: {chunks} | TTFT: {ttft_ms:.1f} ms | Decode: {chunks / gen_s:.1f} tok/s | Total: {t1 - t0:.2f} s")
PY
