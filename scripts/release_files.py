"""Release manifest and byte-level checks. No platform executables are run here."""

from __future__ import annotations

import hashlib
import io
import posixpath
import re
import tarfile
import zipfile
from pathlib import Path

from audit import CHECKS

VERSION = "1.0.0"
REPO = "chatgptopenaiagi/Lo-Shu-Calculator"
URL = f"https://github.com/{REPO}"
PREFIX = f"Lo-Shu-Calculator-{VERSION}"
SOURCE = f"{PREFIX}-Source.zip"
DOCS = f"{PREFIX}-Documentation.zip"
FULL = f"{PREFIX}-Full-Package.zip"
SUMS = "SHA256SUMS.txt"
RECEIPT = "BUILD-VERIFICATION.json"
NOTES = "RELEASE-NOTES.md"
WHEEL = f"lo_shu_calculator-{VERSION}-py3-none-any.whl"
SDIST = f"lo_shu_calculator-{VERSION}.tar.gz"
DEB = f"lo-shu-calculator_{VERSION}_amd64.deb"
GROUPS = {
    "Windows": [f"{PREFIX}-Windows-x64.exe", f"{PREFIX}-Windows-Portable.zip"],
    "Android": [
        f"{PREFIX}-Android{suffix}.apk" for suffix in ("", "-arm64-v8a", "-armeabi-v7a", "-x86_64")
    ]
    + [f"{PREFIX}-Android.aab"],
    "Linux": [
        f"{PREFIX}-Linux-x86_64.AppImage",
        f"{PREFIX}-Linux-x86_64.tar.gz",
        f"{PREFIX}-Linux-arm64.tar.gz",
        DEB,
    ],
    "Python": [WHEEL, SDIST],
}
BINARIES = tuple(name for group in GROUPS.values() for name in group)
INDEXED = (*BINARIES, SOURCE, DOCS, NOTES)
NAMES = (*INDEXED, RECEIPT, FULL, SUMS)
LANGUAGES = ("en", "ro", "de")
README = ("README.md", "README.ro.md", "README.de.md")
REQUIRED_DOCS = {
    *README,
    "LICENSE",
    "PRIVACY.md",
    "SECURITY.md",
    "THIRD_PARTY_NOTICES.md",
    "CONTRIBUTING.md",
    "CHANGELOG.md",
    "CITATION.cff",
    "assets/logo/lo-shu.svg",
    "app/assets/icons/logo.png",
}
EVIDENCE = ("cross-check.json", "exports.json", "platforms.json")
FOLDERS = (*GROUPS, "Source-Code", "Documentation", "Screenshots", "Licenses", "Verification")


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def stream_hash(stream):
    digest = hashlib.sha256()
    for chunk in iter(lambda: stream.read(1024 * 1024), b""):
        digest.update(chunk)
    return digest.hexdigest()


def hash_file(path: Path):
    with path.open("rb") as src:
        return stream_hash(src)


def facts(path: Path):
    return {"bytes": path.stat().st_size, "sha256": hash_file(path)}


def checksum_text(mapping):
    return "".join(f"{digest}  {name}\n" for name, digest in sorted(mapping.items()))


def read_checksums(data: bytes):
    values = {}
    for line in data.decode("utf-8").splitlines():
        match = re.fullmatch(r"([0-9a-f]{64})  (.+)", line)
        require(match, "Malformed checksum line")
        digest, name = match.groups()
        require(name not in values, f"Repeated checksum for {name}")
        safe(name)
        values[name] = digest
    require(values, "Empty checksum file")
    return values


def safe(name: str):
    """Check portable paths before opening or extracting archive entries."""
    name = name.removesuffix("/")
    require(bool(name) and not name.startswith("/") and "\\" not in name, "Unsafe archive path")
    for item in name.split("/"):
        require(
            item not in ("", ".", "..")
            and item[-1] not in " ."
            and not re.search(r'[:<>|?*"\x00-\x1f]', item)
            and not re.match(r"^(?:com\d|lpt\d|con|aux|nul|prn)(\.|$)", item, re.IGNORECASE),
            "Unsafe archive component",
        )


def check_zip(z: zipfile.ZipFile, prefix=""):
    """Read every compressed stream. Reject paths that collide on Windows."""
    entries = {}
    seen = set()
    for item in z.infolist():
        name = item.filename
        safe(name)
        require(name.startswith(prefix), f"Unexpected root {name}")
        key = name.casefold().rstrip("/")
        require(key not in seen and not item.flag_bits & 1, f"Duplicate or encrypted entry {name}")
        require((item.external_attr >> 16) & 0o170000 != 0o120000, f"ZIP link {name}")
        seen.add(key)
        if item.is_dir():
            continue
        with z.open(item) as src:
            entries[name[len(prefix) :]] = stream_hash(src)
    require(entries, "Empty ZIP")
    return entries


