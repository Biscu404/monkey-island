"""Design sheets for the sunnier island art: tree crowns, palm variants, palette before/after.

Run:  python tools/tree_sheet.py [out_dir]
Writes review PNGs (nothing in the game changes). Needs numpy and Pillow.
"""
import colorsys, math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1] if len(sys.argv) > 1 else "/mnt/project-files/art-review"
os.makedirs(OUT, exist_ok=True)
FONT = ImageFont.load_default(size=15)
BIG = ImageFont.load_default(size=20)


# ------------------------------------------------------------------ colours
def hsv(h, s, v):
    r, g, b = colorsys.hsv_to_rgb((h % 360) / 360, min(max(s, 0), 1), min(max(v, 0), 1))
    return (int(r * 255 + .5), int(g * 255 + .5), int(b * 255 + .5))


def ramp(h, s, v, n=4):
    """Dark->light ramp with hue shift: shadows go bluer, lights go yellower."""
    out = []
    for i in range(n):
        t = i / (n - 1)                     # 0 shadow .. 1 highlight
        out.append(hsv(h + (t - .45) * 26, s + (.5 - t) * .14, v * (.52 + .62 * t)))
    return out


# kind: (name, hue, sat, val)
KINDS = {
    "meadow":   ("Broadleaf",     103, .60, .70),
    "umbrella": ("Umbrella",       74, .62, .80),
    "giant":    ("Rainforest",    138, .56, .52),
    "fig":      ("Fig",            90, .66, .60),
    "feather":  ("Feathery",      118, .56, .72),
    "gum":      ("Blue gum",      152, .30, .64),
}
OUTLINE_K = .30     # outline = ramp[0] * this brightness


def old_new_swatches():
    old = {
        "Grass": [(58, 80, 48), (74, 98, 56), (92, 116, 64), (110, 130, 74), (128, 142, 86)],
        "Canopy": [(22, 36, 30), (32, 52, 38), (44, 68, 44), (60, 86, 52), (82, 106, 62), (108, 126, 74)],
        "Sand": [(176, 158, 118), (192, 174, 132), (206, 189, 146), (216, 201, 160), (226, 213, 176)],
        "Water": [(42, 74, 86), (50, 88, 98), (60, 104, 108), (76, 122, 118), (100, 142, 130), (128, 160, 140)],
    }
    new = {}
    for k, pal in old.items():
        o = []
        for (r, g, b) in pal:
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            h *= 360
            if k == "Grass":
                h, s, v = h - 5, s * 1.38 + .03, v * 1.14
            elif k == "Canopy":
                h, s, v = h - 4, s * 1.30, v * 1.16
            elif k == "Sand":
                h, s, v = h + 1, s * 1.22, v * 1.07
            else:
                h, s, v = h + 6, s * 1.35, v * 1.18
            o.append(hsv(h, s, v))
        new[k] = [tuple(int((a + b) / 2 + .5) for a, b in zip(x, y)) for x, y in zip(pal, o)]
    return old, new


OLD, NEW = old_new_swatches()


