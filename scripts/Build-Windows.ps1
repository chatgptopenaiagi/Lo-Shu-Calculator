#Requires -Version 7.2
[CmdletBinding()]
param(
    [string]$Makensis,
    [switch]$UseDocker,
    [switch]$SkipCompile
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
if (!$IsWindows) { throw 'Build the Windows runner on Windows x64.' }
$root = (Resolve-Path "$PSScriptRoot/..").Path
$dest = Join-Path $root 'dist'
$build = Join-Path $root 'app/build/windows/x64'
$prefix = 'Lo-Shu-Calculator-1.0.0-Windows'
$stage = Join-Path $root ('.work/windows-' + [guid]::NewGuid().ToString('N'))
$payload = Join-Path $stage 'payload'
$null = New-Item -ItemType Directory -Force -Path $dest, $payload
if (!$SkipCompile) {
    Push-Location "$root/app"
    try {
        flutter pub get --enforce-lockfile
        flutter build windows --release --no-pub
    } finally { Pop-Location }
}
if (!(Test-Path "$build/runner/Release/lo_shu_calculator.exe")) { throw 'No compiled Windows runner' }
$archive = Get-ChildItem "$build/pdfium-download" -Recurse -Filter 'pdfium-win-x64.tgz' -File
if (!$archive -or (Get-FileHash $archive.FullName).Hash -ne '6b24b1d1247e2471ef90042546ec8500bffc3d6948b03c367bc148e87dd45489') {
    throw 'Unexpected PDFium input for Windows x64'
}
Copy-Item "$build/runner/Release/*" $payload -Recurse
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (!$vs) { throw 'The Visual C++ release toolchain is unavailable.' }
$crts = Get-ChildItem "$vs/VC/Redist/MSVC/*/x64/Microsoft.VC*.CRT" -Directory |
    Where-Object { $_.Parent.Parent.Name -match '^\d+\.\d+\.\d+' } |
    Sort-Object { [Version]$_.Parent.Parent.Name } -Descending
$crt = $crts | Select-Object -First 1
if (!$crt) { throw 'Missing app-local VC runtime' }
foreach ($dll in 'msvcp140.dll','vcruntime140.dll','vcruntime140_1.dll') {
    $file = Get-Item "$($crt.FullName)/$dll"
    if ($file.VersionInfo.IsPreRelease) { throw 'Preview redistributables are excluded.' }
    Copy-Item $file.FullName $payload
}
$notices = New-Item -ItemType Directory "$payload/Licenses"
Copy-Item "$root/LICENSE", "$root/THIRD_PARTY_NOTICES.md" $notices
Copy-Item "$root/assets/licenses/*" $notices
Copy-Item "$build/pdfium-src/LICENSE" "$notices/PDFium.txt"
Copy-Item "$build/pdfium-src/licenses" "$notices/PDFium" -Recurse
Copy-Item "$root/app/windows/runner/resources/app_icon.ico" $stage
Copy-Item "$PSScriptRoot/windows.nsi" $stage
$files = Get-ChildItem $payload -File -Recurse
if ($files | Where-Object { $_.Extension -in '.pdb','.p12','.key','.jks','.env','.crt' }) {throw 'Unexpected file in package'}
$uninstall = foreach ($file in $files) {
    $path = [IO.Path]::GetRelativePath($payload, $file.FullName).Replace('$','$$')
    'Delete "$INSTDIR\' + $path + '"'
}
$uninstall += foreach ($dir in (Get-ChildItem $payload -Recurse -Directory | Sort-Object { $_.FullName.Length } -Descending)) {
    $path = [IO.Path]::GetRelativePath($payload, $dir.FullName).Replace('$','$$')
    'RMDir "$INSTDIR\' + $path + '"'
}
Set-Content "$stage/remove-files.nsh" -Value $uninstall -Encoding utf8BOM
if ($UseDocker) {
    docker build --platform linux/amd64 -t lo-shu-installer:1 -f "$PSScriptRoot/nsis.Dockerfile" $PSScriptRoot
    docker run --rm --platform linux/amd64 -v "${stage}:/work" lo-shu-installer:1 -V2 -INPUTCHARSET UTF8 windows.nsi
} else {
    if (!$Makensis) { $Makensis = (Get-Command makensis.exe).Source }
    & $Makensis /V2 /INPUTCHARSET UTF8 "$stage/windows.nsi"
}
[IO.Compression.ZipFile]::CreateFromDirectory($payload, "$stage/$prefix-Portable.zip", [IO.Compression.CompressionLevel]::Optimal, $false)
Copy-Item "$stage/$prefix-Portable.zip","$stage/$prefix-x64.exe" $dest -Force
Write-Output "Windows package assembled in $dest"
