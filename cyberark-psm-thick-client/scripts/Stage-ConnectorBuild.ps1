<#
.SYNOPSIS
  Stage AutoIt includes + compile checklist helper for a connector folder.

.DESCRIPTION
  Copies PSMGenericClientWrapper.au3, CommonHelpers.au3, and PSMDispatcherUtils.dll
  from a PSM Components source into the connector working directory so Aut2Exe
  can resolve #include files.

.EXAMPLE
  .\Stage-ConnectorBuild.ps1 `
    -ConnectorDir 'C:\src\cyberark-psm-thick-client\connectors\ssms' `
    -PsmComponentsDir 'C:\Program Files (x86)\CyberArk\PSM\Components'
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$ConnectorDir,

  [Parameter(Mandatory = $true)]
  [string]$PsmComponentsDir,

  [string]$HelpersSource = (Join-Path $PSScriptRoot '..\templates\CommonHelpers.au3')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $ConnectorDir)) {
  throw "ConnectorDir not found: $ConnectorDir"
}
if (-not (Test-Path $PsmComponentsDir)) {
  throw "PsmComponentsDir not found: $PsmComponentsDir"
}

$wrapper = Join-Path $PsmComponentsDir 'PSMGenericClientWrapper.au3'
$dll = Join-Path $PsmComponentsDir 'PSMDispatcherUtils.dll'

foreach ($f in @($wrapper, $dll)) {
  if (-not (Test-Path $f)) {
    throw "Required file missing: $f"
  }
  Copy-Item $f -Destination $ConnectorDir -Force
  Write-Host "Copied $(Split-Path $f -Leaf)"
}

if (Test-Path $HelpersSource) {
  Copy-Item $HelpersSource -Destination (Join-Path $ConnectorDir 'CommonHelpers.au3') -Force
  Write-Host 'Copied CommonHelpers.au3'
}

Write-Host ''
Write-Host 'Next: open the connector .au3 in SciTE / Aut2Exe and compile as x86 EXE.'
Write-Host 'Then run New-PSMConnectorPackage.ps1 to produce the import ZIP.'
