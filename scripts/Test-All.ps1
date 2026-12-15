#Requires -Version 7.3
[CmdletBinding()]
param([string]$Python = 'python', [switch]$CaptureScreens)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$oldQa = $env:LO_SHU_QA
$oldScreens = $env:LO_SHU_SCREEN_TESTS
$oldUtf = $env:PYTHONUTF8
Push-Location "$PSScriptRoot/.."
try {
    $out = New-Item -ItemType Directory -Force 'reports/verification'
    $temp = New-Item -ItemType Directory -Force ('.work/tests-' + [guid]::NewGuid().ToString('N'))
    $env:LO_SHU_QA = $temp.FullName
    if ($CaptureScreens) { $env:LO_SHU_SCREEN_TESTS = "$pwd/.work/frames" }
    $env:PYTHONUTF8 = '1'
    & $Python -m ruff check python scripts tests
    & $Python -m ruff format --check python scripts tests
    & $Python -m pytest -q
    Push-Location app
    try {
        flutter pub get --enforce-lockfile
        dart format --output=none --set-exit-if-changed lib test tool ../shared/lib
        flutter analyze --no-pub
        flutter test --no-pub --reporter expanded
    } finally { Pop-Location }
    & $Python scripts/verify_reports.py $temp.FullName | Tee-Object "$temp/exports.json" -Encoding utf8
    & $Python scripts/cross_check.py "$temp/cross-check.json"
    Copy-Item "$temp/exports.json", "$temp/cross-check.json" $out.FullName -Force
    Write-Output 'PASS code, calendars, signed years, profiles, interface and reports. Run the separate artifact checks on release builds.'
} finally {
    $env:LO_SHU_QA = $oldQa
    $env:LO_SHU_SCREEN_TESTS = $oldScreens
    $env:PYTHONUTF8 = $oldUtf
    Pop-Location
}
