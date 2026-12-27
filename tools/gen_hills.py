#!/usr/bin/env python3
"""Draws the hills and writes their shapes. Same seeds, same result every time.

    python tools/gen_hills.py              every hill
    python tools/gen_hills.py table_rock   only this one (hills_data.gd is written only when all are made)

Pictures go to art/hills/, shapes to scripts/hills_data.gd. Both come from the same height field, so what looks
like rock is what stops you. One picture pixel = one art pixel = 2 world units. To add a hill, add an entry to HILLS.

Up to three pictures a hill, drawn after the ground and before the low plants, in this order:
  <name>.png        rock, earth, grass blades and the shadow at the foot. Ordinary see-through drawing.
  <name>_dark.png   soft hills only: the shaded side. Ordinary see-through drawing.
  <name>_light.png  how much lighter the ground gets. Drawn with BLEND_MODE_ADD and the ground's own colour at the
                    hill's middle times LIGHT_GAIN as modulate, so no picture knows the colour of any ground.
"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "hills")
MAP_SCALE = 3.984802      # tune.gd: world units per plan unit
U = 2.0                   # world units per art pixel
LIGHT_GAIN = 0.5          # the light pictures hold amount / LIGHT_GAIN
DARK = (0, 15, 34)        # what a shaded place keeps: a little blue
B4 = (np.array([0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]).reshape(4, 4) + .5) / 16

RED = [(66, 40, 44), (96, 52, 44), (128, 68, 48), (158, 88, 56), (184, 112, 68), (206, 142, 90), (224, 174, 116)]
GREY = [(41, 40, 36), (70, 69, 62), (92, 90, 80), (112, 110, 98), (134, 131, 117), (156, 152, 134), (180, 175, 154)]
EARTH = [(122, 88, 60), (150, 110, 70), (176, 134, 84), (198, 160, 102), (214, 184, 122)]
GRIT = [(88, 80, 66), (112, 102, 84), (134, 124, 102), (154, 144, 120), (174, 164, 138)]

# at: middle in plan units. size: the whole picture's rock in art pixels (wide, high).
# layers: (how high, how far it stands out at the front, at the sides, tint). slopes: see _slope().
HILLS = {
    "table_rock": dict(kind="rock", at=(10750, 12020), size=(1733, 857), seed=41, square=.56, wobble=.075, ramp=RED, earth=EARTH,
        layers=[(20, 0, 0, (1.03, .95, .93)), (13, 5, 9, (1.07, 1.04, .88)), (19, 6, 12, (.98, .90, .92)), (11, 6, 11, (1.05, 1.03, .90)), (15, 8, 13, (.90, .89, .95))],
        blades=[(188, 170, 92), (206, 188, 108), (150, 136, 74)], moss=0.0, round=3.0, rough=1.2, blocks=(18, 84), stones=1.0,
        slopes=[dict(at=(-.36, 1), way=(-.10, 1), length=38, half=28), dict(at=(1, -.02), way=(1, .13), length=93, half=36)]),
    "rocky_hill": dict(kind="rock", at=(5750, 11850), size=(697, 478), seed=12, square=.72, wobble=.09, ramp=GREY, earth=GRIT,
        layers=[(17, 0, 0, (1.0, 1.0, 1.0)), (22, 5, 13, (.96, .97, 1.01)), (19, 7, 15, (1.02, 1.0, .95))],
        blades=[(100, 118, 70), (122, 138, 84), (78, 94, 58)], moss=.40, round=8.0, rough=1.8, blocks=(15, 84), stones=1.0,
        slopes=[dict(at=(.30, 1), way=(.16, 1), length=42, half=27), dict(at=(-1, -.12), way=(-1, .04), length=82, half=35)]),
    "soft_hill": dict(kind="soft", at=(7200, 11250), size=(837, 558), seed=5),
    "small_bank": dict(kind="bank", at=(9950, 12350), size=(498, 12), seed=8, blades=[(188, 170, 92), (206, 188, 108), (150, 136, 74)]),
}


# ------------------------------------------------------------------------------------------------ small helpers
def noise(w, h, cell, seed):
    gw, gh = w // cell + 3, h // cell + 3
    g = (np.random.RandomState(seed).rand(gh, gw) * 255).astype(np.uint8)
    return np.asarray(Image.fromarray(g).resize((gw * cell, gh * cell), Image.BICUBIC), float)[:h, :w] / 255


def dither(w, h):
    return np.tile(B4, (h // 4 + 1, w // 4 + 1))[:h, :w]


def move(m, dx, dy):
    h, w = m.shape
    o = np.zeros_like(m)
    o[max(dy, 0):h + min(dy, 0), max(dx, 0):w + min(dx, 0)] = m[max(-dy, 0):h + min(-dy, 0), max(-dx, 0):w + min(-dx, 0)]
    return o


def grow(m, n):
    for _ in range(n):
        m = m | move(m, 1, 0) | move(m, -1, 0) | move(m, 0, 1) | move(m, 0, -1)
    return m


def blur(a, n, times=2):
    for _ in range(times):
        for axis in (0, 1):
            p = np.concatenate([np.zeros_like(np.take(a, [0], axis)), np.cumsum(a, axis)], axis)
            size = a.shape[axis]
            hi = np.minimum(np.arange(size) + n + 1, size)
            lo = np.maximum(np.arange(size) - n, 0)
            a = (np.take(p, hi, axis) - np.take(p, lo, axis)) / (2 * n + 1)
    return a


def smooth(x):
    x = np.clip(x, 0, 1)
    return x * x * (3 - 2 * x)


def wave(n, step, seed):
    """Smooth random numbers -1..1 round a closed line of n points, one new value every `step` points."""
    k = max(3, int(round(n / step)))
    v = np.random.RandomState(seed).uniform(-1, 1, k)
    x = np.arange(n) * k / n
    i = x.astype(int)
    t = smooth(x - i)
    return v[i % k] * (1 - t) + v[(i + 1) % k] * t


def nearest(pts, w, h):
    """For every pixel the number of the nearest outline point (one a pixel along the line), and how far it is."""
    q, _ = flood(pts / 4, w // 4 + 1, h // 4 + 1)
    idx = np.repeat(np.repeat(q, 4, 0), 4, 1)[:h, :w]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    px, py = pts[:, 0].astype(np.float32), pts[:, 1].astype(np.float32)
    best = (xx - px[idx]) ** 2 + (yy - py[idx]) ** 2
    for step in (8, 5, 3, 2, 1, 1, 1):
        for sg in (-step, step):
            o = (idx + sg) % len(pts)
            d = (xx - px[o]) ** 2 + (yy - py[o]) ** 2
            b = d < best
            best[b], idx[b] = d[b], o[b]
    return idx, np.sqrt(best)


def plates(w, h, cell, seed):
    """Flat stones side by side: number of the stone, and how near the gap to the next one is (0 = in it)."""
    r = np.random.RandomState(seed)
    gw, gh = int(w / cell) + 3, int(h / (cell * .62)) + 3
    jx, jy = r.rand(gh, gw), r.rand(gh, gw)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    cx, cy = (xx / cell).astype(int) + 1, (yy / (cell * .62)).astype(int) + 1
    d1, d2, who = np.full((h, w), 1e9, np.float32), np.full((h, w), 1e9, np.float32), np.zeros((h, w), np.int32)
    for oy in (-1, 0, 1):
        for ox in (-1, 0, 1):
            i, j = np.clip(cy + oy, 0, gh - 1), np.clip(cx + ox, 0, gw - 1)
            d = np.hypot(xx - (j - 1 + jx[i, j]) * cell, (yy - (i - 1 + jy[i, j]) * cell * .62) * 1.45)
            b = d < d1
            d2 = np.where(b, d1, np.minimum(d2, d))
            who = np.where(b, i * gw + j, who)
            d1 = np.where(b, d, d1)
    return who, d2 - d1


def flood(pts, w, h):
    idx = np.full((h, w), -1, np.int32)
    ix = np.clip(np.round(pts[:, 0]).astype(int), 0, w - 1)
    iy = np.clip(np.round(pts[:, 1]).astype(int), 0, h - 1)
    idx[iy, ix] = np.arange(len(pts))
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    px, py = pts[:, 0].astype(np.float32), pts[:, 1].astype(np.float32)
    best = np.full((h, w), 1e18, np.float32)
    has = idx >= 0
    best[has] = (xx[has] - px[idx[has]]) ** 2 + (yy[has] - py[idx[has]]) ** 2
    step = 1 << (max(w, h) - 1).bit_length() - 1
    while step:
        for dy in (-step, 0, step):
            for dx in (-step, 0, step):
                if not (dx or dy) or abs(dx) >= w or abs(dy) >= h:
                    continue
                o = np.full_like(idx, -1)
                o[max(dy, 0):h + min(dy, 0), max(dx, 0):w + min(dx, 0)] = idx[max(-dy, 0):h + min(-dy, 0), max(-dx, 0):w + min(-dx, 0)]
                d = np.where(o >= 0, (xx - px[o]) ** 2 + (yy - py[o]) ** 2, 1e18)
                b = d < best
                best[b] = d[b]
                idx[b] = o[b]
        step >>= 1
    return idx, np.sqrt(best)


class Blocks:
    """The rock's outline cut into uneven blocks: how far each stands out, how high it is, how light."""

    def __init__(self, length, lo, hi, seed):
        r = random.Random(seed)
        at = [0]
        while at[-1] < length - lo:
            at.append(at[-1] + r.randint(lo, hi))
        self.start = np.array(at, float)
        n = len(at)
        self.out = np.array([r.uniform(-3, 3) for _ in range(n)])
        self.high = np.array([r.choice((-2, -1, 0, 0, 1, 2)) for _ in range(n)], float)
        self.tone = np.array([r.choice((-.9, -.4, 0, 0, .3, .7)) for _ in range(n)])
        self.crack = np.array([r.random() < .8 for _ in range(n)])
        self.peak = np.array([r.uniform(.18, .82) for _ in range(n)])
        self.line = np.array([r.uniform(.25, .75) if r.random() < .75 else -1 for _ in range(n)])

    def of(self, u):
        i = np.searchsorted(self.start, u, side="right") - 1
        return np.clip(i, 0, len(self.start) - 1)


