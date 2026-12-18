"""Plants: big palms with wind-sway frames, dense broadleaf trees, berry bushes and fruit, ferns, reeds."""
from kit_common import *

LEAFP = [(38, 60, 36), (56, 84, 44), (82, 112, 54), (112, 140, 70)]
SWAY = 5                 # frames of a palm swaying: index 2 is the resting pose, 0 and 4 lean furthest


def _disc(s, cx, cy, r, col):
    for y in range(int(cy - r) - 1, int(cy + r) + 2):
        for x in range(int(cx - r) - 1, int(cx + r) + 2):
            if (x + .5 - cx) ** 2 + (y + .5 - cy) ** 2 <= r * r:
                s.px(x, y, col)


def _bez(p0, p1, p2, t):
    return ((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
            (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1])


def palm_big(H, lean, seed, fronds=11, nuts=True):
    """A palm H art px tall (trunk plus crown), drawn once at rest. Canvas leaves room for the crown on both sides."""
    W = int(H * 1.35) // 2 * 2
    HH = int(H * 1.12)
    s = Spr(W, HH)
    rr = np.random.default_rng(seed)
    bx, by = W / 2 - lean * .35, HH - 5
    top = (bx + lean, by - H * .80)
    ctrl = (bx + lean * .1, by - H * .45)
    s.shadow(bx + H * .16, by + 1, H * .30, H * .07, 70)
    w0, w1 = max(3.0, H / 15), max(1.8, H / 30)
    steps = int(H * 1.6)
    for i in range(steps + 1):
        t = i / steps
        px, py = _bez((bx, by), ctrl, top, t)
        w = w0 + (w1 - w0) * t
        ring = int(t * H / 3.2) % 2
        for dx in range(-int(w) - 1, int(w) + 2):
            q = dx / (w + .5)
            if abs(q) > 1:
                continue
            col = TRUNK[3] if q < -.45 else TRUNK[2] if q < .25 else TRUNK[1] if q < .7 else TRUNK[0]
            if ring and q > -.6:
                col = TRUNK[max(TRUNK.index(col) - 1, 0)]
            s.px(round(px + dx), round(py), col)
    for dx in (-2, -1, 1, 2):                               # root flare
        s.px(bx + dx * 1.3, by, TRUNK[0]); s.px(bx + dx * 1.6, by - 1, TRUNK[1])
    cx, cy = top
    L = H * .40
    order = []
    for k in range(fronds):
        a = k / fronds * 2 * math.pi + rr.uniform(-.18, .18)
        order.append((math.sin(a), a, L * rr.uniform(.82, 1.05)))
    order.sort()                                            # back fronds first, front last
    for sy, a, ln in order:
        ca, sa = math.cos(a), math.sin(a)
        n = int(ln * 1.5)
        prev = None
        for st in range(n):
            t = st / n
            fx = cx + ca * ln * t * 1.05
            fy = cy + sa * ln * t * .30 - ln * .46 * math.sin(math.pi * min(t * .85, 1)) * (.5 + .5 * abs(ca)) + ln * .70 * t * t * t
            if prev is not None:
                tx, ty = fx - prev[0], fy - prev[1]
                tl = math.hypot(tx, ty) + 1e-6
                nx_, ny_ = -ty / tl, tx / tl
                wm = (H * .085) * (math.sin(math.pi * (t * .95 + .03)) ** .75) + .8
                wm += 1.3 * (st % 3 == 0)                      # feathery, saw-toothed edge
                for side in (-1, 1):
                    for j in range(1, int(wm) + 1):
                        dr = j / wm
                        up = (ny_ * side) < 0
                        shade = 3 if (up and dr < .75) else 2 if up else 1 if dr < .7 else 0
                        if st % 5 == 0 and j == int(wm):
                            shade = max(shade - 1, 0)
                        s.px(fx + nx_ * side * j * .9, fy + ny_ * side * j * .9 + dr * dr * 1.2, LEAFP[shade])
                s.px(fx, fy, LEAFP[3] if t < .25 else LEAFP[2])
            prev = (fx, fy)
    if nuts:
        for k in range(3):
            _disc(s, cx - 3 + k * 3 + rr.uniform(-.5, .5), cy + 2.5 + (k % 2), 2.1, TRUNK[1])
            s.px(cx - 3.6 + k * 3, cy + 1.6 + (k % 2), TRUNK[3])
    return s, (int(bx), int(by))


def sway_frames(s, anchor, H, amp):
    """Pixel-exact wind sway: shifting whole rows by a growing amount bends the palm without resampling the art."""
    frames = []
    ay = anchor[1]
    for k in range(SWAY):
        a = (k - 2) / 2.0 * amp                        # -amp .. +amp px at the very top
        f = Spr(s.w, s.h)
        for y in range(s.h):
            h = max(0.0, (ay - y) / max(H * .75, 1))
            sh = int(round(a * min(h, 1.25) ** 1.7))
            row = s.a[y]
            if sh > 0:
                f.a[y, sh:] = row[:-sh]
            elif sh < 0:
                f.a[y, :sh] = row[-sh:]
            else:
                f.a[y] = row
        frames.append(f)
    return frames


def broadleaf(H, seed, pal_i=0):
    """A broad-canopied jungle tree: thick trunk, layered clumps of leaves. Dense forests stack these."""
    W = int(H * 1.0) // 2 * 2
    s = Spr(W, int(H * 1.1))
    rr = np.random.default_rng(seed)
    pal = CANOPIES[pal_i % 3]
    bx, by = W // 2, int(H * 1.1) - 4
    th = H * .42
    s.shadow(bx + 2, by, W * .40, H * .08, 80)
    tw = max(2.5, H / 16)
    for i in range(int(th)):
        w = tw * (1 + .6 * (1 - i / th) ** 3)
        for dx in range(-int(w) - 1, int(w) + 2):
            q = dx / (w + .5)
            if abs(q) <= 1:
                s.px(bx + dx + int(1.5 * math.sin(i / 7 + seed)), by - i, TRUNK[3] if q < -.4 else TRUNK[2] if q < .3 else TRUNK[1] if q < .75 else TRUNK[0])
    cy0 = by - th
    clumps = []
    for k in range(13):
        a = rr.uniform(0, 2 * math.pi)
        d = rr.uniform(.0, .30) * W
        clumps.append((bx + math.cos(a) * d, cy0 - H * .22 + math.sin(a) * d * .55 - rr.uniform(0, H * .12), rr.uniform(.15, .26) * W))
    clumps.sort(key=lambda c: c[1])
    for i, (cx, cy, r) in enumerate(clumps):
        s.blob(cx, cy, r, r * .82, pal, seed + i, .2, (-.55, -.8), True)
    for k in range(8):                                    # leaf specks catching the sun
        x, y = rr.integers(int(W * .2), int(W * .8)), rr.integers(int(cy0 - H * .55), int(cy0 - H * .1))
        if s.a[y, x, 3] > 0:
            s.px(x, y, pal[5]); s.px(x + 1, y, pal[4])
    return s, (bx, by)


def bush_fruit(kind, level, seed=11):
    """Berry bush, 28x22. kind 0 red, 1 blue, 2 purple, 3 gold. level 2 full, 1 half, 0 picked clean."""
    berry = [[(104, 40, 58), (150, 62, 78), (206, 112, 112)], [(44, 62, 120), (70, 92, 160), (136, 160, 206)],
             [(86, 44, 102), (124, 66, 140), (176, 120, 184)], [(170, 118, 40), (214, 166, 66), (240, 214, 130)]][kind % 4]
    s = Spr(28, 22)
    s.shadow(14, 19, 12, 3, 70)
    rr = np.random.default_rng(seed)
    dead = level == 0
    pal = [(52, 52, 38), (74, 70, 46), (98, 90, 58), (120, 108, 68)] if dead else GRASS
    for i, (cx, cy, rx) in enumerate([(8, 13, 7), (20, 13, 7), (14, 9, 8), (14, 14, 9)]):
        s.blob(cx, cy, rx, rx * .78, pal, seed + i, .25, (-.55, -.8), True)
    n = {2: 11, 1: 5, 0: 0}.get(level, 0)
    for k in range(n):
        for _ in range(30):
            x, y = int(rr.integers(4, 24)), int(rr.integers(5, 17))
            if s.a[y, x, 3] > 0:
                break
        s.px(x, y, berry[1]); s.px(x + 1, y, berry[0]); s.px(x, y + 1, berry[0]); s.px(x + 1, y + 1, berry[0])
        s.px(x, y, berry[1]); s.px(x - 1 if False else x, y - 1, berry[2]) if k % 2 == 0 else None
    return s


def fruit(kind):
    """Small pickup icons, 12x12."""
    s = Spr(12, 12)
    s.shadow(6, 10, 4, 1.4, 70)
    if kind == "coconut":
        _disc(s, 6, 6, 4.2, TRUNK[1]); _disc(s, 5, 5, 2.6, TRUNK[2])
        s.px(4, 4, TRUNK[3]); s.px(5, 4, TRUNK[3])
        for (x, y) in ((5, 7), (7, 7), (6, 8)):
            s.px(x, y, TRUNK[0])
    elif kind == "coconut_open":
        _disc(s, 6, 6, 4.2, TRUNK[1]); _disc(s, 6, 6, 2.8, (226, 220, 200)); _disc(s, 6, 6.6, 1.8, (140, 170, 170))
        s.px(5, 5, (250, 248, 238))
    elif kind == "banana":
        for i in range(8):
            t = i / 7
            x, y = 2 + 8 * t, 3 + 5 * math.sin(math.pi * t) * .9 + 2 * t
            for o in (-1, 0, 1):
                s.px(x, y + o, (206, 184, 70) if o < 1 else (150, 120, 40))
        s.px(2, 3, (84, 90, 44)); s.px(10, 7, (60, 50, 30))
    elif kind == "mango":
        _disc(s, 6, 6.5, 4.0, (200, 110, 50)); _disc(s, 5, 5.5, 2.4, (226, 156, 64)); _disc(s, 7.5, 8, 2, (170, 70, 52))
        s.px(6, 2, (70, 100, 52)); s.px(7, 2, (60, 88, 44)); s.px(4, 4, (248, 214, 140))
    elif kind == "berries":
        for (x, y) in ((4, 5), (7, 4), (6, 7), (3, 8), (8, 8)):
            _disc(s, x, y, 1.7, (150, 62, 78)); s.px(x - 1, y - 1, (206, 112, 112))
    elif kind == "papaya":
        _disc(s, 6, 6, 3.4, (214, 150, 56)); _disc(s, 6, 6.8, 3.9, (192, 120, 46)); _disc(s, 5, 5, 1.6, (236, 190, 90))
        s.px(6, 2, (84, 110, 56))
    return s


def banana_plant(seed=5):
    """Big paddle leaves around a short stem, a hanging bunch."""
    s = Spr(48, 52)
    rr = np.random.default_rng(seed)
    s.shadow(24, 48, 14, 3.5, 70)
    for x in range(-1, 2):
        for y in range(18, 48):
            s.px(24 + x, y, TRUNK[3] if x < 0 else TRUNK[1] if x > 0 else TRUNK[2])
    ang = [-2.7, -2.2, -1.7, -1.3, -.85, -.4, -3.0]
    for k, a in enumerate(ang):
        ln = 20 + rr.integers(0, 6)
        for st in range(ln * 2):
            t = st / (ln * 2)
            fx = 24 + math.cos(a) * ln * t
            fy = 22 + math.sin(a) * ln * t * .8 + 14 * t * t
            wd = 4.2 * math.sin(math.pi * min(t * 1.1, 1)) + .6
            for o in np.arange(-wd, wd, .7):
                s.px(fx + o * .5, fy + o * .7, PALM_LEAF[3] if o < -wd * .2 else PALM_LEAF[2] if o < wd * .5 else PALM_LEAF[1])
    for k in range(5):
        for j in range(3):
            s.px(23 + k, 29 + j + (k % 2), (206, 184, 70)); s.px(23 + k, 32 + j, (150, 130, 48))
    return s


def fern(seed, n=7):
    s = Spr(28, 22)
    rr = np.random.default_rng(seed)
    s.shadow(14, 19, 9, 2.4, 60)
    for k in range(n):
        a = -math.pi * (.08 + .84 * k / (n - 1))
        ln = 9 + rr.uniform(0, 4)
        for st in range(int(ln * 2)):
            t = st / (ln * 2)
            fx, fy = 14 + math.cos(a) * ln * t, 19 + math.sin(a) * ln * t * 1.1 + 5 * t * t
            s.px(fx, fy, PALM_LEAF[3 if t < .5 else 2])
            if st % 2 == 0:
                for sd in (-1, 1):
                    s.px(fx + sd * (1 - t) * 2.2, fy + (1 - t) * 1.0, PALM_LEAF[2]); s.px(fx + sd * (1 - t) * 1.2, fy + (1 - t) * .4, PALM_LEAF[3])
    return s


def reeds(seed):
    s = Spr(20, 34)
    rr = np.random.default_rng(seed)
    s.shadow(10, 31, 8, 2, 60)
    for k in range(5):
        x = 3 + k * 3 + rr.integers(-1, 2)
        h = int(rr.integers(18, 30))
        lean = rr.uniform(-.12, .12)
        for y in range(h):
            s.px(x + lean * y, 31 - y, PALM_LEAF[2] if y % 5 else PALM_LEAF[3])
        if k % 2 == 0:
            for y in range(4):
                s.px(x + lean * h, 31 - h + y, TRUNK[1] if y else TRUNK[3]); s.px(x + lean * h + 1, 31 - h + y, TRUNK[0])
    return s


def flowers(seed, col):
    s = Spr(18, 14)
    rr = np.random.default_rng(seed)
    for k in range(7):
        x, y = int(rr.integers(2, 16)), int(rr.integers(4, 12))
        s.px(x, y + 1, GRASS[3]); s.px(x, y + 2, GRASS[1])
        s.px(x, y, col[1]); s.px(x - 1, y, col[0]) if k % 2 else s.px(x + 1, y, col[0])
    return s


def grass_tuft(seed):
    s = Spr(14, 12)
    rr = np.random.default_rng(seed)
    for k in range(5):
        x = 3 + k * 2
        for y in range(int(rr.integers(5, 10))):
            s.px(x + (k - 2) * .3 * y / 3, 10 - y, GRASS[4] if y > 3 else GRASS[3] if y > 1 else GRASS[1])
    return s
