#!/usr/bin/env python3
"""Livery textures for the cars, on their own UV layouts made in Blender.

The design is drawn on a sheet of the car's views (right side, left side, top, front, back; see
unwrap.make_layout), in sheet pixels:
    - paint: body colour and stripes (drawn on the right side, mirrored to the left side);
    - trim:  bumpers and sills, painted over their shapes taken from the model's materials;
    - logos: sponsors from sponsors/logos/, placed separately on each side so text reads correctly.
A second sheet holds the glass (tint, sun strip, window stickers). bake_livery.py then transfers
both onto the car's UV layout: models/cars/painted/wrc/<car>.obj -> models/cars/painted/wrc/<car>_<colour>_<n>.png.
Glass, lights, wheels, grille and underbody get flat colours by material.

Writes sponsors/liveries/<id>.<car>.{body,glass,windscreen}.svg (the sheets), the PNG texture and
liveries.json for the page. Needs node + @resvg/resvg-js (NODE_PATH) to render the sheets.

Run: NODE_PATH=<dir>/node_modules python3 sponsors/tools/make_liveries.py [size] [livery ids...]
"""
import json
import math
import os
import re
import subprocess
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
LOGOS = os.path.join(ROOT, "sponsors", "logos")
OUT = os.path.join(ROOT, "sponsors", "liveries")                    # the SVG sheets, liveries.json
PAINTED = os.path.join(ROOT, "models", "cars", "painted", "wrc")      # the models and textures for TTS
TOOLS = os.path.dirname(os.path.abspath(__file__))

# the crews' drivers (wrc.md), for the windscreen banner
DRIVERS = {"Red": "BOB WILTON", "Yellow": "KORBEN DALLAS", "Blue": "PAUL KEMP",
           "Green": "SHARON VALERII", "Orange": "HAN SOLO", "Purple": "WILLIAM RIKER"}

PLAYER = {"Red": "#DA1A18", "Yellow": "#E7E52C", "Blue": "#1F87FF",
          "Green": "#31B32B", "Orange": "#F4641D", "Purple": "#A020F0"}
GLASS, TYRE, PLASTIC, UNDER = "#16202a", "#161616", "#262626", "#1b1b1b"
FONT = "font-family=\"Roboto, 'Arial Black', Arial, sans-serif\" font-weight=\"900\""

# Per car, traced in texture px from the guide drawings. Side features are given on the right
# side view (front to the right) and mirrored to the left side.
CARS = {
    "renault_5_turbo": {
        # body side: window bottom (belt) and sill top, on the right side view; white band (rear top,
        # front top, bottom) in sheet px
        "belt": 190, "sill": 410,
        # top edge of the white swoosh on the right side, front to rear (SVG path, sheet px): level
        # with the front corner, along the door, then sweeping up over the rear wheel
        # over the rear arch (body above y ~ 274; the intake above it, y < 230, has no geometry, so
        # the pinstripes, up to 34 px over the band, stay under 230), then level to the rear corner
        # at the tail lights' height and on round it (see back_wrap)
        "swoosh": "M 1350 344 C 1290 344 1250 330 1200 322 L 990 322 C 800 322 640 324 560 326 "
                  "C 500 327 470 296 430 284 C 390 272 340 266 300 266 C 250 266 230 300 190 300 "
                  "L 0 300",
        "swoosh_bottom": 414,
        "swoosh_tail": "L 0 322 L 150 322 L 150 414",
        # the band's end on the back view, round the rear corners: band (top, bottom) in right
        # view px, the tip's x from the car's edge on the back view
        "back_wrap": {"band": (300, 322), "tip": 118},
        # a pinstripe under the windows, following the shoulder down to the front corner
        "belt_line": "M 200 196 L 1000 196 C 1100 197 1180 206 1262 224",
        # slashes on the front corner, ahead of the front wheel (x, y, w, h)
        "slashes": [(1236, 352, 104, 11), (1246, 370, 92, 9), (1256, 386, 80, 7)],
        "front_line": 316,                      # a line across the front panel, under the headlights
        # where the logos go on the right side (x0, y0, x1, y1); mirrored for the left side
        "spots": {"title": (562, 194, 978, 284), "second": (580, 330, 975, 413),
                  "fender": (1008, 214, 1222, 292),                 # one common sticker per front fender
                  },
        "front": {"plate": None},
        "back": {"plate": None, "bumper_sponsor": "flat-out-energy",       # across the rear bumper, on every R5
                 # tail lights (x, y, w, h, side of the car's edge): indicator, stop, reversing light
                 "tail": [(1421, 778, 61, 39, "left"), (1909, 778, 61, 39, "right")],
                 # staggered: the middle sticker high (the panel under the rear window narrows down
                 # to a V there), the two others lower, between the tail lights
                 "collage": [(1600, 686, 1794, 762), (1504, 776, 1694, 852), (1700, 776, 1890, 852)]},
        "top": {"roof": (240, 1215, 790, 1590), "hood": (940, 1162, 1290, 1638)},
        "rim": "#f2f2f2",
    },
    # Coupe with a big rear wing: round lamps, mudflaps, the rear window seen from above, flat wheel
    # discs. Right side: wheels (234, 314) and (1098, 314) r 110, arches from y ~ 192; sill to 372.
    "lancia_abarth_037": {
        "belt": 152, "sill": 372,
        # low on the nose, level along the door, over the rear arch, then level round the rear corner
        "swoosh": "M 1370 318 L 1215 318 C 1100 318 1060 282 985 282 L 570 282 C 450 282 410 244 350 216 "
                  "C 310 198 285 192 234 192 C 180 192 160 205 110 205 L 0 205",
        "swoosh_bottom": 380,
        "back_wrap": {"band": (205, 228), "stripes_over": 158, "bottom": 275},
        "front_line": 318, "wide_logos": True,
        "spots": {"title": (450, 158, 890, 244), "second": (380, 288, 965, 370),
                  "nose": (1206, 212, 1338, 284)},                # a common sticker ahead of the front wheel
        "front": {"plate": None},
        "back": {"plate": None, "bumper_banner": ("flat-out-energy", (1450, 690, 1968, 752)),
                 "tail": [(1421, 627, 122, 44, "left"), (1877, 627, 122, 44, "right")], "tail_shares": (0.40, 0.42, 0.18),
                 "wing": (1452, 518, 1964, 572),                  # the team sponsor on the wing's rear face
                 "collage": [(1595, 580, 1825, 682)]},
        "top": {"roof": (437, 1022, 748, 1346), "panel": (478, 1091, 718, 1276), "roof_from": 437,
                "hood": (935, 935, 1330, 1430),
                "wing": [(44, 930, 138, 1180), (44, 1190, 138, 1440)]},     # two more stickers on top of the wing
        "mudflap": [(1396, 779, 1504, 823), (1916, 779, 2024, 823)],         # below the bumper, seen from behind
        "rim": "#f2f2f2", "flat_rims": True, "own_bumper_sheet": True,
        "side_window_logo": False, "grille": "two_part",
        # the raised intakes behind the rear side windows, seen from above (right side; mirrored to
        # the left): dark, with a thin line round them
        "intakes": [(406, 1367), (388, 1399), (372, 1431), (356, 1460), (278, 1437), (178, 1396), (179, 1376), (301, 1371)],
    },
}

