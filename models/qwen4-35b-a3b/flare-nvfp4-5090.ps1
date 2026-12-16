# SuperBolt Labs — Qwen4-35B-A3B NVFP4 on RTX 5090 (Windows PowerShell + Flare)
# Usage: .\flare-nvfp4-5090.ps1 -Profile c16_dflash2
param(
    [string]$Model = "superbolt-labs/Qwen4-35B-A3B-NVFP4",
    [string]$Revision = "main",          # main (quality_w4a16) | balanced_w4a8 | speed_w4a4 | autoquant_mixed
    [ValidateSet("c16_dflash2", "c47_dflash2", "c64_nomtp")]
    [string]$Profile = "c16_dflash2",
    [int]$GpuIndex = 0,
    [string]$BindHost = "0.0.0.0",
    [int]$Port = 8041,
    [string]$EmbeddingCache = "2G",
    [string]$PrefixCache = "4G"
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command "flare" -ErrorAction SilentlyContinue)) {
    Write-Error "'flare' CLI (>= 0.7.5) is not installed or not on PATH.`n  Install: https://github.com/NVIDIA/hyperflare-inference/releases"
    exit 1
}

switch ($Profile) {
    "c16_dflash2" { $MaxConc = 16; $MtpTokens = 7 }
    "c47_dflash2" { $MaxConc = 47; $MtpTokens = 7 }
    "c64_nomtp"   { $MaxConc = 64; $MtpTokens = 0 }
}

Write-Host "=== Launching Qwen4-35B-A3B-NVFP4 ($Profile, C=$MaxConc, mtp=$MtpTokens) on GPU $GpuIndex ===" -ForegroundColor Green
& flare run $Model `
    --revision $Revision `
    --gpus "$GpuIndex" `
    --host $BindHost `
    --port "$Port" `
    --max-concurrency "$MaxConc" `
    --mtp-draft-tokens "$MtpTokens" `
    --kv-cache-limit memory `
    --embedding-table-storage disk `
    --embedding-table-cache-size $EmbeddingCache `
    --prefix-cache-memory $PrefixCache `
    --no-advertise
