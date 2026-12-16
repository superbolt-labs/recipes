<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/emblem-dark.svg">
    <img alt="SuperBolt Labs" src="./assets/emblem-light.svg" width="84">
  </picture>

  <h1>SuperBolt Labs · Inference &amp; Serving Recipes</h1>

  <p><strong>Production-tested serving, tuning, and benchmarking recipes for <a href="https://huggingface.co/superbolt-labs">SuperBolt Labs</a> quantized models.</strong><br/>
  One-command launchers with automatic prerequisite checks for <strong>Linux</strong>, <strong>Windows (PowerShell)</strong>, and <strong>macOS (Apple Silicon)</strong>.</p>
</div>

---

## OS &amp; Runtime Compatibility Matrix

| Format / Runtime | Linux (x86_64 &amp; ARM64) | Windows (PowerShell) | macOS (Apple Silicon / Metal) |
| :--- | :---: | :---: | :---: |
| **`GGUF` (`llama.cpp`)** | ✅ [`llama-cpp-gguf.sh`](./models/qwen/qwen4-35b-a3b/llama-cpp-gguf.sh) | ✅ [`llama-cpp-gguf.ps1`](./models/qwen/qwen4-35b-a3b/llama-cpp-gguf.ps1) | ✅ [`llama-cpp-gguf.sh`](./models/qwen/qwen4-35b-a3b/llama-cpp-gguf.sh) (`brew install llama.cpp`) |
| **`NVFP4` (`Flare` · RTX 5090)** | ✅ [`flare-nvfp4-5090.sh`](./models/qwen/qwen4-35b-a3b/flare-nvfp4-5090.sh) | ✅ [`flare-nvfp4-5090.ps1`](./models/qwen/qwen4-35b-a3b/flare-nvfp4-5090.ps1) | — *(NVIDIA Blackwell CUDA only)* |
| **`EXL3 / EXL3-SC` (`TabbyAPI`)** | ✅ [`exllamav3-tabbyapi.sh`](./models/qwen/qwen4-35b-a3b/exllamav3-tabbyapi.sh) | ✅ [`exllamav3-tabbyapi.ps1`](./models/qwen/qwen4-35b-a3b/exllamav3-tabbyapi.ps1) | — *(NVIDIA CUDA only)* |
| **`MXFP8` (`Flare` · GB10 / H100)** | ✅ [`flare-mxfp8-gb10.sh`](./models/qwen/qwen4-35b-a3b/flare-mxfp8-gb10.sh) | WSL2 | — *(NVIDIA CUDA only)* |
| **Dual-GB10 `Flare` (`DeepSeek-V4.1`)** | ✅ [`serve-flare-2xgb10-rank0.sh`](./models/deepseek/deepseek-v4.1-flash-1214/serve-flare-2xgb10-rank0.sh) | — *(Dual-GB10 Linux cluster)* | — |

> Every launcher checks for required CLI tools (`hf`, `llama-server`, `flare`) upfront and prints the exact one-line install command for your OS if anything is missing.

---

## Verified Hardware Speed &amp; Mean KLD Overview

All metrics below are directly measured on SuperBolt Labs hardware (**RTX 5090 32 GiB**, **RTX 3090 24 GiB**, and **Dual 128 GiB GB10**). Unmeasured cells are explicitly marked *Pending* — zero extrapolated numbers.

