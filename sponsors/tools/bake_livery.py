#!/usr/bin/env python3
"""Bake a livery onto a car's own UV layout (made in Blender).

The livery is designed on a "view sheet": the car seen from the right, left, top, front and back
(see unwrap.make_layout, the same sheet the guides are drawn on). This module takes a car model
with UVs and materials (models/cars/painted/wrc/<car>.obj) and, for every texel of the texture, finds
the point of the car it belongs to, the view that point faces (by its triangle's normal) and the
pixel of the sheet it falls on. So the design is independent of how the islands lie in the UVs.

Materials (from Blender): body, glass, light_front, wiper, tyre, rim, bottom, sill, bumper,
radiator, mirrors. Each material either samples a sheet (body: the livery, glass: the glass sheet)
or gets a flat colour.

Also writes the guide sheet per car: the views with triangles coloured by material
(sponsors/liveries/guides/<car>.svg), to place the design.
"""
import json
import math
import os
import struct
import subprocess
import zlib

import unwrap

ROOT = unwrap.ROOT
MODELS = os.path.join(ROOT, "models", "cars", "painted", "wrc")
GUIDES = os.path.join(ROOT, "sponsors", "liveries", "guides")
TOOLS = os.path.dirname(os.path.abspath(__file__))

GUIDE_COLOURS = {"body": "#c8c2bc", "glass": "#2b4a8a", "light_front": "#fff3a0", "wiper": "#111111",
                 "tyre": "#202020", "rim": "#8a8a8a", "bottom": "#5a3a2a", "sill": "#2f8f2f",
                 "bumper": "#b02cb0", "radiator": "#c08020", "mirrors": "#30a0a0", "mirror_glass": "#a0c0e0", "black": "#000000"}


# cars whose grooves show the paint of the wrong view (the R5 has none)
FIX_GAPS = {"lancia_abarth_037"}


def read_uv_obj(path):
    """-> verts, uvs, faces [(vertex idx x3, uv idx x3, material)] (fan-triangulated)."""
    verts, uvs, faces, mat = [], [], [], None
    with open(path) as f:
        for line in f:
            p = line.split()
            if not p:
                continue
            if p[0] == "v":
                verts.append(tuple(float(x) for x in p[1:4]))
            elif p[0] == "vt":
                uvs.append(tuple(float(x) for x in p[1:3]))
            elif p[0] == "usemtl":
                mat = p[1]
            elif p[0] == "f":
                c = [x.split("/") for x in p[1:]]
                vi = [int(a[0]) - 1 for a in c]
                ti = [int(a[1]) - 1 for a in c]
                for i in range(1, len(c) - 1):
                    faces.append(((vi[0], vi[i], vi[i + 1]), (ti[0], ti[i], ti[i + 1]), mat))
    return verts, uvs, faces


