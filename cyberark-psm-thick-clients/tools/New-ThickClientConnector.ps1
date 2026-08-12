<#
.SYNOPSIS
  Scaffold a new CyberArk PSM thick-client AutoIt connector from the generic template.

.EXAMPLE
  .\New-ThickClientConnector.ps1 -Name "Toad" -DisplayName "Quest Toad"
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [ValidatePattern('^[A-Za-z0-9_-]+$')]
  [string]$Name,

  [string]$DisplayName = $Name
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root "connectors\generic\PSM-ThickClient-Generic.au3"
$destDir = Join-Path $root "connectors\$($Name.ToLowerInvariant())"
$destAu3 = Join-Path $destDir "PSM-ThickClient-$Name.au3"
$pkg = Join-Path $root "packages\package.$($Name.ToLowerInvariant()).json"
$pvwa = Join-Path $root "pvwa-config\$Name-ConnectionComponent.md"

if (-not (Test-Path $source)) { throw "Missing template: $source" }
if (Test-Path $destDir) { throw "Connector folder already exists: $destDir" }

New-Item -ItemType Directory -Path $destDir | Out-Null
$content = Get-Content -Raw -Path $source
$content = $content.Replace("ThickClient-Generic", "ThickClient-$Name")
$content = $content.Replace("PSM-ThickClient-Generic.exe", "PSM-ThickClient-$Name.exe")
Set-Content -Path $destAu3 -Value $content -Encoding UTF8

@"
{
  "PackageName": "PSM-ThickClient-$Name",
  "ClientApp": "PSM-ThickClient-$Name.exe",
  "Components": [
    { "Source": "PSM-ThickClient-$Name.exe", "Target": "PSM-ThickClient-$Name.exe" },
    { "Source": "PSMDispatcherUtils.dll", "Target": "PSMDispatcherUtils.dll" }
  ]
}
"@ | Set-Content -Path $pkg -Encoding UTF8

@"
# PVWA Connection Component — $DisplayName

| Setting | Value |
|---|---|
| Id | ``PSM-$Name`` |
| Display Name | $DisplayName |
| ClientApp | ``C:\Program Files (x86)\CyberArk\PSM\Components\PSM-ThickClient-$Name.exe`` |

Update AutoIt ``CHANGE_ME`` constants after Window Info capture. See ``docs/06-new-connector-checklist.md``.
"@ | Set-Content -Path $pvwa -Encoding UTF8

Write-Host "Created:"
Write-Host "  $destAu3"
Write-Host "  $pkg"
Write-Host "  $pvwa"
Write-Host "Next: copy PSMGenericClientWrapper.au3 into connectors\, capture UI controls, test with Generic Client Driver."
