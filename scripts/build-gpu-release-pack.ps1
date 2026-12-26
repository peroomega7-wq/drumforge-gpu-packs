<#
.SYNOPSIS
  Build pre-packaged GitHub Release GPU pack zip(s) for DrumForge Windows x64 (Python 3.12).
.DESCRIPTION
  Produces drumforge-gpu-xpu-win64.zip and/or drumforge-gpu-cuda-win64.zip in desktop\dist\gpu-packs\
  so you can upload them directly to GitHub Releases on peroomega7-wq/drumforge-gpu-packs.
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File desktop\scripts\build-gpu-release-pack.ps1 -Backend xpu
  powershell -ExecutionPolicy Bypass -File desktop\scripts\build-gpu-release-pack.ps1 -Backend cuda
#>
param(
    [ValidateSet("xpu", "cuda")]
    [string]$Backend = "xpu"
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$pyExe = Join-Path $repoRoot "desktop\build-resources\python-cpu\python.exe"
if (-not (Test-Path $pyExe)) {
    throw "Build desktop\build-resources\python-cpu first via desktop\scripts\build-cpu-runtime.ps1"
}

$indexUrl = if ($Backend -eq "xpu") {
    "https://download.pytorch.org/whl/xpu"
} else {
    "https://download.pytorch.org/whl/cu124"
}

$outDir = Join-Path $repoRoot "desktop\dist\gpu-packs"
$stageDir = Join-Path $outDir "stage-$Backend"
$zipPath = Join-Path $outDir "drumforge-gpu-$Backend-win64.zip"

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
if (Test-Path $stageDir) { Remove-Item $stageDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $stageDir | Out-Null

Write-Host "Installing PyTorch ($Backend) + GPU runtime DLLs into staging folder -> $stageDir"
& $pyExe -m pip install --no-cache-dir --no-warn-script-location `
    --target $stageDir --index-url $indexUrl --extra-index-url https://pypi.org/simple torch torchaudio
if ($LASTEXITCODE -ne 0) { throw "pip install failed for $Backend" }

Get-ChildItem $stageDir -Recurse -Directory -Include "__pycache__" -ErrorAction SilentlyContinue |
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Write-Host "Compressing GitHub Release archive -> $zipPath"
Compress-Archive -Path (Join-Path $stageDir "*") -DestinationPath $zipPath -CompressionLevel Optimal
Remove-Item $stageDir -Recurse -Force

$mb = [math]::Round((Get-Item $zipPath).Length / 1MB, 1)
Write-Host "DONE: $zipPath ($mb MB) — upload this file to GitHub Releases!"