# Colour schemes per car colour, 4 liveries each: (band, accent). The band is the swoosh along the
# sides (and the lines round the nose, on the roof and round the rear corners); the accent is the
# pinstripes, the roof stripe and the windscreen strip. Logos on the body are white, dark on yellow.
SCHEMES = {
    "Red":    [("#ffffff", "#14213d"), ("#161616", "#f2b705"), ("#ffffff", "#161616"), ("#14213d", "#ffffff")],
    "Yellow": [("#161616", "#d62828"), ("#1d3557", "#d62828"), ("#ffffff", "#161616"), ("#d62828", "#161616")],
    "Blue":   [("#ffffff", "#0b1f4d"), ("#ffd60a", "#0b1f4d"), ("#0b1f4d", "#ffffff"), ("#ffffff", "#e63946")],
    "Green":  [("#ffffff", "#0b3d2e"), ("#161616", "#f2b705"), ("#ffffff", "#161616"), ("#f2b705", "#0b3d2e")],
    "Orange": [("#ffffff", "#1d1d3f"), ("#161616", "#ffffff"), ("#1d3557", "#ffffff"), ("#ffffff", "#161616")],
    "Purple": [("#ffffff", "#2b0a3d"), ("#161616", "#c0c0c0"), ("#f2b705", "#2b0a3d"), ("#ffffff", "#161616")],
}
INTAKE = "#15181b"
INK = {"Yellow": "#161616"}                     # logos on the body; white on the other colours
COLOURS = ["Red", "Yellow", "Blue", "Green", "Orange", "Purple"]
# the common stickers on the front fenders (right, left), by the livery's number
FENDER_PAIRS = [(0, 2), (1, 3), (2, 0), (3, 1)]


# hand-picked changes to the generated liveries: id -> fields
OVERRIDES = {
    "yellow-1": {"title": "picket-fence-construction"},
    "purple-4": {"title": "rikers-trombone-jazz-club"},
    "orange-4": {"title": "fuzzball-pet-grooming"},
}


def make_liveries(car):
    """4 liveries per colour. The colour's own sponsors take the big places in turn (hood + side,
    the band, then the collage on the back), the team's sponsors the rear side windows, the common
    stickers the front fenders, so every sponsor appears at least once on the car."""
    sec = wrc_sections()
    common = [c for c in sec["common"] if c not in RESERVED]
    out = []
    for colour in COLOURS:
        own, team = sec[colour], sec[TEAM_OF[colour]]
        n = len(own)
        for k, (band, accent) in enumerate(SCHEMES[colour]):
            # title: a different one on each of the 4; the rest turn round for the band and the collage
            rest = [s for s in own if s != own[k]]
            rest = rest[2 * k % len(rest):] + rest[:2 * k % len(rest)]
            pick = [own[k]] + rest[:4]
            r, l = FENDER_PAIRS[k]
            out.append({"id": f"{colour.lower()}-{k + 1}", "car": car, "color": colour,
                        "band": band, "accent": accent,
                        "title": pick[0], "second": pick[1], "team": team[k % len(team)],
                        "stickers": [common[r], common[l]], "collage": pick[2:]})
            out[-1].update(OVERRIDES.get(out[-1]["id"], {}))
    return out


def luminance(c):
    r, g, b = (int(c[i:i + 2], 16) / 255 for i in (1, 3, 5))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(c):
    """White or near-black, whichever reads on colour c."""
    return "#161616" if luminance(c) > 0.6 else "#ffffff"


def panel_border(lv):
    """The roof number panel is white: its border is the accent, or the band if the accent is light."""
    for c in (lv["accent"], band_colour(lv)):
        if luminance(c) < 0.6:
            return c
    return "#161616"


def band_colour(lv):
    return lv.get("band", "#ffffff")


def ink(lv):
    """Colour of the one-colour logos on the body."""
    return INK.get(lv["color"], "#ffffff")


def band_ink(lv):
    """The second sponsor on the band: None = its colour logo (on a white band), else a one-colour
    logo that reads on the band."""
    band = band_colour(lv)
    if luminance(band) > 0.9:
        return None
    return contrast(band)


_uid = [0]


def content_box(slug):
    """The logo's drawn part (icon + words) in its 480x200 canvas: (x, y, w, h)."""
    with open(os.path.join(LOGOS, slug + ".svg")) as f:
        src = f.read()
    right = 186
    for x, length in re.findall(r'<text x="([\d.]+)"[^>]*?textLength="([\d.]+)"', src):
        right = max(right, float(x) + float(length))
    return (8, 14, min(480, right + 8) - 8, 172)


def recolour(src, ink):
    """A one-colour (white) logo in another colour: the visible fills (after the mask defs)."""
    if not ink or ink.lower() in ("#ffffff", "white"):
        return src
    head, sep, body = src.partition("</defs>")
    if not sep:
        head, body = "", src
    return head + sep + body.replace('fill="white"', f'fill="{ink}"').replace('fill="#ffffff"', f'fill="{ink}"')


def tight_logo(slug, box, white=True, rotate=0, fill=0.96, ink=None, crop=None):
    """A logo cropped to its drawn part, as large as fits the box (x0, y0, x1, y1), centred.
    rotate=+-90 turns it (then its width runs along the box's height). crop: another part of the
    480x200 canvas instead."""
    vx, vy, vw, vh = crop or content_box(slug)
    x0, y0, x1, y1 = box
    bw, bh = (x1 - x0, y1 - y0) if rotate % 180 == 0 else (y1 - y0, x1 - x0)
    w = min(bw * fill, bh * fill * vw / vh)
    h = w * vh / vw
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    path = os.path.join(LOGOS, slug + ("-white" if white else "") + ".svg")
    with open(path) as f:
        src = f.read()
    if white:
        src = recolour(src, ink)
    _uid[0] += 1
    src = src.replace('id="m"', f'id="m{_uid[0]}"').replace("url(#m)", f"url(#m{_uid[0]})")
    src = re.sub(r'(<svg[^>]*?) width="[^"]*" height="[^"]*"', r"\1", src, count=1)
    src = re.sub(r'viewBox="[^"]*"', f'viewBox="{vx} {vy} {vw} {vh}"', src, count=1)
    src = re.sub(r"<svg ", f'<svg x="{-w / 2:.1f}" y="{-h / 2:.1f}" width="{w:.1f}" height="{h:.1f}" ', src, count=1)
    return f'<g transform="translate({cx:.1f} {cy:.1f}) rotate({rotate})">{src}</g>'


