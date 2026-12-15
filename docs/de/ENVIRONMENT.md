# Entwicklungsumgebung

[Lo Shu Calculator](../../README.de.md)　/　[English](../ENVIRONMENT.md) · [Română](../ro/ENVIRONMENT.md) · **Deutsch**

[Bestandsaufnahme](../../reports/environment-discovery.json) · 15. Dezember 2026. Das lokale Verzeichnis war leer. GitHub bestätigte die Anmeldung als `chatgptopenaiagi`. Die erste Repository-Abfrage ergab 404. Die [Aktionsübersicht](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions) zeigt die externen Prüfungen. Rechnername, Profilpfad, Zugangsdaten und Gerätekennungen sind ausgeschlossen.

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

¹ Freier Platz auf dem Arbeitslaufwerk zu Beginn der Prüfung. Die Angaben beschreiben die Entwicklungsumgebung. Die Systemanforderungen stehen unter [Installation](INSTALLATION.md).

Der Bau lief in einer eigenen Python-Umgebung. Der Standardinterpreter 3.15, weitere Python-Installationen, die Anaconda-Basis und unabhängige Prozesse blieben erhalten. Die .NET-SDKs, Rust, Cargo und die eigenständige Gradle-Installation wurden lediglich erfasst. Für Android kam der Gradle-Wrapper des Projekts zum Einsatz. Paketdaten bestätigten die Revision der Kommandozeilenwerkzeuge unabhängig von der Android-CLI-Version. Das Projekt nutzte installierte Komponenten und speicherte Plattform 34 und das API-30-Systemabbild separat. WHPX führte eigene x86_64-Emulatoren aus. Vorhandene AVDs und Telefone blieben unberührt.

Docker führte die Linux-Werkzeuge mit ARM64-Emulation sowie NSIS aus. Die [Prüfung](VERIFICATION.md) unterscheidet Bestandsaufnahme, Kompilierung und Laufzeittests.
