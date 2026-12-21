#!/usr/bin/env python3
"""Builds the sponsor logos (SVG) in sponsors/logos/.

Each logo is SVG markup with colour placeholders:
  {c:name}   a colour from the logo's palette; white in the one-colour version
  {cut:name} a palette colour drawn on top of other shapes; in the one-colour version it cuts
             a hole (pupil, die on a shield, chip on a card)
  {bg:name}  a background panel; left out of the one-colour version
For every logo two files are written: <slug>.svg (colour) and <slug>-white.svg (all white,
transparent background, for dark or coloured parts of a car body).

Text uses system fonts for now (Arial Black / Georgia); before the logos go onto textures the
text should be converted to paths.

Run: python3 sponsors/tools/make_logos.py
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

W, H = 480, 200
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "logos")

SANS = "font-family=\"'Arial Black','Arial',sans-serif\" font-weight=\"900\""
SERIF = "font-family=\"Georgia,'Times New Roman',serif\" font-weight=\"700\""


def text(x, y, size, length, fill, content, font=SANS, extra=""):
    return (f'<text x="{x}" y="{y}" font-size="{size}" {font} textLength="{length}" '
            f'lengthAdjust="spacingAndGlyphs" fill="{fill}" {extra}>{content}</text>')


LOGOS = {
    # Red — The Men Who Stare at Goats: the "sparkly eyes" technique
    "sparkly-eyes-optics": {
        "palette": {"ink": "#14213d", "accent": "#29c4e6", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M18,100 Q95,28 172,100 Q95,172 18,100 Z" fill="{c:ink}"/>',
            '<circle cx="95" cy="100" r="36" fill="{cut:accent}"/>',
            '<circle cx="95" cy="100" r="16" fill="{c:ink}"/>',
            '<path d="M112,68 L116,80 L128,84 L116,88 L112,100 L108,88 L96,84 L108,80 Z" fill="{cut:paper}"/>',
            text(192, 100, 46, 272, "{c:ink}", "SPARKLY EYES"),
            text(192, 142, 28, 170, "{c:accent}", "OPTICS"),
        ]),
    },
    # Yellow — The Fifth Element: Ruby Rhod's "Super green!"
    "supergreen-energy": {
        "palette": {"ink": "#0b0b0b", "accent": "#5fd31a", "paper": "#ffffff"},
        "body": "\n".join([
            '<circle cx="88" cy="100" r="72" fill="{c:accent}"/>',
            '<path d="M104,36 L60,110 L88,110 L74,166 L122,86 L94,86 L112,36 Z" fill="{cut:ink}"/>',
            text(178, 98, 48, 290, "{c:ink}", "SUPERGREEN", extra='font-style="italic"'),
            '<rect x="178" y="110" width="290" height="9" fill="{c:accent}"/>',
            text(178, 152, 30, 160, "{c:ink}", "ENERGY", extra='font-style="italic"'),
        ]),
    },
    # Blue — The Rum Diary: the island newspaper
    "island-daily-press": {
        "palette": {"ink": "#111111", "accent": "#c8102e", "paper": "#f3ead8"},
        "body": "\n".join([
            '<rect x="6" y="14" width="468" height="172" rx="10" fill="{bg:paper}"/>',
            '<path d="M68,170 Q80,118 62,74 L72,72 Q92,118 82,170 Z" fill="{c:ink}"/>',
            # palm crown: four drooping fronds
            '<path d="M67,70 Q42,38 10,60 Q38,70 66,80 Z" fill="{c:accent}"/>',
            '<path d="M67,70 Q94,38 124,56 Q98,68 68,80 Z" fill="{c:accent}"/>',
            '<path d="M67,70 Q50,30 26,24 Q46,52 68,76 Z" fill="{c:accent}"/>',
            '<path d="M67,70 Q86,28 112,26 Q90,54 66,76 Z" fill="{c:accent}"/>',
            text(124, 92, 48, 334, "{c:ink}", "Island Daily", font=SERIF),
            '<rect x="124" y="106" width="334" height="3" fill="{c:ink}"/>',
            '<rect x="124" y="113" width="334" height="1.5" fill="{c:ink}"/>',
            text(124, 158, 40, 210, "{c:accent}", "PRESS", font=SERIF),
        ]),
    },
    # Green — Battlestar Galactica: Cylons are "toasters"
    "golden-toaster-appliances": {
        "palette": {"ink": "#3b2412", "accent": "#e0a526", "paper": "#fff7e6"},
        "body": "\n".join([
            # two slices of bread popping up (rounded "cap" on top)
            '<path d="M44,98 V56 Q34,38 52,34 Q63,26 74,34 Q92,38 82,56 V98 Z" fill="{cut:paper}" stroke="{c:ink}" stroke-width="6" stroke-linejoin="round"/>',
            '<path d="M98,98 V66 Q88,48 106,44 Q117,36 128,44 Q146,48 136,66 V98 Z" fill="{cut:paper}" stroke="{c:ink}" stroke-width="6" stroke-linejoin="round"/>',
            '<rect x="20" y="82" width="142" height="84" rx="24" fill="{c:accent}"/>',
            '<rect x="38" y="82" width="50" height="9" rx="4" fill="{cut:ink}"/>',
            '<rect x="92" y="82" width="50" height="9" rx="4" fill="{cut:ink}"/>',
            '<rect x="36" y="106" width="10" height="44" rx="5" fill="{cut:paper}"/>',
            '<rect x="160" y="110" width="16" height="12" rx="3" fill="{c:ink}"/>',
            text(194, 92, 50, 272, "{c:ink}", "GOLDEN"),
            text(194, 146, 50, 272, "{c:ink}", "TOASTER"),
            text(194, 178, 20, 200, "{c:accent}", "APPLIANCES"),
        ]),
    },
    # Orange — Star Wars: "Never tell me the odds"
    "never-tell-me-the-odds-insurance": {
        "palette": {"ink": "#0f2240", "accent": "#1fa59a", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M90,18 L162,44 Q162,132 90,182 Q18,132 18,44 Z" fill="{c:ink}"/>',
            '<rect x="55" y="62" width="70" height="70" rx="13" fill="{cut:paper}"/>',
            *[f'<circle cx="{x}" cy="{y}" r="7" fill="{{c:ink}}"/>'
              for x, y in [(72, 79), (108, 79), (90, 97), (72, 115), (108, 115)]],
            text(182, 80, 34, 284, "{c:ink}", "NEVER TELL ME"),
            text(182, 130, 52, 284, "{c:accent}", "THE ODDS"),
            text(182, 166, 22, 200, "{c:ink}", "INSURANCE"),
        ]),
    },
    # Purple — Star Trek: The Next Generation: "Tea, Earl Grey, hot"
    "earl-grey-hot": {
        "palette": {"ink": "#12343b", "accent": "#c9a227", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M58,74 Q46,58 58,44 Q70,30 58,16" fill="none" stroke="{c:accent}" stroke-width="6" stroke-linecap="round"/>',
            '<path d="M86,74 Q74,58 86,44 Q98,30 86,16" fill="none" stroke="{c:accent}" stroke-width="6" stroke-linecap="round"/>',
            '<path d="M114,74 Q102,58 114,44 Q126,30 114,16" fill="none" stroke="{c:accent}" stroke-width="6" stroke-linecap="round"/>',
            '<circle cx="146" cy="112" r="17" fill="none" stroke="{c:ink}" stroke-width="10"/>',
            '<path d="M28,86 H144 Q142,150 86,156 Q30,150 28,86 Z" fill="{c:ink}"/>',
            '<rect x="32" y="98" width="108" height="7" fill="{cut:accent}"/>',
            '<ellipse cx="86" cy="164" rx="74" ry="11" fill="{c:ink}"/>',
            text(182, 96, 52, 280, "{c:ink}", "Earl Grey,", font=SERIF, extra='font-style="italic"'),
            '<rect x="182" y="118" width="150" height="4" fill="{c:accent}"/>',
            text(346, 140, 44, 120, "{c:accent}", "HOT", font=SERIF),
        ]),
    },
    # Multipass Racing — The Fifth Element: "Multipass"
    "multipass-fuel-card": {
        "palette": {"ink": "#121212", "accent": "#e0218a", "gold": "#d9b44a", "paper": "#ffffff"},
        "body": "\n".join([
            '<rect x="14" y="34" width="172" height="112" rx="14" fill="{c:ink}"/>',
            '<rect x="34" y="62" width="40" height="32" rx="6" fill="{cut:gold}"/>',
            '<path d="M44,62 V94 M54,62 V94 M64,62 V94 M34,78 H74" stroke="{cut:ink}" stroke-width="2.5"/>',
            '<rect x="14" y="114" width="172" height="12" fill="{cut:accent}"/>',
            '<path d="M150,56 Q166,76 166,88 A16,16 0 0 1 134,88 Q134,76 150,56 Z" fill="{cut:paper}"/>',
            text(204, 102, 52, 264, "{c:ink}", "MULTIPASS"),
            text(204, 146, 30, 190, "{c:accent}", "FUEL CARD"),
        ]),
    },
}

import logos_common  # noqa: E402
import logos_hyperdrive  # noqa: E402
import logos_multipass  # noqa: E402

for module in (logos_multipass, logos_hyperdrive, logos_common):
    for slug in module.LOGOS:
        assert slug not in LOGOS, "logo defined twice: " + slug
    LOGOS.update(module.LOGOS)

PLACEHOLDER = re.compile(r"\{(c|cut|bg):(\w+)\}")
WRC_MD = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "wrc.md")


def page_slug(name):
    """The file name index.html looks for (same rule as slug() there)."""
    name = re.sub(r"[’']", "", name.lower())
    return re.sub(r"[^a-z0-9]+", "-", name).strip("-")


def check_against_wrc():
    """Every sponsor of wrc.md has a logo, and every logo belongs to a sponsor."""
    with open(WRC_MD, encoding="utf-8") as f:
        names = re.findall(r"^- \*\*(.+?)\*\*\s*—", f.read(), re.M)
    wanted = {page_slug(n) for n in names}
    missing = sorted(wanted - set(LOGOS))
    extra = sorted(set(LOGOS) - wanted)
    if missing:
        print("no logo yet:", ", ".join(missing))
    if extra:
        print("logo without a sponsor in wrc.md:", ", ".join(extra))
    return not extra


def colour_svg(logo):
    body = PLACEHOLDER.sub(lambda m: logo["palette"][m.group(2)], logo["body"])
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">\n{body}\n</svg>\n'


def white_svg(logo):
    role = {"c": "white", "cut": "black", "bg": "none"}
    body = PLACEHOLDER.sub(lambda m: role[m.group(1)], logo["body"])
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">\n'
            f'<defs><mask id="m" maskUnits="userSpaceOnUse" x="0" y="0" width="{W}" height="{H}">\n'
            f'<rect width="{W}" height="{H}" fill="black"/>\n{body}\n</mask></defs>\n'
            f'<rect width="{W}" height="{H}" fill="white" mask="url(#m)"/>\n</svg>\n')


def main():
    os.makedirs(OUT, exist_ok=True)
    for slug, logo in LOGOS.items():
        with open(os.path.join(OUT, slug + ".svg"), "w") as f:
            f.write(colour_svg(logo))
        with open(os.path.join(OUT, slug + "-white.svg"), "w") as f:
            f.write(white_svg(logo))
    print(f"{len(LOGOS)} logos -> {os.path.normpath(OUT)}")
    if not check_against_wrc():
        raise SystemExit(1)


if __name__ == "__main__":
    main()
