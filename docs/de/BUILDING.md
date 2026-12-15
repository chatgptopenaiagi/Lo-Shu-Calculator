# Aus dem Quellcode bauen

[Lo Shu Calculator](../../README.de.md)　/　[English](../BUILDING.md) · [Română](../ro/BUILDING.md) · **Deutsch**

Verwende das Repository oder entpacke das gesamte Quellarchiv. Führe Befehle im Projektstamm aus, sofern kein anderer Ordner angegeben ist. Verwende Python 3.13, PowerShell 7.3+, Git, Flutter 3.50.2 mit Dart 3.14.2 und die nativen Werkzeuge der Zielplattform. Die [Umgebung](ENVIRONMENT.md) nennt die geprüften Versionen. Beim Einrichten werden Abhängigkeiten heruntergeladen. Die fertige App rechnet offline.

## Vorbereiten und testen

In PowerShell unter Windows mit ausgewähltem Python 3.13

```powershell
python -m venv .venv
./.venv/Scripts/Activate.ps1
python -m pip install -r requirements-dev.txt
flutter --version
flutter doctor -v
./scripts/Test-All.ps1
./scripts/Build-Python.ps1
```

Verwende unter Linux `python3.13 -m venv .venv` und `source .venv/bin/activate` in Bash. Starte jede PowerShell-Datei mit `pwsh -File`. Der Python-Bau nutzt die aktive Umgebung und erstellt aus dem Quellpaket ein Wheel. Ein Test installiert dieses Wheel ohne Paketindex in einer eigenen temporären Umgebung. Virtuelle Umgebungen gehören jeweils auf den Rechner, der sie erstellt hat.

## Anwendung starten

```sh
cd app
flutter pub get --enforce-lockfile
flutter devices
flutter run -d windows
```

Ersetze `windows` durch `linux` oder die ID eines zugelassenen Testemulators. Behalte `app/pubspec.lock` und den relativen Pfad zu `shared/` bei. Für Rechentests führe `python -m pytest -q` im Projektstamm und `flutter test test/annual_test.dart` in `app/` aus.

## Native Pakete

* [Windows](WINDOWS.md) erklärt Programmstart, lokale Bibliotheken, NSIS und das portable ZIP.
* [Android](ANDROID.md) beschreibt SDK, Signatur und gesonderte Emulatorprüfung.
* [Linux](LINUX.md) dokumentiert den Bau mit Docker für die jeweilige Architektur, Archive, Debian-Paket und AppImage-Laufzeit.

Auf einem vorbereiteten Windows-System mit Docker, vorhandener Signaturidentität und bundletool führt `./scripts/Build-All.ps1 -BundleTool .work/bundletool.jar` die einzelnen Skripte aus. Lokale Pakete liegen danach unter `dist/`. Geräteinstallation und Veröffentlichung erfolgen separat. [Architektur](ARCHITECTURE.md) · [Prüfung](VERIFICATION.md) · [Veröffentlichung](RELEASE.md)