class Car:
    def __init__(self, car):
        self.name = car
        self.verts, self.uvs, self.faces = read_uv_obj(os.path.join(MODELS, car + ".obj"))
        bounds = [(min(v[i] for v in self.verts), max(v[i] for v in self.verts)) for i in range(3)]
        self.layout = unwrap.make_layout(bounds)
        self.views = [unwrap.view_of(unwrap.face_normal(*[self.verts[i] for i in vi])) for vi, _, _ in self.faces]
        self.fix_mirrors()
        if car in FIX_GAPS:
            self.fix_gaps()
        self.frames, self.special = {}, {}
        self.make_windscreen_frame()

    def make_windscreen_frame(self, px_per_unit=None):
        """The windscreen gets its own projection, onto the plane of the glass, so a banner on it is
        straight seen from the front (the glass is curved and sloped). Frame: image x runs to the
        car's left (as seen from the front), image y runs down the glass."""
        idx = []
        for k, ((vi, _, m), v) in enumerate(zip(self.faces, self.views)):
            if m != "glass" or v not in ("top", "front"):
                continue
            if sum(self.verts[i][2] for i in vi) / 3 < 0:            # front half of the car
                idx.append(k)
        if not idx:
            return
        n = [0.0, 0.0, 0.0]
        for k in idx:
            pts = [self.verts[i] for i in self.faces[k][0]]
            fn = unwrap.face_normal(*pts)
            for j in range(3):
                n[j] += fn[j]
        ln = math.sqrt(sum(a * a for a in n)) or 1
        n = [a / ln for a in n]
        u = [-1.0, 0.0, 0.0]                                          # to the car's left seen from the front
        d = sum(u[j] * n[j] for j in range(3))
        u = [u[j] - d * n[j] for j in range(3)]
        lu = math.sqrt(sum(a * a for a in u))
        u = [a / lu for a in u]
        v = [n[1] * u[2] - n[2] * u[1], n[2] * u[0] - n[0] * u[2], n[0] * u[1] - n[1] * u[0]]
        if v[1] > 0:                                                  # image y down = down the glass
            v = [-a for a in v]
        scale = px_per_unit or self.layout["scale"]
        us, vs = [], []
        for k in idx:
            for i in self.faces[k][0]:
                p = self.verts[i]
                us.append(sum(p[j] * u[j] for j in range(3)))
                vs.append(sum(p[j] * v[j] for j in range(3)))
        pad = 8 / scale
        self.frames["windscreen"] = {"u": u, "v": v, "u0": min(us) - pad, "v0": min(vs) - pad, "scale": scale,
                                     "w": (max(us) - min(us) + 2 * pad) * scale, "h": (max(vs) - min(vs) + 2 * pad) * scale}
        for k in idx:
            self.special[k] = "windscreen"

    def frame_point(self, name, p):
        f = self.frames[name]
        return ((sum(p[j] * f["u"][j] for j in range(3)) - f["u0"]) * f["scale"],
                (sum(p[j] * f["v"][j] for j in range(3)) - f["v0"]) * f["scale"])

    def frame_tris(self, name):
        return [[self.frame_point(name, self.verts[i]) for i in self.faces[k][0]] for k in self.special if self.special[k] == name]

    def fix_gaps(self):
        """The narrow walls of grooves take the paint around them instead of the view they face: the
        groove along the roof is painted from the top, the door gaps and the edges of the window
        pillars from the side."""
        (x0, x1), (y0, y1), (z0, z1) = ((min(v[i] for v in self.verts), max(v[i] for v in self.verts)) for i in range(3))
        half, mid = (x1 - x0) / 2, (x0 + x1) / 2
        # the intakes behind the rear side windows: small separate pieces between the window and the wing
        for k in self.loose_pieces("body", 40):
            vi, ti, _ = self.faces[k]
            c = [sum(self.verts[i][j] for i in vi) / 3 for j in range(3)]
            if (abs(c[0] - mid) / half > 0.5 and c[1] > y0 + (y1 - y0) * 0.66 and 0.7 < (c[2] - z0) / (z1 - z0) < 0.88
                    and self.views[k] in ("top", "bottom")):
                self.faces[k] = (vi, ti, "intake")
        for k, (vi, _, m) in enumerate(self.faces):
            if m not in ("body", "bumper"):
                continue
            c = [sum(self.verts[i][j] for i in vi) / 3 for j in range(3)]
            out = (c[0] - mid) / half                                      # -1 .. 1 across the car
            # ledges under the wing, or the wing's stickers would show on them
            if self.views[k] == "top" and (z1 - z0) * 0.95 < c[2] - z0 and c[1] < y0 + (y1 - y0) * 0.69:
                self.views[k] = "back"
            if m != "body":
                continue
            if self.views[k] in ("right", "left") and abs(out) < 0.2:
                self.views[k] = "top"
            elif (self.views[k] in ("front", "back") and abs(out) > 0.5 and c[1] > y0 + (y1 - y0) * 0.6
                  and 0.25 < (z1 - c[2]) / (z1 - z0) < 0.72):
                self.views[k] = "right" if out > 0 else "left"
            elif (self.views[k] in ("front", "back", "top", "bottom") and abs(out) > 0.8
                  and 0.28 < (z1 - c[2]) / (z1 - z0) < 0.72 and c[1] < y0 + (y1 - y0) * 0.7):
                self.views[k] = "right" if out > 0 else "left"

    def loose_pieces(self, material, most):
        """Faces of a material that belong to pieces (sharing vertices by position) of at most `most` faces."""
        parent = {}

        def find(a):
            while parent.setdefault(a, a) != a:
                a = parent[a]
            return a
        idx = [k for k, f in enumerate(self.faces) if f[2] == material]
        for k in idx:
            a, *rest = [self.verts[i] for i in self.faces[k][0]]
            for b in rest:
                parent[find(b)] = find(a)
        groups = {}
        for k in idx:
            groups.setdefault(find(self.verts[self.faces[k][0][0]]), []).append(k)
        return [k for g in groups.values() if len(g) <= most for k in g]

    def fix_mirrors(self):
        """Wing mirrors: whatever of a mirror faces backwards is its glass ("mirror_glass"), the rest
        its housing ("mirrors"), whichever of the two materials it was given in Blender."""
        boxes = {}
        for vi, _, m in self.faces:
            if m == "mirrors":
                for i in vi:
                    p = self.verts[i]
                    b = boxes.setdefault(p[0] > 0, [[9, -9], [9, -9], [9, -9]])
                    for k in range(3):
                        b[k][0], b[k][1] = min(b[k][0], p[k]), max(b[k][1], p[k])
        eps = 0.004
        fixed = []
        for vi, ti, m in self.faces:
            if m in ("mirrors", "glass"):
                pts = [self.verts[i] for i in vi]
                c = [sum(p[k] for p in pts) / 3 for k in range(3)]
                b = boxes.get(c[0] > 0)
                if b and all(b[k][0] - eps <= c[k] <= b[k][1] + eps for k in range(3)):
                    # the glass is the flat face at the back of the mirror (+z); judged by position, not
                    # by the normal's sign, since a mirror may be modelled inside out
                    back = c[2] > (b[2][0] + b[2][1]) / 2
                    m = "mirror_glass" if back and abs(unwrap.face_normal(*pts)[2]) > 0.85 else "mirrors"
            fixed.append((vi, ti, m))
        self.faces = fixed

    def sheet_tris(self, view=None, material=None):
        """Triangles projected on the sheet: [(pts, material, view)]."""
        out = []
        for (vi, _, m), v in zip(self.faces, self.views):
            if (view is None or v == view) and (material is None or m == material):
                out.append(([unwrap.project(self.layout, v, self.verts[i]) for i in vi], m, v))
        return out

    def pieces(self, view, material):
        """Connected pieces (sharing vertices) of a material's triangles in a view, as lists of
        sheet points, largest first."""
        idx = [k for k, ((vi, _, m), v) in enumerate(zip(self.faces, self.views)) if v == view and m == material]
        parent = {}

        def find(a):
            while parent.setdefault(a, a) != a:
                parent[a] = parent[parent[a]]
                a = parent[a]
            return a
        for k in idx:
            vi = self.faces[k][0]
            for a in vi[1:]:
                parent[find(a)] = find(vi[0])
        groups = {}
        for k in idx:
            vi = self.faces[k][0]
            groups.setdefault(find(vi[0]), []).extend(unwrap.project(self.layout, view, self.verts[i]) for i in vi)
        return sorted(groups.values(), key=lambda pts: -(max(p[0] for p in pts) - min(p[0] for p in pts))
                      * (max(p[1] for p in pts) - min(p[1] for p in pts)))

    def wheels(self):
        """Per wheel (by the side and the end of the car): centre (y, z), radius, |x| range of the tyre
        and of the rim."""
        out = {}
        for mat in ("tyre", "rim"):
            for (vi, _, m) in self.faces:
                if m != mat:
                    continue
                for i in vi:
                    p = self.verts[i]
                    key = (p[0] > 0, p[2] > 0)
                    w = out.setdefault(key, {})
                    b = w.setdefault(mat, [9, -9, 9, -9, 9, -9])      # |x| lo/hi, y lo/hi, z lo/hi
                    for j, val in enumerate((abs(p[0]), p[1], p[2])):
                        b[2 * j] = min(b[2 * j], val)
                        b[2 * j + 1] = max(b[2 * j + 1], val)
        for w in out.values():
            t = w["tyre"]
            w["cy"], w["cz"] = (t[2] + t[3]) / 2, (t[4] + t[5]) / 2
            w["r"] = (t[3] - t[2]) / 2
        return out

    def bbox(self, view, material, where=None):
        """Bounding box on the sheet of a material's triangles in a view; where(pt3d) filters triangles."""
        xs, ys = [], []
        for (vi, _, m), v in zip(self.faces, self.views):
            if v != view or m != material:
                continue
            pts3 = [self.verts[i] for i in vi]
            if where and not where(tuple(sum(p[k] for p in pts3) / 3 for k in range(3))):
                continue
            for p in pts3:
                x, y = unwrap.project(self.layout, v, p)
                xs.append(x)
                ys.append(y)
        return (min(xs), min(ys), max(xs), max(ys)) if xs else None

    def write_guide(self):
        """Views with the triangles coloured by material (painter's order), and a grid in sheet px."""
        tex = self.layout["tex"]
        toward = {"right": (0, 1), "left": (0, -1), "top": (1, 1), "bottom": (1, -1), "front": (2, -1), "back": (2, 1)}
        light = (0.35, 0.8, -0.45)
        out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {tex} {tex}" width="{tex}" height="{tex}">',
               f'<rect width="{tex}" height="{tex}" fill="#203040"/>']
        for view, (axis, sign) in toward.items():
            rx, ry, rw, rh = self.layout["views"][view]["rect"]
            out.append(f'<rect x="{rx}" y="{ry}" width="{rw}" height="{rh}" fill="#ffffff" stroke="#ff00ff" stroke-width="2"/>')
            tris = [(vi, m) for (vi, _, m), v in zip(self.faces, self.views) if v == view]
            tris.sort(key=lambda t: sign * sum(self.verts[i][axis] for i in t[0]))
            for vi, m in tris:
                pts = [self.verts[i] for i in vi]
                n = unwrap.face_normal(*pts)
                shade = 0.55 + 0.45 * max(0.0, n[0] * light[0] + n[1] * light[1] + n[2] * light[2])
                base = GUIDE_COLOURS.get(m, "#ff00ff")
                r, g, b = (int(int(base[i:i + 2], 16) * shade) for i in (1, 3, 5))
                poly = " ".join("%.1f,%.1f" % unwrap.project(self.layout, view, p) for p in pts)
                out.append(f'<polygon points="{poly}" fill="rgb({r},{g},{b})" stroke="rgb({r},{g},{b})" stroke-width="0.5"/>')
        for g in range(0, tex + 1, 32):
            major = g % 128 == 0
            colour, width = ("#ff3b30", 1.2) if major else ("#ff9f97", 0.5)
            out.append(f'<path d="M{g},0 V{tex} M0,{g} H{tex}" stroke="{colour}" stroke-width="{width}" opacity="0.6"/>')
            if major:
                out.append(f'<text x="{g + 2}" y="12" font-size="12" fill="#ff3b30">{g}</text>')
                out.append(f'<text x="2" y="{g - 2}" font-size="12" fill="#ff3b30">{g}</text>')
        out.append("</svg>")
        os.makedirs(GUIDES, exist_ok=True)
        path = os.path.join(GUIDES, self.name + ".svg")
        with open(path, "w") as f:
            f.write("\n".join(out))
        return path


