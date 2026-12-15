# Windows x64

[Lo Shu Calculator](../../README.de.md)　/　[English](../WINDOWS.md) · [Română](../ro/WINDOWS.md) · **Deutsch**

## Erstellen

Verwende Flutter 3.50.2, Visual Studio mit Desktopentwicklung in C++, ein Windows-SDK und NSIS. Prüfe `flutter doctor -v`. Führe im Projektstamm mit verfügbarem Docker folgende Befehle aus

```powershell
./scripts/Build-Windows.ps1 -UseDocker
./scripts/Test-Windows.ps1
```

Das Programm wird unter Windows kompiliert. Der Container erstellt das Installationsprogramm mit NSIS 3.09. Für eine lokale NSIS-Installation lasse `-UseDocker` weg und gib bei Bedarf den Compilerpfad mit `-Makensis` an. Das Skript prüft das geladene PDFium-Archiv, ergänzt die VC-Laufzeit und Lizenztexte und nutzt dieselben Programmdateien für beide Pakete. Die [Lizenzhinweise](../../THIRD_PARTY_NOTICES.md) nennen die Quellen.

## Prüfen

Der Standardtest entpackt das Installationsprogramm ohne Registrierung und vergleicht seine Dateien mit dem entpackten portablen ZIP. Beide Anwendungen müssen das erste Bild anzeigen und `--self-test` abschließen. Für einen vollständigen Installations- und Deinstallationstest nutze `./scripts/Test-Windows.ps1 -TestRegistration` mit einem leeren Testkonto. Geprüft werden die Registrierung für dieses Konto, Verknüpfungen und der Erhalt einer zusätzlichen Datei. Vermeide bestehende Installationen. Administratorrechte sind nicht erforderlich.

Die Dateien der Version 1.0.0 tragen keine Authenticode-Signatur. Prüfe vorab SHA-256. Getestet wurde Windows 11 x64. Windows 10 ist ungeprüft. [Installation](INSTALLATION.md) · [Prüfung](VERIFICATION.md)