# ------------------------------------------------------------------ crown shapes
def lobes_for(kind, rr, r):
    """List of (cx, cy, rx, ry, rot, tone_offset, z). Coordinates relative to the crown centre."""
    L = []
    def add(cx, cy, rx, ry, rot=0.0, tone=0.0, z=0.0):
        L.append((cx, cy, rx, ry, rot, tone, z))
    if kind == "meadow":
        add(0, 0, .52 * r, .50 * r, 0, .05, .1)
        n = 7
        for k in range(n):
            a = k / n * 2 * math.pi + rr.uniform(-.15, .15)
            d = rr.uniform(.50, .60) * r
            s = rr.uniform(.40, .48) * r
            add(math.cos(a) * d, math.sin(a) * d * .94, s, s * rr.uniform(.9, 1.0), 0, rr.uniform(-.06, .06))
    elif kind == "umbrella":
        n = 9
        for k in range(n):
            a = k / n * 2 * math.pi + rr.uniform(-.1, .1)
            d = rr.uniform(.50, .62) * r
            add(math.cos(a) * d * 1.12, math.sin(a) * d * .72, rr.uniform(.34, .44) * r, rr.uniform(.28, .36) * r, a, rr.uniform(-.05, .05))
        add(0, 0, .6 * r, .42 * r, 0, .08, .1)
    elif kind == "giant":
        for k in range(5):
            a = k / 5 * 2 * math.pi + rr.uniform(-.2, .2)
            d = rr.uniform(.42, .52) * r
            s = rr.uniform(.50, .58) * r
            add(math.cos(a) * d, math.sin(a) * d, s, s * rr.uniform(.9, 1), 0, rr.uniform(-.07, .07))
        for k in range(4):
            a = rr.uniform(0, 2 * math.pi)
            add(math.cos(a) * .72 * r, math.sin(a) * .72 * r, rr.uniform(.22, .28) * r, rr.uniform(.2, .26) * r, 0, -.03)
        add(0, 0, .45 * r, .45 * r, 0, .08, .1)
    elif kind == "fig":
        rot = rr.uniform(0, math.pi)
        add(0, 0, .70 * r, .52 * r, rot, .06, .1)
        for k in range(6):
            a = rot + (k / 6) * 2 * math.pi + rr.uniform(-.3, .3)
            ex, ey = math.cos(a) * .74 * r, math.sin(a) * .56 * r
            ca, sa = math.cos(rot), math.sin(rot)
            add(ex * ca - ey * sa, ex * sa + ey * ca, rr.uniform(.26, .36) * r, rr.uniform(.24, .32) * r, 0, rr.uniform(-.05, .05))
    elif kind in ("feather", "gum"):
        n = 10 if kind == "feather" else 8
        off = rr.uniform(0, 6.28)
        for k in range(n):
            a = off + k / n * 2 * math.pi + rr.uniform(-.1, .1)
            ln = rr.uniform(.85, 1.0) * r
            wd = (.31 if kind == "feather" else .27) * r * rr.uniform(.9, 1.1)
            cx, cy = math.cos(a) * ln * .5, math.sin(a) * ln * .5
            add(cx, cy, ln * .55, wd, a, rr.uniform(-.06, .06) + (.05 if kind == "feather" else 0))
            if kind == "gum":      # drooping clumps at the tips
                add(math.cos(a) * ln * .85, math.sin(a) * ln * .85, .22 * r, .20 * r, 0, -.04)
        add(0, 0, .30 * r, .30 * r, 0, .1, .2)
    return L


