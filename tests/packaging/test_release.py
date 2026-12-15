"""Archive verification and privacy rules use only synthetic data."""

import io
import sys
import zipfile
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
import audit
import release
import release_files as r
import retest_downloads as retest


@pytest.mark.parametrize(
    "name",
    [
        "../item",
        "folder/../item",
        "C:/sample",
        "/sample",
        "file\\name",
        "file//name",
        "dir/NUL.txt",
        "a. ",
        "a\tb",
        "a.",
    ],
)
def test_unsafe_path(name):
    with pytest.raises(ValueError):
        r.safe(name)


def test_checksums_require_exact_names_and_full_hashes():
    data = {"notes/read me.txt": r.sha(b"hello"), "year.csv": r.sha(b"1")}
    sums = r.checksum_text(data).encode()
    assert r.read_checksums(sums) == data
    for invalid in [b"", sums + sums, sums[1:], b"xyz", sums.replace(b"year.csv", b"../year.csv")]:
        with pytest.raises(ValueError):
            r.read_checksums(invalid)


def test_duplicate_entry_rejected():
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as z:
        z.writestr("a.txt", b"first")
        z.writestr("A.txt", b"second")
    with zipfile.ZipFile(buf) as z, pytest.raises(ValueError):
        r.check_zip(z)


def test_copy_preserves_bytes_and_checksums(tmp_path):
    payload = tmp_path / "fake"
    payload.write_bytes(bytes(range(256)) * 1024)
    dst = tmp_path / "bundle.zip"
    members = {"doc/a.txt": b"content", "doc/fixture.AppImage": payload}
    stamp = (2026, 1, 1, 0, 0, 0)
    r.write_archive(dst, members, stamp)
    first_hash = r.hash_file(dst)
    with zipfile.ZipFile(dst) as z:
        index = r.check_zip(z, "doc/")
        assert z.getinfo("doc/fixture.AppImage").external_attr >> 16 == 0o100755
        assert index == {"a.txt": r.sha(b"content"), "fixture.AppImage": r.hash_file(payload)}
        assert index["a.txt"] != r.sha(b"changed")
    r.write_archive(dst, members, stamp)
    assert r.hash_file(dst) == first_hash


@pytest.mark.parametrize(
    "name",
    [
        "key.p12",
        "secret.dpapi",
        ".env.dev",
        "app/local.properties",
        "logs/output.log",
        "test.private.key",
        "fixture.apk",
        "build/notes.md",
    ],
)
def test_public_source_review(name):
    assert audit.review(name, b"example only")
    assert not audit.review("tests/synthetic.txt", "Ștefan · ÄÖÜ".encode())


def test_detection_rules_do_not_require_real_secrets():
    for value in (
        b"ghp_" + b"0" * 32,
        b"-----BEGIN " + b"PRIVATE KEY-----",
        b"https://fake" + b":fake@example.invalid",
    ):
        assert audit.review("example.txt", value)


def test_download_names_unique():
    assert len(set(r.NAMES)) == len(r.NAMES) == 19
    assert len(r.BINARIES) == 13
    for name in r.NAMES:
        r.safe(name)
        assert release.download("v1.0.0", name).endswith("/v1.0.0/" + name)


def test_offline_links_after_relocation():
    docs = {
        "README.md": b'<img src="screenshots/test.png">',
        "docs/ro/USER-GUIDE.md": b"[Photo](../../screenshots/test.png)",
        "THIRD_PARTY_NOTICES.md": b"[Terms](assets/licenses/Terms.txt) [Art](docs/ART.md)",
        "docs/ART.md": b"[Root](../README.md) [External](https://example.org)",
        "assets/licenses/Terms.txt": b"Terms",
        "screenshots/test.png": b"",
    }
    release.check_links(docs)
    relocated = release.bundled_directories(docs)
    release.check_links(relocated)
    del relocated["Screenshots/test.png"]
    with pytest.raises(ValueError, match="Broken local link"):
        release.check_links(relocated)


@pytest.mark.parametrize("target", ["Missing.md", "../file", "other%20path", "/absolute"])
def test_offline_links_require_case_sensitive_relative_targets(target):
    with pytest.raises(ValueError, match="Broken local link"):
        release.check_links({"index.md": f"[file]({target})".encode(), "missing.md": b""})


def test_native_packages_exclude_private_inputs():
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as archive:
        archive.writestr("data/app.so", b"file:///V:/app/.dart_tool/registry.dart")
        r.check_private_inputs(archive)
        archive.writestr("lib/x86_64/libapp.so", b"file:///" + b"X:" + b"/Use" + b"rs/example/app")
        with pytest.raises(ValueError, match="local path"):
            r.check_private_inputs(archive)
    with zipfile.ZipFile(io.BytesIO(), "w") as archive:
        archive.writestr("folder/hidden.KeyStore", b"example")
        with pytest.raises(ValueError, match="Private input"):
            r.check_private_inputs(archive)


def test_native_downloads_are_disjoint_and_complete():
    windows = retest.platform_files("win32", "AMD64")
    arm = retest.platform_files("linux", "aarch64")
    x64 = retest.platform_files("linux", "x86_64")
    assert windows == r.GROUPS["Windows"]
    assert len(arm) == 1 and arm[0].endswith("arm64.tar.gz")
    assert not set(x64).intersection(arm)
    assert set(arm + x64) == set(r.GROUPS["Linux"])
    with pytest.raises(ValueError):
        retest.platform_files("linux", "i386")


def test_unreviewed_download_rejected_before_launch(tmp_path):
    dest = tmp_path / "test" / r.WHEEL
    dest.parent.mkdir()
    (tmp_path / r.WHEEL).write_bytes(b"unexpected content")
    with pytest.raises(ValueError, match="Unreviewed payload"):
        retest.stage(dest, "v1.0.0", tmp_path, {"bytes": 18, "sha256": "0" * 64})
