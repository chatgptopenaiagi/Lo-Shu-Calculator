"""Measure only streaming reduction on a pre-constructed synthetic input."""

import json
import platform
import shutil
import subprocess
import sys
import time
from pathlib import Path
from statistics import median

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "python/src"), str(ROOT / "shared")]
from lo_shu_calculator import calculate_digits, calculate_year


def main():
    year = "-" + "1234567890" * 100000
    samples = []
    for trial in range(9):
        before = time.perf_counter_ns()
        value = calculate_year(year)
        elapsed = (time.perf_counter_ns() - before) // 1000
        if value != 2:
            raise ArithmeticError("Unexpected residue")
        if trial >= 2:
            samples.append(elapsed)
    if calculate_digits(year) != 2:
        raise ArithmeticError("Digit method mismatch")
    dart = shutil.which("dart")
    if not dart:
        raise RuntimeError("Dart SDK is required")
    result = {
        "status": "PASS",
        "scope": "One signed number of 1,000,000 decimal digits, in memory. Median of seven after two warm-ups. No parsing of dates, rendering, I/O or startup time.",
        "host": f"{platform.system()} {platform.machine()}",
        "fixture": "minus sign followed by 1234567890 repeated 100000 times",
        "number": 2,
        "methods_agree": True,
        "measurements": [
            {
                "runtime": f"{platform.python_implementation()} {platform.python_version()}",
                "median_microseconds": median(samples),
                "samples_microseconds": sorted(samples),
            },
            json.loads(
                subprocess.check_output([dart, "run", "tool/benchmark.dart"], cwd=ROOT / "app")
            ),
        ],
    }
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
