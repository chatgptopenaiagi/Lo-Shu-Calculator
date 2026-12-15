# Windows x64

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/WINDOWS.md) · [Deutsch](de/WINDOWS.md)

## Build

Use Flutter 3.50.2, Visual Studio with Desktop development with C++, a Windows SDK and NSIS. Check `flutter doctor -v`. From the root with Docker available, run

```powershell
./scripts/Build-Windows.ps1 -UseDocker
./scripts/Test-Windows.ps1
```

The runner compiles on Windows. The container runs NSIS 3.09 to create the installer. To use a local NSIS installation omit `-UseDocker` and provide `-Makensis` with the compiler path if needed. The script checks the downloaded PDFium archive, adds the release VC runtime and license texts, and uses the same payload for both packages. [Notices](../THIRD_PARTY_NOTICES.md) list redistribution sources.

## Review

The default test extracts the installer without registering it, unpacks the portable ZIP and compares payloads. Both applications must reach the first frame and complete `--self-test`. For a full install and uninstall test, use `./scripts/Test-Windows.ps1 -TestRegistration` on a clean test account. It checks per-user registration, shortcuts and preservation of an extra file. Avoid an existing installation. No administrator access is required.

The 1.0.0 binaries have no Authenticode signature. Check SHA-256 before use. Windows 11 x64 was exercised. Windows 10 is unverified. [Installation](INSTALLATION.md) · [Verification](VERIFICATION.md)
