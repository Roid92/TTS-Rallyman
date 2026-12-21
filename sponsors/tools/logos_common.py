"""Logos: common stickers that go on every car (nods to the game itself).

They sit on all six colours, so the main colour is a neutral dark one with a single accent.
"""
from logo_kit import SANS, hexagon, words

LOGOS = {
    # Flat Out: the risky full-throttle move of the game
    "flat-out-energy": {
        "palette": {"ink": "#111111", "accent": "#ff006e", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M24,138 A70,70 0 1 1 156,138" fill="none" stroke="{c:ink}" stroke-width="18" stroke-linecap="round"/>',
            '<path d="M136,58 A70,70 0 0 1 156,138" fill="none" stroke="{c:accent}" stroke-width="18" stroke-linecap="round"/>',
            '<path d="M90,112 L150,64" stroke="{c:accent}" stroke-width="10" stroke-linecap="round"/>',
            '<circle cx="90" cy="112" r="16" fill="{c:ink}"/>',
            '<circle cx="90" cy="112" r="6" fill="{cut:paper}"/>',
            words(("FLAT OUT", 60, "{c:ink}", None, None, 'font-style="italic"'),
                  ("ENERGY", 34, "{c:accent}", 180, None, 'font-style="italic"')),
        ]),
    },
    # Hex tiles of the track, a map pin in the middle
    "hexa-maps": {
        "palette": {"ink": "#1d3557", "accent": "#e63946", "paper": "#ffffff"},
        "body": "\n".join([
            *[f'<polygon points="{hexagon(90 + dx, 104 + dy, 27)}" fill="{{c:ink}}"/>'
              for dx, dy in ((0, 0), (0, -50), (0, 50), (-43, -25), (43, -25), (-43, 25), (43, 25))],
            f'<polygon points="{hexagon(90, 104, 27)}" fill="{{cut:paper}}"/>',
            '<path d="M90,122 Q70,94 70,84 A20,20 0 0 1 110,84 Q110,94 90,122 Z" fill="{c:accent}"/>',
            '<circle cx="90" cy="84" r="7" fill="{cut:paper}"/>',
            words(("HEXA", 72, "{c:ink}", 200), ("MAPS", 40, "{c:accent}", 130)),
        ]),
    },
    # Six gears of the game: an H-pattern gate with six positions
    "sixgear-transmissions": {
        "palette": {"ink": "#212121", "accent": "#8d99ae", "paper": "#ffffff"},
        "body": "\n".join([
            '<rect x="14" y="22" width="152" height="156" rx="18" fill="{c:ink}"/>',
            '<path d="M44,64 V136 M90,64 V136 M136,64 V136 M44,100 H136" fill="none" stroke="{cut:paper}" '
            'stroke-width="9" stroke-linecap="round"/>',
            *[f'<text x="{x - 6}" y="{y}" font-size="20" {SANS} fill="{{cut:accent}}">{n}</text>'
              for n, x, y in ((1, 44, 52), (2, 44, 166), (3, 90, 52), (4, 90, 166), (5, 136, 52), (6, 136, 166))],
            '<circle cx="136" cy="136" r="13" fill="{c:accent}"/>',
            words(("SIXGEAR", 60, "{c:ink}"), ("TRANSMISSIONS", 28, "{c:accent}")),
        ]),
    },
    # Brakes for gravel stages: a drilled disc with a caliper
    "gravelstone-brakes": {
        "palette": {"ink": "#2b2b2b", "accent": "#d00000", "paper": "#ffffff"},
        "body": "\n".join([
            '<circle cx="84" cy="100" r="74" fill="{c:ink}"/>',
            '<circle cx="84" cy="100" r="26" fill="{cut:paper}"/>',
            '<circle cx="84" cy="100" r="12" fill="{c:ink}"/>',
            *[f'<circle cx="{84 + 50 * dx:.1f}" cy="{100 + 50 * dy:.1f}" r="6" fill="{{cut:paper}}"/>'
              for dx, dy in [(1, 0), (0.71, 0.71), (0, 1), (-0.71, 0.71), (-1, 0), (-0.71, -0.71), (0, -1), (0.71, -0.71)]],
            # the caliper has a cut outline so it stays apart from the disc in the one-colour version
            '<path d="M128,34 Q176,60 176,100 Q176,140 128,166 L118,148 Q152,128 152,100 Q152,72 118,52 Z" '
            'fill="{c:accent}" stroke="{cut:paper}" stroke-width="6" stroke-linejoin="round"/>',
            words(("GRAVELSTONE", 44, "{c:ink}"), ("BRAKES", 36, "{c:accent}", 160)),
        ]),
    },
    # The co-driver's pace notes: a notebook with a turn arrow
    "copilot-notes": {
        "palette": {"ink": "#222222", "accent": "#f77f00", "paper": "#ffffff"},
        "body": "\n".join([
            '<rect x="30" y="34" width="124" height="144" rx="10" fill="{c:ink}"/>',
            '<rect x="42" y="46" width="100" height="120" rx="4" fill="{cut:paper}"/>',
            *[f'<rect x="{x}" y="22" width="10" height="28" rx="5" fill="{{c:ink}}"/>' for x in range(46, 140, 18)],
            '<path d="M70,150 V102 Q70,80 92,80 H112" fill="none" stroke="{c:accent}" stroke-width="12" stroke-linecap="round"/>',
            '<polygon points="108,64 132,80 108,96" fill="{c:accent}"/>',
            f'<text x="104" y="150" font-size="34" {SANS} fill="{{c:ink}}">3</text>',
            words(("COPILOT", 62, "{c:ink}"), ("NOTES", 38, "{c:accent}", 150)),
        ]),
    },
}
