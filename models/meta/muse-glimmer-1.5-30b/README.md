# Muse Glimmer 1.5 30B · Serving Recipes

* **Hugging Face Collection:** [SuperBolt Labs `Muse Glimmer 1.5 30B` Collection](https://huggingface.co/collections/superbolt-labs/muse-glimmer-15-30b-6b26c85c95e8b631cc36c6eb)

| Format | Hugging Face Repo | Best Hardware | Mean KLD (nats) | Linux / macOS | Windows PowerShell |
| :--- | :--- | :--- | :---: | :--- | :--- |
| **GGUF (Dynamic + DFlash-2)** | [`superbolt-labs/Muse-Glimmer-1.5-30B-GGUF`](https://huggingface.co/superbolt-labs/Muse-Glimmer-1.5-30B-GGUF) | **RTX 5090 (`32 GiB`)**, **RTX 3090 (`24 GiB`)**, **GB10 (`128 GiB`)**, Apple Silicon | **`0.0023`** (`SB-Q5_K_XL`) · **`0.0079`** (`SB-Q4_K_XL`) · **`0.0357`** (`SB-Q3_K_XL`) | [`llama-cpp-gguf.sh`](./llama-cpp-gguf.sh) | [`llama-cpp-gguf.ps1`](./llama-cpp-gguf.ps1) |

---

## Verified Hardware Speed &amp; Mean KLD Benchmarks (RTX 5090 · GB10)

Measured with `llama.cpp` (`Q8_0` KV cache, `DFlash-2` NVFP4 drafter `dflash-Muse-Glimmer-1.5-30B-NVFP4.gguf` + `INT4` vision `mmproj-Muse-Glimmer-1.5-30B-INT4.gguf` enabled).

| Hardware | Quant Tier | Mean KLD (nats) | Prefill (`tok/s`) | Decode `C=1` (`tok/s`) |
| :--- | :--- | :---: | :---: | :---: |
| **1× GB10 (`128 GiB`)** | **`SB-Q8_0`** | **`0.00056`** | `341.7` | `63.3` |
| **1× GB10 (`128 GiB`)** | **`SB-Q6_K_XL`** | **`0.00114`** | `276.3` | `65.0` |
| **RTX 5090 (`32 GiB`)** | **`SB-Q5_K_XL`** | **`0.00234`** | `2,212.1` | `394.6` |
| **RTX 5090 (`32 GiB`)** | **`SB-Q4_K_XL`** | **`0.00791`** | **`2,614.8`** | **`451.2`** |
| **RTX 5090 (`32 GiB`)** | **`SB-IQ4_XS`** | **`0.01000`** | `2,449.7` | `399.6` |
| **RTX 5090 (`32 GiB`)** | **`SB-Q3_K_XL`** | **`0.03566`** | `2,295.0` | `432.7` |
| **RTX 5090 (`32 GiB`)** | **`SB-IQ3_XXS`** | **`0.04480`** | `2,560.6` | `420.2` |
| **RTX 5090 (`32 GiB`)** | **`SB-Q2_K_XL`** | **`0.08820`** | `2,337.6` | **`462.7`** |

---

## Quick Launch

### Linux &amp; macOS (Apple Silicon)
```bash
TIER="SB-Q4_K_XL" ./llama-cpp-gguf.sh
```

### Windows (PowerShell)
```powershell
.\llama-cpp-gguf.ps1 -Tier SB-Q4_K_XL -Port 8080
```
- **Flare:** [`superbolt-labs/Muse-Glimmer-1.5-30B-NVFP4-Flare`](https://huggingface.co/superbolt-labs/Muse-Glimmer-1.5-30B-NVFP4-Flare)
- **EXL3:** [`superbolt-labs/Muse-Glimmer-1.5-30B-EXL3`](https://huggingface.co/superbolt-labs/Muse-Glimmer-1.5-30B-EXL3)
