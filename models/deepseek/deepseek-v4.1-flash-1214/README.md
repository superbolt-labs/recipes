# DeepSeek-V4.1-Flash-1214 · Serving &amp; Benchmarking Recipes

* **Hugging Face Collection:** [SuperBolt Labs `DeepSeek-V4.1-Flash-1214` Collection](https://huggingface.co/collections/superbolt-labs/deepseek-v41-flash-1214-6b227bb4dca307cdeee7437a)
* **Quantized Weights (`3.05 bpw` EXL3-SC):** [`superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3`](https://huggingface.co/superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3)
  * **6-Domain Mean KLD:** **`0.0406 nats`** (`+1.37%` PPL) · **WikiText-2 Mean KLD:** **`0.0487 nats`** (`+3.20%` PPL) *(DOUBLE GOLD vs. upstream FP8+MXFP4 reference; `0.0686` 6-dom KLD / `89.38%` Top-1 vs. unquantized BF16)*
  * **Engrams:** `188.83 GiB` native unquantized Engram tables preserved on NVMe SSD (`0.0 GiB` GPU VRAM)
* **Pre-Compiled Dual-GB10 Flare Core:** [`superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3-Flare-2xGB10`](https://huggingface.co/superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3-Flare-2xGB10)

---

## Verified Hardware Speed &amp; KLD Benchmarks

> **Target Hardware Fit:** Requires `~212 GiB` GPU/unified weight memory (does **not** fit on single RTX 3090 24 GiB or RTX 5090 32 GiB). Tested on **Dual 128 GiB GB10 (`TP=2`, Dual-Rail 200GbE Direct RoCE)** with `Flare v0.7.5`, `DSpark (draft_tokens=7)`, Vision ON, and NVMe SSD Engrams.

| Hardware Profile | Quant &amp; Mean KLD | Runtime | Available KV Cache | Prefill (`8K` / `32K` / `64K` / `128K`) | Decode `C=1` (`0` / `8K` / `32K`) | Decode `C=2` / `C=4` / `C=8` (`8K` agg) |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **Dual GB10** (`2× 128 GiB`, `TP=2`, **`C=8` SM121 Autotuned** ★) | `EXL3-SC 3.05 bpw` · **`0.0406`** (6-dom) / **`0.0487`** (Wiki2) | `Flare v0.7.5` · `DSpark k=7` | **`3,655,424` tok** (`3.66M` FP4 KV · `3.1 GiB`, `+34.2%`) | **`3,570`** / **`3,839`** / **`3,849`** / **`3,969 tok/s`** | **`42.1`** / **`41.7`** / `39.6 tok/s` | **`62.1`** / `85.1` / **`131.6 tok/s`** |
| **Dual GB10** (`2× 128 GiB`, `TP=2`, `C=16` baseline) | `EXL3-SC 3.05 bpw` · **`0.0406`** (6-dom) / **`0.0487`** (Wiki2) | `Flare v0.7.5` · `DSpark k=7` | `2,723,328` tok (`2.72M` FP4 KV · `2.32 GiB`) | `3,405` / `3,757` / `3,574` / `3,943 tok/s` | `41.7` / `41.3` / `45.2 tok/s` | `63.0` / `97.4` / `134.0` (`199.4` @ `C=16`) |
| **RTX 5090 (32 GiB) / RTX 3090 (24 GiB)** | — | — | — | *N/A — model backbone (`205.5 GiB`) exceeds single-GPU VRAM* | — | — |

---

## Option 1 · Dual 128 GiB GB10 (`TP=2`) with Pre-Built `Flare v0.7.5` Core (Recommended)

Zero compilation required — download the signed payload-v2 core on both GB10 nodes and launch directly over dual-rail 200GbE RoCE (or TCP fallback).

### 1. Prerequisites (Both Nodes)
* `flare >= 0.7.5` installed on both `rank 0` (head) and `rank 1` (worker).
* `~420 GiB` free NVMe on each GB10 (for the signed core + native SSD Engram table).
* Copy [`config.toml.example`](./config.toml.example) to `~/.config/flare/config.toml` (`reserve = "0"` maximizes native FP4 KV cache capacity).
* Trust the SuperBolt Labs publisher key (included in the Hugging Face core repo as `publisher.json`):

```bash
hf download superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3-Flare-2xGB10 publisher.json --local-dir ~/.config/flare/superbolt-labs
flare trust add ~/.config/flare/superbolt-labs/publisher.json
```

### 2. Launch Across Both GB10 Nodes

**On Rank 0 (Head node):**
```bash
HEAD_IP="198.51.100.11" \
PORT=8041 \
MAX_CONCURRENCY=8 \
EMBEDDING_CACHE="128M" \
./serve-flare-2xgb10-rank0.sh
```

**On Rank 1 (Worker node):**
```bash
HEAD_IP="198.51.100.11" \
./serve-flare-2xgb10-rank1.sh
```

> **Memory &amp; KV Cache Tip:** Setting `MAX_CONCURRENCY=8` and `EMBEDDING_CACHE="128M"` with `reserve = "0"` frees maximum unified memory for native FP4 KV cache (**`0.85 GiB` per `1M` FP4 KV tokens**, unlocking multi-million-token KV pools without swap pressure) while keeping `DSpark (draft_tokens=7)` and Vision enabled.

### 3. Verify &amp; Benchmark
```bash
BASE_URL="http://127.0.0.1:8041" ./benchmark.sh
```

---

## Option 2 · `ExLlamaV3` / `TabbyAPI` (`2× 96–128 GiB` or `4× 48 GiB`)

Download the standalone `3.05 bpw` EXL3-SC weights directly:

```bash
pip install -U "huggingface_hub[cli,hf_xet]"
hf download superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3 --local-dir ./DeepSeek-V4.1-Flash-1214-EXL3
```

Key runtime requirements:
* **GPU Weight Split:** `~205.5 GiB` total across active GPUs (`TP=2` on `2× 128 GiB`, or `TP=4` on `4× 80 GiB` / `4× 96 GiB`).
* **Engram / PLE Table:** Keep `ngram_embedding` offloaded to host RAM / NVMe (`0.0 GiB` VRAM) — never quantize or drop the Engram shards.
* **KV Cache:** Use Q4 / FP4 KV cache to maximize context headroom up to the full `1M`-token window.

---

## Option 3 · Community vLLM &amp; SGLang EXL3 Plugins

Mainline `vLLM` and `SGLang` do not natively load EXL3 checkpoints yet. Community plugins exist for standard EXL3 models:
* **vLLM:** [`yeasah/vllm-exl3-plugin`](https://github.com/yeasah/vllm-exl3-plugin) (NVIDIA sm_80+ via `vllm.general_plugins`)
* **SGLang:** [`sybil-solutions/trellis-serve`](https://github.com/sybil-solutions/trellis-serve) (`sglang-exl3`, registering `--quantization exl3` via `sglang.srt.plugins`)

> **Engram SSD-Offload Note:** Because `DeepSeek-V4.1-Flash-1214` relies on an **85 GiB full-precision SSD-offloaded Engram table (`engram.safetensors`)** plus **`DSpark` speculative drafting**, **Hyperflare (`flare` v0.7.5+)** and **ExLlamaV3 / TabbyAPI** remain the recommended production runtimes for zero-VRAM Engram streaming.
- **Flare:** [`superbolt-labs/DeepSeek-V4.1-Flash-1214-TrellisMX-Flare-2xGB10`](https://huggingface.co/superbolt-labs/DeepSeek-V4.1-Flash-1214-TrellisMX-Flare-2xGB10)
- **GGUF:** [`superbolt-labs/DeepSeek-V4.1-Flash-1214-GGUF`](https://huggingface.co/superbolt-labs/DeepSeek-V4.1-Flash-1214-GGUF)
