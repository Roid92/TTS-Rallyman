"""Shared pieces for the sponsor logos (see make_logos.py for the placeholder rules).

Canvas: 480 x 200. The icon sits in the left part (x 0..180), the words on the right
(x 192..468).
"""
import math

W, H = 480, 200
TEXT_X, TEXT_W = 192, 276

SANS = "font-family=\"'Arial Black','Arial',sans-serif\" font-weight=\"900\""
SERIF = "font-family=\"Georgia,'Times New Roman',serif\" font-weight=\"700\""


def text(x, y, size, length, fill, content, font=SANS, extra=""):
    return (f'<text x="{x}" y="{y}" font-size="{size}" {font} textLength="{length}" '
            f'lengthAdjust="spacingAndGlyphs" fill="{fill}" {extra}>{content}</text>')


def words(*lines, x=TEXT_X, gap=10):
    """Lines of the name stacked and centred vertically on the right.

    Each line: (content, size, fill[, length[, font[, extra]]]); length defaults to the full width.
    """
    sizes = [line[1] for line in lines]
    total = sum(sizes) * 0.78 + gap * (len(lines) - 1)
    y = (H - total) / 2
    out = []
    for line in lines:
        content, size, fill = line[0], line[1], line[2]
        length = line[3] if len(line) > 3 and line[3] else TEXT_W
        font = line[4] if len(line) > 4 and line[4] else SANS
        extra = line[5] if len(line) > 5 else ""
        y += size * 0.78
        out.append(text(x, round(y, 1), size, length, fill, content, font, extra))
        y += gap
    return "\n".join(out)


def _points(pts):
    return " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)


def star(cx, cy, r_out, r_in, n=5, rot=-90):
    pts = []
    for i in range(n * 2):
        r = r_out if i % 2 == 0 else r_in
        a = math.radians(rot + i * 180 / n)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return _points(pts)


def burst(cx, cy, r_out, r_in, n=12, rot=-90):
    return star(cx, cy, r_out, r_in, n, rot)


def cog(cx, cy, r_out, r_in, teeth=10):
    pts = []
    step = 360 / teeth
    for i in range(teeth):
        a = i * step
        for da, r in ((-step * 0.22, r_in), (-step * 0.12, r_out), (step * 0.12, r_out), (step * 0.22, r_in)):
            t = math.radians(a + da)
            pts.append((cx + r * math.cos(t), cy + r * math.sin(t)))
    return _points(pts)


def hexagon(cx, cy, r, rot=30):
    pts = []
    for i in range(6):
        a = math.radians(rot + 60 * i)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return _points(pts)
