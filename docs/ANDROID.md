# Android build and signing

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/ANDROID.md) · [Deutsch](de/ANDROID.md)

## Configuration

Package `io.github.chatgptopenaiagi.lo_shu_calculator` · version 1.0.0, code 1 · minimum API 24 · target 36. Use JDK 21, the Flutter-managed Gradle wrapper, NDK 30.0.16248370 and Build Tools 36.0.0 in the SDK selected by `ANDROID_HOME`. Check installed revisions before adding components. The project used platform 36 and a plugin also needed platform 34. Running `flutter build apk --release` in `app/` without signing variables builds an unsigned test artifact. CI has no production signing material.

## Sign an update on Windows

Use the original Windows account and the existing signing identity. Put [bundletool-all-1.18.3.jar](https://github.com/google/bundletool/releases/tag/1.18.3) at `.work/bundletool.jar`. The test verifies its SHA-256 before use. From the project root run

```powershell
./scripts/Build-Android.ps1
./scripts/Test-Android.ps1 -BundleTool .work/bundletool.jar
```

The helper reads a PKCS#12 file and a Windows DPAPI-protected password from `%LOCALAPPDATA%\LoShuCalculator\Signing` outside the checkout. The certificate is self-signed, RSA 4096. Preserve encrypted recovery copies of the key and password separately. A DPAPI file alone is insufficient for migration to another account. Plan and test recovery on the original account before changing the machine or profile. Never log the password or commit signing files.

For a new independent application only, choose a distinct identifier and use `-CreateKey` once in a new private directory via `-SigningDirectory`. Supply its public fingerprint to the test with `-Certificate`. For an update, keep the same application ID, increment the build number and retain [signing continuity](https://developer.android.com/studio/publish/app-signing). Replacing the key breaks ordinary direct-install updates.

**Public certificate SHA-256** · `cafa263bba934d58a01b29e1a559bac42c9b60870e431854321372494f6d9617`

## Inspect and test

```sh
apksigner verify --verbose --print-certs FILE.apk
zipalign -c -P 16 4 FILE.apk
jarsigner -verify FILE.aab
java -jar .work/bundletool.jar validate --bundle=FILE.aab
```

The signed release includes a universal APK and three alternatives, arm64-v8a, armeabi-v7a and x86_64. The [AAB](https://developer.android.com/tools/bundletool) must be converted to an APK set. Test every variant on an authorized clean emulator, including a bundle-derived installation. Select the serial explicitly. Never overwrite another installation to test a signature. Check the February boundary, offline behavior, file creation, print preview and share chooser. [Results and limits](VERIFICATION.md) · [Installation](INSTALLATION.md)