def paste(rgba, m, colour, alpha=255):
    rgba[m, :3] = colour
    rgba[m, 3] = alpha


def tuft(rgba, x, y, colour, r, big=1.0, ok=None):
    """A few blades of grass standing at x, y."""
    h, w = rgba.shape[:2]
    for dx, hh in r.choice((((-3, 3), (-1, 5), (1, 4), (3, 2)), ((-2, 3), (0, 4), (2, 3)), ((-3, 2), (-1, 3), (0, 5), (2, 4), (4, 2)))):
        hh = max(2, int(hh * big))
        for j in range(hh):
            px, py = x + dx + (j > 2) * (1 if dx > 0 else -1), y - j
            if 0 <= px < w and 0 <= py < h:
                rgba[py, px, :3] = np.clip(np.array(colour) * (1.12 if j >= hh - 2 else .84), 0, 255)
                rgba[py, px, 3] = 255


# ------------------------------------------------------------------------------------------------ rock
def rock(name, e):
    r = random.Random(e["seed"])
    s = e["seed"] * 100
    full = sum(l[0] for l in e["layers"])                     # height of the flat top, in art pixels
    front = sum(l[1] for l in e["layers"])
    side = sum(l[2] for l in e["layers"])
    rim_high = 5
    pad = 64
    w = e["size"][0] + pad * 2
    hw = e["size"][0] / 2 - side - 4
    depth = e["size"][1] - full - rim_high - front
    hh = depth / 2 - 3
    h = e["size"][1] + pad * 2
    mx = w / 2
    my = pad + rim_high + full + depth / 2                     # the middle of the top, as if it lay on the ground
    # --- the top's outline
    n = int(math.pi * (hw + hh)) * 2
    ang = np.linspace(0, 2 * math.pi, n, endpoint=False)
    c, sn = np.cos(ang), np.sin(ang)
    ex, ey = np.sign(c) * np.abs(c) ** e["square"], np.sign(sn) * np.abs(sn) ** e["square"]
    bulge = 1 + e["wobble"] * wave(n, n / 9, s + 1) + e["wobble"] * .45 * wave(n, n / 23, s + 2)
    pts = np.stack([mx + ex * hw * bulge, my + ey * hh * (bulge * .6 + .4 + e["wobble"] * .8 * wave(n, n / 7, s + 3))], 1)
    pts[:, 0] = np.clip(pts[:, 0], pad + side - 4, w - pad - side + 4)
    # even steps along the line, so blocks have the size they are given
    seg = np.r_[0, np.cumsum(np.hypot(*(np.roll(pts, -1, 0) - pts).T))]
    length = seg[-1]
    n = int(length)
    k = np.linspace(0, length, n, endpoint=False)
    pts = np.stack([np.interp(k, seg, np.r_[pts[:, i], pts[0, i]]) for i in (0, 1)], 1)
    # buttresses and bays, a few steps wide
    tan = np.roll(pts, -14, 0) - np.roll(pts, 14, 0)
    nrm = np.stack([tan[:, 1], -tan[:, 0]], 1) / np.maximum(np.hypot(*tan.T), 1e-6)[:, None]
    pts = pts + nrm * (10 * wave(n, 110, s + 4) + 5 * wave(n, 44, s + 5))[:, None]
    tan = np.roll(pts, -9, 0) - np.roll(pts, 9, 0)
    nrm = np.stack([tan[:, 1], -tan[:, 0]], 1) / np.maximum(np.hypot(*tan.T), 1e-6)[:, None]
    idx, dist = nearest(pts, w, h)
    im = Image.new("1", (w, h))
    ImageDraw.Draw(im).polygon([tuple(p) for p in pts], fill=1)
    inside = np.array(im)
    d = np.where(inside, -dist, dist)
    along = idx.astype(np.float32)
    nx, ny = nrm[idx, 0], nrm[idx, 1]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)

    # --- the height field: layer under layer
    z = np.full((h, w), float(full))
    layer = np.zeros((h, w), np.int8)                          # which layer's top you stand on
    edge = np.zeros((h, w))
    bat = np.zeros((h, w), bool)                               # on the way down from one layer to the next
    cuts = []                                                  # Blocks of each layer
    for i, (high, sf, ss, _t) in enumerate(e["layers"]):
        b = Blocks(length, *e["blocks"], s + 20 + i)
        cuts.append(b)
        q = b.of(along)
        edge = edge + (sf + (ss - sf) * np.abs(nx) ** 1.5) * (1 + .75 * wave(n, 130, s + 10 + i) * (1 - np.abs(nrm[:, 0]) ** 2))[idx]
        wide = np.diff(np.r_[b.start, length])[q]
        part = np.clip((along - b.start[q]) / wide, 0, 1)
        pk = b.peak[q]                                         # each block has a corner that stands out: crags, not bricks
        lump = e["round"] * np.minimum(part / pk, (1 - part) / (1 - pk)) * np.clip(wide / 34, .3, 1.4)
        fall = np.clip((d - edge - b.out[q] * e["rough"] * (1 if i else .6) - lump) / 2.0, 0, 1)
        bat |= (fall > 0) & (fall < 1)
        z = z - fall * (high + b.high[q] * e["rough"]) if i < len(e["layers"]) - 1 else z * (1 - fall)
        layer[fall > 0] = i + 1
    z = np.where(d > edge + 5 + e['round'] * 1.4 + e['rough'] * 3, 0, np.maximum(z, 0))
    foot = edge

    # --- the back: a rim of stones, as wide as the walls you cannot see from the front
    want = np.clip(64 - np.clip(foot - np.where(ny < 0, 0, 4) + full * ny, 0, 99), 0, 56)
    want = np.where(ny < .4, want, 0)
    big, gap = plates(w, h, 34, s + 40)
    rnd_ = np.random.RandomState(s + 41).rand(big.max() + 1, 3)
    rim = (d <= 1) & (want > 3) & (d > -want + (noise(w, h, 15, s + 43) - .62) * 16)
    # as the player sees it: the top is drawn `full` higher, so measure from there to the open ground around the hill.
    # Grass nearer than 80 world units to the outside becomes rim, or you could slip over the rock.
    seen_ = d <= foot
    seen_[:-full] |= (d <= 0)[full:]
    far = [np.zeros_like(seen_) for _ in range(2)]
    for m_, r_ in zip(far, (49, 55)):
        m_[full:] = grow(~seen_, r_)[:-full]
    rim |= (d <= 1) & (far[0] | far[1] & (noise(w, h, 15, s + 44) > .5))
    out_ = np.clip(1 + d / np.maximum(want, 1), 0, 1)          # 0 at the grass, 1 at the far edge
    lift = np.where(rim, np.clip(gap / 1.6, 0, 1) * (1.2 + rnd_[big, 0] * 3.4 + 2.0 * out_ * np.clip(want / 30, 0, 1)), 0)
    z = np.where(d <= 3, z + lift, z)
    tone = np.where(rim, (rnd_[big, 1] - .5) * 1.5 - 1.6 * (gap < 1.3), 0)
    kind = np.zeros((h, w), np.int8)                           # 0 ground, 1 rock, 2 top, 3 slope, 4 loose stone
    kind[(d <= foot + 2) | (z > 0)] = 1
    kind[(d <= -1) & ~rim] = 2
    layer[rim] = 0

    # --- slopes: a tongue of earth from the top to the ground, with rock falling away beside it
    slopes = []
    for o in e["slopes"]:
        want_way = np.array(o["at"], float) / np.hypot(*o["at"])
        if abs(o["at"][1]) == 1:                               # on the front: at a share of the width
            t = mx + o["at"][0] * hw
            j = min((j for j in range(n) if pts[j, 1] > my), key=lambda j: abs(pts[j, 0] - t))
        else:
            t = my + o["at"][1] * hh
            j = min((j for j in range(n) if (pts[j, 0] - mx) * o["at"][0] > 0), key=lambda j: abs(pts[j, 1] - t))
        way = np.array(o["way"], float) / np.hypot(*o["way"])
        p0 = pts[j] - way * 3
        a = (xx - p0[0]) * way[0] + (yy - p0[1]) * way[1]
        ac = -(xx - p0[0]) * way[1] + (yy - p0[1]) * way[0]
        t = a / o["length"]
        half = o["half"] * (1 + .22 * np.clip(t - .55, 0, 1)) + (noise(w, h, 13, s + 60) - .5) * 5
        zr = full * (1 - np.clip(t, 0, 1))
        on = (np.abs(ac) < half) & (t < 1.0 - .22 * (ac / half) ** 2 + (noise(w, h, 9, s + 61) - .5) * .12) & (a > -50) & ((t > 0) | (d > -60))
        off = np.abs(ac) - half
        bl = Blocks(400, 12, 30, s + 70 + j)
        q = bl.of(np.clip(a + 60, 0, 399) + (ac > 0) * 170)
        fall = sum(np.clip((off - 5 - 7 * i - bl.out[q] * .8) / 2, 0, 1) * 15 for i in range(5))
        zf = np.maximum(zr - fall, 0)
        flank = (off >= 0) & (off < 40) & (t > -.02) & (t < .97) & (zf > z + 3) & (zf > 1)
        z[flank] = zf[flank]
        bat |= flank
        kind[flank] = 1
        sgn = np.sign(ac)
        nx[flank], ny[flank] = (-way[1] * sgn)[flank], (way[0] * sgn)[flank]
        layer[flank] = np.clip((full - z[flank]) / full * len(e["layers"]), 0, len(e["layers"])).astype(int)
        open_top = on & (t <= 0)
        z[open_top] = full
        kind[open_top] = 2
        ram = on & (t > 0)
        z[ram] = zr[ram]
        kind[ram] = 3
        slopes.append(dict(p0=p0, way=way, half=o["half"], length=o["length"], t=t, ac=ac, a=a))

    # --- loose stones at the foot, beside the slopes, and a few big ones on the rim
    stones = []
    for j in range(0, n, 7):
        if ny[int(np.clip(pts[j, 1], 0, h - 1)), int(np.clip(pts[j, 0], 0, w - 1))] < -.55:
            continue
        if r.random() < .34 * e["stones"]:
            size = r.choice((3, 4, 5, 5, 7, 10, 15))
            out = front + (side - front) * abs(nrm[j, 0]) ** 1.5 + r.uniform(.2, .75) * size
            stones.append((*(pts[j] + nrm[j] * out), size, 0))
            if size >= 9:                                      # a big one never fell alone
                for _ in range(r.randint(2, 4)):
                    stones.append((*(pts[j + r.randint(-20, 20) if 20 < j < n - 20 else j] + nrm[j] * (out + r.uniform(0, 5))), r.choice((3, 4, 6, 8)), 0))
    for j in range(0, n, 9):
        if nrm[j, 1] < -.35 and r.random() < .20:
            stones.append((*(pts[j] - nrm[j] * r.uniform(7, 34)), r.choice((4, 5, 7, 9, 12)), full))
    for sl in slopes:
        for sd in (-1, 1):
            for t in (.0, .02) if abs(sl['way'][1]) > .5 else (.02, .3, .6, .9):
                p = sl["p0"] + sl["way"] * sl["length"] * t + np.array((-sl["way"][1], sl["way"][0])) * sd * (sl["half"] * (1 + .2 * max(0, t - .5)) + r.uniform(5, 9))
                stones.append((*p, r.choice((5, 6, 7, 9)) * (1.15 - .3 * t), full * (1 - t) - 3))
    for x, y, size, ground in stones:
        x0, x1, y0, y1 = int(x - size * 1.6), int(x + size * 1.6) + 2, int(y - size * 1.4), int(y + size * 1.4) + 2
        if x0 < 2 or y0 < 2 or x1 > w - 2 or y1 > h - 2:
            continue
        X, Y = xx[y0:y1, x0:x1] - x, yy[y0:y1, x0:x1] - y
        turn, sq = r.uniform(0, 3.14), r.uniform(.72, .95)
        # a lump cut by a few flat faces
        lump = np.full(X.shape, size * r.uniform(.85, 1.15))
        for f in range(7):
            v = turn + f * 2 * math.pi / 7 + r.uniform(-.25, .25)
            lump = np.minimum(lump, (size * r.uniform(.85, 1.1) - (X * math.cos(v) + Y / sq * math.sin(v))) * r.uniform(.9, 1.7))
        lump = lump * .62
        base = z[y0:y1, x0:x1]
        ks = kind[y0:y1, x0:x1]
        put = (lump > 0) & (ks != 3)
        ground = max(ground, 0)
        high = np.maximum(base, ground + lump)
        put &= (high > base) & (base > ground - 9)
        gy, gx = np.gradient(lump)
        g = np.sqrt(gx * gx + gy * gy + .35)
        nx[y0:y1, x0:x1][put], ny[y0:y1, x0:x1][put] = (-gx / g)[put], (-gy / g)[put]
        base[put] = high[put]
        ks[put] = 4
        tone[y0:y1, x0:x1][put] = r.uniform(-.5, .5)

    # --- look at it from the front and above: each screen pixel shows the ground row nearest to you that covers it
    rows = np.arange(h)[:, None]
    sy = np.clip(np.ceil(rows - z - 1e-6).astype(int), 0, h - 1)
    see = np.zeros((h, w), np.int32)
    cols = np.broadcast_to(np.arange(w), (h, w))
    np.maximum.at(see, (sy, cols), np.broadcast_to(rows, (h, w)))
    see = np.maximum.accumulate(see, 0)
    at = (see, cols)
    high = see - rows                                          # height of what this pixel shows
    deep = np.where(z[at] - high > .99, z[at] - high, 0)       # how far below the edge above it: 0 = a top
    K, NX, NY, AL, LY, TN = kind[at], nx[at], ny[at], along[at], layer[at], tone[at]
    wall = (deep > 0) & ((K != 3) & (K != 2) | (deep > 4))
    K = np.where(wall & (K != 4), 1, K)

    # shade thrown by one layer on the next, light from the upper left
    shade = np.zeros((h, w), bool)
    for q in range(1, 13):
        shade |= move(z, int(round(q * .8)), int(round(q * .7))) > z + q * 1.7 + 1
    SH = shade[at]
    D = dither(w, h)
    n6, n3, n40 = noise(w, h, 6, s + 80), noise(w, h, 3, s + 81), noise(w, h, 40, s + 82)

    # --- colour
    pic = np.zeros((h, w, 4))
    ramp = np.array(e["ramp"], float)
    tops = np.cumsum([0] + [l[0] for l in e["layers"]])
    band = np.clip(np.searchsorted(tops, full - high, side="right") - 1, 0, len(e["layers"]) - 1)    # layer by height
    lv = np.zeros((h, w))
    rk = (K == 1) | (K == 4)
    face = rk & ((deep > 0) | bat[at] & (K == 1) & (z[at] < full - .5))
    up = rk & ~face
    lv[face] = (2.7 - 1.65 * NX)[face]
    steep = (K == 4)
    lv[steep] = (3.25 - 1.7 * NX - .75 * NY)[steep] + TN[steep]
    lv[up & ~steep] = (4.75 - .6 * NX)[up & ~steep]
    under = np.zeros((h, w))                                   # share of the way down this layer's wall
    for i, b in enumerate(cuts):
        m = face & (band == i) & (K == 1)
        q = b.of(AL + (n40 * 5 - 2.5) + (n6 - .5) * 3 + deep * np.where(b.of(AL) % 2, .32, -.28))
        lv[m] += b.tone[q][m] * .8
        wide = np.diff(np.r_[b.start, length])[q]
        part = np.clip((AL - b.start[q]) / wide, 0, 1)
        lv[m] += np.where(part < b.peak[q], .45 + .05 * e['round'], -.35 - .07 * e['round'])[m]    # its left face is lit, its right one is not
        f = np.clip((full - high - tops[i]) / e["layers"][i][0], 0, 1)
        under[m] = f[m]
        line = b.line[q] + (n6 - .5) * .22
        lv[m & (np.abs(f - line) < .5 / e["layers"][i][0] + .01) & (b.line[q] > 0)] -= 1.0
        lv[m & (np.abs(f - line - 1.2 / e["layers"][i][0]) < .5 / e["layers"][i][0]) & (b.line[q] > 0)] += .45
        q2 = np.roll(q, 1, 1)
        lv[m & (q != q2) & b.crack[q]] = 1.05
        lv[m & (np.roll(q, 1, 1) != np.roll(q, 2, 1)) & b.crack[q]] += .7
        m = up & (LY == i) & (K == 1)
        lv[m] += np.where(rim[at], TN - .35, b.tone[b.of(AL)] * .35)[m]
    lv += (n6 - .5) * .9 * rk + (n3 - .5) * .45 * rk
    lip_ = face & (full - high - np.array(tops)[band] <= 2.2) & (K == 1)
    lv[lip_] = np.maximum(lv, 4.5 - 1.0 * NX)[lip_]                            # the edge catches the light
    lv[face & (under > .70)] -= .9                            # and the bottom of a layer loses it
    lv[up & SH] -= 1.7
    lv[face & SH & (K == 1)] -= .25
    rim_seen = rk & (high > full + 1)                          # the far edge: one bright line against the land behind
    sky = rk & ~move(rk | (K == 2) | (K == 3), 0, 1)
    lv[sky & (high > full * .6)] += 1.1
    level = np.clip(np.floor(lv + (D - .5) * .5), 0, 6).astype(int)
    level[(level == 0) & (n3 > .45)] = 1                       # the darkest only in deep cracks
    pic[rk, :3] = ramp[level][rk]
    for i, l in enumerate(e["layers"]):
        m = rk & (band == i) & (K == 1)
        pic[m, :3] *= l[3]
    pic[rk, 3] = 255
    if e["moss"]:                                              # soft green where rain stays: tops, never faces
        mv = noise(w, h, 17, s + 83) * .65 + n6 * .35
        m = rk & (deep <= 2.4) & (mv + (D - .5) * .12 > 1 - e["moss"] + .12 * (K == 4))
        g = np.array([(50, 56, 42), (62, 70, 48), (78, 88, 56), (95, 106, 66), (113, 124, 77), (133, 143, 92), (152, 160, 110)], float)
        pic[m, :3] = g[np.clip(level, 1, 6)][m]
        m = face & (deep > 2.4) & (deep < 7) & (noise(w, h, 5, s + 84) > .62) & (mv > .52)       # hanging over the edge
        pic[m, :3] = g[np.clip(level, 1, 4)][m] * .94

    # --- slopes
    earth = np.array(e["earth"], float)
    ramp_seen = np.zeros((h, w), bool)
    slow_seen = np.zeros((h, w), bool)
    for sl in slopes:
        t, ac = sl["t"][at], sl["ac"][at]
        m = (K == 3) & (np.abs(ac) < sl["half"] * 1.4) & (t > -.05) & (t < 1.05)
        ramp_seen |= m
        slow_seen |= m & (t > .27)                                # slow from the very bottom to near the top
        gone = np.clip(np.minimum((t + .02) * 8, (1 - t) * 4.5) + .06, 0, 1)
        trod = np.clip(1 - np.abs(ac) / (sl["half"] * .62), 0, 1)                                 # worn light in the middle
        k = np.clip(np.floor(1.55 + 1.5 * trod + (noise(w, h, 7, s + 90) - .5) * 1.7 + (D - .5) * .9 - 1.0 * SH + .5 * (1 - t) - .8 * sl["way"][0]), 0, 4).astype(int)
        keep = m & (D < gone + .04)
        pic[keep, :3] = earth[k][keep]
        pic[keep, 3] = 255
        # flat stones trodden into the earth, one above the other
        screen = sl["way"] * sl["length"] + np.array((0, full))
        steps = int(np.hypot(*screen) / 9)
        across = np.array((-sl["way"][1], sl["way"][0]))
        for q in range(1, steps):
            f = (q + r.uniform(-.25, .25)) / steps
            p = sl["p0"] + sl["way"] * sl["length"] * f + across * r.uniform(-.55, .55) * sl["half"]
            X0, Y0 = int(p[0]), int(p[1] - full * (1 - f))
            rx, ry = r.randint(4, 9), r.choice((2, 2, 3))
            for yy_ in range(-ry, ry + 1):
                for xx_ in range(-rx, rx + 1):
                    v = (xx_ / (rx + .4)) ** 2 + (yy_ / (ry + .3)) ** 2
                    if v < 1 and keep[Y0 + yy_, X0 + xx_]:
                        top = yy_ < ry * .35
                        pic[Y0 + yy_, X0 + xx_, :3] = ramp[5 if top and xx_ < rx * .3 else 4 if top else 3] * .72 + earth[3] * .28
                        if yy_ >= ry - 1 and keep[Y0 + yy_ + 1, X0 + xx_]:
                            pic[Y0 + yy_ + 1, X0 + xx_, :3] = earth[0] * .92

    # --- grass over the edge and on the ledges
    top_seen = (K == 2)
    solid_rock = rk.copy()
    rnd = random.Random(s + 9)
    lip = face & (deep <= 1.6) & move(top_seen, 0, 1)
    ys, xs = np.nonzero(lip)
    for q in range(len(xs)):
        if rnd.random() < .16:
            x, y = int(xs[q]), int(ys[q])
            c = rnd.choice(e["blades"])
            tuft(pic, x, y + 1, c, rnd)
            for j in range(rnd.choice((0, 1, 2, 3, 5))):
                if y + 1 + j < h and face[y + 1 + j, x]:
                    pic[y + 1 + j, x, :3] = np.array(c) * (.92 - j * .05)
    near_top = top_seen & move(rk, 1, 0) | top_seen & move(rk, -1, 0) | top_seen & move(rk, 0, 1)
    ys, xs = np.nonzero(near_top)
    for q in range(len(xs)):
        if rnd.random() < .12:
            tuft(pic, int(xs[q]), int(ys[q]) + 1, rnd.choice(e["blades"]), rnd)
    ys, xs = np.nonzero(up & (K == 1) & ~ramp_seen)
    for q in range(0, len(xs), 1):
        if rnd.random() < .0025:
            tuft(pic, int(xs[q]), int(ys[q]), rnd.choice(e["blades"]), rnd, .8)
    hill = rk | top_seen | ramp_seen
    foot_line = rk & ~move(hill, 0, -1)
    ys, xs = np.nonzero(foot_line)
    for q in range(len(xs)):
        if rnd.random() < .085:
            tuft(pic, int(xs[q]), int(ys[q]) + 2, rnd.choice(e["blades"]), rnd)

    # --- the shadow on the ground, and the rim's own shade on the top: see-through, no ground colour
    print_ = (z > 2) & (kind != 3)                              # a slope lies on the ground: it throws no shadow
    sh = np.zeros((h, w))
    m = print_.copy()
    for q in range(1, 17):
        m |= move(print_ & (~bat | (z > q * 2.2)), q, int(q * .8))      # the low rock beside a slope: a short one
    sh = blur((m & ~print_ | print_).astype(float), 3)
    sh = np.clip(sh * 1.15, 0, 1) * .36
    for sl in slopes:                                          # and none on the ground around a slope's foot
        off = np.hypot(np.maximum(np.abs(sl["ac"]) - sl["half"], 0), np.maximum(sl["a"] - sl["length"], 0))
        sh *= np.where(sl["t"] > .45, np.clip((off - 24) / 28, 0, 1), 1)
    sh[hill] = 0
    m = np.zeros((h, w), bool)
    for q in range(1, 8):
        m |= move(rk & (high > full), q, q)
    shin = blur(m.astype(float), 2) * .30
    sh = np.where(top_seen, shin, sh)
    free = pic[..., 3] == 0
    pic[free, :3] = (24, 18, 40)
    pic[free, 3] = (np.round(sh * 24) / 24 * 255)[free]
    light = np.zeros((h, w, 3))
    soft = blur(top_seen.astype(float), 4)
    light[top_seen] = (np.round(np.clip(soft * 1.4 - .4, 0, 1) * 8) / 8)[top_seen][:, None] * np.array((.09, .08, .035))

    box = (int(round(w / 2)), int(round(pad + (e["size"][1]) / 2)))      # picture pixel that lies on `at`
    return dict(pic=pic, light=light, middle=box, rock=solid_rock, slope=ramp_seen, slow=slow_seen, top=top_seen)


