# Jenseits des bürgerlichen Kalenders

[Lo Shu Calculator](../../README.de.md)　/　[English](../EXTENDED-YEAR-RANGE.md) · [Română](../ro/EXTENDED-YEAR-RANGE.md) · **Deutsch**

Verwende **Jahre erkunden** oder `calculate_year`. Gib ein optionales Vorzeichen und ASCII-Ziffern ohne Trennzeichen, Nachkommastellen oder Exponent ein. In astronomischer Zählung ist 0 das Jahr 1 v. Chr., −1 das Jahr 2 v. Chr. Positive Jahre behalten ihre gewohnten Bezeichnungen. Diese Zählung erleichtert das Rechnen. Daraus folgen keine Aussagen über historische Kalender, astronomische Ereignisse oder künftige Menschen. Eine Jahresangabe ohne Datum setzt den 4. Februar oder einen späteren Tag voraus.

```text
r = 0
for d in digits:
    r = (10 * r + d) mod 9
if negative:
    r = -r
N = 1 + ((1 - r) mod 9)
```

Das Vorzeichen wird vor der letzten nichtnegativen Modulorechnung auf den Rest angewandt. Bei einer vorhandenen Zeichenfolge sind der Zeitbedarf linear und der zusätzliche Speicherbedarf konstant. Für die Navigation addiert Dart Dezimalzeichenfolgen und multipliziert sie mit neun. Python nimmt auch beliebig große Ganzzahlen direkt entgegen. Die unabhängige Methode bildet Quersummen und stellt das Vorzeichen wieder her. Siehe [Beweis](MATHEMATICS.md).

### Suchen ohne das gesamte Intervall zu laden

Für die aufsteigende Suche ab a nach Zahl n addierst du den nichtnegativen Rest von N(a) − n modulo 9. So erhältst du den ersten Treffer. Gehe in Neunerschritten weiter. Absteigend ziehst du stattdessen den Rest von n − N(a) modulo 9 ab. Beide Grenzen zählen mit. Die Oberfläche fordert nur eine Seite und einen zusätzlichen Eintrag an, um eine Folgeseite zu erkennen. Üblich sind 18 Treffer. Bei mehr als 10.000 Zeichen in einer Grenze oder im Start des Vergleichszeitraums sind es zwei. Einige Beschriftungen kürzen Zahlen ab 90 Zeichen. JSON bewahrt den vollständigen kanonischen Wert als Text, bei negativen Jahren mit Vorzeichen und ohne führende Nullen.

```shell
lo-shu year -500
lo-shu year 100000000000000000000000000000000000000000000000000
lo-shu range --start -1000 --end 1000000000000000 --number 3 --limit 3 --format json
```

Das letzte Beispiel liefert −1000, −991 und −982. Die Kommandozeile schreibt pro Zeile ein JSON-Objekt. Begrenze vor großen Dateiausgaben die Trefferzahl. Argumentlänge, Arbeitsspeicher, Rechenzeit und Textdarstellung setzen praktische Grenzen. Für sehr lange Eingaben eignet sich die Python-API. Leistungsmessung und Eigenschaftstests untersuchen Stichproben der unendlichen Menge. Nur der endliche Kalender wurde vollständig geprüft.

[Messwerte](../../reports/benchmarks/decimal.json) · [Python-API](PYTHON.md) · [Quellen](REFERENCES.md)
