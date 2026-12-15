# Dincolo de calendarul civil

[Lo Shu Calculator](../../README.ro.md)　/　[English](../EXTENDED-YEAR-RANGE.md) · **Română** · [Deutsch](../de/EXTENDED-YEAR-RANGE.md)

Folosește **Explorează anii** sau `calculate_year`. Scrie un semn opțional urmat de cifre ASCII, fără separatori, zecimale sau exponent. În numerotarea astronomică, 0 corespunde anului 1 î.Hr., iar −1 anului 2 î.Hr. Anii pozitivi își păstrează numerotarea obișnuită. Convenția oferă coordonate pentru aritmetică. Ea nu descrie calendarul folosit în trecut, un eveniment astronomic sau o persoană viitoare. Un an fără zi și lună presupune o dată de la 4 februarie inclusiv.

```text
r = 0
for d in digits:
    r = (10 * r + d) mod 9
if negative:
    r = -r
N = 1 + ((1 - r) mod 9)
```

Aplicăm semnul restului înainte de ultimul modulo, al cărui rezultat este nenegativ. Pentru un șir deja în memorie, timpul este liniar, iar spațiul auxiliar constant. Dart adună șiruri zecimale și le înmulțește cu nouă pentru navigare. Python acceptă direct și numere întregi de precizie arbitrară. Metoda independentă adună cifrele și restabilește semnul. Vezi [demonstrația](MATHEMATICS.md).

### Căutare fără a încărca întregul interval

Pentru o căutare crescătoare de la a după numărul n, adună restul nenegativ al lui N(a) − n modulo 9. Ai găsit primul an potrivit. Continuă din nouă în nouă. Pentru ordine descrescătoare, scade restul lui n − N(a) modulo 9. Ambele limite sunt incluse. Interfața solicită cel mult o pagină și încă un rezultat pentru a detecta pagina următoare. În mod obișnuit se afișează 18 rezultate. Dacă o limită sau începutul perioadei comparate depășește 10.000 de caractere, se afișează două. Unele etichete prescurtează valorile de cel puțin 90 de caractere. JSON păstrează ca text toate cifrele anului în forma canonică, cu semn când este negativ și fără zerouri inițiale.

```shell
lo-shu year -500
lo-shu year 100000000000000000000000000000000000000000000000000
lo-shu range --start -1000 --end 1000000000000000 --number 3 --limit 3 --format json
```

Ultimul exemplu dă −1000, −991 și −982. Linia de comandă scrie câte un obiect JSON pe rând. Limitează numărul de rezultate înainte de a scrie fișiere mari. Lungimea argumentelor, memoria, timpul și afișarea textului au limite practice. Pentru șiruri foarte lungi folosește API-ul Python. Testele de performanță și cele de proprietăți eșantionează domeniul infinit. Numai calendarul finit a fost verificat exhaustiv.

[Măsurători](../../reports/benchmarks/decimal.json) · [API Python](PYTHON.md) · [Surse](REFERENCES.md)
