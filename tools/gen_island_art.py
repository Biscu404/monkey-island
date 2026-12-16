"""Paints the island's pixel art and writes it into the Godot project.

Run from the project folder:  python tools/gen_island_art.py
Needs Python 3 with numpy and Pillow (pip install numpy pillow).

Writes:
  art/ground.png   sand, grass, water, forest floor, baked shadows
  art/trunks.png   every tree trunk (drawn per tree, y-sorted with players)
  art/canopy.png   the leaf roof, drawn above everything
  art/palm.png     one palm sprite (base at PALM_ANCHOR)
  scripts/forest.gd  tree list for the game (world positions + trunk regions)

One art pixel = 2 world units. The texture covers world -800..800 on both axes.
The island outline, wreck, spring, spawn and palm spots come from scripts/tune.gd
and scripts/art.gd, so keep the constants below in step with them.
"""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N = 800                       # texture size in art pixels
UNIT = 2.0                    # world units per art pixel
HALF = N * UNIT / 2           # 800 world units

# --- keep in step with tune.gd ---
ISLAND_RADIUS = 560.0
WRECK_POS = (-290, 190)
SPAWN_POS = (-200, 250)
SPRING_POS = (180, -150)
PALMS = [(-90, -330), (250, -320), (390, 80), (70, 310), (-390, -120)]

