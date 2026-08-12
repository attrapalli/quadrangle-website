<#
.SYNOPSIS
  Compile a PSM AutoIt dispatcher to .exe using Aut2Exe.

.EXAMPLE
  .\compile-dispatcher.ps1 -Source ..\templates\ssms\PSM-SSMS.au3 -OutDir ..\dist
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$Source,

  [Parameter(Mandatory = $false)]
  [string]$OutDir = ".\dist",

  [Parameter(Mandatory = $false)]
  [string]$Aut2Exe = "${env:ProgramFiles(x86)}\AutoIt3\Aut2Exe\Aut2exe.exe",

  [Parameter(Mandatory = $false)]
  [ValidateSet("x86", "x64")]
  [string]$Arch = "x86"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $Source)) {
  throw "Source not found: $Source"
}
if (-not (Test-Path $Aut2Exe)) {
  throw "Aut2Exe not found at $Aut2Exe. Install AutoIt3 or pass -Aut2Exe."
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$baseName = [System.IO.Path]::GetFileNameWithoutExtension($Source)
$outFile = Join-Path $OutDir ($baseName + ".exe")

$args = @(
  "/in", (Resolve-Path $Source).Path,
  "/out", $outFile,
  "/nopack"
)

if ($Arch -eq "x64") {
  $args += "/x64"
} else {
  $args += "/x86"
}

Write-Host "Compiling $Source -> $outFile ($Arch)"
& $Aut2Exe @args
if ($LASTEXITCODE -ne 0) {
  throw "Aut2Exe failed with exit code $LASTEXITCODE"
}

Write-Host "OK: $outFile"
Write-Host "Next: copy PSMGenericClientWrapper dependency is compile-time only; deploy the .exe to PSM Components and update AppLocker."
