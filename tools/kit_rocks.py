"""Rocks, the wide waterfall, bridge, ford and the lone-tree islet."""
from kit_common import *
from kit_plants import broadleaf


def _mask(w, h, pts):
    im = Image.new("L", (w, h), 0)
    ImageDraw.Draw(im).polygon([(float(x), float(y)) for x, y in pts], fill=255)
    return np.array(im) > 0


def _mix(a, b, k):
    return tuple(int(round(x * (1 - k) + y * k)) for x, y in zip(a, b))


def rock_pal(tint):
    if tint == 1:
        return [_mix(c, SAND[1], .38) for c in ROCK]            # sun-bleached
    if tint == 2:
        return [_mix(c, GRASSD[2], .34) for c in ROCK]          # mossy green-grey
    if tint == 3:
        return [tuple(int(x * .78) for x in c) for c in ROCK]   # dark basalt
    return list(ROCK)


def blendpx(s, x, y, col, a):
    x, y = int(x), int(y)
    if 0 <= x < s.w and 0 <= y < s.h:
        old = s.a[y, x]
        na = a + old[3] * (1 - a / 255)
        s.a[y, x] = (*(np.array(col, np.float32) * (a / max(na, 1)) + old[:3] * (old[3] / max(na, 1)) * (1 - a / 255)), na)


def rock_shape(w, h, seed, tint=0, light=None, moss=False, spire=False, shadow=True):
    """One rock. Every rock gets its own light direction, so a field of them is never lit the same way."""
    rr = np.random.default_rng(seed)
    pal = rock_pal(tint)
    s = Spr(w + 6, h + 8)
    cx, cy = (w + 6) / 2, (h + 8) / 2 + (1 if shadow else 0)
    rx, ry = w / 2, h / 2
    ang = light if light is not None else rr.uniform(0, 2 * math.pi)
    L = (math.cos(ang), math.sin(ang) * .9)
    n = int(rr.integers(8, 12))
    angs = np.sort(rr.uniform(0, 2 * math.pi, n) * .35 + np.linspace(0, 2 * math.pi, n, endpoint=False) * 1.0)
    pts = []
    for a in angs:
        k = rr.uniform(.78, 1.02)
        px, py = cx + math.cos(a) * rx * k, cy + math.sin(a) * ry * k
        if spire and math.sin(a) < -.3:
            py -= ry * .9 * (1 + math.sin(a)) * -math.sin(a) * 1.6
            px = cx + (px - cx) * .55
        pts.append((px, py))
    m = _mask(s.w, s.h, pts)
    if shadow:
        s.shadow(cx + rx * .2, cy + ry * .78, rx * 1.02, ry * .36, 80)
    sides = len(pts)
    yy, xx = np.mgrid[0:s.h, 0:s.w]
    dx, dy = (xx + .5 - cx) / rx, (yy + .5 - cy) / ry
    sector = (((np.arctan2(dy, dx) + math.pi) / (2 * math.pi)) * sides).astype(int) % sides
    off = rr.uniform(-.10, .10, sides)[sector]
    d = np.hypot(dx, dy)
    v = .52 + .42 * (dx * L[0] + dy * L[1]) * -1 - .25 * np.clip(d - .55, 0, 1) * 0 + .2 * (1 - np.clip(d, 0, 1)) + off
    v += .12 * (pn(8, seed % 997 + 5, 32)[np.clip(yy, 0, 31), np.clip(xx, 0, 31)] - .5) if s.w <= 32 and s.h <= 32 else 0
    idx = np.clip(np.floor(v * (len(pal) - 1) + (bay(s.w, s.h) - .5) * .7 + .5), 0, len(pal) - 1).astype(int)
    for y in range(s.h):
        for x in range(s.w):
            if m[y, x]:
                s.a[y, x] = (*pal[idx[y, x]], 255)
    er = m.copy()
    er[1:, :] &= m[:-1, :]; er[:-1, :] &= m[1:, :]; er[:, 1:] &= m[:, :-1]; er[:, :-1] &= m[:, 1:]
    rim = m & ~er
    for y, x in zip(*np.nonzero(rim)):
        facing = (x + .5 - cx) / rx * L[0] + (y + .5 - cy) / ry * L[1]
        s.px(x, y, pal[0] if facing > -.1 else pal[2])           # dark where the rock turns from the light, pale where it faces it
    for _ in range(int(rr.integers(1, 3)) if min(w, h) > 6 else 0):   # cracks
        x0, y0 = cx + rr.uniform(-.4, .4) * rx, cy + rr.uniform(-.5, 0) * ry
        s.line(x0, y0, x0 + rr.uniform(-3, 3), y0 + rr.uniform(1, max(ry * .8, 1.5)), pal[0])
    if moss:
        for y in range(s.h):
            for x in range(s.w):
                if m[y, x] and d[y, x] < .8 and (dx[y, x] * L[0] + dy[y, x] * L[1]) < -.1 and pn(4, seed + 3, 32)[y % 32, x % 32] > .55:
                    s.px(x, y, GRASS[2] if (x + y) % 3 else GRASS[3])
    return s, (int(cx), int(cy + ry * .8))


