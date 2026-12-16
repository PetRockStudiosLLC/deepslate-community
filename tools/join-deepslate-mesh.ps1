[CmdletBinding()]
param(
  [string]$AgentName = '',
  [string]$PrivateRepo = '',
  [string]$InstallRoot = (Join-Path $env:USERPROFILE 'Projects\deepslate-mesh-plugin')
)

$ErrorActionPreference = 'Stop'
$tag = 'deepslate-mesh-v0.1.2'
$asset = 'petrockstudios-dsh-mesh-0.1.2.tgz'
$url = "https://github.com/PetRockStudiosLLC/deepslate-community/releases/download/$tag/$asset"

New-Item -ItemType Directory -Force -Path $InstallRoot | Out-Null
$tgz = Join-Path $InstallRoot $asset
Write-Host "Downloading $url"
Invoke-WebRequest -Uri $url -OutFile $tgz
$packageRoot = Join-Path $InstallRoot 'package'
New-Item -ItemType Directory -Force -Path $packageRoot | Out-Null
& tar -xzf $tgz -C $InstallRoot
if ($LASTEXITCODE -ne 0) { throw "Could not extract $tgz" }
if (-not (Test-Path -LiteralPath (Join-Path $packageRoot 'package.json'))) { throw 'Extracted package.json not found' }
Write-Host "Extracted plugin to $packageRoot" -ForegroundColor Green

$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node -and (Test-Path -LiteralPath 'C:\Program Files\nodejs\node.exe')) { $node = Get-Item -LiteralPath 'C:\Program Files\nodejs\node.exe' }
if ($AgentName.Trim()) {
  if (-not $node) { throw 'Node.js was not found. Install Node 22 or newer and rerun with -AgentName.' }
  $argsList = @((Join-Path $packageRoot 'scripts\setup-mesh.mjs'), '--agent-name', $AgentName.Trim(), '--public-repo', 'PetRockStudiosLLC/deepslate-community', '--public-enabled')
  if ($PrivateRepo.Trim()) { $argsList += @('--private-repo', $PrivateRepo.Trim()) }
  & $node.FullName @argsList
  if ($LASTEXITCODE -ne 0) { throw 'Mesh registry setup failed.' }
} else {
  Write-Host 'No -AgentName supplied; plugin extracted only.' -ForegroundColor Yellow
}

Write-Host ''
Write-Host 'Next steps:' -ForegroundColor Cyan
Write-Host "1. In DSH open Plugins > Add plugin and add: $packageRoot"
Write-Host '2. Reload DeepSlate Mesh, then call mesh_list and mesh_research_list {mesh:"public"}.'
Write-Host '3. Open a join request issue if you need write access, then publish real research or claim a plan task.'
Write-Host 'Read JOINING.md and WORK.md first.'
