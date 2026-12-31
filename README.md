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
| **`Mistral 5 · NemoChonk-Nano-95B-A7B`** · `GGUF` (`SB-IQ4_XS` / `SB-Q3_K_XL` / `SB-Q2_K_XL`) | **1× GB10** (`128 GiB`, `sm_121a`) / `48–64 GiB` GPUs / Apple Silicon | `llama.cpp` `7a4bee9` · Native BF16 `MTP` (`77%` accept) · `Q8_0` KV | **`0.0257`** (`IQ4_XS`) · **`0.0370`** (`Q3_K_XL`) · **`0.1067`** (`Q2_K_XL`) | **`1.05M` tok** (`1M` full ctx on `128 GiB` GB10) | **`533–539`** (`4K`) / **`515–520 tok/s`** (`32K`) | **`29.6–32.7`** (`4K`) · **`24.6–27.0 tok/s`** (`32K`) | *Single-user `llama-bench`* | [`models/mistral/nemochonk-nano-95b-a7b-preview/`](./models/mistral/nemochonk-nano-95b-a7b-preview/) |
| **`Muse-Glimmer-1.5-30B`** · `GGUF` (`SB-Q4_K_XL` / `SB-Q5_K_XL` / `SB-Q3_K_XL`) | **RTX 5090** (`32 GiB`) / **1× GB10** (`128 GiB`) / Apple Silicon | `llama.cpp` · `DFlash-2` NVFP4 + `INT4` Vision · `Q8_0` KV | **`0.0023`** (`Q5_K_XL`) · **`0.0079`** (`Q4_K_XL`) · **`0.0357`** (`Q3_K_XL`) | `64K–256K` (`32 GiB`) / `1M` (`128 GiB`) | **`2,615 tok/s`** (`Q4_K_XL`, `5090`) | **`451.2 tok/s`** (`Q4_K_XL`, `5090`) · `65.0` (`Q6_K_XL`, `GB10`) | *Single-user `llama-bench`* | [`models/meta/muse-glimmer-1.5-30b/`](./models/meta/muse-glimmer-1.5-30b/) |
| **`Qwen3.8-27B`** · `GGUF` (`SB-Q4_K_XL` / `SB-Q8_0`) &amp; `EXL3-SC` (`2.50–4.00 bpw`) | **RTX 5090** (`32 GiB`) / **RTX 3090** (`24 GiB`) / Apple Silicon | `llama.cpp` (`Q8_0` KV) / `ExLlamaV3` (`Q4` KV) | **`0.0233`** (`Q4_K_XL`) · **`0.0060`** (`EXL3 4.00b`) | `64K–128K` (`24–32 GiB`) | *Pending* | *Pending* | *Pending* | [`models/qwen/qwen3.8-27b/`](./models/qwen/qwen3.8-27b/) |

---

## Model Catalog

