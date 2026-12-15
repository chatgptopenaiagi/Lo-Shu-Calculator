"""Assemble from an audited Git commit or verify a local or public release."""

from __future__ import annotations

import argparse
import datetime as dt
import json
import posixpath
import re
import shutil
import subprocess
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

import release_files as r
from audit import ROOT, audit, git
from release_files import require

SAFE_TAG = r"v1\.0\.0(?:-rc\.[1-9][0-9]*)?"
REQUIRED_GUIDES = [
    "USER-GUIDE",
    "MATHEMATICS",
    "INSTALLATION",
    "BUILDING",
    "PYTHON",
    "VERIFICATION",
]


def json_bytes(data):
    return (json.dumps(data, ensure_ascii=False, indent=2) + "\n").encode()


def section(z: zipfile.ZipFile, prefix: str, name: str):
    return json.loads(z.read(prefix + name))


def documentation(names):
    return {
        name
        for name in names
        if name in r.REQUIRED_DOCS
        or name.startswith(
            (
                "docs/",
                "screenshots/",
                "assets/licenses/",
                "reports/",
                "shared/schemas/",
                "shared/test-vectors/",
            )
        )
    }


def manifest(z: zipfile.ZipFile, prefix: str, paths):
    output = {}
    for entry in paths:
        name = entry.removeprefix(prefix)
        output[name] = z.read(entry)
    return output


def check_links(files: dict[str, bytes]):
    """Resolve local Markdown links and HTML images as a case-sensitive reader would."""
    for path, data in files.items():
        if not path.endswith(".md"):
            continue
        markup = data.decode("utf-8")
        for target in re.findall(r'(?:\]\(|(?:src|href)=")([^"\s)]+)', markup):
            parts = urllib.parse.urlsplit(target)
            if parts.scheme in ("https", "http", "mailto") or not parts.path:
                continue
            relative = urllib.parse.unquote(parts.path)
            name = posixpath.normpath(posixpath.join(posixpath.dirname(path), relative))
            require(
                name in files or any(candidate.startswith(name + "/") for candidate in files),
                f"Broken local link in {path}: {target}",
            )


def bundled_directories(docs):
    """Keep Markdown links working while exposing separate top-level folders."""
    result = {}
    for name, value in docs.items():
        dest = "Documentation/" + name
        if name.startswith("screenshots/"):
            dest = name.replace("screenshots/", "Screenshots/", 1)
        elif name.endswith(".md"):
            up = "../" * (name.count("/") + 1)
            text = value.decode("utf-8")
            for before in ("../screenshots/", "screenshots/", "../../screenshots/"):
                text = text.replace("](" + before, "](" + up + "Screenshots/")
                text = text.replace('src="' + before, 'src="' + up + "Screenshots/")
            value = text.encode("utf-8")
        result[dest] = value
        if name.startswith("assets/licenses/") or name in ("THIRD_PARTY_NOTICES.md", "LICENSE"):
            if name == "THIRD_PARTY_NOTICES.md":
                value = value.replace(b"](assets/licenses/", b"](")
                value = value.replace(b"](docs/", b"](../Documentation/docs/")
            result["Licenses/" + name.split("/")[-1]] = value
        if name.startswith("reports/"):
            result["Verification/" + name.removeprefix("reports/")] = value
    return result


