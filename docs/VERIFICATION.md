# Verification of version 1.0.0

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/VERIFICATION.md) · [Deutsch](de/VERIFICATION.md)

This page records the scope of local acceptance. [CI runs](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/ci.yml) rebuild the source separately. The [release workflow](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/release.yml) checks the public files. A runner build does not certify every device.

## Mathematical results

* **PASS** · [All 3,652,059 dates](../reports/verification/cross-check.json) from 0001-01-01 through 9999-12-31. Dart outputs the adjusted year, number and weekday for each date. Python checks the stream using Gregorian ordinals, the first 34 days rule, the modulo formula and independent digit roots. The adjusted range includes year zero. The [reference vectors](../shared/test-vectors/annual.json) also cover invalid dates, early centuries, February 3/4 and the supplied year examples.
* **PASS** · 838 signed year and offset pairs shared between engines, up to 10,000 digits, plus generated properties, all annual boundaries and eight square symmetries. The integer domain is infinite and was sampled. Both engines separately checked a negative million-digit input and returned 2. [Timing samples](../reports/benchmarks/decimal.json) measure the in-memory modular pass after two warm-ups. They exclude parsing of dates, startup, I/O and UI rendering.
* **PASS** · 145 Python tests and 22 Flutter tests. Checks include completeness of 27 localized profiles, placeholders, assistive labels, contrast, keyboard order, enlarged text, narrow and landscape views, coincident markers, language changes, year pagination and report formats. This is automated accessibility coverage, with a full screen-reader review still outstanding.

## Packages and output

* **PASS** · [30 reports in 6 formats](../reports/verification/exports.json), 180 files, 90 A4 PDF pages and 6 JSON/CSV year tables. Independent readers check text, images, embedded fonts, margins, schemas, spreadsheet guards and long year strings. Selected PDF and DOCX samples also received visual inspection. DOCX line breaks vary by editor.
* **PASS** · [Platform evidence](../reports/verification/platforms.json) identifies the exact 13 files checked. Windows 11 x64 installer registration, uninstall preserving an extra file and portable startup passed. Both distributions ran the built-in desktop test. The wheel installed offline in a fresh Python 3.13 environment. The build derived it from the sdist.
* **PASS** · Ubuntu 24.04 in isolated containers. Both tar distributions started under Xvfb with networking off. ARM64 ran under QEMU. The x86_64 DEB was installed in a disposable container. The AppImage used extract-and-run. Linux print-to-file and saving a PDF to share produced readable reports.
* **PASS** · All four APKs and the AAB had the expected signer. Android 17 emulator tests covered the universal APK, x86_64 APK, translated arm64-v8a APK and an installation generated from the AAB. Android 11 covered translated armeabi-v7a. The Android file picker saved a DOCX. Print preview and the share chooser opened.
* **PARTIAL** · Print and share were exercised up to the system interfaces. **SKIPPED** · No report was sent to an external recipient or physical printer. **UNVERIFIED** · Windows 10, physical Android devices including Vivo V50 Lite 5G, the supplied ARM packages on native hardware, ordinary FUSE mounting and other Linux distributions. Windows files are unsigned.

## Reproduce

Follow [Build from source](BUILDING.md). Use the platform commands only for the corresponding prepared builds. See [Linux](LINUX.md) for the architecture-specific launch commands and [Release](RELEASE.md) for checksum verification.

```powershell
./scripts/Test-All.ps1 -CaptureScreens
python scripts/benchmark.py
./scripts/Build-Python.ps1
./scripts/Test-Windows.ps1
./scripts/Test-Android.ps1 -BundleTool .work/bundletool.jar
```

[Interface captures](../screenshots/) use synthetic data. Report any mismatch with the version, platform, expected outcome and a minimal fictional example.
