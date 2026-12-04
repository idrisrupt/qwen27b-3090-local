<#
.SYNOPSIS
  Installs llama.cpp b12931 + Qwen3.8-27B GGUF + DFlash2 draft and writes a 128K launcher.
#>
param(
  [string]$InstallDir = (Join-Path $env:USERPROFILE 'qwen'),
  [string]$ModelDir = (Join-Path $env:USERPROFILE 'qwen\models'),
  [string]$ModelRepo = 'Blackfrost-AI/Qwen3.8-27B-ABLITERATED-GGUF',
  [string]$ModelFile = 'Qwen3.8-27B-ABLITERATED-Q4_K_M.gguf',
  [string]$ModelSha256 = '5d53637a59cfcd3a4d8354e254ffd44943e5a693da2405a3e228c62962355509',
  [string]$DraftRepo = 'z-lab/Qwen3.8-27B-DFlash2-GGUF',
  [string]$DraftFile = 'Qwen3.8-27B-DFlash2-Q4_K_M.gguf',
  [string]$DraftSha256 = '1a25c56858e1ebe93f2718ac1d49d1151f9323325c1bbfd6209370f4db131ebd',
  [string]$LlamaBuild = 'b12931',
  [int]$Context = 131072,
  [int]$Port = 18086,
  [string]$Alias = 'qwen3.8-27b-local',
  [switch]$DesktopShortcut
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

function Get-File([string]$Url, [string]$Dest) {
  Write-Host "Downloading $Url"
  & curl.exe -fL --retry 8 --retry-delay 5 -C - -o $Dest $Url
  if ($LASTEXITCODE -ne 0) { throw "Download failed: $Url" }
}
function Test-Sha([string]$Path, [string]$Expected) {
  if (-not $Expected) { return }
  Write-Host "Checking SHA256 of $(Split-Path -Leaf $Path) (can take a few minutes on an HDD)..."
  $h = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLower()
  if ($h -ne $Expected.ToLower()) { throw "SHA256 mismatch for $Path. Expected $Expected, got $h" }
}

New-Item -ItemType Directory -Force $InstallDir, $ModelDir, (Join-Path $ModelDir 'drafts') | Out-Null

# 1. llama.cpp
$llamaDir = Join-Path $InstallDir "llama-$LlamaBuild"
if (-not (Test-Path (Join-Path $llamaDir 'llama-server.exe'))) {
  $tmp = Join-Path $InstallDir 'downloads'
  New-Item -ItemType Directory -Force $tmp | Out-Null
  $base = "https://github.com/ggml-org/llama.cpp/releases/download/$LlamaBuild"
  foreach ($z in "llama-$LlamaBuild-bin-win-cuda-12.4-x64.zip", 'cudart-llama-bin-win-cuda-12.4-x64.zip') {
    Get-File "$base/$z" (Join-Path $tmp $z)
    Expand-Archive -LiteralPath (Join-Path $tmp $z) -DestinationPath $llamaDir -Force
  }
}
& (Join-Path $llamaDir 'llama-server.exe') --version

# 2. models
$model = Join-Path $ModelDir $ModelFile
$draft = Join-Path (Join-Path $ModelDir 'drafts') $DraftFile
if (-not (Test-Path $model)) { Get-File "https://huggingface.co/$ModelRepo/resolve/main/$ModelFile" $model }
if (-not (Test-Path $draft)) { Get-File "https://huggingface.co/$DraftRepo/resolve/main/$DraftFile" $draft }
Test-Sha $draft $DraftSha256
Test-Sha $model $ModelSha256

# 3. launcher
Copy-Item (Join-Path $here 'scripts\start-qwen.bat') $InstallDir -Force
Copy-Item (Join-Path $here 'scripts\trim-ram.ps1') $InstallDir -Force
@(
  '@echo off'
  "set ""LLAMA_BIN=$llamaDir"""
  "set ""TARGET_MODEL=$model"""
  "set ""DRAFT_MODEL=$draft"""
  "set ""CTX=$Context"""
  "set ""PORT=$Port"""
  "set ""ALIAS=$Alias"""
) | Set-Content -Encoding ascii (Join-Path $InstallDir 'config.bat')

if ($DesktopShortcut) {
  $sh = New-Object -ComObject WScript.Shell
  $lnk = $sh.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Qwen3.8 27B.lnk'))
  $lnk.TargetPath = Join-Path $InstallDir 'start-qwen.bat'
  $lnk.WorkingDirectory = $InstallDir
  $lnk.Description = 'Qwen3.8 27B - llama.cpp + DFlash2, 128K'
  $lnk.Save()
}
Write-Host ""
Write-Host "Done. Start: $(Join-Path $InstallDir 'start-qwen.bat')"
Write-Host "API: http://127.0.0.1:$Port/v1  model: $Alias"