# ------------------------------------------------------------------------------------------------ the soft hill
def soft(name, e):
    """The approved mock-up's hill (docs/plans/elevation/reference), at its real size: the same light, shade, fade and blades."""
    grow_by = e["size"][0] / (2 * 1.25 * 150)
    rx, ry = 150 * grow_by, 100 * grow_by
    w, h = int(e["size"][0] * 1.16), int(e["size"][1] * 1.2)
    X, Y = np.meshgrid(np.arange(w), np.arange(h))
    cx, cy = w // 2, h // 2
    D = dither(w, h)
    wob = 1 + (noise(w, h, int(95 * grow_by), 7) - .5) * .26
    rr = np.sqrt(((X - cx) / rx) ** 2 + ((Y - cy) / ry) ** 2) / wob
    hill = np.clip(1 - rr ** 2 / 1.25 ** 2, 0, 1) ** 2.4 * 72 * grow_by
    gy, gx = np.gradient(hill)
    nl = 1 / np.sqrt(gx * gx + gy * gy + 1)
    light = ((gx * .60 + gy * .72 + .55) * nl) - .55
    lit = np.clip(light * .95, -.24, .2)
    lit = np.round((lit + (D - .5) * .035) * 40) / 40
    lit[hill <= 0] = 0
    f = 1 + lit[..., None] * np.where(lit[..., None] > 0, np.array((1.0, .92, .45)), np.array((1.05, .95, .62)))
    rng = random.Random(e["seed"])
    for _ in range(int(520 * grow_by ** 2)):                   # grass blades lean with the slope
        x, y = rng.randrange(int(cx - rx - 10), int(cx + rx + 10)), rng.randrange(int(cy - ry - 10), int(cy + ry + 14))
        if abs(light[y, x]) < .07 + rng.random() * .12:
            continue
        l = light[y, x]
        k = 1.22 if l > .05 else .72 if l < -.12 else .9
        for dx in (-2, 0, 2):
            for j in range(2 + (dx == 0)):
                f[y - j, x + dx + (j > 1)] *= k
    a = np.clip(1 - f[..., 0], 0, 1)
    dark = np.zeros((h, w, 4))
    dark[..., :3] = DARK
    dark[..., 3] = a * 255
    dark[a == 0] = 0
    return dict(dark=dark, light=np.clip(f - 1, 0, 1), middle=(cx, cy))


