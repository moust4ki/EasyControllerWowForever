"""The big wheels' two looks (WheelLooks.lua) and the emotes' pictures, drawn
here from our own shapes as TGA files: nothing taken from the game or from
another addon. Sizes are in UI units, 1 texel each for the 512 ones.

  ck_crown_N.tga     (512)  N sections around the middle's ring (N = 1 to 8):
                     our wheel (design/radial/wheel, made to go with the
                     game's own), its middle wider for what is written there;
                     drawn WHEEL units wide
  ck_crown_on_N.tga  its first section aimed at, cut and centred in a power of
                     2: turned about its own centre by the code
  ck_look_*.tga      the ring, its halo, slots, pills, dots, the pointer, the
                     tabs and their band
  ck_emotes.tga      (512, 4 x 4) the emotes, in WheelTabs.lua's order
  ck_look_card_*.tga each look in small, for the settings
  ck_look_icon.tga   the tabbed wheel on a button

Prints the Lua table of the cut sections (WheelLooks.lua's CUT).

Usage:
    pip install pillow numpy
    python tools/look_textures.py
"""
import math
import re
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
DST = ROOT / "textures"
SRC = ROOT / "design" / "radial" / "wheel"
# Drawn this much bigger, then reduced: smooth edges
SS = 4

# (STONE: the wheel's ring, a little lighter: for thin lines)
GOLD, STONE, MUTED = "FFD24A", "857760", "C9A25A"
DARK, SLOT, GROUND = "14100B", "211810", "4A3210"
# The crown: how wide its 512 texels are drawn, how much wider its middle's
# ring is than in the pictures (texels), how dark what is inside it
WHEEL, WIDER, INSIDE = 548, 24, 0.66
# The band of its tabs: its middle's radius, its half height, a tab's angle
BAND, HALF, STEP = 283, 33, 0.235


def rgba(h, a=1.0):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (round(255 * a),)


def save(img, name):
    img.save(DST / f"{name}.tga", rle=False)
    print(f"{name}.tga {img.size[0]}x{img.size[1]}")


