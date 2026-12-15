# Python-Paket und Kommandozeile

[Lo Shu Calculator](../../README.de.md)　/　[English](../PYTHON.md) · [Română](../ro/PYTHON.md) · **Deutsch**

Installiere das universelle Wheel gemäß [Installationsanleitung](INSTALLATION.md). Zur Laufzeit genügen Python ab 3.10 und die mitgelieferten versionierten JSON-Daten. Flutter, ein Internetdienst oder eine Datenbank werden dafür nicht benötigt. `pyproject.toml` liegt im Stammverzeichnis des Projekts, damit Wheel und grafische Anwendung dieselben Ressourcen einbinden.

## API

Verwende unter Windows bei älteren Codepages `python -X utf8 beispiel.py`, wenn du die Ausgabe des Beispiels in eine Datei umleitest. `lo-shu` wählt UTF-8 automatisch.

```python
from datetime import date
from lo_shu_calculator import (
    adjusted_year, calculate, calculate_digits, calculate_year, compare,
    digit_reduction, element, explain, explain_year, explore_years,
    get_profile, matching_years, nine_year_cycle, opposite, parse_date,
    position, to_json, transformations, verify_square,
)

day = date(1990, 6, 15)
assert calculate(day) == 1
assert adjusted_year(parse_date("0001-02-03")) == 0
assert digit_reduction("-1990") == -1
assert calculate_digits("-1990") == calculate_year(-1990) == 3
assert calculate_year("9" * 1_000_000) == 2
assert calculate_year("123456789012345678901234567890") == 2
assert position(8) == (3, 1)
assert opposite(8) == 2 and element(8) == "earth"
assert all(verify_square(s) for s in transformations())
assert len(nine_year_cycle(1800)) == 9
assert list(matching_years(2001, 1)) == [1992, 2001, 2010]
assert list(explore_years(-1000, -982, number=3)) == [(-1000, 3), (-991, 3), (-982, 3)]
assert compare([date(2001, 2, 4), date(1992, 3, 3), date(1998, 6, 20)])["mean"] == 6

print(get_profile(8, language="ro")["name"])
print(explain(day)["steps"])
print(to_json(explain_year("-500")))
```

* `calculate` und `adjusted_year` erwarten `datetime.date`. Bei einem Datum mit Uhrzeit gelten die angegebenen Datumsfelder. `parse_date` verlangt genau YYYY-MM-DD. Für reproduzierbare Zukunftshinweise akzeptiert `explain(day, today=...)` ein Vergleichsdatum.
* `calculate_year`, `digit_reduction`, `calculate_digits` und `explain_year` akzeptieren eine Dezimalzeichenfolge mit Vorzeichen oder eine ganze Python-Zahl. Wahrheitswerte, Fließkommazahlen, Brüche, Leerzeichen und Trennzeichen sind ungültig. `decimal_text` formatiert sehr große ganze Zahlen ohne Änderung globaler Interpretergrenzen.
* `position` zählt Zeilen und Spalten ab eins. `lines` zählt acht Linien auf. `SQUARE` ist die Ausgangsanordnung. `element` liefert einen stabilen Bezeichner. `get_profile` ergänzt übersetzte Bezeichnungen, Symbole, Beispieljahre und den wissenschaftlichen Hinweis. Gültig sind 1–9 und die Sprachen `en`, `ro` und `de`.
* `explore_years` liefert Paare bei Bedarf einschließlich beider Grenzen. Große Intervalle kosten dennoch Zeit. `matching_years` liefert passende Jahre in gleichen Abständen, `nine_year_cycle` neun aufeinanderfolgende Jahre.
* `compare` erwartet eine nicht leere Folge von Daten und liefert Verteilungen und Berechnungen für die Gruppe und alle ungeordneten Paare. Paarindizes beginnen bei null. Der Speicherbedarf für die Paare wächst quadratisch mit der Gruppengröße.

## Befehle

```sh
lo-shu calculate --date 1990-06-15 --language en
lo-shu calculate --date 0001-02-04 --language ro
lo-shu year 1800
lo-shu year 9999
lo-shu year 1000000000000000000000
lo-shu year -500
lo-shu profile --number 8 --language ro
lo-shu profile --number 9 --language de
lo-shu square
lo-shu verify
lo-shu compare --dates 1990-06-15 1988-09-20
lo-shu range --start 1000 --end 1100
lo-shu calculate --date 1990-06-15 --format json
```

Ergänze nach dem Unterbefehl `--language de` oder `--language ro`. Hilfe erhältst du mit `lo-shu --help --language de`. Bereiche unterstützen `--number 8` und `--limit 12`. JSON-Bereiche enthalten ein Objekt pro Zeile. `verify` ist eine schnelle Konsistenzprüfung. Die [vollständige Prüfung](VERIFICATION.md) verwendet beide Implementierungen.

Die [Python-Struktur](../../shared/schemas/python-v1.json) umfasst `schema`, `version` und `result`. Jahre in Erklärungen und Bereichen sind Dezimalzeichenfolgen. `to_json` wandelt auch ganze Zahlen außerhalb von ±(2⁵³ − 1) in Text um. Die App hat eigene Schemata für [Berichte](../../shared/schemas/report-v1.json) und [Jahrestabellen](../../shared/schemas/years-v1.json). Die Shell kann Argumente im Verlauf behalten. Verwende auf gemeinsam genutzten Systemen erfundene Beispiele.