def pack(dist: Path, tag: str):
    require(
        not git("status", "--porcelain"),
        "Commit the reviewed source and verification evidence first",
    )
    require(
        dist.is_dir() and {p.name for p in dist.iterdir()} <= set(r.NAMES),
        "Use a dedicated dist directory",
    )
    head = git("rev-parse", "HEAD").decode().strip()
    audit(head)
    commit_time = int(git("show", "-s", "--format=%ct", head))
    timestamp = dt.datetime.fromtimestamp(commit_time, dt.timezone.utc).timetuple()[:6]
    platform_dir = ROOT / "reports/verification"
    evidence = {n: json.loads((platform_dir / n).read_bytes()) for n in r.EVIDENCE}
    platforms = evidence["platforms.json"]
    require(
        platforms["files"] == {n: r.facts(dist / n) for n in r.BINARIES},
        "Built files differ from reviewed evidence. Retest and record the precise files.",
    )
    require(evidence["cross-check.json"]["calendar_dates"] == 3652059, "Calendar proof missing")
    require(evidence["exports.json"]["report_files"] == 180, "Report proof missing")
    require(all(v["status"] == "PASS" for v in evidence.values()), "Incomplete verification")
    for n in r.BINARIES:
        r.check_binary(dist / n)
    work = ROOT / ".work"
    work.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=work) as temp:
        stage = Path(temp)
        src_prefix = r.SOURCE[:-4] + "/"
        subprocess.run(
            [
                "git",
                "archive",
                "--format=zip",
                f"--prefix={src_prefix}",
                "--output",
                str(stage / r.SOURCE),
                head,
            ],
            cwd=ROOT,
            check=True,
        )
        with zipfile.ZipFile(stage / r.SOURCE) as src:
            source_paths = r.check_zip(src, src_prefix)
            require(src.comment.decode() == head, "Source revision mismatch")
            docs = manifest(src, src_prefix, [src_prefix + n for n in documentation(source_paths)])
            readme = src.read(src_prefix + "docs/README-FIRST.txt")
            notes = src.read(src_prefix + r.NOTES)
        require(set(r.REQUIRED_DOCS) <= docs.keys(), "Incomplete documentation")
        require(
            f"releases/download/{tag}/".encode() in notes, "Release notes target a different tag"
        )
        r.write_archive(
            stage / r.DOCS, {r.DOCS[:-4] + "/" + n: value for n, value in docs.items()}, timestamp
        )
        (stage / r.NOTES).write_bytes(notes)
        indexed = {n: dist / n if n in r.BINARIES else stage / n for n in r.INDEXED}
        receipt = {
            "schema": "lo-shu-build/1",
            "version": r.VERSION,
            "tag": tag,
            "repository": r.URL,
            "source_commit": head,
            "status": "PASS",
            "scope": "Verified builds and explicitly listed environments only. See limitations for untested systems. Checksums of the receipt and full ZIP are external.",
            "checks": {key: val for key, val in platforms.items() if key != "files"},
            "calendar": evidence["cross-check.json"],
            "exports": evidence["exports.json"],
            "artifacts": {n: r.facts(p) for n, p in indexed.items()},
        }
        (stage / r.RECEIPT).write_bytes(json_bytes(receipt))
        full = bundled_directories(docs)
        for group, names in r.GROUPS.items():
            for n in names:
                full[group + "/" + n] = dist / n
        full["Source-Code/" + r.SOURCE] = stage / r.SOURCE
        full["Verification/" + r.RECEIPT] = stage / r.RECEIPT
        full["README-FIRST.txt"] = readme
        full[r.NOTES] = notes
        full[r.SUMS] = r.checksum_text(
            {
                name: r.hash_file(obj) if isinstance(obj, Path) else r.sha(obj)
                for name, obj in full.items()
            }
        ).encode("utf-8")
        r.write_archive(
            stage / r.FULL, {r.FULL[:-4] + "/" + n: obj for n, obj in full.items()}, timestamp
        )
        checksums = {n: r.hash_file(path) for n, path in indexed.items()}
        for name in (r.RECEIPT, r.FULL):
            checksums[name] = r.hash_file(stage / name)
        (stage / r.SUMS).write_bytes(r.checksum_text(checksums).encode())
        for name in (r.SOURCE, r.DOCS, r.NOTES, r.RECEIPT, r.FULL, r.SUMS):
            (stage / name).replace(dist / name)
    return verify(dist, tag, head)


