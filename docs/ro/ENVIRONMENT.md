# Mediul de dezvoltare

[Lo Shu Calculator](../../README.ro.md)　/　[English](../ENVIRONMENT.md) · **Română** · [Deutsch](../de/ENVIRONMENT.md)

[Inventar](../../reports/environment-discovery.json) · 15 decembrie 2026. Dosarul local era gol. GitHub a acceptat autentificarea ca `chatgptopenaiagi`, iar verificarea inițială a depozitului a returnat 404. Vezi [istoricul execuțiilor](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions) pentru verificările la distanță. Numele calculatorului, calea profilului local, secretele și identificatorii dispozitivelor sunt excluse.

| | |
|---|---|
| Windows | 11 Pro Insider Preview 10.0.29716.1013 x64 · 6C/12T · 63.4 GiB RAM · 212.4 GiB¹ |
| PowerShell · Git · gh | 7.7.1 · 2.56.1.windows.1 · 2.106.1 |
| CPython · uv · pip | 3.13.18 · 0.13.13 · 26.3.1 |
| setuptools · wheel · build | 84.2.1 · 0.48.0 · 1.6.1 |
| pytest · Hypothesis · Ruff | 9.2.0 · 6.175.0 · 0.17.7 |
| Flutter · Dart · material_ui | 3.50.2 · 3.14.2 · 1.14.0 |
| Visual Studio · MSVC · SDK | 18.13.1 · 14.52.37025 · 10.0.26100.0 |
| CMake · Ninja · NSIS | 4.3.1-msvc1 · 1.13.2 · 3.09 |
| Temurin · Gradle · AGP · Kotlin | 21.0.13.1 · 9.5.0 · 9.3.1 · 2.4.20 |
| Android SDK · NDK · CMake | 36 · 30.0.16248370 · 4.1.2 |
| Command-line Tools · Platform Tools · Build Tools | 24.0 · 37.0.3 · 36.0.0 |
| Emulator · ADB · apksigner · bundletool | 37.3.10 · 1.0.41 · 0.9 · 1.18.3 |
| Docker · WSL2 | 29.10.2 · docker-desktop · Ubuntu 24.04 amd64 / arm64 |

¹ Spațiu liber pe volumul de lucru la începutul inventarierii. Tabelul descrie mediul de dezvoltare. Cerințele pentru utilizatori sunt în [Instalare](INSTALLATION.md).

Compilarea a folosit un mediu Python separat. Interpretorul implicit 3.15, celelalte instalări Python, mediul de bază Anaconda și procesele independente au fost păstrate. SDK-urile .NET, Rust, Cargo și instalarea separată Gradle au fost doar inventariate. Compilarea Android a folosit versiunea Gradle a proiectului. Metadatele pachetului au confirmat versiunea uneltelor independent de versiunea Android CLI. Proiectul a refolosit componentele instalate și a stocat separat platforma 34 și imaginea API 30. WHPX a rulat emulatoare x86_64 dedicate. Nu s-au folosit telefoane sau dispozitive virtuale preexistente.

Docker a rulat uneltele Linux cu emulare pentru ARM64 și a construit programul de instalare prin NSIS. [Verificarea](VERIFICATION.md) distinge inventarierea, compilarea și testele de funcționare.
