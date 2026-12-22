# SuperBolt Labs — Muse Glimmer 1.5 30B Dynamic GGUF + DFlash-2 + Vision (Windows PowerShell)
param(
    [string]$Repo = "superbolt-labs/Muse-Glimmer-1.5-30B-GGUF",
    [string]$Tier = "SB-Q4_K_XL",
    [string]$ModelDir = (Join-Path $HOME "models\Muse-Glimmer-1.5-30B-GGUF"),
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

$GgufName = "Muse-Glimmer-1.5-30B-$Tier.gguf"
$MmprojName = "mmproj-Muse-Glimmer-1.5-30B-INT4.gguf"
$DflashName = "dflash-Muse-Glimmer-1.5-30B-NVFP4.gguf"

New-Item -ItemType Directory -Force -Path $ModelDir | Out-Null
Write-Host "=== Downloading $GgufName + DFlash-2 + INT4 mmproj from $Repo ===" -ForegroundColor Cyan
& hf download $Repo --include $GgufName $MmprojName $DflashName --local-dir $ModelDir
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$ArgsList = @(
    "-m", (Join-Path $ModelDir $GgufName),
    "--mmproj", (Join-Path $ModelDir $MmprojName),
    "-md", (Join-Path $ModelDir $DflashName),
    "--spec-type", "draft-dflash",
    "--spec-draft-n-max", "15",
    "--image-max-tokens", "4096",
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