class Art:
    """A canvas in units, drawn SS times bigger: `scale` texels a unit,
    (0, 0) in its middle, y up."""

    def __init__(self, texels, units=None, height=None):
        self.w, self.h = texels, height or texels
        self.k = SS * texels / (units or texels)
        self.img = Image.new("RGBA", (self.w * SS, self.h * SS), (0, 0, 0, 0))

    def px(self, points):
        return [(self.w * SS / 2 + x * self.k, self.h * SS / 2 - y * self.k) for x, y in points]

    def mask(self, points):
        m = Image.new("L", self.img.size, 0)
        ImageDraw.Draw(m).polygon(self.px(points), fill=255)
        return m

    def paint(self, mask, color):
        layer = Image.new("RGBA", self.img.size, color[:3] + (0,))
        layer.putalpha(mask.point(lambda v: v * color[3] // 255))
        self.img = Image.alpha_composite(self.img, layer)

    def glow(self, mask, color, radius):
        self.paint(mask.filter(ImageFilter.GaussianBlur(radius * self.k)), color)

    def done(self):
        # Premultiplied while reduced: no dark fringe around the shapes
        r, g, b, a = self.img.split()
        small = [ImageChops.multiply(c, a).resize((self.w, self.h), Image.LANCZOS) for c in (r, g, b)]
        alpha = a.resize((self.w, self.h), Image.LANCZOS)
        out = Image.new("RGBA", (self.w, self.h))
        src = [list(c.tobytes()) for c in small]
        al = list(alpha.tobytes())
        out.putdata([tuple(min(255, round(c[i] * 255 / v)) for c in src) + (v,) if v else (0, 0, 0, 0)
                     for i, v in enumerate(al)])
        return out


def circle(r, cx=0, cy=0):
    n = max(48, int(r * 4))
    return [(cx + r * math.sin(2 * math.pi * i / n), cy + r * math.cos(2 * math.pi * i / n)) for i in range(n)]


def arc(r, a, b):
    n = max(2, int(abs(b - a) * r))
    return [(r * math.sin(a + (b - a) * i / n), r * math.cos(a + (b - a) * i / n)) for i in range(n + 1)]


def less(m, other):
    return ImageChops.subtract(m, other)


def pow2(n):
    p = 1
    while p < n:
        p *= 2
    return p


def pixels(name):
    """A picture, its colours multiplied by its alpha (for the mixes)."""
    v = np.asarray(Image.open(SRC / name).convert("RGBA")).astype(float) / 255
    v[..., :3] *= v[..., 3:]
    return v


def picture(v):
    a = v[..., 3:]
    rgb = np.where(a > 0, v[..., :3] / np.maximum(a, 1e-6), 0)
    return Image.fromarray((np.clip(np.concatenate([rgb, a], axis=2), 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


def at(v, x, y):
    """The picture at (x, y) from its middle, y up: between its texels."""
    u, w = np.clip(x + 255.5, 0, 510.999), np.clip(255.5 - y, 0, 510.999)
    i, j = u.astype(int), w.astype(int)
    fx, fy = (u - i)[..., None], (w - j)[..., None]
    return ((v[j, i] * (1 - fx) + v[j, i + 1] * fx) * (1 - fy)
            + (v[j + 1, i] * (1 - fx) + v[j + 1, i + 1] * fx) * fy)


def wider(v, n):
    """The wheel of n sections with its middle WIDER: the ring and the edges
    kept as thick as they are, only the sections' insides made shorter."""
    y, x = np.mgrid[0:512, 0:512].astype(float)
    x, y = x - 255.5, 255.5 - y
    r, a = np.hypot(x, y), np.arctan2(x, y)
    # The ring with its edges (52 to 80), moved out; what is inside it; the
    # sections' insides (to 208)
    rs = np.where(r < 52 + WIDER, r * 52 / (52 + WIDER),
                  np.where(r < 80 + WIDER, r - WIDER,
                           np.where(r < 208, 80 + (r - 80 - WIDER) * 128 / (128 - WIDER), r)))
    if n > 1:
        # From the nearest line between two sections: the line as thick as it
        # is along its whole length
        step = 2 * math.pi / n
        line = np.floor(a / step) * step + step / 2
        off = a - line
        away = r * np.sin(off)
        width = np.minimum(13, rs * math.sin(step / 2))
        near = np.arcsin(np.clip(width / np.maximum(r, 1), 0, 1))
        near0 = np.arcsin(np.clip(width / np.maximum(rs, 1), 0, 1))
        inside = near0 + (np.abs(off) - near) * (step / 2 - near0) / np.maximum(step / 2 - near, 1e-6)
        a = line + np.where(np.abs(away) < width, np.arcsin(np.clip(away / np.maximum(rs, 1), -1, 1)), np.sign(off) * inside)
    return at(v, rs * np.sin(a), rs * np.cos(a)), r


def crown():
    lines = []
    for n in range(1, 9):
        v, r = wider(pixels(f"wheel_bg_{n}.png"), n)
        # Inside the ring: darker, for the words
        dark = INSIDE * np.clip(61 + WIDER - r, 0, 1)[..., None]
        ground = np.concatenate([np.full(v.shape[:2] + (3,), 8 / 255) * dark, dark], axis=2)
        save(picture(v + ground * (1 - v[..., 3:])), f"ck_crown_{n}")

        img = picture(wider(pixels(f"wheel_sel_{n}.png"), n)[0])
        x0, y0, x1, y1 = img.getchannel("A").point(lambda v: 255 if v > 2 else 0).getbbox()
        w, h = pow2(x1 - x0), pow2(y1 - y0)
        left, top = (x0 + x1 - w) // 2, (y0 + y1 - h) // 2
        cut = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        cut.paste(img.crop((max(0, left), max(0, top), min(512, left + w), min(512, top + h))),
                  (max(0, -left), max(0, -top)))
        save(cut, f"ck_crown_on_{n}")
        lines.append(f"    [{n}] = {{ {w}, {h}, {left + w / 2 - 256:g}, {256 - top - h / 2:g} }},")
    print("local CUT = {\n" + "\n".join(lines) + "\n}")


def rim(name, texels, units, r, edge, color, fill=None, glow=None):
    """A round edge, with what it holds and a glow around it or not."""
    art = Art(texels, units)
    whole, inside = art.mask(circle(r)), art.mask(circle(r - edge))
    if glow:
        art.glow(whole, rgba(color, glow[0]), glow[1])
        art.img.putalpha(less(art.img.getchannel("A"), whole))
    art.paint(less(whole, inside), rgba(color))
    if fill:
        art.paint(inside, fill)
    save(art.done(), name)


def halo():
    """Dark behind the ring, gone at its edge (the mockup's gradient)."""
    n = 256
    stops = [(0, 0.82), (0.48, 0.66), (0.70, 0.0), (1, 0.0)]
    img = Image.new("RGBA", (n, n))
    data = []
    for y in range(n):
        for x in range(n):
            d = math.hypot(x - n / 2 + 0.5, y - n / 2 + 0.5) / (n / 2) * 0.70
            for (d0, a0), (d1, a1) in zip(stops, stops[1:]):
                if d0 <= d <= d1:
                    data.append((14, 10, 6, round(255 * (a0 + (a1 - a0) * (d - d0) / (d1 - d0)))))
                    break
            else:
                data.append((14, 10, 6, 0))
    img.putdata(data)
    save(img, "ck_look_halo")


def ring():
    art = Art(512)
    art.paint(less(art.mask(circle(175)), art.mask(circle(173))), rgba(STONE))
    save(art.done(), "ck_look_ring")


def pointer():
    art = Art(64, 32)
    art.paint(art.mask([(0, 7.6), (12, -7.6), (-12, -7.6)]), (255, 255, 255, 255))
    save(art.done(), "ck_look_pointer")


def pill(name, edge, fill):
    """39 units high, its round ends cut at the first and last quarter."""
    art = Art(128, 78, 64)
    h = 39 / 2

    def shape(inset):
        r = h - inset
        right = [(h + r * math.sin(a), r * math.cos(a)) for a in [math.pi * i / 64 for i in range(65)]]
        return right + [(-x, y) for x, y in reversed(right)]
    whole, inside = art.mask(shape(0)), art.mask(shape(1.7))
    art.paint(less(whole, inside), rgba(edge))
    art.paint(inside, fill)
    save(art.done(), name)


def edge():
    """The wheel's outer edge, from outside in: its colours by the distance
    (texels of the picture), read where nothing else is (a section's middle)."""
    v = pixels("wheel_bg_8.png")
    far = np.arange(0, 12, 0.125)
    return far, at(v, np.zeros_like(far), 229.5 - far)


def edged(e):
    """Dark inside, the wheel's edge around it; e: how far inside (units)."""
    far, v = edge()
    k = WHEEL / 512
    inside = np.array([*(int(DARK[i:i + 2], 16) / 255 for i in (0, 2, 4)), 1]) * 0.94
    out = np.stack([np.interp(e / k, far, v[:, c]) for c in range(4)], axis=-1)
    # (9 texels of edge, then the inside)
    mix = np.clip((e / k - 8.5) / 1.5, 0, 1)[..., None]
    return (out * (1 - mix) + inside * mix) * np.clip(e + 0.5, 0, 1)[..., None]


def reduced(v, k):
    h, w = v.shape[0] // k, v.shape[1] // k
    return picture(v.reshape(h, k, w, k, 4).mean(axis=(1, 3)))


def band():
    """The crown's tabs' band: one tab's share of it (its sides a little over
    its neighbours': no line between them), and its round end (the half at
    its right, turned by the code)."""
    n = 128 * SS
    side = 2 * (HALF + 6)
    y, x = np.mgrid[0:n, 0:n].astype(float)
    x, y = ((x + 0.5) / n - 0.5) * side, (0.5 - (y + 0.5) / n) * side
    r, a = np.hypot(x, y + BAND), np.arctan2(x, y + BAND)
    v = edged(HALF - np.abs(r - BAND))
    v[np.abs(a) > STEP / 2 + 0.0008] = 0
    save(reduced(v, SS), "ck_look_band")
    v = edged(HALF - np.hypot(x, y))
    v[x < -0.2] = 0
    save(reduced(v, SS), "ck_look_cap")
    print(f"band and cap: {side} units")


# ---------------------------------------------------------------------------
# Small pictures: SVG paths on a 48 x 48 board
# ---------------------------------------------------------------------------
NUM = re.compile(r"[a-zA-Z]|-?\d*\.?\d+")


def svg_arc(x1, y1, r, large, sweep, x2, y2):
    if (x1, y1) == (x2, y2):
        return []
    dx, dy = (x1 - x2) / 2, (y1 - y2) / 2
    d2 = dx * dx + dy * dy
    r = max(r, math.sqrt(d2))
    k = math.sqrt(max(0, (r * r - d2) / d2)) * (-1 if large == sweep else 1)
    cx, cy = k * dy + (x1 + x2) / 2, -k * dx + (y1 + y2) / 2
    a, b = math.atan2(y1 - cy, x1 - cx), math.atan2(y2 - cy, x2 - cx)
    if sweep and b < a:
        b += 2 * math.pi
    if not sweep and b > a:
        b -= 2 * math.pi
    return [(cx + r * math.cos(a + (b - a) * i / 48), cy + r * math.sin(a + (b - a) * i / 48)) for i in range(1, 49)]


def flatten(path):
    """The path's lines: [(points, closed)]."""
    toks = NUM.findall(path)
    out, cur, at, cmd, x, y = [], [], 0, None, 0.0, 0.0
    bend = None  # the last curve's second handle: an "s" goes on from it

    def take(n):
        nonlocal at
        v = [float(t) for t in toks[at:at + n]]
        at += n
        return v
    while at < len(toks):
        if toks[at].isalpha():
            cmd = toks[at]
            at += 1
        rel, c = cmd.islower(), cmd.upper()
        ox, oy = (x, y) if rel else (0, 0)
        if c not in "CS":
            bend = None
        if c == "Z":
            out.append((cur, True))
            x, y = cur[0]
            cur = []
            continue
        if c == "M":
            if cur:
                out.append((cur, False))
            a = take(2)
            x, y = ox + a[0], oy + a[1]
            cur = [(x, y)]
            cmd = "l" if rel else "L"
            continue
        if not cur:
            cur = [(x, y)]
        if c == "L":
            a = take(2)
            x, y = ox + a[0], oy + a[1]
            cur.append((x, y))
        elif c == "H":
            x = ox + take(1)[0]
            cur.append((x, y))
        elif c == "V":
            y = oy + take(1)[0]
            cur.append((x, y))
        elif c in "CS":
            a = take(6 if c == "C" else 4)
            p = [(x, y)] + [(ox + a[i], oy + a[i + 1]) for i in range(0, len(a), 2)]
            if c == "S":
                p.insert(1, (2 * x - bend[0], 2 * y - bend[1]) if bend else (x, y))
            bend = p[2]
            for i in range(1, 25):
                t = i / 24
                q = (1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3
                cur.append((sum(k * v[0] for k, v in zip(q, p)), sum(k * v[1] for k, v in zip(q, p))))
            x, y = p[3]
        elif c == "A":
            a = take(7)
            nx, ny = ox + a[5], oy + a[6]
            cur += svg_arc(x, y, a[0], int(a[3]), int(a[4]), nx, ny)
            x, y = nx, ny
        else:
            raise ValueError(cmd)
    if cur:
        out.append((cur, False))
    return out


def board(points):
    return [(x - 24, 24 - y) for x, y in points]


def fill(art, path, color):
    """Its holes kept (even-odd)."""
    m = Image.new("L", art.img.size, 0)
    for points, _ in flatten(path):
        if len(points) > 2:
            m = ImageChops.difference(m, art.mask(board(points)))
    art.paint(m, color)


def stroke(art, path, color, width=3):
    m = Image.new("L", art.img.size, 0)
    d = ImageDraw.Draw(m)
    r = width * art.k / 2
    for points, closed in flatten(path):
        px = art.px(board(points + (points[:1] if closed else [])))
        d.line(px, fill=255, width=round(2 * r), joint="curve")
        for x, y in px:
            d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    art.paint(m, color)


# The tabs: potions and bandages, food and drink, what can be used, emotes
GLYPHS = [
    "M19 8h10v11h11v10H29v11H19V29H8V19h11z",
    "M20 7h8v9l9 14a8 8 0 0 1-7 12H18a8 8 0 0 1-7-12l9-14z",
    "M17 9h14v5l6 8v14a5 5 0 0 1-5 5H16a5 5 0 0 1-5-5V22l6-8z",
    "M24 41a17 17 0 1 0 0-34 17 17 0 0 0 0 34zM17 18h4v5h-4zM27 18h4v5h-4zM15 28h18c-1 5-5 7-9 7s-8-2-9-7z",
]

SKIN, FACE, INK = "FFD9A0", "F2C050", "5A3A14"
HEAD = "M24 41a17 17 0 1 0 0-34 17 17 0 0 0 0 34z"
# { "f": filled, "s": stroked }: (how, path, colour[, width])
EMOTES = [
    # WAVE: an open hand
    [("s", "M15 27V15M21 24V10M27 24V10M33 26V15M15 26l-5-5M15 26c0 9 3 14 9 14s9-5 9-14", SKIN)],
    # THANK: a heart
    [("f", "M24 39S9 30 9 19a7.5 7.5 0 0 1 15-3 7.5 7.5 0 0 1 15 3c0 11-15 20-15 20z", "D8564A"),
     ("f", "M14 18a4 4 0 0 1 5-4c-2 2-3 4-2 8c-2-1-3-2-3-4z", "F5B0A0")],
    # CHEER: both arms up
    [("f", "M24 17a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9z", SKIN),
     ("s", "M24 21v12M24 24L12 12M24 24l12-12M24 33l-7 9M24 33l7 9", SKIN)],
    # DANCE
    [("f", "M29 15a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9z", SKIN),
     ("s", "M27 19l-4 13M27 21l11-5M26 22l-13-2M23 32l9 9M23 32l-11 7", SKIN)],
    # LAUGH
    [("f", HEAD, FACE), ("f", "M14 26h20c0 7-4 10-10 10s-10-3-10-10z", "6E2E1A"),
     ("s", "M14 20l5-3 2 4M34 20l-5-3-2 4", INK)],
    # CRY
    [("f", HEAD, FACE), ("s", "M16 19h4M28 19h4M18 33c3-4 8-4 10-2", INK),
     ("f", "M33 22c3 4 4 6 4 8a4 4 0 0 1-8 0c0-2 1-4 4-8z", "4C9BD0")],
    # BOW
    [("f", "M12 25a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9z", SKIN),
     ("s", "M17 20c7-4 14-3 15 4v18M19 22l-3 10", SKIN)],
    # ROLL: a die
    [("f", "M10 10h28v28H10z", "E9DDC0"),
     ("f", "M15 15h5v5h-5zM28 15h5v5h-5zM21.5 21.5h5v5h-5zM15 28h5v5h-5zM28 28h5v5h-5z", "A03A28")],
    # APPLAUD: two hands, what they make
    [("s", "M12 36l10-17M17 40l11-19M23 42l10-17M12 36c-1 5 6 8 11 6", SKIN, 4),
     ("s", "M24 6v6M34 9l-3 5M14 9l3 5", "FFD24A")],
    # SALUTE: the hand at the brow
    [("f", "M22 22a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13z", SKIN),
     ("s", "M27 12l13 5-10 9M10 41c0-9 5-14 12-14 4 0 8 2 10 6", SKIN)],
    # KISS: lips
    [("f", "M6 24c6-9 12-11 18-6 6-5 12-3 18 6-6 9-12 12-18 12S12 33 6 24z", "D8564A"),
     ("s", "M9 24c6-1 10 2 15 0 5 2 9-1 15 0", "7C1F1A", 2.5)],
    # ANGRY
    [("f", HEAD, "E0603C"), ("s", "M14 17l7 4M34 17l-7 4M17 33c3-5 11-5 14 0", "4A140E"),
     ("f", "M18 22a2 2 0 1 0 0 4 2 2 0 0 0 0-4zM30 22a2 2 0 1 0 0 4 2 2 0 0 0 0-4z", "4A140E")],
    # SIT
    [("f", "M19 15a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9z", SKIN),
     ("s", "M19 19v12h12v10M19 23l9 3", SKIN), ("s", "M12 22v12h14M12 34v8M26 34v8", "A8814A")],
    # SLEEP
    [("s", "M9 12h11L9 26h11M24 8h8l-8 10h8M27 27h12L27 41h12", "9FD8E2")],
    # POINT: a finger
    [("s", "M8 22h25M33 22h7", SKIN, 5), ("f", "M8 19h16v17H12a4 4 0 0 1-4-4z", SKIN),
     ("s", "M13 27h12M13 32h11", "C98F4B", 1.8)],
    # CHICKEN
    [("f", "M12 22c0-8 5-13 11-13 5 0 7 3 8 8 6 2 9 7 8 13-1 7-7 11-14 11-8 0-13-8-13-19z", "F4EEDC"),
     ("f", "M17 9c0-4 3-5 5-2 2-3 6-2 5 2zM14 24c0 4-1 6-3 6s-2-4 0-7z", "D8452F"),
     ("f", "M12 17l-8 3 8 4z", "F2A93C"), ("f", "M18 15a2 2 0 1 0 0 4 2 2 0 0 0 0-4z", "2A1C08")],
]


def glyphs():
    sheet = Image.new("RGBA", (256, 64), (0, 0, 0, 0))
    for i, path in enumerate(GLYPHS):
        art = Art(64, 48)
        fill(art, path, (255, 255, 255, 255))
        sheet.paste(art.done(), (i * 64, 0))
    save(sheet, "ck_look_glyphs")


def emotes():
    sheet = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    for i, parts in enumerate(EMOTES):
        art = Art(128, 64)
        art.paint(art.mask([(-32, -32), (32, -32), (32, 32), (-32, 32)]), rgba(SLOT))
        for part in parts:
            if part[0] == "f":
                fill(art, part[1], rgba(part[2]))
            else:
                stroke(art, part[1], rgba(part[2]), part[3] if len(part) > 3 else 3)
        sheet.paste(art.done(), (i % 4 * 128, i // 4 * 128))
    save(sheet, "ck_emotes")


# ---------------------------------------------------------------------------
# The looks in small (the settings), the tabbed wheel's icon
# ---------------------------------------------------------------------------
TABS = 5


def emote_icon(i, size):
    """An emote in its round slot."""
    sheet = Image.open(DST / "ck_emotes.tga").convert("RGBA")
    img = sheet.crop((i % 4 * 128, i // 4 * 128, i % 4 * 128 + 128, i // 4 * 128 + 128)).resize((size, size), Image.LANCZOS)
    m = Image.new("L", (size * SS, size * SS), 0)
    ImageDraw.Draw(m).ellipse((0, 0, size * SS - 1, size * SS - 1), fill=255)
    img.putalpha(ImageChops.multiply(img.getchannel("A"), m.resize((size, size), Image.LANCZOS)))
    return img


def card(look):
    """The whole wheel, its third slot aimed at: 690 units in 256 texels,
    drawn twice as big."""
    units, low = 690, 40
    k = 512 / units
    art = Art(512, units)
    icons = []

    def disc(x, y, r, edge, color, inside):
        art.paint(art.mask(circle(r, x, y)), rgba(color))
        art.paint(art.mask(circle(r - edge, x, y)), rgba(inside))
    if look == "crown":
        # The wheel's own textures, smaller
        base = Image.new("RGBA", (512, 512), (0, 0, 0, 0))

        def put(name, x, y, size, turn=0):
            img = Image.open(DST / f"{name}.tga").convert("RGBA")
            img = img.resize((round(size * k), round(size * k * img.height / img.width)), Image.LANCZOS)
            img = img.rotate(math.degrees(turn), Image.BICUBIC, expand=True)
            base.alpha_composite(img, (round(256 + x * k - img.width / 2), round(256 - (y - low) * k - img.height / 2)))
        half, side = (TABS - 1) / 2 * STEP, 2 * (HALF + 6)
        ends = [(way * (half + 0.62 * STEP), way) for way in (-1, 1)]
        for a in [(i - (TABS - 1) / 2) * STEP for i in range(TABS)] + [e[0] for e in ends]:
            put("ck_look_band", BAND * math.sin(a), BAND * math.cos(a), side, -a)
        for a, way in ends:
            a += way * 0.5 * STEP
            put("ck_look_cap", BAND * math.sin(a), BAND * math.cos(a), side, -a + (math.pi if way < 0 else 0))
        put("ck_crown_8", 0, 0, WHEEL)
        on = Image.open(DST / "ck_crown_on_8.tga")
        put("ck_crown_on_8", 143 * WHEEL / 512, 0, on.width * WHEEL / 512, -math.pi / 2)
        for i in range(TABS):
            a = (i - (TABS - 1) / 2) * STEP
            on = i == 1
            disc(BAND * math.sin(a), BAND * math.cos(a) - low, 25 if on else 19, 5 if on else 3, GOLD if on else STONE, GROUND if on else DARK)
        for i in range(8):
            a = i * math.pi / 4
            icons.append((167 * math.sin(a), 167 * math.cos(a) - low, 62, i))
        base.alpha_composite(art.done())
        img = base
    else:
        art.paint(art.mask(circle(250, 0, -low)), rgba("0E0A06", 0.6))
        for i in range(TABS):
            on = i == 1
            disc((i - 2) * 52, 281 - low + 12, 26 if on else 19, 5 if on else 3, GOLD if on else STONE, GROUND if on else DARK)
        line = less(art.mask(circle(176, 0, -low)), art.mask(circle(172, 0, -low)))
        art.paint(line, rgba(STONE))
        for i in range(8):
            a, on = i * math.pi / 4, i == 2
            x, y = 174 * math.sin(a), 174 * math.cos(a) - low
            disc(x, y, 46 if on else 35, 7 if on else 4, GOLD if on else STONE, SLOT)
            icons.append((x, y, 74 if on else 60, i))
        tip = [(124, 0), (104, 16), (104, -16)]
        art.paint(art.mask([(x, y - low) for x, y in tip]), rgba(GOLD))
        img = art.done()
    for x, y, size, i in icons:
        s = round(size * k)
        img.alpha_composite(emote_icon(i, s), (round(256 + x * k - s / 2), round(256 - y * k - s / 2)))
    save(img.resize((256, 256), Image.LANCZOS), f"ck_look_card_{look}")


def icon():
    """A wheel under its tabs, on a dark ground (its edges cropped by the
    game's buttons)."""
    art = Art(64, 64)
    art.paint(art.mask([(-32, -32), (32, -32), (32, 32), (-32, 32)]), rgba(SLOT))
    for i in range(6):
        a, h = i * math.pi / 3, math.pi / 6
        g = 1.1
        part = arc(19, a - h + g / 19, a + h - g / 19) + arc(8, a + h - g / 8, a - h + g / 8)
        art.paint(art.mask([(x, y - 5) for x, y in part]), rgba(GOLD if i == 1 else MUTED))
    for i in range(3):
        x, y = (i - 1) * 11, 20 - abs(i - 1) * 2.5
        art.paint(art.mask(circle(3.6 if i == 1 else 2.8, x, y)), rgba(GOLD if i == 1 else MUTED))
    save(art.done(), "ck_look_icon")


def main():
    crown()
    ring()
    halo()
    rim("ck_look_rim", 128, 68, 34, 2.4, STONE)
    rim("ck_look_rim_on", 128, 102, 34, 3.4, GOLD, None, (0.6, 5))
    pointer()
    pill("ck_look_pill", STONE, rgba(DARK, 0.92))
    pill("ck_look_pill_on", GOLD, rgba(GOLD))
    rim("ck_look_dot", 32, 12, 6, 1.7, STONE, rgba(SLOT))
    rim("ck_look_dot_on", 32, 12, 6, 1.7, GOLD, rgba(GOLD))
    rim("ck_look_tab", 64, 34, 17, 1.7, STONE, rgba(DARK))
    rim("ck_look_tab_on", 128, 34 * 1.6, 17, 1.5, GOLD, rgba(GROUND), (0.5, 3.2))
    band()
    glyphs()
    emotes()
    for look in ("crown", "ring"):
        card(look)
    icon()


if __name__ == "__main__":
    main()