def wide_logo(slug, box, white=True, fill=0.96, ink=None):
    """The logo in a low, wide box: its icon as high as the box and the words as high next to it
    (in the logo itself the words are much lower than the icon)."""
    x0, y0, x1, y1 = box
    (ix, iy, iw, ih), (wx, wy, ww, wh) = icon_box(slug), words_box(slug)
    h = (y1 - y0) * fill
    w_icon, gap = h * iw / ih, h * 0.06
    w_words = min(x1 - x0 - w_icon - gap, h * ww / wh)
    x = (x0 + x1 - w_icon - gap - w_words) / 2
    return (tight_logo(slug, (x, y0, x + w_icon, y1), white=white, fill=1.0, ink=ink, crop=(ix, iy, iw, ih))
            + tight_logo(slug, (x + w_icon + gap, y0, x + w_icon + gap + w_words, y1), white=white, fill=1.0, ink=ink,
                         crop=(wx, wy, ww, wh)))


def word_texts(slug):
    """The logo's words: (x, y, font size, text length) of its text lines with letters, right of
    the icon (x >= 120; letters or digits further left are part of the icon)."""
    with open(os.path.join(LOGOS, slug + ".svg")) as f:
        src = f.read()
    out = []
    for attrs, text in re.findall(r"<text ([^>]*)>([^<]*)", src):
        x, y, size = (re.search(rf'{k}="([\d.]+)"', attrs) for k in ("x", "y", "font-size"))
        length = re.search(r'textLength="([\d.]+)"', attrs)
        if x and y and size and float(x.group(1)) >= 120 and re.search(r"[A-Za-z]", text):
            out.append((float(x.group(1)), float(y.group(1)), float(size.group(1)),
                        float(length.group(1)) if length else 294.0))
    return out


def words_box(slug):
    """The logo's words (right part) cropped to the lines of text, so they can be set large."""
    words = word_texts(slug)
    if not words:
        return PARTS["words"]
    top = min(y - size * 0.78 for x, y, size, _ in words)
    bottom = max(y + size * 0.22 for x, y, size, _ in words)
    left = min(186.0, min(x for x, *_ in words) - 4)
    top, bottom = max(0, top - 6), min(200, bottom + 6)
    return (left, top, 480 - left, bottom - top)


def icon_box(slug):
    """The logo's icon: the left part, up to its words."""
    words = word_texts(slug)
    right = min([188.0] + [x - 2 for x, *_ in words])
    return (0, 0, right, 200)


PARTS = {"full": (0, 0, 480, 200), "icon": (0, 0, 188, 200), "words": (186, 20, 294, 160)}


def logo(slug, x, y, w, white=False, rotate=0, part="full", ink=None):
    """A logo (480x200) as a nested svg, top-left at (x, y), width w; rotate turns it about its centre.
    part: the whole logo, only its icon (left part) or only its words (right part)."""
    vx, vy, vw, vh = {"full": PARTS["full"], "icon": icon_box(slug), "words": words_box(slug)}[part]
    path = os.path.join(LOGOS, slug + ("-white" if white else "") + ".svg")
    with open(path) as f:
        src = f.read()
    if white:
        src = recolour(src, ink)
    _uid[0] += 1
    src = src.replace('id="m"', f'id="m{_uid[0]}"').replace("url(#m)", f"url(#m{_uid[0]})")
    src = re.sub(r'(<svg[^>]*?) width="[^"]*" height="[^"]*"', r"\1", src, count=1)
    src = re.sub(r'viewBox="[^"]*"', f'viewBox="{vx} {vy} {vw} {vh}"', src, count=1)
    src = re.sub(r"<svg ", f'<svg x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{w * vh / vw:.1f}" ', src, count=1)
    if rotate:
        cx, cy = x + w / 2, y + w * vh / vw / 2
        return f'<g transform="rotate({rotate} {cx:.1f} {cy:.1f})">{src}</g>'
    return src


def pad_logo(slug, x, y, w, fill="#ffffff", rotate=0, r=10):
    """A colour logo on a white rounded pad (pad = logo box)."""
    h = w * 200 / 480
    pad = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{r}" fill="{fill}"/>'
    if rotate:
        cx, cy = x + w / 2, y + h / 2
        return f'<g transform="rotate({rotate} {cx:.1f} {cy:.1f})">{pad}{logo(slug, x, y, w)}</g>'
    return pad + logo(slug, x, y, w)


def poly(pts, fill, extra=""):
    return f'<polygon points="{" ".join(f"{x:.1f},{y:.1f}" for x, y in pts)}" fill="{fill}" {extra}/>'


def rect(x, y, w, h, fill, extra=""):
    return f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{fill}" {extra}/>'


def light(shape, fill, ring="#3a3a3a"):
    if shape[0] == "circle":
        _, cx, cy, r = shape
        return (f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{ring}"/>'
                f'<circle cx="{cx}" cy="{cy}" r="{r * 0.8:.1f}" fill="{fill}"/>')
    _, x, y, w, h = shape
    return rect(x, y, w, h, ring, 'rx="6"') + rect(x + 5, y + 5, w - 10, h - 10, fill, 'rx="4"')


def tail_light(x, y, w, h, edge, shares=(0.34, 0.42, 0.24)):
    """A rear light: amber indicator at the car's edge, red stop/tail light, white reversing light
    toward the middle (dim, as when off), in a dark frame."""
    parts = list(zip(shares, ("#b8751e", "#9e1418", "#d2d0c6")))
    if edge == "right":
        parts = parts[::-1]
    out = [rect(x, y, w, h, "#1a1a1a", 'rx="5"')]
    cx = x + 4
    for share, colour in parts:
        sw = (w - 8) * share
        out.append(rect(cx, y + 4, sw - 2, h - 8, colour, 'rx="3"'))
        out.append(rect(cx + 2, y + 6, sw - 6, (h - 8) * 0.25, "#ffffff", 'opacity="0.18" rx="2"'))
        cx += sw
    return "".join(out)


def wheel(cx, cy, r, rim):
    out = [f'<circle cx="{cx}" cy="{cy}" r="{r + 2}" fill="{TYRE}"/>',
           f'<circle cx="{cx}" cy="{cy}" r="{r * 0.93:.1f}" fill="none" stroke="#2c2c2c" stroke-width="3"/>',
           f'<circle cx="{cx}" cy="{cy}" r="{r * 0.70:.1f}" fill="{rim}"/>',
           f'<circle cx="{cx}" cy="{cy}" r="{r * 0.62:.1f}" fill="none" stroke="#00000033" stroke-width="4"/>']
    for i in range(8):                      # holes of a classic 8-hole rally rim
        out.append(f'<circle cx="{cx}" cy="{cy - r * 0.42:.1f}" r="{r * 0.11:.1f}" fill="#2a2a2a" '
                   f'transform="rotate({i * 45} {cx} {cy})"/>')
    out.append(f'<circle cx="{cx}" cy="{cy}" r="{r * 0.17:.1f}" fill="#555"/>')
    return "".join(out)


