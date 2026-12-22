#!/usr/bin/env bash
# SuperBolt Labs — Muse Glimmer 1.5 30B Dynamic GGUF + DFlash-2 + Vision (Linux & macOS)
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
  LLAMA_HINT="https://github.com/ggml-org/llama.cpp/releases (build with Muse Glimmer 1.5 DFlash-2/vision support)"
fi

require_cmd "hf" 'pip install -U "huggingface_hub[cli,hf_xet]"'
require_cmd "llama-server" "$LLAMA_HINT"

REPO="${REPO:-superbolt-labs/Muse-Glimmer-1.5-30B-GGUF}"
TIER="${TIER:-SB-Q4_K_XL}"           # SB-Q8_0 | SB-Q6_K_XL | SB-Q5_K_XL | SB-Q4_K_XL | SB-IQ4_XS | SB-Q3_K_XL | SB-IQ3_XXS | SB-Q2_K_XL
MODEL_DIR="${MODEL_DIR:-$HOME/models/Muse-Glimmer-1.5-30B-GGUF}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8080}"
CTX_SIZE="${CTX_SIZE:-65536}"
CACHE_TYPE="${CACHE_TYPE:-q8_0}"
NGL="${NGL:-999}"

GGUF_NAME="Muse-Glimmer-1.5-30B-${TIER}.gguf"
MMPROJ_NAME="mmproj-Muse-Glimmer-1.5-30B-INT4.gguf"
DFLASH_NAME="dflash-Muse-Glimmer-1.5-30B-NVFP4.gguf"
mkdir -p "$MODEL_DIR"

echo "=== Downloading ${GGUF_NAME} + DFlash-2 drafter + INT4 vision projector from ${REPO} ==="
hf download "$REPO" \
  --include "$GGUF_NAME" "$MMPROJ_NAME" "$DFLASH_NAME" \
  --local-dir "$MODEL_DIR"

echo "=== Launching llama-server (${OS_NAME}) on http://${HOST}:${PORT} ==="
exec llama-server \
  -m "${MODEL_DIR}/${GGUF_NAME}" \
  --mmproj "${MODEL_DIR}/${MMPROJ_NAME}" \
  -md "${MODEL_DIR}/${DFLASH_NAME}" \
  --spec-type draft-dflash \
  --spec-draft-n-max 15 \
  --image-max-tokens 4096 \
  -ngl "$NGL" \
  -c "$CTX_SIZE" \
  -fa on \
  -ctk "$CACHE_TYPE" \
  -ctv "$CACHE_TYPE" \
  --jinja \
  --host "$HOST" \
  --port "$PORT"
