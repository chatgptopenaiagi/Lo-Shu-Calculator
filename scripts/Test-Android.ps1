#Requires -Version 7.2
[CmdletBinding()]
param(
    [string]$Dist = "$PSScriptRoot/../dist",
    [Parameter(Mandatory)][string]$BundleTool,
    [string]$Certificate = 'cafa263bba934d58a01b29e1a559bac42c9b60870e431854321372494f6d9617'
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
if ((Get-FileHash $BundleTool).Hash -ne 'a099cfa1543f55593bc2ed16a70a7c67fe54b1747bb7301f37fdfd6d91028e29') {
    throw 'Expected the upstream bundletool-all-1.18.3.jar'
}
$base = Join-Path (Resolve-Path $Dist).Path 'Lo-Shu-Calculator-1.0.0-Android'
$package = 'io.github.chatgptopenaiagi.lo_shu_calculator'
$abis = 'arm64-v8a','armeabi-v7a','x86_64'
$envPath = $env:PATH
try {
    if ($env:ANDROID_HOME) {
        $tools = Join-Path $env:ANDROID_HOME 'build-tools/36.0.0'
        $env:PATH = "$tools$([IO.Path]::PathSeparator)$envPath"
    }
    foreach ($abi in (@('universal') + $abis)) {
        $file = if ($abi -eq 'universal') { "$base.apk" } else { "$base-$abi.apk" }
        $arch = if ($abi -eq 'universal') { $abis } else { $abi }
        $verification = apksigner verify --verbose --print-certs $file
        if (!($verification -match 'Verified using v2 .*: true') -or
            $verification -notcontains "Signer #1 certificate SHA-256 digest: $Certificate" -or
            $verification -notcontains 'Number of signers: 1') { throw "$abi signature mismatch" }
        zipalign -c -P 16 4 $file
        $meta = aapt dump badging $file
        $header = "package: name='$package' versionCode='1' versionName='1.0.0'"
        if (!$meta[0].StartsWith($header) -or $meta -notcontains "sdkVersion:'24'" -or
            $meta -notcontains "targetSdkVersion:'36'" -or
            !($meta -like "launchable-activity: name='$package.MainActivity'*")) { throw "$abi metadata mismatch" }
        $native = (($meta -like 'native-code:*') -join '').Trim()
        if ($native -ne "native-code: '$($arch -join "' '")'") { throw "$abi unexpected libraries $native" }
        $permissions = aapt dump permissions $file
        if ($permissions | Where-Object { $_ -like 'uses-permission*' -and $_ -ne "uses-permission: name='$package.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'" }) {
            throw "$abi unexpected permission"
        }
        Write-Output "PASS $abi signature, 16 KiB ZIP alignment, ABI set, permissions and launcher"
    }
    $bundle = "$base.aab"
    $check = jarsigner '-J-Duser.language=en' -verify $bundle
    if ($check -notcontains 'jar verified.' -or ($check -match 'unsigned entries|internal inconsistencies')) {
        throw 'AAB signature check failed'
    }
    $signer = (keytool '-J-Duser.language=en' -printcert -jarfile $bundle) -replace ':',''
    if (!($signer -like "*SHA256*$Certificate*")) { throw 'Bundle signer mismatch' }
    java -jar $BundleTool validate "--bundle=$bundle" | Out-Null
    $archive = [IO.Compression.ZipFile]::OpenRead($bundle)
    try {
        foreach ($abi in $abis) {
            foreach ($lib in 'libflutter.so','libapp.so') {
                if (!$archive.GetEntry("base/lib/$abi/$lib")) { throw "Missing $abi $lib" }
            }
        }
        foreach ($n in 1..9) {
            if (!$archive.GetEntry("base/assets/flutter_assets/assets/art/$n.jpg")) { throw "Missing artwork $n" }
        }
    } finally { $archive.Dispose() }
    Write-Output 'PASS signed bundle, bundletool validation, native libraries and offline artwork'
} finally { $env:PATH = $envPath }
