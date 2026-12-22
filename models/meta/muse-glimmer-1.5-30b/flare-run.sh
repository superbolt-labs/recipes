#!/usr/bin/env bash
# SuperBolt Labs — Muse-Glimmer-1.5-30B Hyperflare Launcher (Linux CUDA)
set -euo pipefail

if ! command -v flare >/dev/null 2>&1; then
  echo "ERROR: 'flare' CLI is not installed or not on PATH." >&2
  echo "  Install: https://github.com/local-inference-lab/hyperflare" >&2
  exit 1
fi

REPO="${REPO:-superbolt-labs/Muse-Glimmer-1.5-30B-NVFP4-Flare}"
GPUS="${GPUS:-0}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8041}"
MAX_CONCURRENCY="${MAX_CONCURRENCY:-16}"

echo "=== Launching Hyperflare for ${REPO} on http://${HOST}:${PORT} ==="
exec flare run "$REPO" \
  --gpus "$GPUS" \
  --host "$HOST" \
  --port "$PORT" \
  --max-concurrency "$MAX_CONCURRENCY" \
  --kv-cache-limit memory
