#Requires -Version 7.2
[CmdletBinding()]
param(
    [switch]$CreateKey,
    [switch]$UniversalOnly,
    [switch]$BundleOnly,
    [string]$SigningDirectory = (Join-Path $env:LOCALAPPDATA 'LoShuCalculator\Signing')
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
if ($BundleOnly -and $UniversalOnly) { throw 'Choose one output mode.' }
$root = (Resolve-Path "$PSScriptRoot/..").Path
$folder = [IO.Path]::GetFullPath($SigningDirectory)
if ($folder.StartsWith($root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase) -or $folder -eq $root) {
    throw 'Keep the signing identity outside the source tree.'
}
$key = Join-Path $folder 'release.p12'
$secret = Join-Path $folder 'password.dpapi'
$previousStore = $env:LO_SHU_KEYSTORE
$previousPassword = $env:LO_SHU_SIGN_PASSWORD
$dest = Join-Path $root 'dist'
$prefix = Join-Path $dest 'Lo-Shu-Calculator-1.0.0-Android'
New-Item $dest -ItemType Directory -Force | Out-Null
if (!$IsWindows) { throw 'This local signing helper uses Windows DPAPI.' }
Push-Location "$root/app"
try {
    flutter pub get --enforce-lockfile
    if ($CreateKey) {
        if ((Test-Path $key) -or (Test-Path $secret)) { throw 'Signing identity already exists. Omit -CreateKey.' }
        New-Item $folder -ItemType Directory -Force | Out-Null
        $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
        $acl = Get-Acl -LiteralPath $folder
        $acl.SetAccessRuleProtection($true, $false)
        $rule = [Security.AccessControl.FileSystemAccessRule]::new(
            $sid, 'FullControl','ContainerInherit,ObjectInherit','None','Allow')
        $acl.SetAccessRule($rule)
        Set-Acl -LiteralPath $folder -AclObject $acl
        $env:LO_SHU_SIGN_PASSWORD = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(36))
        ConvertTo-SecureString $env:LO_SHU_SIGN_PASSWORD -AsPlainText -Force |
            ConvertFrom-SecureString | Set-Content -LiteralPath $secret -Encoding ascii
        keytool -genkeypair -storetype PKCS12 -keystore $key -alias lo-shu -keyalg RSA -keysize 4096 -sigalg SHA256withRSA -validity 18000 -dname 'CN=Lo Shu Calculator, O=Lo Shu Calculator' -storepass:env LO_SHU_SIGN_PASSWORD
    }
    if (!(Test-Path $key) -or !(Test-Path $secret)) { throw 'Provide the original signing identity. For a new, independent app only, run with -CreateKey once.' }
    $env:LO_SHU_KEYSTORE=$key
    $secure=Get-Content -LiteralPath $secret | ConvertTo-SecureString
    $env:LO_SHU_SIGN_PASSWORD=[System.Net.NetworkCredential]::new('', $secure).Password
    $signer = Join-Path $env:ANDROID_HOME 'build-tools/36.0.0/apksigner.bat'
    if (!(Test-Path $signer)) { $signer = (Get-Command apksigner).Source }
    if (!$BundleOnly) {
        flutter build apk --release --no-pub
        Copy-Item 'build/app/outputs/flutter-apk/app-release.apk' "$prefix.apk"
        & $signer verify --verbose --print-certs "$prefix.apk"
    }
    if (!$UniversalOnly -and !$BundleOnly) {
        flutter build apk --release --no-pub --split-per-abi
        foreach ($abi in 'arm64-v8a','armeabi-v7a','x86_64') {
            Copy-Item "build/app/outputs/flutter-apk/app-$abi-release.apk" "$prefix-$abi.apk"
            & $signer verify --verbose --print-certs "$prefix-$abi.apk"
        }
    }
    if (!$UniversalOnly) {
        # Sign the bundle separately. The JDK writer puts META-INF first
        # so JarInputStream and JarFile both find the same signature.
        $env:LO_SHU_KEYSTORE = $null
        $env:LO_SHU_SIGN_PASSWORD = $null
        flutter build appbundle --release --no-pub
        $env:LO_SHU_SIGN_PASSWORD = [System.Net.NetworkCredential]::new('', $secure).Password
        jarsigner -storetype PKCS12 -keystore $key -storepass:env LO_SHU_SIGN_PASSWORD -sigalg SHA256withRSA -digestalg SHA-256 -signedjar "$prefix.aab" 'build/app/outputs/bundle/release/app-release.aab' lo-shu
        jarsigner -verify "$prefix.aab"
    }
} finally {
    $env:LO_SHU_KEYSTORE = $previousStore
    $env:LO_SHU_SIGN_PASSWORD = $previousPassword
    Pop-Location
}
