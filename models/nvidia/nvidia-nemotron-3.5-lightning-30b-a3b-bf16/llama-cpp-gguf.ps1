# SuperBolt Labs — NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16 Dynamic GGUF (Windows PowerShell)
# Usage: .\llama-cpp-gguf.ps1 -Tier SB-Q4_K_XL -Port 8080
param(
    [string]$Repo = "superbolt-labs/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16-GGUF",
    [string]$Tier = "SB-Q4_K_XL",
    [string]$ModelDir = (Join-Path $HOME "models\NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16-GGUF"),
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

New-Item -ItemType Directory -Force -Path $ModelDir | Out-Null

Write-Host "=== Downloading $Tier from $Repo ===" -ForegroundColor Cyan
& hf download $Repo --include "*$Tier*.gguf" "*mmproj*.gguf" "*mtp*.gguf" "*dflash*.gguf" --local-dir $ModelDir
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$GgufFile = Get-ChildItem -Path $ModelDir -Recurse -Filter "*$Tier*.gguf" | Where-Object { $_.Name -notmatch "mmproj|imatrix" } | Sort-Object Name | Select-Object -First 1
if (-not $GgufFile) {
    Write-Error "No .gguf file matching *$Tier*.gguf found under $ModelDir"
    exit 1
}

$ArgsList = @(
    "-m", $GgufFile.FullName,
    "-ngl", "$Ngl",
    "-c", "$CtxSize",
    "-fa", "on",
    "-ctk", $CacheType,
    "-ctv", $CacheType,
    "--jinja",
    "--host", $BindHost,
    "--port", "$Port"
)

$MmprojFile = Get-ChildItem -Path $ModelDir -Recurse -Filter "*mmproj*.gguf" | Sort-Object Name | Select-Object -First 1
if ($MmprojFile) {
    $ArgsList += @("--mmproj", $MmprojFile.FullName)
}

Write-Host "=== Launching llama-server on http://${BindHost}:${Port} ($($GgufFile.Name)) ===" -ForegroundColor Green
& llama-server @ArgsList
