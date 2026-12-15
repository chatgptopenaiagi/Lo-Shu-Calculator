#Requires -Version 7.3
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$BundleTool,
    [string]$Python = 'python',
    [string]$Inputs,
    [string]$Certificate
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
if (!$IsWindows) { throw 'This orchestration targets Windows with Docker. Use the individual scripts on Linux.' }
$testOptions = @{BundleTool = (Resolve-Path $BundleTool).Path}
if ($Certificate) { $testOptions.Certificate = $Certificate }
& "$PSScriptRoot/Test-All.ps1" -Python $Python
& "$PSScriptRoot/Build-Python.ps1" -Python $Python
& "$PSScriptRoot/Build-Windows.ps1" -UseDocker
& "$PSScriptRoot/Test-Windows.ps1"
& "$PSScriptRoot/Build-Android.ps1"
& "$PSScriptRoot/Test-Android.ps1" @testOptions
foreach ($arch in 'amd64','arm64') {
    & "$PSScriptRoot/Build-Linux.ps1" -Architecture $arch -Inputs $Inputs
}
Write-Output 'Complete the isolated emulator and release review in docs/RELEASE.md before packaging.'
