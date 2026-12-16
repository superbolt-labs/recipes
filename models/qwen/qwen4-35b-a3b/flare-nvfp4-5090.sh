#!/usr/bin/env bash
# SuperBolt Labs — Qwen4-35B-A3B NVFP4 on RTX 5090 (32 GiB Blackwell SM120, Linux)
# Verified: 340.1 tok/s C=1 (8K), 2,073 tok/s C=16, 3,296 tok/s C=47+DF2, 3,842 tok/s C=64 no-MTP
set -euo pipefail

if ! command -v flare >/dev/null 2>&1; then
  echo "ERROR: 'flare' CLI is not installed or not on PATH." >&2
  echo "  Install Flare (>= 0.7.5): https://github.com/NVIDIA/hyperflare-inference/releases" >&2
  exit 1
fi

MODEL="${MODEL:-superbolt-labs/Qwen4-35B-A3B-NVFP4}"
REVISION="${REVISION:-main}"         # main (quality_w4a16) | balanced_w4a8 | speed_w4a4 | autoquant_mixed
PROFILE="${PROFILE:-c16_dflash2}"    # c16_dflash2 | c47_dflash2 | c64_nomtp
GPU_INDEX="${GPU_INDEX:-0}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8041}"
EMBEDDING_CACHE="${EMBEDDING_CACHE:-2G}"
PREFIX_CACHE="${PREFIX_CACHE:-4G}"

case "$PROFILE" in
  c16_dflash2)
    MAX_CONC=16
    MTP_TOKENS=7
    ;;
  c47_dflash2)
    MAX_CONC=47
    MTP_TOKENS=7
    ;;
  c64_nomtp)
    MAX_CONC=64
    MTP_TOKENS=0
    ;;
  *)
    echo "Unsupported PROFILE=${PROFILE} (choose c16_dflash2 | c47_dflash2 | c64_nomtp)" >&2
    exit 1
    ;;
esac

echo "=== Launching Qwen4-35B-A3B-NVFP4 (${PROFILE}, C=${MAX_CONC}, mtp=${MTP_TOKENS}) on GPU ${GPU_INDEX} ==="
exec flare run "$MODEL" \
  --revision "$REVISION" \
  --gpus "$GPU_INDEX" \
  --host "$HOST" \
  --port "$PORT" \
  --max-concurrency "$MAX_CONC" \
  --mtp-draft-tokens "$MTP_TOKENS" \
  --kv-cache-limit memory \
  --embedding-table-storage disk \
  --embedding-table-cache-size "$EMBEDDING_CACHE" \
  --prefix-cache-memory "$PREFIX_CACHE" \
  --no-advertise
