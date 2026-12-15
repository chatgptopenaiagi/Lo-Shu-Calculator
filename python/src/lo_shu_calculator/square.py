"""Relationships in the order-three Lo Shu square. Coordinates are one-based."""

from __future__ import annotations

import json
from collections import Counter
from collections.abc import Iterable
from datetime import date
from importlib.resources import files
from itertools import combinations

from .arithmetic import adjusted_year, calculate, digit_reduction, valid_number


def _read(name: str) -> dict:
    return json.loads(files("lo_shu_data").joinpath(*name.split("/")).read_text(encoding="utf-8"))


_DATA = _read("mathematics.json")
Square = tuple[tuple[int, ...], ...]
SQUARE: Square = tuple(map(tuple, _DATA["square"]))


def position(number: int, square: Square = SQUARE) -> tuple[int, int]:
    """Return one-based (row, column), measured from the top left."""
    valid_number(number)
    for r, row in enumerate(square, 1):
        if number in row:
            return r, row.index(number) + 1
    raise ValueError("Number absent from square")


def opposite(number: int) -> int:
    """Return the number related by a half turn. The center is its own opposite."""
    return 10 - valid_number(number)


def element(number: int) -> str:
    """Return a stable lowercase identifier."""
    valid_number(number)
    return next(key for key, values in _DATA["elements"].items() if number in values)


def lines(square: Square = SQUARE) -> Square:
    """Rows, columns and both diagonals in display order."""
    return (
        *map(tuple, square),
        *zip(*square),
        tuple(square[i][i] for i in range(3)),
        tuple(square[2 - i][i] for i in range(3)),
    )


def transformations(square: Square = SQUARE) -> tuple[Square, ...]:
    """The four clockwise rotations, followed by the four rotated mirror images."""
    result = []
    for grid in (square, tuple(row[::-1] for row in square)):
        for _ in range(4):
            result.append(tuple(map(tuple, grid)))
            grid = tuple(zip(*grid[::-1]))
    return tuple(result)


def verify_square(square: Square = SQUARE) -> bool:
    """Check normality, line sums, center, total, mean and opposite symmetry."""
    if len(square) != 3 or any(len(row) != 3 for row in square):
        return False
    values = [n for row in square for n in row]
    return (
        all(type(n) is int for n in values)
        and sorted(values) == list(range(1, 10))
        and sum(values) == 45 == 5 * len(values)
        and square[1][1] == 5
        and all(sum(line) == 15 for line in lines(square))
        and all(a + b == 10 for a, b in zip(values, values[::-1]))
    )


def translations(language: str) -> dict:
    """Load an independent copy of the interface and educational content."""
    if language not in ("en", "ro", "de"):
        raise ValueError("Use en, ro or de")
    return _read(f"translations/{language}.json")


def get_profile(number: int, language: str = "en") -> dict:
    """Look up localized symbolic material, including an illustrative recurring cycle."""
    valid_number(number)
    locale = translations(language)
    profile = _read(f"profiles/{language}.json")["profiles"][number - 1]
    key = element(number)
    base = 2000 + (9 - number)
    return {
        **profile,
        "element_id": key,
        "element": locale["elements"][key]["label"],
        "symbol": _DATA["symbols"][number - 1],
        "trigram": _DATA["trigrams"][number - 1],
        "position": position(number),
        "opposite": opposite(number),
        "example_years": [str(base + i * 9) for i in range(-2, 3)],
        "disclaimer": locale["strings"]["disclaimer"],
    }


def compare(dates: Iterable[date]) -> dict:
    """Descriptive group arithmetic and unordered pairs, with no predictive scoring."""
    people = list(dates)
    if not people:
        raise ValueError("At least one date is required")
    years = list(map(adjusted_year, people))
    numbers = list(map(calculate, people))
    elements = list(map(element, numbers))
    pairs = []
    for i, j in combinations(range(len(people)), 2):
        a, b = numbers[i], numbers[j]
        gap = abs(years[i] - years[j])
        pairs.append(
            {
                "indices": [i, j],
                "birth_gap": abs(people[i].year - people[j].year),
                "adjusted_gap": gap,
                "complete_cycles": gap // 9,
                "remaining_years": gap % 9,
                "same_number": a == b,
                "same_element": elements[i] == elements[j],
                "opposite": opposite(a) == b,
                "shared_lines": [line for line in lines() if a in line and b in line],
            }
        )
    total = sum(numbers)
    return {
        "numbers": numbers,
        "elements": elements,
        "number_counts": dict(Counter(numbers)),
        "element_counts": dict(Counter(elements)),
        "sum": total,
        "reduced_sum": digit_reduction(total),
        "mean": total / len(numbers),
        "pairs": pairs,
    }
