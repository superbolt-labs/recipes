# Mistral 5 · NemoChonk-Nano-95B-A7B-Preview Serving Recipes

* **Hugging Face Collection:** [SuperBolt Labs `Mistral 5` Collection](https://huggingface.co/collections/superbolt-labs/mistral-5-6b2a7b9d11b331504cb464a1)

| Format | Hugging Face Repo | Best Hardware | Mean KLD (nats) | Linux / macOS | Windows PowerShell |
| :--- | :--- | :--- | :---: | :--- | :--- |
| **GGUF (Dynamic X-Ray v2)** | [`superbolt-labs/NemoChonk-Nano-95B-A7B-Preview-GGUF`](https://huggingface.co/superbolt-labs/NemoChonk-Nano-95B-A7B-Preview-GGUF) | **1× GB10 (`128 GiB`)**, `48–64 GiB` GPUs, **Apple Silicon (Metal)** | **`0.0257`** (`SB-IQ4_XS`) · **`0.0370`** (`SB-Q3_K_XL`) · **`0.0614`** (`SB-IQ3_XXS`) | [`llama-cpp-gguf.sh`](./llama-cpp-gguf.sh) | [`llama-cpp-gguf.ps1`](./llama-cpp-gguf.ps1) |

---

## Verified Hardware Speed &amp; Mean KLD Benchmarks (DGX Spark / GX10)

Measured on **1× NVIDIA DGX Spark / GX10 (`128 GiB`, SM121)** with `llama.cpp` `7a4bee9` (`sm_121a`, `-b 2048 -ub 1024`, `Q8_0` KV cache, native BF16 vision + MTP drafter enabled, 2 runs each at `4,096` and `32,768` prompt tokens with `128` generated tokens).

| Quant Tier | Text GiB | Mean KLD (nats) | Available KV Cache (`128 GiB` GB10) | Prefill (`4K` / `32K`) | Decode `C=1` (`4K` / `32K`) | 7-Domain MTP Accept |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **`native-MXFP4-BF16`** *(ref)* | `54.04` | `0.00000` | **`1,048,576` tok** (`1M` max ctx) | **`564.0`** / **`547.9 tok/s`** | `21.1` / `19.6 tok/s` | `77.0%` |
| **`SB-IQ4_XS`** | `50.14` | **`0.02569`** | **`1,048,576` tok** (`1M` max ctx) | `533.4` / `514.6 tok/s` | `29.6` / `24.6 tok/s` | `77.1%` |
| **`SB-Q3_K_XL`** | `47.55` | **`0.03695`** | **`1,048,576` tok** (`1M` max ctx) | `534.0` / `519.3 tok/s` | `31.4` / **`27.0 tok/s`** | `76.9%` |
| **`SB-IQ3_XXS`** | `40.03` | **`0.06143`** | **`1,048,576` tok** (`1M` max ctx) | `534.5` / `516.3 tok/s` | `31.7` / `25.8 tok/s` | `76.8%` |
| **`SB-Q2_K_XL`** | `37.13` | **`0.10672`** | **`1,048,576` tok** (`1M` max ctx) | `539.0` / `519.6 tok/s` | **`32.7`** / `26.5 tok/s` | **`78.9%`** |

### Companion Pairs
- **Native BF16 (`COMPANIONS=native`, recommended on `64–128 GiB`):** `mmproj-NemoChonk-Nano-95B-A7B-Preview-native-BF16.gguf` + `mtp-NemoChonk-Nano-95B-A7B-Preview-native-BF16.gguf`
- **Compact (`COMPANIONS=compact`, recommended on `48 GiB`):** `mmproj-NemoChonk-Nano-95B-A7B-Preview-Q8_0.gguf` + `mtp-NemoChonk-Nano-95B-A7B-Preview-Q4_K_M.gguf`

---

## Quick Launch

### Linux &amp; macOS (Apple Silicon)
```bash
# Default: SB-IQ4_XS + native BF16 vision & MTP companions
TIER="SB-IQ4_XS" COMPANIONS="native" ./llama-cpp-gguf.sh

# Tighter 48 GiB VRAM footprint: SB-IQ3_XXS + compact Q8_0/Q4_K_M companions
TIER="SB-IQ3_XXS" COMPANIONS="compact" ./llama-cpp-gguf.sh
```

### Windows (PowerShell)
```powershell
.\llama-cpp-gguf.ps1 -Tier SB-IQ4_XS -Companions native -Port 8080
```
