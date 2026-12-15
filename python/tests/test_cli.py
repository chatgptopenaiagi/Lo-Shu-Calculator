import json

import pytest
from lo_shu_calculator.cli import main
from lo_shu_calculator.square import translations


@pytest.mark.parametrize("lang", ["en", "ro", "de"])
def test_controls(capsys, lang):
    t = translations(lang)["strings"]
    assert main(["--help", "--language", lang]) == 0
    assert t["help"] in capsys.readouterr().out
    assert main(["calculate", "--date", "0001-01-02", "--language", lang]) == 0
    output = capsys.readouterr().out
    assert t["disclaimer"] in output and "11 − 0 = 11" in output
    assert main(["calculate", "--date", "9999-12-31", "--language", lang]) == 0
    assert t["future"] in capsys.readouterr().out
    assert (
        main(["compare", "--dates", "2001-02-04", "1992-03-16", "2007-02-04", "--language", lang])
        == 0
    )
    output = capsys.readouterr().out
    assert "8 + 8 + 2 = 18" in output and "8 + 5 + 2 = 15" in output
    assert t["observation"] in output
    for cmd in (
        ["year", "1.2"],
        ["calculate", "--date", "invalid"],
        ["range", "--start", "3", "--end", "4", "--limit", "0"],
        ["profile", "--number", "20"],
    ):
        assert main(cmd + ["--language", lang]) == 2
        failure = capsys.readouterr()
        assert failure.err and not failure.out and "Traceback" not in failure.err


def test_cli_machine(capsys):
    year = "-" + "9" * 5500
    assert main(["year", year, "--format", "json"]) == 0
    doc = json.loads(capsys.readouterr().out)
    assert doc["schema"] == "lo-shu/1"
    assert doc["result"]["year"] == year
    assert doc["result"]["number"] == 2
    assert doc["result"]["matching_years"][2] == year
    assert (
        main(
            [
                "range",
                "--start",
                "-2",
                "--end",
                "9" * 5500,
                "--number",
                "4",
                "--limit",
                "3",
                "--format",
                "json",
            ]
        )
        == 0
    )
    rows = [json.loads(line)["result"] for line in capsys.readouterr().out.splitlines()]
    assert [r["year"] for r in rows] == ["-2", "7", "16"]
    assert all(r["number"] == 4 for r in rows)