| Model &amp; Format | Target Hardware | Runtime &amp; Spec Decode | Mean KLD (nats) | Available KV Cache | Prefill (`8K` / Long) | Decode `C=1` | Peak Batch Throughput | Recipe |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`DeepSeek-V4.1-Flash-1214`** · `EXL3-SC 3.05 bpw` | **Dual GB10** (`2× 128 GiB`, `TP=2`, `C=8` SM121 Autotuned) | `Flare v0.7.5` · `DSpark (k=7)` · FP4 KV | **`0.0406`** *(6-dom)* / **`0.0487`** *(Wiki2)* | **`3.66M` tok** (`C=8`, `3.1 GiB`) *(2.72M @ `C=16`)* | **`3,570`** / **`3,969 tok/s`** (`128K`) | **`42.1`** (`0`) · **`41.7 tok/s`** (`8K`) | **`131.6 tok/s`** (`C=8`) · `199.4` (`C=16`) | [`models/deepseek/deepseek-v4.1-flash-1214/`](./models/deepseek/deepseek-v4.1-flash-1214/) |
| **`Qwen4-35B-A3B`** · `NVFP4` (`quality_w4a16`) | **RTX 5090** (`32 GiB`) | `Flare` · `DFlash2 (k=7)` · `NVFP4-4o6K` KV | **`0.0427`** *(5-dom)* | **`1.16M` tok** (`8.08 GiB` pool) | `26,612` / `27,345 tok/s` (`32K`) | **`340.1 tok/s`** (`8K`) · `317.6` (`32K`) | **`3,295.8`** (`C=47+DF2`) · **`3,841.7 tok/s`** (`C=64`) | [`flare-nvfp4-5090.{sh,ps1}`](./models/qwen/qwen4-35b-a3b/) |
| **`Qwen4-35B-A3B`** · `NVFP4` (`FP8 / BF16 KV`) | **RTX 5090** (`32 GiB`) | `Flare` · `DFlash2 (k=7)` | **`0.0427`** *(5-dom)* | **`688K`** (`FP8`) / **`354K` tok** (`BF16`) | `27,390` / **`28,169 tok/s`** (`32K`) | `337.2` (`8K`) · **`360.0 tok/s`** (`32K`) | `2,075.9 tok/s` (`C=16`) | [`flare-nvfp4-5090.{sh,ps1}`](./models/qwen/qwen4-35b-a3b/) |
| **`Qwen4-35B-A3B`** · `GGUF` (`SB-Q4_K_XL` / `SB-IQ3_S`) | **RTX 5090** / **RTX 3090** / Apple Silicon | `llama.cpp` (CUDA / Metal) | **`0.0185`** (`Q4_K_XL`) · **`0.0425`** (`IQ3_S`) | *Pending* | *Pending* | *Pending* | *Pending* | [`llama-cpp-gguf.{sh,ps1}`](./models/qwen/qwen4-35b-a3b/) |
| **`Qwen4-35B-A3B`** · `EXL3` (`4.17–6.00 bpw`) | **RTX 5090** (`32 GiB`) / **RTX 3090** (`24 GiB`) | `ExLlamaV3` / `TabbyAPI` | **`0.0185`** (`6.0b`) · **`0.0411`** (`4.17b SC+MAE`) | *Pending* | *Pending* | *Pending* | *Pending* | [`exllamav3-tabbyapi.{sh,ps1}`](./models/qwen/qwen4-35b-a3b/) |
| **`Qwen4-35B-A3B`** · `MXFP8` (`W8A16` + BF16 Engram) | **1× GB10** (`128 GiB`) / **Dual GB10** | `Flare` · `1M` Context (`FP8` / `NVFP4-4o6K` KV) | **`0.0113`** *(11-dom med)* | **`1.00M` tok** *(verified `1M` window)* | *Pending* | *Pending* | *Pending* | [`flare-mxfp8-gb10.sh`](./models/qwen/qwen4-35b-a3b/flare-mxfp8-gb10.sh) |

---

## Model Catalog

| Model Family | Hugging Face Collection | Formats Covered | Target Hardware | Recipe Directory |
| :--- | :--- | :--- | :--- | :--- |
| **`DeepSeek-V4.1-Flash-1214`** | [DeepSeek-V4.1-Flash-1214 Collection](https://huggingface.co/collections/superbolt-labs/deepseek-v41-flash-1214-6b227bb4dca307cdeee7437a) | `EXL3-SC (3.05 bpw)` · Pre-built Dual-GB10 `Flare v0.7.5` Core | Dual `128 GiB GB10` (TP=2), `2× 96–128 GiB`, `4× 48 GiB` | [`models/deepseek/deepseek-v4.1-flash-1214/`](./models/deepseek/deepseek-v4.1-flash-1214/) |
| **`Qwen4-35B-A3B`** | [Qwen4-35B-A3B Collection](https://huggingface.co/collections/superbolt-labs/qwen4-35b-a3b-6b227bb4564af6bdbb6ea5bd) | `GGUF` · `NVFP4` · `MXFP8` · `EXL3 / EXL3-SC` | `16–24 GiB` GPUs (RTX 3090), `32 GiB RTX 5090`, Apple Silicon, `128 GiB GB10` | [`models/qwen/qwen4-35b-a3b/`](./models/qwen/qwen4-35b-a3b/) |

---

## Standing SuperBolt Engineering Standards

1. **Zero-Compromise Engram / PLE Policy:** All SuperBolt releases for models with Engram / Per-Layer Embedding (`ngram_embedding`) tables keep those tables **100% unquantized in native precision on SSD/NVMe or host RAM** (`0.0 GiB` GPU VRAM tax). Every recipe in this repository enforces `--embedding-table-storage disk` (or off-GPU CPU RAM) so long-context recall never collapses.
2. **Bit-Honest Receipts:** Every KLD, perplexity, Top-1 match, and throughput figure cited in these recipes comes directly from deterministic local hardware measurements — zero extrapolated numbers. See [`benchmarks/README.md`](./benchmarks/README.md) to reproduce our speed and KLD audits.
3. **Model X-Ray Protection:** High-sensitivity transformer blocks, routers, norms, and vision towers are protected at higher precision automatically during quantization.

---

## License

Recipes and launch scripts in this repository are licensed under the [Apache 2.0 License](./LICENSE). Individual model weights remain subject to their respective upstream model licenses on Hugging Face.