def crown(kind, seed, r, tint=(0, 0, 0)):
    """Render one crown to an RGBA array. tint = (hue shift, sat mult-1, val mult-1) for this tree."""
    rr = np.random.default_rng(seed)
    name, h, s, v = KINDS[kind]
    pal = ramp(h + tint[0], s * .94 * (1 + tint[1]), v * .95 * (1 + tint[2]))
    pal = np.array(pal, np.float32)
    outl = pal[0] * OUTLINE_K
    size = int(r * 2.6)
    c = size / 2
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    best = np.full((size, size), -9.0, np.float32)
    shade = np.zeros((size, size), np.float32)
    owner = np.full((size, size), -1, np.int32)
    lx, ly, lz = -.55, -.62, .56
    lobes = lobes_for(kind, rr, r)
    for i, (cx, cy, rx, ry, rot, tone, z) in enumerate(lobes):
        dx, dy = xx - (c + cx), yy - (c + cy)
        ca, sa = math.cos(rot), math.sin(rot)
        u, w = (dx * ca + dy * sa) / rx, (-dx * sa + dy * ca) / ry
        d2 = u * u + w * w
        hgt = np.sqrt(np.clip(1 - d2, 0, None))
        # normal in lobe space rotated back to screen space
        nx_l, ny_l = u * .9, w * .9
        nx, ny = nx_l * ca - ny_l * sa, nx_l * sa + ny_l * ca
        light = .5 + .55 * (-(nx * lx + ny * ly)) * 0.9 + .30 * (hgt - .5) + tone
        score = np.where(d2 < 1, hgt + z, -9)
        upd = score > best
        best = np.where(upd, score, best)
        shade = np.where(upd, light, shade)
        owner = np.where(upd, i, owner)
    inside = best > -5
    # ragged edge: 1px jitter on the silhouette
    j = rr.random((size, size)) < .10
    edge = inside & ~(np.roll(inside, 1, 0) & np.roll(inside, -1, 0) & np.roll(inside, 1, 1) & np.roll(inside, -1, 1))
    inside = inside & ~(edge & j)
    # few leaf-fleck details (kept small and rare)
    fl = rr.random((size, size))
    shade = shade + np.where(fl < .02, .22, 0) - np.where(fl > .985, .22, 0)
    # darker toward the lower right of the whole crown (global form light)
    shade = shade - .10 * np.clip(((xx - c) * .5 + (yy - c) * .6) / r, -1, 1)
    # quantise into the 4 tones: hard steps, no dither
    idx = np.clip(np.floor(shade * 4.0 + .15), 0, 3).astype(int)
    img = np.zeros((size, size, 4), np.float32)
    img[..., :3] = pal[idx]
    # seams: where a pixel's neighbour (above/left) belongs to a higher lobe, darken as a crease
    seam = np.zeros_like(inside)
    for sh in ((1, 0), (0, 1)):
        o2 = np.roll(owner, sh, (0, 1))
        b2 = np.roll(best, sh, (0, 1))
        seam |= (o2 != owner) & (b2 > best) & inside & (best < .55)
    img[seam, :3] = pal[0] * .78
    # outline: silhouette pixels next to empty space (4-neighbour)
    out_ring = inside & ~(np.roll(inside, 1, 0) & np.roll(inside, -1, 0) & np.roll(inside, 1, 1) & np.roll(inside, -1, 1))
    img[out_ring, :3] = outl
    img[..., 3] = np.where(inside, 255, 0)
    return img.astype(np.uint8)


def paste(canvas, spr, cx, cy):
    """Alpha paste (nearest) centred at cx, cy. canvas is HxWx3 uint8."""
    h, w = spr.shape[:2]
    x0, y0 = int(cx - w / 2), int(cy - h / 2)
    xs, ys = max(x0, 0), max(y0, 0)
    xe, ye = min(x0 + w, canvas.shape[1]), min(y0 + h, canvas.shape[0])
    if xs >= xe or ys >= ye:
        return
    s = spr[ys - y0:ye - y0, xs - x0:xe - x0]
    a = (s[..., 3:4] > 0)
    region = canvas[ys:ye, xs:xe]
    region[:] = np.where(a, s[..., :3], region)


def shadow_on(canvas, spr, cx, cy, dx=7, dy=6, k=.30):
    h, w = spr.shape[:2]
    x0, y0 = int(cx - w / 2) + dx, int(cy - h / 2) + dy
    xs, ys = max(x0, 0), max(y0, 0)
    xe, ye = min(x0 + w, canvas.shape[1]), min(y0 + h, canvas.shape[0])
    if xs >= xe or ys >= ye:
        return
    s = spr[ys - y0:ye - y0, xs - x0:xe - x0]
    a = (s[..., 3:4] > 0)
    region = canvas[ys:ye, xs:xe].astype(np.float32)
    dark = region * (1 - k) + np.array([10, 30, 40], np.float32) * k
    canvas[ys:ye, xs:xe] = np.where(a, dark, region).astype(np.uint8)


def up(arr, k):
    return np.kron(arr, np.ones((k, k) + (1,) * (arr.ndim - 2), arr.dtype)) if k > 1 else arr