def path_points(d, step=4.0):
    """A polyline along an SVG path of absolute M / L / C commands."""
    tok = re.findall(r"[MLC]|-?[\d.]+", d)
    pts, i, cmd = [], 0, None
    while i < len(tok):
        if tok[i] in "MLC":
            cmd = tok[i]
            i += 1
        if cmd in "ML":
            pts.append((float(tok[i]), float(tok[i + 1])))
            i += 2
        else:
            p0 = pts[-1]
            c1, c2, p3 = [(float(tok[i + k]), float(tok[i + k + 1])) for k in (0, 2, 4)]
            i += 6
            n = max(4, int(math.dist(p0, p3) / step))
            for k in range(1, n + 1):
                t = k / n
                a, b, c, e = (1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t * t, t ** 3
                pts.append((a * p0[0] + b * c1[0] + c * c2[0] + e * p3[0],
                            a * p0[1] + b * c1[1] + c * c2[1] + e * p3[1]))
    return pts


def offset_path(d, dist):
    """The path moved by dist along its normals (to the right of the direction of travel: down for a
    path drawn left to right on the sheet), as a polyline path."""
    pts = path_points(d)
    out = []
    for k, (x, y) in enumerate(pts):
        (ax, ay), (bx, by) = pts[max(k - 1, 0)], pts[min(k + 1, len(pts) - 1)]
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy) or 1
        out.append((x + dy / ln * dist, y - dx / ln * dist))
    return "M " + " L ".join(f"{x:.1f} {y:.1f}" for x, y in out)


def side_paint(car, lv, rx, rw):
    """The white swoosh along the side with a double pinstripe over it (accent and white) and
    slashes on the rear quarter (right side view)."""
    top = car["swoosh"]
    bottom = car["swoosh_bottom"]
    # close the swoosh: from its rear end down to the sill and back to the front
    # swoosh_tail: the lower edge from the rear end back to the sill (a tapered tip at the tail
    # light instead of a white block down the rear corner)
    if car.get("swoosh_tail"):
        band = f'{top} {car["swoosh_tail"]} L 1350 {bottom} Z'
    else:
        last = top.split()[-2:]
        band = f'{top} L {last[0]} {bottom} L 1350 {bottom} Z'
    acc, bnd = lv["accent"], band_colour(lv)
    out = [f'<path d="{band}" fill="{bnd}"/>',
           f'<path d="{offset_path(top, -11)}" fill="none" stroke="{acc}" stroke-width="10"/>',
           f'<path d="{offset_path(top, -25)}" fill="none" stroke="{bnd}" stroke-width="4"/>',
           f'<path d="{offset_path(top, -33)}" fill="none" stroke="{acc}" stroke-width="3"/>']
    if car.get("belt_line"):
        out.append(f'<path d="{car["belt_line"]}" fill="none" stroke="{acc}" stroke-width="4"/>')
    for x, y, w, h in car.get("slashes", []):
        k = h * 1.6                                    # forward-leaning parallelograms
        out.append(poly([(x + k, y), (x + w + k, y), (x + w, y + h), (x, y + h)], acc))
    return "".join(out)


K = 200 / 480


def fit(box, white=True):
    """Largest logo in a box (x0, y0, x1, y1), centred: (x, y, w). A logo without a pad may stick out
    of the box by its empty margins (the words fill about 75% of the logo's height)."""
    x0, y0, x1, y1 = box
    fill_w, fill_h = (0.96, 0.75) if white else (1.0, 1.0)
    w = min((x1 - x0) / fill_w, (y1 - y0) / fill_h / K)
    return (x0 + x1) / 2 - w / 2, (y0 + y1) / 2 - w * K / 2, w


def column(box, n):
    """n boxes stacked in a box."""
    x0, y0, x1, y1 = box
    h = (y1 - y0) / n
    return [(x0, y0 + i * h, x1, y0 + (i + 1) * h) for i in range(n)]


def side_logos(car, lv, mirror_x=None):
    """Logos on the right side view (absolute px). mirror_x: mirror the positions (not the logos)
    about this x, for the left side."""
    sp = car["spots"]
    out = []
    mirror = (lambda b: (2 * mirror_x - b[2], b[1], 2 * mirror_x - b[0], b[3])) if mirror_x is not None else (lambda b: b)
    big = wide_logo if car.get("wide_logos") else tight_logo
    out.append(big(lv["title"], mirror(sp["title"]), ink=ink(lv)))
    if not car.get("second_pad"):
        on_band = band_ink(lv)                     # None: the colour logo (on a white band)
        out.append(big(lv["second"], mirror(sp["second"]), white=on_band is not None, fill=1.0, ink=on_band))
    stickers = lv["stickers"]
    if "fender" in sp and stickers:                # right side: the first common sticker, left: the second
        slug = stickers[1 % len(stickers)] if mirror_x is not None else stickers[0]
        out.append(tight_logo(slug, mirror(sp["fender"]), ink=ink(lv)))
    if "nose" in sp:
        slug = stickers[1 % len(stickers)] if mirror_x is not None else stickers[0]
        out.append(stacked(slug, mirror(sp["nose"]), ink=ink(lv)))
    if "team" in sp:
        out.append(tight_logo(lv["team"], mirror(sp["team"]), ink=ink(lv)))
    if car.get("second_pad"):
        x, y, w = fit(sp["second"], white=False)
        if mirror_x is not None:
            x = 2 * mirror_x - x - w
        out.append(pad_logo(lv["second"], x, y, w))
    if "collage" in sp:
        out.append(collage(sp["collage"], lv["collage"], start=3, mirror_x=mirror_x))
    return "".join(out)


def stacked(slug, box, rotate=0, white=True, ink=None):
    """The logo's icon big with its words under it, fitted in box (in the turned frame if rotate=+-90)."""
    x0, y0, x1, y1 = box
    bw, bh = (x1 - x0, y1 - y0) if rotate % 180 == 0 else (y1 - y0, x1 - x0)
    # icon (up to 188x200) takes 70% of the height, the words (294x160) under it the rest
    gap = bh * 0.03
    ih = bh * 0.7
    iw = ih * icon_box(slug)[2] / 200
    _, _, ww, whh = words_box(slug)
    t = min(bw, (bh - ih - gap) * ww / whh)
    wh = t * whh / ww
    th = ih + gap + wh
    full = max(iw, t)
    inner = (logo(slug, (full - iw) / 2, 0, iw, white=white, part="icon", ink=ink)
             + logo(slug, (full - t) / 2, ih + gap, t, white=white, part="words", ink=ink))
    t = full
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    return (f'<g transform="translate({cx:.1f} {cy:.1f}) rotate({rotate}) translate({-t / 2:.1f} {-th / 2:.1f})">'
            f'{inner}</g>')


def collage_items(boxes, slugs, start=0):
    """Side sponsors as a collage of stickers: (slug, x, y, w, turn) for colour logos on white pads.
    boxes: (x0, y0, x1, y1, rows, cols)."""
    out, i = [], start
    for box in boxes:
        if len(box) == 4:                          # one sticker, as large as fits
            x0, y0, x1, y1 = box
            w = min((x1 - x0) * 0.96, (y1 - y0) * 0.96 / K)
            turn = (-4, 3, -2, 5, -3, 2)[i % 6]
            out.append((slugs[i % len(slugs)], (x0 + x1) / 2 - w / 2, (y0 + y1) / 2 - w * K / 2, w, turn))
            i += 1
            continue
        x0, y0, x1, y1, rows, cols = box
        ch, cw = (y1 - y0) / rows, (x1 - x0) / cols
        w = min(cw * 0.92, ch * 0.9 / K)
        for r in range(rows):
            for c in range(cols):
                turn = (-4, 3, -2, 5, -3, 2)[i % 6]
                out.append((slugs[i % len(slugs)], x0 + c * cw + (cw - w) / 2, y0 + r * ch + (ch - w * K) / 2, w, turn))
                i += 1
    return out


