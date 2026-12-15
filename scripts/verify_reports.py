"""Independent offline checks of files exported by Flutter's actual report writers."""

from __future__ import annotations

import csv
import json
import re
import sys
import zipfile
from html import unescape
from pathlib import Path
from xml.etree import ElementTree as ET

import pymupdf
from jsonschema import Draft202012Validator, FormatChecker

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "python/src"), str(ROOT / "shared")]
import lo_shu_calculator as lo


def schema(name):
    raw = json.loads((ROOT / f"shared/schemas/{name}-v1.json").read_bytes())
    Draft202012Validator.check_schema(raw)
    return Draft202012Validator(raw, format_checker=FormatChecker())


def compact(s):
    return "".join(s.split())


def check_pdf(path, doc, content):
    with pymupdf.open(path) as pdf:
        assert len(pdf) == 3, path
        texts = []
        for page in pdf:
            assert abs(page.rect.width - 595.28) < 1 and abs(page.rect.height - 841.89) < 1
            assert not page.get_links()
            assert page.get_images()
            assert page.get_fonts()
            for font in page.get_fonts():
                assert font[2] == "Type0" and pdf.extract_font(font[0])[3], (path, font)
            words = page.get_text("words")
            assert words
            for x0, y0, x1, y1, *_ in words:
                assert (
                    25 < x0 <= x1 < page.rect.width - 25 and 18 < y0 <= y1 < page.rect.height - 18
                ), (path, x0, y0, x1, y1)
            texts.append(page.get_text())
        full = compact("".join(texts))
        assert "\ufffd" not in full
        if doc["trigram"] is not None:
            assert doc["trigram"] in full
        for expected in content:
            assert compact(expected) in full, (path, expected[:40])
        return len(pdf)


def check_docx(path, doc, content):
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
        for name in z.namelist():
            if name.endswith((".xml", ".rels")):
                root = ET.fromstring(z.read(name))
                assert all(el.get("TargetMode") != "External" for el in root.iter())
        root = ET.fromstring(z.read("word/document.xml"))
        assert len(root.findall(".//{*}tbl")) == 2
        full = compact("".join(el.text or "" for el in root.findall(".//{*}t")))
        assert z.read("word/media/logo.png").startswith(b"\x89PNG")
        assert (
            z.read("word/media/print.jpg")
            == (ROOT / f"app/assets/art/{doc['number']}.jpg").read_bytes()
        )
        if doc["trigram"] is not None:
            assert (
                z.read("word/media/trigram.png")
                == (ROOT / f"app/assets/icons/trigram{doc['number']}.png").read_bytes()
            )
            assert any(doc["trigram"] in el.get("descr", "") for el in root.iter())
        for expected in content:
            assert compact(expected) in full, (path, expected[:40])


def read_csv(path):
    assert path.read_bytes().startswith(b"\xef\xbb\xbf")
    with path.open(encoding="utf-8-sig", newline="") as src:
        rows = list(csv.reader(src, strict=True))
    assert all(len(row) == len(rows[0]) for row in rows)
    for row in rows:
        assert not any(re.match(r"^\s*[-+@=＝＋＠－]", cell) for cell in row)
    return rows


def check(folder):
    if not __debug__:
        raise RuntimeError("Run without -O")
    report_schema = schema("report")
    year_schema = schema("years")
    total = pages = 0
    for code in ("en", "ro", "de"):
        for target in [*range(1, 10), "future"]:
            base = folder / f"{code}-{target}"
            doc = json.loads(base.with_suffix(".json").read_bytes())
            report_schema.validate(doc)
            date = lo.parse_date(doc["date"])
            assert doc["language"] == code
            assert doc["number"] == lo.calculate(date)
            assert doc["adjusted_year"] == str(lo.adjusted_year(date))
            assert doc["hypothetical"] == (target == "future")
            assert doc["cycle"] == list(map(str, lo.matching_years(lo.adjusted_year(date))))
            reference = lo.get_profile(doc["number"], code)
            assert all(value == reference[key] for key, value in doc["profile"].items())
            assert doc["disclaimer"] == reference["disclaimer"]
            content = [
                doc["title"],
                doc["disclaimer"],
                doc["calculation"]["modular"],
                *doc["calculation"]["steps"],
            ]
            if doc["hypothetical"]:
                content.append(doc["notice"])
            if doc["name"]:
                content.append(doc["name"])
            for key, value in doc["profile"].items():
                if key == "number":
                    continue
                content.extend(value if isinstance(value, list) else [value])
            pages += check_pdf(base.with_suffix(".pdf"), doc, content)
            check_docx(base.with_suffix(".docx"), doc, content)
            html = base.with_suffix(".html").read_text("utf-8")
            assert "default-src 'none'" in html and "<script" not in html.lower()
            assert all(x.startswith("data:image/") for x in re.findall(r'src="([^"]*)"', html))
            rows = read_csv(base.with_suffix(".csv"))
            if target == 3:
                assert any(row[1].startswith("'=1+1") for row in rows)
            text = base.with_suffix(".txt").read_text("utf-8")
            for item in content:
                assert (
                    item in text and item in unescape(html) and any(item in row[1] for row in rows)
                ), (base, item[:55])
            total += 1
        doc = json.loads((folder / f"{code}-years.json").read_bytes())
        year_schema.validate(doc)
        rows = read_csv(folder / f"{code}-years.csv")
        assert len(rows) == len(doc["results"]) + 1
        for row, result in zip(rows[1:], doc["results"]):
            assert row[0].removeprefix("'") == result["year"]
            assert row[3].removeprefix("'") == result["comparison"]["year"]
            assert (
                lo.calculate_year(result["year"])
                == result["number"]
                == result["comparison"]["number"]
            )
        assert len(doc["results"][0]["year"]) == 5001
    print(
        json.dumps(
            {
                "status": "PASS",
                "reports": total,
                "formats": 6,
                "report_files": total * 6,
                "year_table_files": 6,
                "pdf_A4_pages": pages,
                "locales": ["en", "ro", "de"],
            },
            indent=2,
        )
    )


if __name__ == "__main__":
    check(Path(sys.argv[1]))
