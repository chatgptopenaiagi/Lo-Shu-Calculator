# Linux packaging

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/LINUX.md) · [Deutsch](de/LINUX.md)

The Flutter engine loads OpenGL ES dynamically. Its absence can cause an abort even if `ldd` finds every directly linked library. The v1.0.0 archive needs the same graphics libraries as later builds. The [installation guide](INSTALLATION.md) includes the command for Ubuntu. CI checks the dependency field of newly built Debian packages and loads the library on the download runners.

## Two build paths

Use the PowerShell commands on a Docker host with the required architecture available. The project image starts from Ubuntu 24.04, installs the toolchain and checks the Flutter Git revision. Alternatively, run the Bash commands on the target architecture in a prepared Linux environment. See [the container recipe](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/blob/main/scripts/linux.Dockerfile) for packages.

```powershell
./scripts/Build-Linux.ps1 -Architecture amd64
./scripts/Build-Linux.ps1 -Architecture arm64
```

```sh
bash scripts/Build-Linux.sh dist
bash scripts/Test-Linux.sh dist "$PWD/.work/screen"
```

The script copies just the application inputs to a temporary directory, builds Flutter for the host CPU, checks the PDFium hash and collects the release libraries. Start either tar distribution with `AppRun` to put those libraries and the desktop icon on the search path. The x86_64 build also makes a Debian package and a Type 2 AppImage. GTK 3, glibc and graphics support are system dependencies.

## Input verification and tests

The runtime download uses a moving upstream tag with a fixed SHA-256. If upstream changes, use an archived, reviewed `runtime-x86_64` and related inputs in `LO_SHU_INPUTS` or pass `-Inputs` to PowerShell. Use the filenames and digests in [the build script](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/blob/main/scripts/Build-Linux.sh). Never skip the check. The AppImage includes matching source and license materials under `Licenses/AppImage`.

`Test-Linux.sh` uses Xvfb, software OpenGL, a first-frame test and an ordinary launch. The PowerShell wrapper runs the checks without networking, installs the DEB inside a disposable container and keeps the host untouched. Outside that container the test extracts the DEB. The AppImage test uses `APPIMAGE_EXTRACT_AND_RUN=1`. For a captured startup use an absolute output directory on Linux. [Installation](INSTALLATION.md) · [Test scope](VERIFICATION.md)
