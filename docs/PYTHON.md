# Python package and command line

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/PYTHON.md) · [Deutsch](de/PYTHON.md)

Install the universal Python wheel as described in [Installation](INSTALLATION.md). The runtime is pure Python 3.10+ and includes versioned JSON data. There is no dependency on Flutter, an internet service or a database. The source project uses `pyproject.toml` at the repository root so the wheel and the GUI can package the same files.

## API

On older Windows code pages, use `python -X utf8 example.py` when redirecting the sample’s output to a file. The `lo-shu` launcher selects UTF-8 itself.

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

* `calculate` and `adjusted_year` take a `datetime.date`. Supplying a datetime uses its date fields as given. `parse_date` requires exactly YYYY-MM-DD. `explain(day, today=...)` accepts an optional comparison date for reproducible future flags.
* `calculate_year`, `digit_reduction`, `calculate_digits` and `explain_year` accept a signed decimal string or a Python integer. Booleans, floats, fractions, spaces and separators are invalid. Use `decimal_text` to format very large integers without changing interpreter-wide limits.
* `position` returns one-based row and column. `lines` enumerates eight lines. `SQUARE` is the original arrangement. `element` returns a stable identifier. `get_profile` adds localized labels, symbols, cycle examples and the disclaimer. Valid numbers are 1–9 and languages are `en`, `ro` and `de`.
* `explore_years` yields inclusive pairs lazily. Iterating an enormous interval still takes time. `matching_years` emits equally spaced matching years, while `nine_year_cycle` covers nine consecutive years.
* `compare` takes a nonempty iterable of dates and returns counts and arithmetic for the group and all unordered pairs. Pair indices are zero-based. Pair storage grows quadratically with group size.

## CLI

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

Add `--language de` or `--language ro` after the subcommand. Use `lo-shu --help --language de` for help. Ranges support `--number 8` and `--limit 12`. JSON ranges print one object per line. `verify` is a quick consistency check. [Full verification](VERIFICATION.md) uses both implementations.

The [Python envelope](../shared/schemas/python-v1.json) has `schema`, `version` and `result`. Years in date explanations and range output are decimal strings. `to_json` also converts integers outside ±(2⁵³ − 1) to text. The application has separate [report](../shared/schemas/report-v1.json) and [year table](../shared/schemas/years-v1.json) schemas. Shell history may retain arguments. Use fictional examples in shared environments.
