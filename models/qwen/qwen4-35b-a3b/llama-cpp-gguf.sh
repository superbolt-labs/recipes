#!/usr/bin/env bash
# SuperBolt Labs — Qwen4-35B-A3B Surgical GGUF (Linux & macOS Apple Silicon / Metal)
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

REPO="${REPO:-superbolt-labs/Qwen4-35B-A3B-GGUF}"
TIER="${TIER:-SB-Q4_K_XL}"           # SB-Q4_K_XL | SB-Q5_K_XL | SB-Q6_K_XL | SB-Q3_K_XL | SB-IQ3_S | SB-IQ2_XXS
MODEL_DIR="${MODEL_DIR:-$HOME/models/Qwen4-35B-A3B-GGUF}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8080}"
CTX_SIZE="${CTX_SIZE:-65536}"
CACHE_TYPE="${CACHE_TYPE:-q8_0}"
NGL="${NGL:-999}"

mkdir -p "$MODEL_DIR"

echo "=== Downloading ${TIER} + BF16 vision mmproj from ${REPO} ==="
hf download "$REPO" \
  --include "${TIER}/*.gguf" "mmproj-BF16.gguf" \
  --local-dir "$MODEL_DIR"

GGUF_FILE="$(find "${MODEL_DIR}/${TIER}" -maxdepth 1 -name '*.gguf' | sort | head -n 1)"
MMPROJ_FILE="${MODEL_DIR}/mmproj-BF16.gguf"

if [[ -z "$GGUF_FILE" ]]; then
  echo "ERROR: No .gguf file found under ${MODEL_DIR}/${TIER}" >&2
  exit 1
fi

EXTRA_ARGS=()
if [[ -f "$MMPROJ_FILE" ]]; then
  EXTRA_ARGS+=(--mmproj "$MMPROJ_FILE")
fi

echo "=== Launching llama-server (${OS_NAME}) on http://${HOST}:${PORT} (${GGUF_FILE}) ==="
exec llama-server \
  -m "$GGUF_FILE" \
  "${EXTRA_ARGS[@]}" \
  -ngl "$NGL" \
  -c "$CTX_SIZE" \
  -fa on \
  -ctk "$CACHE_TYPE" \
  -ctv "$CACHE_TYPE" \
  --host "$HOST" \
  --port "$PORT"
