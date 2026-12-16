# Qwen4-35B-A3B · Serving &amp; Format Selection Recipes

* **Hugging Face Collection:** [SuperBolt Labs `Qwen4-35B-A3B` Collection](https://huggingface.co/collections/superbolt-labs/qwen4-35b-a3b-6b227bb4564af6bdbb6ea5bd)

| Format | Hugging Face Repo | Best Hardware | Mean KLD (nats) | Linux / macOS | Windows PowerShell |
| :--- | :--- | :--- | :---: | :--- | :--- |
| **GGUF** | [`superbolt-labs/Qwen4-35B-A3B-GGUF`](https://huggingface.co/superbolt-labs/Qwen4-35B-A3B-GGUF) | `16–32 GiB` GPUs, **Apple Silicon (Metal)**, CPU | **`0.0185`** (`SB-Q4_K_XL`) · **`0.0425`** (`SB-IQ3_S`) | [`llama-cpp-gguf.sh`](./llama-cpp-gguf.sh) | [`llama-cpp-gguf.ps1`](./llama-cpp-gguf.ps1) |
| **NVFP4** | [`superbolt-labs/Qwen4-35B-A3B-NVFP4`](https://huggingface.co/superbolt-labs/Qwen4-35B-A3B-NVFP4) | **RTX 5090 (32 GiB Blackwell)** | **`0.0427`** (`quality_w4a16`) · `0.0454` (`balanced_w4a8`) | [`flare-nvfp4-5090.sh`](./flare-nvfp4-5090.sh) | [`flare-nvfp4-5090.ps1`](./flare-nvfp4-5090.ps1) |
| **MXFP8** | [`superbolt-labs/Qwen4-35B-A3B-MXFP8`](https://huggingface.co/superbolt-labs/Qwen4-35B-A3B-MXFP8) | `48–128 GiB` (**GB10**, `H100`, `2× 48 GiB`) | **`0.0113`** *(11-dom FP64 med)* | [`flare-mxfp8-gb10.sh`](./flare-mxfp8-gb10.sh) | WSL2 |
| **EXL3 / EXL3-SC** | [`superbolt-labs/Qwen4-35B-A3B-EXL3`](https://huggingface.co/superbolt-labs/Qwen4-35B-A3B-EXL3) | **RTX 5090** (`32 GiB`) / **RTX 3090** (`24 GiB`) | **`0.0185`** (`6.0b`) · **`0.0411`** (`4.17b SC+MAE`) | [`exllamav3-tabbyapi.sh`](./exllamav3-tabbyapi.sh) | [`exllamav3-tabbyapi.ps1`](./exllamav3-tabbyapi.ps1) |

---

## Verified Hardware Speed &amp; Mean KLD Benchmarks (RTX 5090 · RTX 3090 · GB10)

| Hardware | Format &amp; Quant | Mean KLD (nats) | Runtime &amp; KV Config | Prefill (`8K` / `32K`) | Decode `C=1` (`8K` / `32K`) | Peak Batch Throughput |
| :--- | :--- | :---: | :--- | :---: | :---: | :---: |
| **RTX 5090 (32 GiB)** | `NVFP4` (`quality_w4a16` · `22.7 GiB`) | **`0.0427`** *(5-dom)* | `Flare` · `DFlash2 (k=7)` · **BF16 KV** (`354K` tok) | `26,506` / `27,055 tok/s` | `328.7` / **`360.0 tok/s`** | `2,050.3 tok/s` (`C=16`) |
| **RTX 5090 (32 GiB)** | `NVFP4` (`quality_w4a16` · `22.7 GiB`) | **`0.0427`** *(5-dom)* | `Flare` · `DFlash2 (k=7)` · **FP8 KV** (`688K` tok) | `27,390` / **`28,169 tok/s`** | `337.2` / `316.8 tok/s` | `2,075.9 tok/s` (`C=16`) |
| **RTX 5090 (32 GiB)** | `NVFP4` (`quality_w4a16` · `22.7 GiB`) | **`0.0427`** *(5-dom)* | `Flare` · `DFlash2 (k=7)` · **NVFP4-4o6K KV** (`1.16M` tok) | `26,612` / `27,345 tok/s` | **`340.1`** / `317.6 tok/s` | **`3,295.8 tok/s`** (`C=47+DF2`) · **`3,841.7 tok/s`** (`C=64` no-MTP) |
| **RTX 5090 (32 GiB)** | `GGUF` (`SB-Q4_K_XL` / `SB-IQ3_S`) | **`0.0185`** / **`0.0425`** | `llama.cpp` (CUDA, `Q8_0` KV) | *Pending* | *Pending* | *Pending* |
| **RTX 5090 (32 GiB)** | `EXL3` (`4.17–6.00 bpw`) | **`0.0411`** / **`0.0185`** | `ExLlamaV3` / `TabbyAPI` (`Q4` KV) | *Pending* | *Pending* | *Pending* |
| **RTX 3090 (24 GiB)** | `A-KF KF4-DenseINT8` *(3090 ref)* | — | `QEngine` · `DFlash2 + MTP-3` · `FP16` KV | `3,612`* (`4K`) / `2,969 tok/s` | `85.1`* (`4K`) / `74.8 tok/s` | `186.0 tok/s` (`C=4`) |
| **RTX 3090 (24 GiB)** | `EXL3` (`3.50–4.17 bpw`) / `GGUF` (`SB-IQ3_S`) | **`0.0685`** / **`0.0411`** / **`0.0425`** | `ExLlamaV3` / `llama.cpp` | *Pending* | *Pending* | *Pending* |
| **1× / Dual GB10 (128 GiB)** | `MXFP8` (`W8A16` + Full `BF16` NVMe Engram) | **`0.0113`** *(11-dom med)* | `Flare` · `1M` ctx (`FP8` / `NVFP4-4o6K` KV) | *Pending* | *Pending* | *Pending* |

*\*RTX 3090 QEngine short-context probe measured at `4K` context (`1,302 ms` TTFT).*

---

## Quick Launch Examples

### Linux &amp; macOS (Apple Silicon)
```bash
# 1. llama.cpp GGUF (works on Linux CUDA/Vulkan AND macOS Apple Silicon Metal!)
TIER="SB-Q4_K_XL" ./llama-cpp-gguf.sh

# 2. RTX 5090 32 GiB Flare (NVFP4 MoE + MXFP8 Dense + DFlash2 k=7 + 1.16M NVFP4-4o6K KV)
PROFILE="c16_dflash2" ./flare-nvfp4-5090.sh   # or PROFILE="c47_dflash2" | "c64_nomtp"

# 3. 128 GiB GB10 / H100 Flare (SuperBolt-MXFP8 + Full BF16 NVMe Engram + 1M context)
./flare-mxfp8-gb10.sh

# 4. ExLlamaV3 / TabbyAPI (4.17bpw_sc_opt_mae default branch, or REVISION=4.00bpw / 6.00bpw)
REVISION="main" ./exllamav3-tabbyapi.sh
```

### Windows (PowerShell)
```powershell
# 1. llama.cpp GGUF (auto-downloads SB-Q4_K_XL + BF16 vision mmproj and starts llama-server)
.\llama-cpp-gguf.ps1 -Tier SB-Q4_K_XL -Port 8080

# 2. RTX 5090 32 GiB Flare (c16_dflash2 | c47_dflash2 | c64_nomtp)
.\flare-nvfp4-5090.ps1 -Profile c16_dflash2

# 3. ExLlamaV3 / TabbyAPI (downloads weights & writes tabbyapi-config.yml)
.\exllamav3-tabbyapi.ps1 -Revision main
```
