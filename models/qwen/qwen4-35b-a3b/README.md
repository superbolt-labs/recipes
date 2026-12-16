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

| Hardware | Format &amp; Quant | Mean KLD (nats) | Runtime &amp; KV Format | Available KV Cache | Prefill (`8K` / `32K`) | Decode `C=1` (`8K` / `32K`) | Peak Batch Throughput |
| :--- | :--- | :---: | :--- | :---: | :---: | :---: | :---: |
| **RTX 5090 (32 GiB)** | `NVFP4` (`quality_w4a16` · `22.7 GiB`) | **`0.0427`** *(5-dom)* | `Flare` · `DFlash2 (k=7)` · **BF16 KV** | **`354,304` tok** (`8.08 GiB` pool) | `26,506` / `27,055 tok/s` | `328.7` / **`360.0 tok/s`** | `2,050.3 tok/s` (`C=16`) |
| **RTX 5090 (32 GiB)** | `NVFP4` (`quality_w4a16` · `22.7 GiB`) | **`0.0427`** *(5-dom)* | `Flare` · `DFlash2 (k=7)` · **FP8 KV** | **`688,128` tok** (`8.08 GiB` pool) | `27,390` / **`28,169 tok/s`** | `337.2` / `316.8 tok/s` | `2,075.9 tok/s` (`C=16`) |
| **RTX 5090 (32 GiB)** | `NVFP4` (`quality_w4a16` · `22.7 GiB`) | **`0.0427`** *(5-dom)* | `Flare` · `DFlash2 (k=7)` · **NVFP4-4o6K KV** | **`1,163,264` tok** (`3.28×` vs BF16) | `26,612` / `27,345 tok/s` | **`340.1`** / `317.6 tok/s` | **`3,295.8`** (`C=47+DF2`) · **`3,841.7 tok/s`** (`C=64` no-MTP) |
| **RTX 5090 (32 GiB)** | `GGUF` (`SB-Q4_K_XL` / `SB-IQ3_S`) | **`0.0185`** / **`0.0425`** | `llama.cpp` (CUDA, `Q8_0` KV) | *Pending* | *Pending* | *Pending* | *Pending* |
| **RTX 5090 (32 GiB)** | `EXL3` (`4.17–6.00 bpw`) | **`0.0411`** / **`0.0185`** | `ExLlamaV3` / `TabbyAPI` (`Q4` KV) | *Pending* | *Pending* | *Pending* | *Pending* |
| **RTX 3090 (24 GiB)** | `EXL3` (`3.50–4.17 bpw`) / `GGUF` (`SB-IQ3_S`) | **`0.0685`** / **`0.0411`** / **`0.0425`** | `ExLlamaV3` / `llama.cpp` | *Pending* | *Pending* | *Pending* | *Pending* |
| **1× / Dual GB10 (128 GiB)** | `MXFP8` (`W8A16` + Full `BF16` NVMe Engram) | **`0.0113`** *(11-dom med)* | `Flare` · `FP8` / `NVFP4-4o6K` KV | **`1,000,000` tok** *(verified `1M` window)* | *Pending* | *Pending* | *Pending* |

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

---

## Community vLLM &amp; SGLang EXL3 Runbooks

Neither mainline `vLLM` nor mainline `SGLang` ships native EXL3 loaders yet, but two active community plugins add EXL3 support:

### vLLM (`yeasah/vllm-exl3-plugin` · NVIDIA sm_80+)
```bash
git clone --recurse-submodules https://github.com/yeasah/vllm-exl3-plugin
cd vllm-exl3-plugin && ./install.sh

# Auto-detects quantization_config.quant_method == "exl3" (no --quantization flag required)
vllm serve superbolt-labs/Qwen4-35B-A3B-EXL3 \
  --revision 4.00bpw \
  --kv-cache-dtype fp8
```

### SGLang (`sybil-solutions/trellis-serve` · `sglang-exl3`)
```bash
git clone https://github.com/sybil-solutions/trellis-serve
cd trellis-serve
docker build -f cuda/docker/Dockerfile.dev -t sglang-exl3:dev .

python3 -m sglang.launch_server \
  --model-path ./Qwen4-35B-A3B-EXL3-4.00bpw \
  --quantization exl3 \
  --kv-cache-dtype fp8_e4m3 \
  --enable-multimodal \
  --port 8000
```

> **PLE N-Gram Offload Note:** `Qwen4-35B-A3B` includes a **`~21 GiB` `ng8` PLE n-gram table** streamed off-GPU (`0.0 GiB` VRAM) in native **ExLlamaV3 / TabbyAPI**. Check your plugin's release notes for `Qwen4` PLE-offload support; for zero-friction PLE streaming today, use `exllamav3-tabbyapi.sh` / `.ps1`.
