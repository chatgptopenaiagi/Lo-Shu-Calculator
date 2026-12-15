#Requires -Version 7.2
[CmdletBinding()]
param([string]$Dist = "$PSScriptRoot/../dist", [switch]$TestRegistration)
$ErrorActionPreference = 'Stop'
if (!$IsWindows) { throw 'Windows is required.' }
$base = (Resolve-Path "$PSScriptRoot/..").Path
$folder = Join-Path $base ('.work/win-check-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $folder
$prefix = Join-Path (Resolve-Path $Dist).Path 'Lo-Shu-Calculator-1.0.0-Windows'
$registered = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\LoShuCalculator'
$shortcut = Join-Path ([Environment]::GetFolderPath('Programs')) 'Lo Shu Calculator.lnk'
if ($TestRegistration -and ((Test-Path $registered) -or (Test-Path $shortcut))) {
    throw 'This account already has an entry. Use the extraction test without -TestRegistration.'
}
function Test-LoShuLaunch([string]$Directory) {
    $exe = Join-Path $Directory 'lo_shu_calculator.exe'
    foreach ($name in 'flutter_windows.dll','printing_plugin.dll','file_selector_windows_plugin.dll','pdfium.dll','vcruntime140.dll','vcruntime140_1.dll','msvcp140.dll') {
        if (!(Test-Path -LiteralPath (Join-Path $Directory $name))) { throw "Missing $name" }
    }
    $p = Start-Process -FilePath $exe -WorkingDirectory $Directory -ArgumentList '--self-test' -WindowStyle Hidden -PassThru
    if (!$p.WaitForExit(180000)) {
        if ($p.Path -eq $exe) { $p.Kill() }
        throw 'Runner timed out'
    }
    if ($p.ExitCode -ne 0) { throw "Runner self-test exit code $($p.ExitCode)" }
    Write-Output "PASS $([IO.Path]::GetFileName($Directory)) first frame, local resources, reports and PDF rasterization"
}

$portable = Join-Path $folder 'portable'
$installed = Join-Path $folder 'installed'
[IO.Compression.ZipFile]::ExtractToDirectory("$prefix-Portable.zip",$portable)
$mode = if ($TestRegistration) { '' } else { '/ExtractOnly' }
$installer = Start-Process -FilePath "$prefix-x64.exe" -WindowStyle Hidden -ArgumentList "/S $mode /D=$installed" -Wait -PassThru
if ($installer.ExitCode) { throw "Installer exit code $($installer.ExitCode)" }
if ($TestRegistration) {
    if (!(Test-Path $shortcut) -or (Get-ItemPropertyValue $registered InstallLocation) -ne $installed) {
        throw 'Missing registration'
    }
}
foreach ($file in (Get-ChildItem $portable -Recurse -File)) {
    $name = [IO.Path]::GetRelativePath($portable, $file.FullName)
    if ((Get-FileHash $file.FullName).Hash -ne (Get-FileHash (Join-Path $installed $name)).Hash) {
        throw "Different installer payload for $name"
    }
}
Write-Output 'PASS Windows ZIP and installer files match'
Test-LoShuLaunch $portable
Test-LoShuLaunch $installed
if ($TestRegistration) {
    if (!$installed.StartsWith("$base\.work\win-check-") -or (Get-ItemPropertyValue $registered InstallLocation) -ne $installed) { throw 'Unexpected installation location' }
    $witness = Join-Path $installed 'test-user-file.txt'
    Set-Content $witness 'preserve'
    $un = Start-Process -FilePath "$installed\Uninstall.exe" -WindowStyle Hidden -ArgumentList "/S _?=$installed" -Wait -PassThru
    if ($un.ExitCode -or (Test-Path $registered) -or (Test-Path $shortcut) -or (Test-Path "$installed\lo_shu_calculator.exe") -or !(Test-Path $witness)) {
        throw 'Uninstall test failed'
    }
    Write-Output 'PASS registration, uninstall and preservation of user file'
}
