"""Verify the bundled UI dictionaries, profiles and generated samples."""

import json
import re
import unicodedata
from pathlib import Path

import lo_shu_calculator as lo
import pytest
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "shared/lo_shu_data"
LANGUAGES = ["en", "ro", "de"]
MATH = json.loads((DATA / "mathematics.json").read_bytes())
NAMES = {
    "en": "Water Earth Thunder Wind Center Heaven Lake Mountain Fire",
    "ro": "Apa Pământul Tunetul Vântul Centrul Cerul Lacul Muntele Focul",
    "de": "Wasser Erde Donner Wind Zentrum Himmel See Berg Feuer",
}


def read_clean(path):
    raw = path.read_text("utf-8")
    assert unicodedata.normalize("NFC", raw) == raw
    for bad in ("\ufffd", "Ã", "Â ", "ÅŸ", "â€", "ş", "ţ", "Ş", "Ţ", "TODO", "FIXME"):
        assert bad not in raw
    return json.loads(raw)


def placeholders(text):
    return sorted(re.findall(r"\{[^{}]*\}|%\w|\$\w+", text))


@pytest.mark.parametrize("language", LANGUAGES)
def test_language(language):
    base = read_clean(DATA / "translations/en.json")
    loc = read_clean(DATA / f"translations/{language}.json")
    cli = read_clean(DATA / "cli.json")
    assert loc["language"] == language
    assert loc.keys() == base.keys()
    assert len(loc["months"]) == len(set(loc["months"])) == 12
    assert len(loc["weekdays"]) == len(set(loc["weekdays"])) == 7
    assert loc["sections"] == base["sections"]
    assert loc["strings"].keys() == base["strings"].keys()
    assert loc["elements"].keys() == MATH["elements"].keys()
    assert set(cli) == set(LANGUAGES)
    assert cli[language].keys() == cli["en"].keys()
    for key, text in {**loc["strings"], **cli[language]}.items():
        assert text.strip()
        source = {**base["strings"], **cli["en"]}[key]
        assert placeholders(text) == placeholders(source)
        if language != "en" and len(text) > 12:
            assert text != source, key
    for info in loc["elements"].values():
        assert info["label"] and len(info["symbolism"]) > 60
    words = json.dumps(loc, ensure_ascii=False)
    if language == "ro":
        assert set("ăâîșț") <= set(words.lower())
    if language == "de":
        assert set("äöüß") <= set(words.lower())
    if language == "en":
        assert loc["strings"]["disclaimer"] == (
            "Nine Star Ki is a traditional symbolic system. Its mathematical structure can be "
            "verified, while its personality interpretations have not been scientifically "
            "established as reliable predictions of individual behavior or destiny. This "
            "application is intended for education, cultural exploration and personal reflection."
        )


@pytest.mark.parametrize("language", LANGUAGES)
def test_profiles(language):
    content = read_clean(DATA / f"profiles/{language}.json")
    schema = json.loads((ROOT / "shared/schemas/profiles-v1.json").read_bytes())
    Draft202012Validator.check_schema(schema)
    Draft202012Validator(schema).validate(content)
    loc = read_clean(DATA / f"translations/{language}.json")
    profiles = content["profiles"]
    assert [p["number"] for p in profiles] == list(range(1, 10))
    assert [p["name"] for p in profiles] == NAMES[language].split()
    assert MATH["trigrams"] == list("☵☷☳☴") + [None] + list("☰☱☶☲")
    for section in loc["sections"]:
        assert section in loc["strings"]
        assert len({str(p[section]) for p in profiles}) == 9
    for n, p in enumerate(profiles, 1):
        assert len(" ".join(str(p[k]) for k in loc["sections"]).split()) >= 170
        item = lo.get_profile(n, language=language)
        assert item["element_id"] == lo.element(n)
        assert item["element"] == loc["elements"][lo.element(n)]["label"]
        assert item["trigram"] == MATH["trigrams"][n - 1]
        assert all(lo.calculate_year(y) == n for y in item["example_years"])
        assert item["disclaimer"] == loc["strings"]["disclaimer"]
        if n == 8:
            assert "Kushi" in item["description"]
        if language != "en":
            original = lo.get_profile(n)
            for key in loc["sections"]:
                assert item[key] != original[key], key
        item["strengths"].clear()
        assert lo.get_profile(n, language)["strengths"]


def test_ui_strings_have_keys():
    actual = set()
    for p in (ROOT / "app/lib").rglob("*.dart"):
        actual.update(re.findall(r"\b(?:t|words)\('([A-Za-z]+)'\)", p.read_text("utf-8")))
    assert len(actual) > 80
    for code in LANGUAGES:
        assert actual <= read_clean(DATA / f"translations/{code}.json")["strings"].keys()


def test_art_and_symbols():
    for n in range(1, 10):
        assert (ROOT / f"app/assets/art/{n}.jpg").read_bytes().startswith(b"\xff\xd8")
        if n != 5:
            assert (ROOT / f"app/assets/icons/trigram{n}.png").read_bytes().startswith(b"\x89PNG")
    for name in ["logo", *MATH["elements"]]:
        assert (ROOT / f"app/assets/icons/{name}.png").read_bytes().startswith(b"\x89PNG")
    for p in (ROOT / "app/assets/fonts").glob("*-OFL.*"):
        assert p.read_bytes() == (ROOT / "assets/licenses" / p.name).read_bytes()
