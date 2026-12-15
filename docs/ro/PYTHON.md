# Pachetul Python și linia de comandă

[Lo Shu Calculator](../../README.ro.md)　/　[English](../PYTHON.md) · **Română** · [Deutsch](../de/PYTHON.md)

Instalează pachetul wheel conform [ghidului de instalare](INSTALLATION.md). La rulare se folosesc doar Python 3.10 sau ulterior și datele JSON cu versiune din pachet. Nu există dependențe de Flutter, servicii online sau baze de date. Fișierul `pyproject.toml` este la rădăcina proiectului pentru ca pachetul și interfața grafică să folosească aceleași resurse.

## API

Pe Windows, cu o pagină de cod veche, folosește `python -X utf8 exemplu.py` când redirecționezi rezultatul exemplului într-un fișier. Comanda `lo-shu` selectează automat UTF-8.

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

* `calculate` și `adjusted_year` primesc un obiect `datetime.date`. Pentru un obiect cu oră se folosesc câmpurile datei așa cum sunt. `parse_date` cere exact YYYY-MM-DD. Pentru teste reproductibile, `explain(day, today=...)` acceptă o dată de comparație.
* `calculate_year`, `digit_reduction`, `calculate_digits` și `explain_year` acceptă un șir zecimal cu semn sau un întreg Python. Valorile logice, numerele cu virgulă, fracțiile, spațiile și separatorii sunt invalide. `decimal_text` formatează întregi foarte mari fără să schimbe limitele globale ale interpretorului.
* `position` numără rândurile și coloanele de la unu. `lines` enumeră opt linii. `SQUARE` este aranjamentul inițial. `element` întoarce un identificator stabil. `get_profile` adaugă etichete traduse, simboluri, exemple de ani și precizarea despre limite. Numerele valide sunt 1–9, iar limbile sunt `en`, `ro` și `de`.
* `explore_years` produce perechile când sunt cerute, inclusiv limitele. Parcurgerea unui interval enorm necesită totuși timp. `matching_years` dă anii cu același rezultat la distanțe egale, iar `nine_year_cycle` acoperă nouă ani consecutivi.
* `compare` primește o colecție iterabilă nevidă de date și întoarce distribuții și calcule pentru grup și toate perechile neordonate. Indicii perechilor pornesc de la zero. Memoria pentru perechi crește pătratic odată cu grupul.

## Comenzi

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

Adaugă `--language de` sau `--language ro` după subcomandă. Pentru ajutor folosește `lo-shu --help --language ro`. Intervalele acceptă `--number 8` și `--limit 12`. Pentru intervale JSON se afișează un obiect pe rând. `verify` oferă o verificare rapidă. [Verificarea completă](VERIFICATION.md) folosește ambele implementări.

[Structura Python](../../shared/schemas/python-v1.json) conține `schema`, `version` și `result`. Anii din explicații și din intervale sunt șiruri zecimale. `to_json` convertește și întregii din afara intervalului ±(2⁵³ − 1) în text. Aplicația are scheme distincte pentru [rapoarte](../../shared/schemas/report-v1.json) și [tabele de ani](../../shared/schemas/years-v1.json). Terminalul poate păstra argumentele în istoric. Pe sisteme comune folosește exemple fictive.