| Model Family | Hugging Face Collection | Formats Covered | Target Hardware | Recipe Directory |
| :--- | :--- | :--- | :--- | :--- |
| **`DeepSeek-V4.1-Flash-1214`** | [DeepSeek-V4.1-Flash-1214 Collection](https://huggingface.co/collections/superbolt-labs/deepseek-v41-flash-1214-6b227bb4dca307cdeee7437a) | `EXL3-SC (3.05 bpw)` · Pre-built Dual-GB10 `Flare v0.7.5` Core | Dual `128 GiB GB10` (TP=2), `2× 96–128 GiB`, `4× 48 GiB` | [`models/deepseek/deepseek-v4.1-flash-1214/`](./models/deepseek/deepseek-v4.1-flash-1214/) |
| **`Mistral 5 · NemoChonk-Nano-95B-A7B-Preview`** | [Mistral 5 Collection](https://huggingface.co/collections/superbolt-labs/mistral-5-6b2a7b9d11b331504cb464a1) | `GGUF` (Model X-Ray v2 + Native/Compact Vision &amp; MTP) | `1× 128 GiB GB10`, `48–64 GiB` GPUs, Apple Silicon | [`models/mistral/nemochonk-nano-95b-a7b-preview/`](./models/mistral/nemochonk-nano-95b-a7b-preview/) |
| **`Muse-Glimmer-1.5-30B`** | [Muse Glimmer 1.5 30B Collection](https://huggingface.co/collections/superbolt-labs/muse-glimmer-15-30b-6b26c85c95e8b631cc36c6eb) | `GGUF` (`SB-Q8_0` → `SB-IQ2_XS` + DFlash-2 + Vision) | `32 GiB RTX 5090`, `24 GiB RTX 3090`, Apple Silicon, `128 GiB GB10` | [`models/meta/muse-glimmer-1.5-30b/`](./models/meta/muse-glimmer-1.5-30b/) |
| **`Qwen4-35B-A3B`** | [Qwen4-35B-A3B Collection](https://huggingface.co/collections/superbolt-labs/qwen4-35b-a3b-6b227bb4564af6bdbb6ea5bd) | `GGUF` · `NVFP4` · `MXFP8` · `EXL3 / EXL3-SC` | `16–24 GiB` GPUs (RTX 3090), `32 GiB RTX 5090`, Apple Silicon, `128 GiB GB10` | [`models/qwen/qwen4-35b-a3b/`](./models/qwen/qwen4-35b-a3b/) |
| **`Qwen3.8-27B`** | [Qwen3.8-27B Collection](https://huggingface.co/collections/superbolt-labs/qwen38-27b-6b23acbd00fbf0c875b62ad4) | `GGUF` (`SB-Q8_0` → `SB-IQ1_M`) · `EXL3-SC` (`2.50–4.00 bpw`) | `12–24 GiB` GPUs (RTX 3090), `32 GiB RTX 5090`, Apple Silicon, `128 GiB GB10` | [`models/qwen/qwen3.8-27b/`](./models/qwen/qwen3.8-27b/) |
| **`NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16`** | [NVIDIA-Nemotron-Labs-Dory2.0-4B Collection](https://huggingface.co/collections/superbolt-labs/nvidia-nemotron-labs-dory20-4b-6b2afc74a8f48b1cb26d6a37) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/nvidia/nvidia-nemotron-labs-dory2.0-4b-bf16/`](./models/nvidia/nvidia-nemotron-labs-dory2.0-4b-bf16/) |
| **`gemma-4-31B-it`** | [gemma-4-31B-it Collection](https://huggingface.co/collections/superbolt-labs/gemma-4-31b-it-6b2d564f8a4670da58a72683) | `EXL3` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/google/gemma-4-31b-it/`](./models/google/gemma-4-31b-it/) |
| **`gemma-4-26B-A4B-it`** | [gemma-4-26B-A4B-it Collection](https://huggingface.co/collections/superbolt-labs/gemma-4-26b-a4b-it-6b2ebaa67ab2b278c1abc60b) | `EXL3` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/google/gemma-4-26b-a4b-it/`](./models/google/gemma-4-26b-a4b-it/) |
| **`Inkling-2-Mini`** | [Inkling-2-Mini Collection](https://huggingface.co/collections/superbolt-labs/inkling-2-mini-6b2fcc2d2164d6df3f06cf88) | `EXL3` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/thinkingmachines/inkling-2-mini/`](./models/thinkingmachines/inkling-2-mini/) |
| **`Swift-Qwen4-35B-A3B`** | [Swift-Qwen4-35B-A3B Collection](https://huggingface.co/collections/superbolt-labs/swift-qwen4-35b-a3b-6b31be8fc9173d0a8b9b5928) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/other/swift-qwen4-35b-a3b/`](./models/other/swift-qwen4-35b-a3b/) |
| **`LFM3-1.7B`** | [LFM3-1.7B Collection](https://huggingface.co/collections/superbolt-labs/lfm3-17b-6b32c48ca44a25c7f9ff8119) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/other/lfm3-1.7b/`](./models/other/lfm3-1.7b/) |
| **`LFM3-VL-2B`** | [LFM3-VL-2B Collection](https://huggingface.co/collections/superbolt-labs/lfm3-vl-2b-6b32c7efd2dbbf86941de864) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/other/lfm3-vl-2b/`](./models/other/lfm3-vl-2b/) |
| **`LFM3-Omni-2B`** | [LFM3-Omni-2B Collection](https://huggingface.co/collections/superbolt-labs/lfm3-omni-2b-6b32c9133720958fd53d37ee) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/other/lfm3-omni-2b/`](./models/other/lfm3-omni-2b/) |
| **`Qwen3.5-0.8B`** | [Qwen3.5-0.8B Collection](https://huggingface.co/collections/superbolt-labs/qwen35-08b-6b3585a1e161c688934cc47f) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/qwen/qwen3.5-0.8b/`](./models/qwen/qwen3.5-0.8b/) |
| **`Qwen3.5-2B`** | [Qwen3.5-2B Collection](https://huggingface.co/collections/superbolt-labs/qwen35-2b-6b3586514c44b7d3cdfa2399) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/qwen/qwen3.5-2b/`](./models/qwen/qwen3.5-2b/) |
| **`gemma-4-E2B-it`** | [gemma-4-E2B-it Collection](https://huggingface.co/collections/superbolt-labs/gemma-4-e2b-it-6b3587717678261a3dde73cd) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/google/gemma-4-e2b-it/`](./models/google/gemma-4-e2b-it/) |
| **`Qwen3.5-4B`** | [Qwen3.5-4B Collection](https://huggingface.co/collections/superbolt-labs/qwen35-4b-6b35884eb06923894874a995) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/qwen/qwen3.5-4b/`](./models/qwen/qwen3.5-4b/) |
| **`NVIDIA-Nemotron-3.5-Bolt-E4B-BF16`** | [NVIDIA-Nemotron-3.5-Bolt-E4B Collection](https://huggingface.co/collections/superbolt-labs/nvidia-nemotron-35-bolt-e4b-6b358a2259d043023577230b) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/nvidia/nvidia-nemotron-3.5-bolt-e4b-bf16/`](./models/nvidia/nvidia-nemotron-3.5-bolt-e4b-bf16/) |
| **`gemma-4-E4B-it`** | [gemma-4-E4B-it Collection](https://huggingface.co/collections/superbolt-labs/gemma-4-e4b-it-6b358b87b270c6868237c41a) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/google/gemma-4-e4b-it/`](./models/google/gemma-4-e4b-it/) |
| **`Qwen3.5-9B`** | [Qwen3.5-9B Collection](https://huggingface.co/collections/superbolt-labs/qwen35-9b-6b358d4135060a9cdaf37af1) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/qwen/qwen3.5-9b/`](./models/qwen/qwen3.5-9b/) |
| **`Qwen3.6-27B`** | [Qwen3.6-27B Collection](https://huggingface.co/collections/superbolt-labs/qwen36-27b-6b359071265deeba03dc08cc) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/qwen/qwen3.6-27b/`](./models/qwen/qwen3.6-27b/) |
| **`Qwen3.5-27B`** | [Qwen3.5-27B Collection](https://huggingface.co/collections/superbolt-labs/qwen35-27b-6b3599964d811035bccb4b5e) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/qwen/qwen3.5-27b/`](./models/qwen/qwen3.5-27b/) |
| **`Qwen3.6-35B-A3B`** | [Qwen3.6-35B-A3B Collection](https://huggingface.co/collections/superbolt-labs/qwen36-35b-a3b-6b35a34fb270c686823b1358) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/qwen/qwen3.6-35b-a3b/`](./models/qwen/qwen3.6-35b-a3b/) |
| **`NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16`** | [NVIDIA-Nemotron-3.5-Lightning-30B-A3B Collection](https://huggingface.co/collections/superbolt-labs/nvidia-nemotron-35-lightning-30b-a3b-6b35b7aef7e719c78a4508b2) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/nvidia/nvidia-nemotron-3.5-lightning-30b-a3b-bf16/`](./models/nvidia/nvidia-nemotron-3.5-lightning-30b-a3b-bf16/) |
| **`Qwen3.5-35B-A3B`** | [Qwen3.5-35B-A3B Collection](https://huggingface.co/collections/superbolt-labs/qwen35-35b-a3b-6b35c552dfba3cd101577a15) | `GGUF` | RTX 5090 / RTX 3090 / Apple Silicon / GB10 | [`models/qwen/qwen3.5-35b-a3b/`](./models/qwen/qwen3.5-35b-a3b/) |

---

## Standing SuperBolt Engineering Standards

1. **Zero-Compromise Engram / PLE Policy:** All SuperBolt releases for models with Engram / Per-Layer Embedding (`ngram_embedding`) tables keep those tables **100% unquantized in native precision on SSD/NVMe or host RAM** (`0.0 GiB` GPU VRAM tax). Every recipe in this repository enforces `--embedding-table-storage disk` (or off-GPU CPU RAM) so long-context recall never collapses.
2. **Bit-Honest Receipts:** Every KLD, perplexity, Top-1 match, and throughput figure cited in these recipes comes directly from deterministic local hardware measurements — zero extrapolated numbers. See [`benchmarks/README.md`](./benchmarks/README.md) to reproduce our speed and KLD audits.
3. **Model X-Ray Protection:** High-sensitivity transformer blocks, routers, norms, and vision towers are protected at higher precision automatically during quantization.

---

## License

Recipes and launch scripts in this repository are licensed under the [Apache 2.0 License](./LICENSE). Individual model weights remain subject to their respective upstream model licenses on Hugging Face.
