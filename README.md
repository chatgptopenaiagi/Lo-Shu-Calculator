<div align="center">

<img src="app/assets/icons/logo.png" width="92" alt="Lo Shu">


# Lo Shu Calculator

**An offline guide to Nine Star Ki, the Lo Shu square and the arithmetic of repeating years.**

[English](README.md) · [Română](README.ro.md) · [Deutsch](README.de.md)

[![GitHub Release](https://img.shields.io/github/v/release/chatgptopenaiagi/Lo-Shu-Calculator)](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/tag/v1.0.0) [![Verification](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/ci.yml) [![MIT](https://img.shields.io/badge/license-MIT-305369)](LICENSE)

**[Windows x64](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Windows-x64.exe)　·　[Android APK](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Android.apk)　·　[Linux AppImage](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage)　·　[Python](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/lo_shu_calculator-1.0.0-py3-none-any.whl)　·　[Full package](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Full-Package.zip)**

<img src="screenshots/home-en.png" width="1040" alt="Discover your Nine Star Ki number">

</div>

## Downloads · v1.0.0

| Platform | Downloads | What was checked |
|---|---|---|
| Windows x64 | [Installer](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Windows-x64.exe) · [Portable ZIP](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Windows-Portable.zip) | Windows 11 x64. Installer and ZIP launched. Unsigned. Windows 10 untested. |
| Android | [APK](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Android.apk) · [ARM64](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Android-arm64-v8a.apk) · [ARMv7](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Android-armeabi-v7a.apk) · [x86_64](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Android-x86_64.apk) · [AAB](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Android.aab) | Signed. Android 11 and 17 emulators, including ARM translation. Physical devices untested. |
| Linux x86_64 | [AppImage](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage) · [tar.gz](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Linux-x86_64.tar.gz) · [deb](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/lo-shu-calculator_1.0.0_amd64.deb) | Ubuntu 24.04 in a container. AppImage tested in extract-and-run mode. |
| Linux ARM64 | [tar.gz](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Linux-arm64.tar.gz) | Ubuntu 24.04 under emulation. |
| Python ≥ 3.10 | [wheel](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/lo_shu_calculator-1.0.0-py3-none-any.whl) · [sdist](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/lo_shu_calculator-1.0.0.tar.gz) | Clean, offline wheel install on Python 3.13. |

**Linux** · The v1.0.0 Linux packages need GTK 3 and OpenGL ES. On Ubuntu 24.04, install `libgles2` if it is missing. The original DEB leaves this dependency implicit.

[Full package](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Full-Package.zip) · [Source](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Source.zip) · [Documentation](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/Lo-Shu-Calculator-1.0.0-Documentation.zip) · [SHA-256](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/SHA256SUMS.txt) · [Build report](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/BUILD-VERIFICATION.json) · [Release notes](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/RELEASE-NOTES.md)

Check the file against [`SHA256SUMS.txt`](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/download/v1.0.0/SHA256SUMS.txt).

## A first calculation

1. Open a package for your system. On Windows, run the installer or extract the entire portable ZIP. On Android, start with the universal APK. On Linux, make the AppImage executable and run it.
2. Enter **4 February 2001**. Leave the name blank or choose a display name. Select **Calculate** to see **8 · Mountain**. Open the calculation steps, then try **3 February**. The adjusted year becomes **2000**, giving **9 · Fire**.
3. Switch between English, Romanian and German at any time. Save a PDF, DOCX, self-contained HTML page, TXT, JSON or CSV. Preview the report before printing.

The examples below use fictional records.

<p align="center">
<img src="screenshots/android-mountain-ro.png" width="29%" alt="Profilul tău Nine Star Ki">
<img src="screenshots/android-fire-de.png" width="29%" alt="Dein Nine-Star-Ki-Profil">
<img src="screenshots/android-print.png" width="29%" alt="Print preview">
</p>

## One rule, nine results

```text
N(Y) = 1 + ((1 - Y) mod 9)
N(Y + 9k) = N(Y)
```

**Calendar dates** span the proleptic Gregorian years 1–9999. Through February 3, subtract one from the civil year before calculating. January 1 of year 1 therefore uses year 0 and returns 2. February 4 is a fixed approximation. Future dates appear as hypothetical examples.

**Year explorer** accepts signed decimal integers, including zero and years with thousands of digits. In astronomical numbering, 0 corresponds to 1 BCE. The arithmetic extends indefinitely in both directions within available resources. Try Y = −1000 and k = 1000. Both −1000 and 8000 yield 3. Compare periods, filter by number and export a page without materializing the entire interval.

Both implementations agreed on all [3,652,059 calendar dates](reports/verification/cross-check.json). Large signed integers were sampled separately.

## Lo Shu square · Five elements

```text
4  9  2
3  5  7
8  1  6
```

Select a row, column or diagonal. Each totals 15. Opposite cells add to 10 and the center is 5. Rotate or reflect the square to explore eight arrangements. The traditional view puts south at the top. The Earth diagonal joins 8, 5 and 2. Three out of nine describes the categories in the square, with no inference about the population.

In **Compare people**, try 3 March 1992, 20 June 1998 and 4 February 2001. Their numbers are 8, 2 and 8. Two markers share one square. The sum is 18 and the mean is 6. These are arithmetic observations. The app assigns no compatibility scores.

<p align="center">
<img src="screenshots/square-en.png" width="49%" alt="Lo Shu square">
<img src="screenshots/elements-de.png" width="49%" alt="Fünf Elemente">
</p>

## Explore nine numbers

These portraits are original interpretations of traditional symbols. Use the questions as prompts and keep only what feels useful.

| Number | Symbol | Archetype | Element | Direction |
|---|---|---|---|---|
| 1 | ☵ Water | The Quiet Builder | Water | North |
| 2 | ☷ Earth | The Mother | Earth | Southwest |
| 3 | ☳ Thunder | The Initiator | Wood | East |
| 4 | ☴ Wind | The Organizer | Wood | Southeast |
| 5 | ◎ Center | The Person of Extremes | Earth | Center |
| 6 | ☰ Heaven | The Leader | Metal | Northwest |
| 7 | ☱ Lake | The Charmer | Metal | West |
| 8 | ☶ Mountain | The Late Bloomer | Earth | Northeast |
| 9 | ☲ Fire | The Illuminator | Fire | South |

<details><summary>Explore nine numbers</summary>

<img src="screenshots/gallery-en.png" width="990" alt="Explore nine numbers">

</details>

## Python

Install the downloaded wheel in a virtual environment using `python -m pip install --no-index lo_shu_calculator-1.0.0-py3-none-any.whl`. The package uses only the standard library at runtime.

```python
from datetime import date
from lo_shu_calculator import calculate, calculate_year, get_profile

number = calculate(date(1990, 6, 15))  # 1
print(get_profile(number, language="en")["name"])
print(calculate_year("-123456789012345678901234567890"))  # 2
```

```shell
lo-shu calculate --date 0001-02-04 --language en
lo-shu year -500 --format json
lo-shu range --start -1000 --end 1000 --number 3 --limit 12
```

## Privacy and interpretation

Names and dates stay in session memory. No account, analytics, ads or automatic uploads. **Clear all personal data** clears the current session. Exported files, print jobs and copies made by other apps remain under your control.

> Nine Star Ki is a traditional symbolic system. Its mathematical structure can be verified, while its personality interpretations have not been scientifically established as reliable predictions of individual behavior or destiny. This application is intended for education, cultural exploration and personal reflection.

## Build and test

```shell
python -m pip install -r requirements-dev.txt
pwsh -File scripts/Test-All.ps1
cd app
flutter run -d windows
```

Use Flutter 3.50.2, a Python 3.13 virtual environment and PowerShell 7.3 or later for this development example. Replace `windows` with `linux` or the chosen Android emulator ID. The build downloads tools and dependencies. Installed calculations run offline.

[Installation](docs/INSTALLATION.md) · [User guide](docs/USER-GUIDE.md) · [Mathematics](docs/MATHEMATICS.md) · [Python API](docs/PYTHON.md) · [Build instructions](docs/BUILDING.md) · [Verification](docs/VERIFICATION.md) · [Sources](docs/REFERENCES.md)

[Contribute](CONTRIBUTING.md) · [Privacy](PRIVACY.md) · [MIT](LICENSE) · [Third-party licenses](THIRD_PARTY_NOTICES.md) · [Changelog](CHANGELOG.md)

## Roadmap

Next priorities are testing on physical ARM devices and Windows 10, broader assistive technology reviews and more translations. New mathematical explorations should keep the annual rule independently testable.

---

> Human imagination sets direction.<br>
> Mathematics reveals structure.<br>
> Technology makes exploration accessible.

**REVEALING INFINITY — EXCELSIOR! ♾️**
