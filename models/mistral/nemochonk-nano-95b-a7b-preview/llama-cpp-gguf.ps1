# SuperBolt Labs — Mistral 5 (NemoChonk-Nano-95B-A7B-Preview) Dynamic GGUF (Windows PowerShell)
# Usage: .\llama-cpp-gguf.ps1 -Tier SB-IQ4_XS -Companions native -Port 8080
param(
    [string]$Repo = "superbolt-labs/NemoChonk-Nano-95B-A7B-Preview-GGUF",
    [string]$Tier = "SB-IQ4_XS",
    [ValidateSet("native", "compact")][string]$Companions = "native",
    [string]$ModelDir = (Join-Path $HOME "models\NemoChonk-Nano-95B-A7B-Preview-GGUF"),
    [string]$BindHost = "0.0.0.0",
    [int]$Port = 8080,
    [int]$CtxSize = 131072,
    [string]$CacheType = "q8_0",
    [int]$Ngl = 999
)

$ErrorActionPreference = "Stop"

function Require-Command([string]$Name, [string]$Hint) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        Write-Error "'$Name' is not installed or not on PATH.`n  Install: $Hint"
        exit 1
    }
}

Require-Command "hf" 'pip install -U "huggingface_hub[cli,hf_xet]"'
Require-Command "llama-server" "winget install ggml.llamacpp (or https://github.com/ggml-org/llama.cpp/releases)"

if ($Companions -eq "compact") {
    $MmprojName = "mmproj-NemoChonk-Nano-95B-A7B-Preview-Q8_0.gguf"
    $MtpName = "mtp-NemoChonk-Nano-95B-A7B-Preview-Q4_K_M.gguf"
} else {
    $MmprojName = "mmproj-NemoChonk-Nano-95B-A7B-Preview-native-BF16.gguf"
    $MtpName = "mtp-NemoChonk-Nano-95B-A7B-Preview-native-BF16.gguf"
}
$GgufName = "NemoChonk-Nano-95B-A7B-Preview-$Tier.gguf"

New-Item -ItemType Directory -Force -Path $ModelDir | Out-Null
Write-Host "=== Downloading $GgufName + $Companions companions from $Repo ===" -ForegroundColor Cyan
& hf download $Repo --include $GgufName $MmprojName $MtpName --local-dir $ModelDir
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$ArgsList = @(
    "-m", (Join-Path $ModelDir $GgufName),
    "--mmproj", (Join-Path $ModelDir $MmprojName),
    "-md", (Join-Path $ModelDir $MtpName),
    "--spec-type", "draft-mtp",
    "--spec-draft-n-max", "1",
    "-ngl", "$Ngl",
    "-c", "$CtxSize",
    "-b", "2048",
    "-ub", "1024",
    "-fa", "on",
    "-ctk", $CacheType,
    "-ctv", $CacheType,
    "--jinja",
    "--host", $BindHost,
    "--port", "$Port"
)

Write-Host "=== Launching llama-server on http://${BindHost}:${Port} ===" -ForegroundColor Green
& llama-server @ArgsList
