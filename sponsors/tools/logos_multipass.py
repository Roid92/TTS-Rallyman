"""Logos: Multipass Racing (team sponsors) and its colours Red, Yellow, Blue.

The main colour of a logo is never the colour of the car it goes on; team sponsors avoid
red, yellow and blue.
"""
from logo_kit import SERIF, burst, star, words

LOGOS = {
    # ---------------------------------------------------------------- team: Multipass Racing
    # The Fifth Element: four stones and the fifth element in the middle
    "five-elements-lubricants": {
        "palette": {"ink": "#1f2326", "accent": "#12a5a0", "paper": "#ffffff"},
        "body": "\n".join([
            *[f'<polygon points="{x},{y - 24} {x + 24},{y} {x},{y + 24} {x - 24},{y}" fill="{{c:accent}}"/>'
              for x, y in [(90, 34), (156, 100), (90, 166), (24, 100)]],
            '<circle cx="90" cy="100" r="34" fill="{c:ink}"/>',
            '<path d="M90,74 Q108,98 108,108 A18,18 0 0 1 72,108 Q72,98 90,74 Z" fill="{cut:paper}"/>',
            words(("FIVE ELEMENTS", 40, "{c:ink}"), ("LUBRICANTS", 30, "{c:accent}", 230)),
        ]),
    },
    # The Fifth Element: Korben's flying taxi
    "flying-cab-co": {
        "palette": {"ink": "#151515", "accent": "#12a5a0", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M48,82 Q22,58 6,70 Q22,78 16,88 Q32,88 48,100 Z" fill="{c:accent}"/>',
            '<path d="M132,82 Q158,58 174,70 Q158,78 164,88 Q148,88 132,100 Z" fill="{c:accent}"/>',
            '<rect x="46" y="68" width="88" height="40" rx="9" fill="{c:ink}"/>',
            '<text x="58" y="98" font-size="26" font-family="\'Arial Black\',\'Arial\',sans-serif" font-weight="900" '
            'textLength="64" lengthAdjust="spacingAndGlyphs" fill="{cut:paper}">CAB</text>',
            *[f'<rect x="{30 + i * 15}" y="{120 + (i % 2) * 15}" width="15" height="15" fill="{{c:ink}}"/>'
              for i in range(8)],
            '<rect x="30" y="120" width="120" height="30" fill="none" stroke="{c:ink}" stroke-width="3"/>',
            words(("FLYING CAB", 50, "{c:ink}"), ("CO.", 34, "{c:accent}", 70)),
        ]),
    },

    # ---------------------------------------------------------------- Red: The Men Who Stare at Goats
    "staring-goat-dairy": {
        "palette": {"ink": "#2b2b2b", "accent": "#2a6fdb", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M70,72 Q50,42 70,24" fill="none" stroke="{c:ink}" stroke-width="10" stroke-linecap="round"/>',
            '<path d="M110,72 Q130,42 110,24" fill="none" stroke="{c:ink}" stroke-width="10" stroke-linecap="round"/>',
            '<ellipse cx="46" cy="86" rx="20" ry="8" transform="rotate(-20 46 86)" fill="{c:ink}"/>',
            '<ellipse cx="134" cy="86" rx="20" ry="8" transform="rotate(20 134 86)" fill="{c:ink}"/>',
            '<path d="M58,72 Q90,58 122,72 L114,132 Q90,162 66,132 Z" fill="{c:ink}"/>',
            '<path d="M82,146 L90,176 L98,146 Z" fill="{c:ink}"/>',
            '<circle cx="73" cy="96" r="11" fill="{cut:paper}"/>',
            '<circle cx="107" cy="96" r="11" fill="{cut:paper}"/>',
            '<rect x="66" y="93" width="14" height="6" rx="3" fill="{c:ink}"/>',
            '<rect x="100" y="93" width="14" height="6" rx="3" fill="{c:ink}"/>',
            words(("STARING GOAT", 44, "{c:ink}"), ("DAIRY", 36, "{c:accent}", 150)),
        ]),
    },
    "cloud-burst-weather": {
        "palette": {"ink": "#1b2a41", "accent": "#2a9df4", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M40,126 Q16,126 18,104 Q20,82 44,84 Q50,56 80,58 Q106,52 118,76 Q146,72 150,98 '
            'Q166,102 162,118 Q158,126 146,126 Z" fill="{c:accent}"/>',
            '<path d="M86,56 L74,86 L94,92 L80,130 L90,130 L108,88 L88,82 L98,56 Z" fill="{cut:paper}"/>',
            '<path d="M150,46 L166,30 M158,62 L178,56 M136,36 L140,16" stroke="{c:ink}" stroke-width="6" stroke-linecap="round"/>',
            words(("CLOUD BURST", 48, "{c:ink}"), ("WEATHER", 32, "{c:accent}", 200)),
        ]),
    },
    "new-earth-army-surplus": {
        "palette": {"ink": "#3d4a2a", "accent": "#a8894f", "paper": "#f0ead6"},
        "body": "\n".join([
            # one-colour version: white ring and white star (a cut-out star would show the car colour)
            '<circle cx="90" cy="100" r="74" fill="{bg:ink}"/>',
            '<circle cx="90" cy="100" r="66" fill="none" stroke="{c:accent}" stroke-width="6"/>',
            f'<polygon points="{star(90, 102, 50, 20)}" fill="{{c:paper}}"/>',
            words(("NEW EARTH", 46, "{c:ink}"), ("ARMY SURPLUS", 32, "{c:accent}")),
        ]),
    },
    "wall-walk-climbing": {
        "palette": {"ink": "#262626", "accent": "#7cb518", "paper": "#ffffff"},
        "body": "\n".join([
            *[f'<rect x="{x}" y="{y}" width="42" height="26" rx="3" fill="{{c:ink}}"/>'
              for row, y in enumerate((44, 74, 104, 134))
              for x in ((16, 62, 108) if row % 2 == 0 else (39, 85, 131))],
            '<rect x="16" y="74" width="19" height="26" rx="3" fill="{c:ink}"/>',
            '<rect x="16" y="134" width="19" height="26" rx="3" fill="{c:ink}"/>',
            '<circle cx="112" cy="60" r="11" fill="{cut:accent}"/>',
            '<path d="M106,74 L96,112 M100,86 L124,76 M100,86 L80,98 M96,112 L116,138 M96,112 L78,132" '
            'stroke="{cut:accent}" stroke-width="10" stroke-linecap="round"/>',
            words(("WALL WALK", 52, "{c:ink}"), ("CLIMBING", 32, "{c:accent}", 200)),
        ]),
    },
    "remote-view-cameras": {
        "palette": {"ink": "#1a1a1a", "accent": "#00a5cf", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M128,52 Q146,38 160,52" fill="none" stroke="{c:accent}" stroke-width="6" stroke-linecap="round"/>',
            '<path d="M122,38 Q148,16 172,38" fill="none" stroke="{c:accent}" stroke-width="6" stroke-linecap="round"/>',
            '<rect x="44" y="58" width="38" height="18" rx="4" fill="{c:ink}"/>',
            '<rect x="20" y="70" width="128" height="82" rx="14" fill="{c:ink}"/>',
            '<circle cx="84" cy="111" r="30" fill="{cut:paper}"/>',
            '<circle cx="84" cy="111" r="17" fill="{c:accent}"/>',
            '<circle cx="84" cy="111" r="7" fill="{c:ink}"/>',
            words(("REMOTE VIEW", 46, "{c:ink}"), ("CAMERAS", 32, "{c:accent}", 190)),
        ]),
    },

    # ---------------------------------------------------------------- Yellow: The Fifth Element
    "rhod-radio": {
        "palette": {"ink": "#141414", "accent": "#b5179e", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M46,88 Q46,134 90,134 Q134,134 134,88" fill="none" stroke="{c:ink}" stroke-width="8"/>',
            '<rect x="86" y="132" width="8" height="24" fill="{c:ink}"/>',
            '<rect x="60" y="154" width="60" height="9" rx="4" fill="{c:ink}"/>',
            '<rect x="62" y="24" width="56" height="92" rx="28" fill="{c:ink}"/>',
            *[f'<rect x="70" y="{y}" width="40" height="5" rx="2" fill="{{cut:paper}}"/>' for y in (42, 54, 66)],
            *[f'<ellipse cx="{x}" cy="{y}" rx="6" ry="4" fill="{{cut:accent}}"/>'
              for x, y in ((76, 86), (98, 92), (84, 102), (104, 78))],
            words(("RHOD", 64, "{c:ink}", 200, None, 'font-style="italic"'), ("RADIO", 36, "{c:accent}", 170)),
        ]),
    },
    "big-bada-boom-fireworks": {
        "palette": {"ink": "#1b1b3a", "accent": "#ff3366", "paper": "#ffffff"},
        "body": "\n".join([
            f'<polygon points="{burst(90, 100, 80, 46, 12)}" fill="{{c:accent}}"/>',
            f'<polygon points="{burst(90, 100, 44, 22, 8, -67.5)}" fill="{{cut:paper}}"/>',
            '<circle cx="90" cy="100" r="12" fill="{c:ink}"/>',
            words(("BIG BADA BOOM", 42, "{c:ink}"), ("FIREWORKS", 32, "{c:accent}", 220)),
        ]),
    },
    "meat-popsicle-ice-cream": {
        "palette": {"ink": "#5a2a27", "accent": "#ff7aa2", "paper": "#ffffff", "wood": "#d4a373"},
        "body": "\n".join([
            '<rect x="80" y="130" width="20" height="50" rx="8" fill="{c:wood}"/>',
            '<path d="M50,140 V60 Q50,22 90,22 Q130,22 130,60 V140 Q120,150 110,140 Q100,152 90,140 '
            'Q80,152 70,140 Q60,150 50,140 Z" fill="{c:accent}"/>',
            '<path d="M64,56 Q66,38 82,34" fill="none" stroke="{cut:paper}" stroke-width="7" stroke-linecap="round"/>',
            '<rect x="64" y="70" width="10" height="44" rx="5" fill="{cut:paper}"/>',
            words(("MEAT POPSICLE", 42, "{c:ink}"), ("ICE CREAM", 32, "{c:accent}", 200)),
        ]),
    },
    "chicken-good-grill": {
        "palette": {"ink": "#2d1b0e", "accent": "#d62828", "paper": "#ffffff", "meat": "#c47a3a"},
        "body": "\n".join([
            '<path d="M30,168 Q40,140 54,152 Q50,128 70,118 Q66,140 82,146 Q86,128 104,124 Q96,146 110,156 '
            'Q122,146 132,154 Q124,168 30,168 Z" fill="{c:accent}"/>',
            '<ellipse cx="78" cy="72" rx="46" ry="36" transform="rotate(-35 78 72)" fill="{c:meat}"/>',
            '<path d="M104,94 L138,128" stroke="{c:ink}" stroke-width="12" stroke-linecap="round"/>',
            '<circle cx="140" cy="122" r="9" fill="{c:ink}"/>',
            '<circle cx="132" cy="134" r="9" fill="{c:ink}"/>',
            '<path d="M56,58 Q66,42 84,40" fill="none" stroke="{cut:paper}" stroke-width="7" stroke-linecap="round"/>',
            words(("CHICKEN GOOD", 46, "{c:ink}"), ("GRILL", 36, "{c:accent}", 130)),
        ]),
    },
    "paradise-liner-cruises": {
        "palette": {"ink": "#0b3954", "accent": "#20b2aa", "paper": "#ffffff"},
        "body": "\n".join([
            '<rect x="96" y="40" width="22" height="34" rx="3" fill="{c:accent}"/>',
            '<rect x="40" y="70" width="110" height="22" rx="4" fill="{c:ink}"/>',
            *[f'<circle cx="{x}" cy="81" r="4" fill="{{cut:paper}}"/>' for x in range(54, 146, 14)],
            '<path d="M12,96 H170 L150,134 H32 Z" fill="{c:ink}"/>',
            *[f'<circle cx="{x}" cy="114" r="5" fill="{{cut:paper}}"/>' for x in range(46, 146, 18)],
            '<path d="M8,152 Q24,140 40,152 T72,152 T104,152 T136,152 T168,152" fill="none" '
            'stroke="{c:accent}" stroke-width="7" stroke-linecap="round"/>',
            words(("PARADISE LINER", 40, "{c:ink}"), ("CRUISES", 32, "{c:accent}", 180)),
        ]),
    },
    "blue-diva-opera": {
        "palette": {"ink": "#12263f", "accent": "#3a86ff", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M62,70 Q30,80 26,120" fill="none" stroke="{c:accent}" stroke-width="10" stroke-linecap="round"/>',
            '<path d="M70,64 Q40,56 30,30" fill="none" stroke="{c:accent}" stroke-width="10" stroke-linecap="round"/>',
            '<path d="M84,56 Q80,30 98,18" fill="none" stroke="{c:accent}" stroke-width="10" stroke-linecap="round"/>',
            '<ellipse cx="82" cy="92" rx="34" ry="42" fill="{c:accent}"/>',
            '<path d="M70,134 Q82,150 94,134 L104,176 H60 Z" fill="{c:accent}"/>',
            '<ellipse cx="72" cy="92" rx="5" ry="8" fill="{cut:paper}"/>',
            '<ellipse cx="94" cy="92" rx="5" ry="8" fill="{cut:paper}"/>',
            '<circle cx="146" cy="128" r="11" fill="{c:ink}"/>',
            '<path d="M155,128 V68 L176,76" fill="none" stroke="{c:ink}" stroke-width="6"/>',
            words(("Blue Diva", 54, "{c:ink}", None, SERIF, 'font-style="italic"'), ("OPERA", 36, "{c:accent}", 170, SERIF)),
        ]),
    },
    "picket-fence-construction": {
        "palette": {"ink": "#3e2c1c", "accent": "#2e86ab", "paper": "#ffffff"},
        "body": "\n".join([
            *[f'<polygon points="{x},158 {x},72 {x + 12},56 {x + 24},72 {x + 24},158" fill="{{c:ink}}"/>'
              for x in (18, 50, 82, 114, 146)],
            '<rect x="8" y="88" width="168" height="11" fill="{c:accent}"/>',
            '<rect x="8" y="128" width="168" height="11" fill="{c:accent}"/>',
            words(("PICKET FENCE", 46, "{c:ink}"), ("CONSTRUCTION", 30, "{c:accent}")),
        ]),
    },

    # ---------------------------------------------------------------- Blue: The Rum Diary
    "kemp-typewriters": {
        "palette": {"ink": "#1f1f1f", "accent": "#c8102e", "paper": "#f5f0e6"},
        "body": "\n".join([
            '<rect x="54" y="24" width="72" height="56" fill="{cut:paper}" stroke="{c:ink}" stroke-width="5"/>',
            '<path d="M66,42 H112 M66,54 H104 M66,66 H110" stroke="{c:accent}" stroke-width="4"/>',
            '<rect x="30" y="74" width="120" height="16" rx="6" fill="{c:ink}"/>',
            '<path d="M24,170 L40,94 H140 L156,170 Z" fill="{c:ink}"/>',
            *[f'<circle cx="{x}" cy="{y}" r="5" fill="{{cut:paper}}"/>'
              for y, xs in ((116, range(56, 130, 14)), (136, range(50, 136, 14)))
              for x in xs],
            '<rect x="62" y="150" width="56" height="8" rx="4" fill="{cut:paper}"/>',
            words(("KEMP", 64, "{c:ink}", 190, SERIF), ("TYPEWRITERS", 32, "{c:accent}", 250, SERIF)),
        ]),
    },
    "sala-photo-studio": {
        "palette": {"ink": "#222222", "accent": "#e76f51", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M120,56 L140,22 H174 L164,56 Z" fill="{c:accent}"/>',
            '<rect x="132" y="56" width="14" height="18" fill="{c:accent}"/>',
            '<rect x="14" y="70" width="152" height="90" rx="10" fill="{c:ink}"/>',
            '<rect x="14" y="88" width="152" height="10" fill="{cut:accent}"/>',
            '<circle cx="84" cy="120" r="32" fill="{cut:paper}"/>',
            '<circle cx="84" cy="120" r="20" fill="{c:ink}"/>',
            '<circle cx="76" cy="112" r="6" fill="{cut:paper}"/>',
            '<rect x="30" y="76" width="22" height="8" rx="2" fill="{cut:paper}"/>',
            words(("SALA", 64, "{c:ink}", 170), ("PHOTO STUDIO", 30, "{c:accent}")),
        ]),
    },
    "sanderson-island-estates": {
        "palette": {"ink": "#0f3d3e", "accent": "#d4a373", "paper": "#ffffff"},
        "body": "\n".join([
            '<circle cx="118" cy="58" r="32" fill="{c:accent}"/>',
            '<path d="M18,108 L76,58 L134,108 Z" fill="{c:ink}"/>',
            '<rect x="34" y="104" width="84" height="44" fill="{c:ink}"/>',
            '<rect x="66" y="118" width="20" height="30" fill="{cut:paper}"/>',
            '<rect x="42" y="114" width="16" height="14" fill="{cut:paper}"/>',
            '<rect x="94" y="114" width="16" height="14" fill="{cut:paper}"/>',
            '<path d="M10,164 Q28,152 46,164 T82,164 T118,164 T154,164 T176,160" fill="none" '
            'stroke="{c:accent}" stroke-width="7" stroke-linecap="round"/>',
            words(("SANDERSON", 50, "{c:ink}", None, SERIF), ("ISLAND ESTATES", 28, "{c:accent}", None, SERIF)),
        ]),
    },
    "last-seat-auto-repair": {
        "palette": {"ink": "#262626", "accent": "#e9a23b", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M44,40 Q40,30 52,28 L78,30 Q88,32 86,44 L80,108 L120,108 Q134,108 134,122 L132,140 '
            'Q130,152 116,152 L56,152 Q44,152 44,140 Z" fill="{c:accent}"/>',
            '<rect x="96" y="44" width="16" height="104" rx="6" transform="rotate(40 104 96)" fill="{c:ink}"/>',
            '<circle cx="138" cy="56" r="20" fill="{c:ink}"/>',
            '<rect x="132" y="30" width="14" height="24" transform="rotate(40 139 56)" fill="{cut:paper}"/>',
            words(("LAST SEAT", 52, "{c:ink}"), ("AUTO REPAIR", 32, "{c:accent}", 230)),
        ]),
    },
    "safeaxle-insurance": {
        "palette": {"ink": "#1b4332", "accent": "#f2b134", "paper": "#ffffff"},
        "body": "\n".join([
            '<path d="M90,18 L162,44 Q162,132 90,182 Q18,132 18,44 Z" fill="{c:ink}"/>',
            '<rect x="56" y="94" width="68" height="10" fill="{cut:accent}"/>',
            '<circle cx="56" cy="99" r="20" fill="{cut:paper}"/>',
            '<circle cx="124" cy="99" r="20" fill="{cut:paper}"/>',
            '<circle cx="56" cy="99" r="7" fill="{c:ink}"/>',
            '<circle cx="124" cy="99" r="7" fill="{c:ink}"/>',
            words(("SAFEAXLE", 54, "{c:ink}"), ("INSURANCE", 30, "{c:accent}", 210)),
        ]),
    },
}
