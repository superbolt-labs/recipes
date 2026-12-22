#!/usr/bin/env bash
# SuperBolt Labs — Mistral 5 (NemoChonk-Nano-95B-A7B-Preview) Dynamic GGUF (Linux & macOS)
set -euo pipefail

require_cmd() {
  local cmd="$1"
  local hint="$2"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "ERROR: '$cmd' is not installed or not on PATH." >&2
    echo "  Install: $hint" >&2
    exit 1
  fi
}

OS_NAME="$(uname -s)"
if [[ "$OS_NAME" == "Darwin" ]]; then
  LLAMA_HINT="brew install llama.cpp"
else
  LLAMA_HINT="Build latest llama.cpp with native NemoChonk support (-DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=121a for GB10)"
fi

require_cmd "hf" 'pip install -U "huggingface_hub[cli,hf_xet]"'
require_cmd "llama-server" "$LLAMA_HINT"

REPO="${REPO:-superbolt-labs/NemoChonk-Nano-95B-A7B-Preview-GGUF}"
TIER="${TIER:-SB-IQ4_XS}"            # SB-IQ4_XS | SB-Q3_K_XL | SB-IQ3_XXS | SB-Q2_K_XL | native-MXFP4-BF16
COMPANIONS="${COMPANIONS:-native}"   # native (BF16) | compact (Q8_0 vision + Q4_K_M MTP)
MODEL_DIR="${MODEL_DIR:-$HOME/models/NemoChonk-Nano-95B-A7B-Preview-GGUF}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8080}"
CTX_SIZE="${CTX_SIZE:-131072}"
CACHE_TYPE="${CACHE_TYPE:-q8_0}"
NGL="${NGL:-999}"

if [[ "$COMPANIONS" == "compact" ]]; then
  MMPROJ_NAME="mmproj-NemoChonk-Nano-95B-A7B-Preview-Q8_0.gguf"
  MTP_NAME="mtp-NemoChonk-Nano-95B-A7B-Preview-Q4_K_M.gguf"
else
  MMPROJ_NAME="mmproj-NemoChonk-Nano-95B-A7B-Preview-native-BF16.gguf"
  MTP_NAME="mtp-NemoChonk-Nano-95B-A7B-Preview-native-BF16.gguf"
fi

GGUF_NAME="NemoChonk-Nano-95B-A7B-Preview-${TIER}.gguf"
mkdir -p "$MODEL_DIR"

echo "=== Downloading ${GGUF_NAME} + ${COMPANIONS} vision & MTP companions from ${REPO} ==="
hf download "$REPO" \
  --include "$GGUF_NAME" "$MMPROJ_NAME" "$MTP_NAME" \
  --local-dir "$MODEL_DIR"

echo "=== Launching llama-server (${OS_NAME}) on http://${HOST}:${PORT} ==="
exec llama-server \
  -m "${MODEL_DIR}/${GGUF_NAME}" \
  --mmproj "${MODEL_DIR}/${MMPROJ_NAME}" \
  -md "${MODEL_DIR}/${MTP_NAME}" \
  --spec-type draft-mtp \
  --spec-draft-n-max 1 \
  -ngl "$NGL" \
  -c "$CTX_SIZE" \
  -b 2048 -ub 1024 \
  -fa on \
  -ctk "$CACHE_TYPE" \
  -ctv "$CACHE_TYPE" \
  --jinja \
  --host "$HOST" \
  --port "$PORT"
