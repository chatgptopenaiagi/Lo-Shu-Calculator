# Version 1.0.0 installieren

[Lo Shu Calculator](../../README.de.md)　/　[English](../INSTALLATION.md) · [Română](../ro/INSTALLATION.md) · **Deutsch**

Wähle ein Paket aus der [Veröffentlichung](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/releases/tag/v1.0.0) oder öffne im Gesamtpaket zuerst `README-FIRST.txt`. Die Dateien lassen sich auf ein Gerät ohne Internet kopieren. Vergleiche den SHA-256-Wert mit der entsprechenden Zeile in `SHA256SUMS.txt`. Brich bei Abweichungen ab. Übereinstimmung prüft die Dateiintegrität. Prüfe den Herausgeber des Projekts zusätzlich.

```powershell
Get-FileHash .\Lo-Shu-Calculator-1.0.0-Windows-x64.exe -Algorithm SHA256
```

## Windows x64

Starte `Lo-Shu-Calculator-1.0.0-Windows-x64.exe` zur Installation für das aktuelle Konto. Wähle einen leeren Ordner. Entferne eine vorhandene Version vor einer erneuten Installation über Installierte Apps. Installationsprogramm und Anwendung sind ohne digitale Signatur. Windows kann einen unbekannten Herausgeber melden. Beachte die örtlichen Sicherheitsvorgaben. Getestet wurde Windows 11 x64. Für Windows 10 x64 fehlt noch ein Gerätetest.

Entpacke für die portable Variante die **gesamte** Datei `Lo-Shu-Calculator-1.0.0-Windows-Portable.zip` in einen neuen Ordner. Starte `lo_shu_calculator.exe` neben den DLLs, `data` und `Licenses`. Verschiebe den Ordner nur vollständig. Speichere Berichte außerhalb. Du brauchst weder Administratorrechte noch Python oder das Flutter-SDK.

## Android

Am einfachsten ist `Lo-Shu-Calculator-1.0.0-Android.apk`. Für ein Gerät mit bestätigtem ARM64 kannst du die kleinere Variante `Android-arm64-v8a.apk` wählen. Für ARMv7 und x86_64 gibt es eigene APKs. Installiere nur eine Variante. Das Manifest nennt Android 7.0 (API 24) als Mindestversion. Ein physisches Vivo V50 Lite 5G wurde nicht getestet. Das AAB dient der Paketverarbeitung und lässt sich nicht direkt installieren.

Öffne die APK im Dateimanager. Prüfe die Systemabfrage und die Installationsberechtigung der jeweiligen Quelle. Aktualisierungen benötigen dieselbe Signaturidentität. Bei einem Signaturkonflikt prüfe zuerst die Herkunft der Datei. Entferne eine bestehende Installation nicht, um die Prüfung zu umgehen. Mit den Android Build Tools kannst du `apksigner verify --verbose --print-certs FILE.apk` ausführen.

SHA-256 des Zertifikats · `cafa263bba934d58a01b29e1a559bac42c9b60870e431854321372494f6d9617`

## Linux

Flutter lädt `libGLESv2.so.2` zur Laufzeit. Auch auf einem System mit Desktop-OpenGL kann diese Bibliothek fehlen. Installiere in diesem Fall `libgles2` vor dem ersten Start. Beim DEB-Paket der Version 1.0.0 fehlt der Eintrag in der Abhängigkeitsliste. Unter Ubuntu 24.04 mit funktionierender grafischer Sitzung installiert der folgende Befehl die zum Testen verwendeten Laufzeitbibliotheken.

```sh
sudo apt install libgtk-3-0t64 libegl1 libgl1 libgles2 libgl1-mesa-dri
```

Zielumgebung ist Ubuntu 24.04 mit GTK 3, glibc 2.39 oder kompatibler Version, grafischer Sitzung und funktionierendem OpenGL. Das x86_64-AppImage kann FUSE verwenden. Ohne diese Funktion nutze `APPIMAGE_EXTRACT_AND_RUN=1 ./Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage`. Dieser zweite Weg wurde getestet.

```sh
sha256sum Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage
chmod +x Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage
./Lo-Shu-Calculator-1.0.0-Linux-x86_64.AppImage
```

Lass das entpackte Verzeichnis vollständig. Ersetze bei einem 64-Bit-ARM-Linux `x86_64` durch `arm64`.

```sh
tar -xzf Lo-Shu-Calculator-1.0.0-Linux-x86_64.tar.gz
./Lo-Shu-Calculator-1.0.0-Linux-x86_64/AppRun
```

Auf einem kompatiblen Debian-basierten x64-System ist die Installation mit `sudo apt install libgles2 ./lo-shu-calculator_1.0.0_amd64.deb` möglich. Diese systemweite Installation benötigt Administratorrechte. Stelle Abhängigkeiten vor dem Wechsel in den Offlinebetrieb bereit. Starte `lo-shu-calculator` über das Menü oder Terminal. Mit `sudo apt remove lo-shu-calculator` entfernst du das Paket.

## Python

Verwende Python ab 3.10 in einer virtuellen Umgebung. Führe die Befehle im Verzeichnis der Wheel-Datei aus. Falls der Programmstarter außerhalb des Suchpfads liegt, nutze `python -m lo_shu_calculator` mit denselben Argumenten.

```sh
python -m pip install --no-index --no-deps lo_shu_calculator-1.0.0-py3-none-any.whl
lo-shu verify
lo-shu calculate --date 1990-06-15
```

[Handbuch](USER-GUIDE.md) · [Prüfung](VERIFICATION.md) · [Aus Quellcode erstellen](BUILDING.md)
