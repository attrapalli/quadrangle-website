<#
.SYNOPSIS
  Build a CyberArk PSM connection-component ZIP (dispatcher + package.json).

.EXAMPLE
  .\New-PSMConnectorPackage.ps1 `
    -ConnectionComponentId 'PSM-SSMS' `
    -DispatcherExe 'C:\build\PSM-SSMS-Dispatcher.exe' `
    -ClientAppPaths @('C:\Program Files (x86)\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe') `
    -DestinationZip 'C:\build\packages\PSM-SSMS.zip'
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$ConnectionComponentId,

  [Parameter(Mandatory = $true)]
  [ValidateScript({ Test-Path $_ -PathType Leaf })]
  [string]$DispatcherExe,

  [Parameter(Mandatory = $true)]
  [string[]]$ClientAppPaths,

  [Parameter(Mandatory = $true)]
  [string]$DestinationZip,

  [string]$ExtraFilesDirectory
)

$ErrorActionPreference = 'Stop'

$stage = Join-Path $env:TEMP ("psm-cc-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null

try {
  Copy-Item -Path $DispatcherExe -Destination (Join-Path $stage (Split-Path $DispatcherExe -Leaf))

  $paths = @()
  foreach ($p in $ClientAppPaths) {
    $paths += @{ Path = $p }
  }

  $package = [ordered]@{
    PackageName     = $ConnectionComponentId
    ClientAppPaths  = $paths
  }

  $packageJson = Join-Path $stage 'package.json'
  ($package | ConvertTo-Json -Depth 5) | Set-Content -Path $packageJson -Encoding UTF8

  if ($ExtraFilesDirectory -and (Test-Path $ExtraFilesDirectory)) {
    Copy-Item -Path (Join-Path $ExtraFilesDirectory '*') -Destination $stage -Recurse -Force
  }

  $destDir = Split-Path $DestinationZip -Parent
  if ($destDir -and -not (Test-Path $destDir)) {
    New-Item -ItemType Directory -Path $destDir | Out-Null
  }
  if (Test-Path $DestinationZip) {
    Remove-Item $DestinationZip -Force
  }

  Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $DestinationZip -Force
  Write-Host "Created $DestinationZip"
}
finally {
  Remove-Item -Path $stage -Recurse -Force -ErrorAction SilentlyContinue
}
