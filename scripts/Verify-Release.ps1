#Requires -Version 7.3
[CmdletBinding()]
param([string]$Python = 'python', [string]$Tag = 'v1.0.0', [switch]$Public)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Push-Location "$PSScriptRoot/.."
try {
    & $Python scripts/release.py verify --tag $Tag --report .work/local-check.json
    if ($Public) {
        & $Python scripts/release.py public --dist dist --tag $Tag --report .work/public-check.json
    }
} finally { Pop-Location }
