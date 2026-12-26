# SuperBolt Labs — gemma-4-26B-A4B-it EXL3-SC Download & TabbyAPI Config Generator (Windows PowerShell)
param(
    [string]$Repo = "superbolt-labs/gemma-4-26B-A4B-it-EXL3",
    [string]$Revision = "main",
    [string]$ModelDir = "",
    [string]$CacheMode = "Q4",
    [int]$MaxSeqLen = 65536
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command "hf" -ErrorAction SilentlyContinue)) {
    Write-Error "'hf' CLI is not installed. Install: pip install -U `"huggingface_hub[cli,hf_xet]`""
    exit 1
}

if (-not $ModelDir) {
    $ModelDir = Join-Path $HOME "models\gemma-4-26B-A4B-it-EXL3-$Revision"
}

Write-Host "=== Downloading $Repo (revision=$Revision) -> $ModelDir ===" -ForegroundColor Cyan
& hf download $Repo --revision $Revision --local-dir $ModelDir
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$ConfigOut = Join-Path $ModelDir "tabbyapi-config.yml"
@"
# Auto-generated SuperBolt Labs TabbyAPI config for gemma-4-26B-A4B-it-EXL3 ($Revision)
network:
  host: 0.0.0.0
  port: 5000

model:
  model_dir: $(Split-Path -Parent $ModelDir)
  model_name: $(Split-Path -Leaf $ModelDir)
  max_seq_len: $MaxSeqLen
  cache_mode: $CacheMode
  tensor_parallel: false
"@ | Set-Content -Path $ConfigOut -Encoding UTF8

Write-Host "=== Ready! TabbyAPI config written to: $ConfigOut ===" -ForegroundColor Green
