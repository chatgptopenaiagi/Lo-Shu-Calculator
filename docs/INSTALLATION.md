# Install version 1.0.0

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/INSTALLATION.md) · [Deutsch](de/INSTALLATION.md)

Choose one build from [the release](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/tag/v1.0.0) or start with `README-FIRST.txt` in the full package. Copy it to an offline device if needed. Compare the SHA-256 digest with the line in `SHA256SUMS.txt`. Stop on a mismatch. A matching hash checks file integrity. Confirm the repository owner separately.

```powershell
Get-FileHash .\Lo-Shu-Calculator-1.0.0-Windows-x64.exe -Algorithm SHA256
```

## Windows x64

Run `Lo-Shu-Calculator-1.0.0-Windows-x64.exe` for a per-user installation. Choose an empty directory. Use Installed apps for removal before reinstalling. The installer and runner are unsigned. Windows can display an unknown-publisher warning. Follow local security policy. Windows 11 x64 was tested. Windows 10 x64 is a target that still needs a device test.

For portable use, extract **all** of `Lo-Shu-Calculator-1.0.0-Windows-Portable.zip` into a fresh directory. Launch `lo_shu_calculator.exe` alongside its DLLs, `data` and `Licenses`. The folder can be moved as a unit. Save reports outside it. No administrator access, Python or Flutter SDK is needed.

## Android

The universal `Lo-Shu-Calculator-1.0.0-Android.apk` is the simplest choice. For a known ARM64 device choose the smaller `Android-arm64-v8a.apk` variant. The ARMv7 and x86_64 APKs are alternatives for matching ABIs. Install only one variant. Android 7.0 (API 24) is the manifest minimum. The Vivo V50 Lite 5G has no physical test result. The AAB is for bundle tooling, not direct installation.

Open the APK through your file manager. Review the system prompt and any per-source installation permission. Keep the same signing identity for updates. If Android reports a conflicting signature, stop and check the package origin. Do not remove an existing installation merely to bypass this check. With Android Build Tools use `apksigner verify --verbose --print-certs FILE.apk`.

Certificate SHA-256 · `cafa263bba934d58a01b29e1a559bac42c9b60870e431854321372494f6d9617`

## Linux

Flutter loads `libGLESv2.so.2` at runtime. A system with desktop OpenGL can still lack this library. If it is missing, install `libgles2` before launching any Linux package. The v1.0.0 DEB does not list it in its dependency metadata. On Ubuntu 24.04 with a working graphical session, the following command supplies the runtime libraries used for testing.

```sh
sudo apt install libgtk-3-0t64 libegl1 libgl1 libgles2 libgl1-mesa-dri
```

The packages target Ubuntu 24.04 with GTK 3, glibc 2.39 or compatible, a graphical session and working OpenGL. The x86_64 AppImage can use the host FUSE support. In a session without that facility, use `APPIMAGE_EXTRACT_AND_RUN=1 ./Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage`. This second path was tested.

```sh
sha256sum Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage
chmod +x Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage
./Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage
```

For the unpacked variant, keep the directory intact. Substitute `arm64` for `x86_64` on 64-bit ARM Linux.

```sh
tar -xzf Lo-Shu-Calculator-1.0.0-Linux-x86_64.tar.gz
./Lo-Shu-Calculator-1.0.0-Linux-x86_64/AppRun
```

On a compatible Debian-family x64 system you can instead install the local package with `sudo apt install libgles2 ./lo-shu-calculator_1.0.0_amd64.deb`. System installation requires administrator authorization. Make dependencies available before going offline. Start `lo-shu-calculator` from the menu or terminal. Remove the package with `sudo apt remove lo-shu-calculator`.

## Python

Use Python 3.10 or later in a virtual environment. From the directory containing the wheel run the commands below. If the launcher is outside PATH, use `python -m lo_shu_calculator` followed by the same arguments.

```sh
python -m pip install --no-index --no-deps lo_shu_calculator-1.0.0-py3-none-any.whl
lo-shu verify
lo-shu calculate --date 1990-06-15
```

[User guide](USER-GUIDE.md) · [Verification](VERIFICATION.md) · [Build from source](BUILDING.md)
