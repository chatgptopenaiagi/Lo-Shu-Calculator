# Mathematik der Jahreszahl

[Lo Shu Calculator](../../README.de.md)　/　[English](../MATHEMATICS.md) · [Română](../ro/MATHEMATICS.md) · **Deutsch**

## Kalenderdatum

Y ist das eingegebene Jahr, vermindert um eins vom 1. Januar bis einschließlich 3. Februar. Die Anwendung beginnt das neue Berechnungsjahr stets am 4. Februar. Monat und Tag haben keine weitere Auswirkung. Der proleptische gregorianische Kalender gilt auch für frühe Daten. Durch vier teilbare Jahre sind Schaltjahre, außer bei Jahrhundertjahren, die nicht durch 400 teilbar sind. Ein Block aus 400 Jahren hat 146.097 Tage.

Die Jahre 1–9999 enthalten 9.999 × 365 + 2.424 = **3.652.059** gültige Kalenderdaten. Ein bürgerliches Datum hat keine Zeitzone. Vor dem 4. Februar des Jahres 1 ist Y die ganze Zahl 0. Die Anwendung erzeugt kein Kalenderobjekt mit Jahr 0.

## Formel und Beweis

```text
N(Y) = 1 + ((1 - Y) mod 9)
N(Y + 9k) = 1 + ((1 - Y - 9k) mod 9) = N(Y)
```

Modulo 9 wählt auch bei negativem Dividend einen Rest zwischen 0 und 8. Durch Addition von eins entsteht der Bereich von 1 bis 9. Pro Jahr sinkt der Rest in der modularen Arithmetik um eins. Eine Verschiebung erhält das Ergebnis genau dann, wenn sie durch neun teilbar ist. Neun ist somit die kleinste positive Periode. Die Häufigkeiten im endlichen Kalender weichen leicht voneinander ab, weil Jahre unterschiedlich lang sind und die Grenzen den Zyklus unterbrechen.

## Warum die Quersumme funktioniert

Wegen 10 ≡ 1 modulo 9 bleibt der Rest erhalten, wenn man eine positive ganze Zahl durch ihre Quersumme ersetzt. Wiederhole das Verfahren bis zu einer Ziffer und stelle das Vorzeichen wieder her. Dieses Ergebnis sei d. Für null ist d = 0. Die Zahl 11 − d liegt zwischen 2 und 20 und ist kongruent zu 2 − Y. Die wiederholte Quersumme dieser positiven Differenz liefert den eindeutigen Vertreter in 1–9. Die Modulorechnung wählt denselben Vertreter.

```text
Y = 1990
1 + 9 + 9 + 0 = 19
1 + 9 = 10
1 + 0 = 1
11 − 1 = 10
1 + 0 = 1
1 + ((1 − 1990) mod 9) = 1
```

Für Y = 0 reduziert sich 11 − 0 = 11 auf 2. Für Y = −9 wird die vorzeichenbehaftete Zahl abgezogen. Es ergibt sich 11 − (−9) = 20 → 2. Ohne Vorzeichen wäre das Ergebnis beispielsweise bei −1 falsch.

| Y | N(Y) | Y | N(Y) | Y | N(Y) |
|---:|---:|---:|---:|---:|---:|
| −9 | 2 | 1 | 1 | 1900 | 1 |
| −2 | 4 | 100 | 1 | 2100 | 8 |
| −1 | 3 | 1000 | 1 | 9999 | 2 |
| 0 | 2 | 1800 | 2 | 10000 | 1 |

Am 3. Februar 2001 gilt 2000 → 9, am 4. Februar 2001 → 8. Für dieselben Tage im Jahr 2007 sind es 3 und 2. Die [Referenzwerte](../../shared/test-vectors/annual.json) enthalten auch 1966–1974 und wesentlich größere ganze Zahlen.

[Erweiterte Jahre](EXTENDED-YEAR-RANGE.md) · [Invarianten des Quadrats](LO-SHU.md) · [Deutung](NINE-STAR-KI.md) · [Prüfung](VERIFICATION.md)
