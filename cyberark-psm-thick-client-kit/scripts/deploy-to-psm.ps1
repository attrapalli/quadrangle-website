<#
.SYNOPSIS
  Copy a compiled dispatcher to a PSM Components folder (local path or UNC).

.EXAMPLE
  .\deploy-to-psm.ps1 -Exe ..\dist\PSM-SSMS.exe -PsmComponents '\\psm01\C$\Program Files (x86)\CyberArk\PSM\Components'
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$Exe,

  [Parameter(Mandatory = $true)]
  [string]$PsmComponents,

  [Parameter(Mandatory = $false)]
  [switch]$SharedConnectorsFolder
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $Exe)) {
  throw "Exe not found: $Exe"
}

$destRoot = $PsmComponents
if ($SharedConnectorsFolder) {
  $destRoot = Join-Path $PsmComponents "Connectors"
}

New-Item -ItemType Directory -Force -Path $destRoot | Out-Null
$dest = Join-Path $destRoot (Split-Path $Exe -Leaf)
Copy-Item -Path $Exe -Destination $dest -Force

Write-Host "Deployed: $dest"
Write-Host "Remember:"
Write-Host "  1) Client application must already be installed on this PSM"
Write-Host "  2) AppLocker must allow this exe + client"
Write-Host "  3) PVWA ClientDispatcher must point to this filename"
