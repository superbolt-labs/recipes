# Qwen4-35B-A3B · Serving &amp; Format Selection Recipes

* **Hugging Face Collection:** [SuperBolt Labs `Qwen4-35B-A3B` Collection](https://huggingface.co/collections/superbolt-labs/qwen4-35b-a3b-6b227bb4564af6bdbb6ea5bd)

| Format | Hugging Face Repo | Best Hardware | Verified Highlight | Linux / macOS | Windows PowerShell |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **GGUF** | [`superbolt-labs/Qwen4-35B-A3B-GGUF`](https://huggingface.co/superbolt-labs/Qwen4-35B-A3B-GGUF) | `16–32 GiB` GPUs, **Apple Silicon (Metal)**, CPU | `SB-Q4_K_XL` (`0.0185` KLD) · BF16 Vision `mmproj` | [`llama-cpp-gguf.sh`](./llama-cpp-gguf.sh) | [`llama-cpp-gguf.ps1`](./llama-cpp-gguf.ps1) |
| **NVFP4** | [`superbolt-labs/Qwen4-35B-A3B-NVFP4`](https://huggingface.co/superbolt-labs/Qwen4-35B-A3B-NVFP4) | **RTX 5090 (32 GiB Blackwell)** | **`340–360 tok/s`** C=1 (`DFlash2 k=7`), **`3,842 tok/s`** C=64, `1.16M` NVFP4-4o6K KV | [`flare-nvfp4-5090.sh`](./flare-nvfp4-5090.sh) | [`flare-nvfp4-5090.ps1`](./flare-nvfp4-5090.ps1) |
| **MXFP8** | [`superbolt-labs/Qwen4-35B-A3B-MXFP8`](https://huggingface.co/superbolt-labs/Qwen4-35B-A3B-MXFP8) | `48–128 GiB` (`GB10`, `H100`, `2× 48 GiB`) | Near-lossless `0.0020` KLD · `1M` context w/ full `BF16` NVMe Engram | [`flare-mxfp8-gb10.sh`](./flare-mxfp8-gb10.sh) | WSL2 |
| **EXL3 / EXL3-SC** | [`superbolt-labs/Qwen4-35B-A3B-EXL3`](https://huggingface.co/superbolt-labs/Qwen4-35B-A3B-EXL3) | `12–32 GiB` CUDA GPUs (`ExLlamaV3` / `TabbyAPI`) | 11 tiers (`2.00–6.00 bpw`); `4.17 bpw SC+MAE` (`0.00340` med KLD), `6.00 bpw` (`0.01845` KLD) | [`exllamav3-tabbyapi.sh`](./exllamav3-tabbyapi.sh) | [`exllamav3-tabbyapi.ps1`](./exllamav3-tabbyapi.ps1) |

---

## Verified Blackwell Throughput Summary (RTX 5090 32 GiB · `Hyperflare` + `DFlash2 k=7`)

| KV Cache Format | 32 GiB Live KV Capacity | Prefill (`8K` / `32K`) | Decode `C=1` (`8K` / `32K`) | Peak Batch Throughput |
| :--- | :---: | :---: | :---: | :---: |
| **BF16 KV** | `354K` tokens (`1.00×`) | `26,506` / `27,055 tok/s` | `328.7` / **`360.0 tok/s`** | `2,050.3 tok/s` (`C=16`) |
| **FP8 E4M3 KV** | `688K` tokens (`1.94×`) | `27,390` / **`28,169 tok/s`** | `337.2` / `316.8 tok/s` | `2,075.9 tok/s` (`C=16`) |
| **NVFP4-4o6K KV (Default)** | **`1,163K` tokens (`3.28×`)** | `26,612` / `27,345 tok/s` | **`340.1`** / `317.6 tok/s` | **`3,295.8 tok/s`** (`C=47+DF2`) · **`3,841.7 tok/s`** (`C=64` no-MTP) |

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
