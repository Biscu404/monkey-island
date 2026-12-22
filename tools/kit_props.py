"""Props and effects. Uses kit_common."""
from kit_common import *
from kit_common import _in_poly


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
                    vv = .6 + .2 * math.sin(2 * math.pi * (math.hypot(dx * 8, dy * 8) / 8 - f / PF)) + .1 * (BAYER[y % 4, x % 4] - .5)
                    w.px(x, y, WATER[int(np.clip(vv * 5 + .5, 2, 5))])
        s.paste(w, 0, 0)
        for k, (bx, by) in enumerate(((12, 8), (9, 10), (15, 10))):   # bubbles
            ph = (f + k) % PF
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
        ph = (f + off) % PF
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


def fishing_frame(f):
    s = Spr(T, T)
    for ring in range(2):
        ph = ((f / PF) + ring * .5) % 1.0
        rx, ry = 2 + ph * 6, 1 + ph * 3
        col = (214, 226, 212) if ph < .6 else WATER[5]
        for k in range(36):
            a = k / 36 * 2 * np.pi
            if (k + ring) % 3 != 2 or ph < .4:
                s.px(8 + math.cos(a) * rx, 8 + math.sin(a) * ry, col, 255 if ph < .7 else 170)
    for k, (bx, by) in enumerate(((6, 9), (9, 7), (8, 10), (11, 9))):
        ph = (f + k) % PF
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
    ph = f / (PF - 1)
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
