#!/usr/bin/env python3
"""The players' garages painted as WRC service bays: the model with UVs and one texture per colour.

The garage is all flat faces, so its UVs are made here: every outer wall, the door side and both
roof slopes are projected straight onto their own panel of the texture (S px per model unit, text
reads from outside); everything else (edges, inside, underside) points at a flat colour swatch.

Colours, sponsors, drivers and logos are shared with the cars (make_liveries.py, wrc.md).
Rules: sponsors/liveries/RULES.md. Flat Out Energy is not used here.

Writes models/garage/painted/wrc/garage.obj, garage_<colour>.png and sponsors/liveries/garages.json
(for the page). Needs node + @resvg/resvg-js.

Run: NODE_PATH=<dir>/node_modules python3 sponsors/tools/make_garages.py [colours...]
"""
import json
import math
import os
import re
import subprocess
import sys

from make_liveries import (COLOURS, DRIVERS, FONT, OUT, PLAYER, RESERVED, ROOT, SCHEMES, TEAM_OF, TOOLS,
                           band_ink, content_box, contrast, ink, offset_path, pad_logo, poly, rect, sponsor_names,
                           tight_logo, word_texts, words_box, wrc_sections)
from unwrap import face_normal

SRC = os.path.join(ROOT, "models", "garage", "not_painted", "garage.obj")
PAINTED = os.path.join(ROOT, "models", "garage", "painted", "wrc")
TEX, S, GAP, BLEED = 2048, 445.0, 16, 6

# the model (its units): half width and half length of the walls, ground, wall top, ridge of the gable
WX, WZ, Y0, Y1, YG = 0.77227, 1.37293, -0.36016, 0.66953, 0.991
DOOR = (-0.601, 0.601, -0.343, 0.541)                    # opening: x0, x1, y0, y1
RIBS = (0.320, 0.099, -0.122)                            # the joints between the door's sections
ROOF_Z = 1.48019                                         # half length of the roof
EAVE, RIDGE = (0.85148, 0.692), (-0.020, 1.05534)        # a slope's top face: (outwards, up)
SLOPE = math.dist(EAVE, RIDGE)

SIDE_W, SIDE_H = 2 * WZ * S, (Y1 - Y0) * S
END_W, END_H = 2 * WX * S, (YG - Y0) * S
ROOF_W, ROOF_H = 2 * ROOF_Z * S, SLOPE * S
_x2 = GAP + ROOF_W + GAP
PANELS = {                                               # name: x, y, w, h on the texture
    "right": (GAP, GAP, SIDE_W, SIDE_H),
    "left": (GAP, GAP * 2 + SIDE_H, SIDE_W, SIDE_H),
    "roof_right": (GAP, GAP * 3 + SIDE_H * 2, ROOF_W, ROOF_H),
    "roof_left": (GAP, GAP * 4 + SIDE_H * 2 + ROOF_H, ROOF_W, ROOF_H),
    "front": (_x2, GAP, END_W, END_H),
    "back": (_x2, GAP * 2 + END_H, END_W, END_H),
}
SWATCHES = {k: (_x2 + i * 80, GAP * 3 + END_H * 2, 64, 64) for i, k in enumerate(("dark", "roof", "trim", "frame"))}

DARK, ROOF, DOOR_COLOUR, HAZARD = "#1b1b1b", "#23272c", "#eceae4", "#f2b705"
BAND_FRONT, BAND_BACK = 0.29 * S, 0.40 * S               # height of the band at the door and at the back


# ---------------------------------------------------------------- model

