"""Public interface to the offline Lo Shu Calculator."""

import json
from datetime import date

from .arithmetic import (
    adjusted_year,
    calculate,
    calculate_digits,
    calculate_year,
    decimal_text,
    digit_reduction,
    explain,
    explain_year,
    explore_years,
    matching_years,
    nine_year_cycle,
    parse_date,
)
from .square import (
    SQUARE,
    compare,
    element,
    get_profile,
    lines,
    opposite,
    position,
    transformations,
    verify_square,
)

__version__ = "1.0.0"


def to_json(value: object) -> str:
    """Serialize a result with a versioned envelope. Unsafe JSON integers become strings."""

    def clean(item: object) -> object:
        if type(item) is int and abs(item) > 2**53 - 1:
            return decimal_text(item)
        if isinstance(item, date):
            return item.isoformat()
        if isinstance(item, dict):
            return {k: clean(v) for k, v in item.items()}
        if isinstance(item, (list, tuple)):
            return [clean(v) for v in item]
        return item

    return json.dumps(
        {"schema": "lo-shu/1", "version": __version__, "result": clean(value)},
        ensure_ascii=False,
        allow_nan=False,
    )


__all__ = [
    "SQUARE",
    "adjusted_year",
    "calculate",
    "calculate_digits",
    "calculate_year",
    "compare",
    "decimal_text",
    "digit_reduction",
    "element",
    "explain",
    "explain_year",
    "explore_years",
    "get_profile",
    "lines",
    "matching_years",
    "nine_year_cycle",
    "opposite",
    "parse_date",
    "position",
    "to_json",
    "transformations",
    "verify_square",
]