def check_tar(path: Path):
    names = set()
    with tarfile.open(path, "r:gz") as t:
        for entry in t:
            safe(entry.name)
            require(entry.name not in names, f"Repeated path {entry.name}")
            names.add(entry.name)
            if entry.issym():
                require(not entry.linkname.startswith("/"), "Absolute link")
                resolved = posixpath.normpath(
                    posixpath.join(posixpath.dirname(entry.name), entry.linkname)
                )
                require(resolved.startswith(entry.name.split("/", 1)[0] + "/"), "Escaping link")
                safe(resolved)
            elif entry.isfile():
                with t.extractfile(entry) as src:
                    stream_hash(src)
            else:
                require(entry.isdir(), "Unexpected type in tar")
    if path.name == SDIST:
        root = SDIST.removesuffix(".tar.gz")
        required = [
            "pyproject.toml",
            "LICENSE",
            "PKG-INFO",
            "python/src/lo_shu_calculator/cli.py",
            *(f"shared/lo_shu_data/profiles/{code}.json" for code in LANGUAGES),
        ]
    else:
        root = path.name.removesuffix(".tar.gz")
        required = [
            "AppRun",
            "lo_shu_calculator",
            "lib/libflutter_linux_gtk.so",
            "data/flutter_assets/assets/art/8.jpg",
            "Licenses/PDFium.txt",
        ]
        with tarfile.open(path, "r:gz") as tar:
            for n in required[:2]:
                require(tar.getmember(f"{root}/{n}").mode & 0o111, f"Missing executable mode {n}")
    for n in required:
        require(f"{root}/{n}" in names, f"Missing {root}/{n}")


def check_private_inputs(z: zipfile.ZipFile):
    """Keep signing materials and local Flutter source paths out of public packages."""
    for member in z.namelist():
        require(
            not member.lower().endswith(
                (".p12", ".pfx", ".jks", ".keystore", ".dpapi", ".key", ".sqlite", ".sqlite3")
            ),
            f"Private input in package: {member}",
        )
        if member.endswith(("/app.so", "/libapp.so", "/libapp.so.sym")):
            data = z.read(member)
            for rule in ("local path", "token", "private key", "password assignment"):
                require(not re.search(CHECKS[rule], data), f"Review {member} for {rule}")


def check_binary(path: Path):
    name = path.name
    require(name in BINARIES and path.stat().st_size > 10000, f"Unknown or empty artifact {name}")
    if name.endswith((".apk", ".aab", ".zip", ".whl")):
        with zipfile.ZipFile(path) as z:
            names = check_zip(z)
            check_private_inputs(z)
        if name.endswith(".apk"):
            required = [
                "AndroidManifest.xml",
                "classes.dex",
                "assets/flutter_assets/assets/art/1.jpg",
            ]
        elif name.endswith(".aab"):
            required = [
                "BundleConfig.pb",
                "base/manifest/AndroidManifest.xml",
                "META-INF/MANIFEST.MF",
            ]
        elif name == WHEEL:
            required = [
                "lo_shu_calculator/cli.py",
                "lo_shu_data/mathematics.json",
                *(f"lo_shu_data/translations/{code}.json" for code in LANGUAGES),
            ]
        else:
            required = [
                "lo_shu_calculator.exe",
                "flutter_windows.dll",
                "pdfium.dll",
                "vcruntime140.dll",
                "data/flutter_assets/assets/art/1.jpg",
                "Licenses/PDFium.txt",
            ]
        require(set(required) <= names.keys(), f"Missing payload in {name}")
    elif name.endswith(".tar.gz"):
        check_tar(path)
    else:
        with path.open("rb") as handle:
            raw = handle.read(64)
        if name.endswith(".exe"):
            require(raw.startswith(b"MZ"), "Invalid Windows installer")
        elif name == DEB:
            require(raw.startswith(b"!<arch>\ndebian-binary"), "Invalid Debian package")
        else:
            require(
                raw.startswith(b"\x7fELF") and raw[8:11] == b"AI\x02", "Invalid type 2 AppImage"
            )


def write_archive(path: Path, members: dict, timestamp: tuple):
    """Encode stable paths and timestamps. Already packed payloads are stored verbatim."""
    with zipfile.ZipFile(path, "w", allowZip64=True) as z:
        for name, value in sorted(members.items()):
            safe(name)
            item = zipfile.ZipInfo(name, timestamp)
            item.create_system = 3
            mode = 0o755 if name.endswith((".AppImage", ".sh")) else 0o644
            item.external_attr = (0o100000 | mode) << 16
            is_payload = isinstance(value, Path)
            item.compress_type = (
                zipfile.ZIP_STORED
                if is_payload or name.endswith((".jpg", ".png"))
                else zipfile.ZIP_DEFLATED
            )
            stream = value.open("rb") if is_payload else io.BytesIO(value)
            with stream as src, z.open(item, "w") as dst:
                for part in iter(lambda: src.read(1024 * 1024), b""):
                    dst.write(part)
