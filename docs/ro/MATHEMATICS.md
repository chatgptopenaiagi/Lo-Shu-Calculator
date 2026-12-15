# Matematica numărului anual

[Lo Shu Calculator](../../README.ro.md)　/　[English](../MATHEMATICS.md) · **Română** · [Deutsch](../de/MATHEMATICS.md)

## Data calendaristică

Y este anul introdus, micșorat cu unu pentru intervalul 1 ianuarie – 3 februarie inclusiv. Aplicația folosește mereu 4 februarie ca prima zi a noului an de calcul. Ziua și luna nu au alt rol. Validarea aplică regulile calendarului gregorian proleptic. Un an divizibil cu patru este bisect, cu excepția anilor de secol care nu sunt divizibili cu 400. Fiecare bloc de 400 de ani are 146.097 de zile.

Anii 1–9999 conțin 9.999 × 365 + 2.424 = **3.652.059** de date valide. Data civilă nu are fus orar. Înainte de 4 februarie din anul 1, Y este numărul întreg 0. Nu se construiește o dată calendaristică cu anul 0.

## Formula și demonstrația

```text
N(Y) = 1 + ((1 - Y) mod 9)
N(Y + 9k) = 1 + ((1 - Y - 9k) mod 9) = N(Y)
```

Modulo 9 alege restul dintre 0 și 8 chiar și pentru un deîmpărțit negativ. Adunarea lui 1 duce rezultatul în intervalul 1–9. De la un an la următorul, restul scade cu 1 în aritmetica modulară. O deplasare păstrează rezultatul exact atunci când este divizibilă cu 9. Așadar, 9 este cea mai mică perioadă pozitivă. Frecvențele pe calendarul finit diferă puțin deoarece anii au lungimi diferite și limitele întrerup ciclul.

## De ce funcționează reducerea cifrelor

Deoarece 10 ≡ 1 modulo 9, înlocuirea unui număr natural pozitiv cu suma cifrelor sale păstrează restul. Repetă până rămâne o cifră și restabilește semnul. Numește rezultatul d. Pentru zero, d = 0. Numărul 11 − d este între 2 și 20 și este congruent cu 2 − Y. Reducerea acestei diferențe pozitive la o cifră alege unicul reprezentant din 1–9. Formula modulară alege același reprezentant.

```text
Y = 1990
1 + 9 + 9 + 0 = 19
1 + 9 = 10
1 + 0 = 1
11 − 1 = 10
1 + 0 = 1
1 + ((1 − 1990) mod 9) = 1
```

Pentru Y = 0, reducem 11 − 0 = 11 la 2. Pentru Y = −9, scădem valoarea cu semn și obținem 11 − (−9) = 20 → 2. Omiterea semnului ar da un rezultat greșit, de exemplu la −1.

| Y | N(Y) | Y | N(Y) | Y | N(Y) |
|---:|---:|---:|---:|---:|---:|
| −9 | 2 | 1 | 1 | 1900 | 1 |
| −2 | 4 | 100 | 1 | 2100 | 8 |
| −1 | 3 | 1000 | 1 | 9999 | 2 |
| 0 | 2 | 1800 | 2 | 10000 | 1 |

La 3 februarie 2001 folosim 2000 → 9. La 4 februarie folosim 2001 → 8. Pentru aceleași zile din 2007 rezultatele sunt 3 și 2. [Vectorii de referință](../../shared/test-vectors/annual.json) includ și anii 1966–1974, precum și numere întregi mult mai mari.

[Ani extinși](EXTENDED-YEAR-RANGE.md) · [Invarianții pătratului](LO-SHU.md) · [Interpretare](NINE-STAR-KI.md) · [Verificare](VERIFICATION.md)