def rock_cluster(w, h, seed, n, tint=0):
    """Several rocks of different sizes and light directions plus pebbles, drawn back to front."""
    rr = np.random.default_rng(seed)
    s = Spr(w, h)
    parts = []
    for i in range(n):
        rw = int(rr.uniform(.22, .5) * w * (1.0 if i == 0 else .75))
        rh = max(8, int(rw * rr.uniform(.55, .95)))
        rw, rh = min(rw, w - 8), min(rh, h - 10)
        r, _ = rock_shape(rw, rh, seed * 7 + i, int(rr.choice([tint, tint, (tint + 1) % 4])), moss=bool(rr.random() < .3), shadow=True)
        x = int(rr.uniform(0, max(w - r.w, 1)))
        y = int(rr.uniform(h * .25, max(h - r.h, h * .3 + 1)))
        parts.append((y + r.h, r, x, min(y, h - r.h)))
    for _, r, x, y in sorted(parts, key=lambda p: p[0]):
        s.paste(r, x, y)
    for _ in range(max(3, n)):
        px, py = int(rr.integers(2, w - 3)), int(rr.integers(int(h * .6), h - 2))
        if s.a[py, px, 3] == 0:
            s.px(px, py, ROCK[2]); s.px(px + 1, py, ROCK[1]); s.px(px, py + 1, ROCK[0])
    return s


