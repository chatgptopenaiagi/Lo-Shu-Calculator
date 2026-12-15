# Architektur

[Lo Shu Calculator](../../README.de.md)　/　[English](../ARCHITECTURE.md) · [Română](../ro/ARCHITECTURE.md) · **Deutsch**

## Zwei Implementierungen

Flutter stellt eine anpassungsfähige Oberfläche für Windows, Android und Linux bereit. Die Anwendungen lesen lokale Ressourcen und übergeben Datei- und Druckdialoge an das Betriebssystem. Ein Python-Dienst würde jede Installation um eine weitere Laufzeit erweitern. Eine gemeinsame Rechenbibliothek würde die Unabhängigkeit der Gegenprobe einschränken. Das Python-Paket läuft deshalb separat ohne grafische Abhängigkeiten. Die App enthält weder lokalen Server noch Datenbank, Netzwerkclient oder eingebetteten Interpreter.

## Datenfluss

1. `app/lib/widgets/date_form.dart` erfasst das Kalenderdatum. `mathematics/annual.dart` prüft das gregorianische Datum, bestimmt das angepasste Jahr und erklärt beide Rechenwege über Rest und Quersumme. Das Systemdatum dient der Kennzeichnung zukünftiger Daten. `Year` verwendet Dezimaltext mit Vorzeichen für beliebige Verschiebungen, Addition und schrittweise erzeugte Bereiche.
2. `core/catalog.dart` lädt `shared/lo_shu_data/` als lokales Flutter-Paket. Python liest dieselben JSON-Dateien mit `importlib.resources`. Beim Sprachwechsel wird das vorhandene Ergebnis neu dargestellt. `core/session.dart` hält Sitzungswerte im Speicher.
3. `mathematics/square.dart` liefert Geometrie und Gruppenbeziehungen. Transformationen lassen die ursprünglichen Zuordnungen unberührt.
4. `reports/` erzeugt Dokumente einschließlich strukturierter DOCX-Bestandteile und eingebetteter PDF-Schriften. `services/files.dart` verwendet am Desktop eine Dateiauswahl und auf Android einen nativen Kanal. Der Android-Anbieter akzeptiert nur die aktuelle PDF-URI zum Lesen. Der Druckdienst übernimmt die Systemvorschau.
5. Kommandozeile und Python-API implementieren die Berechnung unter `python/src/lo_shu_calculator/`. Die Tests verwenden gemeinsame [Testvektoren](../../shared/test-vectors/) und [Schemata](../../shared/schemas/).

## Erweiterungen

Für eine neue Sprache ergänze Katalog, Sprachlisten, CLI-Texte, Profilfelder, Exportbeispiele und Tests auf schmalen Bildschirmen. Bewahre stabile JSON-Kennungen. Behandle Änderungen an gespeicherten Formaten als API-Änderungen. Vergleiche neue Formeln vor einer Anpassung der Sollwerte mit einer unabhängigen Referenz und [prüfe sie](VERIFICATION.md). Trenne kulturelle Deutung von mathematischen Belegen.