def collage(boxes, slugs, start=0, mirror_x=None):
    out = []
    for slug, x, y, w, turn in collage_items(boxes, slugs, start):
        if mirror_x is not None:
            x, turn = 2 * mirror_x - x - w, -turn
        out.append(pad_logo(slug, x, y, w, rotate=turn, r=6))
    return "".join(out)


def sheet_open(tex, fill):
    return [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {tex} {tex}" width="{tex}" height="{tex}">',
            rect(0, 0, tex, tex, fill)]


def material_shapes(model, material, fill):
    """A material's triangles on the sheet (all views), to paint trim over its exact shape."""
    return "".join(poly(pts, fill, f'stroke="{fill}" stroke-width="1"') for pts, _, _ in model.sheet_tris(material=material))


def bumper_banner(model, view, slug, colour="#ffffff"):
    """A sponsor across the whole bumper: its icon, then its name in one line."""
    pts = model.pieces(view, "bumper")[0]            # the bumper's main bar
    x0, x1 = min(p[0] for p in pts), max(p[0] for p in pts)
    y0, y1 = min(p[1] for p in pts), max(p[1] for p in pts)
    pad = (x1 - x0) * 0.08
    return banner(slug, (x0 + pad, y0, x1 - pad, y1), colour)


def banner(slug, box, colour="#ffffff", stretch=None):
    """Icon and name in one line across a box; stretch: no wider letters than this (of their size)."""
    x0, y0, x1, y1 = box
    h = y1 - y0
    icon = h * 0.84
    iw = icon * 188 / 200
    name = sponsor_names().get(slug, slug).upper()
    size = h * 0.58
    length = x1 - x0 - iw - h * 0.2
    if stretch:
        length = min(length, stretch * size * len(name))
        x0 = (x0 + x1 - (iw + h * 0.2 + length)) / 2
    tx = x0 + iw + h * 0.2
    return (logo(slug, x0, y0 + (h - icon) / 2, iw, white=True, part="icon", ink=colour)
            + f'<text x="{tx:.1f}" y="{y0 + h / 2 + size * 0.36:.1f}" font-size="{size:.1f}" {FONT} fill="{colour}" '
              f'textLength="{length:.1f}" lengthAdjust="spacingAndGlyphs">{name}</text>')


def spare_common(lv):
    """The two common stickers that are not on this livery's front fenders."""
    return [c for c in wrc_sections()["common"] if c not in RESERVED and c not in lv["stickers"]]


def livery_svg(lv, model, bumpers=True):
    """The body sheet: what the painted parts of the car (body, bumpers, sills, mirrors) show.
    bumpers=False: without the bumpers' shapes, for a body that lies over them in a view."""
    car = CARS[lv["car"]]
    layout = model.layout
    tex, views = layout["tex"], layout["views"]
    out = sheet_open(tex, PLAYER[lv["color"]])

    # sides: paint drawn once for the right side and mirrored to the left; logos placed on each
    rx, ry, rw, rh = views["right"]["rect"]
    lx, ly = views["left"]["rect"][:2]
    paint = side_paint(car, lv, rx, rw)
    out.append(paint)
    out.append(f'<g transform="translate({lx + rx + rw} {ly - ry}) scale(-1 1)">{paint}</g>')

    # a double line across the front panel, carrying the swoosh's pinstripes round the nose
    if car.get("front_line"):
        fx, fy, fw, fh = views["front"]["rect"]
        y = car["front_line"]
        out.append(rect(fx, y, fw, 12, band_colour(lv)) + rect(fx, y - 9, fw, 7, lv["accent"]) + rect(fx, y + 14, fw, 3, lv["accent"]))

    # trim over its own shape
    if bumpers:
        if car.get("own_bumper_sheet"):             # only the bumpers sample this sheet
            out.append(rect(0, 0, tex, tex, lv.get("bumper", PLASTIC)))
        else:
            out.append(material_shapes(model, "bumper", lv.get("bumper", PLASTIC)))
    out.append(material_shapes(model, "sill", lv.get("sill", PLASTIC)))

    out.append(side_logos(car, lv))
    out.append(f'<g transform="translate({lx - rx} {ly - ry})">{side_logos(car, lv, rx + rw / 2)}</g>')

    # top: front to the right, image down = the car's right side
    t = car["top"]
    # hood: the title sponsor's icon big with its name under it, read from the front of the car
    x0, y0, x1, y1 = t["hood"]
    hood = (x0 + 2, y0 + (y1 - y0) * 0.04, x1 - 2, y1 - (y1 - y0) * 0.04)
    out.append(stacked(lv["title"], hood, rotate=-90, ink=ink(lv)))
    # roof: stripes and a blank panel; the car's gear number is shown there by the mod's scripts
    rx0, ry0, rx1, ry1 = t["roof"]
    cy = (ry0 + ry1) / 2
    tx0 = t.get("roof_from", rx0 - 40)              # from the spoiler: the tail below it stays plain
    out.append(rect(tx0, cy - 22, rx1 - tx0, 44, lv["accent"]))
    out.append(rect(tx0, cy - 30, rx1 - tx0, 6, band_colour(lv)))
    out.append(rect(tx0, cy + 24, rx1 - tx0, 6, band_colour(lv)))
    out.append(rect(tx0, cy - 40, rx1 - tx0, 4, lv["accent"]))
    out.append(rect(tx0, cy + 36, rx1 - tx0, 4, lv["accent"]))
    pl, pw = (rx1 - rx0) * 0.62, (ry1 - ry0) * 0.7       # along the car, across it
    pcx = (rx0 + rx1) / 2
    if "panel" in t:
        px0, py0, px1, py1 = t["panel"]
        pl, pw, pcx, cy = px1 - px0, py1 - py0, (px0 + px1) / 2, (py0 + py1) / 2
    out.append(rect(pcx - pl / 2, cy - pw / 2, pl, pw, "#ffffff",
                    f'rx="{pw * 0.1:.1f}" stroke="{panel_border(lv)}" stroke-width="{pw * 0.04:.1f}"'))
    if "rear" in t:
        out.append(stacked(lv["team"], t["rear"], rotate=90, ink=ink(lv)))       # read from behind the car

    # the swoosh round the rear corners: band and pinstripes level from the edge, the stripes into
    # the tail light, the band under it to a point
    if car.get("back_wrap") and not (bumpers and car.get("own_bumper_sheet")):      # body only
        bw = car["back_wrap"]
        bx, by, bww, bh = views["back"]["rect"]
        dy = by - ry                                # right view y -> back view y (same scale)
        top, bot = bw["band"][0] + dy, bw["band"][1] + dy
        acc = lv["accent"]
        for sgn, edge in ((1, bx), (-1, bx + bww)):
            def X(d):
                return edge + sgn * d
            tail = min((abs(t[0] - edge), abs(t[0] + t[2] - edge)) for t in car["back"]["tail"])[0]
            if "stripes_over" in bw:                # low lamps: the white fills the corner round them down to
                low, slant = bw["bottom"] + dy, 0.5     # the bumper, the stripes run above; one slanted end
                over = bw["stripes_over"]
                out.append(poly([(X(-20), top), (X(over), top), (X(over + (low - top) * slant), low), (X(-20), low)], band_colour(lv)))
                for off, w, col in ((11, 10, acc), (25, 4, band_colour(lv)), (33, 3, acc)):
                    ends = [over - (off + d) * slant for d in (w / 2, -w / 2)]
                    out.append(poly([(X(-20), top - off - w / 2), (X(ends[0]), top - off - w / 2),
                                     (X(ends[1]), top - off + w / 2), (X(-20), top - off + w / 2)], col))
                continue
            out.append(poly([(X(-20), top), (X(bw["tip"]), top), (X(bw["tip"] * 0.55), bot), (X(-20), bot)], band_colour(lv)))
            for off, w, col in ((11, 10, acc), (25, 4, band_colour(lv)), (33, 3, acc)):
                x0, x1 = sorted((X(-20), X(tail + 6)))
                out.append(rect(x0, top - off - w / 2, x1 - x0, w, col))

    # front and back: plates, tail lights, the collage of side sponsors
    for view in ("front", "back"):
        v = car[view]
        for x, y, w, h, edge in v.get("tail", []):
            out.append(tail_light(x, y, w, h, edge, v.get("tail_shares", (0.34, 0.42, 0.24))))
        if v.get("plate"):
            pcx, py, pw = v["plate"]
            slug = lv["title"] if view == "front" else lv["second"]
            out.append(pad_logo(slug, pcx - pw / 2, py, pw, r=4))
        if "collage" in v:
            out.append(collage(v["collage"], lv["collage"], start=0 if view == "back" else 6))
        if v.get("bumper_sponsor"):
            out.append(bumper_banner(model, view, v["bumper_sponsor"]))
        if v.get("bumper_banner"):
            out.append(banner(*v["bumper_banner"], stretch=0.75))
        if "wing" in v:
            out.append(banner(lv["team"], v["wing"], ink(lv), stretch=0.8))
    for box, slug in zip(t.get("wing", []), lv["collage"][1:]):       # on the wing, read from behind the car
        x0, y0, x1, y1 = box
        w = min(y1 - y0, (x1 - x0) / K)
        out.append(pad_logo(slug, (x0 + x1 - w) / 2, (y0 + y1 - w * K) / 2, w, rotate=90, r=6))
    out.append("</svg>")
    return "\n".join(out)