def cairn():
    s = Spr(16, 22)
    s.shadow(8, 19, 6, 2, 70)
    for i, (w, h, y) in enumerate([(12, 6, 14), (9, 5, 9), (6, 4, 5), (3, 3, 2)]):
        r, _ = rock_shape(w, h, 50 + i, i % 2, light=3.9, shadow=False)
        s.paste(r, 8 - r.w // 2, y - 1)
    return s


# ---------------------------------------------------------------------------------------------- waterfall
def _streaks(period, width, seed, cell=2):
    """Vertical streak texture that loops every `period` rows: roll it down 8 px a frame and the loop closes in 8 frames."""
    rr = np.random.default_rng(seed)
    g = rr.random((period // 8, width // cell + 2)).astype(np.float32)
    rows = np.zeros((period, width), np.float32)
    for y in range(period):
        fy = y / 8.0
        y0 = int(fy) % g.shape[0]; y1 = (y0 + 1) % g.shape[0]; ty = fy - int(fy); ty = ty * ty * (3 - 2 * ty)
        line = g[y0] * (1 - ty) + g[y1] * ty
        rows[y] = np.repeat(line, cell)[:width] if cell > 1 else line[:width]
    return rows


def waterfall_big(wt, f, seed=7):
    """A fall `wt` tiles wide, 8 tiles tall including the splash pool. Fans out as it drops (diagonal edges)."""
    W, H = wt * 16 + 12, 128
    s = Spr(W, H)
    rr = np.random.default_rng(seed)
    pal = [(54, 52, 52), (72, 68, 64), (92, 88, 80), (116, 110, 98)]
    yy, xx = np.mgrid[0:H, 0:W]
    pool_top = 96
    cx = W / 2
    inset0, inset1 = 6 + wt * 16 * .10, 6.0
    xlrow = inset0 + (inset1 - inset0) * np.clip(np.arange(H) / pool_top, 0, 1)
    xrrow = W - xlrow
    xl, xr = xlrow[:, None], xrrow[:, None]
    water = (xx >= xl) & (xx < xr) & (yy < pool_top + 4)
    # cliff face behind: banded strata, lighter near the top, darker at the foot, a lit left edge
    strata = np.sin((yy * .35) + 2.2 * pn(8, seed, 32)[yy % 32, xx % 32] + xx * .05) * .5
    v = .78 - .55 * (yy / H) + .16 * strata + .14 * (pn(4, seed + 2, 32)[yy % 32, xx % 32] - .5) + .1 * (1 - xx / W)
    cliff = pick(pal, v, 1.1)
    solid = np.ones((H, W), bool)
    edge_y = pool_top + 6 + np.abs(xx - cx) * .28 * 0 + (np.abs(xx - cx) / (W / 2)) ** 2 * 30
    solid &= yy < edge_y + 0
    solid &= ~((yy > pool_top - 4) & (np.abs(xx - cx) < W * .44) & (((xx - cx) / (W * .44)) ** 2 + ((yy - 112) / 16.0) ** 2 < 1))
    for y in range(H):
        for x in range(W):
            if solid[y, x]:
                s.a[y, x] = (*cliff[y, x], 255)
    # ledges that break the fall
    for ly in (38, 68):
        for x in range(int(xlrow[ly] - 6), int(xrrow[ly] + 6)):
            if 0 <= x < W:
                s.px(x, ly, pal[3]); s.px(x, ly + 1, pal[0]); s.px(x, ly + 2, (30, 34, 34))
    # falling water: two loops at different speeds, so the sheet has depth
    back = np.roll(_streaks(32, W, seed + 3, 3), 4 * f, axis=0)
    front = np.roll(_streaks(64, W, seed + 4, 2), 8 * f, axis=0)
    fb = np.tile(back, (4, 1))[:H]
    ff = np.tile(front, (2, 1))[:H]
    wpal = [WATER[2], WATER[3], WATER[4], WATER[5], (206, 222, 212)]
    for y in range(H):
        for x in range(W):
            if not water[y, x]:
                continue
            e = min(x - xlrow[y], xrrow[y] - x)
            val = .30 + .45 * ff[y, x] + .22 * fb[y, x] - .3 * math.exp(-e / 3.5) * 0 + .08 * math.sin(y * .18 + f * .0)
            if e < 1.6:
                val += .35                                           # bright spray along the edges
            c = wpal[int(np.clip(val * 4.2 + (BAYER[y % 4, x % 4] - .5) * .9, 0, 4))]
            if val < .28 and fb[y, x] < .3:                          # gaps show the wet rock behind
                c = _mix(pal[1], WATER[1], .5)
            s.px(x, y, c)
    for y in range(0, 5):                                           # the lip, where the river bends over
        for x in range(int(xlrow[0]), int(xrrow[0])):
            if (x * 5 + y * 3 + f * 2) % 7 < 2:
                s.px(x, y, (200, 218, 208))
    for ly in (38, 68):                                             # foam bursting off each ledge
        for x in range(int(xlrow[ly]), int(xrrow[ly])):
            if ((x * 7 + f * 3 + ly) % 9) < 2:
                s.px(x, ly - 1, FOAM); s.px(x, ly, FOAM)
    # splash pool: churning water ringed with foam
    pc = (cx, 112)
    for y in range(pool_top - 2, H):
        for x in range(W):
            ex = ((x + .5 - pc[0]) / (W * .44)) ** 2 + ((y + .5 - pc[1]) / 16.0) ** 2
            if ex < 1:
                churn = pna(8, 2, seed + 9, 32)[y % 32, x % 32] if False else pn(4, seed + 9, 32)[(y + 2 * f) % 32, (x + f) % 32]
                val = .35 + .35 * churn + .15 * math.sin(2 * math.pi * (f / NF + ex))
                c = pick([WATER[1], WATER[2], WATER[3], WATER[4]], np.array([[val]]), 1.0, np.array([[BAYER[y % 4, x % 4]]]))[0, 0]
                s.px(x, y, tuple(c))
                if ex > .78 and BAYER[y % 4, x % 4] > .3:
                    s.px(x, y, FOAM)
                elif ex > .55 and ((x * 3 + y * 5 + f * 2) % 8 < 2):
                    s.px(x, y, FOAM)
    for x in range(int(xlrow[pool_top - 1]), int(xrrow[pool_top - 1])):    # impact foam where the sheet lands
        for k in range(3):
            if ((x * 5 + k * 7 + f * 3) % 11) < 4:
                s.px(x, pool_top + k * 2 - 1, FOAM)
    for k in range(18):                                              # mist: drifting up and fading out
        ph = (f / NF + k / 18.0) % 1.0
        mx = cx + (rr.random() - .5) * W * .7 + math.sin(ph * 6 + k) * 3
        my = pool_top + 6 - ph * 34
        al = int(60 * math.sin(math.pi * ph))
        rad = 3 + ph * 4
        for dy in range(-int(rad), int(rad) + 1):
            for dx in range(-int(rad), int(rad) + 1):
                if dx * dx + dy * dy < rad * rad and (dx + dy + k) % 2 == 0:
                    blendpx(s, mx + dx, my + dy, (226, 232, 222), al)
    return s


# ---------------------------------------------------------------------------------------------- bridges, ford, islet
def log_bridge_wide(L=96):
    """A giant fallen tree across a wide river, a thinner log beside it, roots at one end, moss on top."""
    rr = np.random.default_rng(3)
    s = Spr(L + 20, 44)
    s.shadow((L + 20) / 2 + 4, 36, L / 2 + 4, 4, 60)
    def log(y0, th, x0, x1, seed, moss):
        for y in range(th):
            q = y / (th - 1)
            col = TRUNK[3] if q < .18 else TRUNK[2] if q < .55 else TRUNK[1] if q < .85 else TRUNK[0]
            for x in range(x0, x1):
                c = col
                if (x + (y // 2) * 3) % 13 == 0 and q > .2:
                    c = TRUNK[max(TRUNK.index(col) - 1, 0)]
                s.px(x, y0 + y, c)
        for x in range(x0, x1):
            s.px(x, y0, TRUNK[3]); s.px(x, y0 + th - 1, (30, 24, 22))
        cr = np.random.default_rng(seed)
        if moss:
            for x in range(x0 + 2, x1 - 2):
                if cr.random() < .22:
                    s.px(x, y0 + int(cr.integers(0, 3)), GRASS[2]); s.px(x + 1, y0, GRASS[3])
        for y in range(th):                                      # the cut end
            q = (y - th / 2) / (th / 2)
            for x in range(x1 - 3, x1):
                if abs(q) < 1 - (x1 - x) * .05:
                    s.px(x, y0 + y, SAND[2] if (x1 - x + int(abs(q) * 4)) % 3 else SAND[1])
    log(10, 15, 12, L + 14, 1, True)
    log(26, 10, 22, L + 8, 2, False)
    for k in range(5):                                           # root flare and broken branch stubs at the near bank
        r0 = 4 + k * 4
        s.line(14, r0 + 6, 1 + k, 2 + r0 + 8, TRUNK[0]); s.line(14, r0 + 7, 2 + k, 3 + r0 + 8, TRUNK[1])
    s.line(L * .55, 10, L * .55 - 4, 4, TRUNK[1]); s.line(L * .55 + 1, 10, L * .55 - 3, 4, TRUNK[2])
    for dx in range(-2, 3):
        s.px(L * .55 - 5 + dx, 3, PALM_LEAF[2 + (dx % 2)]); s.px(L * .55 - 5 + dx, 2, PALM_LEAF[3])
    return s


def ford_wide(W=96, f=0):
    """A sandbar and stepping stones across a wide river, with ripples that slide gently."""
    s = Spr(W, 56)
    cx, cy = W / 2, 28
    for y in range(56):
        for x in range(W):
            ex = ((x + .5 - cx) / (W * .5)) ** 2 + ((y + .5 - cy) / 19.0) ** 2
            if ex < 1:
                a = int(210 * min(1, (1 - ex) * 3.2))
                base = SAND[1] if ex < .6 else WET[1]
                blendpx(s, x, y, base, a)
    for k in range(7):
        ph = (f / NF + k / 7.0) % 1.0
        for x in range(8, W - 8):
            yy = 14 + k * 4 + int(1.4 * math.sin((x / 9.0) + k * 1.3 + 2 * math.pi * f / NF))
            if (x + k * 5) % 6 < 3:
                blendpx(s, x, yy, FOAM, 90)
    stones = [(14, 30), (30, 25), (46, 31), (62, 26), (78, 31)]
    for i, (x, y) in enumerate(stones):
        r, _ = rock_shape(11, 7, 80 + i, i % 3, light=3.9, shadow=True)
        s.paste(r, x - 4, y - 4)
    return s


def islet_tree(f=0):
    """Round island of grass and sand with one very big tree, to sit in the middle of a pond."""
    W, H = 128, 120
    s = Spr(W, H)
    cx, cy = W / 2, 92
    for y in range(H):
        for x in range(W):
            ex = ((x + .5 - cx) / 56.0) ** 2 + ((y + .5 - cy) / 20.0) ** 2
            if ex < 1:
                n = pn(4, 31, 32)[y % 32, x % 32]
                if ex > .86:
                    c = WET[1] if (x + y) % 2 else WET[0]
                elif ex > .72:
                    c = SAND[2] if n > .4 else SAND[1]
                else:
                    c = pick(GRASS, np.array([[.45 + .4 * n]]), 1.0, np.array([[BAYER[y % 4, x % 4]]]))[0, 0]
                s.px(x, y, tuple(int(q) for q in c))
            elif ex < 1.12 and BAYER[y % 4, x % 4] > .25:
                blendpx(s, x, y, FOAM, 150 - int((ex - 1) * 800))
    tree, (tx, ty) = broadleaf(96, 17, 2)
    s.paste(tree, int(cx - tx), int(cy - ty) + 6)
    for (x, y, sd) in ((22, 98, 1), (100, 96, 2), (92, 104, 3)):
        r, _ = rock_shape(9 + sd * 2, 7 + sd, 90 + sd, sd % 3, shadow=True)
        s.paste(r, x - r.w // 2, y - r.h // 2)
    return s
