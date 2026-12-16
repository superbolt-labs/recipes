# SuperBolt Labs — Qwen4-35B-A3B Surgical GGUF (Windows PowerShell)
# Usage: .\llama-cpp-gguf.ps1 -Tier SB-Q4_K_XL -Port 8080
param(
    [string]$Repo = "superbolt-labs/Qwen4-35B-A3B-GGUF",
    [string]$Tier = "SB-Q4_K_XL",        # SB-Q4_K_XL | SB-Q5_K_XL | SB-Q6_K_XL | SB-Q3_K_XL | SB-IQ3_S | SB-IQ2_XXS
    [string]$ModelDir = (Join-Path $HOME "models\Qwen4-35B-A3B-GGUF"),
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
Require-Command "llama-server" "winget install ggml.llamacpp  (or download Windows CUDA/Vulkan release from https://github.com/ggml-org/llama.cpp/releases)"

New-Item -ItemType Directory -Force -Path $ModelDir | Out-Null

Write-Host "=== Downloading $Tier + BF16 vision mmproj from $Repo ===" -ForegroundColor Cyan
& hf download $Repo --include "$Tier/*.gguf" "mmproj-BF16.gguf" --local-dir $ModelDir
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$TierDir = Join-Path $ModelDir $Tier
$GgufFile = Get-ChildItem -Path $TierDir -Filter "*.gguf" | Sort-Object Name | Select-Object -First 1
if (-not $GgufFile) {
    Write-Error "No .gguf file found under $TierDir"
    exit 1
}

$ArgsList = @(
    "-m", $GgufFile.FullName,
    "-ngl", "$Ngl",
    "-c", "$CtxSize",
    "-fa", "on",
    "-ctk", $CacheType,
    "-ctv", $CacheType,
    "--host", $BindHost,
    "--port", "$Port"
)

$MmprojFile = Join-Path $ModelDir "mmproj-BF16.gguf"
if (Test-Path $MmprojFile) {
    $ArgsList += @("--mmproj", $MmprojFile)
}

Write-Host "=== Launching llama-server on http://${BindHost}:${Port} ($($GgufFile.Name)) ===" -ForegroundColor Green
& llama-server @ArgsList
