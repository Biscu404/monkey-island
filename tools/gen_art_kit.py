"""Paints the island art kit: reusable map pieces for building the big island.

Run from the project folder:  python tools/gen_art_kit.py
Needs Python 3 with numpy and Pillow. Same palette (tools/art_palette.py) and the same pixel
scale as gen_island_art.py: one art pixel = 2 world units, one tile = 16 art pixels = 32 world units.

Writes (all reproducible, seeded):
  art/kit/terrain.png     terrain tiles: pure variants + every corner blend between neighbouring terrains
  art/kit/river.png       river tiles (4 flow directions, 8 bends, 2 fords), drawn over the ground
  art/kit/props.png       every prop / effect, animated ones as a row of frames
  scripts/kit_data.gd     catalog the game reads (rects, anchors, frames, terrain tile table)
  art/kit-preview.png     labelled sheet of every piece (not used by the game)
Then tools/build_kit_tileset.gd builds art/kit/kit_tileset.tres from kit_data.gd. python tools/build_art_kit.py does all of it.

Animation: water tiles have 4 frames (loop = 1.2 s). Every wave is a sine with a whole number of
cycles per tile, so each tile wraps with no seam and the 4 frames loop with no jump. Pure water
tiles come in several variants that Godot picks between at random, so the pattern never visibly repeats.
"""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from art_palette import GRASS, SAND, WET, WATER, CANOPIES, TRUNK, PALM_LEAF

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = 16                  # tile size in art pixels
NF = 4                  # frames of an animated water tile
BAYER = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + 0.5) / 16.0

# extra palettes, built from the approved colours
LAKE = [(44, 76, 78), (54, 90, 88), (66, 104, 98), (84, 120, 108), (108, 138, 118), (136, 162, 140)]
FOREST = [(30, 44, 34), (40, 58, 40), (52, 72, 44), (66, 86, 50), (80, 98, 56)]
ROCK = [(62, 62, 60), (78, 76, 72), (100, 98, 90), (124, 120, 108), (148, 142, 126)]
CLIFF = [(54, 52, 52), (72, 68, 64), (92, 88, 80), (116, 110, 98)]
FOAM = (214, 214, 196)
HULL = [(92, 102, 108), (128, 138, 142), (166, 172, 172), (198, 202, 198)]
STRIPE = [(110, 52, 48), (150, 70, 62)]
BERRY = [(104, 40, 58), (150, 62, 78), (190, 98, 98)]
EMBER = [(150, 76, 48), (200, 118, 58), (230, 168, 80), (244, 218, 140)]
SMOKE = (186, 186, 178)
SHADOW = (20, 34, 40)


