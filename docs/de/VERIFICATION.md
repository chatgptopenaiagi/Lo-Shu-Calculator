# Prüfung der Version 1.0.0

[Lo Shu Calculator](../../README.de.md)　/　[English](../VERIFICATION.md) · [Română](../ro/VERIFICATION.md) · **Deutsch**

Diese Seite beschreibt die lokale Abnahme. Die [CI](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/ci.yml) baut den Quellcode gesondert. Der [Veröffentlichungsworkflow](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/release.yml) prüft die öffentlichen Dateien. Der Bau auf einem Testsystem zertifiziert keine weiteren Geräte.

## Rechenergebnisse

* **PASS** · [Alle 3.652.059 Kalendertage](../../reports/verification/cross-check.json) von 0001-01-01 bis 9999-12-31. Dart gibt für jedes Datum das angepasste Jahr, die Zahl und den Wochentag aus. Python prüft den Datenstrom anhand gregorianischer Tagesnummern, der ersten 34 Tage, der Moduloformel und unabhängig berechneter Quersummen. Das angepasste Jahr kann null sein. Die [Referenzwerte](../../shared/test-vectors/annual.json) umfassen auch ungültige Daten, frühe Jahrhunderte, die Grenze am 3./4. Februar und die vorgegebenen Jahresbeispiele.
* **PASS** · 838 gemeinsame Paare aus Jahren und Verschiebungen mit Vorzeichen bis 10.000 Stellen, dazu generierte Eigenschaftstests, alle Jahresgrenzen und die acht Symmetrien des Quadrats. Die unendliche Menge der ganzen Zahlen wurde stichprobenartig geprüft. Beide Implementierungen ergaben für eine negative Zahl mit einer Million Stellen den Wert 2. Die [Zeitmessung](../../reports/benchmarks/decimal.json) erfasst die Modulorechnung im Speicher nach zwei Aufwärmdurchläufen. Datumsauswertung, Start, Ein- und Ausgabe sowie Darstellung sind ausgeklammert.
* **PASS** · 145 Python- und 22 Flutter-Tests. Sie prüfen 27 lokalisierte Profile, Platzhalter, Beschriftungen für Hilfstechnik, Kontrast, Tastaturreihenfolge, vergrößerte Schrift, schmale Fenster, Querformat, gemeinsame Markierungen, Sprachwechsel, Blättern durch Jahre und Berichtsformate. Eine umfassende Prüfung mit Screenreadern steht aus.

## Pakete und Dokumente

* **PASS** · [30 Berichte in 6 Formaten](../../reports/verification/exports.json), 180 Dateien, 90 A4-PDF-Seiten und 6 JSON/CSV-Jahrestabellen. Unabhängige Leser prüfen Texte, Bilder, eingebettete Schriften, Ränder, Schemata, Tabellenzellen und lange Jahreszahlen. Ausgewählte PDF- und DOCX-Beispiele wurden auch visuell geprüft. DOCX-Zeilenumbrüche hängen vom Editor ab.
* **PASS** · Der [Plattformnachweis](../../reports/verification/platforms.json) identifiziert die 13 geprüften Dateien. Auf Windows 11 x64 bestanden Registrierung, Deinstallation unter Erhalt einer zusätzlichen Datei und portabler Start. Beide Ausgaben durchliefen den eingebauten Desktoptest. Das Wheel entstand aus dem Quellpaket und wurde offline in einer frischen Python-3.13-Umgebung installiert.
* **PASS** · Ubuntu 24.04 in isolierten Containern. Beide tar-Pakete starteten unter Xvfb ohne Netzwerk. ARM64 lief unter QEMU. Das x86_64-DEB wurde in einem temporären Container installiert. Das AppImage nutzte den Entpackmodus. Drucken in eine Datei und Speichern eines PDF zur Weitergabe erzeugten lesbare Berichte.
* **PASS** · Alle vier APKs und das AAB trugen die erwartete Signatur. Auf dem Android-17-Emulator liefen die universelle APK, x86_64, arm64-v8a über Übersetzung und eine Installation aus dem AAB. Android 11 testete armeabi-v7a über Übersetzung. Die Dateiauswahl speicherte ein DOCX. Druckvorschau und Freigabedialog öffneten sich.
* **PARTIAL** · Drucken und Teilen wurden bis zur Systemschnittstelle geprüft. **SKIPPED** · Es ging kein Bericht an externe Empfänger oder physische Drucker. **UNVERIFIED** · Windows 10, echte Android-Geräte einschließlich Vivo V50 Lite 5G, ausgelieferte ARM-Pakete auf nativer Hardware, reguläres FUSE-Einhängen und weitere Linux-Distributionen. Die Windows-Dateien sind unsigniert.

## Nachvollziehen

Folge der [Bauanleitung](BUILDING.md). Verwende die Plattformbefehle nur für die jeweils vorbereiteten Pakete. Siehe [Linux](LINUX.md) für den Start je Architektur und [Veröffentlichung](RELEASE.md) für die Prüfsummen.

```powershell
./scripts/Test-All.ps1 -CaptureScreens
python scripts/benchmark.py
./scripts/Build-Python.ps1
./scripts/Test-Windows.ps1
./scripts/Test-Android.ps1 -BundleTool .work/bundletool.jar
```

Die [Bildschirmaufnahmen](../../screenshots/) verwenden erfundene Daten. Melde Abweichungen mit Version, Plattform, erwartetem Ergebnis und einem kleinen fiktiven Beispiel.
