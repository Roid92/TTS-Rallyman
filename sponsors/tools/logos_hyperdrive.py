"""Logos: Hyperdrive Rally Team (team sponsors) and its colours Green, Orange, Purple.

The main colour of a logo is never the colour of the car it goes on; team sponsors avoid
green, orange and purple.
"""
from logo_kit import SANS, SERIF, burst, cog, star, words

LOGOS = {
    # ---------------------------------------------------------------- team: Hyperdrive Rally Team
    "lightspeed-fuels": {
        "palette": {"ink": "#0d1b2a", "accent": "#00b4d8", "paper": "#ffffff"},
        "body": "\n".join([
            *[f'<path d="M{90 + 30 * dx:.0f},{100 + 30 * dy:.0f} L{90 + 82 * dx:.0f},{100 + 82 * dy:.0f}" '
              f'stroke="{{c:accent}}" stroke-width="7" stroke-linecap="round"/>'
              for dx, dy in [(1, 0), (0.87, 0.5), (0.5, 0.87), (0, 1), (-0.5, 0.87), (-0.87, 0.5), (-1, 0),
                             (-0.87, -0.5), (-0.5, -0.87), (0, -1), (0.5, -0.87), (0.87, -0.5)]],
            '<circle cx="90" cy="100" r="30" fill="{c:ink}"/>',
            '<path d="M90,80 Q104,98 104,106 A14,14 0 0 1 76,106 Q76,98 90,80 Z" fill="{cut:paper}"/>',
            words(("LIGHTSPEED", 50, "{c:ink}", None, None, 'font-style="italic"'),
                  ("FUELS", 34, "{c:accent}", 140, None, 'font-style="italic"')),
        ]),
    },
    "jump-drive-couriers": {
        "palette": {"ink": "#14213d", "accent": "#e63946", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M22,150 Q40,40 130,58" fill="none" stroke="{c:accent}" stroke-width="8" '
            'stroke-dasharray="14 10" stroke-linecap="round"/>',
            '<polygon points="122,44 150,60 120,76" fill="{c:accent}"/>',
            '<polygon points="60,108 100,90 140,108 100,126" fill="{c:ink}"/>',
            '<polygon points="60,108 100,126 100,170 60,152" fill="{c:ink}"/>',
            '<polygon points="140,108 100,126 100,170 140,152" fill="{c:ink}"/>',
            '<path d="M100,126 V170 M60,108 L100,126 L140,108" stroke="{cut:paper}" stroke-width="3" fill="none"/>',
            '<path d="M80,99 L120,117" stroke="{cut:accent}" stroke-width="6"/>',
            words(("JUMP DRIVE", 52, "{c:ink}"), ("COURIERS", 32, "{c:accent}", 200)),
        ]),
    },
    "hyperlane-navigation": {
        "palette": {"ink": "#1d3557", "accent": "#48cae4", "paper": "#ffffff"},
        "body": "\n".join([
            '<circle cx="90" cy="100" r="74" fill="none" stroke="{c:ink}" stroke-width="8"/>',
            f'<polygon points="{star(90, 100, 66, 14, 4)}" fill="{{c:ink}}"/>',
            f'<polygon points="{star(90, 100, 40, 10, 4, -45)}" fill="{{c:accent}}"/>',
            '<circle cx="90" cy="100" r="7" fill="{cut:paper}"/>',
            words(("HYPERLANE", 52, "{c:ink}"), ("NAVIGATION", 30, "{c:accent}", 220)),
        ]),
    },

    # ---------------------------------------------------------------- Green: Battlestar Galactica
    "so-say-we-all-insurance": {
        "palette": {"ink": "#1c1c1c", "accent": "#c1121f", "paper": "#ffffff"},
        "body": "\n".join([
            '<circle cx="90" cy="100" r="76" fill="{c:ink}"/>',
            '<circle cx="90" cy="100" r="64" fill="none" stroke="{cut:paper}" stroke-width="3"/>',
            *[f'<polygon points="{star(x, 100, 18, 7)}" fill="{{cut:accent}}"/>' for x in (54, 90, 126)],
            '<rect x="44" y="128" width="92" height="7" fill="{cut:paper}"/>',
            '<rect x="44" y="64" width="92" height="7" fill="{cut:paper}"/>',
            words(("SO SAY WE ALL", 42, "{c:ink}"), ("INSURANCE", 32, "{c:accent}", 210)),
        ]),
    },
    "caprica-coffee": {
        "palette": {"ink": "#3c2415", "accent": "#c08552", "paper": "#ffffff"},
        "body": "\n".join([
            '<ellipse cx="90" cy="100" rx="86" ry="26" transform="rotate(-18 90 100)" fill="none" '
            'stroke="{c:accent}" stroke-width="7"/>',
            '<ellipse cx="90" cy="100" rx="44" ry="58" transform="rotate(30 90 100)" fill="{c:ink}"/>',
            '<path d="M70,62 Q100,96 76,140" fill="none" stroke="{cut:paper}" stroke-width="8" stroke-linecap="round"/>',
            words(("CAPRICA", 58, "{c:ink}", None, SERIF), ("COFFEE", 34, "{c:accent}", 180, SERIF)),
        ]),
    },
    "ambrosia-fizz": {
        "palette": {"ink": "#2b2d42", "accent": "#ef476f", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M76,20 H104 V52 Q126,66 126,96 V168 Q126,178 116,178 H64 Q54,178 54,168 V96 '
            'Q54,66 76,52 Z" fill="{c:ink}"/>',
            '<rect x="54" y="104" width="72" height="40" fill="{cut:accent}"/>',
            '<path d="M66,124 Q78,112 90,124 T114,124" fill="none" stroke="{cut:paper}" stroke-width="5"/>',
            *[f'<circle cx="{x}" cy="{y}" r="{r}" fill="{{c:accent}}"/>'
              for x, y, r in ((146, 120, 8), (158, 90, 6), (142, 62, 10), (162, 40, 5), (34, 80, 7), (26, 50, 5))],
            words(("AMBROSIA", 54, "{c:ink}"), ("FIZZ", 40, "{c:accent}", 120, None, 'font-style="italic"')),
        ]),
    },
    "pyramid-league": {
        "palette": {"ink": "#1a1a2e", "accent": "#e94560", "paper": "#ffffff"},
        "body": "\n".join([
            '<polygon points="90,40 170,176 10,176" fill="{c:ink}"/>',
            '<path d="M60,92 H120 M41,124 H139 M22,156 H158" stroke="{cut:paper}" stroke-width="6"/>',
            '<circle cx="90" cy="38" r="20" fill="{c:accent}"/>',
            '<path d="M74,30 Q90,42 106,30" fill="none" stroke="{cut:paper}" stroke-width="4"/>',
            words(("PYRAMID", 56, "{c:ink}"), ("LEAGUE", 36, "{c:accent}", 170)),
        ]),
    },
    "halo-helmets": {
        "palette": {"ink": "#222831", "accent": "#00adb5", "paper": "#ffffff"},
        "body": "\n".join([
            '<ellipse cx="90" cy="36" rx="54" ry="13" fill="none" stroke="{c:accent}" stroke-width="8"/>',
            '<path d="M28,134 Q22,62 90,58 Q158,58 160,120 L160,150 Q160,162 148,162 H96 Q84,162 80,150 '
            'L76,136 Z" fill="{c:ink}"/>',
            '<path d="M104,92 H158 Q162,110 160,124 H112 Q100,124 100,110 Z" fill="{cut:accent}"/>',
            '<path d="M44,100 Q60,80 86,78" fill="none" stroke="{cut:paper}" stroke-width="6" stroke-linecap="round"/>',
            words(("HALO", 70, "{c:ink}", 200), ("HELMETS", 34, "{c:accent}", 190)),
        ]),
    },

    # ---------------------------------------------------------------- Orange: Star Wars
    "twelve-parsec-couriers": {
        "palette": {"ink": "#0b132b", "accent": "#3a9fbf", "paper": "#ffffff"},
        "body": "\n".join([
            *[f'<rect x="{x}" y="{y}" width="{w}" height="8" rx="4" fill="{{c:accent}}"/>'
              for x, y, w in ((8, 72, 46), (0, 96, 54), (14, 120, 40))],
            '<circle cx="110" cy="100" r="66" fill="{c:ink}"/>',
            f'<text x="66" y="128" font-size="78" {SANS} textLength="88" lengthAdjust="spacingAndGlyphs" '
            'fill="{cut:paper}">12</text>',
            words(("TWELVE PARSEC", 42, "{c:ink}"), ("COURIERS", 32, "{c:accent}", 200)),
        ]),
    },
    "carbon-freeze-coolant": {
        "palette": {"ink": "#2f3e46", "accent": "#74c0fc", "paper": "#ffffff"},
        "body": "\n".join([
            '<rect x="22" y="26" width="136" height="148" rx="14" fill="{c:ink}"/>',
            '<rect x="34" y="38" width="112" height="124" rx="8" fill="none" stroke="{cut:accent}" stroke-width="4"/>',
            *[f'<path d="M90,100 L{90 + 46 * dx:.0f},{100 + 46 * dy:.0f}" stroke="{{cut:paper}}" '
              f'stroke-width="8" stroke-linecap="round"/>'
              for dx, dy in [(0, -1), (0.87, -0.5), (0.87, 0.5), (0, 1), (-0.87, 0.5), (-0.87, -0.5)]],
            *[f'<path d="M{90 + 30 * dx - 10 * dy:.0f},{100 + 30 * dy + 10 * dx:.0f} L{90 + 40 * dx:.0f},{100 + 40 * dy:.0f} '
              f'L{90 + 30 * dx + 10 * dy:.0f},{100 + 30 * dy - 10 * dx:.0f}" fill="none" stroke="{{cut:paper}}" '
              f'stroke-width="6" stroke-linecap="round"/>'
              for dx, dy in [(0, -1), (0.87, -0.5), (0.87, 0.5), (0, 1), (-0.87, 0.5), (-0.87, -0.5)]],
            words(("CARBON FREEZE", 42, "{c:ink}"), ("COOLANT", 34, "{c:accent}", 190)),
        ]),
    },
    "hunk-of-junk-salvage": {
        "palette": {"ink": "#333333", "accent": "#e9c46a", "paper": "#ffffff"},
        "body": "\n".join([
            f'<polygon points="{cog(80, 104, 70, 54, 10)}" fill="{{c:ink}}"/>',
            '<circle cx="80" cy="104" r="26" fill="{cut:paper}"/>',
            '<rect x="112" y="18" width="16" height="96" rx="6" transform="rotate(35 120 66)" fill="{c:accent}"/>',
            '<circle cx="146" cy="34" r="20" fill="{c:accent}"/>',
            '<rect x="140" y="10" width="14" height="22" transform="rotate(35 147 34)" fill="{cut:paper}"/>',
            words(("HUNK OF JUNK", 46, "{c:ink}"), ("SALVAGE", 34, "{c:accent}", 190)),
        ]),
    },
    "sabacc-night-card-club": {
        "palette": {"ink": "#1b1b2f", "accent": "#d4af37", "paper": "#ffffff"},
        "body": "\n".join([
            '<rect x="30" y="40" width="74" height="110" rx="10" transform="rotate(-14 67 95)" '
            'fill="{c:ink}"/>',
            '<rect x="76" y="40" width="74" height="110" rx="10" transform="rotate(12 113 95)" '
            'fill="{cut:paper}" stroke="{c:ink}" stroke-width="6"/>',
            '<polygon points="113,66 132,95 113,124 94,95" transform="rotate(12 113 95)" fill="{c:accent}"/>',
            f'<polygon points="{star(62, 92, 22, 9)}" fill="{{cut:accent}}"/>',
            words(("SABACC NIGHT", 44, "{c:ink}"), ("CARD CLUB", 32, "{c:accent}", 200)),
        ]),
    },
    "bad-feeling-security": {
        "palette": {"ink": "#212529", "accent": "#e63946", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M56,88 V64 Q56,28 90,28 Q124,28 124,64 V88" fill="none" stroke="{c:ink}" stroke-width="14"/>',
            '<rect x="34" y="84" width="112" height="90" rx="14" fill="{c:ink}"/>',
            '<rect x="82" y="102" width="16" height="40" rx="6" fill="{cut:accent}"/>',
            '<circle cx="90" cy="156" r="8" fill="{cut:accent}"/>',
            words(("BAD FEELING", 48, "{c:ink}"), ("SECURITY", 34, "{c:accent}", 190)),
        ]),
    },
    "fuzzball-pet-grooming": {
        "palette": {"ink": "#4a3728", "accent": "#3d5a80", "paper": "#ffffff"},
        "body": "\n".join([
            f'<polygon points="{burst(84, 100, 74, 58, 22)}" fill="{{c:ink}}"/>',
            '<circle cx="66" cy="92" r="13" fill="{cut:paper}"/>',
            '<circle cx="102" cy="92" r="13" fill="{cut:paper}"/>',
            '<circle cx="69" cy="95" r="6" fill="{c:ink}"/>',
            '<circle cx="105" cy="95" r="6" fill="{c:ink}"/>',
            '<path d="M70,124 Q84,134 98,124" fill="none" stroke="{cut:paper}" stroke-width="5" stroke-linecap="round"/>',
            '<rect x="146" y="30" width="20" height="120" rx="5" fill="{c:accent}"/>',
            *[f'<rect x="132" y="{y}" width="16" height="6" rx="2" fill="{{c:accent}}"/>' for y in range(38, 146, 12)],
            words(("FUZZBALL", 54, "{c:ink}"), ("PET GROOMING", 30, "{c:accent}")),
        ]),
    },

    # ---------------------------------------------------------------- Purple: Star Trek: The Next Generation
    "make-it-so-tools": {
        "palette": {"ink": "#1e1e24", "accent": "#fb8b24", "paper": "#ffffff"},
        "body": "\n".join([
            '<rect x="82" y="30" width="16" height="130" rx="6" transform="rotate(-40 90 95)" fill="{c:ink}"/>',
            '<circle cx="48" cy="46" r="22" fill="{c:ink}"/>',
            '<rect x="40" y="18" width="16" height="26" transform="rotate(-40 48 46)" fill="{cut:paper}"/>',
            '<rect x="84" y="20" width="12" height="96" rx="3" transform="rotate(40 90 95)" fill="{c:accent}"/>',
            '<rect x="80" y="104" width="20" height="62" rx="8" transform="rotate(40 90 95)" fill="{c:accent}"/>',
            words(("MAKE-IT-SO", 52, "{c:ink}"), ("TOOLS", 36, "{c:accent}", 140)),
        ]),
    },
    "engage-energy": {
        "palette": {"ink": "#0b090a", "accent": "#f4c430", "paper": "#ffffff"},
        "body": "\n".join([
            '<rect x="152" y="80" width="14" height="40" rx="4" fill="{c:ink}"/>',
            '<rect x="14" y="56" width="140" height="88" rx="14" fill="{c:ink}"/>',
            '<path d="M92,64 L62,106 H84 L74,136 L110,90 H88 L100,64 Z" fill="{cut:accent}"/>',
            '<path d="M120,100 H140 M130,90 V110" stroke="{cut:paper}" stroke-width="5"/>',
            '<path d="M28,100 H44" stroke="{cut:paper}" stroke-width="5"/>',
            words(("ENGAGE", 62, "{c:ink}", None, None, 'font-style="italic"'), ("ENERGY", 34, "{c:accent}", 180)),
        ]),
    },
    "number-one-insurance": {
        "palette": {"ink": "#0d3b66", "accent": "#faa307", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M56,128 L40,184 L64,170 L76,192 L90,140 Z" fill="{c:accent}"/>',
            '<path d="M124,128 L140,184 L116,170 L104,192 L90,140 Z" fill="{c:accent}"/>',
            '<circle cx="90" cy="86" r="70" fill="{c:ink}"/>',
            '<circle cx="90" cy="86" r="58" fill="none" stroke="{cut:accent}" stroke-width="4"/>',
            f'<text x="66" y="118" font-size="90" {SERIF} textLength="48" lengthAdjust="spacingAndGlyphs" '
            'fill="{cut:paper}">1</text>',
            words(("NUMBER ONE", 50, "{c:ink}"), ("INSURANCE", 32, "{c:accent}", 210)),
        ]),
    },
    "ten-forward-lounge": {
        "palette": {"ink": "#14213d", "accent": "#fca311", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M14,170 V90 Q14,30 90,30 Q166,30 166,90 V170 Z" fill="{c:ink}"/>',
            '<path d="M90,30 V170 M14,100 H166 M48,38 V170 M132,38 V170" stroke="{cut:paper}" stroke-width="5"/>',
            *[f'<polygon points="{star(x, y, r, r * 0.4)}" fill="{{cut:accent}}"/>'
              for x, y, r in ((66, 70, 9), (112, 60, 6), (150, 80, 7), (30, 130, 6), (108, 136, 8), (70, 150, 5))],
            words(("TEN FORWARD", 48, "{c:ink}"), ("LOUNGE", 34, "{c:accent}", 170)),
        ]),
    },
    "holodeck-racing-sims": {
        "palette": {"ink": "#000000", "accent": "#ffd60a", "paper": "#ffffff"},
        "body": "\n".join([
            '<rect x="14" y="20" width="160" height="160" rx="10" fill="{c:ink}"/>',
            *[f'<path d="M{x},20 V180" stroke="{{cut:accent}}" stroke-width="3"/>' for x in range(46, 174, 32)],
            *[f'<path d="M14,{y} H174" stroke="{{cut:accent}}" stroke-width="3"/>' for y in range(52, 180, 32)],
            '<circle cx="94" cy="100" r="44" fill="none" stroke="{cut:paper}" stroke-width="14"/>',
            '<path d="M50,104 H138 M94,104 V144" stroke="{cut:paper}" stroke-width="14"/>',
            '<circle cx="94" cy="104" r="14" fill="{cut:paper}"/>',
            words(("HOLODECK", 54, "{c:ink}"), ("RACING SIMS", 32, "{c:accent}", 230)),
        ]),
    },
    "rikers-trombone-jazz-club": {
        "palette": {"ink": "#1b1b1b", "accent": "#d4a017", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M20,70 H140 M20,110 H120 M20,70 Q2,90 20,110 M140,70 Q156,90 140,110 M120,110 V70" '
            'fill="none" stroke="{c:accent}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>',
            '<path d="M140,70 L176,46 V134 L140,110" fill="{c:accent}"/>',
            '<path d="M60,70 V150" stroke="{c:ink}" stroke-width="8" stroke-linecap="round"/>',
            '<circle cx="48" cy="152" r="14" fill="{c:ink}"/>',
            words(("RIKER’S", 32, "{c:accent}", 150), ("TROMBONE", 50, "{c:ink}"), ("JAZZ CLUB", 28, "{c:accent}", 190)),
        ]),
    },
    "replicator-snacks": {
        "palette": {"ink": "#023047", "accent": "#ffb703", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M44,40 L56,28 L68,40 L80,28 L92,40 L104,28 L116,40 L128,28 L136,40 V160 L124,172 '
            'L112,160 L100,172 L88,160 L76,172 L64,160 L52,172 L44,160 Z" fill="{c:accent}"/>',
            '<circle cx="90" cy="100" r="30" fill="{cut:paper}"/>',
            f'<polygon points="{star(90, 100, 22, 6, 4)}" fill="{{c:ink}}"/>',
            *[f'<polygon points="{star(x, y, r, r * 0.25, 4)}" fill="{{c:ink}}"/>'
              for x, y, r in ((22, 60, 12), (160, 50, 10), (164, 130, 14), (18, 140, 9))],
            words(("REPLICATOR", 50, "{c:ink}"), ("SNACKS", 36, "{c:accent}", 170)),
        ]),
    },
}
