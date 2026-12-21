#!/usr/bin/env python3
"""The texture sheet "by views" for the liveries.

Every triangle goes to the view it faces most: right side (+X), left side (-X), top (+Y),
front (-Z), back (+Z) or bottom (-Y); it is projected orthographically onto that view. The
texture is then a sheet of these views, so a livery is drawn like a technical drawing: a
stripe drawn on the side view lands on the side of the car.

Model axes (as in models/cars/not_painted): Y up, the car faces -Z, its right side is +X.

Texture sheet (TEX x TEX px):
    left column : right side, left side, top (top view turned so that the front points right)
    right column: front, back, bottom (bottom is only shrunk to fit; it is painted dark)
Side, top, front and back views share one scale (px per model unit), so a livery keeps its
proportions between views. Each view is seen from outside, so text reads correctly on it:
the right side has the front on the right, the left side has it on the left.

The car models with their own UVs (made in Blender, models/cars/painted/wrc/<car>.obj) are painted by
tools/bake_livery.py: it uses this module's sheet layout and projection.
"""
import math
import os

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
TEX = 2048
PAD = 16

# view -> (axis index, sign) of the outward normal it collects
VIEWS = {"right": (0, 1), "left": (0, -1), "top": (1, 1), "bottom": (1, -1), "front": (2, -1), "back": (2, 1)}


def face_normal(a, b, c):
    ux, uy, uz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    vx, vy, vz = c[0] - a[0], c[1] - a[1], c[2] - a[2]
    n = (uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx)
    length = math.sqrt(n[0] ** 2 + n[1] ** 2 + n[2] ** 2) or 1.0
    return (n[0] / length, n[1] / length, n[2] / length)


def view_of(n):
    axis = max(range(3), key=lambda i: abs(n[i]))
    sign = 1 if n[axis] >= 0 else -1
    for name, (a, s) in VIEWS.items():
        if a == axis and s == sign:
            return name


def make_layout(bounds):
    (x0, x1), (y0, y1), (z0, z1) = bounds
    L, H, W = z1 - z0, y1 - y0, x1 - x0
    s = min((TEX - 3 * PAD) / (L + W), (TEX - 4 * PAD) / (2 * H + W))
    lw, rw = L * s, W * s
    hx = PAD + lw + PAD                      # x of the right column
    views = {
        # rect = [x, y, w, h] in px; u/v say which model axis runs along the image x (right) and y (down)
        "right":  {"rect": [PAD, PAD, lw, H * s], "u": ["z", -1], "v": ["y", -1]},
        "left":   {"rect": [PAD, 2 * PAD + H * s, lw, H * s], "u": ["z", 1], "v": ["y", -1]},
        "top":    {"rect": [PAD, 3 * PAD + 2 * H * s, lw, W * s], "u": ["z", -1], "v": ["x", 1]},
        "front":  {"rect": [hx, PAD, rw, H * s], "u": ["x", -1], "v": ["y", -1]},
        "back":   {"rect": [hx, 2 * PAD + H * s, rw, H * s], "u": ["x", 1], "v": ["y", -1]},
    }
    by = 3 * PAD + 2 * H * s
    side = min(rw, TEX - PAD - by)
    views["bottom"] = {"rect": [hx, by, side, side], "u": ["x", 1], "v": ["z", 1]}
    return {"tex": TEX, "scale": s,
            "bounds": {"x": [x0, x1], "y": [y0, y1], "z": [z0, z1]}, "views": views}


def project(layout, view, p):
    """Model point -> texture pixel (x right, y down) in the given view."""
    v = layout["views"][view]
    bx = layout["bounds"]
    rx, ry, rw, rh = v["rect"]
    coord = {"x": p[0], "y": p[1], "z": p[2]}

    def along(spec, length_px):
        axis, sign = spec
        lo, hi = bx[axis]
        t = (coord[axis] - lo) / (hi - lo)           # 0..1 along the axis
        return (t if sign > 0 else 1 - t) * length_px

    return rx + along(v["u"], rw), ry + along(v["v"], rh)
