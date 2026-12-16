<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/emblem-dark.svg">
    <img alt="SuperBolt Labs" src="./assets/emblem-light.svg" width="84">
  </picture>

  <h1>SuperBolt Labs · Inference &amp; Serving Recipes</h1>

  <p><strong>Production-tested serving, tuning, and benchmarking recipes for <a href="https://huggingface.co/superbolt-labs">SuperBolt Labs</a> quantized models.</strong><br/>
  Zero-bloat configs for <code>Flare</code> (Blackwell SM120 / SM121), <code>ExLlamaV3</code> / <code>TabbyAPI</code>, and <code>llama.cpp</code>.</p>
</div>

---

## Model Catalog

| Model Family | Hugging Face Collection | Formats Covered | Target Hardware | Recipe Directory |
| :--- | :--- | :--- | :--- | :--- |
| **`DeepSeek-V4.1-Flash-1214`** | [DeepSeek-V4.1-Flash-1214 Collection](https://huggingface.co/collections/superbolt-labs/deepseek-v41-flash-1214-6b227bb4dca307cdeee7437a) | `EXL3-SC (3.09 bpw)` · Pre-built Dual-GB10 `Flare v0.7.5` Core | Dual `128 GiB GB10` (TP=2), `2× 96–128 GiB`, `4× 48 GiB` | [`models/deepseek-v4.1-flash-1214/`](./models/deepseek-v4.1-flash-1214/) |
| **`Qwen4-35B-A3B`** | [Qwen4-35B-A3B Collection](https://huggingface.co/collections/superbolt-labs/qwen4-35b-a3b-6b227bb4564af6bdbb6ea5bd) | `GGUF` · `NVFP4` · `MXFP8` · `EXL3 / EXL3-SC` | `16–24 GiB` GPUs, `32 GiB RTX 5090`, `128 GiB GB10` / `H100` | [`models/qwen4-35b-a3b/`](./models/qwen4-35b-a3b/) |

---

## Quick Hardware Picker

| Available VRAM / Unified RAM | Recommended Model &amp; Format | Runtime | Recipe |
| :--- | :--- | :--- | :--- |
| **16–24 GiB GPU** (RTX 3090 / 4090 / 5080) | `Qwen4-35B-A3B` · `EXL3 3.50–4.17 bpw` or `GGUF SB-IQ3_S` / `SB-Q3_K_XL` | `ExLlamaV3` / `llama.cpp` | [`exllamav3-tabbyapi.sh`](./models/qwen4-35b-a3b/exllamav3-tabbyapi.sh) · [`llama-cpp-gguf.sh`](./models/qwen4-35b-a3b/llama-cpp-gguf.sh) |
| **32 GiB Blackwell** (RTX 5090) | `Qwen4-35B-A3B-NVFP4` (`DFlash2 k=7`, `NVFP4-4o6K` KV, `340–360 tok/s` C=1, `3,842 tok/s` C=64) | `Flare` (Hyperflare) | [`flare-nvfp4-5090.sh`](./models/qwen4-35b-a3b/flare-nvfp4-5090.sh) |
| **48–128 GiB** (`GB10` / `H100` / `2× 48 GiB`) | `Qwen4-35B-A3B-MXFP8` (`0.0020` KLD, `1M` context, full `BF16` Engram on NVMe) | `Flare` (Hyperflare) | [`flare-mxfp8-gb10.sh`](./models/qwen4-35b-a3b/flare-mxfp8-gb10.sh) |
| **2× 128 GiB GB10** (Direct 200GbE RoCE / TCP) | `DeepSeek-V4.1-Flash-1214-EXL3` (`3.09 bpw`, `0.0562` KLD, `DSpark k=7`, Vision, SSD Engrams) | `Flare v0.7.5` (`TP=2`) | [`serve-flare-2xgb10-rank0.sh`](./models/deepseek-v4.1-flash-1214/serve-flare-2xgb10-rank0.sh) |

---

## Standing SuperBolt Engineering Standards

1. **Zero-Compromise Engram / PLE Policy:** All SuperBolt releases for models with Engram / Per-Layer Embedding (`ngram_embedding`) tables keep those tables **100% unquantized in native precision on SSD/NVMe or host RAM** (`0.0 GiB` GPU VRAM tax). Every recipe in this repository enforces `--embedding-table-storage disk` (or off-GPU CPU RAM) so long-context recall never collapses.
2. **Bit-Honest Receipts:** Every KLD, perplexity, Top-1 match, and throughput figure cited in these recipes comes directly from deterministic local hardware measurements — zero extrapolated numbers. See [`benchmarks/README.md`](./benchmarks/README.md) to reproduce our speed and KLD audits.
3. **Model X-Ray Protection:** High-sensitivity transformer blocks, routers, norms, and vision towers are protected at higher precision automatically during quantization.

---

## License

Recipes and shell scripts in this repository are licensed under the [Apache 2.0 License](./LICENSE). Individual model weights remain subject to their respective upstream model licenses on Hugging Face.
