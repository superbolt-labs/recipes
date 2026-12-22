# SuperBolt Labs — Qwen3.8-27B Dynamic GGUF + BF16 Vision (Windows PowerShell)
param(
    [string]$Repo = "superbolt-labs/Qwen3.8-27B-GGUF",
    [string]$Tier = "SB-Q4_K_XL",
    [string]$ModelDir = (Join-Path $HOME "models\Qwen3.8-27B-GGUF"),
    [string]$BindHost = "0.0.0.0",
    [int]$Port = 8080,
    [int]$CtxSize = 65536,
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

$GgufName = "Qwen3.8-27B-$Tier.gguf"
$MmprojName = "Qwen3.8-27B-mmproj-BF16.gguf"

New-Item -ItemType Directory -Force -Path $ModelDir | Out-Null
Write-Host "=== Downloading $GgufName + BF16 vision mmproj from $Repo ===" -ForegroundColor Cyan
& hf download $Repo --include $GgufName $MmprojName --local-dir $ModelDir
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$ArgsList = @(
    "-m", (Join-Path $ModelDir $GgufName),
    "--mmproj", (Join-Path $ModelDir $MmprojName),
    "-ngl", "$Ngl",
    "-c", "$CtxSize",
    "-fa", "on",
    "-ctk", $CacheType,
    "-ctv", $CacheType,
    "--jinja",
    "--host", $BindHost,
    "--port", "$Port"
)

Write-Host "=== Launching llama-server on http://${BindHost}:${Port} ===" -ForegroundColor Green
& llama-server @ArgsList
