"""Exact, civil-date-independent arithmetic for annual principal numbers."""

from __future__ import annotations

import re
from collections.abc import Iterator
from datetime import date
from typing import TypeAlias

Year: TypeAlias = int | str
_DECIMAL = re.compile(r"[+-]?[0-9]+")
_ISO = re.compile(r"[0-9]{4}-[0-9]{2}-[0-9]{2}")


def decimal_text(value: Year) -> str:
    """Canonical decimal form, including ints beyond the CPython conversion limit."""
    if type(value) is int:
        try:
            return str(value)
        except ValueError:
            number = abs(value)
            chunks = []
            while number:
                number, chunk = divmod(number, 10**18)
                chunks.append(f"{chunk:018d}")
            return ("-" if value < 0 else "") + "".join(reversed(chunks)).lstrip("0")
    if not isinstance(value, str) or not _DECIMAL.fullmatch(value):
        raise ValueError("Expected a signed decimal integer")
    digits = value.lstrip("+-").lstrip("0") or "0"
    return "-" + digits if value[0] == "-" and digits != "0" else digits


def _integer(value: Year) -> int:
    if type(value) is int:
        return value
    text = decimal_text(value)
    digits = text.lstrip("-")
    n = 0
    for start in range(0, len(digits), 18):
        chunk = digits[start : start + 18]
        n = n * 10 ** len(chunk) + int(chunk)
    return -n if text.startswith("-") else n


def calculate_year(year: Year) -> int:
    """Compute N(Y). Decimal strings are scanned without constructing a big integer."""
    if type(year) is int:
        return 1 + (1 - year) % 9
    if not isinstance(year, str) or not _DECIMAL.fullmatch(year):
        raise ValueError("Expected a signed decimal integer")
    remainder = 0
    for i in range(int(year[0] in "+-"), len(year)):
        remainder = (remainder * 10 + ord(year[i]) - 48) % 9
    if year[0] == "-":
        remainder = -remainder
    return 1 + (1 - remainder) % 9


def digit_reduction(value: Year) -> int:
    """Add decimal digits repeatedly, restoring the original sign at the end."""
    digits = decimal_text(value)
    sign = -1 if digits[0] == "-" else 1
    digits = digits.lstrip("-")
    while len(digits) > 1:
        digits = str(sum(ord(d) - 48 for d in digits))
    return sign * int(digits)


def calculate_digits(year: Year) -> int:
    """Independent signed digit-sum method, including year zero."""
    return digit_reduction(11 - digit_reduction(year))


def explain_year(year: Year) -> dict:
    """Return exact steps. A long first sum is described compactly to limit copies."""
    text = decimal_text(year)
    steps = []
    digits = text.lstrip("-")
    while len(digits) > 1:
        total = str(sum(ord(d) - 48 for d in digits))
        expr = " + ".join(digits) if len(digits) <= 64 else "Σ digits(|Y|)"
        steps.append(f"{expr} = {total}")
        digits = total
    root = int(digits)
    if text.startswith("-"):
        root = -root
        steps.append(f"−{digits} = {root}")
    difference = 11 - root
    label = f"({root})" if root < 0 else str(root)
    steps.append(f"11 − {label} = {difference}")
    while difference > 9:
        total = sum(map(int, str(difference)))
        steps.append(f"{' + '.join(str(difference))} = {total}")
        difference = total
    number = calculate_year(text)
    if difference != number:
        raise ArithmeticError("Annual methods disagree")
    return {
        "year": text,
        "signed_digit_root": root,
        "steps": steps,
        "modular": f"1 + ((1 − ({text})) mod 9) = {number}",
        "number": number,
    }


def parse_date(value: str) -> date:
    """Parse an ASCII YYYY-MM-DD civil date, with no time or time zone."""
    if not isinstance(value, str) or not _ISO.fullmatch(value):
        raise ValueError("Expected YYYY-MM-DD")
    return date.fromisoformat(value)


def adjusted_year(birth_date: date) -> int:
    """Take the previous year through February 3. The result can be zero."""
    if not isinstance(birth_date, date):
        raise TypeError("Expected a date")
    return birth_date.year - int((birth_date.month, birth_date.day) < (2, 4))


def calculate(birth_date: date) -> int:
    """Return the annual number for the calendar fields as given, without UTC conversion."""
    return calculate_year(adjusted_year(birth_date))


def explain(birth_date: date, *, today: date | None = None) -> dict:
    """Explain a date and flag dates in the future as hypothetical."""
    civil = date(birth_date.year, birth_date.month, birth_date.day)
    return {
        "date": civil.isoformat(),
        "hypothetical": civil > (today or date.today()),
        "adjusted_year": str(adjusted_year(civil)),
        **explain_year(adjusted_year(civil)),
    }


def valid_number(number: int) -> int:
    """Reject bools, floats and values outside the nine categories."""
    if type(number) is not int or not 1 <= number <= 9:
        raise ValueError("Expected a number from 1 through 9")
    return number


def explore_years(start: Year, end: Year, number: int | None = None) -> Iterator[tuple[int, int]]:
    """Yield an inclusive ascending or descending range, jumping directly to matches."""
    year, last = _integer(start), _integer(end)
    step = 1 if year <= last else -1
    if number is not None:
        delta = (calculate_year(year) - valid_number(number)) * step % 9
        year += step * delta
        step *= 9
    while year <= last if step > 0 else year >= last:
        yield year, calculate_year(year)
        year += step


def nine_year_cycle(year: Year) -> list[tuple[int, int]]:
    """Return nine consecutive years, starting with the supplied mathematical year."""
    first = _integer(year)
    return list(explore_years(first, first + 8))


def matching_years(year: Year, radius: int = 2) -> Iterator[int]:
    """Yield matching principal years, including the center and radius cycles each way."""
    if type(radius) is not int or radius < 0:
        raise ValueError("Expected a nonnegative cycle radius")
    origin = _integer(year)
    for k in range(-radius, radius + 1):
        yield origin + 9 * k
