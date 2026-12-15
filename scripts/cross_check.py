"""Differential verification over every civil date and deterministic long integers."""

from __future__ import annotations

import hashlib
import json
import random
import subprocess
import sys
import tempfile
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "python/src"), str(ROOT / "shared")]
import lo_shu_calculator as lo


def main():
    if not __debug__:
        raise RuntimeError("Run without -O so that verification cannot be disabled")
    rng = random.Random(1271)
    pairs = [
        (r["year"], str(-(10**30)))
        for r in json.loads((ROOT / "shared/test-vectors/annual.json").read_bytes())["years"]
    ]
    for _ in range(800):
        y = rng.getrandbits(rng.randint(1, 4096)) * rng.choice([-1, 1])
        k = rng.getrandbits(rng.randint(1, 4096)) * rng.choice([-1, 1])
        pairs.append((str(y), str(k)))
    pairs.extend([("9" * 10000, "-1" + "0" * 9999), ("-1" + "0" * 9999, "+" + "8" * 9999)])
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "dates.bin"
        import shutil

        dart = shutil.which("dart")
        if not dart:
            raise RuntimeError("Dart SDK is required for cross-checks")
        lines = subprocess.run(
            [dart, "run", "tool/cross_check.dart", str(path)],
            cwd=ROOT / "app",
            input="".join(f"{y} {k}\n" for y, k in pairs),
            capture_output=True,
            check=True,
            text=True,
        ).stdout.splitlines()
        count = date.max.toordinal()
        assert int(lines[0]) == count == 3652059
        assert len(lines) == len(pairs) + 1
        for line, (year, k) in zip(lines[1:], pairs):
            a, b, moved, c, d = line.split()
            n = lo.calculate_year(year)
            assert 1 <= n <= 9 and n == lo.calculate_digits(year) == int(a) == int(b) == int(
                c
            ) == int(d)
            shift = lo.arithmetic._integer(year) + 9 * lo.arithmetic._integer(k)
            assert moved == lo.decimal_text(shift) and n == lo.calculate_year(shift)
        raw = path.read_bytes()
        assert len(raw) == count * 4
        roots = [lo.calculate_digits(y) for y in range(10000)]
        histogram = [0] * 9
        for ordinal in range(1, count + 1):
            civil = date.fromordinal(ordinal)
            y = civil.year - int(ordinal - date(civil.year, 1, 1).toordinal() < 34)
            n = lo.calculate(civil)
            i = (ordinal - 1) * 4
            assert (raw[i] * 256 + raw[i + 1]) == y == lo.adjusted_year(civil), civil
            assert raw[i + 2] == roots[y] == n == (2 - y - 1) % 9 + 1, civil
            assert raw[i + 3] == civil.weekday(), civil
            histogram[n - 1] += 1
        receipt = {
            "status": "PASS",
            "minimum": date.min.isoformat(),
            "maximum": date.max.isoformat(),
            "calendar_dates": count,
            "years": 9999,
            "annual_counts": histogram,
            "date_record": "adjusted year (uint16 big endian), number, zero-based Monday weekday",
            "sha256": hashlib.sha256(raw).hexdigest(),
            "sampled_signed_offset_pairs": len(pairs),
            "seed": 1271,
            "longest_sample_decimal_digits": 10000,
            "integer_domain_exhaustive": False,
        }
        print(json.dumps(receipt, indent=2))
        if len(sys.argv) > 1:
            Path(sys.argv[1]).write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
