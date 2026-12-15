"""Install the actual release wheel in a new interpreter environment, without a network."""

import json
import os
import subprocess
import sys
import tempfile
import venv
import zipfile
from pathlib import Path


def check(directory: Path) -> None:
    if not __debug__:
        raise RuntimeError("Run tests without -O")
    wheel = directory.resolve() / "lo_shu_calculator-1.0.0-py3-none-any.whl"
    with zipfile.ZipFile(wheel) as z:
        assert not z.testzip()
        assert all(
            path.startswith(
                ("lo_shu_calculator/", "lo_shu_calculator-1.0.0.dist-info/", "lo_shu_data/")
            )
            for path in z.namelist()
        )
        assert "lo_shu_data/cli.json" in z.namelist()
    with tempfile.TemporaryDirectory() as work:
        root = Path(work)
        venv.EnvBuilder(with_pip=True).create(root / "clean")
        bin_dir = root / "clean" / ("Scripts" if os.name == "nt" else "bin")
        python = bin_dir / ("python.exe" if os.name == "nt" else "python")
        cli = bin_dir / ("lo-shu.exe" if os.name == "nt" else "lo-shu")
        env = {
            k: v
            for k, v in os.environ.items()
            if k not in ("PYTHONPATH", "PYTHONHOME", "VIRTUAL_ENV")
        }
        env.update(PYTHONUTF8="1", PIP_NO_INDEX="1", PIP_DISABLE_PIP_VERSION_CHECK="1")

        def execute(*args):
            return subprocess.run(
                args,
                cwd=work,
                env=env,
                check=True,
                encoding="utf-8",
                text=True,
                capture_output=True,
                timeout=90,
            ).stdout

        execute(python, "-I", "-m", "pip", "install", "--no-deps", "--no-index", wheel)
        execute(python, "-I", "-m", "pip", "check")
        assert execute(cli, "--version").strip() == "1.0.0"
        assert execute(python, "-I", "-m", "lo_shu_calculator", "square").splitlines() == [
            "4 9 2",
            "3 5 7",
            "8 1 6",
        ]
        assert (
            execute(
                python,
                "-I",
                "-c",
                """from datetime import date
import lo_shu_calculator as lo
assert lo.calculate(date(1990,6,15)) == 1
assert lo.get_profile(1,language='en')['element']=='Water'
assert lo.calculate_year(1)==lo.calculate_year(1000000)==1
assert lo.calculate_year(1800)==lo.calculate_year(9999)==2
assert lo.calculate_year(-1000)==3
assert lo.calculate_year('123456789012345678901234567890')==2
assert lo.calculate_year('-' + '9'*1000000)==2
print('OK')
""",
            ).strip()
            == "OK"
        )
        examples = [
            ("calculate --date 1990-06-15 --language en", "1 · Water"),
            ("calculate --date 0001-02-04 --language ro", "1 · Apa"),
            ("year 1800", "2 · Earth"),
            ("year 9999", "2 · Earth"),
            ("year 1000000000000000000000", "1 · Water"),
            ("year -500", "7 · Lake"),
            ("profile --number 8 --language ro", "8 · Muntele"),
            ("profile --number 9 --language de", "9 · Feuer"),
            ("square", "4 9 2\n3 5 7\n8 1 6"),
            ("verify", "PASS"),
            ("compare --dates 1990-06-15 1988-09-20", "1 + 3 = 4"),
            ("range --start 1000 --end 1100", "1100\t9"),
        ]
        for command, expected in examples:
            out = execute(cli, *command.split())
            assert expected in out, (command, expected)
        result = json.loads(execute(cli, "calculate", "--date", "1990-06-15", "--format", "json"))
        assert result["schema"] == "lo-shu/1" and result["result"]["number"] == 1
        print(
            "PASS offline wheel, package API, million digits, command entry points and 13 examples"
        )


if __name__ == "__main__":
    check(Path(sys.argv[1]) if len(sys.argv) > 1 else Path("dist"))