def windscreen_svg(lv, model):
    """The windscreen in the plane of the glass (bake_livery frame): tint and a sun strip at the top
    with the driver's name, straight across."""
    f = model.frames["windscreen"]
    w, h = math.ceil(f["w"]), math.ceil(f["h"])
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">',
           rect(0, 0, w, h, GLASS)]
    tris = model.frame_tris("windscreen")
    top = min(p[1] for t in tris for p in t)
    strip = (max(p[1] for t in tris for p in t) - top) * 0.24
    out.append(rect(0, 0, w, top + strip, lv["accent"]))
    text = contrast(lv["accent"])
    out.append(rect(0, top + strip, w, 3, text, 'opacity="0.85"'))
    name = DRIVERS[lv["color"]]
    size = strip * 0.62
    length = min(w * 0.55, size * 0.62 * len(name))
    out.append(f'<text x="{w / 2:.1f}" y="{top + strip / 2 + size * 0.36:.1f}" font-size="{size:.1f}" {FONT} '
               f'fill="{text}" text-anchor="middle" textLength="{length:.1f}" lengthAdjust="spacingAndGlyphs">{name}</text>')
    out.append("</svg>")
    return "\n".join(out)


def glass_svg(lv, model):
    """The glass sheet: tint, a sun strip with the team sponsor on the windscreen, stickers on the
    rear side windows and the rear window. Placed by the glass shapes of the model."""
    tex = model.layout["tex"]
    out = sheet_open(tex, GLASS)
    # rear window (the biggest glass piece seen from behind): second sponsor in white across its top
    back = model.pieces("back", "glass")
    if back:
        pts = back[0]
        x0, x1 = min(p[0] for p in pts), max(p[0] for p in pts)
        y0, y1 = min(p[1] for p in pts), max(p[1] for p in pts)
        out.append(tight_logo(lv["second"], (x0 + (x1 - x0) * 0.15, y0 + (y1 - y0) * 0.1,
                                             x1 - (x1 - x0) * 0.15, y0 + (y1 - y0) * 0.55)))
    else:                                           # a rear window lying flat: seen from above
        pts = min(model.pieces("top", "glass"), key=lambda ps: sum(p[0] for p in ps) / len(ps))
        x0, x1 = min(p[0] for p in pts), max(p[0] for p in pts)
        y0, y1 = min(p[1] for p in pts), max(p[1] for p in pts)
        out.append(tight_logo(lv["second"], (x0 + (x1 - x0) * 0.35, y0 + 20, x1 - (x1 - x0) * 0.08, y1 - 20), rotate=90))
    # rear side windows: team sponsor in white, inside the window behind the B-pillar
    for view in ("right", "left") if CARS[lv["car"]].get("side_window_logo", True) else ():
        wins = [p for p in model.pieces(view, "glass")[:2]]
        if len(wins) < 2:
            continue
        cx = lambda pts: sum(p[0] for p in pts) / len(pts)
        rear = min(wins, key=cx) if view == "right" else max(wins, key=cx)     # front is right / left
        x0, x1 = min(p[0] for p in rear), max(p[0] for p in rear)
        y0, y1 = min(p[1] for p in rear), max(p[1] for p in rear)
        # the window is slanted at the back: keep to its lower, full-width part
        if view == "right":
            box = (x0 + (x1 - x0) * 0.2, y0 + (y1 - y0) * 0.3, x1 - (x1 - x0) * 0.04, y1 - (y1 - y0) * 0.06)
        else:
            box = (x0 + (x1 - x0) * 0.04, y0 + (y1 - y0) * 0.3, x1 - (x1 - x0) * 0.2, y1 - (y1 - y0) * 0.06)
        out.append(tight_logo(lv["team"], box))
    out.append("</svg>")
    return "\n".join(out)


def intake_svg(lv, model):
    """The raised intakes behind the rear side windows: dark, with a thin accent line inside the edge."""
    out = sheet_open(model.layout["tex"], INTAKE)
    x, y, w, h = model.layout["views"]["top"]["rect"]
    pts = CARS[lv["car"]]["intakes"]
    for i, side in enumerate((pts, [(px, 2 * (y + h / 2) - py) for px, py in pts])):
        shape = " ".join(f"{px:.1f},{py:.1f}" for px, py in side)
        out.append(f'<clipPath id="in{i}"><polygon points="{shape}"/></clipPath>'
                   + poly(side, INTAKE, f'stroke="{lv["accent"]}" stroke-width="11" clip-path="url(#in{i})"'))
    out.append("</svg>")
    return "\n".join(out)


