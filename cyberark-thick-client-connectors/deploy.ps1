<#
.SYNOPSIS
  Copies compiled thick-client dispatcher EXEs to a PSM Components folder.

.EXAMPLE
  .\deploy.ps1 -PsmComponentsPath "C:\Program Files (x86)\CyberArk\PSM\Components" -SourceDir .\dist
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$PsmComponentsPath,

  [Parameter(Mandatory = $false)]
  [string]$SourceDir = (Join-Path $PSScriptRoot "dist")
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $PsmComponentsPath)) {
  throw "PSM Components path not found: $PsmComponentsPath"
}
if (-not (Test-Path $SourceDir)) {
  throw "Source directory not found: $SourceDir (compile EXEs into dist\ first)"
}

$exes = Get-ChildItem -Path $SourceDir -Filter "PSM-*-Dispatcher.exe" -File
if (-not $exes) {
  throw "No PSM-*-Dispatcher.exe files found in $SourceDir"
}

foreach ($exe in $exes) {
  $dest = Join-Path $PsmComponentsPath $exe.Name
  Copy-Item -Path $exe.FullName -Destination $dest -Force
  Write-Host "Deployed $($exe.Name) -> $dest"
}

Write-Host ""
Write-Host "Next: refresh AppLocker allow rules, then test Connect from PVWA."
