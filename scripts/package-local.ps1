param([string]$Version = '2.6.2-local', [string]$ExecutablePath = 'out/LeanLauncher.exe')
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path -LiteralPath $ExecutablePath)) { throw "Build $ExecutablePath first" }
$stage = Join-Path (Get-Location) "dist\LeanLauncher-$Version-x64"
New-Item -ItemType Directory -Force $stage | Out-Null
Copy-Item -LiteralPath $ExecutablePath -Destination (Join-Path $stage 'LeanLauncher.exe') -ErrorAction Stop
Copy-Item LICENSE $stage
Copy-Item UNICODE-LICENSE.txt $stage
Copy-Item docs/appearance.md (Join-Path $stage '使用说明.md')
$zip = Join-Path (Get-Location) "dist\LeanLauncher-$Version-windows-x64.zip"
Compress-Archive -Path "$stage\*" -DestinationPath $zip -Force
$hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLower()
Set-Content -LiteralPath "$zip.sha256" -Value "$hash  $(Split-Path $zip -Leaf)" -Encoding ascii
Get-Item -LiteralPath $zip | Select-Object FullName,Length