def place(n, pts):
    """Panel (or swatch) of a face and its corners there, in the panel's px."""
    x, y, z = (sum(p[a] for p in pts) / 3 for a in range(3))
    if n[1] > 0.9 and abs(n[0]) > 0.3:                                # roof slopes
        side = 1 if n[0] > 0 else -1

        def roof(p):
            return ((ROOF_Z - side * p[2]) * S, math.dist((side * p[0], p[1]), RIDGE) * S)
        return ("roof_right" if side > 0 else "roof_left"), [roof(p) for p in pts]
    if abs(n[0]) > 0.99 and abs(x) > 0.77:
        side = 1 if x > 0 else -1
        if n[0] * side > 0:
            return ("right" if side > 0 else "left"), [((WZ - side * p[2]) * S, (Y1 - p[1]) * S) for p in pts]
    if n[2] > 0.99 and 1.32 < z < 1.4:
        return "front", [((p[0] + WX) * S, (YG - p[1]) * S) for p in pts]
    if n[2] < -0.99 and -1.4 < z < -1.36:
        return "back", [((WX - p[0]) * S, (YG - p[1]) * S) for p in pts]
    if abs(n[2]) > 0.99 and abs(z) > 1.45 or (n[1] < -0.3 and abs(n[0]) > 0.9):
        return "trim", None                                           # gable edges and eaves of the roof
    if n[1] > 0.3 and abs(n[0]) > 0.9:
        return "roof", None                                           # ridge
    if z > 1.28 and abs(x) < 0.61 and y > Y0 + 0.01:
        return "frame", None                                          # reveals of the doorway, ribs
    return "dark", None


def write_model(path):
    verts, faces = [], []
    with open(SRC) as f:
        for line in f:
            p = line.split()
            if p and p[0] == "v":
                verts.append(tuple(map(float, p[1:4])))
            elif p and p[0] == "f":
                faces.append([int(c.split("/")[0]) - 1 for c in p[1:]])
    out_v, out_t, out_n, out_f, counts = [], [], [], [], {}
    for f in faces:
        pts = [verts[i] for i in f]
        n = face_normal(*pts)
        name, local = place(n, pts)
        counts[name] = counts.get(name, 0) + 1
        x, y, w, h = PANELS.get(name) or SWATCHES[name]
        corners = [(x + u, y + v) for u, v in local] if local else [(x + w / 2, y + h / 2)] * 3
        k = len(out_v)
        out_v += pts
        out_t += [(u / TEX, 1 - v / TEX) for u, v in corners]
        out_n.append(n)
        out_f.append((k + 1, k + 2, k + 3, len(out_n)))
    with open(path, "w") as f:
        f.write("# Garage for the WRC liveries: not_painted/garage.obj with UVs (sponsors/tools/make_garages.py). Opening at +Z.\n")
        f.writelines("v %.5f %.5f %.5f\n" % v for v in out_v)
        f.writelines("vt %.6f %.6f\n" % t for t in out_t)
        f.writelines("vn %.5f %.5f %.5f\n" % n for n in out_n)
        f.writelines(f"f {a}/{a}/{n} {b}/{b}/{n} {c}/{c}/{n}\n" for a, b, c, n in out_f)
    print("wrote", os.path.relpath(path, ROOT), counts)


# ---------------------------------------------------------------- drawing (each panel in its own px)

def words(text, cx, base, size, length, fill, extra=""):
    return (f'<text x="{cx:.1f}" y="{base:.1f}" font-size="{size:.1f}" {FONT} fill="{fill}" text-anchor="middle" '
            f'textLength="{length:.1f}" lengthAdjust="spacingAndGlyphs" {extra}>{text}</text>')


def checker(x, y, cols, rows, a, colours=("#ffffff", "#161616")):
    return "".join(rect(x + c * a, y + r * a, a + 0.3, a + 0.3, colours[(r + c) % 2]) for r in range(rows) for c in range(cols))


def band(lv, top, w, h):
    """The band under the line `top` down to the ground, with the cars' double pinstripe over it."""
    b, a = lv["band"], lv["accent"]
    return (f'<path d="{top} L {w + 20:.1f} {h + 20:.1f} L -20 {h + 20:.1f} Z" fill="{b}"/>'
            f'<path d="{offset_path(top, 11)}" fill="none" stroke="{a}" stroke-width="10"/>'
            f'<path d="{offset_path(top, 25)}" fill="none" stroke="{b}" stroke-width="4"/>'
            f'<path d="{offset_path(top, 33)}" fill="none" stroke="{a}" stroke-width="3"/>')


