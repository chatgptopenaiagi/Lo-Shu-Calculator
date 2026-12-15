#Requires -Version 7.3
[CmdletBinding()]
param(
    [ValidateSet('amd64','arm64')][string]$Architecture = 'amd64',
    [string]$Inputs,
    [switch]$TestOnly
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Push-Location "$PSScriptRoot/.."
try {
    $root = $pwd.Path
    $dist = New-Item -ItemType Directory -Force "$root/dist"
    $proof = New-Item -ItemType Directory -Force "$root/.work/screen-$Architecture"
    $platform = "linux/$Architecture"
    $image = 'lo-shu-builder:3.50.2'
    if ($Architecture -eq 'arm64') { $image += '-arm64' }
    docker build --platform $platform -t $image -f scripts/linux.Dockerfile scripts
    if (!$TestOnly) {
        $options = @()
        if ($Inputs) {
            $inputRoot = (Resolve-Path $Inputs).Path
            $options = @('-v',"${inputRoot}:/inputs:ro",'-e','LO_SHU_INPUTS=/inputs')
        }
        docker run --init --rm --platform $platform -v "${root}:/src:ro" -v "$($dist.FullName):/out" `
            -v "lo-shu-pub-${Architecture}:/root/.pub-cache" @options $image bash /src/scripts/Build-Linux.sh /out
    }
    docker run --init --rm --platform $platform --network=none -e LO_SHU_DISPOSABLE=yes `
        -v "$root/scripts:/scripts:ro" -v "$($dist.FullName):/out:ro" -v "$($proof.FullName):/proof" `
        $image bash /scripts/Test-Linux.sh /out /proof
} finally { Pop-Location }
