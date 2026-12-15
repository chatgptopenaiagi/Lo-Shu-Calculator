"""Inspect the Git index or a specific commit. Emit paths and rule names only."""

from __future__ import annotations

import argparse
import re
import subprocess
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parents[1]
BINARY = {".png", ".jpg", ".ttf", ".ico"}
# The JPEG encoder writes these three numeric image parameters (1, 0, 0).
# Match the entire 56-byte EXIF payload and its JPEG marker length.
ENCODER_PARAMETERS = bytes.fromhex(
    "ffe1003a4578696600004d4d002a000000080003511000010000000101000000"
    "51110004000000010000000051120004000000010000000000000000"
)
DENY = {
    ".venv",
    ".work",
    ".env",
    ".gradle",
    ".dart_tool",
    "node_modules",
    "dist",
    "build",
    "local.properties",
    "key.properties",
    "__pycache__",
    "signing",
}
EXTENSIONS = {
    ".key",
    ".p12",
    ".pfx",
    ".jks",
    ".keystore",
    ".dpapi",
    ".pem",
    ".cer",
    ".crt",
    ".apk",
    ".aab",
    ".exe",
    ".dll",
    ".so",
    ".appimage",
    ".deb",
    ".zip",
    ".whl",
    ".log",
    ".db",
    ".sqlite",
    ".sqlite3",
    ".pyc",
    ".kdbx",
    ".ovpn",
    ".dmp",
}
CHECKS = {
    "local path": rb"(?i)(?:[A-Z]:[\\/]+(?:Users|xampp|LocalAI|develop)[\\/]|/(?:Users|home)/[^/\s]+/)",
    "private key": rb"-----BEGIN (?:[A-Z0-9 ]+ )?PRIVATE KEY-----",
    "token": rb"(?:gh[pours]_[0-9a-zA-Z]{30,}|github_pat_[A-Za-z0-9_]{40,}|sk-[A-Za-z0-9_-]{32,}|AKIA[A-Z0-9]{16}|AIza[0-9A-Za-z_-]{35})",
    "URL credentials": rb"\bhttps?://[^\s/:@]{2,}:[^@\s/]{2,}@",
    "password assignment": rb"""(?i)(?:password|storepass|secret|api[_-]?key)\s*[=:]\s*["'][A-Za-z0-9/+=._-]{10,}["']""",
    "camera location": b"GPS(?:Latitude|Longitude)",
}


def git(*args: str) -> bytes:
    return subprocess.check_output(["git", *args], cwd=ROOT)


def review(name: str, data: bytes) -> list[str]:
    path = PurePosixPath(name.lower())
    issues = []
    if (
        set(path.parts) & DENY
        or path.suffix in EXTENSIONS
        or path.name.startswith(".env.")
        or ".local." in path.name
        or path.name.endswith(".tar.gz")
    ):
        issues.append("local file or release artifact")
    if path.suffix not in BINARY:
        try:
            content = data.decode("utf-8-sig")
            if "\0" in content or "\ufffd" in content:
                issues.append("unexpected character")
        except UnicodeDecodeError:
            issues.append("unexpected binary")
    if path.suffix == ".jpg" and b"Exif\0\0" in data.replace(ENCODER_PARAMETERS, b"", 1):
        issues.append("image metadata requires inspection")
    for rule, pattern in CHECKS.items():
        if re.search(pattern, data):
            issues.append(rule)
    return issues


def audit(revision: str | None) -> None:
    tree = git("ls-tree", "-r", "-z", revision) if revision else git("ls-files", "-s", "-z")
    records = []
    for row in tree.split(b"\0"):
        if not row:
            continue
        meta, name = row.decode("utf8").split("\t", 1)
        mode, a, b = meta.split()
        if mode not in ("100644", "100755") or (not revision and b != "0"):
            raise SystemExit(f"Review non-file or unresolved entry {name}")
        records.append((name, b if revision else a))
    if not records:
        raise SystemExit("Empty tree")
    stream = subprocess.run(
        ["git", "cat-file", "--batch"],
        input="".join(sha + "\n" for _, sha in records).encode(),
        capture_output=True,
        check=True,
        cwd=ROOT,
    ).stdout
    offset = 0
    flagged = 0
    for name, sha in records:
        end = stream.index(b"\n", offset)
        actual, kind, size = stream[offset:end].decode().split()
        if kind != "blob" or actual != sha:
            raise RuntimeError("Unexpected Git object")
        offset = end + 1
        data = stream[offset : offset + int(size)]
        offset += int(size) + 1
        for match in review(name, data):
            print(f"{name}  [{match}]")
            flagged += 1
    if flagged:
        raise SystemExit(f"Review {flagged} findings before publication")
    print(
        f"PASS {len(records)} blobs checked for forbidden files, sensitive paths, credential patterns and unexpected metadata"
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--commit")
    audit(parser.parse_args().commit)