def verify(dist: Path, tag: str, commit=None):
    require({p.name for p in dist.iterdir()} == set(r.NAMES), "Unexpected file set")
    require(
        all(not p.is_symlink() and p.is_file() for p in dist.iterdir()),
        "Only regular files are accepted",
    )
    checks = r.read_checksums((dist / r.SUMS).read_bytes())
    files = {n: r.facts(dist / n) for n in r.NAMES}
    require(
        checks == {n: f["sha256"] for n, f in files.items() if n != r.SUMS},
        "External hash mismatch",
    )
    receipt = json.loads((dist / r.RECEIPT).read_bytes())
    require(
        receipt["tag"] == tag and receipt["version"] == r.VERSION and receipt["status"] == "PASS",
        "Receipt mismatch",
    )
    require(
        receipt["repository"] == r.URL and re.fullmatch("[0-9a-f]{40}", receipt["source_commit"]),
        "Unexpected repository or commit",
    )
    if commit:
        require(commit == receipt["source_commit"], "Unexpected release commit")
    require(receipt["artifacts"] == {n: files[n] for n in r.INDEXED}, "Receipt payload mismatch")
    for n in r.BINARIES:
        r.check_binary(dist / n)
    with zipfile.ZipFile(dist / r.SOURCE) as z:
        prefix = r.SOURCE[:-4] + "/"
        source = r.check_zip(z, prefix)
        require(z.comment.decode() == receipt["source_commit"], "Source archive revision mismatch")
        needed = {
            "app/lib/main.dart",
            "pyproject.toml",
            "scripts/release.py",
            "AGENTS.md",
            *r.REQUIRED_DOCS,
        }
        require(needed <= source.keys(), "Source incomplete")
        require(source[r.NOTES] == checks[r.NOTES], "Unexpected release notes")
        for code in r.LANGUAGES:
            folder = "docs/" if code == "en" else f"docs/{code}/"
            require(
                all(folder + k + ".md" in source for k in REQUIRED_GUIDES),
                f"Missing guide for {code}",
            )
            require(f"shared/lo_shu_data/profiles/{code}.json" in source, "Missing profiles")
        for key in r.EVIDENCE:
            proof = section(z, prefix, "reports/verification/" + key)
            if key == "platforms.json":
                require(
                    proof.pop("files") == {n: files[n] for n in r.BINARIES},
                    "Untested platform file",
                )
                require(proof == receipt["checks"], "Platform review mismatch")
            else:
                record = "calendar" if key == "cross-check.json" else "exports"
                require(
                    proof == receipt[record] and proof["status"] == "PASS", "Verification mismatch"
                )
        intro = z.read(prefix + "docs/README-FIRST.txt")
    with zipfile.ZipFile(dist / r.DOCS) as z:
        prefix = r.DOCS[:-4] + "/"
        actual = r.check_zip(z, prefix)
        require(
            actual == {n: source[n] for n in documentation(source)},
            "Documentation differs from source",
        )
        docdata = manifest(z, prefix, [prefix + n for n in actual])
    bundled = bundled_directories(docdata)
    check_links(docdata)
    check_links(bundled)
    expected = {n: r.sha(value) for n, value in bundled.items()}
    expected.update(
        {group + "/" + n: checks[n] for group, names in r.GROUPS.items() for n in names}
    )
    expected["Source-Code/" + r.SOURCE] = checks[r.SOURCE]
    expected["Verification/" + r.RECEIPT] = checks[r.RECEIPT]
    expected[r.NOTES] = checks[r.NOTES]
    expected["README-FIRST.txt"] = r.sha(intro)
    with zipfile.ZipFile(dist / r.FULL) as z:
        prefix = r.FULL[:-4] + "/"
        content = r.check_zip(z, prefix)
        content.pop(r.SUMS)
        require(content == expected, "Unexpected bundled files")
        require(
            set(r.FOLDERS) == {n.split("/", 1)[0] for n in content if "/" in n}, "Missing directory"
        )
        require(r.read_checksums(z.read(prefix + r.SUMS)) == content, "Internal hash mismatch")
    notes = (dist / r.NOTES).read_text(encoding="utf-8")
    for name in r.NAMES:
        require(download(tag, name) in notes, "Missing direct link in release notes: " + name)
    print(
        f"PASS {len(files)} release files, {len(source)} source files, {len(actual)} documentation files, {len(content)} inner checksums"
    )
    return {
        "status": "PASS",
        "commit": receipt["source_commit"],
        "tag": tag,
        "files": files,
        "source_files": len(source),
        "documentation_files": len(actual),
        "full_package_files_hashed": len(content),
    }