def mudflap_svg(lv, model):
    """Mudflaps in the accent colour with a common sticker, seen from behind under the bumper."""
    out = sheet_open(model.layout["tex"], lv["accent"])
    for box in CARS[lv["car"]].get("mudflap", []):
        out.append(tight_logo(spare_common(lv)[1], box, ink=contrast(lv["accent"])))
    out.append("</svg>")
    return "\n".join(out)


CAR_NAMES = {"renault_5_turbo": "Renault 5 Turbo", "lancia_abarth_037": "Lancia Abarth 037"}


def sponsor_names():
    """slug -> name, from the bold names in wrc.md (slugs as in make_logos.py)."""
    with open(os.path.join(ROOT, "sponsors", "wrc.md")) as f:
        names = re.findall(r"^- \*\*(.+?)\*\*", f.read(), re.M)
    return {slugify(n): n for n in names}


def wrc_sections():
    """wrc.md -> {"Red": [slugs], ..., "Multipass Racing": [team slugs], ..., "common": [slugs]}."""
    out, key = {}, None
    with open(os.path.join(ROOT, "sponsors", "wrc.md")) as f:
        for line in f:
            m = re.match(r"^## (.+)$", line)
            if m:
                key = "common" if "Общие" in m.group(1) else m.group(1).strip()
            m = re.match(r"^### (Red|Yellow|Blue|Green|Orange|Purple)\b", line)
            if m:
                key = m.group(1)
            m = re.match(r"^- \*\*(.+?)\*\*", line)
            if m and key:
                out.setdefault(key, []).append(slugify(m.group(1)))
    return out


def slugify(name):
    return re.sub(r"[^a-z0-9]+", "-", name.lower().replace("'", "")).strip("-")


TEAM_OF = {"Red": "Multipass Racing", "Yellow": "Multipass Racing", "Blue": "Multipass Racing",
           "Green": "Hyperdrive Rally Team", "Orange": "Hyperdrive Rally Team", "Purple": "Hyperdrive Rally Team"}


def radiator_grille(model, slats=7):
    """A grille: dark frame, horizontal slats and a vertical bar in the middle (seen from the front)."""
    xs, ys = [], []
    for vi, _, m in model.faces:
        if m == "radiator":
            xs += [model.verts[i][0] for i in vi]
            ys += [model.verts[i][1] for i in vi]
    x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
    hole, slat, frame = bytes((8, 8, 8)), bytes((58, 58, 60)), bytes((34, 34, 36))

    def f(p, n):
        u = (p[0] - x0) / ((x1 - x0) or 1)          # across, 0..1
        v = (y1 - p[1]) / ((y1 - y0) or 1)          # down, 0..1
        if u < 0.035 or u > 0.965 or v < 0.1 or v > 0.9:
            return frame
        if abs(u - 0.5) < 0.018:
            return frame
        return slat if ((v - 0.1) / 0.8 * slats) % 1.0 < 0.42 else hole
    return f


def grille_svg(model):
    """The Lancia's grille: black mesh in two chrome-framed halves that meet at a small shield."""
    out = sheet_open(model.layout["tex"], "#0b0b0c")
    x0, y0, x1, y1 = model.bbox("front", "radiator")
    w, h, cx = x1 - x0, y1 - y0, (x0 + x1) / 2
    step = 6
    lines = "".join(f"M{x0 + i * step:.1f} {y0:.1f}V{y1:.1f}" for i in range(int(w / step) + 1))
    lines += "".join(f"M{x0:.1f} {y0 + i * step:.1f}H{x1:.1f}" for i in range(int(h / step) + 1))
    out.append(f'<path d="{lines}" stroke="#2e2e31" stroke-width="1.6"/>')
    chrome, m = "#d9dcdf", 5
    for s in (-1, 1):                               # outer end slightly slanted, inner end round the shield
        half = [(cx + s * 15, y0 + m), (cx + s * (w / 2 - m), y0 + m), (cx + s * (w / 2 - m - 7), y1 - m),
                (cx + s * 5, y1 - m), (cx + s * 5, y0 + h * 0.62), (cx + s * 15, y0 + h * 0.42)]
        out.append(poly(half, "none", f'stroke="{chrome}" stroke-width="4.5" stroke-linejoin="round"'))
    sw, sy, sh = 11, y0 + 3, h * 0.56
    shield = (f"M{cx - sw:.1f} {sy:.1f}H{cx + sw:.1f}V{sy + sh * 0.55:.1f}"
              f"Q{cx + sw:.1f} {sy + sh * 0.85:.1f} {cx:.1f} {sy + sh:.1f}"
              f"Q{cx - sw:.1f} {sy + sh * 0.85:.1f} {cx - sw:.1f} {sy + sh * 0.55:.1f}Z")
    out.append(f'<path d="{shield}" fill="#1c3f86" stroke="{chrome}" stroke-width="3.5" stroke-linejoin="round"/>')
    out.append("</svg>")
    return "\n".join(out)


def mirror_glass(model):
    """Wing mirror glass: a silvery reflection, lighter at the top."""
    ys = [model.verts[i][1] for vi, _, m in model.faces if m == "mirror_glass" for i in vi] or [0, 1]
    y0, y1 = min(ys), max(ys)

    def f(p, n):
        t = (p[1] - y0) / ((y1 - y0) or 1)
        return bytes(int(a + (b - a) * t) for a, b in zip((96, 108, 120), (196, 208, 218)))
    return f


def rim_paint(model, colour):
    """Spokes, lip and hub in the car's colour; the deepest layer (between the spokes) black."""
    wheels = model.wheels()
    paint, dark = bytes(bake_hex(colour)), bytes((14, 14, 14))

    def f(p, n):
        w = wheels[(p[0] > 0, p[2] > 0)]
        lo, hi = w["rim"][0], w["rim"][1]
        depth = (abs(p[0]) - lo) / ((hi - lo) or 1)
        return dark if depth < 0.25 else paint
    return f


def flat_rim_paint(model, colour, spokes=8):
    """Wheels modelled as flat discs: spokes, lip and hub drawn in the car's colour, black between."""
    wheels = model.wheels()
    paint, dark, bolt = bytes(bake_hex(colour)), bytes((14, 14, 14)), bytes((40, 40, 42))

    def f(p, n):
        w = wheels[(p[0] > 0, p[2] > 0)]
        dy, dz = p[1] - w["cy"], p[2] - w["cz"]
        r = math.hypot(dy, dz) / ((w["rim"][3] - w["rim"][2]) / 2)
        if r < 0.09:
            return bolt
        if r > 0.86 or r < 0.26:
            return paint
        a = (math.atan2(dy, dz) / (2 * math.pi) * spokes) % 1.0
        half = (0.16 + 0.05 * r) / r * spokes / (4 * math.pi)            # near-constant width, a bit wider outside
        return paint if min(a, 1 - a) < half else dark
    return f


