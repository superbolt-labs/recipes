#!/usr/bin/env bash
# SuperBolt Labs — Qwen3.8-27B EXL3-SC Download & TabbyAPI Config Generator (Linux)
set -euo pipefail

if ! command -v hf >/dev/null 2>&1; then
  echo "ERROR: 'hf' CLI is not installed or not on PATH." >&2
  echo '  Install: pip install -U "huggingface_hub[cli,hf_xet]"' >&2
  exit 1
fi

REPO="${REPO:-superbolt-labs/Qwen3.8-27B-EXL3}"
REVISION="${REVISION:-main}"         # main (4.00bpw_sc) | 3.50bpw | 3.00bpw | 2.50bpw
MODEL_DIR="${MODEL_DIR:-$HOME/models/Qwen3.8-27B-EXL3-${REVISION}}"
CACHE_MODE="${CACHE_MODE:-Q4}"
MAX_SEQ_LEN="${MAX_SEQ_LEN:-65536}"

echo "=== Downloading ${REPO} (revision=${REVISION}) -> ${MODEL_DIR} ==="
hf download "$REPO" --revision "$REVISION" --local-dir "$MODEL_DIR"

CONFIG_OUT="${MODEL_DIR}/tabbyapi-config.yml"
cat > "$CONFIG_OUT" <<EOF
# Auto-generated SuperBolt Labs TabbyAPI config for Qwen3.8-27B-EXL3 (${REVISION})
network:
  host: 0.0.0.0
  port: 5000

model:
  model_dir: $(dirname "$MODEL_DIR")
  model_name: $(basename "$MODEL_DIR")
  max_seq_len: ${MAX_SEQ_LEN}
  cache_mode: ${CACHE_MODE}
  tensor_parallel: false
EOF

echo "=== Ready! TabbyAPI config written to: ${CONFIG_OUT} ==="
echo "Next: install TabbyAPI (https://github.com/theroyallab/tabbyAPI) and launch:"
echo "  python start.py --config \"${CONFIG_OUT}\""
