#!/usr/bin/env bash
# SuperBolt Labs — NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16 Dynamic GGUF (Linux & macOS Apple Silicon / Metal)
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

REPO="${REPO:-superbolt-labs/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16-GGUF}"
TIER="${TIER:-SB-Q4_K_XL}"
MODEL_DIR="${MODEL_DIR:-$HOME/models/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16-GGUF}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8080}"
CTX_SIZE="${CTX_SIZE:-65536}"
CACHE_TYPE="${CACHE_TYPE:-q8_0}"
NGL="${NGL:-999}"

mkdir -p "$MODEL_DIR"

echo "=== Downloading ${TIER} from ${REPO} ==="
hf download "$REPO" \
  --include "*${TIER}*.gguf" "*mmproj*.gguf" "*mtp*.gguf" "*dflash*.gguf" \
  --local-dir "$MODEL_DIR"

GGUF_FILE="$(find "$MODEL_DIR" -maxdepth 2 -type f -name "*${TIER}*.gguf" ! -name "*mmproj*" ! -name "*imatrix*" | sort | head -n 1)"
if [[ -z "$GGUF_FILE" ]]; then
  echo "ERROR: No .gguf file matching *${TIER}*.gguf under $MODEL_DIR" >&2
  exit 1
fi

EXTRA_ARGS=()
MMPROJ_FILE="$(find "$MODEL_DIR" -maxdepth 2 -type f -name "*mmproj*.gguf" | sort | head -n 1 || true)"
if [[ -n "$MMPROJ_FILE" ]]; then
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
  --jinja \
  --host "$HOST" \
  --port "$PORT"