def render_rgba(svg_path, width=None):
    """SVG -> (w, h, RGBA bytes) via resvg (tools/svg2png.js writes raw pixels for .rgba)."""
    raw = svg_path + ".rgba"
    cmd = ["node", os.path.join(TOOLS, "svg2png.js"), svg_path, raw] + ([str(width)] if width else [])
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL)
    with open(raw, "rb") as f:
        data = f.read()
    os.remove(raw)
    w, h = struct.unpack("<II", data[:8])
    return w, h, data[8:]


def hex_rgb(c):
    return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))


def bake(car, sources, size, out_png, pad=3):
    """Bake the texture.

    sources: material -> ("sheet", (w, h, rgba)) to sample a sheet of the views, ("flat", "#rrggbb"),
             or ("func", f) with f(point, normal) -> bytes rgb (wheels: spokes by depth, tyre tread).
    Materials not listed get the "body" source. The sheet is sampled at sheet px = project(point).
    """
    layout = car.layout
    tex = layout["tex"]
    img = bytearray(size * size * 3)
    done = bytearray(size * size)
    default = sources["body"]

    def sampler(src, view):
        if src[0] == "flat":
            rgb = bytes(hex_rgb(src[1]))
            return lambda p: rgb
        if src[0] == "func":
            return src[1]
        w, h, px = src[1]
        k = w / tex
        v = layout["views"][view]
        rx, ry, rw, rh = v["rect"]
        bx = layout["bounds"]
        (ua, us), (va, vs) = v["u"], v["v"]
        ia, ib = "xyz".index(ua), "xyz".index(va)
        ulo, uhi = bx[ua]
        vlo, vhi = bx[va]

        def f(p):
            tu = (p[ia] - ulo) / (uhi - ulo)
            tv = (p[ib] - vlo) / (vhi - vlo)
            x = (rx + (tu if us > 0 else 1 - tu) * rw) * k
            y = (ry + (tv if vs > 0 else 1 - tv) * rh) * k
            xi = min(w - 1, max(0, int(x)))
            yi = min(h - 1, max(0, int(y)))
            o = (yi * w + xi) * 4
            return px[o:o + 3]
        return f

    def frame_sampler(name, src):
        w, h, px = src[1]

        def f(p):
            x, y = car.frame_point(name, p)
            xi = min(w - 1, max(0, int(x)))
            yi = min(h - 1, max(0, int(y)))
            o = (yi * w + xi) * 4
            return px[o:o + 3]
        return f

    cache = {}
    for margin_pass in (False, True):            # exact coverage first, then grow islands by `pad` px
        for k, ((vi, ti, m), view) in enumerate(zip(car.faces, car.views)):
            frame = car.special.get(k)
            key = (frame, m) if frame and frame in sources else (m, view)
            if key not in cache:
                cache[key] = frame_sampler(frame, sources[frame]) if key[0] == frame and frame else sampler(sources.get(m, default), view)
            sample = cache[key]
            P = [car.verts[i] for i in vi]
            if not (frame and frame in sources) and sources.get(m, default)[0] == "func":
                f, n = sample, unwrap.face_normal(*P)
                sample = lambda p, f=f, n=n: f(p, n)
            T = [(car.uvs[i][0] * size, (1 - car.uvs[i][1]) * size) for i in ti]
            (ax, ay), (bx_, by), (cx, cy) = T
            d = (by - cy) * (ax - cx) + (cx - bx_) * (ay - cy)
            if abs(d) < 1e-12:
                continue
            grow = pad if margin_pass else 0
            x0 = max(0, int(min(ax, bx_, cx)) - grow)
            x1 = min(size - 1, int(max(ax, bx_, cx)) + grow)
            y0 = max(0, int(min(ay, by, cy)) - grow)
            y1 = min(size - 1, int(max(ay, by, cy)) + grow)
            # edge lengths to turn a px margin into a barycentric tolerance
            if margin_pass:
                la = math.hypot(bx_ - cx, by - cy) or 1
                lb = math.hypot(cx - ax, cy - ay) or 1
                lc = math.hypot(ax - bx_, ay - by) or 1
                ta, tb, tc = grow * la / abs(d), grow * lb / abs(d), grow * lc / abs(d)
            else:
                ta = tb = tc = 0.0
            for y in range(y0, y1 + 1):
                py = y + 0.5
                row = y * size
                for x in range(x0, x1 + 1):
                    if done[row + x] and (margin_pass or done[row + x] == 2):
                        continue
                    px_ = x + 0.5
                    l1 = ((by - cy) * (px_ - cx) + (cx - bx_) * (py - cy)) / d
                    l2 = ((cy - ay) * (px_ - cx) + (ax - cx) * (py - cy)) / d
                    l3 = 1 - l1 - l2
                    if l1 < -ta or l2 < -tb or l3 < -tc:
                        continue
                    if margin_pass:
                        if done[row + x]:
                            continue
                        l1, l2, l3 = max(0.0, l1), max(0.0, l2), max(0.0, l3)
                        s = l1 + l2 + l3
                        l1, l2, l3 = l1 / s, l2 / s, l3 / s
                    p = (l1 * P[0][0] + l2 * P[1][0] + l3 * P[2][0],
                         l1 * P[0][1] + l2 * P[1][1] + l3 * P[2][1],
                         l1 * P[0][2] + l2 * P[1][2] + l3 * P[2][2])
                    o = (row + x) * 3
                    img[o:o + 3] = sample(p)
                    done[row + x] = 1 if margin_pass else 2
    # whatever is left between islands: body colour of the first body texel (keeps mipmaps clean)
    fill = None
    for i in range(size * size):
        if done[i] == 2:
            fill = bytes(img[i * 3:i * 3 + 3])
            break
    for i in range(size * size):
        if not done[i]:
            img[i * 3:i * 3 + 3] = fill
    write_png(out_png, size, size, img)


def write_png(path, w, h, rgb):
    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    stride = w * 3
    raw = b"".join(b"\0" + bytes(rgb[y * stride:(y + 1) * stride]) for y in range(h))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


if __name__ == "__main__":
    import sys
    for name in sys.argv[1:] or ["renault_5_turbo"]:
        print("guide:", os.path.relpath(Car(name).write_guide(), ROOT))
