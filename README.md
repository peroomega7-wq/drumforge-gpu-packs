# DrumForge GPU Acceleration Packs

Public GPU dependency manifest and release host for **DrumForge** (Windows x64, Python 3.12).

DrumForge ships as an offline CPU-ready Windows .msi installer (	orch+cpu, Demucs, ADTOF). Users with supported GPUs can pull GPU acceleration inside the app (**Studio AI · CPU (+GPU)**) from this repository without reinstalling the app or needing admin rights.

## Supported GPU Packs

| Pack ID | Hardware | PyTorch Wheel Index | Optional Release Archive |
| :--- | :--- | :--- | :--- |
| xpu | Intel Arc / Core Ultra integrated & discrete GPUs | https://download.pytorch.org/whl/xpu | drumforge-gpu-xpu-win64.zip |
| cuda | NVIDIA GeForce / RTX GPUs (CUDA 12.4) | https://download.pytorch.org/whl/cu124 | drumforge-gpu-cuda-win64.zip |

## How DrumForge Uses This Repo

1. Fetches https://raw.githubusercontent.com/peroomega7-wq/drumforge-gpu-packs/main/gpu-manifest.json.
2. Checks eleases/latest/download/drumforge-gpu-{xpu|cuda}-win64.zip.
3. If a prebuilt release zip is uploaded, downloads and extracts it directly into %LOCALAPPDATA%\DrumForge\gpu-runtime\site-packages. Otherwise, installs the manifest's pinned PyTorch GPU wheels using DrumForge's bundled Python pip.

## Building Optional Prebuilt Release Zips

Run from the DrumForge workspace after building desktop/build-resources/python-cpu:

`powershell
powershell -ExecutionPolicy Bypass -File scripts/build-gpu-release-pack.ps1 -Backend xpu
powershell -ExecutionPolicy Bypass -File scripts/build-gpu-release-pack.ps1 -Backend cuda
`

Then attach the generated .zip archives to a GitHub Release on this repository.

---
Developed by **peroomega7**.
