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


def ramp(h, s, v, n=8):
    """Dark->light ramp (after Slynyrd's palette method): hue drifts bluer in the shadows and
    warmer in the lights, saturation peaks mid-ramp, brightness rises in shrinking steps."""
    out = []
    for i in range(n):
        t = i / (n - 1)
        hh = h + (t - .42) * 38
        ss = s * (.70 + .50 * math.sin(math.pi * (t * .85 + .06)))
        vv = v * (.30 + .86 * (1 - (1 - t) ** 1.35))
        out.append(hsv(hh, min(ss, .85), min(vv, .98)))
    return out


# kind: (name, hue, sat, val)
KINDS = {
    "meadow":   ("Broadleaf",     104, .62, .80),
    "umbrella": ("Umbrella",       72, .64, .88),
    "giant":    ("Rainforest",    142, .58, .66),
    "fig":      ("Fig",            86, .66, .74),
    "feather":  ("Feathery",      120, .56, .82),
    "gum":      ("Blue gum",      156, .30, .78),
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
    pals = [np.array(ramp(h + tint[0] + dh, s * .94 * (1 + tint[1]), v * .88 * (1 + tint[2])), np.float32)
            for dh in (-7, -3.5, 0, 3.5, 7)]
    pal = pals[2]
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
    shade = shade + np.where(fl < .012, .2, 0) - np.where(fl > .99, .2, 0)
    # darker toward the lower right of the whole crown (global form light)
    shade = shade - .10 * np.clip(((xx - c) * .5 + (yy - c) * .6) / r, -1, 1)
    # quantise into the 4 tones: hard steps, no dither
    idx = np.clip(np.floor(shade * 7.0 + .3), 0, 7).astype(int)
    lobe_pal = rr.integers(0, 5, len(lobes) + 1)
    pidx = lobe_pal[np.clip(owner, 0, None)]
    stack = np.stack(pals)                      # 5 x 8 x 3
    img = np.zeros((size, size, 4), np.float32)
    img[..., :3] = stack[pidx, idx]
    # seams: where a pixel's neighbour (above/left) belongs to a higher lobe, darken as a crease
    seam = np.zeros_like(inside)
    for sh in ((1, 0), (0, 1)):
        o2 = np.roll(owner, sh, (0, 1))
        b2 = np.roll(best, sh, (0, 1))
        seam |= (o2 != owner) & (b2 > best) & inside & (best < .55)
    img[seam, :3] = pal[1] * .9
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
def palm(seed, height=44, lean=8, nfr=10, flen=(24, 31), hue=104, sat=.62, val=.82, droop=1.0, nuts=3, S=112):
    """Angled palm: ringed curved trunk, pinnate fronds that rise then droop, coconuts. S x S sprite, base near (S/2, S-8)."""
    img = np.zeros((S, S, 4), np.uint8)
    leaf = ramp(hue, sat * .80, val * .76)
    bark = ramp(27, .55, .70, 6)
    ax, ay = S // 2 - lean // 2, S - 9
    prr = np.random.default_rng(seed)
    def put(x, y, c):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < S and 0 <= y < S:
            img[y, x] = (*c, 255)
    # trunk: curve, taper, ring bands, lit left side, root flare
    pts = []
    for i in range(height):
        t = i / (height - 1)
        pts.append((ax + lean * t * t + 1.2 * math.sin(t * 3.0), ay - i))
    for i, (px, py) in enumerate(pts):
        t = i / (height - 1)
        w = 4.6 - 2.2 * t + (3.2 * (1 - i / 6) ** 2 if i < 6 else 0)
        ring = (i % 4 == 0)
        for dx in np.arange(-w, w + .01, .5):
            f = dx / w                                  # -1 lit side .. +1 shadow side
            k = 4 if f < -.55 else (3 if f < -.1 else (2 if f < .45 else 1))
            if ring: k = max(k - 2, 0)
            elif (i + int(dx * 2)) % 7 == 0: k = max(k - 1, 0)
            put(px + dx, py, bark[k])
    cx, cy = pts[-1]
    # coconuts
    for n_ in range(nuts):
        put(cx - 2 + n_ * 2.2, cy + 2 + (n_ % 2), bark[0]); put(cx - 2 + n_ * 2.2 + 1, cy + 2 + (n_ % 2), bark[1])
        put(cx - 2 + n_ * 2.2, cy + 3 + (n_ % 2), bark[0])
    # fronds, back (up-screen) first
    ang = sorted([k / nfr * 2 * np.pi + prr.uniform(-.18, .18) for k in range(nfr)], key=lambda a_: math.sin(a_))
    for a_ in ang:
        L = prr.uniform(*flen)
        facing = math.sin(a_)                           # >0 toward viewer
        shade_base = 2 + (2 if facing > .2 else (0 if facing < -.4 else 1))
        up = 11 + 5 * prr.random() - 4 * max(facing, 0)
        prevx, prevy = cx, cy
        n = int(L * 1.6)
        for s_ in range(1, n + 1):
            t = s_ / n
            x = cx + math.cos(a_) * L * t
            y = cy + math.sin(a_) * L * t * .5 - up * math.sin(math.pi * t * .75) * (1 - .25 * t) + droop * 15 * t * t * (.6 + .6 * max(facing, 0))
            dx, dy = x - prevx, y - prevy
            ln = math.hypot(dx, dy) or 1
            tx, ty = dx / ln, dy / ln
            env = math.sin(math.pi * min(t * 1.08, 1)) ** .75
            wd = (1.2 + 5.2 * env) * (L / 28)
            nx_, ny_ = -ty, tx
            if ny_ > 0: nx_, ny_ = -nx_, -ny_        # normal points up-screen
            for o in np.arange(-wd, wd + .01, .5):
                edge = abs(o) / wd
                ww = wd * (.62 if (s_ % 3 == 0 and o < 0) else 1)     # notched lower edge, like leaflet tips
                if abs(o) > ww: continue
                k = shade_base + (2 if o > wd * .15 else (-2 if o < -wd * .25 else 0)) + (1 if edge < .15 else 0)
                if o > wd * .15 and edge > .8: k += 1
                put(x + nx_ * o, y + ny_ * o + (.8 if o < 0 else 0), leaf[int(np.clip(k, 0, 7))])
            prevx, prevy = x, y
    return img


# ------------------------------------------------------------------ sheet 1: palette before / after
def label(img, xy, text, font=FONT, fill=(30, 30, 30)):
    ImageDraw.Draw(img).text(xy, text, font=font, fill=fill)


def sheet_palette():
    W, Hh = 1100, 820
    img = Image.new("RGB", (W, Hh), (236, 232, 222))
    label(img, (20, 12), "Ground palette: now (left) vs halfway to bright (right)", BIG)
    y = 50
    for k in OLD:
        label(img, (20, y + 10), k)
        for col, pal in ((130, OLD[k]), (610, NEW[k])):
            for i, c in enumerate(pal):
                ImageDraw.Draw(img).rectangle([col + i * 58, y, col + i * 58 + 54, y + 44], fill=c)
        y += 56
    y += 20
    label(img, (20, y), "Tree colour ramps: 8 steps each, shadows bluer, lights warmer", BIG)
    y += 40
    for kd, (nm, h, sa, va) in KINDS.items():
        label(img, (20, y + 12), nm)
        for i, c in enumerate(ramp(h, sa * .86, va * .80)):
            ImageDraw.Draw(img).rectangle([130 + i * 62, y, 130 + i * 62 + 58, y + 46], fill=c)
        y += 58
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
def sheet_palms(scale=4):
    var = [
        ("Coconut palm", dict(height=44, lean=8, nfr=11, hue=104, sat=.62, val=.84)),
        ("Short, bushy", dict(height=28, lean=3, nfr=12, flen=(20, 26), hue=84, sat=.68, val=.88, droop=.8)),
        ("Tall, leaning", dict(height=52, lean=-16, nfr=9, flen=(26, 33), hue=128, sat=.56, val=.78, droop=1.2, nuts=4)),
        ("Young, upright", dict(height=34, lean=2, nfr=8, flen=(19, 25), hue=94, sat=.70, val=.92, droop=.55, nuts=0)),
    ]
    S = 112
    can = np.zeros((S + 6, S * len(var), 3), np.uint8)
    can[:] = NEW["Sand"][2]
    for i, (nm, kw) in enumerate(var):
        spr = palm(5 + i, **kw)
        for k in range(int(kw["height"] * .8)):
            x, y = int(S * i + S / 2 + 5 + k * .9), int(S - 8 + k * .22)
            for yy in (y, y + 1):
                if 0 <= yy < S + 6 and x < can.shape[1]:
                    can[yy, x] = np.array(NEW["Sand"][0])
        pad = np.zeros((S + 6, S, 4), np.uint8)
        pad[:S] = spr
        paste(can, pad, S * i + S / 2, (S + 6) / 2)
    img = Image.fromarray(up(can, scale))
    d = ImageDraw.Draw(img)
    for i, (nm, _) in enumerate(var):
        d.text((i * S * scale + 8, 4), nm, font=FONT, fill=(40, 30, 20))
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
