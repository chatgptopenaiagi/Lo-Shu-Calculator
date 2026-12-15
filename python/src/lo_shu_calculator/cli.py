"""Command-line entry point. All data are bundled in the wheel."""

import argparse
import sys
from itertools import islice

from . import __version__, to_json
from .arithmetic import (
    calculate_digits,
    calculate_year,
    decimal_text,
    explain,
    explain_year,
    explore_years,
    matching_years,
    parse_date,
)
from .square import SQUARE, compare, get_profile, transformations, translations, verify_square


def main(argv: list[str] | None = None) -> int:
    """Dispatch a command without persisting user-supplied values."""
    parser = argparse.ArgumentParser(prog="lo-shu", description=__doc__)
    parser.add_argument("--version", action="version", version=__version__)
    commands = parser.add_subparsers(dest="command", required=True)
    for name in ("calculate", "year", "profile", "compare", "range", "square", "verify"):
        command = commands.add_parser(name)
        command.add_argument("--language", choices=["en", "ro", "de"], default="en")
        command.add_argument("--format", choices=["text", "json"], default="text")
        if name == "calculate":
            command.add_argument("--date", required=True, metavar="YYYY-MM-DD")
        elif name == "year":
            command.add_argument("year")
        elif name == "profile":
            command.add_argument("--number", required=True, type=int, choices=range(1, 10))
        elif name == "compare":
            command.add_argument("--dates", required=True, nargs="+")
        elif name == "range":
            command.add_argument("--start", required=True)
            command.add_argument("--end", required=True)
            command.add_argument("--number", type=int, choices=range(1, 10))
            command.add_argument("--limit", type=int, help="Stop after this many results")
    args = parser.parse_args(argv)
    locale = translations(args.language)
    t = locale["strings"]
    output_json = args.format == "json"
    try:
        if args.command == "range":
            if args.limit is not None and args.limit < 1:
                return _error(t["invalidYear"])
            rows = explore_years(args.start, args.end, args.number)
            if args.limit is not None:
                rows = islice(rows, args.limit)
            if not output_json:
                print(t["yearNote"])
            for year, number in rows:
                text = decimal_text(year)
                print(
                    to_json({"year": text, "number": number})
                    if output_json
                    else f"{text}\t{number}"
                )
            return 0
        if args.command == "verify":
            if not all(verify_square(s) for s in transformations()) or not all(
                calculate_digits(y) == calculate_year(y) == calculate_year(y - 9)
                for y in range(-9999, 10000)
            ):
                return _error("FAIL")
            print(to_json({"status": "PASS"}) if output_json else "PASS")
            return 0
        if args.command == "square":
            print(
                to_json(SQUARE)
                if output_json
                else "\n".join(" ".join(map(str, row)) for row in SQUARE)
            )
            return 0
        if args.command == "compare":
            dates = [parse_date(s) for s in args.dates]
            data = compare(dates)
            data["hypothetical"] = [explain(d)["hypothetical"] for d in dates]
            if output_json:
                print(to_json(data))
            else:
                if any(data["hypothetical"]):
                    print(t["future"])
                print(" + ".join(map(str, data["numbers"])), "=", data["sum"])
                print(
                    t["mean"], str(data["mean"]).replace(".", "," if args.language != "en" else ".")
                )
                print(t["reduction"], data["reduced_sum"])
                print(t["observation"])
            return 0
        result = {}
        if args.command == "calculate":
            result = explain(parse_date(args.date))
        elif args.command == "year":
            result = explain_year(args.year)
        number = result["number"] if result else args.number
        profile = get_profile(number, args.language)
        if result:
            result["matching_years"] = [decimal_text(n) for n in matching_years(result["year"])]
        if output_json:
            print(
                to_json(
                    {
                        **result,
                        "profile": profile,
                        "language": args.language,
                        "convention": t["yearNote"]
                        if args.command != "calculate"
                        else t["boundary"],
                    }
                )
            )
            return 0
        if args.command == "calculate":
            print(result["date"], "→", t["adjusted"], result["year"])
            if result["hypothetical"]:
                print(t["future"])
            print(t["boundary"])
        elif args.command == "year":
            print(t["yearNote"])
        if result:
            print(*result["steps"], result["modular"], sep="\n")
        print(f"{number} · {profile['name']} {profile['trigram'] or ''} · {profile['archetype']}")
        print(f"{profile['element']} · {profile['direction']} · {profile['family']}")
        if args.command != "year":
            for key in locale["sections"]:
                value = profile[key]
                print(f"\n{t[key]}\n{', '.join(value) if isinstance(value, list) else value}")
            print(t["disclaimer"])
        return 0
    except ValueError:
        return _error(
            t["invalidDate" if args.command in ("calculate", "compare") else "invalidYear"]
        )


def _error(message: str) -> int:
    print(message, file=sys.stderr)
    return 2
