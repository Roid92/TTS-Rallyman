#!/usr/bin/env python3
"""Roof gear displays for the painted cars: 0..6 as on the Gear cards (seven-segment digits in the
gear's colour on a dark board). The board has the shape of the white panel on the cars' roofs
(make_liveries.py, livery_svg), so it covers the panel as a decal (src/global/roof_gear.lua).

Writes models/cars/painted/roof_gear/<gear>.png. Needs node + @resvg/resvg-js.
Run: NODE_PATH=<dir>/node_modules python3 sponsors/tools/make_roof_gear.py
"""
import os
import subprocess

from make_liveries import CARS, OUT, ROOT, TOOLS, poly, rect

DEST = os.path.join(ROOT, "models", "cars", "painted", "roof_gear")
COLOURS = ["#fff5e2", "#58b143", "#e9d92d", "#ffc225", "#ff991d", "#ff5924", "#ff2325"]
SEGMENTS = ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc"]
_x0, _y0, _x1, _y1 = CARS["renault_5_turbo"]["top"]["roof"]
H = 512
W = round(H * (_y1 - _y0) * 0.7 / ((_x1 - _x0) * 0.62))          # the panel: across / along the car


def digit(gear, cx, cy, w, h, t):
    """Seven-segment digit w x h, segments t thick with mitred ends and a gap between them."""
    x0, x1, y0, y1, g = cx - w / 2, cx + w / 2, cy - h / 2, cy + h / 2, t * 0.12
    m = t / 2
    seg = {
        "a": [(x0 + 2 * g, y0), (x1 - 2 * g, y0), (x1 - t - g, y0 + t), (x0 + t + g, y0 + t)],
        "d": [(x0 + 2 * g, y1), (x1 - 2 * g, y1), (x1 - t - g, y1 - t), (x0 + t + g, y1 - t)],
        "g": [(x0 + m + g * 1.6, cy), (x0 + t + g, cy - m), (x1 - t - g, cy - m), (x1 - m - g * 1.6, cy), (x1 - t - g, cy + m), (x0 + t + g, cy + m)],
        "f": [(x0, y0 + 2 * g), (x0 + t, y0 + t + g), (x0 + t, cy - m - g), (x0 + m, cy - g * 1.6), (x0, cy - m - g)],
        "b": [(x1, y0 + 2 * g), (x1 - t, y0 + t + g), (x1 - t, cy - m - g), (x1 - m, cy - g * 1.6), (x1, cy - m - g)],
        "e": [(x0, y1 - 2 * g), (x0 + t, y1 - t - g), (x0 + t, cy + m + g), (x0 + m, cy + g * 1.6), (x0, cy + m + g)],
        "c": [(x1, y1 - 2 * g), (x1 - t, y1 - t - g), (x1 - t, cy + m + g), (x1 - m, cy + g * 1.6), (x1, cy + m + g)],
    }
    if gear == 1:                                                  # the cards have the 1 in the middle
        seg = {k: [(x - (w - t) / 2, y) for x, y in seg[k]] for k in "bc"}
    return "".join(poly(seg[s], COLOURS[gear]) for s in SEGMENTS[gear])


def main():
    os.makedirs(DEST, exist_ok=True)
    for gear in range(7):
        r = W * 0.1
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">'
               + rect(0, 0, W, H, "#17110f", f'rx="{r:.1f}"')
               + rect(20, 20, W - 40, H - 40, "none", f'rx="{r * 0.5:.1f}" stroke="#7a625c" stroke-width="6"')
               + digit(gear, W / 2, H / 2, 254, 392, 62) + "</svg>")
        path = os.path.join(OUT, f"roof-gear-{gear}.svg")
        with open(path, "w") as f:
            f.write(svg)
        subprocess.run(["node", os.path.join(TOOLS, "svg2png.js"), path, os.path.join(DEST, f"{gear}.png")],
                       check=True, stdout=subprocess.DEVNULL)
    print("wrote", os.path.relpath(DEST, ROOT), W, H)


if __name__ == "__main__":
    main()
