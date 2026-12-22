#!/usr/bin/env bash
# SuperBolt Labs — Qwen3.8-27B Dynamic GGUF + BF16 Vision (Linux & macOS Apple Silicon)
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
  LLAMA_HINT="https://github.com/ggml-org/llama.cpp/releases (or build with -DGGML_CUDA=ON)"
fi

require_cmd "hf" 'pip install -U "huggingface_hub[cli,hf_xet]"'
require_cmd "llama-server" "$LLAMA_HINT"

REPO="${REPO:-superbolt-labs/Qwen3.8-27B-GGUF}"
TIER="${TIER:-SB-Q4_K_XL}"           # SB-Q8_0 | SB-Q6_K_XL | SB-Q5_K_XL | SB-Q4_K_XL | SB-IQ4_XS | SB-Q3_K_XL | SB-IQ3_XXS | SB-Q2_K_XL
MODEL_DIR="${MODEL_DIR:-$HOME/models/Qwen3.8-27B-GGUF}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8080}"
CTX_SIZE="${CTX_SIZE:-65536}"
CACHE_TYPE="${CACHE_TYPE:-q8_0}"
NGL="${NGL:-999}"

GGUF_NAME="Qwen3.8-27B-${TIER}.gguf"
MMPROJ_NAME="Qwen3.8-27B-mmproj-BF16.gguf"
mkdir -p "$MODEL_DIR"

echo "=== Downloading ${GGUF_NAME} + BF16 vision mmproj from ${REPO} ==="
hf download "$REPO" \
  --include "$GGUF_NAME" "$MMPROJ_NAME" \
  --local-dir "$MODEL_DIR"

echo "=== Launching llama-server (${OS_NAME}) on http://${HOST}:${PORT} ==="
exec llama-server \
  -m "${MODEL_DIR}/${GGUF_NAME}" \
  --mmproj "${MODEL_DIR}/${MMPROJ_NAME}" \
  -ngl "$NGL" \
  -c "$CTX_SIZE" \
  -fa on \
  -ctk "$CACHE_TYPE" \
  -ctv "$CACHE_TYPE" \
  --jinja \
  --host "$HOST" \
  --port "$PORT"
