#!/usr/bin/env bash
# SuperBolt Labs — DeepSeek-V4.1-Flash-1214 (EXL3-SC 3.09 bpw)
# Dual-GB10 (TP=2) Flare v0.7.5 Rank 0 (Head) Launch Script (Linux ARM64/x86_64)
set -euo pipefail

if ! command -v flare >/dev/null 2>&1; then
  echo "ERROR: 'flare' CLI (>= 0.7.5) is not installed or not on PATH." >&2
  echo "  Install: https://github.com/NVIDIA/hyperflare-inference/releases" >&2
  exit 1
fi

MODEL="${MODEL:-superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3-Flare-2xGB10}"
HEAD_IP="${HEAD_IP:-127.0.0.1}"
RENDEZVOUS_PORT="${RENDEZVOUS_PORT:-29640}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8041}"
MAX_CONCURRENCY="${MAX_CONCURRENCY:-8}"
MTP_DRAFT_TOKENS="${MTP_DRAFT_TOKENS:-7}"
EMBEDDING_CACHE="${EMBEDDING_CACHE:-128M}"
SERVED_NAME="${SERVED_NAME:-deepseek-v4.1-flash-1214}"
CONFIG_PATH="${CONFIG_PATH:-$HOME/.config/flare/config.toml}"

if [[ ! -f "$CONFIG_PATH" ]]; then
  echo "NOTE: ${CONFIG_PATH} not found — copy ./config.toml.example to set reserve=\"0\" for maximum FP4 KV cache." >&2
fi

# Direct dual-rail 200GbE RoCE interface example (uncomment & match `ibv_devinfo` on your cluster):
# export UCX_NET_DEVICES="${UCX_NET_DEVICES:-rocep1s0f0:1,roceP2p1s0f0:1}"
# export NCCL_IB_HCA="${NCCL_IB_HCA:-rocep1s0f0,roceP2p1s0f0}"

exec flare run "$MODEL" \
  --config "$CONFIG_PATH" \
  --gpus 0 \
  --ranks 2 \
  --rendezvous "${HEAD_IP}:${RENDEZVOUS_PORT}" \
  --host "$HOST" \
  --port "$PORT" \
  --served-model-name "$SERVED_NAME" \
  --max-concurrency "$MAX_CONCURRENCY" \
  --mtp-draft-tokens "$MTP_DRAFT_TOKENS" \
  --kv-cache-limit memory \
  --embedding-table-storage disk \
  --embedding-table-cache-size "$EMBEDDING_CACHE" \
  --no-advertise
