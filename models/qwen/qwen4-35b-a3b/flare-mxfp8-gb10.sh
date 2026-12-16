#!/usr/bin/env bash
# SuperBolt Labs — Qwen4-35B-A3B MXFP8 (Near-Lossless 0.0020 KLD + Full BF16 NVMe Engram, Linux)
# Target Hardware: 128 GiB GB10 (SM121), H100/H200 (80-141 GiB), or 2x 48 GiB GPUs
set -euo pipefail

if ! command -v flare >/dev/null 2>&1; then
  echo "ERROR: 'flare' CLI is not installed or not on PATH." >&2
  echo "  Install Flare (>= 0.7.5): https://github.com/NVIDIA/hyperflare-inference/releases" >&2
  exit 1
fi

MODEL="${MODEL:-superbolt-labs/Qwen4-35B-A3B-MXFP8}"
GPUS="${GPUS:-0}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8041}"
MAX_CONCURRENCY="${MAX_CONCURRENCY:-8}"
MTP_DRAFT_TOKENS="${MTP_DRAFT_TOKENS:-7}"
EMBEDDING_CACHE="${EMBEDDING_CACHE:-2G}"

echo "=== Launching SuperBolt Qwen4-35B-A3B-MXFP8 (Full BF16 NVMe Engram, C=${MAX_CONCURRENCY}) ==="
exec flare run "$MODEL" \
  --gpus "$GPUS" \
  --host "$HOST" \
  --port "$PORT" \
  --max-concurrency "$MAX_CONCURRENCY" \
  --mtp-draft-tokens "$MTP_DRAFT_TOKENS" \
  --kv-cache-limit memory \
  --embedding-table-storage disk \
  --embedding-table-cache-size "$EMBEDDING_CACHE" \
  --no-advertise