def shade(w, y, h, strength=0.35):
    """Soft shadow under the eaves."""
    return "".join(rect(-BLEED, y + i * h / 12, w + 2 * BLEED, h / 12 + 0.4, "#000000", f'opacity="{strength * (1 - i / 12) ** 2:.3f}"')
                   for i in range(12))


def on_band(lv, slug, box):
    one = band_ink(lv)
    return tight_logo(slug, box, white=one is not None, fill=1.0, ink=one, crop=(0, 0, content_box(slug)[2] + 8, 200))


def banner(lv, slug, x, y, w):
    h = w * 200 / 480
    return rect(x - 6, y - 6, w + 12, h + 12, lv["frame"], 'rx="10"') + pad_logo(slug, x, y, w, r=5)


def side(lv, view):
    w, h = SIDE_W, SIDE_H
    lo, hi = h - BAND_FRONT, h - BAND_BACK
    # right wall: the door end is on the left; the band steps up towards the back
    top = f"M -20 {lo:.1f} L 150 {lo:.1f} C 330 {lo:.1f} 330 {hi:.1f} 510 {hi:.1f} L {w + 20:.1f} {hi:.1f}"
    if view == "left":
        top = f"M -20 {hi:.1f} L {w - 510:.1f} {hi:.1f} C {w - 330:.1f} {hi:.1f} {w - 330:.1f} {lo:.1f} {w - 150:.1f} {lo:.1f} L {w + 20:.1f} {lo:.1f}"
    out = [band(lv, top, w, h)]
    bw, by = 420, 34
    a, b = lv["banners"][view]
    out += [banner(lv, a, 34, by, bw), banner(lv, b, w - 34 - bw, by, bw)]
    one, two = lv["team_name"]
    out += [words(one, w / 2, by + 78, 50, 262, ink(lv)), words(two, w / 2, by + 126, 44, 262, ink(lv)),
            checker(w / 2 - 131, by + 146, 20, 2, 13.1)]
    # the team's sponsors along the band
    for i, slug in enumerate(lv["team"]):
        cx = w * (0.2 + 0.3 * i)
        low = h - (BAND_FRONT if (cx < 420 if view == "right" else cx > w - 420) else BAND_BACK)
        out.append(on_band(lv, slug, (cx - 160, low + 14, cx + 160, h - 14)))
    out.append(shade(w, 0, 40))
    return "".join(out)


def front(lv):
    w, h = END_W, END_H
    X, Y = (lambda x: (x + WX) * S), (lambda y: (YG - y) * S)
    out = [band(lv, f"M -20 {h - BAND_FRONT:.1f} L {w + 20:.1f} {h - BAND_FRONT:.1f}", w, h)]
    x0, x1, y0, y1 = X(DOOR[0]), X(DOOR[1]), Y(DOOR[3]), Y(DOOR[2])
    # hazard stripes round the doorway
    t = 15
    out.append(f'<clipPath id="hz"><path d="M {x0 - t} {h + 9} V {y0 - t} H {x1 + t} V {h + 9} Z"/></clipPath><g clip-path="url(#hz)">'
               + rect(x0 - t, y0 - t, x1 - x0 + 2 * t, h, "#161616"))
    for k in range(-30, 60):
        px = x0 + k * 30
        out.append(poly([(px, y0 - t), (px + 15, y0 - t), (px + 15 - h, y0 - t + h), (px - h, y0 - t + h)], HAZARD))
    out.append("</g>")
    # the door: sections with a shadow at each joint, windows in the top one
    out.append(rect(x0, y0, x1 - x0, h - y0 + BLEED, DOOR_COLOUR))
    joints = [y0] + [Y(r) for r in RIBS] + [y1]
    for a, b in zip(joints, joints[1:]):
        out.append(rect(x0, a, x1 - x0, 5, "#ffffff", 'opacity="0.8"') + rect(x0, b - 7, x1 - x0, 7, "#9b9992"))
    n, m = 4, 26
    ww = (x1 - x0 - m * (n + 1)) / n
    for i in range(n):
        wx, wy, wh = x0 + m + i * (ww + m), joints[0] + 20, joints[1] - joints[0] - 42
        out.append(rect(wx - 4, wy - 4, ww + 8, wh + 8, "#8d8b85", 'rx="6"') + rect(wx, wy, ww, wh, "#16202a", 'rx="4"')
                   + poly([(wx + ww * .55, wy), (wx + ww * .75, wy), (wx + ww * .45, wy + wh), (wx + ww * .25, wy + wh)], "#ffffff", 'opacity="0.13"'))
    # the title sponsor over the lower sections: a big icon, its words under it
    slug = lv["title"]
    split = y1 - 112
    _, wy, _, wh = words_box(slug)
    wx = min(x for x, *_ in word_texts(slug)) - 1
    art = (tight_logo(slug, (x0 + 20, joints[1] - 24, x1 - 20, split + 8), white=False, fill=1.0, crop=(0, 0, min(188, wx + 1), 200))
           + tight_logo(slug, (x0 + 20, split, x1 - 20, y1 - 8), white=False, fill=1.0,
                        crop=(wx, wy, content_box(slug)[2] + 8 - wx, wh)))
    out.append(re.sub(r'<rect x="6" y="14" width="468" height="172"[^>]*/>', "", art))     # a logo's own plate: the door is the plate
    # the board with the driver's name, cut to the slope of the gable
    b0, b1 = Y(0.765), Y(0.585)
    text = contrast(lv["accent"])
    out.append(poly([(X(-.47), b0), (X(.47), b0), (X(.62), b0 + 60), (X(.62), b1), (X(-.62), b1), (X(-.62), b0 + 60)], lv["accent"],
                    f'stroke="{text}" stroke-width="4" stroke-linejoin="round"'))
    name = DRIVERS[lv["color"]]
    out.append(words(name, w / 2, b1 - 18, 54, min(425, 36 * len(name)), text))
    out.append(checker(w / 2 - 52, b0 - 40, 8, 2, 13))
    return "".join(out)


