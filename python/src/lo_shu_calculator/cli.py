"""Command-line entry point. All data are bundled in the wheel."""

import argparse
import json
import sys
from importlib.resources import files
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


class _Parser(argparse.ArgumentParser):
    """Keep usage errors localizable and avoid repeating user input on stderr."""

    def error(self, message: str) -> None:
        raise ValueError("invalid command")


def _help(t: dict, cli: dict, lang: str) -> None:
    examples = [
        ("calculate --date 1990-06-15", t["calculate"]),
        ("year -500", t["extended"]),
        ("profile --number 8", t["openProfile"]),
        ("compare --dates 2001-02-04 2007-02-04", t["compare"]),
        ("range --start -100 --end 100 --number 8 --limit 12", t["range"]),
        ("square", t["square"]),
        ("verify", cli["cliMath"]),
    ]
    print(f"Lo Shu Calculator {__version__} · {t['help']}")
    print(t["lead"])
    for command, label in examples:
        print(f"\n{label}\n  lo-shu {command} --language {lang}")
    print("\n--language en / ro / de    --format text / json    --version    --help")
    print(cli["limitHelp"], cli["cliJSON"], t["yearNote"], t["integerNote"], sep="\n")


def entrypoint() -> int:
    """Use UTF-8 for redirected files, including on Windows consoles."""
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8")
    try:
        return main()
    except BrokenPipeError:
        return 0


def main(argv: list[str] | None = None) -> int:
    """Dispatch a command without persisting user-supplied values."""
    argv = sys.argv[1:] if argv is None else argv
    requested = "en"
    for i, flag in enumerate(argv):
        if flag == "--language" and i + 1 < len(argv):
            requested = argv[i + 1]
        elif flag.startswith("--language="):
            requested = flag.partition("=")[2]
    lang = requested if requested in ("en", "ro", "de") else "en"
    locale = translations(lang)
    t = locale["strings"]
    cli = json.loads(files("lo_shu_data").joinpath("cli.json").read_text(encoding="utf-8"))[lang]
    if "-h" in argv or "--help" in argv:
        _help(t, cli, lang)
        return 0
    parser = _Parser(prog="lo-shu", add_help=False, allow_abbrev=False)
    parser.add_argument("--version", action="version", version=__version__)
    commands = parser.add_subparsers(dest="command", required=True)
    for name in ("calculate", "year", "profile", "compare", "range", "square", "verify"):
        command = commands.add_parser(name, add_help=False, allow_abbrev=False)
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
            command.add_argument("--limit", type=int)
    try:
        args = parser.parse_args(argv)
    except ValueError:
        return _error(cli["cliSyntax"])
    output_json = args.format == "json"
    try:
        if args.command == "range":
            if args.limit is not None and args.limit < 1:
                return _error(cli["limitHelp"])
            rows = explore_years(args.start, args.end, args.number)
            if args.limit is not None:
                rows = islice(rows, args.limit)
            if not output_json:
                print(t["yearNote"], t["integerNote"], sep="\n")
            for year, number in rows:
                text = decimal_text(year)
                print(
                    to_json({"year": text, "number": number, "convention": t["yearNote"]})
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
            data["disclaimer"] = t["disclaimer"]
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
                for pair in data["pairs"]:
                    i, j = pair["indices"]
                    print(f"#{i + 1} · #{j + 1}")
                    for label, field in (
                        ("birthGap", "birth_gap"),
                        ("adjustedGap", "adjusted_gap"),
                        ("cycles", "complete_cycles"),
                        ("remainder", "remaining_years"),
                    ):
                        print(t[label], pair[field])
                    for label, field in (
                        ("sameNumber", "same_number"),
                        ("sameElement", "same_element"),
                        ("opposite", "opposite"),
                    ):
                        if pair[field]:
                            print(t[label])
                    for line in pair["shared_lines"]:
                        print(" + ".join(map(str, line)), "=", sum(line))
                print(t["observation"])
                print(t["disclaimer"])
            return 0
        result = {}
        if args.command == "calculate":
            result = explain(parse_date(args.date))
        elif args.command == "year":
            result = explain_year(args.year)
        number = result["number"] if result else args.number
        profile = get_profile(number, args.language)
        if output_json:
            if result:
                result["matching_years"] = [decimal_text(n) for n in matching_years(result["year"])]
            if result.get("hypothetical"):
                result["notice"] = t["future"]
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
            d = parse_date(result["date"])
            day = f"{d.day}." if lang == "de" else str(d.day)
            print(
                day,
                locale["months"][d.month - 1],
                f"{d.year:04d}",
                "→",
                t["adjusted"],
                result["year"],
            )
            if result["hypothetical"]:
                print(t["future"])
            print(t["boundary"])
        elif args.command == "year":
            print(t["yearNote"], t["integerNote"], t["signedMethod"], sep="\n")
        if result:
            print(*result["steps"], result["modular"], sep="\n")
        print(f"{number} · {profile['name']} {profile['trigram'] or ''} · {profile['archetype']}")
        print(f"{profile['element']} · {profile['direction']} · {profile['family']}")
        if args.command == "calculate":
            print(
                t["sameYears"], " · ".join(decimal_text(y) for y in matching_years(result["year"]))
            )
        elif args.command == "profile":
            print(t["sameYears"], " · ".join(profile["example_years"]))
            print(t["yearNote"])
        if args.command != "year":
            for key in locale["sections"]:
                value = profile[key]
                print(f"\n{t[key]}\n{', '.join(value) if isinstance(value, list) else value}")
        print(t["disclaimer"])
        return 0
    except ValueError:
        return _error(
            cli["cliDate"] if args.command in ("calculate", "compare") else t["invalidYear"]
        )


def _error(message: str) -> int:
    print(message, file=sys.stderr)
    return 2
