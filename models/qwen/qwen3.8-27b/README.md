# Qwen3.8-27B · Serving &amp; Format Selection Recipes

* **Hugging Face Collection:** [SuperBolt Labs `Qwen3.8-27B` Collection](https://huggingface.co/collections/superbolt-labs/qwen38-27b-6b23acbd00fbf0c875b62ad4)

| Format | Hugging Face Repo | Best Hardware | Mean KLD (nats) | Linux / macOS | Windows PowerShell |
| :--- | :--- | :--- | :---: | :--- | :--- |
| **GGUF (Dynamic X-Ray)** | [`superbolt-labs/Qwen3.8-27B-GGUF`](https://huggingface.co/superbolt-labs/Qwen3.8-27B-GGUF) | **RTX 5090 (`32 GiB`)**, **RTX 3090 (`24 GiB`)**, **Apple Silicon (Metal)**, **GB10** | **`0.0050`** (`SB-Q8_0`) · **`0.0233`** (`SB-Q4_K_XL`) · **`0.0498`** (`SB-Q3_K_XL`) | [`llama-cpp-gguf.sh`](./llama-cpp-gguf.sh) | [`llama-cpp-gguf.ps1`](./llama-cpp-gguf.ps1) |
| **EXL3-SC (`2.50–4.00 bpw`)** | [`superbolt-labs/Qwen3.8-27B-EXL3`](https://huggingface.co/superbolt-labs/Qwen3.8-27B-EXL3) | **RTX 5090 (`32 GiB`)**, **RTX 3090 (`24 GiB`)**, `12–16 GiB` GPUs | **`0.0060`** (`4.00bpw`) · **`0.0108`** (`3.50bpw`) · **`0.0212`** (`3.00bpw`) | [`exllamav3-tabbyapi.sh`](./exllamav3-tabbyapi.sh) | [`exllamav3-tabbyapi.ps1`](./exllamav3-tabbyapi.ps1) |

---

## Verified Mean KLD Matrix (vs. Native BF16)

| Format | Quant / Branch | Weight Size / VRAM | Mean KLD (nats) |
| :--- | :--- | :---: | :---: |
| **GGUF** | `SB-Q8_0` | `28.16 GiB` | **`0.00496`** |
| **GGUF** | `SB-Q6_K_XL` | `24.87 GiB` | **`0.00657`** |
| **GGUF** | `SB-Q5_K_XL` | `20.83 GiB` | **`0.01257`** |
| **GGUF** | `SB-Q4_K_XL` | `18.95 GiB` | **`0.02326`** |
| **GGUF** | `SB-IQ4_XS` | `17.73 GiB` | **`0.03339`** |
| **GGUF** | `SB-Q3_K_XL` | `16.11 GiB` | **`0.04982`** |
| **EXL3-SC** | `main` (`4.00bpw`) | `12.27 GiB` VRAM | **`0.00596`** |
| **EXL3-SC** | `3.50bpw` | `10.86 GiB` VRAM | **`0.01079`** |
| **EXL3-SC** | `3.00bpw` | `9.44 GiB` VRAM | **`0.02118`** |
| **EXL3-SC** | `2.50bpw` | `8.02 GiB` VRAM | **`0.04561`** |

---

## Quick Launch

### Linux &amp; macOS (Apple Silicon)
```bash
# 1. llama.cpp GGUF + BF16 vision mmproj
TIER="SB-Q4_K_XL" ./llama-cpp-gguf.sh

# 2. ExLlamaV3 / TabbyAPI (main = 4.00bpw_sc | 3.50bpw | 3.00bpw | 2.50bpw)
REVISION="main" ./exllamav3-tabbyapi.sh
```

### Windows (PowerShell)
```powershell
.\llama-cpp-gguf.ps1 -Tier SB-Q4_K_XL -Port 8080
.\exllamav3-tabbyapi.ps1 -Revision main
```

---

## Community vLLM &amp; SGLang EXL3 Runbooks

### vLLM (`yeasah/vllm-exl3-plugin` · NVIDIA sm_80+)
```bash
vllm serve superbolt-labs/Qwen3.8-27B-EXL3 --revision main --kv-cache-dtype fp8
```

### SGLang (`sybil-solutions/trellis-serve` · `sglang-exl3`)
```bash
python3 -m sglang.launch_server --model-path ./Qwen3.8-27B-EXL3-main --quantization exl3 --kv-cache-dtype fp8_e4m3 --port 8000
```
