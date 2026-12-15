# Working on Lo Shu Calculator

## Before editing

Read the user's current scope, inspect `git status --short --branch` and identify uncommitted changes. Preserve unrelated work, SDKs, AVDs and accounts. Use a project virtual environment. Never change Anaconda base. Do not follow junctions out of local tool directories during cleanup. Keep development installs, caches, captures with private information, reports from real people and signing credentials outside the Git index. The test corpus is synthetic.

## Source of truth

* `app/` contains Flutter runners for Android, Windows and Linux. Start in `app/lib/main.dart`. Keep ephemeral state in `core/session.dart`, I/O in `services/` and export logic in `reports/`. Fonts, illustrations and math work offline. Avoid analytics, external asset fetches, account requirements and automatic persistence.
* `shared/lo_shu_data/` is the only content catalog for the two implementations. Preserve stable identifiers and placeholders. Edit `en`, `ro` and `de` together. Check the three READMEs and `docs/`. Schema changes need a documented version and migration path.
* `python/src/lo_shu_calculator/` is a dependency-free runtime. The root `pyproject.toml` packages it together with the catalog. Keep Python and Dart calculations independent. Never call one engine from the other to satisfy an agreement test.

## Mathematical contract

Use Gregorian dates 0001-01-01 through 9999-12-31. January 1 through February 3 use the previous year, including adjusted year zero. No timestamp conversion. A future date receives a hypothetical label. For a signed decimal integer Y, `N(Y) = 1 + ((1 - Y) mod 9)` with nonnegative residue. A separate path must subtract the signed digit root from 11 and reduce repeatedly. Preserve `N(Y + 9k) = N(Y)` for every integral k. Never cast years to floating point, limit civil dates to modern years or require full-range materialization.

Preserve the traditional square `4 9 2 / 3 5 7 / 8 1 6`, sum 45, mean and center 5, eight line sums of 15, opposite sum 10 and all eight symmetries. Label transformed views. Do not infer personality, health, compatibility or outcomes from mathematical identities. Retain the localized scientific disclaimer.

## Reproduce changes

Use Flutter 3.50.2, Python 3.13 in a virtual environment and PowerShell 7.3+. See [Build instructions](docs/BUILDING.md). From the root with the environment active run

```powershell
python -m pip install -r requirements-dev.txt
./scripts/Test-All.ps1 -CaptureScreens
./scripts/Build-Python.ps1
python scripts/audit.py
```

Run the corresponding `Build-` and `Test-` platform scripts after native, asset or application changes. Inspect phone and desktop layouts, language switching, report previews and the keyboard path. Never mark a skipped test as passed. Review any change to `reports/verification/` against independently produced evidence.

### Android on the development workstation

Before installing SDK components, check `%USERPROFILE%\.codex\instruments\android-sdk.json` if available. Revalidate `Get-Command sdkmanager,avdmanager,adb,emulator`, `android info sdk` on hosts with the Android CLI and package `source.properties`. Prefer the selected SDK, `ANDROID_HOME`, Command-line Tools 24.0, Platform Tools 37.0.3 and Build Tools 36.0.0. Use the wrapper, project NDK 30.0.16248370 and JDK 21 for this Flutter version. Do not replace existing AVDs, downgrade tools or deploy to phones without authorization. Use a dedicated test emulator by explicit serial. See [Android](docs/ANDROID.md).

## Publication

Review licenses, Git history, staged paths, diffs, rendered screenshots and all package contents. Do not stage `dist/` or `.work/`. Record artifact hashes only after testing those bytes. Sign Android updates with the original identity outside the checkout. Follow [the release checklist](docs/RELEASE.md) and obtain explicit authority for publication. Never publish to a registry implicitly.