def download(tag, name):
    return f"{r.URL}/releases/download/{tag}/{name}"


def fetch(url, dest=None):
    """Public verification deliberately sends no token or local user data."""
    req = urllib.request.Request(url, headers={"User-Agent": "Lo-Shu-Calculator-release-check/1.0"})
    for trial in range(5):
        try:
            with urllib.request.urlopen(req, timeout=120) as response:
                require(
                    response.status == 200 and response.url.startswith("https://"), "HTTP failure"
                )
                if dest is None:
                    return json.load(response)
                with dest.open("wb") as target:
                    shutil.copyfileobj(response, target, 1024 * 1024)
                size = response.headers.get("Content-Length")
                if size and int(size) != dest.stat().st_size:
                    raise OSError("Truncated transfer")
            return None
        except (urllib.error.URLError, TimeoutError, OSError):
            if trial == 4:
                raise
            time.sleep(2**trial)


def public(tag, local=None):
    api = f"https://api.github.com/repos/{r.REPO}"
    repo = fetch(api)
    require(
        repo["full_name"] == r.REPO and not repo["private"] and repo["visibility"] == "public",
        "Repository visibility mismatch",
    )
    release = fetch(f"{api}/releases/tags/{tag}")
    require(
        release["tag_name"] == tag
        and not release["draft"]
        and release["prerelease"] == ("-rc." in tag),
        "Tag or release state mismatch",
    )
    require(release["html_url"] == f"{r.URL}/releases/tag/{tag}", "Unexpected release URL")
    commit = fetch(f"{api}/commits/{tag}")["sha"]
    assets = release["assets"]
    require(
        len(assets) == len(r.NAMES) and {a["name"] for a in assets} == set(r.NAMES),
        "Uploaded files differ from release manifest",
    )
    total = 0
    links = {}
    with tempfile.TemporaryDirectory() as temp:
        dest = Path(temp)
        for obj in sorted(assets, key=lambda item: item["name"]):
            name = obj["name"]
            path = dest / name
            url = download(tag, name)
            require(
                url == obj["browser_download_url"] and obj["state"] == "uploaded",
                "Invalid asset URL",
            )
            require(0 < obj["size"] < 1024**3, "Unexpected file size")
            fetch(url, path)
            values = r.facts(path)
            require(values["bytes"] == obj["size"], f"Server size mismatch for {name}")
            require(
                "sha256:" + values["sha256"] == obj.get("digest"),
                f"GitHub digest mismatch for {name}",
            )
            if local:
                require(values == r.facts(local / name), f"Different local file {name}")
            total += values["bytes"]
            links[name] = url
            print(f"PASS {name}  {values['bytes']}  {values['sha256']}", flush=True)
        proof = verify(dest, tag, commit)
        require(all(link in release["body"] for link in links.values()), "Missing release links")
        proof.update(
            {
                "verified_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
                "visibility": "public",
                "repository": r.URL,
                "release": release["html_url"],
                "anonymous_bytes": total,
                "urls": links,
                "compared_to_local": local is not None,
            }
        )
    return proof


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("pack", "verify", "public"))
    parser.add_argument("--dist", type=Path)
    parser.add_argument("--tag", default="v" + r.VERSION)
    parser.add_argument("--report", type=Path, help="Local evidence path outside dist")
    options = parser.parse_args()
    require(re.fullmatch(SAFE_TAG, options.tag), "Invalid release tag")
    dist = (options.dist or ROOT / "dist").resolve()
    if options.report:
        require(
            not options.report.resolve().is_relative_to(dist),
            "Keep generated evidence outside dist",
        )
    if options.action == "pack":
        proof = pack(dist, options.tag)
    elif options.action == "verify":
        proof = verify(dist, options.tag)
    else:
        proof = public(options.tag, dist if options.dist else None)
    if options.report:
        options.report.parent.mkdir(parents=True, exist_ok=True)
        options.report.write_bytes(json_bytes(proof))


if __name__ == "__main__":
    main()
