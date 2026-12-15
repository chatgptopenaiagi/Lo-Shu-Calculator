# Build from source

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/BUILDING.md) · [Deutsch](de/BUILDING.md)

Use the repository or extract the entire source ZIP. Run commands at its root unless shown otherwise. Choose Python 3.13, PowerShell 7.3+, Git, Flutter 3.50.2 with Dart 3.14.2 and a native toolchain for the target. [Environment](ENVIRONMENT.md) lists the versions exercised. Initial setup retrieves dependencies over the network. A finished calculation requires no connection.

## Prepare and test

In PowerShell on Windows with Python 3.13 selected, run

```powershell
python -m venv .venv
./.venv/Scripts/Activate.ps1
python -m pip install -r requirements-dev.txt
flutter --version
flutter doctor -v
./scripts/Test-All.ps1
./scripts/Build-Python.ps1
```

On Linux use `python3.13 -m venv .venv` and `source .venv/bin/activate` in Bash. Invoke each PowerShell file with `pwsh -File`. The Python build uses the active environment and constructs a wheel from the source distribution. Its smoke test installs the wheel into a separate temporary environment without a package index. Do not copy virtual environments between machines.

## Run the application

```sh
cd app
flutter pub get --enforce-lockfile
flutter devices
flutter run -d windows
```

Replace `windows` with `linux` or the ID of an authorized test emulator. Preserve `app/pubspec.lock` and the relative path to `shared/`. To run the numerical tests alone, use `python -m pytest -q` at the root and `flutter test test/annual_test.dart` inside `app/`.

## Native packages

* [Windows](WINDOWS.md) covers the runner, app-local dependencies, NSIS and the portable ZIP.
* [Android](ANDROID.md) covers the SDK, signing and separate emulator verification.
* [Linux](LINUX.md) covers target-specific Docker builds, archives, Debian packaging and AppImage runtime inputs.

On a prepared Windows host with Docker, the existing signing identity and bundletool, `./scripts/Build-All.ps1 -BundleTool .work/bundletool.jar` runs the component scripts. It writes local packages in `dist/`. It leaves device deployment and publication to the operator. [Architecture](ARCHITECTURE.md) · [Verification](VERIFICATION.md) · [Release](RELEASE.md)
