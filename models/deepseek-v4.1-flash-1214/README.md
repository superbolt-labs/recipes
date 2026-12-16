# DeepSeek-V4.1-Flash-1214 · Serving &amp; Benchmarking Recipes

* **Hugging Face Collection:** [SuperBolt Labs `DeepSeek-V4.1-Flash-1214` Collection](https://huggingface.co/collections/superbolt-labs/deepseek-v41-flash-1214-6b227bb4dca307cdeee7437a)
* **Quantized Weights (`3.09 bpw` EXL3-SC):** [`superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3`](https://huggingface.co/superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3)
  * `0.0562` 5-domain mean KLD · `90.87%` Top-1 match · `188.8 GiB` native Engram tables preserved on SSD (`0.0 GiB` GPU VRAM)
* **Pre-Compiled Dual-GB10 Flare Core:** [`superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3-Flare-2xGB10`](https://huggingface.co/superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3-Flare-2xGB10)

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
HEAD_IP="192.168.177.11" \
PORT=8041 \
MAX_CONCURRENCY=8 \
EMBEDDING_CACHE="128M" \
./serve-flare-2xgb10-rank0.sh
```

**On Rank 1 (Worker node):**
```bash
HEAD_IP="192.168.177.11" \
./serve-flare-2xgb10-rank1.sh
```

> **Memory &amp; KV Cache Tip:** Setting `MAX_CONCURRENCY=8` and `EMBEDDING_CACHE="128M"` with `reserve = "0"` frees maximum unified memory for native FP4 KV cache (**`0.85 GiB` per `1M` FP4 KV tokens**, unlocking multi-million-token KV pools without swap pressure) while keeping `DSpark (draft_tokens=7)` and Vision enabled.

### 3. Verify &amp; Benchmark
```bash
BASE_URL="http://127.0.0.1:8041" ./benchmark.sh
```

---

## Option 2 · `ExLlamaV3` / `TabbyAPI` (`2× 96–128 GiB` or `4× 48 GiB`)

Download the standalone `3.09 bpw` EXL3-SC weights directly:

```bash
pip install -U "huggingface_hub[cli,hf_xet]"
hf download superbolt-labs/DeepSeek-V4.1-Flash-1214-EXL3 --local-dir ./DeepSeek-V4.1-Flash-1214-EXL3
```

Key runtime requirements:
* **GPU Weight Split:** `~212 GiB` total across active GPUs (`TP=2` on `2× 128 GiB`, or `TP=4` on `4× 80 GiB` / `4× 96 GiB`).
* **Engram / PLE Table:** Keep `ngram_embedding` offloaded to host RAM / NVMe (`0.0 GiB` VRAM) — never quantize or drop the Engram shards.
* **KV Cache:** Use Q4 / FP4 KV cache to maximize context headroom up to the full `1M`-token window.
