#Requires -Version 7.2
[CmdletBinding()]
param([string]$Python = 'python')
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Push-Location "$PSScriptRoot/.."
try {
    & $Python -m build --no-isolation
    & $Python scripts/test_wheel.py dist
} finally {
    Pop-Location
}
