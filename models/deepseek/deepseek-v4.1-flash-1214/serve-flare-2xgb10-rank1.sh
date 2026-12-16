#!/usr/bin/env bash
# SuperBolt Labs — DeepSeek-V4.1-Flash-1214 (EXL3-SC 3.09 bpw)
# Dual-GB10 (TP=2) Flare v0.7.5 Rank 1 (Worker) Join Script (Linux ARM64/x86_64)
set -euo pipefail

if ! command -v flare >/dev/null 2>&1; then
  echo "ERROR: 'flare' CLI (>= 0.7.5) is not installed or not on PATH." >&2
  echo "  Install: https://github.com/NVIDIA/hyperflare-inference/releases" >&2
  exit 1
fi

HEAD_IP="${HEAD_IP:?Set HEAD_IP to your Rank 0 head node IP (e.g. HEAD_IP=192.168.177.11 ./serve-flare-2xgb10-rank1.sh)}"
RENDEZVOUS_PORT="${RENDEZVOUS_PORT:-29640}"
CONFIG_PATH="${CONFIG_PATH:-$HOME/.config/flare/config.toml}"

# Direct dual-rail 200GbE RoCE interface example (match Rank 0):
# export UCX_NET_DEVICES="${UCX_NET_DEVICES:-rocep1s0f0:1,roceP2p1s0f0:1}"
# export NCCL_IB_HCA="${NCCL_IB_HCA:-rocep1s0f0,roceP2p1s0f0}"

exec flare join "${HEAD_IP}:${RENDEZVOUS_PORT}" \
  --config "$CONFIG_PATH" \
  --rank 1 \
  --ranks 2 \
  --gpu 0
