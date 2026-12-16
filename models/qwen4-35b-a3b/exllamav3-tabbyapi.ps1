# SuperBolt Labs — Qwen4-35B-A3B EXL3 / EXL3-SC Download & TabbyAPI Config (Windows PowerShell)
# Usage: .\exllamav3-tabbyapi.ps1 -Revision main
param(
    [string]$Repo = "superbolt-labs/Qwen4-35B-A3B-EXL3",
    [string]$Revision = "main",          # main (4.17bpw_sc_opt_mae) | 2.00bpw .. 6.00bpw
    [string]$ModelDir = "",
    [string]$CacheMode = "Q4",           # Q4 | Q6 | Q8 | FP16
    [int]$MaxSeqLen = 65536
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command "hf" -ErrorAction SilentlyContinue)) {
    Write-Error "'hf' CLI is not installed or not on PATH.`n  Install: pip install -U `"huggingface_hub[cli,hf_xet]`""
    exit 1
}

if ([string]::IsNullOrWhiteSpace($ModelDir)) {
    $ModelDir = Join-Path $HOME "models\Qwen4-35B-A3B-EXL3-$Revision"
}

Write-Host "=== Downloading $Repo (revision=$Revision) -> $ModelDir ===" -ForegroundColor Cyan
& hf download $Repo --revision $Revision --local-dir $ModelDir
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$ParentDir = (Split-Path -Parent $ModelDir).Replace("\", "/")
$LeafName  = Split-Path -Leaf $ModelDir
$ConfigOut = Join-Path $ModelDir "tabbyapi-config.yml"

@"
# Auto-generated SuperBolt Labs TabbyAPI config for Qwen4-35B-A3B-EXL3 ($Revision)
network:
  host: 0.0.0.0
  port: 5000

model:
  model_dir: $ParentDir
  model_name: $LeafName
  max_seq_len: $MaxSeqLen
  cache_mode: $CacheMode
  # Keep full-precision PLE/Engram n-gram table off GPU VRAM (0.0 GiB GPU tax)
  tensor_parallel: false
"@ | Set-Content -Path $ConfigOut -Encoding UTF8

Write-Host "=== Ready! TabbyAPI config written to: $ConfigOut ===" -ForegroundColor Green
Write-Host "Next: install TabbyAPI (https://github.com/theroyallab/tabbyAPI) and launch:"
Write-Host "  python start.py --config `"$ConfigOut`""
