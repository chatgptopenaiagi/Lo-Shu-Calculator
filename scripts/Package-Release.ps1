#Requires -Version 7.3
[CmdletBinding()]
param([string]$Python = 'python', [string]$Tag = 'v1.0.0')
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Push-Location "$PSScriptRoot/.."
try {
    & $Python scripts/release.py pack --tag $Tag --report .work/bundle-check.json
} finally { Pop-Location }
