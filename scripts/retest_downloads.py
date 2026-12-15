"""Launch only platform packages pinned by the reviewed source checkout."""

from __future__ import annotations

import argparse
import json
import platform
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import release_files as r
from audit import ROOT
from release import SAFE_TAG, download, fetch


def platform_files(system: str, machine: str):
    cpu = machine.lower()
    if system == "win32" and cpu in ("amd64", "x86_64"):
        return r.GROUPS["Windows"]
    if system == "linux":
        arm = f"{r.PREFIX}-Linux-arm64.tar.gz"
        if cpu in ("arm64", "aarch64"):
            return [arm]
        if cpu == "x86_64":
            return [n for n in r.GROUPS["Linux"] if n != arm]
    raise ValueError(f"No desktop test for {system} {machine}")


def stage(path: Path, tag: str, local: Path | None, expected: dict):
    """Check all bytes before invoking any of the downloaded programs."""
    if local is None:
        fetch(download(tag, path.name), path)
    else:
        shutil.copyfile(local / path.name, path)
    r.require(r.facts(path) == expected, f"Unreviewed payload: {path.name}")
    r.check_binary(path)
    print(f"PASS {path.name} {expected['sha256']}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tag", default=f"v{r.VERSION}")
    parser.add_argument("--local", type=Path, help="Test pinned files from disk instead of GitHub")
    options = parser.parse_args()
    r.require(re.fullmatch(SAFE_TAG, options.tag), "Unexpected release tag")
    evidence = json.loads((ROOT / "reports/verification/platforms.json").read_bytes())
    r.require(evidence["version"] == r.VERSION and evidence["status"] == "PASS", "Stale evidence")
    names = platform_files(sys.platform, platform.machine())
    print(sys.platform, platform.machine(), flush=True)
    with tempfile.TemporaryDirectory() as work:
        target = Path(work)
        for name in names:
            stage(target / name, options.tag, options.local, evidence["files"][name])
        if sys.platform == "win32":
            command = ["pwsh", "-NoProfile", "-File", "scripts/Test-Windows.ps1", "-Dist", work]
        else:
            command = ["bash", "scripts/Test-Linux.sh", work, ".work/release-screen"]
        subprocess.run(command, cwd=ROOT, check=True)


if __name__ == "__main__":
    main()