rng = np.random.default_rng(7)
YY, XX = np.mgrid[0:N, 0:N].astype(np.float32)
WX, WY = XX * UNIT - HALF + 1, YY * UNIT - HALF + 1          # world coords of each pixel
BAYER = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + 0.5) / 16.0
BAY = np.tile(BAYER, (N // 4, N // 4))


def w2p(x, y):
    return (x + HALF) / UNIT, (y + HALF) / UNIT


def island_r(a):
    return ISLAND_RADIUS + 18 * np.sin(3 * a) + 12 * np.sin(5 * a + 1) + 8 * np.sin(7 * a + 2)


def vnoise(cell, seed):
    r = np.random.default_rng(seed)
    g = r.random((N // cell + 2, N // cell + 2)).astype(np.float32)
    fy, fx = YY / cell, XX / cell
    y0, x0 = fy.astype(int), fx.astype(int)
    ty, tx = fy - y0, fx - x0
    ty, tx = ty * ty * (3 - 2 * ty), tx * tx * (3 - 2 * tx)
    a = g[y0, x0] * (1 - tx) + g[y0, x0 + 1] * tx
    b = g[y0 + 1, x0] * (1 - tx) + g[y0 + 1, x0 + 1] * tx
    return a * (1 - ty) + b * ty


def fbm(cell, seed, octaves=3):
    t, amp, s = 0, 1, 0
    for i in range(octaves):
        t = t + amp * vnoise(max(1, cell >> i), seed + i)
        s += amp
        amp *= .5
    return t / s


def pick(pal, v, dith=1.0, bay=None):
    pal = np.array(pal, np.float32)
    b = BAY if bay is None else bay
    i = np.floor(np.clip(v, 0, 1) * (len(pal) - 1) + (b - 0.5) * dith + 0.5).astype(int)
    return pal[np.clip(i, 0, len(pal) - 1)]


GRASS = [(58, 80, 48), (74, 98, 56), (92, 116, 64), (110, 130, 74), (128, 142, 86)]
SAND = [(176, 158, 118), (192, 174, 132), (206, 189, 146), (216, 201, 160), (226, 213, 176)]
WET = [(140, 128, 98), (154, 141, 108), (166, 152, 116)]
WATER = [(42, 74, 86), (50, 88, 98), (60, 104, 108), (76, 122, 118), (100, 142, 130), (128, 160, 140)]
CANOPIES = [
    [(22, 36, 30), (32, 52, 38), (44, 68, 44), (60, 86, 52), (82, 106, 62), (108, 126, 74)],
    [(24, 38, 28), (36, 56, 34), (50, 72, 40), (68, 90, 48), (92, 110, 58), (118, 130, 70)],
    [(20, 34, 34), (28, 48, 42), (40, 62, 50), (54, 80, 58), (74, 98, 68), (98, 116, 80)],
]
TRUNK = [(46, 36, 30), (64, 50, 38), (84, 66, 48), (102, 82, 60)]
PALM_LEAF = [(34, 52, 34), (48, 70, 40), (66, 90, 48), (88, 108, 58)]

# ---------------------------------------------------------------- island shape
ang = np.arctan2(WY, WX)
dist = np.sqrt(WX * WX + WY * WY)
R = island_r(ang)
d_edge = dist - R                      # >0 water, <0 land (world units)
rel = dist / R

# forest field (world units): >0 inside the forest
clearings = [(SPRING_POS, 120), (WRECK_POS, 200), (SPAWN_POS, 150)] + [(p, 85) for p in PALMS]
ff = 0.72 * R + 40 * (fbm(40, 5) - .5) - dist
for (cx, cy), cr in clearings:
    dc = np.sqrt((WX - cx) ** 2 + (WY - cy) ** 2) - cr + 25 * (vnoise(12, 6) - .5)
    ff = np.minimum(ff, dc)

# ---------------------------------------------------------------- ground
ground = np.zeros((N, N, 3), np.float32)
sv = 0.55 + 0.2 * (fbm(24, 10) - .5) + 0.15 * (vnoise(3, 11) - .5)
sv += 0.08 * np.sin(YY * 0.9 + XX * 0.3 + 3 * np.sin(XX / 17) + 12 * vnoise(20, 12))
sv -= 0.25 * np.clip((d_edge + 44) / 44, 0, 1)
ground[:] = pick(SAND, sv)
wet = (d_edge > -14) & (d_edge <= 0)
ground[wet] = pick(WET, 0.5 + 0.5 * (vnoise(4, 13) - .5) - 0.3 * (d_edge + 14) / 14)[wet]
water = d_edge > 0
wv = 1 - np.clip(d_edge / 220, 0, 1) + 0.18 * (fbm(14, 20) - .5)
wv += 0.06 * np.sin(XX / 6 + YY / 2.3 + 4 * vnoise(16, 21))
ground[water] = pick(WATER, wv, 1.2)[water]
crest = (np.sin(dist * 0.28 - 2 * np.sin(ang * 9) + 5 * vnoise(18, 22)) > 0.93) & (vnoise(6, 23) > .55) & water & (d_edge > 16)
ground[crest] = ground[crest] * 0.6 + np.array([170, 186, 170]) * 0.4
foam = (np.abs(d_edge - 3 - 2.4 * np.sin(ang * 140 + 3 * vnoise(10, 24))) < 2.2) & (vnoise(3, 25) > .2)
ground[foam] = (214, 214, 196)
foam2 = (np.abs(d_edge - 16 - 4 * np.sin(ang * 60) - 6 * vnoise(12, 26)) < 1.4) & (vnoise(4, 27) > .45)
ground[foam2] = ground[foam2] * 0.45 + np.array([196, 204, 188]) * 0.55
glint = water & (rng.random((N, N)) > .997) & (d_edge > 8)
ground[glint] = (190, 200, 186)

# grass inside the beach, with a ragged edge
grass_edge = 0.80 + 0.03 * (vnoise(6, 30) - .5) + 0.012 * (vnoise(2, 31) - .5)
gmask = rel < grass_edge
forestness = np.clip(ff / 120, 0, 1)
gv = 0.62 + 0.45 * (fbm(20, 32) - .5) + 0.2 * (vnoise(2, 33) - .5) - 0.55 * forestness
ground[gmask] = pick(GRASS, gv, 1.2)[gmask]
tr = gmask & (rel > grass_edge - 0.012) & (BAY > .5)
ground[tr] = ground[tr] * 0.5 + pick(SAND, sv)[tr] * 0.5

shadow = np.zeros((N, N), np.float32)


def stamp(layer, y, x, col, a=1.0):
    if 0 <= y < N and 0 <= x < N:
        layer[y, x, :3] = col
        layer[y, x, 3] = a


# ---------------------------------------------------------------- trees
canopy = np.zeros((N, N, 4), np.float32)
trunks = np.zeros((N, N, 4), np.float32)
deco = np.zeros((N, N, 4), np.float32)     # baked ground details (ferns, rocks...)

KEEP_CLEAR = [((px, py - 56), 40) for px, py in PALMS] + [(SPRING_POS, 70), (WRECK_POS, 120), (SPAWN_POS, 40)]
trees = []
tries = 0
while tries < 60000:
    tries += 1
    x, y = rng.uniform(0, N), rng.uniform(0, N)
    r = rng.uniform(56, 74)
    iy, ix = int(y), int(x)
    if ff[iy, ix] < r * UNIT * 0.45:
        continue
    if any((x - tx) ** 2 + (y - ty) ** 2 < (0.36 * (r + tr_)) ** 2 for tx, ty, tr_, *_ in trees):
        continue
    # keep leaves off the palms, the spring and the wreck so they stay visible
    wx, wy = x * UNIT - HALF, y * UNIT - HALF
    if any(math.hypot(wx - kx, wy - ky) < r * UNIT + kr for (kx, ky), kr in KEEP_CLEAR):
        continue
    trees.append((x, y, r, int(rng.integers(0, 3)), int(rng.integers(0, 1 << 30))))
print("trees:", len(trees))

deep = ff > 70 + 20 * (vnoise(5, 60) - .5)
under = pick(CANOPIES[0][:3], 0.45 + 0.5 * (vnoise(3, 61) - .5) + 0.3 * (vnoise(8, 62) - .5))
canopy[deep, :3] = under[deep]
canopy[deep, 3] = 1

leafn, leafn2 = vnoise(2, 40), vnoise(3, 41)
tree_out = []
for tx, ty, r, pal, seed in sorted(trees, key=lambda t: t[1]):
    rr = np.random.default_rng(seed)
    blobs = [(tx, ty, r * 0.5)]
    for k in range(10):
        a = rr.uniform(0, 2 * np.pi); dd = rr.uniform(.25, .45) * r
        blobs.append((tx + math.cos(a) * dd, ty + math.sin(a) * dd * 0.85, r * rr.uniform(.3, .42)))
    for k in range(22):
        a = k / 22 * 2 * np.pi + rr.uniform(-.1, .1); dd = rr.uniform(.6, .78) * r
        blobs.append((tx + math.cos(a) * dd, ty + math.sin(a) * dd * 0.85, r * rr.uniform(.14, .24)))
    x0, x1 = max(int(tx - r - 2), 0), min(int(tx + r + 3), N)
    y0, y1 = max(int(ty - r - 2), 0), min(int(ty + r + 3), N)
    sy, sx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
    best = np.full(sx.shape, -1.0, np.float32)
    light = np.zeros_like(best)
    for bx, by, br in blobs:
        dx, dy = (sx - bx) / br, (sy - by) / br
        h = 1 - np.sqrt(dx * dx + dy * dy)
        l = 0.55 + 0.4 * (-dx * 0.7 - dy * 0.9) + 0.25 * h
        upd = h > best
        best = np.where(upd, h, best)
        light = np.where(upd, l, light)
    inside = best > 0
    # cast shadow down-right
    sy0, sx0 = y0 + 7, x0 + 6
    hs, ws = min(N, sy0 + inside.shape[0]) - sy0, min(N, sx0 + inside.shape[1]) - sx0
    shadow[sy0:sy0 + hs, sx0:sx0 + ws] = np.maximum(shadow[sy0:sy0 + hs, sx0:sx0 + ws], inside[:hs, :ws])
    # leaves
    v = light + 0.32 * (leafn[y0:y1, x0:x1] - .5) + 0.18 * (leafn2[y0:y1, x0:x1] - .5)
    v = np.where(best < 0.12, v - 0.35, v)
    v = v - 0.25 * np.clip((sy - ty) / r, 0, 1)
    col = pick(CANOPIES[pal], v, 1.0, BAY[y0:y1, x0:x1])
    canopy[y0:y1, x0:x1, :3][inside] = col[inside]
    canopy[y0:y1, x0:x1, 3][inside] = 1
    # trunk: solid most of the way, fades near the top (it rises past the camera)
    tw = int(r / 10)
    tb = int(ty + r * 0.95)
    th_ = int(r * 0.75)
    t0 = tb - th_
    for yy in range(t0, tb):
        if not 0 <= yy < N:
            continue
        t = (yy - t0) / th_
        w = int(tw + (1 - t) * 3) if yy < tb - 4 else tw + (yy - (tb - 4))
        fade = np.clip((t - 0.08) / 0.32, 0, 1)
        for xx in range(int(tx) - w, int(tx) + w + 1):
            if not 0 <= xx < N or BAY[yy, xx] > fade:
                continue
            c = TRUNK[2] if xx < tx else TRUNK[1]
            if xx <= int(tx) - w + 1: c = TRUNK[3]
            if xx >= int(tx) + w - 1: c = TRUNK[0]
            if (xx - int(tx)) in (-2, 1, 3) and (yy + xx * 5) % 9 > 2:
                c = TRUNK[0] if xx > tx else TRUNK[1]
            stamp(trunks, yy, xx, c)
    brr = np.random.default_rng(seed + 5)
    for k in range(5):
        ra = np.pi * (0.1 + 0.8 * k / 4)
        L = tw * 2.2 + brr.uniform(0, 4)
        for i in range(int(L)):
            stamp(trunks, int(tb - 2 + math.sin(ra) * i * 0.35), int(tx + math.cos(ra) * i * 1.4), TRUNK[1] if i % 3 else TRUNK[0])
    for yy in range(tb, tb + 5):
        for xx in range(int(tx) - tw - 6, int(tx) + tw + 9):
            if 0 <= yy < N and 0 <= xx < N:
                shadow[yy, xx] = max(shadow[yy, xx], .8)
    rx0, ry0 = int(tx) - tw - 12, t0 - 1
    rx1, ry1 = int(tx) + tw + 14, tb + 6
    base_w = ((tx * UNIT) - HALF, (tb * UNIT) - HALF)
    tree_out.append((base_w, (rx0, ry0, rx1 - rx0, ry1 - ry0)))


# ---------------------------------------------------------------- palm sprite
PALM_W, PALM_H = 64, 64
PALM_ANCHOR = (32, 58)
palm_img = np.zeros((PALM_H, PALM_W, 4), np.float32)
height, lean = 30, 6
pts = [(PALM_ANCHOR[0] + lean * (i / height) ** 2, PALM_ANCHOR[1] - i) for i in range(height)]
for i, (px, py) in enumerate(pts):
    band = TRUNK[1] if (i // 3) % 2 else TRUNK[2]
    for dx in (-1, 0, 1):
        c = TRUNK[3] if dx == -1 else (TRUNK[0] if dx == 1 else band)
        stamp_y, stamp_x = int(py), int(px + dx)
        if 0 <= stamp_y < PALM_H and 0 <= stamp_x < PALM_W:
            palm_img[stamp_y, stamp_x] = (*c, 1)
cx, cy = pts[-1]
prr = np.random.default_rng(3)
palm_shadow = []
for k in range(8):
    a = k / 8 * 2 * np.pi + prr.uniform(-.2, .2)
    L = prr.uniform(13, 18)
    for s in range(int(L * 2)):
        t = s / (L * 2)
        fx = cx + math.cos(a) * L * t
        fy = cy + math.sin(a) * L * t * 0.75 + 7 * t * t
        wdt = 2.2 * (1 - t) + 0.6
        for o in np.arange(-wdt, wdt + 0.1, 0.7):
            px = int(fx - math.sin(a) * o); py = int(fy + math.cos(a) * o * 0.75)
            shade = 3 if o < -wdt * 0.3 else (1 if o > wdt * 0.4 else 2)
            if (s + int(o * 3)) % 5 == 0:
                shade = max(shade - 1, 0)
            if 0 <= py < PALM_H and 0 <= px < PALM_W:
                palm_img[py, px] = (*PALM_LEAF[shade], 1)
            palm_shadow.append((px - PALM_ANCHOR[0] + 14 + height * 0.5, py - PALM_ANCHOR[1] + height * 0.95))
for i in range(height):
    palm_shadow.append((i * 0.9 + 2, i * 0.25))
for wx, wy in PALMS:
    bx, by = w2p(wx, wy)
    for ox, oy in palm_shadow:
        x, y = int(bx + ox), int(by + oy)
        if 0 <= y < N and 0 <= x < N:
            shadow[y, x] = max(shadow[y, x], .9)

# ---------------------------------------------------------------- ground details
def tuft(x, y, pal, n=5, h=4):
    for k in range(n):
        a = -np.pi / 2 + (k - (n - 1) / 2) * 0.45
        for s in range(h):
            stamp(deco, int(y + math.sin(a) * s), int(x + math.cos(a) * s), pal[min(s, len(pal) - 1)])


for _ in range(2600):
    x, y = rng.uniform(0, N), rng.uniform(0, N)
    iy, ix = int(y), int(x)
    if ff[iy, ix] > 0:
        tuft(x, y, [GRASS[1], GRASS[2], GRASS[3]], 5, int(rng.integers(3, 6)))
    elif gmask[iy, ix] and rng.random() < .35:
        tuft(x, y, [GRASS[0], GRASS[2], GRASS[3]], 3, 3)
    elif (not gmask[iy, ix]) and d_edge[iy, ix] < -30 and rng.random() < .02:
        tuft(x, y, [GRASS[1], GRASS[2], GRASS[3]], 3, 3)
for _ in range(260):
    x, y = int(rng.uniform(0, N)), int(rng.uniform(0, N))
    if gmask[y, x] and ff[y, x] < 0:
        stamp(deco, y, x, (176, 168, 120) if rng.random() < .6 else (150, 130, 150))


def rock(cx, cy, rx, ry, seed):
    rr = np.random.default_rng(seed)
    ROCK = [(78, 76, 72), (100, 98, 90), (124, 120, 108), (148, 142, 126)]
    for y in range(int(cy - ry), int(cy + ry) + 1):
        for x in range(int(cx - rx), int(cx + rx) + 1):
            dx, dy = (x - cx) / rx, (y - cy) / ry
            if 1 - (dx * dx + dy * dy) > 0:
                l = 0.5 - 0.5 * dx - 0.4 * dy + 0.2 * rr.random()
                stamp(deco, y, x, ROCK[int(np.clip(l * 3.5, 0, 3))])
    for y in range(int(cy), int(cy + ry) + 3):
        for x in range(int(cx - rx) + 2, int(cx + rx) + 4):
            if 0 <= y < N and 0 <= x < N:
                shadow[y, x] = max(shadow[y, x], .7)


k = 0
while k < 40:
    x, y = rng.uniform(0, N), rng.uniform(0, N)
    iy, ix = int(y), int(x)
    if -70 < d_edge[iy, ix] < -16 and ff[iy, ix] < 0:
        if rng.random() < .4:
            rock(x, y, rng.uniform(3, 6), rng.uniform(2, 4), k)
        else:
            stamp(deco, iy, ix, (214, 196, 180)); stamp(deco, iy, ix + 1, (190, 166, 150))
        k += 1
for k in range(6):   # driftwood
    while True:
        x, y = rng.uniform(0, N), rng.uniform(0, N)
        if -40 < d_edge[int(y), int(x)] < -20:
            break
    for i in range(int(rng.uniform(10, 18))):
        stamp(deco, int(y + i // 5), int(x + i), TRUNK[2]); stamp(deco, int(y + 1 + i // 5), int(x + i), TRUNK[0])

# ---------------------------------------------------------------- composite ground
img = ground
img = img * (1 - deco[..., 3:4]) + deco[..., :3] * deco[..., 3:4]
sh = shadow[..., None]
img = img * (1 - 0.38 * sh) + np.array([20, 34, 40]) * 0.38 * sh * 0.35
roof = (canopy[..., 3] > 0)[..., None]
img = np.where(roof, img * 0.78 + np.array([10, 18, 22]) * 0.22 * 0.4, img)


def save_rgba(arr, path):
    a = np.clip(arr, 0, 255).astype(np.uint8)
    Image.fromarray(a, "RGBA" if a.shape[2] == 4 else "RGB").save(path)


os.makedirs(os.path.join(ROOT, "art"), exist_ok=True)
save_rgba(img, os.path.join(ROOT, "art", "ground.png"))
for arr, name in ((trunks, "trunks"), (canopy, "canopy"), (palm_img, "palm")):
    out = arr.copy()
    out[..., 3] *= 255
    save_rgba(out, os.path.join(ROOT, "art", name + ".png"))

with open(os.path.join(ROOT, "scripts", "forest.gd"), "w") as f:
    f.write("extends RefCounted\n## Made by tools/gen_island_art.py. Do not edit by hand: change the script and run it again.\n\n")
    f.write("const UNIT := %.1f          # world units per art pixel\n" % UNIT)
    f.write("const ORIGIN := Vector2(%d, %d)   # world position of art pixel (0, 0)\n" % (-HALF, -HALF))
    f.write("const PALM_ANCHOR := Vector2(%d, %d)\n" % PALM_ANCHOR)
    f.write("# [world position of the trunk base, trunk region in art/trunks.png]\n")
    f.write("const TREES := [\n")
    for (bx, by), (x, y, w, h) in tree_out:
        f.write("\t[Vector2(%.0f, %.0f), Rect2(%d, %d, %d, %d)],\n" % (bx, by, x, y, w, h))
    f.write("]\n")
print("wrote art/ and scripts/forest.gd")
