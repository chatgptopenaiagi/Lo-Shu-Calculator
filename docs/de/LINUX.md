# Linux-Pakete

[Lo Shu Calculator](../../README.de.md)　/　[English](../LINUX.md) · [Română](../ro/LINUX.md) · **Deutsch**

Die Flutter-Engine lädt OpenGL ES dynamisch. Fehlt diese Bibliothek, kann die Anwendung abbrechen, obwohl `ldd` alle direkt eingebundenen Bibliotheken findet. Das Archiv für v1.0.0 benötigt dieselben Grafikbibliotheken wie spätere Builds. Die [Installationsanleitung](INSTALLATION.md) enthält den Ubuntu-Befehl. Die automatisierten Tests prüfen die Abhängigkeiten neu erstellter Debian-Pakete und laden die Bibliothek auf den Systemen für die Downloadprüfung.

## Zwei Wege zum Paket

Verwende die PowerShell-Befehle auf einem Docker-System mit der gewünschten Architektur. Das Projektabbild basiert auf Ubuntu 24.04, installiert die Werkzeuge und prüft die Git-Revision von Flutter. Alternativ kannst du die Bash-Befehle in einer vorbereiteten Linux-Umgebung auf der Zielarchitektur ausführen. Die Pakete stehen im [Containerrezept](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/blob/main/scripts/linux.Dockerfile).

```powershell
./scripts/Build-Linux.ps1 -Architecture amd64
./scripts/Build-Linux.ps1 -Architecture arm64
```

```sh
bash scripts/Build-Linux.sh dist
bash scripts/Test-Linux.sh dist "$PWD/.work/screen"
```

Das Skript kopiert die nötigen Dateien in ein temporäres Verzeichnis, kompiliert Flutter für die Host-CPU, prüft die PDFium-Prüfsumme und stellt die Bibliotheken zusammen. Starte beide entpackten tar-Pakete über `AppRun`, damit die lokalen Bibliotheken und das Programmsymbol gefunden werden. Für x86_64 entstehen zusätzlich ein Debian-Paket und ein AppImage des Typs 2. GTK 3, glibc und Grafikunterstützung stellt das System bereit.

## Eingaben und Tests

Die Laufzeitdatei stammt von einer veränderlichen Upstream-Markierung mit festgelegter SHA-256-Prüfsumme. Ändert sich die Datei dort, verwende eine archivierte, geprüfte Kopie von `runtime-x86_64` und der weiteren Dateien unter `LO_SHU_INPUTS` oder übergebe `-Inputs` an PowerShell. Die Namen und Prüfsummen stehen im [Bauskript](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/blob/main/scripts/Build-Linux.sh). Überspringe die Prüfung nicht. Unter `Licenses/AppImage` enthält das AppImage die zugehörigen Quellen und Lizenzen.

`Test-Linux.sh` nutzt Xvfb und Software-OpenGL, prüft das erste Bild und startet das Programm regulär. Das PowerShell-Skript prüft ohne Netzwerk und installiert das DEB in einem temporären Container. Der Host bleibt unverändert. Außerhalb des Containers entpackt der Test das DEB. Der AppImage-Test verwendet `APPIMAGE_EXTRACT_AND_RUN=1`. Gib in Linux für Bildschirmaufnahmen ein absolutes Ausgabeverzeichnis an. [Installation](INSTALLATION.md) · [Prüfumfang](VERIFICATION.md)
