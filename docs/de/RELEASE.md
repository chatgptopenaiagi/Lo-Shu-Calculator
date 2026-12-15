# Checkliste für die Veröffentlichung

[Lo Shu Calculator](../../README.de.md)　/　[English](../RELEASE.md) · [Română](../ro/RELEASE.md) · **Deutsch**

## Vor dem Anlegen des Tags

1. Bestätige GitHub-Konto, Eigentümer des Repositorys und Freigabe zur Veröffentlichung. Arbeite auf einem geprüften Branch. Prüfe, ob Tag und Ausgabe schon existieren. Aktualisiere Versionen, Buildnummer, Direktlinks, Schemakompatibilität und übersetzte Hinweise gemeinsam. Belasse die öffentlichen Workflows beim Lesezugriff. Prüfe den Erfolg der [CI](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/ci.yml) für die gewählte Revision.
2. Führe [Bau](BUILDING.md) und [Prüfung](VERIFICATION.md) einschließlich der endgültigen signierten Dateien durch. Nutze eigene Testgeräte oder temporäre Emulatoren. Installiere das Wheel in einer leeren Umgebung und prüfe Installation und portables ZIP getrennt. Halte ältere Pakete aus `dist/` fern. Dokumentiere Umgebungen und Lücken. Fehlt eine kritische Prüfung, kennzeichne die Ausgabe als Vorabversion und nenne die Einschränkung.
3. Prüfe die 13 Plattformdateien. Trage gemessene Größen, SHA-256-Prüfsummen und den Umfang der Ergebnisse in `reports/verification/platforms.json` ein. Die Paketierung lehnt geänderte Dateien ab. Ein neuer Build kann den Dateiinhalt ändern, insbesondere Signaturen. Wiederhole die betroffenen Tests vor der Aktualisierung der Nachweise. Prüfe Bilder, Lizenzhinweise, alle vorgemerkten Pfade, Änderungen und die Historie auf Geheimnisse und persönliche Daten. Übernimm nur Quellcode und öffentliche Nachweise in Git. Halte den Arbeitsbaum sauber.

Verwende für Windows und Android ein leeres Arbeitsverzeichnis mit kurzem Pfad ohne persönliche Namen. Flutter kann die URI der erzeugten Plugin-Registrierung in den Programmcode einbetten. Halte den Pub-Cache auf demselben Laufwerk wie das Android-Projekt. Die Paketprüfung sucht in den nativen Flutter-Bibliotheken nach sensiblen Pfaden und Mustern von Zugangsdaten.

```powershell
python scripts/audit.py
python scripts/audit.py --commit HEAD
./scripts/Package-Release.ps1
./scripts/Verify-Release.ps1
```

Die erste Prüfung funktioniert auch vor dem Commit im Index. Die Paketierung verwendet das Git-Archiv von HEAD und erzeugt 19 Dateien. Das Dokumentations-ZIP enthält Anleitungen in drei Sprachen je Thema, Bildschirmaufnahmen und Prüfberichte. Das Gesamtarchiv hat ein eigenes Prüfsummenverzeichnis und eine Kopie des Bauberichts. Die externe Liste deckt die übrigen 18 Dateien einschließlich des Gesamtarchivs ab. Eine Prüfsumme kann sich nicht selbst einschließen.

## Veröffentlichen und nachprüfen

Erstelle einen Entwurf für den geprüften Commit. Lade alle 19 Dateien einzeln hoch. Vergleiche Namen, Größen und Serverprüfsummen vor der Freigabe mit den lokalen Dateien. Verwende `RELEASE-NOTES.md` als Beschreibung. Halte die Android-Identität privat. Die Verteilung erfolgt über GitHub Releases ohne automatischen Upload in Paketregister oder Stores.

```powershell
./scripts/Verify-Release.ps1 -Public
```

Die öffentliche Prüfung lädt alle Dateien anonym herunter, bestätigt Sichtbarkeit und Tag-Revision und prüft Bericht, Archivinhalte, Verweise und beide Prüfsummenlisten. Sie vergleicht mit den lokalen Dateien und schreibt `.work/public-check.json`. Der [Veröffentlichungsworkflow](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/release.yml) prüft den Download unabhängig ohne lokalen Build. Archiviere die Nachweise privat. Dokumentiere einen Fehler in einer veröffentlichten Datei und veröffentliche die Korrektur unter einem neuen Tag.

Nach der Archivprüfung startet der Workflow die heruntergeladenen Desktop-Pakete auf gehosteten Systemen mit Windows x64, Linux x86_64 und Linux ARM64. Vor der Ausführung gleicht jeder Runner Größe und SHA-256 mit den Werten aus dem ausgecheckten Quellcode ab. Das Ergebnis steht im jeweiligen Lauf. Für den lokalen Test auf einem vorbereiteten Desktop nutze `python scripts/retest_downloads.py --local dist`.