def tyre_tread(model, blocks=28):
    """Tread blocks on the running surface (staggered, with a groove in the middle); plain rubber
    on the sidewalls."""
    import math
    wheels = model.wheels()
    rubber, block, groove = bytes((30, 30, 30)), bytes((46, 46, 46)), bytes((12, 12, 12))

    def f(p, n):
        if abs(n[0]) > 0.5:                         # sidewall
            return rubber
        w = wheels[(p[0] > 0, p[2] > 0)]
        lo, hi = w["tyre"][0], w["tyre"][1]
        across = (abs(p[0]) - lo) / ((hi - lo) or 1)          # 0 inner .. 1 outer edge
        if abs(across - 0.5) < 0.06:
            return groove
        a = (math.atan2(p[1] - w["cy"], p[2] - w["cz"]) / (2 * math.pi)) * blocks
        a += 0.5 if across > 0.5 else 0.0
        return groove if (a % 1.0) < 0.22 else block
    return f


def bake_hex(c):
    return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))


# sponsors kept for one place only: Flat Out Energy goes across the rear bumper of every R5
RESERVED = {"flat-out-energy"}


# the cars' descriptions in TTS start with the real length (as in the save)
REAL_LENGTH = {"renault_5_turbo": "3.66", "lancia_abarth_037": "3.92"}


def sponsors_in_order(lv):
    """The livery's sponsors for the description: the hood (main), the side band (also on the rear
    window), the team's (rear side windows or the wing), then the front fenders, the collage on the
    back and the mudflaps. Flat Out Energy (rear bumper of every car) is left out."""
    out = []
    flaps = [spare_common(lv)[1]] if "mudflap" in CARS[lv["car"]] else []
    for slug in [lv["title"], lv["second"], lv["team"], *lv["stickers"], *lv["collage"], *flaps]:
        if slug not in out and slug not in RESERVED:
            out.append(slug)
    return out


def description(lv, names):
    """The text for the car's Description in TTS: real length, then the sponsors, one per line."""
    return "\n".join([f'Real length {REAL_LENGTH[lv["car"]]} m.', "Sponsors:"]
                     + [names.get(slug, slug) for slug in sponsors_in_order(lv)])


def texture_path(lv):
    return os.path.join(PAINTED, f'{lv["car"]}_{lv["id"].replace("-", "_")}.png')


def check(liveries):
    """Flat Out Energy only on the rear bumper; every other sponsor at least once on each car."""
    everyone = {s for k, v in wrc_sections().items() for s in v} - RESERVED
    for car in {lv["car"] for lv in liveries}:
        seen = set()
        for lv in (lv for lv in liveries if lv["car"] == car):
            used = {lv["title"], lv["second"], lv["team"], *lv["stickers"], *lv["collage"]}
            assert not used & RESERVED, f'{lv["id"]}: {used & RESERVED} is reserved for the rear bumper'
            seen |= used
        assert not everyone - seen, f"{car}: sponsors not used: {sorted(everyone - seen)}"


# liveries made per car: all 24 (None) or a trial
MADE = {"renault_5_turbo": None, "lancia_abarth_037": None}


def main():
    import bake_livery
    liveries = []
    for car, ids in MADE.items():
        made = [lv for lv in make_liveries(car) if ids is None or lv["id"] in ids]
        if ids is None:
            check(made)
        liveries += made
    only = sys.argv[2:]                        # optional livery ids to (re)make, e.g. red-2
    size = int(sys.argv[1]) if len(sys.argv) > 1 else 2048
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(PAINTED, exist_ok=True)
    models = {}
    for lv in liveries:
        if only and lv["id"] not in only and f'{lv["car"]}:{lv["id"]}' not in only:
            continue
        model = models.setdefault(lv["car"], bake_livery.Car(lv["car"]))
        base = os.path.join(OUT, f'{lv["id"]}.{lv["car"]}')
        car = CARS[lv["car"]]
        own = car.get("own_bumper_sheet")
        sheets = {}
        for kind, svg in (("body", livery_svg(lv, model, bumpers=not own)), ("glass", glass_svg(lv, model)),
                          ("windscreen", windscreen_svg(lv, model)), ("mudflap", mudflap_svg(lv, model) if "mudflap" in car else None),
                          ("bumper", livery_svg(lv, model) if own else None),
                          ("intake", intake_svg(lv, model) if "intakes" in car else None),
                          ("radiator", grille_svg(model) if car.get("grille") else None)):
            if svg is None:
                continue
            with open(f"{base}.{kind}.svg", "w") as f:
                f.write(svg)
            sheets[kind] = bake_livery.render_rgba(f"{base}.{kind}.svg")
        body = ("sheet", sheets["body"])
        sources = {"body": body, "bumper": body, "sill": body, "mirrors": body,
                   "glass": ("sheet", sheets["glass"]), "windscreen": ("sheet", sheets["windscreen"]),
                   "light_front": ("flat", "#ffe58c"), "radiator": ("func", radiator_grille(model)), "mirror_glass": ("func", mirror_glass(model)),
                   "wiper": ("flat", "#111111"), "tyre": ("func", tyre_tread(model)), "rim": ("func", (flat_rim_paint if CARS[lv["car"]].get("flat_rims") else rim_paint)(model, PLAYER[lv["color"]])),
                   "bottom": ("flat", UNDER), "black": ("flat", PLASTIC)}
        for kind in ("mudflap", "bumper", "radiator", "intake"):
            if kind in sheets:
                sources[kind] = ("sheet", sheets[kind])
        bake_livery.bake(model, sources, size, texture_path(lv))
        print("wrote", os.path.relpath(texture_path(lv), ROOT))
    names = sponsor_names()
    manifest = [{"id": lv["id"], "color": lv["color"], "car": lv["car"],
                 "car_name": CAR_NAMES[lv["car"]],
                 "model": f'models/cars/painted/wrc/{lv["car"]}.obj',
                 "texture": "models/" + os.path.relpath(texture_path(lv), os.path.join(ROOT, "models")),
                 "sponsors": [names.get(slug, slug) for slug in
                              [lv["title"], lv["second"], lv["team"]] + lv["stickers"]],
                 "collage": [names.get(slug, slug) for slug in lv["collage"]],
                 "description": description(lv, names)}
                for lv in liveries]
    with open(os.path.join(OUT, "liveries.json"), "w") as f:
        json.dump(manifest, f, indent=1, ensure_ascii=False)
    # the descriptions, to paste into TTS
    for car in {lv["car"] for lv in liveries}:
        with open(os.path.join(PAINTED, f"{car}_descriptions.txt"), "w") as f:
            f.write(f"# {CAR_NAMES[car]}: the cars' Description in TTS, per livery (tools/make_liveries.py)\n")
            for lv in liveries:
                if lv["car"] == car:
                    f.write(f'\n## {os.path.basename(texture_path(lv))}\n{description(lv, names)}\n')


if __name__ == "__main__":
    main()
