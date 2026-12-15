# Beyond the civil calendar

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/EXTENDED-YEAR-RANGE.md) · [Deutsch](de/EXTENDED-YEAR-RANGE.md)

Use **Year explorer** or `calculate_year`. Enter an optional sign followed by ASCII digits, without separators, decimal point or exponent. Zero is 1 BCE in astronomical numbering, −1 is 2 BCE. Positive years retain their usual labels. This convention is a convenient coordinate for studying arithmetic. No historical calendar practice, astronomical event or future person is inferred. A year-only calculation always assumes February 4 or later.

```text
r = 0
for d in digits:
    r = (10 * r + d) mod 9
if negative:
    r = -r
N = 1 + ((1 - r) mod 9)
```

The signed remainder is applied before the final nonnegative modulo. Evaluation takes linear time and constant auxiliary space for a decimal string already in memory. Dart uses string addition and multiplication by nine for navigation. Python can also accept arbitrary-size integers directly. The independent method sums digits with the sign restored. See the [proof](MATHEMATICS.md).

### Exploring without allocating an interval

For an ascending search from a for number n, add the nonnegative remainder of N(a) − n modulo 9. That finds the first matching year. Continue by nines. For a descending search, subtract the remainder of n − N(a) modulo 9. Both bounds count. The graphical view requests at most one page plus one lookahead item. A regular page holds 18 results. Above 10,000 characters in an endpoint or comparison origin it holds two. Values of 90 or more characters are shortened for selected on-screen labels. JSON exports retain the canonical signed year as a string, without leading zeros.

```shell
lo-shu year -500
lo-shu year 100000000000000000000000000000000000000000000000000
lo-shu range --start -1000 --end 1000000000000000 --number 3 --limit 3 --format json
```

The last example returns −1000, −991 and −982. The CLI streams a JSON object per line. Use a limit before writing large files. Shell argument length, time, RAM and text layout all have limits. For very long strings call the Python API. The benchmark and property tests sample the infinite domain. Only the finite calendar was checked exhaustively.

[Benchmark samples](../reports/benchmarks/decimal.json) · [Python API](PYTHON.md) · [Calendar sources](REFERENCES.md)
