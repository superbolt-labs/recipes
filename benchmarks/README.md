# SuperBolt Labs · Reproducible Quality &amp; Speed Benchmarking

Every quality and throughput figure published on [`huggingface.co/superbolt-labs`](https://huggingface.co/superbolt-labs) follows two strict measurement standards:

## 1. Dual-Panel KLD Quality Gate (vs. Native BF16 Teacher)
* **5-Domain Balanced Evaluation Panel:** Disjoint multi-domain calibration/eval split across General Text, Code, Math/Reasoning, Structured/Agentic, and Instruction/Chat (`20K–180K` evaluated tokens depending on model class).
* **WikiText-2 Test Panel:** Standard `wikitext-2-raw-v1` test split (`20,480+` tokens) for direct comparability with ExLlamaV3 / llama.cpp community baselines.
* **Metrics Logged:**
  * Exact full-vocabulary **Mean KL Divergence (`KLD`)** and **Median KLD** (`FP32`/`FP64` log-softmax accumulation)
  * **Top-1 Token Agreement (%)** vs. BF16 Teacher
  * **Perplexity (`PPL`)** and `ΔPPL` vs. BF16 Teacher
  * **True Serialized BPW** (counting all packed weights, group scales, super-blocks, and metadata — zero hidden scale overhead).

## 2. Live Hardware Speed &amp; Concurrency Sweeps
* **Prefill:** Measured across realistic prompt lengths (`1K`, `4K`, `8K`, `32K`, `64K`, `128K`) reporting both TTFT (`ms`/`s`) and sustained prefill throughput (`tok/s`).
* **Decode Concurrency Sweep:** Measured across `C = 1, 2, 4, 8, 16` (and up to `C = 47 / 64` on 32 GiB RTX 5090 with `NVFP4-4o6K` KV), reporting both **per-user active ITL (`tok/s/user`, `ms/tok`)** and **aggregate wall-to-wall throughput (`tok/s`)**.
* **Zero Extrapolation:** Model cards only publish speed numbers measured directly on the matching format and hardware profile.
