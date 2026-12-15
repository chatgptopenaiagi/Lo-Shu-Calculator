# Mathematics of the annual number

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/MATHEMATICS.md) · [Deutsch](de/MATHEMATICS.md)

## Calendar input

Let Y be the entered year, minus one for January 1 through February 3 inclusive. The app always uses February 4 as the first day of a new calculation year. Month and day have no other effect. Civil validation uses the proleptic Gregorian calendar, including its leap rule. A multiple of four is a leap year unless it is a century year that is not divisible by 400. Each 400-year block contains 146,097 days.

Years 1–9999 contain 9,999 × 365 + 2,424 = **3,652,059** valid dates. A civil date has no time zone. Before February 4 of year 1, Y is the integer 0. No calendar object with year 0 is constructed.

## Formula and proof

```text
N(Y) = 1 + ((1 - Y) mod 9)
N(Y + 9k) = 1 + ((1 - Y - 9k) mod 9) = N(Y)
```

Modulo 9 here selects the remainder from 0 to 8, even for negative dividends. Adding one makes the range 1 to 9. Each year advances the residue by −1. A shift preserves the result exactly when the shift is divisible by 9. Thus 9 is the least positive period. The annual counts over the finite calendar vary slightly because years differ in length and the endpoints interrupt the cycle.

## Why reducing digits works

Because 10 ≡ 1 modulo 9, replacing a positive decimal integer by the sum of its digits preserves its residue. Repeat until one digit remains. Restore the sign, calling the result d. Set d = 0 for zero. Now 11 − d lies between 2 and 20 and is congruent to 2 − Y. Reducing this positive difference to one digit selects the unique representative in 1–9. The modular formula chooses the very same representative.

```text
Y = 1990
1 + 9 + 9 + 0 = 19
1 + 9 = 10
1 + 0 = 1
11 − 1 = 10
1 + 0 = 1
1 + ((1 − 1990) mod 9) = 1
```

For Y = 0, reduce 11 − 0 = 11 to 2. For Y = −9, subtract the signed root, obtaining 11 − (−9) = 20 → 2. Applying the positive rule to the magnitude without restoring its sign would fail, for example, at −1.

| Y | N(Y) | Y | N(Y) | Y | N(Y) |
|---:|---:|---:|---:|---:|---:|
| −9 | 2 | 1 | 1 | 1900 | 1 |
| −2 | 4 | 100 | 1 | 2100 | 8 |
| −1 | 3 | 1000 | 1 | 9999 | 2 |
| 0 | 2 | 1800 | 2 | 10000 | 1 |

On 3 February 2001 use 2000 → 9. On 4 February use 2001 → 8. For the same days of 2007 the results are 3 and 2. The [reference vectors](../shared/test-vectors/annual.json) also include 1966–1974 and much larger integers.

[Extended years](EXTENDED-YEAR-RANGE.md) · [Square invariants](LO-SHU.md) · [Interpretation](NINE-STAR-KI.md) · [Verification](VERIFICATION.md)
