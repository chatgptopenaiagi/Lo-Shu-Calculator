"""Render original vector emblems and the nine-point seal with resvg-py."""

import json
import struct
from pathlib import Path

import resvg_py

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "app/assets/icons"
RES = ROOT / "app/android/app/src/main/res"
GOLD = "#F5CB7F"
IVORY = "#FFF2C8"


def render(svg, size):
    return resvg_py.svg_to_bytes(svg_string=svg, width=size, height=size)


def seal(adaptive=False):
    # The eight satellites have sizes proportional to their Lo Shu values.
    grid = (4, 9, 2, 3, 5, 7, 8, 1, 6)
    points = []
    for i, n in enumerate(grid):
        x, y = 116 + 140 * (i % 3), 116 + 140 * (i // 3)
        r = 30 if n == 5 else 13 + n * 1.2
        points.append(f'<circle cx="{x}" cy="{y}" r="{r * 2.6}" fill="url(#glow)"/>')
        points.append(
            f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#pearl)" stroke="#ffedb5" stroke-width="2"/>'
        )
    frame = "" if adaptive else '<rect width="512" height="512" rx="116" fill="url(#sky)"/>'
    transform = "translate(94 94) scale(.6328125)" if adaptive else ""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
<title>Lo Shu Calculator</title>
<defs>
<radialGradient id="sky"><stop stop-color="#184162"/><stop offset="1" stop-color="#091A31"/></radialGradient>
<radialGradient id="glow"><stop stop-color="#ffdf84" stop-opacity=".85"/><stop offset="1" stop-color="#ffc95c" stop-opacity="0"/></radialGradient>
<linearGradient id="pearl" x2="60%" y2="100%"><stop stop-color="#fffdea"/><stop offset="1" stop-color="#ecad4c"/></linearGradient>
</defs>
{frame}
<g transform="{transform}">
<path d="M116 116H396V396H116ZM116 116L396 396M396 116L116 396M256 116V396M116 256H396"
 fill="none" stroke="#f4cb82" stroke-width="4" opacity=".54"/>
<circle cx="256" cy="256" r="209" stroke="#f7cf8e" stroke-width="4" fill="none"/>
<path d="M256 256C166 134 76 183 76 256S166 378 256 256S436 134 436 256S346 378 256 256"
 stroke="#F2C875" fill="none" stroke-width="10" stroke-linecap="round"/>
{"".join(points)}
<path d="M256 237L262 250L275 256L262 262L256 275L250 262L237 256L250 250Z" fill="#744421"/>
</g></svg>"""


def main():
    ASSETS.mkdir(parents=True, exist_ok=True)
    trigrams = json.loads((ROOT / "shared/lo_shu_data/mathematics.json").read_text("utf-8"))[
        "trigrams"
    ]
    for n, char in enumerate(trigrams, 1):
        if not char:
            continue
        # Unicode U+2630..U+2637 encode broken lines, lowest bit at top.
        lines = []
        for i in range(3):
            gaps = [(4, 24), (36, 56)] if (ord(char) - 0x2630) & (1 << i) else [(4, 56)]
            for start, end in gaps:
                lines.append(
                    f'<path d="M{start} {14 + i * 18}H{end}" stroke="#142941" stroke-width="9"/>'
                )
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="60" height="64" viewBox="0 0 60 64">{"".join(lines)}</svg>'
        (ASSETS / f"trigram{n}.png").write_bytes(render(svg, 160))
    full = seal()
    (ROOT / "assets/logo/lo-shu.svg").write_text(full, encoding="utf-8")
    (ASSETS / "logo.png").write_bytes(render(full, 512))
    icons = [render(full, s) for s in (16, 24, 32, 48, 64, 96, 128, 256)]
    index = struct.pack("<HHH", 0, 1, len(icons))
    offset = len(index) + 16 * len(icons)
    for size, data in zip((16, 24, 32, 48, 64, 96, 128, 256), icons):
        index += struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32, len(data), offset)
        offset += len(data)
    (ROOT / "app/windows/runner/resources/app_icon.ico").write_bytes(index + b"".join(icons))
    for density, size in zip(
        ("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"), (48, 72, 96, 144, 192)
    ):
        folder = RES / ("mipmap-" + density)
        (folder / "ic_launcher.png").write_bytes(render(full, size))
        (folder / "ic_foreground.png").write_bytes(render(seal(True), size * 9 // 4))
    symbols = {
        "water": "M32 6Q14 29 14 39A18 18 0 0 0 50 39Q50 29 32 6ZM22 40Q23 48 32 49",
        "metal": "M32 5L54 18V46L32 59L10 46V18ZM10 18L32 32L54 18M32 32V59M21 12L43 25",
        "wood": "M12 47C5 22 23 12 54 7C57 32 49 55 18 50M9 56L45 18M23 41L20 27M33 31L45 32",
        "earth": "M5 43L25 14L37 32L44 23L59 43ZM16 49H48M24 55H40M19 24L25 28L31 24",
        "fire": "M31 57C11 55 8 37 17 26Q19 37 25 36C21 22 37 18 30 5Q49 15 43 34Q48 31 50 23C61 45 45 56 36 57Q45 48 34 36Q21 50 31 57Z",
    }
    for key, path in symbols.items():
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64"><path d="{path}" fill="none" stroke="{GOLD}" stroke-width="3.3" stroke-linecap="round" stroke-linejoin="round"/></svg>'
        (ASSETS / (key + ".png")).write_bytes(render(svg, 192))


if __name__ == "__main__":
    main()