def bay(w, h, ox=0, oy=0):
    return np.tile(BAYER, (h // 4 + 2, w // 4 + 2))[oy:oy + h, ox:ox + w]


def pick(pal, v, dith=1.0, b=None):
    pal = np.array(pal, np.float32)
    b = bay(v.shape[1], v.shape[0]) if b is None else b
    i = np.floor(np.clip(v, 0, 1) * (len(pal) - 1) + (b - 0.5) * dith + 0.5).astype(int)
    return pal[np.clip(i, 0, len(pal) - 1)]


def pn(cell, seed, size=T):
    """Value noise that wraps at `size`, so a tile has no seam against itself."""
    n = max(size // cell, 1)
    g = np.random.default_rng(seed).random((n, n)).astype(np.float32)
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    fy, fx = (yy + .5) / cell - .5, (xx + .5) / cell - .5
    y0, x0 = np.floor(fy).astype(int), np.floor(fx).astype(int)
    ty, tx = fy - y0, fx - x0
    ty, tx = ty * ty * (3 - 2 * ty), tx * tx * (3 - 2 * tx)
    y0, x0, y1, x1 = y0 % n, x0 % n, (y0 + 1) % n, (x0 + 1) % n
    return (g[y0, x0] * (1 - tx) + g[y0, x1] * tx) * (1 - ty) + (g[y1, x0] * (1 - tx) + g[y1, x1] * tx) * ty


def rgba(rgb, a=255):
    out = np.zeros(rgb.shape[:2] + (4,), np.float32)
    out[..., :3] = rgb
    out[..., 3] = a
    return out


# ============================================================ sprite helper
class Spr:
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.a = np.zeros((h, w, 4), np.float32)

    def px(s, x, y, c, al=255):
        x, y = int(x), int(y)
        if 0 <= x < s.w and 0 <= y < s.h:
            s.a[y, x] = (c[0], c[1], c[2], al)

    def rect(s, x, y, w, h, c, al=255):
        for yy in range(int(y), int(y + h)):
            for xx in range(int(x), int(x + w)):
                s.px(xx, yy, c, al)

    def shadow(s, cx, cy, rx, ry, al=78):
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                dx, dy = (x + .5 - cx) / rx, (y + .5 - cy) / ry
                if dx * dx + dy * dy < 1 and 0 <= x < s.w and 0 <= y < s.h and s.a[y, x, 3] < al:
                    s.a[y, x] = (*SHADOW, al)

    def blob(s, cx, cy, rx, ry, pal, seed=0, noise=.18, light=(-.55, -.8), dark_rim=True):
        rr = np.random.default_rng(seed)
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                dx, dy = (x + .5 - cx) / rx, (y + .5 - cy) / ry
                d = dx * dx + dy * dy
                if d >= 1:
                    continue
                v = .55 + .4 * (dx * light[0] * -1 * -1 * 1 + dy * light[1] * -1 * -1) * -1 + .22 * (1 - math.sqrt(d)) + noise * (rr.random() - .5)
                if dark_rim and d > .72:
                    v -= .28
                i = int(np.clip(v * (len(pal) - 1) + (BAYER[y % 4, x % 4] - .5) * .8 + .5, 0, len(pal) - 1))
                s.px(x, y, pal[i])

    def line(s, x0, y0, x1, y1, c, al=255):
        n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
        for i in range(n + 1):
            t = i / max(n, 1)
            s.px(round(x0 + (x1 - x0) * t), round(y0 + (y1 - y0) * t), c, al)

    def paste(s, o, x, y):
        for yy in range(o.h):
            for xx in range(o.w):
                a = o.a[yy, xx, 3]
                if a > 0 and 0 <= x + xx < s.w and 0 <= y + yy < s.h:
                    s.a[y + yy, x + xx] = o.a[yy, xx]

    def img(s):
        return np.clip(s.a, 0, 255).astype(np.uint8)


# ============================================================ terrain: pure tiles
# terrain ids (the Godot terrain set uses the same numbers)
DEEP, SHALLOWS, WETSAND, SAND_, WIDEBEACH, GRASS_, FORESTFLOOR, ROCKGROUND, LAKE_ = range(9)
TERRAIN_NAMES = ["deep_sea", "shallows", "wet_sand", "sand", "wide_beach", "grass", "forest_floor", "rock", "lake"]
TERRAIN_COLORS = [WATER[1], WATER[4], WET[1], SAND[2], SAND[3], GRASS[2], FOREST[1], ROCK[2], LAKE[3]]
WATERS = (DEEP, SHALLOWS, LAKE_)
NVAR = 4                # variants of each pure tile (Godot picks one at random by probability)


def water_frame(terr, var, f):
    """16x16 RGB of a water tile at animation frame f (0..3). Whole-number wave counts: seamless and looping."""
    r = np.random.default_rng(100 + terr * 10 + var)
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    pal = {DEEP: WATER[0:4], SHALLOWS: WATER[2:6], LAKE_: LAKE[0:5]}[terr]
    v = np.full((T, T), .42 if terr != SHALLOWS else .5, np.float32)
    for k in range(3):
        kx, ky = int(r.integers(-2, 3)), int(r.integers(-2, 3))
        if kx == 0 and ky == 0:
            kx = 1
        m = int(r.choice([1, -1, 2]))
        ph = r.random()
        v += (.13, .09, .06)[k] * (.75 if terr != SHALLOWS else 1.0) * np.sin(2 * np.pi * (kx * xx / T + ky * yy / T + m * f / NF + ph))
    v += .10 * (pn(4, 300 + terr * 10 + var) - .5)
    rgb = pick(pal, v, 1.0)
    # crests: a thin light line that drifts with the frame
    crest = np.sin(2 * np.pi * ((xx + yy * (1 + var % 2)) / T * 1 + f / NF + r.random())) + .5 * (pn(2, 400 + var + terr) - .5)
    hi = crest > (1.25 if terr == DEEP else 1.12)
    rgb[hi] = rgb[hi] * .55 + np.array(pal[-1], np.float32) * .45
    if terr == SHALLOWS:   # sandy floor showing through
        sand = pn(8, 500 + var) > .56
        rgb[sand] = rgb[sand] * .72 + np.array(SAND[1], np.float32) * .28
    # glints: a few pixels that twinkle on one frame only
    for k in range(1):
        gx, gy, gf = int(r.integers(0, T)), int(r.integers(0, T)), int(r.integers(0, NF))
        if gf == f and var % 2 == 0:
            rgb[gy, gx] = (190, 200, 186)
    return rgb


def ground_tile(terr, var):
    r = np.random.default_rng(10 + terr * 10 + var)
    if terr in WATERS:
        return water_frame(terr, var, 0)
    s = 40 + terr * 10 + var
    if terr == GRASS_:
        v = .62 + .5 * (pn(8, s) - .5) + .2 * (pn(4, s + 1) - .5)
        rgb = pick(GRASS, v, 1.2)
    elif terr == SAND_:
        v = .55 + .26 * (pn(8, s) - .5) + .16 * (pn(4, s + 1) - .5) + .06 * np.sin((np.mgrid[0:T, 0:T][0] * 2 + np.mgrid[0:T, 0:T][1]) * 2 * np.pi / T * 2)
        rgb = pick(SAND, v, 1.0)
    elif terr == WIDEBEACH:
        yy = np.mgrid[0:T, 0:T][0].astype(np.float32)
        v = .72 + .2 * (pn(8, s) - .5) + .07 * np.sin(2 * np.pi * (yy + 3 * pn(8, s + 5)) / T * 2)
        rgb = pick(SAND[1:], v, .9)
    elif terr == WETSAND:
        yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
        v = .45 + .3 * (pn(8, s) - .5) + .12 * np.sin(2 * np.pi * (xx * 2 + yy) / T) * (pn(4, s + 2) > .4)
        rgb = pick(WET, v, 1.0)
    elif terr == FORESTFLOOR:
        v = .5 + .55 * (pn(4, s) - .5) + .25 * (pn(2, s + 1) - .5)
        rgb = pick(FOREST, v, 1.2)
    else:   # rock: flat stone slabs split by cracks
        pts = r.random((6, 2)) * T
        yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
        best = np.full((T, T), 1e9, np.float32); second = best.copy(); idx = np.zeros((T, T), int)
        for i, (px, py) in enumerate(pts):
            dmin = np.full((T, T), 1e9, np.float32)
            for ox in (-T, 0, T):
                for oy in (-T, 0, T):
                    dmin = np.minimum(dmin, np.hypot(xx + .5 - px - ox, yy + .5 - py - oy))
            upd = dmin < best
            second = np.where(upd, best, np.minimum(second, dmin))
            idx = np.where(upd, i, idx)
            best = np.where(upd, dmin, best)
        v = .5 + .12 * (idx / 6 - .5) * 2 + .35 * (pn(4, s) - .5) + .2 * (pn(2, s + 1) - .5)
        rgb = pick(ROCK, v, 1.0)
        crack = (second - best) < 1.1
        rgb[crack] = ROCK[0]
    # a few details, kept off the very edge
    if terr == GRASS_:
        for k in range(3):
            x, y = int(r.integers(2, T - 2)), int(r.integers(3, T - 1))
            for j, c in enumerate((GRASS[1], GRASS[3], GRASS[4])):
                rgb[y - j, x + (j - 1)] = c if j else GRASS[1]
        if var == 3:
            rgb[int(r.integers(3, 13)), int(r.integers(3, 13))] = (176, 168, 120)
    if terr == FORESTFLOOR and var % 2:
        for k in range(3):
            rgb[int(r.integers(1, T - 1)), int(r.integers(1, T - 1))] = TRUNK[1]
    if terr == SAND_ and var > 1:
        rgb[int(r.integers(2, 14)), int(r.integers(2, 14))] = (214, 196, 180)
    return rgb


# ============================================================ terrain: corner blends
# pairs that can touch, with how the join looks: (a, b, style)
PAIRS = [
    (DEEP, SHALLOWS, "soft"), (SHALLOWS, WETSAND, "foam"), (WETSAND, SAND_, "soft"),
    (WETSAND, WIDEBEACH, "soft"), (SAND_, WIDEBEACH, "soft"), (SAND_, GRASS_, "rim_grass"),
    (WIDEBEACH, GRASS_, "rim_grass"), (GRASS_, FORESTFLOOR, "soft"), (SAND_, ROCKGROUND, "rim_rock"),
    (GRASS_, ROCKGROUND, "rim_rock"), (FORESTFLOOR, ROCKGROUND, "rim_rock"), (LAKE_, WETSAND, "foam_lake"),
    (LAKE_, SAND_, "foam_lake"), (LAKE_, GRASS_, "foam_lake"),
]


def blend_tile(a, b, mask, f, style):
    """Corner tile: corners with bit set are terrain b, others a. mask bits: 1=TL 2=TR 4=BR 8=BL."""
    c = [(mask >> i) & 1 for i in range(4)]            # TL TR BR BL
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    u, v = (xx + .5) / T, (yy + .5) / T
    fld = (c[0] * (1 - u) * (1 - v) + c[1] * u * (1 - v) + c[2] * u * v + c[3] * (1 - u) * v)
    env = np.clip(np.minimum(np.minimum(u, 1 - u), np.minimum(v, 1 - v)) * 5, 0, 1)   # 0 on the edges: neighbours agree
    fld = fld + .22 * (pn(4, 900 + a * 9 + b) - .5) * env + .12 * (pn(2, 950 + a * 9 + b) - .5) * env
    bayer = bay(T, T)
    A, B = ground_tile(a, 0), ground_tile(b, 0)
    if a in WATERS:
        A = water_frame(a, 0, f)
    if b in WATERS:
        B = water_frame(b, 0, f)
    thr = .5
    if style in ("foam", "foam_lake"):
        thr = .5 + .07 * math.sin(2 * math.pi * f / NF)      # the wash moves in and out
    out = np.where((fld > thr)[..., None], B, A)
    d = fld - thr                                             # >0 on the b side
    if style == "soft":
        w = .16
        zone = np.abs(d) < w
        mix = (d / w * .5 + .5)
        out = np.where(zone[..., None], np.where((bayer < mix)[..., None], B, A), out)
    elif style == "rim_grass":     # grass b side: dark fringe on the grass, ragged
        g = b if b in (GRASS_,) else a
        rim = (d > 0) & (d < .07)
        out[rim & (bayer > .35)] = GRASS[0]
        fr = (d <= 0) & (d > -.07) & (bayer > .55)
        out[fr] = SAND[1]
    elif style == "rim_rock":      # rock sits above the ground: dark rim, shadow on the ground side
        rim = (d > 0) & (d < .06)
        out[rim] = ROCK[0]
        sh = (d <= 0) & (d > -.11) & (bayer > .45)
        out[sh] = out[sh] * .78 + np.array(SHADOW, np.float32) * .22
    elif style in ("foam", "foam_lake"):
        water_is_a = a in WATERS
        dw = -d if water_is_a else d                          # >0 into the water
        band = (dw > 0) & (dw < (.09 if style == "foam" else .05))
        out[band & (bayer > (.2 if style == "foam" else .4))] = FOAM
        if style == "foam":
            band2 = (dw > .13) & (dw < .17) & (bayer > .55) & (np.sin(2 * np.pi * (xx * 1 + yy * 2) / T * 1 + 2) > -.2)
            out[band2] = out[band2] * .5 + np.array(FOAM, np.float32) * .5
            wet = (dw < 0) & (dw > -.12)
            out[wet] = out[wet] * .82 + np.array(WET[0], np.float32) * .18
        else:
            wet = (dw < 0) & (dw > -.1)
            out[wet] = out[wet] * .85 + np.array(WET[0], np.float32) * .15
    return out


# ============================================================ rivers (drawn over the ground, outer bank is see-through)
def river_tile(kind, f, ford=False):
    """kind: 'E','W','N','S' straight (flow direction) or ('bend', entry, exit)."""
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    xc, yc = xx + .5, yy + .5
    if isinstance(kind, str):
        s, c = {"E": (xc, yc - 8), "W": (T - xc, yc - 8), "S": (yc, xc - 8), "N": (T - yc, xc - 8)}[kind]
    else:
        _, en, ex = kind
        piv = {frozenset("WS"): (0, 16), frozenset("WN"): (0, 0), frozenset("EN"): (16, 0), frozenset("ES"): (16, 16)}[frozenset(en + ex)]
        ang_edge = {"WS": {"W": -90, "S": 0}, "WN": {"W": 90, "N": 0}, "EN": {"N": 180, "E": 90}, "ES": {"E": -90, "S": -180}}
        key = "".join(sorted(en + ex, key="WENS".index)) if False else None
        table = {frozenset("WS"): {"W": -90, "S": 0}, frozenset("WN"): {"W": 90, "N": 0},
                 frozenset("EN"): {"N": 180, "E": 90}, frozenset("ES"): {"E": -90, "S": -180}}[frozenset(en + ex)]
        r = np.hypot(xc - piv[0], yc - piv[1])
        th = np.degrees(np.arctan2(yc - piv[1], xc - piv[0]))
        a0, a1 = table[en], table[ex]
        t = np.clip((th - a0) / (a1 - a0), 0, 1)
        s, c = 16 * t, r - 8
    ac = np.abs(c)
    wr = 4.6 if not ford else 5.2                          # half width of the water
    n = pn(4, 700) - .5
    v = .5 + .22 * np.sin(2 * np.pi * (s + .6 * ac - 4 * f) / T) + .09 * np.sin(2 * np.pi * (2 * s + .8 * ac - 8 * f) / T + 1)
    v += .22 * (1 - ac / wr) - .1 + .1 * n
    pal = WATER[1:6] if not ford else WATER[3:6]
    rgb = pick(pal, v, 1.0)
    # bank: wet sand, then a see-through fringe so it melts into whatever ground is under it
    bank = ac > wr
    rgb[bank] = pick(WET, .5 + .5 * n - .35 * np.clip((ac - wr) / 2.5, 0, 1), 1.0)[bank]
    a = np.full((T, T), 255, np.float32)
    a[ac > wr + 2.2] = 0
    a[(ac > wr + 1.2) & (ac <= wr + 2.2) & (bay(T, T) > .5)] = 0
    foam = (ac > wr - 1.1) & (ac <= wr) & (np.sin(2 * np.pi * (s - 4 * f) / T * 2 + ac) > .5)
    rgb[foam] = rgb[foam] * .6 + np.array(FOAM, np.float32) * .4
    if ford:
        bed = (pn(8, 800) > .5) & (ac <= wr)
        rgb[bed] = rgb[bed] * .7 + np.array(SAND[1], np.float32) * .3
        st = Spr(T, T)
        # stepping stones across the river
        for (cx, cy, rx, ry) in ((8, 3, 2.4, 2), (8, 8, 2.6, 2.2), (8, 13, 2.4, 2)) if kind in ("E", "W") else ((3, 8, 2, 2.4), (8, 8, 2.2, 2.6), (13, 8, 2, 2.4)):
            st.shadow(cx + 1, cy + 1.5, rx + .8, ry + .5, 60)
            st.blob(cx, cy, rx, ry, ROCK, seed=int(cx * 7 + cy), noise=.3)
        sa = st.a
        m = sa[..., 3] > 0
        rgb = np.where(m[..., None], np.where((sa[..., 3:4] > 100), sa[..., :3], rgb * .85 + np.array(SHADOW, np.float32) * .15), rgb)
    return rgba(rgb, a)


RIVER_NAMES = []
RIVER_SPECS = []
for d_ in "NESW":
    RIVER_SPECS.append(("river_" + d_, d_, False))
for en, ex in (("W", "S"), ("S", "W"), ("W", "N"), ("N", "W"), ("E", "N"), ("N", "E"), ("E", "S"), ("S", "E")):
    RIVER_SPECS.append(("river_bend_%s%s" % (en, ex), ("bend", en, ex), False))
RIVER_SPECS.append(("river_ford_h", "E", True))
RIVER_SPECS.append(("river_ford_v", "S", True))


# ============================================================ props
def palm(h, frond, w, hh, anchor, lean, seed):
    s = Spr(w, hh)
    ax, ay = anchor
    pts = [(ax + lean * (i / h) ** 2, ay - i) for i in range(h)]
    s.shadow(ax + h * .22, ay + 1, frond * .75 + 2, frond * .26 + 1.5, 70)
    for i, (px, py) in enumerate(pts):
        band = TRUNK[1] if (i // 3) % 2 else TRUNK[2]
        for dx in (-1, 0, 1):
            s.px(px + dx, py, TRUNK[3] if dx == -1 else (TRUNK[0] if dx == 1 else band))
    for dx in (-2, 2):
        s.px(ax + dx, ay, TRUNK[0])
    cx, cy = pts[-1]
    rr = np.random.default_rng(seed)
    for k in range(8):
        a = k / 8 * 2 * np.pi + rr.uniform(-.2, .2)
        L = frond * rr.uniform(.78, 1.0)
        for st in range(int(L * 2)):
            t = st / (L * 2)
            fx, fy = cx + math.cos(a) * L * t, cy + math.sin(a) * L * t * .75 + (frond / 2.2) * t * t
            wd = (2.2 if frond > 12 else 1.6) * (1 - t) + .6
            for o in np.arange(-wd, wd + .1, .7):
                shade = 3 if o < -wd * .3 else (1 if o > wd * .4 else 2)
                if (st + int(o * 3)) % 5 == 0:
                    shade = max(shade - 1, 0)
                s.px(fx - math.sin(a) * o, fy + math.cos(a) * o * .75, PALM_LEAF[shade])
    for k in range(2 if h < 20 else 3):
        s.px(cx - 1 + k * 1.5, cy + 2, TRUNK[0]); s.px(cx - 1 + k * 1.5, cy + 3, TRUNK[1])
    return s


def bush_base(seed, berries=0, dead=False):
    s = Spr(24, 20)
    s.shadow(12.5, 16, 10.5, 3.5, 76)
    pal = CANOPIES[1] if not dead else [(36, 44, 30), (52, 60, 36), (70, 76, 42), (90, 92, 50), (110, 104, 58)]
    rr = np.random.default_rng(seed)
    blobs = [(12, 10, 7.5, 6.5), (7, 12, 5, 4.5), (17, 12, 5, 4.5), (12, 6.5, 5, 4)]
    for i, (bx, by, brx, bry) in enumerate(blobs):
        s.blob(bx, by, brx, bry, pal, seed + i, noise=.35)
    for k in range(10):   # leaf nicks
        s.px(rr.uniform(5, 19), rr.uniform(5, 15), pal[min(4, 3 + k % 2)] if not dead else pal[1])
    spots = [(8, 9), (14, 8), (11, 12), (17, 11), (6, 13), (13, 14), (10, 7), (16, 14), (9, 15), (19, 8)]
    rr.shuffle(spots)
    for (bx, by) in spots[:berries]:
        s.px(bx, by, BERRY[1]); s.px(bx + 1, by, BERRY[1]); s.px(bx, by + 1, BERRY[0]); s.px(bx + 1, by + 1, BERRY[0])
        s.px(bx, by, BERRY[2])
    return s


def rock_piece(w, h, seed, mossy=True):
    s = Spr(w, h)
    s.shadow(w / 2 + 1, h - 3, w / 2 - 1, 3, 78)
    cx, cy = w / 2, h / 2 - 1
    s.blob(cx, cy + 1, w / 2 - 1.5, h / 2 - 2, ROCK, seed, noise=.3)
    if w >= 24:
        s.blob(cx - w * .2, cy + 2, w * .24, h * .28, ROCK, seed + 1, noise=.3)
    rr = np.random.default_rng(seed)
    x = cx + rr.uniform(-2, 2)
    for j in range(int(h * .3)):     # crack
        s.px(x + (j % 3 - 1), cy - h * .15 + j, ROCK[0])
    if mossy:
        for j in range(int(w * .6)):
            s.px(cx - w * .3 + rr.uniform(0, w * .5), cy - h * .22 + rr.uniform(0, 2), GRASS[1 + (j % 2)])
    return s


def crab(s, x, y, f):
    c, d = (166, 88, 70), (120, 62, 54)
    s.rect(x - 2, y, 5, 2, c)
    s.px(x - 2, y - 1, d); s.px(x + 2, y - 1, d)
    s.px(x - 1, y - 1, (230, 224, 210)); s.px(x + 1, y - 1, (230, 224, 210))
    s.px(x - 3, y - 1 - (f % 2), c); s.px(x + 3, y - 1 - ((f + 1) % 2), c)
    s.px(x - 3, y - 2 - (f % 2), c); s.px(x + 3, y - 2 - ((f + 1) % 2), c)
    for k in (-2, 0, 2):
        s.px(x + k, y + 2, d)


def spring_frame(f, dry=False):
    s = Spr(24, 18)
    s.shadow(12.5, 12, 11, 5, 70)
    if dry:
        s.blob(12, 9, 10, 6, [(92, 78, 60), (112, 96, 72), (136, 118, 86)], 5, noise=.4)
        for k in range(8):
            a = k * 0.9; s.line(12, 9, 12 + math.cos(a) * 7, 9 + math.sin(a) * 4, (70, 58, 46))
    else:
        s.blob(12, 9, 10.5, 6.5, ROCK, 3, noise=.3)
        w = Spr(24, 18)
        for y in range(18):
            for x in range(24):
                dx, dy = (x + .5 - 12) / 8, (y + .5 - 9) / 4.6
                if dx * dx + dy * dy < 1:
                    vv = .6 + .2 * math.sin(2 * math.pi * (math.hypot(dx * 8, dy * 8) / 8 - f / NF)) + .1 * (BAYER[y % 4, x % 4] - .5)
                    w.px(x, y, WATER[int(np.clip(vv * 5 + .5, 2, 5))])
        s.paste(w, 0, 0)
        for k, (bx, by) in enumerate(((12, 8), (9, 10), (15, 10))):   # bubbles
            ph = (f + k) % NF
            if ph < 3:
                s.px(bx + (k - 1), by - ph, (210, 222, 208))
    return s


def pool_frame(f):
    s = Spr(24, 14)
    s.shadow(12.5, 8, 11.5, 5, 60)
    for y in range(14):
        for x in range(24):
            dx, dy = (x + .5 - 12) / 10.5, (y + .5 - 7) / 5
            d = dx * dx + dy * dy
            if d < 1:
                vv = .34 + .1 * (BAYER[y % 4, x % 4] - .5) + (.12 if d > .78 else 0)
                s.px(x, y, WATER[int(np.clip(vv * 5, 0, 3))] if d <= .78 else WET[0])
    for (cx, cy, off) in ((8, 6, 0), (16, 8, 2)):    # rain rings
        ph = (f + off) % NF
        rx, ry = 1.2 + ph * 1.1, .6 + ph * .5
        for k in range(16):
            a = k / 16 * 2 * np.pi
            s.px(cx + math.cos(a) * rx, cy + math.sin(a) * ry, WATER[5] if ph < 3 else WATER[4])
    return s


def plane_piece(kind, flip=False):
    if kind == "fuselage":
        s = Spr(64, 28)
        s.shadow(34, 20, 30, 5, 76)
        for y in range(4, 22):
            t = (y - 4) / 17
            shade = HULL[3] if t < .25 else (HULL[2] if t < .55 else (HULL[1] if t < .8 else HULL[0]))
            for x in range(3, 62):
                edge = 0 if (x > 7 and x < 58) else 1
                if edge and ((x < 7 and (y + x) % 3 == 0) or (x > 58 and (y + x) % 3 == 1)):
                    continue
                s.px(x, y, shade)
        s.rect(3, 11, 59, 2, STRIPE[1]); s.rect(3, 13, 59, 1, STRIPE[0])
        for i in range(7):
            s.rect(9 + i * 7, 7, 3, 3, (86, 122, 128)); s.px(9 + i * 7, 7, (140, 168, 168))
        for x, y in ((5, 5), (6, 17), (59, 8), (60, 19), (30, 21)):   # scorch / dents
            s.rect(x, y, 2, 1, (60, 58, 56))
    elif kind == "cockpit":
        s = Spr(34, 30)
        s.shadow(18, 22, 15, 5, 76)
        for y in range(4, 24):
            for x in range(3, 31):
                dx, dy = (x + .5 - 12) / 14, (y + .5 - 14) / 10
                tip = x > 19
                if tip:
                    dx = (x + .5 - 17) / (31 - 17) * 1.0
                    inside = abs(dy) < (1 - dx * dx) ** .5 * 1.0 if dx < 1 else False
                else:
                    inside = abs(dy) <= 1
                if inside:
                    t = (y - 4) / 19
                    s.px(x, y, HULL[3] if t < .25 else (HULL[2] if t < .5 else (HULL[1] if t < .8 else HULL[0])))
        for (x, y, w, h) in ((19, 9, 7, 3), (19, 13, 7, 3)):
            s.rect(x, y, w, h, (70, 106, 114)); s.px(x, y, (130, 164, 166))
        s.rect(3, 12, 17, 2, STRIPE[1])
        for k in range(6):
            s.px(3 + (k % 2), 7 + k * 2, (60, 58, 56))
    elif kind == "tail":
        s = Spr(40, 34)
        s.shadow(21, 26, 17, 5, 76)
        for y in range(8, 24):
            for x in range(3, 30):
                s.px(x, y, HULL[3] if y < 12 else (HULL[2] if y < 17 else (HULL[1] if y < 21 else HULL[0])))
        s.rect(3, 15, 27, 2, STRIPE[1])
        for k in range(8):   # jagged break
            s.rect(3, 8 + k * 2, 1 + (k * 3) % 3, 2, (0, 0, 0), 0)
            s.px(3, 8 + k * 2, (0, 0, 0), 0)
        # fin lying on its side + stabiliser
        pts = [(26, 9), (38, 4), (38, 12), (30, 14)]
        for y in range(2, 18):
            for x in range(24, 39):
                if all(True for _ in [0]) and _in_poly(x + .5, y + .5, pts):
                    s.px(x, y, STRIPE[1] if x < 33 else STRIPE[0])
        pts2 = [(24, 20), (36, 24), (36, 29), (24, 26)]
        for y in range(18, 31):
            for x in range(22, 38):
                if _in_poly(x + .5, y + .5, pts2):
                    s.px(x, y, HULL[2] if y < 25 else HULL[1])
    elif kind == "engine":
        s = Spr(26, 26)
        s.shadow(14, 19, 11, 4, 76)
        for y in range(3, 22):
            for x in range(2, 24):
                dx, dy = (x + .5 - 13) / 10.5, (y + .5 - 12) / 9
                if dx * dx + dy * dy < 1:
                    s.px(x, y, HULL[1] if dy > -.2 else HULL[2])
        s.blob(13, 12, 6.2, 5.2, [(34, 34, 36), (52, 52, 54), (74, 74, 76)], 4, noise=.1)
        for k in range(6):
            a = k / 6 * 2 * np.pi + .3
            s.line(13, 12, 13 + math.cos(a) * 5.5, 12 + math.sin(a) * 4.6, (150, 154, 152))
        s.rect(12, 11, 2, 2, (110, 112, 112))
        s.rect(9, 4, 6, 1, (40, 40, 42))
    elif kind == "wing":
        s = Spr(60, 32)
        s.shadow(32, 24, 25, 5, 76)
        pts = [(2, 24), (14, 10), (42, 4), (58, 5), (58, 14), (36, 21), (14, 27)]
        for y in range(2, 30):
            for x in range(1, 60):
                if _in_poly(x + .5, y + .5, pts):
                    s.px(x, y, HULL[3] if y < 9 else (HULL[2] if y < 14 else (HULL[1] if y < 20 else HULL[0])))
        s.line(14, 11, 58, 7, (150, 156, 154))
        s.rect(26, 9, 6, 5, (52, 52, 54)); s.rect(27, 10, 4, 3, (30, 30, 32))   # engine mount hole
        for k in range(6):   # torn root
            s.px(4 + k, 23 - k, (60, 58, 56)); s.px(15 + k % 3, 12 + k, (60, 58, 56))
        s.rect(52, 6, 6, 2, STRIPE[1])
    elif kind == "bag":
        s = Spr(16, 14)
        s.shadow(8.5, 10, 6.5, 2.6, 76)
        bagp = [(72, 90, 98), (96, 118, 124), (124, 146, 148)]
        for y in range(3, 11):
            for x in range(2, 14):
                dx, dy = (x + .5 - 8) / 6.2, (y + .5 - 7) / 4
                if abs(dx) ** 2.6 + abs(dy) ** 2.6 < 1:
                    s.px(x, y, bagp[2] if y < 6 else (bagp[1] if y < 8 else bagp[0]))
        s.rect(7, 3, 2, 8, (150, 112, 70))
        s.rect(4, 2, 8, 1, (60, 60, 58)); s.px(3, 3, (60, 60, 58)); s.px(12, 3, (60, 60, 58))
        s.px(13, 6, (214, 196, 140)); s.px(13, 7, (214, 196, 140))
        s.rect(2, 6, 1, 3, (60, 80, 88))
    a = s.a
    if flip:
        s.a = a[:, ::-1].copy()
    return s


def _in_poly(x, y, pts):
    inside = False
    j = len(pts) - 1
    for i in range(len(pts)):
        xi, yi = pts[i]; xj, yj = pts[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi + 1e-9) + xi:
            inside = not inside
        j = i
    return inside


def cliff_piece(kind):
    s = Spr(T, T)
    r = np.random.default_rng(77)
    def face(y0, y1):
        for y in range(y0, y1):
            for x in range(T):
                t = (y - y0) / max(y1 - y0, 1)
                col = CLIFF[3] if t < .12 else (CLIFF[2] if t < .5 else (CLIFF[1] if t < .86 else CLIFF[0]))
                strat = (x // 4 + y // 3) % 5 == 0 and (x + y * 3) % 4 != 0
                if strat:
                    col = CLIFF[max(0, CLIFF.index(col) - 1)]
                s.px(x, y, col)
        for k in range(3):
            x = int(r.integers(1, T - 1)); s.line(x, y0 + 2, x + int(r.integers(-1, 2)), y1 - 2, CLIFF[0])
    def top(y0, y1):
        for y in range(y0, y1):
            for x in range(T):
                n = pn(4, 31)[y % T, x]
                s.px(x, y, ROCK[2 + (1 if n > .6 else 0) - (1 if n < .3 else 0)] if (x + y) % 5 else ROCK[2])
    if kind == "face":
        face(0, T)
    elif kind in ("lip", "corner_l", "corner_r"):
        top(0, 8); face(8, T)
        for x in range(T):
            s.px(x, 8, ROCK[4]); s.px(x, 7, ROCK[3])
        s.rect(0, 15, T, 1, (*SHADOW,), 255)
        if kind != "lip":
            cl = kind == "corner_l"
            for y in range(T):
                for x in range(4):
                    xx = x if cl else T - 1 - x
                    if x + (y < 8) * 0 < 4 - min(y, T - 1 - y) * .5 - 1.2 and y < 12 + 0:
                        pass
            for y in range(T):
                cut = 4 - y * 4 / T if y < 8 else 0
                cut = max(0, 3.4 - y * .45) if y < 8 else max(0, (y - 8) * .5)
                for x in range(int(round(cut))):
                    s.a[y, x if cl else T - 1 - x] = 0
    elif kind == "ridge_h":
        s = Spr(T, 10)
        s.shadow(8.5, 7, 7.5, 2.6, 76)
        for y in range(2, 8):
            for x in range(1, T - 1):
                dy = (y + .5 - 5) / 3
                if abs(dy) < 1 - 0.0 * x:
                    s.px(x, y, ROCK[3] if y < 4 else (ROCK[2] if y < 6 else ROCK[1]))
        for k in range(4):
            s.px(3 + k * 4, 4, ROCK[4]); s.px(2 + k * 4, 6, ROCK[0])
    elif kind == "ridge_v":
        s = Spr(10, T)
        s.shadow(6, 9, 2.6, 7.5, 76)
        for x in range(2, 8):
            for y in range(1, T - 1):
                if abs((x + .5 - 5) / 3) < 1:
                    s.px(x, y, ROCK[3] if x < 4 else (ROCK[2] if x < 6 else ROCK[1]))
        for k in range(4):
            s.px(4, 3 + k * 4, ROCK[4]); s.px(6, 2 + k * 4, ROCK[0])
    return s


def log_bridge(horizontal):
    L = 48
    s = Spr(L, 20)
    for k, yo in enumerate((3, 8, 13)):
        s.shadow(L / 2, yo + 5, L / 2 - 1, 2, 50)
    for k, yo in enumerate((2, 7, 12)):
        for x in range(2, L - 2):
            for dy in range(5):
                col = TRUNK[3] if dy == 0 else (TRUNK[2] if dy < 3 else (TRUNK[1] if dy == 3 else TRUNK[0]))
                if (x + k * 5) % 11 == 0 and dy in (1, 2):
                    col = TRUNK[0]
                s.px(x, yo + dy, col)
        for dy in range(1, 4):     # sawn ends with rings
            s.px(2, yo + dy, (150, 120, 84)); s.px(L - 3, yo + dy, (150, 120, 84))
    for x in (10, 24, 38):         # lashing
        s.rect(x, 2, 2, 15, (150, 120, 84), 140)
    if not horizontal:
        s.a = s.a[:, :, :].transpose(1, 0, 2).copy()
        s.w, s.h = s.a.shape[1], s.a.shape[0]
    return s


def waterfall_frame(f):
    s = Spr(32, 32)
    s.shadow(16, 28, 14, 3, 50)
    # rock walls and the lip
    for y in range(0, 24):
        for x in range(32):
            wallx = x < 8 or x >= 24
            if y < 7:
                n = pn(4, 33, 32)[y % 32, x]
                s.px(x, y, ROCK[2 + (n > .6) - (n < .3)] if (x + y) % 5 else ROCK[2])
            elif wallx:
                t = (y - 7) / 16
                col = CLIFF[3] if t < .1 else (CLIFF[2] if t < .5 else (CLIFF[1] if t < .85 else CLIFF[0]))
                if (x // 4 + y // 3) % 5 == 0 and (x + y * 3) % 4 != 0:
                    col = CLIFF[max(0, CLIFF.index(col) - 1)]
                s.px(x, y, col)
    # water: the lip fans out, then falls in streaks that wrap every 16 rows
    for y in range(3, 25):
        for x in range(7, 25):
            c = abs(x + .5 - 16)
            if y < 7 and c > 8 - (7 - y) * .4 - 2:
                continue
            col = None
            streak = math.sin(2 * math.pi * ((y - 4 * f) / 16 + (x * 0.0)))  # falling
            colv = .55 + .22 * streak + .15 * math.sin((x * 1.7)) * (1 if (x + (y // 2)) % 3 else -1) + .1 * (BAYER[y % 4, x % 4] - .5)
            colv += .15 * (1 - c / 9)
            if c > 7.5:
                colv -= .25
            if (x + (y - 4 * f) // 2) % 4 == 0 and streak > .3:
                col = (206, 218, 204)
            s.px(x, y, col if col else WATER[int(np.clip(colv * 5 + .5, 1, 5))])
    # splash pool + spray
    for y in range(22, 32):
        for x in range(2, 30):
            dx, dy = (x + .5 - 16) / 14, (y + .5 - 27) / 4.8
            d = dx * dx + dy * dy
            if d < 1:
                vv = .5 + .15 * math.sin(2 * math.pi * (math.hypot(dx * 14, dy * 5) / 6 - f / NF))
                s.px(x, y, LAKE[int(np.clip(vv * 5, 1, 4))])
                if .55 < d < .75 and (x + y + f) % 3 == 0:
                    s.px(x, y, FOAM)
    for k in range(10):
        ph = (k * .1 + f / NF) % 1.0
        a = (k / 10) * np.pi - np.pi
        s.px(16 + math.cos(a) * (3 + ph * 9), 25 - math.sin(-a) * 6 * (1 - ph) - ph * 2 + 2, FOAM if ph < .7 else (190, 204, 196))
    for x in range(10, 23):
        for y in (22, 23):
            if (x + y + f) % 2 == 0:
                s.px(x, y, FOAM)
    return s


def fishing_frame(f):
    s = Spr(T, T)
    for ring in range(2):
        ph = ((f / NF) + ring * .5) % 1.0
        rx, ry = 2 + ph * 6, 1 + ph * 3
        col = (214, 226, 212) if ph < .6 else WATER[5]
        for k in range(36):
            a = k / 36 * 2 * np.pi
            if (k + ring) % 3 != 2 or ph < .4:
                s.px(8 + math.cos(a) * rx, 8 + math.sin(a) * ry, col, 255 if ph < .7 else 170)
    for k, (bx, by) in enumerate(((6, 9), (9, 7), (8, 10), (11, 9))):
        ph = (f + k) % NF
        y = by - ph * 1.0
        s.px(bx, y, (206, 220, 208));
        if ph == 1:
            s.px(bx + 1, y, (170, 190, 184))
    return s


def campfire_frame(f):
    s = Spr(20, 20)
    s.shadow(10.5, 14, 8.5, 3.5, 70)
    for k in range(9):          # ring of stones
        a = k / 9 * 2 * np.pi
        x, y = 10 + math.cos(a) * 7, 13 + math.sin(a) * 3.8
        s.rect(x - 1, y - 1, 3, 2, ROCK[3]); s.px(x - 1, y, ROCK[1]); s.px(x + 1, y, ROCK[1])
    for (x0, y0, x1, y1) in ((4, 13, 15, 10), (5, 10, 15, 14)):    # crossed logs
        for i in range(12):
            t = i / 11
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            s.px(x, y, TRUNK[2]); s.px(x, y + 1, TRUNK[0])
    r = np.random.default_rng(f * 5 + 2)
    for k in range(5):          # flames
        bx = 10 + (k - 2) * 1.6 + r.uniform(-.6, .6)
        hgt = (6 - abs(k - 2) * 1.5) * (.75 + .25 * r.random()) + (f % 2) * .6
        for j in range(int(hgt)):
            t = j / hgt
            s.px(bx, 12 - j, EMBER[0] if t < .15 else (EMBER[1] if t < .5 else (EMBER[2] if t < .85 else EMBER[3])))
            if t < .5:
                s.px(bx + 1, 12 - j, EMBER[1])
    s.rect(8, 12, 5, 1, EMBER[3])
    return s


def smoke_frame(f, n=6):
    s = Spr(16, 32)
    for i in range(3):
        ph = (i / 3 + f / n) % 1.0
        y = 28 - ph * 26
        rr = 1.6 + ph * 4.2
        x = 8 + math.sin(ph * 5 + i * 2) * 2.2
        al = int(150 * (1 - ph) * min(1, ph * 6))
        for yy in range(int(y - rr) - 1, int(y + rr) + 2):
            for xx in range(int(x - rr) - 1, int(x + rr) + 2):
                if math.hypot(xx + .5 - x, (yy + .5 - y) * 1.15) < rr and BAYER[yy % 4, xx % 4] < .8:
                    s.px(xx, yy, SMOKE, al)
    return s


def puff_frame(f, kind):
    s = Spr(14, 14)
    ph = f / (NF - 1)
    if kind == "foot":
        for k in range(7):
            a = k / 7 * 2 * np.pi + .4
            rr = 1.5 + ph * 4
            x, y = 7 + math.cos(a) * rr, 8 + math.sin(a) * rr * .55 - ph * 1.5
            s.rect(x, y, 2 if ph < .6 else 1, 2 if ph < .6 else 1, SAND[3] if k % 2 else SAND[2], int(220 * (1 - ph * .8)))
    else:
        for k in range(8):
            a = -np.pi + k / 7 * np.pi
            rr = 1.5 + ph * 4.5
            x = 7 + math.cos(a) * rr
            y = 10 + math.sin(a) * rr * 1.1 + ph * ph * 3
            s.px(x, y, (206, 220, 208) if ph < .7 else (170, 190, 184), int(240 * (1 - ph * .6)))
            if ph < .5:
                s.px(x, y + 1, (206, 220, 208), 160)
        s.px(6, 11, FOAM, 200 - int(ph * 150)); s.px(7, 11, FOAM, 200 - int(ph * 150))
    return s


def rain_frame(f):
    s = Spr(64, 64)
    r = np.random.default_rng(9)
    for k in range(34):
        x, y0 = int(r.integers(0, 64)), int(r.integers(0, 64))
        ln = int(r.integers(4, 8))
        y = (y0 + f * 16) % 64
        for j in range(ln):
            s.px((x - j // 3) % 64, (y + j) % 64, (186, 204, 204), 150 - j * 14)
    return s


def depleted_piece(kind):
    s = Spr(T, 14 if kind != "stump" else T)
    if kind == "patch":      # dug-up bare earth
        s.shadow(8.5, 8, 7, 3.2, 40)
        s.blob(8, 7, 7, 3.6, [(70, 58, 46), (92, 76, 58), (116, 98, 74)], 2, noise=.5)
        for k in range(6):
            s.px(3 + k * 2, 5 + (k * 5) % 5, (60, 50, 40))
        s.px(11, 4, (214, 196, 180)); s.px(4, 9, (150, 140, 118))
    elif kind == "rubble":   # rocks picked over
        s.shadow(9, 10, 7, 2.5, 60)
        for k, (x, y, w, h) in enumerate(((3, 6, 5, 4), (8, 7, 5, 4), (6, 4, 4, 3), (11, 5, 3, 3))):
            s.blob(x + w / 2, y + h / 2, w / 2, h / 2, [(70, 70, 66), (88, 86, 80), (106, 104, 96)], k, noise=.2)
    elif kind == "stump":
        s.shadow(9, 12, 6, 2.6, 70)
        for y in range(6, 14):
            for x in range(4, 13):
                dx, dy = (x + .5 - 8) / 4.8, (y + .5 - 9) / 4.6
                if dx * dx + dy * dy < 1:
                    s.px(x, y, TRUNK[2] if y > 11 else TRUNK[1])
        for y in range(6, 11):
            for x in range(4, 13):
                dx, dy = (x + .5 - 8) / 4.8, (y + .5 - 8.5) / 2.4
                if dx * dx + dy * dy < 1:
                    s.px(x, y, (170, 142, 104) if (dx * dx + dy * dy) < .35 else (140, 112, 80))
        s.px(8, 8, (110, 86, 62)); s.px(9, 8, (110, 86, 62))
    return s


# ============================================================ assemble
def save_png(arr, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    a = np.clip(arr, 0, 255).astype(np.uint8)
    Image.fromarray(a, "RGBA").save(path)


def main():
    # ---- terrain atlas: each tile owns a slot of NF frames side by side, 8 slots a row
    tiles = []          # (frames list of RGBA 16x16, tl, tr, br, bl, center, probability)
    for t in range(9):
        for var in range(NVAR):
            frames = [rgba(water_frame(t, var, f)) for f in range(NF)] if t in WATERS else [rgba(ground_tile(t, var))]
            tiles.append((frames, t, t, t, t, t, 1.0 / NVAR))
    for a, b, style in PAIRS:
        for mask in range(1, 15):
            corners = [b if (mask >> i) & 1 else a for i in range(4)]   # TL TR BR BL
            animated = a in WATERS or b in WATERS
            frames = [rgba(blend_tile(a, b, mask, f, style)) for f in range(NF)] if animated else [rgba(blend_tile(a, b, mask, 0, style))]
            nb = bin(mask).count("1")
            center = b if nb > 2 else a if nb < 2 else (a if a in WATERS or a < b else b)
            tiles.append((frames, corners[0], corners[1], corners[2], corners[3], center, 1.0))
    SLOTS = 8
    rows = (len(tiles) + SLOTS - 1) // SLOTS
    atlas = np.zeros((rows * T, SLOTS * NF * T, 4), np.float32)
    terr_table = []
    for i, (frames, tl, tr, br, bl, center, prob) in enumerate(tiles):
        cx, cy = (i % SLOTS) * NF, i // SLOTS
        for f, fr in enumerate(frames):
            atlas[cy * T:(cy + 1) * T, (cx + f) * T:(cx + f + 1) * T] = fr
        terr_table.append((cx, cy, len(frames), tl, tr, br, bl, center, prob))
    save_png(atlas, os.path.join(ROOT, "art/kit/terrain.png"))
    print("terrain tiles:", len(tiles), "atlas", atlas.shape[1], "x", atlas.shape[0])

    # ---- river atlas
    ratlas = np.zeros((((len(RIVER_SPECS) + 3) // 4) * T, 4 * NF * T, 4), np.float32)
    river_table = {}
    for i, (name, kind, ford) in enumerate(RIVER_SPECS):
        cx, cy = (i % 4) * NF, i // 4
        for f in range(NF):
            ratlas[cy * T:(cy + 1) * T, (cx + f) * T:(cx + f + 1) * T] = river_tile(kind, f, ford)
        river_table[name] = (cx, cy)
    save_png(ratlas, os.path.join(ROOT, "art/kit/river.png"))

    # ---- props: (name, category, frames, anchor, fps)
    props = []
    def add(name, cat, frames, anchor, fps=0, note=""):
        props.append((name, cat, frames if isinstance(frames, list) else [frames], anchor, fps, note))
    add("palm_s", "plants", palm(16, 10, 32, 32, (16, 29), 3, 1), (16, 29))
    add("palm_m", "plants", palm(28, 15, 48, 48, (24, 44), 5, 2), (24, 44))
    add("palm_l", "plants", palm(40, 20, 64, 64, (32, 60), 7, 3), (32, 60))
    add("bush", "plants", bush_base(11), (12, 16))
    add("berry_bush_full", "plants", bush_base(11, 10), (12, 16))
    add("berry_bush_half", "plants", bush_base(11, 4), (12, 16))
    add("berry_bush_empty", "plants", bush_base(11, 0, True), (12, 16))
    add("cover_rock_s", "rocks", rock_piece(14, 12, 21), (7, 10))
    add("cover_rock_m", "rocks", rock_piece(22, 16, 22), (11, 13))
    add("cover_rock_l", "rocks", rock_piece(32, 22, 23), (16, 19))
    cr = []
    for f in range(2):
        s = rock_piece(24, 16, 24, False)
        crab(s, 13 + f, 11, f)
        cr.append(s)
    add("crab_rock", "rocks", cr, (12, 13), 2)
    for nm in ("lip", "face", "corner_l", "corner_r"):
        add("cliff_" + nm, "rocks", cliff_piece(nm), (0, 16))
    add("ridge_h", "rocks", cliff_piece("ridge_h"), (0, 8))
    add("ridge_v", "rocks", cliff_piece("ridge_v"), (5, 16))
    add("log_bridge_h", "rocks", log_bridge(True), (24, 10))
    add("log_bridge_v", "rocks", log_bridge(False), (10, 24))
    add("spring", "rocks", [spring_frame(f) for f in range(NF)], (12, 12), 4)
    add("rain_pool", "rocks", [pool_frame(f) for f in range(NF)], (12, 9), 3)
    add("waterfall", "water", [waterfall_frame(f) for f in range(NF)], (16, 30), 4)
    add("fishing_spot", "water", [fishing_frame(f) for f in range(NF)], (8, 8), 3)
    add("plane_cockpit", "wreck", plane_piece("cockpit"), (17, 24))
    add("plane_fuselage", "wreck", plane_piece("fuselage"), (32, 22))
    add("plane_tail", "wreck", plane_piece("tail"), (20, 28))
    add("plane_engine", "wreck", plane_piece("engine"), (13, 21))
    add("plane_wing", "wreck", plane_piece("wing"), (30, 26))
    add("plane_wing_r", "wreck", plane_piece("wing", True), (30, 26))
    add("luggage_bag", "wreck", plane_piece("bag"), (8, 11))
    add("rain", "effects", [rain_frame(f) for f in range(NF)], (0, 0), 8)
    add("campfire", "effects", [campfire_frame(f) for f in range(NF)], (10, 14), 7)
    add("smoke", "effects", [smoke_frame(f) for f in range(6)], (8, 30), 5)
    add("puff_footstep", "effects", [puff_frame(f, "foot") for f in range(NF)], (7, 9), 10)
    add("puff_splash", "effects", [puff_frame(f, "splash") for f in range(NF)], (7, 10), 10)
    add("depleted_patch", "depleted", depleted_piece("patch"), (8, 8))
    add("depleted_rubble", "depleted", depleted_piece("rubble"), (8, 10))
    add("depleted_stump", "depleted", depleted_piece("stump"), (8, 12))
    add("spring_dry", "depleted", spring_frame(0, True), (12, 12))

    # shelf-pack props: frames of one piece sit side by side
    SHEET_W = 512
    x = y = rowh = 0
    place = []
    for name, cat, frames, anchor, fps, note in props:
        w, h = frames[0].w, frames[0].h
        tw = w * len(frames)
        if x + tw > SHEET_W:
            x, y, rowh = 0, y + rowh + 1, 0
        place.append((x, y))
        x += tw + 1
        rowh = max(rowh, h)
    sheet = np.zeros((y + rowh + 1, SHEET_W, 4), np.float32)
    for (name, cat, frames, anchor, fps, note), (px, py) in zip(props, place):
        for f, s in enumerate(frames):
            sheet[py:py + s.h, px + f * s.w:px + (f + 1) * s.w] = s.a
    save_png(sheet, os.path.join(ROOT, "art/kit/props.png"))
    print("props:", len(props), "sheet", sheet.shape[1], "x", sheet.shape[0])

    # ---- catalog for the game
    out = ["extends RefCounted", "## Made by tools/gen_art_kit.py. Do not edit by hand: change the script and run it again.", "",
           "const TILE := 16                 # art pixels per tile (one art pixel = 2 world units)",
           "const FRAMES := %d               # frames of an animated water tile" % NF,
           "const TERRAIN_NAMES := %s" % repr(TERRAIN_NAMES),
           "const TERRAIN_COLORS := [%s]" % ", ".join("Color8(%d, %d, %d)" % c for c in TERRAIN_COLORS), "",
           "# terrain tiles: [atlas column, atlas row, frames, TL, TR, BR, BL corner terrain, centre terrain, probability]",
           "const TERRAIN_TILES := ["]
    for e in terr_table:
        out.append("\t[%d, %d, %d, %d, %d, %d, %d, %d, %.2f]," % e)
    out += ["]", "", "# river tiles (river.png): name -> [atlas column, atlas row]; each has %d frames" % NF, "const RIVER_TILES := {"]
    for n, (cx, cy) in river_table.items():
        out.append('\t"%s": [%d, %d],' % (n, cx, cy))
    out += ["}", "", "# props (props.png): name -> frame rect (first frame), frame count, anchor (base point in the frame), fps, category", "const PROPS := {"]
    for (name, cat, frames, anchor, fps, note), (px, py) in zip(props, place):
        out.append('\t"%s": {"rect": Rect2i(%d, %d, %d, %d), "frames": %d, "anchor": Vector2(%d, %d), "fps": %d, "cat": "%s"},'
                   % (name, px, py, frames[0].w, frames[0].h, len(frames), anchor[0], anchor[1], fps, cat))
    out.append("}")
    with open(os.path.join(ROOT, "scripts/kit_data.gd"), "w", newline="\n") as fh:
        fh.write("\n".join(out) + "\n")

    make_preview(tiles, props, river_table, ratlas)
    print("wrote art/kit/, scripts/kit_data.gd, art/kit-preview.png")


# ============================================================ preview sheet
def make_preview(tiles, props, river_table, ratlas):
    S = 3
    font = ImageFont.load_default()
    W = 1500
    cells = []     # (title, section, image RGBA PIL)
    def im(a):
        return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")
    for t in range(9):
        i = t * NVAR
        cells.append((TERRAIN_NAMES[t], "GROUND AND WATER (pure tiles, frame 0 shown; water animates)", im(tiles[i][0][0])))
    # blend sets: first three pairs shown as the full 14-tile set
    base = 9 * NVAR
    for pi, (a, b, style) in enumerate(PAIRS):
        for mask in range(1, 15):
            cells.append((("%s>%s" % (TERRAIN_NAMES[a][:4], TERRAIN_NAMES[b][:4])) if mask == 1 else "", "EDGE BLENDS (terrain autotiling, 14 corner tiles per neighbouring pair)", im(tiles[base + pi * 14 + mask - 1][0][0])))
    for name, (cx, cy) in river_table.items():
        cells.append((name.replace("river_", ""), "RIVER TILES (flow direction shown by chevrons; frame 0)", im(ratlas[cy * T:(cy + 1) * T, cx * T:(cx + 1) * T])))
    cats = {"plants": "PLANTS", "rocks": "ROCKS, TERRAIN FEATURES, SPRING, RAIN POOL (animated pieces show all frames)", "water": "WATER FEATURES", "wreck": "WRECK AND LOOT",
            "effects": "EFFECTS (all frames; rain shows frame 1 of a 64x64 tile)", "depleted": "DEPLETED LOOKS"}
    for name, cat, frames, anchor, fps, note in props:
        a = np.concatenate([fr.img() for fr in frames[:6]], axis=1) if cat != "effects" or name != "rain" else frames[0].img()
        cells.append((name + (" x%d" % len(frames) if len(frames) > 1 else ""), cats[cat], im(a)))
    # lay out by section
    sections = []
    for title, sec, img in cells:
        if not sections or sections[-1][0] != sec:
            sections.append((sec, []))
        sections[-1][1].append((title, img))
    pad, lab = 10, 14
    y = 8
    placed = []
    for sec, items in sections:
        placed.append(("H", sec, 8, y))
        y += 22
        x, rowh = 8, 0
        for title, img in items:
            w, h = img.width * S, img.height * S
            cw = max(w, 12 * 5 if title else w)
            if x + cw > W - 8:
                x, y, rowh = 8, y + rowh + lab + pad, 0
            placed.append(("I", (title, img), x, y))
            x += cw + pad
            rowh = max(rowh, h)
        y += rowh + lab + pad + 8
    sheet = Image.new("RGBA", (W, y + 8), (58, 66, 62, 255))
    d = ImageDraw.Draw(sheet)
    for kind, payload, x, yy in placed:
        if kind == "H":
            d.text((x, yy), payload, fill=(236, 226, 190), font=font)
        else:
            title, img = payload
            big = img.resize((img.width * S, img.height * S), Image.NEAREST)
            d.rectangle([x - 1, yy - 1, x + big.width, yy + big.height], fill=(84, 96, 90))
            sheet.alpha_composite(big, (x, yy))
            d.text((x, yy + big.height + 2), title, fill=(210, 214, 200), font=font)
    path = os.path.join(ROOT, "art/kit-preview.png")
    sheet.convert("RGB").save(path)


if __name__ == "__main__":
    main()
