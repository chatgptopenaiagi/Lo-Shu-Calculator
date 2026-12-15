import json
from datetime import date, datetime, timedelta, timezone
from itertools import islice
from pathlib import Path

import lo_shu_calculator as lo
import pytest
from hypothesis import given, settings
from hypothesis import strategies as st

V = json.loads((Path(__file__).parents[2] / "shared/test-vectors/annual.json").read_bytes())


@pytest.mark.parametrize("row", V["years"])
def test_year(row):
    y = row["year"]
    assert (
        lo.calculate_year(y)
        == lo.calculate_digits(y)
        == lo.explain_year(y)["number"]
        == row["number"]
    )


@pytest.mark.parametrize("row", V["dates"])
def test_dates(row):
    d = lo.parse_date(row["date"])
    assert lo.adjusted_year(d) == row["adjusted"]
    assert lo.calculate(d) == lo.calculate_digits(row["adjusted"]) == row["number"]


@pytest.mark.parametrize("s", V["invalidDates"])
def test_bad_dates(s):
    with pytest.raises(ValueError):
        lo.parse_date(s)


@pytest.mark.parametrize("s", [*V["invalidYears"], 3.14, True, None, b"1"])
def test_bad_years(s):
    for method in (lo.calculate_year, lo.calculate_digits, lo.explain_year):
        with pytest.raises(ValueError):
            method(s)


@pytest.mark.parametrize("y", V["leap"] + V["common"])
def test_leap(y):
    if y in V["leap"]:
        assert lo.adjusted_year(date(y, 2, 29)) == y
    else:
        with pytest.raises(ValueError):
            date(y, 2, 29)


def test_date_fields_and_steps():
    for h in (-12, 0, 14):
        assert lo.calculate(datetime(2001, 2, 4, tzinfo=timezone(timedelta(hours=h)))) == 8
    assert lo.explain(date.max, today=date(2000, 1, 1))["hypothetical"]
    assert not lo.explain(date.min, today=date.min)["hypothetical"]
    assert lo.explain(date(1990, 6, 15))["steps"] == [
        "1 + 9 + 9 + 0 = 19",
        "1 + 9 = 10",
        "1 + 0 = 1",
        "11 − 1 = 10",
        "1 + 0 = 1",
    ]
    assert lo.explain(date.min)["steps"] == ["11 − 0 = 11", "1 + 1 = 2"]


def test_all_years():
    for y in range(1, 10000):
        for d, adjusted in (
            (date(y, 1, 1), y - 1),
            (date(y, 2, 3), y - 1),
            (date(y, 2, 4), y),
            (date(y, 12, 31), y),
        ):
            assert lo.adjusted_year(d) == adjusted
            assert (
                lo.calculate(d)
                == lo.calculate_digits(adjusted)
                == lo.calculate_year(adjusted - 9 * 10**120)
            )


@given(st.integers(-(10**512), 10**512), st.integers(-(10**2048), 10**2048))
@settings(max_examples=400, deadline=None)
def test_infinite_samples(year, k):
    n = lo.calculate_year(year)
    assert 1 <= n <= 9
    for v in (year, year + 9 * k):
        assert lo.calculate_digits(v) == lo.calculate_year(str(v)) == n


def test_limits_and_streaming():
    for sign in ("", "-"):
        digits = sign + "9" * 1_000_000
        assert lo.calculate_year(digits) == lo.calculate_digits(digits) == 2
    huge = 10**5000
    assert lo.decimal_text(-huge) == "-1" + 5000 * "0"
    assert lo.calculate_digits(huge) == 1
    assert list(lo.explore_years(lo.decimal_text(huge), huge + 2)) == lo.nine_year_cycle(huge)[:3]
    assert list(islice(lo.explore_years(0, huge, 8), 2)) == [(3, 8), (12, 8)]
    assert list(lo.matching_years(-1)) == [-19, -10, -1, 8, 17]
    assert json.loads(lo.to_json(lo.explain_year(huge)))["result"]["year"] == lo.decimal_text(huge)


def test_ranges():
    for a, b in ((-100, 100), (125, -50), (1, 1)):
        rows = list(lo.explore_years(a, b))
        assert len(rows) == abs(b - a) + 1
        for n in range(1, 10):
            assert list(lo.explore_years(a, b, n)) == [r for r in rows if r[1] == n]


def test_square():
    variants = lo.transformations()
    assert len(set(variants)) == 8
    assert lo.SQUARE == ((4, 9, 2), (3, 5, 7), (8, 1, 6))
    assert lo.lines()[-1] == (8, 5, 2)
    assert not lo.verify_square(((1,) * 3,) * 3)
    assert not lo.verify_square(((4, 9, 2), (3, 5, 7), (8, True, 6)))
    for square in variants:
        assert lo.verify_square(square)
        assert all(sum(x) == 15 for x in lo.lines(square))
        for n in range(1, 10):
            r, c = lo.position(n, square)
            assert square[3 - r][3 - c] == lo.opposite(n) == 10 - n
    assert [lo.element(n) for n in range(1, 10)] == [
        "water",
        "earth",
        "wood",
        "wood",
        "earth",
        "metal",
        "metal",
        "earth",
        "fire",
    ]


def test_comparison():
    r = lo.compare([date(y, 6, 1) for y in (2001, 1992, 2007)])
    assert r["numbers"] == [8, 8, 2]
    assert r["number_counts"] == {8: 2, 2: 1} and r["element_counts"] == {"earth": 3}
    assert (r["sum"], r["reduced_sum"], r["mean"]) == (18, 9, 6)
    assert r["pairs"][0]["complete_cycles"] == 1
    assert r["pairs"][1]["opposite"] and (8, 5, 2) in r["pairs"][1]["shared_lines"]
    q = lo.compare([date(2001, 2, 3), date(2001, 2, 4)])["pairs"][0]
    assert (q["adjusted_gap"], q["birth_gap"]) == (1, 0)