def back(lv):
    w, h = END_W, END_H
    top = h - BAND_BACK
    out = [band(lv, f"M -20 {top:.1f} L {w + 20:.1f} {top:.1f}", w, h)]
    slugs = lv["collage"]
    for slug, (a, b) in zip(slugs[-2:], ((0.05, 0.49), (0.51, 0.95))):
        out.append(on_band(lv, slug, (w * a, top + 22, w * b, h - 22)))
    rest = slugs[:-2]
    y0, y1 = (YG - Y1) * S - 6, top - 42
    rows = [rest[:(len(rest) + 1) // 2], rest[(len(rest) + 1) // 2:]]
    cw = (w - 36) / len(rows[0])
    lw = min(cw - 18, (y1 - y0) / 2 / 200 * 480 - 26)
    for r, row in enumerate(rows):
        for c, slug in enumerate(row):
            cx, cy = w / 2 + (c - (len(row) - 1) / 2) * (lw + 22), y0 + (y1 - y0) * (0.25 + 0.5 * r)
            out.append(pad_logo(slug, cx - lw / 2, cy - lw * 200 / 960, lw, rotate=(-3, 2, -2, 3, 2, -3)[(r * 3 + c) % 6], r=6))
    out.append(checker(w / 2 - 52, 70, 8, 3, 13))
    return "".join(out)


def roof(lv):
    """A dark corrugated slope, the ridge at the top: stripes in the player's colour, the team's name."""
    w, h = ROOF_W, ROOF_H
    c = PLAYER[lv["color"]]
    out = [rect(-BLEED, -BLEED, w + 2 * BLEED, h + 2 * BLEED, ROOF)]
    out += [rect(-BLEED, 0, w + 2 * BLEED, 74, c), rect(-BLEED, 84, w + 2 * BLEED, 6, "#ffffff"), rect(-BLEED, 98, w + 2 * BLEED, 12, c)]
    out.append(rect(-BLEED, h - 30, w + 2 * BLEED, 40, c) + rect(-BLEED, h - 42, w + 2 * BLEED, 5, "#ffffff"))
    out.append(checker(34, 142, 4, 7, 30) + checker(w - 34 - 120, 142, 4, 7, 30))
    one, two = lv["team_name"]
    out.append(words(one, w / 2, 262, 158, 900, "#ffffff") + words(two, w / 2, 346, 88, 66 * len(two), c))
    bar = (900 - 66 * len(two)) / 2 - 24                              # bars either side of the second line
    out += [rect(x, 302, bar, 22, c) for x in (w / 2 - 450, w / 2 + 450 - bar)]
    for i in range(int(w / 26) + 2):                                  # corrugation over everything
        out.append(rect(i * 26, -BLEED, 5, h + 2 * BLEED, "#000000", 'opacity="0.28"') + rect(i * 26 + 5, -BLEED, 3, h + 2 * BLEED, "#ffffff", 'opacity="0.10"'))
    return "".join(out)


def garage_svg(lv):
    c = PLAYER[lv["color"]]
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {TEX} {TEX}" width="{TEX}" height="{TEX}">', rect(0, 0, TEX, TEX, c)]
    draw = {"right": side(lv, "right"), "left": side(lv, "left"), "front": front(lv), "back": back(lv),
            "roof_right": roof(lv), "roof_left": roof(lv)}
    for name, (x, y, w, h) in PANELS.items():
        out.append(f'<clipPath id="c-{name}"><rect x="{-BLEED}" y="{-BLEED}" width="{w + 2 * BLEED:.1f}" height="{h + 2 * BLEED:.1f}"/></clipPath>'
                   f'<g transform="translate({x:.1f} {y:.1f})"><g clip-path="url(#c-{name})">{draw[name]}</g></g>')
    for name, colour in (("dark", DARK), ("roof", c), ("trim", c), ("frame", "#77756f")):
        out.append(rect(*SWATCHES[name], colour))
    return "\n".join(out + ["</svg>"])


# hand-picked sponsors for the door; each swaps places with the colour's first one
TITLES = {"Yellow": "picket-fence-construction", "Blue": "sala-photo-studio", "Purple": "make-it-so-tools"}


def garage(colour):
    """Sponsors: the door has the colour's first one (or TITLES), the side walls four more on banners and the
    team's on the band, the back wall the rest of the colour's and the common ones."""
    sec = wrc_sections()
    own, common = sec[colour], [s for s in sec["common"] if s not in RESERVED]
    i = own.index(TITLES.get(colour, own[0]))
    own[0], own[i] = own[i], own[0]
    b, accent = SCHEMES[colour][0]
    team = TEAM_OF[colour].upper().split(" ", 1)
    lv = {"color": colour, "band": b, "accent": accent, "title": own[0], "team": sec[TEAM_OF[colour]],
          "team_name": team, "frame": accent,
          "banners": {"right": own[1:3], "left": own[3:5]}, "collage": own[5:] + common}
    used = {lv["title"], *lv["team"], *own[1:5], *lv["collage"]}
    assert not used & RESERVED and used == set(own) | set(common) | set(lv["team"])
    return lv


def main():
    colours = [c for c in COLOURS if not sys.argv[1:] or c.lower() in {a.lower() for a in sys.argv[1:]}]
    os.makedirs(PAINTED, exist_ok=True)
    write_model(os.path.join(PAINTED, "garage.obj"))
    for colour in colours:
        lv = garage(colour)
        svg, png = os.path.join(OUT, f"garage-{colour.lower()}.svg"), os.path.join(PAINTED, f"garage_{colour.lower()}.png")
        with open(svg, "w") as f:
            f.write(garage_svg(lv))
        subprocess.run(["node", os.path.join(TOOLS, "svg2png.js"), svg, png], check=True, stdout=subprocess.DEVNULL)
        print("wrote", os.path.relpath(png, ROOT))
    names = sponsor_names()
    made = [c for c in COLOURS if os.path.exists(os.path.join(PAINTED, f"garage_{c.lower()}.png"))]
    with open(os.path.join(OUT, "garages.json"), "w") as f:
        json.dump([{"color": c, "team": TEAM_OF[c], "driver": DRIVERS[c], "title": names[garage(c)["title"]],
                    "model": "models/garage/painted/wrc/garage.obj",
                    "texture": f"models/garage/painted/wrc/garage_{c.lower()}.png"} for c in made], f, indent=1, ensure_ascii=False)


if __name__ == "__main__":
    main()