# ------------------------------------------------------------------ palm sprite (same design as the game's palm, new colours + variants)
def palm(seed, height=30, lean=6, nfr=8, flen=(13, 18), hue=100, sat=.60, val=.62, droop=7, W=64):
    H = 64
    img = np.zeros((H, W, 4), np.uint8)
    leaf = ramp(hue, sat * .94, val * .95)
    trunk = [hsv(24, .50, .30), hsv(26, .45, .42), hsv(30, .42, .55), hsv(34, .38, .68)]
    ax, ay = W // 2, 58
    pts = [(ax + lean * (i / height) ** 2, ay - i) for i in range(height)]
    for i, (px, py) in enumerate(pts):
        band = trunk[1] if (i // 3) % 2 else trunk[2]
        for dx in (-1, 0, 1):
            c = trunk[3] if dx == -1 else (trunk[0] if dx == 1 else band)
            y, x = int(py), int(px + dx)
            if 0 <= y < H and 0 <= x < W:
                img[y, x] = (*c, 255)
    cx, cy = pts[-1]
    prr = np.random.default_rng(seed)
    for k in range(nfr):
        a = k / nfr * 2 * np.pi + prr.uniform(-.2, .2)
        L = prr.uniform(*flen)
        for s_ in range(int(L * 2)):
            t = s_ / (L * 2)
            fx = cx + math.cos(a) * L * t
            fy = cy + math.sin(a) * L * t * .75 + droop * t * t
            wdt = 2.2 * (1 - t) + .6
            for o in np.arange(-wdt, wdt + .1, .7):
                px = int(fx - math.sin(a) * o)
                py = int(fy + math.cos(a) * o * .75)
                shade = 3 if o < -wdt * .3 else (1 if o > wdt * .4 else 2)
                if (s_ + int(o * 3)) % 5 == 0:
                    shade = max(shade - 1, 0)
                if 0 <= py < H and 0 <= px < W:
                    img[py, px] = (*leaf[shade], 255)
    return img


# ------------------------------------------------------------------ sheet 1: palette before / after
def label(img, xy, text, font=FONT, fill=(30, 30, 30)):
    ImageDraw.Draw(img).text(xy, text, font=font, fill=fill)


def sheet_palette():
    W, Hh = 1100, 560
    img = Image.new("RGB", (W, Hh), (236, 232, 222))
    label(img, (20, 12), "Palette: now (left)  vs  a step sunnier (right)", BIG)
    y = 56
    for k in OLD:
        label(img, (20, y + 10), k)
        for col, pal in ((130, OLD[k]), (610, NEW[k])):
            for i, c in enumerate(pal):
                ImageDraw.Draw(img).rectangle([col + i * 58, y, col + i * 58 + 54, y + 50], fill=c)
        y += 66
    label(img, (130, y + 4), "NOW: dull, grey-olive, like sun behind clouds")
    label(img, (610, y + 4), "NEW: warmer lights, bluer shadows, more colour")
    return img


# ------------------------------------------------------------------ sheet 2: tree designs
def sheet_trees(r=58, scale=3):
    kinds = list(KINDS)
    cell = int(r * 2.5)
    tints = [(0, 0, 0), (5, .06, .06), (-5, -.05, -.07)]
    W, Hh = cell * len(kinds), cell * 3 + 20
    can = np.zeros((Hh, W, 3), np.uint8)
    ground = np.array(NEW["Grass"][1], np.uint8)
    can[:] = ground
    for ci, kd in enumerate(kinds):
        for ri, t in enumerate(tints):
            spr = crown(kd, 11 + ci * 7 + ri * 3, r * (1 - .1 * ri), t)
            cx, cy = ci * cell + cell / 2, ri * cell + cell / 2 + 10
            shadow_on(can, spr, cx, cy)
            paste(can, spr, cx, cy)
    img = Image.fromarray(up(can, scale))
    d = ImageDraw.Draw(img)
    for ci, kd in enumerate(kinds):
        d.text((ci * cell * scale + 8, 4), KINDS[kd][0], font=FONT, fill=(250, 250, 240), stroke_width=2, stroke_fill=(20, 30, 20))
    return img


# ------------------------------------------------------------------ sheet 3: palms
def sheet_palms(scale=5):
    var = [
        ("Tall lean", dict(height=30, lean=6, nfr=8, hue=100, sat=.62, val=.62)),
        ("Short bushy", dict(height=20, lean=3, nfr=10, flen=(11, 15), hue=84, sat=.68, val=.70, droop=5)),
        ("Tall, strong lean", dict(height=34, lean=-11, nfr=7, flen=(15, 20), hue=128, sat=.54, val=.60, droop=9)),
        ("Young, upright", dict(height=24, lean=1, nfr=6, flen=(12, 16), hue=92, sat=.70, val=.76, droop=3)),
    ]
    W = 64
    can = np.zeros((72, W * len(var), 3), np.uint8)
    can[:] = NEW["Sand"][2]
    for i, (nm, kw) in enumerate(var):
        spr = palm(5 + i, **kw)
        for k in range(int(kw["height"] * .9)):
            x, y = int(W * i + W / 2 + 4 + k * .9), int(58 + k * .25)
            if 0 <= y < 72 and x < can.shape[1]:
                can[y, x] = np.array(NEW["Sand"][0])
        pad = np.zeros((72, W, 4), np.uint8)
        pad[:64] = spr
        paste(can, pad, W * i + W / 2, 36)
    img = Image.fromarray(up(can, scale))
    d = ImageDraw.Draw(img)
    for i, (nm, _) in enumerate(var):
        d.text((i * W * scale + 8, 4), nm, font=FONT, fill=(40, 30, 20))
    return img


# ------------------------------------------------------------------ sheet 4: forest block, before/after
def forest_block(scale=3, seed=4):
    rr = np.random.default_rng(seed)
    Wp, Hp = 420, 300
    can = np.zeros((Hp, Wp, 3), np.uint8)
    can[:] = NEW["Grass"][1]
    # grass speckle
    sp = rr.random((Hp, Wp))
    can[sp < .05] = NEW["Grass"][3]
    can[sp > .96] = NEW["Grass"][0]
    kinds = list(KINDS)
    # dense, overlapping placement like the game (centres ~ .36*(r1+r2) apart is too tight to read; use .62)
    placed = []
    tries = 0
    while tries < 4000 and len(placed) < 22:
        tries += 1
        x, y, r = rr.uniform(20, Wp - 20), rr.uniform(20, Hp - 20), rr.uniform(46, 60)
        if any(math.hypot(x - a, y - b) < .62 * (r + c) for a, b, c, *_ in placed):
            continue
        kd = kinds[int(rr.integers(0, len(kinds)))]
        tint = (rr.uniform(-5, 5), rr.uniform(-.08, .08), rr.uniform(-.08, .08))
        placed.append((x, y, r, kd, tint, int(rr.integers(0, 1 << 30))))
    sprites = []
    for x, y, r, kd, tint, sd in sorted(placed, key=lambda p: p[1]):
        sprites.append((crown(kd, sd, r, tint), x, y))
    for spr, x, y in sprites:
        shadow_on(can, spr, x, y)
    for spr, x, y in sprites:
        paste(can, spr, x, y)
    return Image.fromarray(up(can, scale))


def sheet_before_after():
    after = forest_block(3)
    old_path = "/mnt/project-files/art-style/in-game-forest.png"
    before = Image.open(old_path).convert("RGB")
    h = after.height
    before = before.resize((int(before.width * h / before.height), h), Image.NEAREST)
    W = before.width + after.width + 30
    img = Image.new("RGB", (W, h + 50), (236, 232, 222))
    img.paste(before, (10, 40))
    img.paste(after, (before.width + 20, 40))
    label(img, (10, 10), "NOW (in the game)", BIG)
    label(img, (before.width + 20, 10), "NEW look (mixed trees, clean clumps)", BIG)
    return img


if __name__ == "__main__":
    sheet_palette().save(os.path.join(OUT, "01_palette_before_after.png"))
    sheet_trees().save(os.path.join(OUT, "02_tree_designs.png"))
    sheet_palms().save(os.path.join(OUT, "03_palm_variants.png"))
    forest_block(3).save(os.path.join(OUT, "04_forest_block_new.png"))
    sheet_before_after().save(os.path.join(OUT, "05_forest_before_after.png"))
    print("done")