# ------------------------------------------------------------------------------------------------ a low earth step
def bank(name, e):
    length, high = e["size"]
    pad = 40
    w, h = length + pad * 2, 150
    r = random.Random(e["seed"])
    D = dither(w, h)
    x = np.arange(w)
    line = 84 + 9 * np.sin((x - pad) / length * math.pi * 2.1 + .5) + 3 * np.sin(x / 27.0) + (noise(w, h, 18, e["seed"])[0] - .5) * 7
    pic = np.zeros((h, w, 4))
    light = np.zeros((h, w, 3))
    end = np.clip(np.minimum(x - pad, pad + length - 1 - x) / 46.0, 0, 1)
    Y = np.arange(h)[:, None]
    lift = np.clip((Y - (line - 58)) / 58, 0, 1) * end * (Y < line - 1)      # the ground rises towards the edge
    light[D < lift * 1.1] = np.array((.09, .08, .03))
    hang = 0
    cut = np.zeros(w, int)
    wob = 0.0
    for px in range(pad, pad + length):
        t = end[px]
        wob = max(-1.6, min(1.6, wob + r.uniform(-.7, .7)))
        cut[px] = d = int(round(high * t ** .7 + wob * t)) if t > .03 else 0
        y0 = int(line[px])
        for i in range(d):
            f = (i + r.uniform(-.8, .8)) / max(1, d)
            pic[y0 + i, px] = (*((172, 138, 88) if f < .26 else (146, 113, 74) if f < .52 else (120, 92, 64) if f < .8 else (96, 75, 60)), 255)
        for i in range(d, d + int(9 * t)):                               # its shade on the lower ground
            pic[y0 + i, px] = (24, 18, 40, 255 * .30 * (1 - (i - d) / (9 * t + 1)))
        if t > .1:
            light[y0 - 1, px] = (.24, .22, .10)
            light[y0 - 2, px] = (.20, .19, .08) if (px + y0) % 3 else (.05, .05, .02)
    for _ in range(int(length / 17)):                                    # roots, small stones, cracks
        px = r.randrange(pad + 30, pad + length - 30)
        y0, d = int(line[px]), cut[px]
        if r.random() < .55:
            q = px
            for i in range(1, d - 1):
                pic[y0 + i, q, :3] = (88, 67, 50)
                q += r.choice((-1, 0, 0, 1))
        else:
            sx, sy = r.choice(((2, 1), (3, 2))), 0
            for yy in range(-sx[1], sx[1] + 1):
                for xx in range(-sx[0], sx[0] + 1):
                    if (xx / (sx[0] + .3)) ** 2 + (yy / (sx[1] + .3)) ** 2 < 1:
                        c = (150, 146, 132) if yy < 0 else (112, 108, 98)
                        pic[y0 + d - 3 + yy, px + xx] = (*c, 255)
    for px in range(pad + 4, pad + length - 4):                          # grass on the edge and hanging over it
        if r.random() < .16 * (end[px] > .08):
            c = r.choice(e["blades"])
            tuft(pic, px, int(line[px]), c, r, .8)
            for i in range(r.choice((1, 2, 3, 4, 6))):
                if i < cut[px] - 2:
                    pic[int(line[px]) + i, px] = (*(np.array(c) * (.9 - i * .05)), 255)
        if r.random() < .03 * (end[px] > .3):
            tuft(pic, px, int(line[px]) + cut[px] + 2, r.choice(e["blades"]), r, .7)
    # Biscu's rule: a step always slows you, so the strip is made here, from the same line. 30 art pixels deep.
    slow = (Y >= line - 9) & (Y < line + 21) & (end > .12)
    return dict(pic=pic, light=light, middle=(w // 2, 90), slow=slow, bank=True)


# ------------------------------------------------------------------------------------------------ shapes
def outlines(mask, middle, ease=5, least=60, loose=1.2):
    """A mask as smooth outlines without sharp notches: lists of world units measured from the hill's middle."""
    from shapely.geometry import box, Polygon
    from shapely.ops import unary_union
    rows = []
    for y in range(mask.shape[0]):
        line = np.flatnonzero(np.diff(np.r_[0, mask[y].astype(np.int8), 0]))
        rows += [box(a, y, b, y + 1) for a, b in zip(line[::2], line[1::2])]
    if not rows:
        return []
    g = unary_union(rows).buffer(ease).buffer(-ease * 2).buffer(ease)
    g = g.simplify(loose)
    out = []
    for p in sorted(getattr(g, "geoms", [g]), key=lambda p: p.centroid.x):
        if p.area < least:
            continue
        for i in p.interiors:
            if Polygon(i).area > 400:
                print("HOLE: a ring without an opening, area", int(Polygon(i).area), "at", i.centroid)
        out.append([((x - middle[0]) * U, (y - middle[1]) * U) for x, y in p.exterior.coords[:-1]])
    return out


def save(name, what, rgba, middle):
    """Trim, save, and say where the picture's top left corner lies from the hill's middle, in world units."""
    a = np.clip(np.round(rgba), 0, 255).astype(np.uint8)
    seen = a[..., 3] > 0
    ys, xs = np.flatnonzero(seen.any(1)), np.flatnonzero(seen.any(0))
    # room for 2 empty pixels round it, so it has no edge
    x0, y0, x1, y1 = xs[0] - 2, ys[0] - 2, xs[-1] + 3, ys[-1] + 3
    x0, y0 = max(0, x0), max(0, y0)
    a = a[y0:y1, x0:x1]
    a[a[..., 3] == 0] = 0
    assert a.shape[1] <= 2048 and a.shape[0] <= 2048, name
    path = f"{name}{what}.png"
    Image.fromarray(a).save(os.path.join(OUT, path), optimize=True)
    return [path, int((x0 - middle[0]) * U), int((y0 - middle[1]) * U)]


def make(name):
    e = HILLS[name]
    m = {"rock": rock, "soft": soft, "bank": bank}[e["kind"]](name, e)
    out = dict(kind=e["kind"], at=e["at"], blocked=[], slopes=[], slow=[], top=[], pictures=[], light=[])
    for key, what in (("dark", "_dark"), ("pic", "")):
        if key in m:
            out["pictures"].append(save(name, what, m[key], m["middle"]))
    l = np.zeros((*m["light"].shape[:2], 4))
    l[..., :3] = m["light"] / LIGHT_GAIN * 255
    l[..., 3] = (m["light"].max(-1) > 0) * 255
    out["light"] = save(name, "_light", l, m["middle"])
    if e["kind"] == "rock":
        slopes = outlines(m["slope"], m["middle"], 4)
        out["blocked"] = outlines(m["rock"] & ~m["slope"], m["middle"], 7)
        out["slopes"], out["top"] = slopes, outlines(m["top"], m["middle"], 8, 4000)
    if "slow" in m:
        out["slow"] = outlines(m["slow"], m["middle"], 2)
    return out, m


def shapes(name):
    return make(name)[0]


def write(all_):
    f = lambda p: "PackedVector2Array([" + ", ".join(f"Vector2({x:.0f}, {y:.0f})" for x, y in p) + "])"
    t = ["extends RefCounted", "## Written by tools/gen_hills.py from the same shapes as art/hills/. Don't edit by hand.",
         "## at: the hill's middle in plan units. Everything else in world units, measured from at x T.MAP_SCALE.",
         "## blocked: rock, nobody gets in. slopes: the ways up (no building). slow: walk at T.SLOPE_PACE. top: the flat top.",
         "## pictures: [file, x, y] of the top left corner, one picture pixel = 2 world units, in drawing order, drawn after the",
         "## ground and before the low plants. light: the same, drawn after them with BLEND_MODE_ADD and the ground's colour at",
         "## the hill's middle x LIGHT_GAIN as modulate. How to draw them: tests/hill_ground.gd.", "",
         f"const LIGHT_GAIN := {LIGHT_GAIN}", "", "static var HILLS := {"]
    for name, o in all_.items():
        t.append(f'\t"{name}": {{"kind": "{o["kind"]}", "at": Vector2({o["at"][0]}, {o["at"][1]}),')
        for key in ("blocked", "slopes", "slow", "top"):
            t.append(f'\t\t"{key}": [' + ("" if not o[key] else "\n" + "".join(f"\t\t\t{f(p)},\n" for p in o[key]) + "\t\t") + "],")
        q = lambda p: f'["{p[0]}", {p[1]}, {p[2]}]'
        t.append(f'\t\t"pictures": [{", ".join(map(q, o["pictures"]))}], "light": {q(o["light"])}}},')
    t.append("}")
    with open(os.path.join(ROOT, "scripts", "hills_data.gd"), "w", newline="\n") as fh:
        fh.write("\n".join(t) + "\n")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    names = sys.argv[1:] or list(HILLS)
    from multiprocessing import Pool
    with Pool(len(names)) as pool:
        done = dict(zip(names, pool.map(shapes, names)))
    for nm in names:
        print(nm, {k: len(v) for k, v in done[nm].items() if isinstance(v, list)}, "points", sum(map(len, done[nm]["blocked"])))
    if len(names) == len(HILLS):
        write(done)
