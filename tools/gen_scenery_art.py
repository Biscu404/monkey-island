#!/usr/bin/env python3
"""Draws the scenery pieces of sector 1, one PNG per piece (one art pixel = 2 world units).
Run: python tools/gen_scenery_art.py        (rewrites art/plants, wood, rocks, debris, shore, ground, movers)
Every piece is its own file, so an artist can replace any of them without touching the code."""
import math
import os
import random

from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art")


def rgb(h, a=255):
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


# dark -> light, taken from the colours already in the game
GREEN = ["28402a", "38542c", "4a6238", "5c7440", "708c46", "849c50"]
DEEP = ["1c302a", "283e32", "36503a", "46624a", "527036", "648046"]
DRY = ["4e4a2c", "6c6638", "8a8248", "a89c5a", "c2b470", "d6ca8c"]
WOOD = ["2e241e", "403226", "544230", "66523c", "806a4c", "9a8260"]
PALE = ["5c544a", "766c5e", "928674", "ac9e88", "c4b69c", "d8ccb2"]
STONE = ["3e3c36", "535148", "68665c", "7c796c", "8a8676", "a4a090"]
SAND = ["9a8d6c", "ae9e78", "c0ae84", "cebd92", "d8c9a0"]
EARTH = ["4a3a28", "5c4830", "6e583c", "80684a"]
METAL = ["4a5054", "646c70", "808a8e", "9aa4a6", "bcc4c2", "d8dcd8"]


class Piece:
    def __init__(self, w, h, seed):
        self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.w, self.h = w, h
        self.r = random.Random(seed)

    def px(self, x, y, c):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < self.w and 0 <= y < self.h:
            self.im.putpixel((x, y), c)

    def get(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.im.getpixel((x, y))
        return (0, 0, 0, 0)

    def blade(self, x, y, length, lean, ramp, lo, hi, thick=1):
        """A leaf blade from its foot, bending over as it rises; dark at the base, light at the tip."""
        n = max(3, int(length * 2))
        for i in range(n + 1):
            t = i / n
            bx = x + lean * t * t
            by = y - length * t * (1.0 - 0.18 * t * min(1.0, abs(lean) / max(length, 1)))
            c = rgb(ramp[int(round(lo + (hi - lo) * t))])
            wide = thick if t < 0.62 else max(1, thick - 1)
            for k in range(wide):
                self.px(bx + k, by, c)

    def blob(self, cx, cy, rx, ry, ramp, base=2, rough=0.0, flat_bottom=False):
        """A rounded mass lit from the upper left."""
        for y in range(int(cy - ry - 1), int(cy + ry + 2)):
            for x in range(int(cx - rx - 1), int(cx + rx + 2)):
                dx, dy = (x - cx) / max(rx, 0.5), (y - cy) / max(ry, 0.5)
                d = dx * dx + dy * dy
                if d > 1.0 + self.r.uniform(-rough, rough):
                    continue
                if flat_bottom and y > cy + ry * 0.6:
                    continue
                light = -(dx * 0.6 + dy * 0.8)
                i = base + (1 if light > 0.25 else 0) + (1 if light > 0.7 else 0) - (1 if light < -0.35 else 0)
                self.px(x, y, rgb(ramp[max(0, min(len(ramp) - 1, i))]))

    def leaf(self, x, y, ang, length, width, ramp, base=2, rib=True):
        """A pointed leaf growing from (x, y) towards `ang`."""
        ux, uy = math.cos(ang), math.sin(ang)
        n = int(length * 2)
        for i in range(n + 1):
            t = i / max(n, 1)
            half = math.sin(math.pi * min(0.96, t * 0.9 + 0.05)) * width * 0.5
            k = -half
            while k <= half + 0.01:
                px, py = x + ux * length * t - uy * k, y + uy * length * t + ux * k
                upper = (-uy * k * 0.6 + ux * k * 0.8) < 0
                i2 = base + (1 if upper else -1 if half > 1 else 0) + (1 if t > 0.75 and upper else 0)
                self.px(px, py, rgb(ramp[max(0, min(len(ramp) - 1, i2))]))
                k += 0.5
            if rib and 0.1 < t < 0.8 and width >= 3:
                self.px(x + ux * length * t, y + uy * length * t, rgb(ramp[min(len(ramp) - 1, base + 2)]))

    def edge(self, amount=0.68):
        """Soft dark rim on the lower right, no black outline."""
        src = self.im.copy()
        for y in range(self.h):
            for x in range(self.w):
                c = src.getpixel((x, y))
                if c[3] < 255:
                    continue
                below = y + 1 >= self.h or src.getpixel((x, y + 1))[3] == 0
                right = x + 1 >= self.w or src.getpixel((x + 1, y))[3] == 0
                if below or (right and (x + y) % 2 == 0):
                    self.im.putpixel((x, y), (int(c[0] * amount), int(c[1] * amount), int(c[2] * amount), 255))

    def shadow(self, cx, cy, rx, ry, a=60):
        for y in range(int(cy - ry), int(cy + ry + 1)):
            for x in range(int(cx - rx), int(cx + rx + 1)):
                if ((x - cx) / rx) ** 2 + ((y - cy) / max(ry, 0.5)) ** 2 <= 1 and self.get(x, y)[3] == 0:
                    self.px(x, y, (10, 20, 12, a))

    def crop(self):
        box = self.im.getbbox()
        return self.im.crop(box) if box else self.im


OUT = {}


def save(folder, name, piece, crop=True):
    d = os.path.join(ROOT, folder)
    os.makedirs(d, exist_ok=True)
    im = piece.crop() if crop else piece.im
    im.save(os.path.join(d, name + ".png"))
    OUT[folder + "/" + name] = im


def seed(name):
    return sum(ord(c) * (i + 1) for i, c in enumerate(name))


def new(name, w, h):
    return Piece(w, h, seed(name))


# --- plants ----------------------------------------------------------------

def plants():
    for n, (count, height, ramp, lo, hi) in enumerate([(5, 5, GREEN, 1, 4), (7, 6, GREEN, 2, 5), (4, 4, DEEP, 1, 5), (6, 5, DRY, 1, 3)], 1):
        p = new("grass_low_%d" % n, 16, 10)
        for i in range(count):
            x = 4 + i * 8 / count + p.r.uniform(-1, 1)
            p.blade(x, 9 - p.r.randint(0, 1), height * p.r.uniform(0.6, 1.1), (x - 8) * 0.7 + p.r.uniform(-2, 2), ramp, lo, hi - p.r.randint(0, 1))
        save("plants", "grass_low_%d" % n, p)
    for n in (1, 2):
        p = new("ground_leaf_%d" % n, 16, 12)
        for i in range(5 + n):
            a = i * math.tau / (5 + n) + p.r.uniform(-0.3, 0.3)
            p.leaf(8, 7, a, p.r.uniform(3.5, 6.0) * (1.0 if abs(math.cos(a)) > 0.5 else 0.7), 3, GREEN if n == 1 else DEEP, 2 if n == 1 else 3, rib=False)
        p.edge()
        save("plants", "ground_leaf_%d" % n, p)
    # tall grass: its own plant, a few wide curved blades from a dark foot, never small tufts stacked
    def clump(name, w, blades, height, seeds=False, ramp=DRY, lo=0, hi=4):
        p = new(name, w + 8, height + 8)
        base = height + 6
        cx = (w + 8) / 2
        p.shadow(cx, base, w * 0.42, 2.2, 70)
        order = sorted(range(blades), key=lambda i: -abs(i - (blades - 1) / 2))
        for i in order:
            s = (i - (blades - 1) / 2) / max(1, blades - 1) * 2.0      # -1 .. 1 across the clump
            x = cx + s * w * 0.27 + p.r.uniform(-1, 1)
            h = height * (1.0 - 0.28 * abs(s)) * p.r.uniform(0.85, 1.08)
            p.blade(x, base - p.r.randint(0, 2), h, s * w * 0.24 + p.r.uniform(-2, 2), ramp, lo, hi + p.r.randint(0, 1), 2)
        if seeds:
            for i in range(4):
                x = cx + p.r.uniform(-w * 0.28, w * 0.28)
                h = height * p.r.uniform(1.0, 1.22)
                p.blade(x, base - 2, h, (x - cx) * 0.3, DRY, 1, 3, 1)
                tx, ty = x + (x - cx) * 0.3, base - 2 - h
                for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1), (0, -1)):
                    p.px(tx + dx, ty + dy + 1, rgb("e4d8a0" if dx == 0 else "c2b470"))
        p.edge(0.75)
        save("plants", name, p)

    clump("tall_grass_1", 28, 9, 15)
    clump("tall_grass_2", 32, 10, 13)
    clump("tall_grass_3", 25, 8, 17)
    clump("tall_grass_edge_1", 22, 7, 8, ramp=DRY, lo=1)
    clump("tall_grass_edge_2", 18, 5, 10, ramp=GREEN, lo=1)
    clump("tall_grass_seed", 26, 7, 13, seeds=True)
    p = new("tall_grass_burnt", 32, 14)
    for i in range(14):
        x = 4 + i * 1.8 + p.r.uniform(-1, 1)
        p.blade(x, 12 - p.r.randint(0, 3), p.r.uniform(2, 5), p.r.uniform(-2, 2), ["100c0a", "1c1612", "2a221c", "3a3028", "4a4038"], 0, p.r.randint(1, 4))
    save("plants", "tall_grass_burnt", p)

    for name, petal, core in [("flowers_white", "e8e8da", "c9a53c"), ("flowers_yellow", "d8b840", "96702a"), ("flowers_violet", "8c74ac", "d8ccea")]:
        p = new(name, 16, 12)
        for i in range(6):
            x = 3 + p.r.random() * 10
            p.blade(x, 11, p.r.uniform(2, 4), p.r.uniform(-2, 2), GREEN, 1, 3)
        for x, y in [(4, 5), (9, 3), (12, 7), (7, 8)]:
            for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
                p.px(x + dx, y + dy, rgb(petal))
            p.px(x, y, rgb(core))
        save("plants", name, p)
    for n in (1, 2):
        p = new("big_leaf_%d" % n, 36, 28)
        p.shadow(18, 24, 11, 3)
        angles = [-2.9, -2.2, -1.5, -0.8, -0.2, 2.6, 0.6] if n == 1 else [-2.7, -1.9, -1.1, -0.4, 2.9, 0.3]
        for a in angles:
            p.leaf(18, 21, a + p.r.uniform(-0.15, 0.15), p.r.uniform(10, 15) * (0.6 if a > 0.2 and a < 2.4 else 1.0), 8 if n == 1 else 7, GREEN if n == 1 else DEEP, 2 if n == 1 else 3)
        p.edge()
        save("plants", "big_leaf_%d" % n, p)
    for n in (1, 2):
        p = new("fern_%d" % n, 32, 24)
        p.shadow(16, 20, 10, 2.5)
        for a in ([-2.85, -2.2, -1.57, -0.9, -0.25] if n == 1 else [-2.6, -1.9, -1.2, -0.45, 2.95, 0.15]):
            ln = p.r.uniform(10, 14)
            for i in range(2, int(ln)):
                t = i / ln
                x = 16 + math.cos(a) * i
                y = 19 + math.sin(a) * i + t * t * 6
                p.px(x, y, rgb(GREEN[3]))
                w = max(1, int((1 - t) * 4))
                for k in range(1, w + 1):
                    p.px(x - math.sin(a) * k + math.cos(a) * k * 0.5, y + math.cos(a) * k + math.sin(a) * k * 0.5, rgb(GREEN[4 if math.cos(a) < 0.3 else 3]))
                    p.px(x + math.sin(a) * k + math.cos(a) * k * 0.5, y - math.cos(a) * k + math.sin(a) * k * 0.5, rgb(GREEN[2]))
        p.edge()
        save("plants", "fern_%d" % n, p)
    for n in (1, 2):
        p = new("bush_large_%d" % n, 40, 30)
        p.shadow(21, 25, 15, 3.5)
        blobs = [(12, 19, 9, 8), (28, 19, 9, 8), (20, 14, 11, 10), (21, 21, 12, 6)] if n == 1 else [(13, 18, 10, 8), (26, 20, 10, 7), (19, 16, 9, 9), (31, 17, 6, 6)]
        for b in blobs:
            p.blob(*b, DEEP if n == 2 else GREEN, 2, 0.16)
        for i in range(34):
            x, y = p.r.randint(6, 34), p.r.randint(6, 24)
            if p.get(x, y)[3] == 255:
                c = rgb((DEEP if n == 2 else GREEN)[4 if y < 17 else 3])
                p.px(x, y, c)
                p.px(x + 1, y, c)
        p.edge()
        save("plants", "bush_large_%d" % n, p)
    for n in (1, 2):
        p = new("beach_vine_%d" % n, 32, 14)
        x, y = 2.0, 8.0
        while x < 29:
            p.px(x, y, rgb(DEEP[3]))
            if p.r.random() < 0.34:
                p.leaf(x, y, p.r.choice([-2.2, -1.2, 1.2, 2.2]), 3.5, 3, GREEN, 3, rib=False)
            x += 0.6
            y = 8 + math.sin(x * 0.28 + n * 2) * 2.5
        if n == 2:
            for x, y in [(9, 5), (22, 9)]:
                p.px(x, y, rgb("c8a0c0"))
                p.px(x + 1, y, rgb("a87ca4"))
        save("plants", "beach_vine_%d" % n, p)
    for n in (1, 2):
        p = new("beach_shrub_%d" % n, 28, 18)
        p.shadow(14, 15, 10, 2.5)
        for i in range(14 + n * 3):
            x, y = 14 + p.r.uniform(-8, 8), 11 + p.r.uniform(-4, 3)
            p.leaf(x, y, -math.pi / 2 + (x - 14) * 0.14 + p.r.uniform(-0.6, 0.6), 4.5, 4, GREEN, 3 if y < 11 else 2, rib=False)
        p.edge()
        save("plants", "beach_shrub_%d" % n, p)


# --- wood ------------------------------------------------------------------

def bough(p, x0, y0, x1, y1, r0, r1, ramp):
    n = int(math.hypot(x1 - x0, y1 - y0) * 2) + 1
    for i in range(n + 1):
        t = i / n
        x, y, r = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, r0 + (r1 - r0) * t
        k = -r
        while k <= r:
            c = 4 if k < -r * 0.4 else 2 if k > r * 0.35 else 3
            p.px(x, y + k, rgb(ramp[c]))
            k += 0.5


def wood():
    for name, ends in [("driftwood_1", [(3, 12, 28, 8, 2.6, 1.4), (13, 10, 20, 3, 1.4, 0.6), (20, 9, 27, 13, 1.0, 0.5)]),
                       ("driftwood_2", [(3, 7, 27, 12, 2.4, 1.8), (11, 9, 6, 14, 1.4, 0.7), (21, 11, 29, 6, 1.2, 0.6)]),
                       ("driftwood_broken", [(4, 11, 12, 9, 2.2, 1.6), (17, 12, 25, 13, 1.8, 1.2), (12, 4, 16, 7, 0.7, 0.6)])]:
        p = new(name, 34, 18)
        p.shadow(16, 13, 13, 2.5, 45)
        for e in ends:
            bough(p, *e, PALE)
        p.edge()
        save("wood", name, p)
    p = new("root_tangle", 32, 24)
    p.shadow(16, 19, 12, 3)
    for a in (-3.0, -2.5, -1.9, -1.2, -0.6, -0.1, 0.5, 2.6):
        x1, y1 = 16 + math.cos(a) * 13, 14 + math.sin(a) * 8 + 2
        mx, my = 16 + math.cos(a) * 6, 10 + math.sin(a) * 5
        bough(p, 16, 14, mx, my, 2.2, 1.2, WOOD)
        bough(p, mx, my, x1, y1, 1.2, 0.5, WOOD)
    p.blob(16, 13, 4.5, 3.5, WOOD, 2)
    p.edge()
    save("wood", "root_tangle", p)
    p = new("root_tangle_broken", 32, 24)
    p.shadow(16, 17, 11, 3, 45)
    for x0, y0, x1, y1 in [(6, 16, 13, 14), (19, 18, 27, 16), (13, 19, 18, 21), (9, 11, 13, 9)]:
        bough(p, x0, y0, x1, y1, 1.1, 0.5, WOOD)
    p.blob(16, 16, 3.5, 2.5, WOOD, 2)
    p.edge()
    save("wood", "root_tangle_broken", p)

    def log(name, w, hollow=False, moss=True):
        p = new(name, w + 6, 20)
        p.shadow((w + 6) / 2, 15, w / 2 + 2, 3)
        for x in range(3, w + 3):
            top = 6 + int(math.sin(x * 0.35) * 0.8)
            for y in range(top, 16):
                i = 4 if y < top + 2 else 3 if y < 11 else 2 if y < 14 else 1
                if (x * 7 + y * 3) % 17 == 0 or (y == 10 and x % 9 < 5):
                    i -= 1
                p.px(x, y, rgb(WOOD[max(0, i)]))
        p.blob(w + 2, 10.5, 3, 4.8, WOOD, 4)
        p.blob(w + 2, 10.5, 1.6, 2.8, WOOD, 3)
        if hollow:
            p.blob(w + 1.6, 10.8, 2.4, 4.0, ["100c0a", "171210", "1e1814"], 1)
        if moss:
            for i in range(w // 5):
                p.blob(p.r.randint(5, w - 3), 7 + p.r.randint(0, 1), p.r.uniform(1.5, 3.5), 1.4, GREEN, 3, 0.3)
        p.edge()
        save("wood", name, p)

    log("fallen_log_1", 34)
    log("fallen_log_2", 26)
    log("hollow_log", 30, hollow=True)
    for n in (1, 2):
        p = new("leaf_litter_%d" % n, 30, 18)
        for i in range(13 + n * 3):
            ramp = [WOOD, DRY, WOOD][p.r.randrange(3)]
            p.leaf(p.r.uniform(5, 25), p.r.uniform(4, 14), p.r.uniform(0, math.tau), p.r.uniform(2.5, 4), 2.5, ramp, p.r.choice([2, 3]), rib=False)
        save("wood", "leaf_litter_%d" % n, p)


# --- rocks -----------------------------------------------------------------

def rocks():
    def pile(name, w, h, blobs, moss=0):
        p = new(name, w, h)
        p.shadow(w / 2, h - 4, w * 0.4, 3)
        for b in blobs:
            p.blob(*b, STONE, 2, 0.08, True)
            p.edge(0.8)
        for i in range(moss):
            x, y = p.r.randint(6, w - 6), p.r.randint(4, h - 8)
            if p.get(x, y)[3] == 255:
                p.blob(x, y, 2.2, 1.2, DEEP, 3, 0.3)
        save("rocks", name, p)

    pile("rock_pile", 30, 24, [(10, 16, 7, 6), (21, 16, 6, 6), (15, 9, 6, 5), (16, 18, 5, 4)])
    pile("rock_pile_broken", 30, 18, [(7, 11, 4, 3), (18, 9, 3.5, 3), (23, 13, 4, 3), (13, 14, 3, 2.5)])
    pile("rock_group_1", 48, 36, [(18, 20, 13, 13), (34, 25, 9, 8), (11, 27, 6, 5), (41, 29, 4, 3)], 6)
    pile("rock_group_2", 44, 32, [(27, 18, 11, 11), (13, 22, 9, 8), (37, 25, 5, 4), (20, 27, 5, 3.5)], 4)
    pile("rock_gap", 40, 32, [(10, 19, 8, 11), (29, 19, 9, 11), (20, 10, 10, 6)])
    im = Image.open(os.path.join(ROOT, "rocks", "rock_gap.png")).convert("RGBA")
    g = Piece(im.width, im.height, 1)
    g.im = im
    g.blob(im.width / 2 - 0.5, im.height - 9, 3.6, 7, ["100c0a", "171210", "1e1814"], 1, 0.1, True)
    save("rocks", "rock_gap", g)
    p = new("flat_rock", 36, 20)
    p.shadow(18, 14, 15, 4)
    p.blob(18, 11, 16, 7, STONE, 3, 0.05)
    p.blob(18, 9, 14, 5.5, STONE, 4, 0.05)
    for x in range(20, 27):
        p.px(x, 11 + (x % 3 == 0), rgb(STONE[2]))
    p.edge()
    save("rocks", "flat_rock", p)
    p = new("pebbles", 18, 10)
    for x, y, r in [(4, 5, 2.2), (10, 7, 1.8), (13, 3, 1.4), (8, 3, 1.0)]:
        p.blob(x, y, r, r * 0.75, STONE, 3)
    p.edge(0.75)
    save("rocks", "pebbles", p)


# --- debris from the crash ---------------------------------------------------

def debris():
    def case(name, open_):
        p = new(name, 30, 24)
        p.shadow(15, 19, 12, 3)
        body = ["3a2418", "54321e", "6e4428", "885636", "9e6a44"]
        for y in range(11, 20):
            for x in range(5, 25):
                p.px(x, y, rgb(body[3 if y < 13 else 2 if y < 18 else 1]))
        if open_:
            for y in range(2, 11):
                for x in range(6, 24):
                    p.px(x, y, rgb(body[1] if x in (6, 23) or y == 2 else "8c8264"))
            for x in range(7, 23):
                for y in range(11, 14):
                    p.px(x, y, rgb("2a2018"))
            for x, y, c in [(8, 11, "b4b0a0"), (13, 12, "5a6e8a"), (18, 11, "9a5248")]:
                p.blob(x + 1, y, 2.6, 1.4, [c, c, c], 1)
        else:
            for x in range(5, 25):
                p.px(x, 11, rgb(body[4]))
            for y in range(11, 20):
                p.px(10, y, rgb(body[0]))
                p.px(19, y, rgb(body[0]))
            for x in range(12, 18):
                p.px(x, 9, rgb("2a2018"))
            p.px(12, 10, rgb("2a2018"))
            p.px(17, 10, rgb("2a2018"))
        p.px(14, 15, rgb("c9a53c"))
        p.px(15, 15, rgb("c9a53c"))
        p.edge()
        save("debris", name, p)

    case("suitcase_shut", False)
    case("suitcase_open", True)
    p = new("seats", 36, 30)
    p.shadow(19, 24, 15, 4)
    cloth = ["1e2c3c", "2c4054", "3c566c", "4e6c82"]
    for ox in (5, 20):
        for y in range(6, 18):
            for x in range(ox, ox + 12):
                if not (y < 8 and x in (ox, ox + 11)):
                    p.px(x, y, rgb(cloth[2 if x < ox + 9 else 1]))
        for y in range(8, 10):
            for x in range(ox + 3, ox + 9):
                p.px(x, y, rgb("b4b0a0"))
        for y in range(18, 23):
            for x in range(ox - 1, ox + 12):
                p.px(x, y, rgb(cloth[3 if y < 20 else 1]))
        for y in range(23, 26):
            p.px(ox, y, rgb(METAL[1]))
            p.px(ox + 10, y, rgb(METAL[1]))
    p.edge()
    save("debris", "seats", p)

    def sheet(p, pts, base=3):
        from PIL import ImageDraw
        d = ImageDraw.Draw(p.im)
        d.polygon(pts, fill=rgb(METAL[base]))
        d.line(pts[:len(pts) // 2 + 1], fill=rgb(METAL[5]))

    p = new("wing_sheet", 52, 30)
    p.shadow(27, 23, 22, 4)
    sheet(p, [(3, 16), (20, 6), (47, 9), (50, 15), (38, 22), (30, 19), (24, 24), (8, 22)], 3)
    for x in range(8, 46, 6):
        for y in range(9, 22, 3):
            if p.get(x, y)[3] == 255:
                p.px(x, y, rgb(METAL[1]))
    for x in range(22, 44):
        if p.get(x, 13)[3] == 255:
            p.px(x, 13, rgb("9a4a3a"))
            p.px(x, 14, rgb("9a4a3a"))
    p.edge()
    save("debris", "wing_sheet", p)
    p = new("scraps", 30, 20)
    p.shadow(9, 14, 6, 2, 40)
    sheet(p, [(3, 11), (8, 6), (13, 10), (10, 14)], 3)
    sheet(p, [(17, 15), (21, 11), (27, 13), (24, 16)], 2)
    sheet(p, [(18, 4), (22, 2), (23, 7)], 4)
    for x, y in [(14, 16), (6, 17), (26, 7)]:
        p.px(x, y, rgb(METAL[2]))
        p.px(x + 1, y, rgb(METAL[3]))
    p.edge()
    save("debris", "scraps", p)
    p = new("burn_mark", 56, 32)
    for y in range(32):
        for x in range(56):
            d = ((x - 28) / 27.0) ** 2 + ((y - 16) / 15.0) ** 2 + p.r.uniform(-0.18, 0.18)
            if d < 1:
                a = 150 if d < 0.35 else 100 if d < 0.65 else (80 if (x + y) % 2 == 0 else 0)
                p.px(x, y, (16, 12, 10, a))
    for i in range(14):
        p.px(p.r.randint(14, 42), p.r.randint(9, 23), rgb("4a4038"))
    save("debris", "burn_mark", p)


# --- shore -----------------------------------------------------------------

def shore():
    weed = ["1e2a1c", "2e3a22", "42482a", "585a34"]
    for n in (1, 2):
        p = new("seaweed_%d" % n, 34, 12)
        x = 2.0
        while x < 31:
            y = 6 + math.sin(x * 0.4 + n * 1.7) * 2
            p.blob(x, y + p.r.uniform(-1, 1), p.r.uniform(1.2, 2.8), p.r.uniform(0.8, 1.6), weed, 2, 0.3)
            if p.r.random() < 0.4:
                p.blade(x, y, p.r.uniform(2, 3.5), p.r.uniform(-3, 3), weed, 1, 3)
            x += p.r.uniform(2.0, 3.6)
        save("shore", "seaweed_%d" % n, p)
    p = new("shells", 20, 12)
    for x, y, c in [(5, 6, "e4d8c4"), (13, 4, "d8b0a0"), (15, 9, "ece4d4")]:
        p.blob(x, y, 2.4, 1.8, ["a89878", c, c, "f4eee0"], 1)
        p.px(x - 1, y, rgb("a89878"))
        p.px(x + 1, y, rgb("a89878"))
    p.edge(0.7)
    save("shore", "shells", p)


# --- ground patches ---------------------------------------------------------

def patch(name, w, h, colour, alpha, ripple=False):
    """A big soft patch with a ragged, dotted edge."""
    p = new(name, w, h)
    lumps = [(w / 2 + p.r.uniform(-w * 0.18, w * 0.18), h / 2 + p.r.uniform(-h * 0.18, h * 0.18), w * p.r.uniform(0.22, 0.32), h * p.r.uniform(0.22, 0.32)) for i in range(6)]
    for y in range(h):
        for x in range(w):
            d = min(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 for cx, cy, rx, ry in lumps)
            d += p.r.uniform(-0.12, 0.12)
            if d < 0.62 or (d < 0.95 and (x + y) % 2 == 0) or (d < 1.25 and x % 3 == 0 and y % 3 == 0):
                k = 1.0 + (p.r.random() < 0.06) * p.r.choice([-0.12, 0.12])
                if ripple and (y + int(math.sin(x * 0.22) * 2)) % 5 == 0 and d < 0.8:
                    k = 0.9
                p.px(x, y, (int(colour[0] * k), int(colour[1] * k), int(colour[2] * k), alpha))
    save("ground", name, p, crop=False)


def ground():
    for n in (1, 2):
        patch("dark_grass_%d" % n, 96, 60, rgb("384e2a"), 150)
        patch("dry_grass_patch_%d" % n, 80, 52, rgb("9a9250"), 130)
        patch("bare_earth_%d" % n, 60, 38, rgb("846a46"), 165)
    patch("sand_ripples", 72, 40, rgb("c0ae84"), 120, ripple=True)
    for n in range(1, 5):
        p = new("grass_edge_%d" % n, 32, 14)
        x = 0.0
        while x < 32:
            p.blob(x, 4 + p.r.uniform(-1.5, 1.5), p.r.uniform(2, 4.5), p.r.uniform(2, 3.5), ["485c33", "4e6236", "5c7440", "5c7440", "6e824a"], 2, 0.3)
            if p.r.random() < 0.6:
                p.blade(x, 9 + p.r.uniform(-1, 3), p.r.uniform(2, 5), p.r.uniform(-2, 2), GREEN, 2, 3)
            x += p.r.uniform(2.0, 4.0)
        save("ground", "grass_edge_%d" % n, p)


# --- things that move -----------------------------------------------------

def movers():
    for name, wing, body in [("butterfly", "e0c060", "3a2a1c"), ("dragonfly", "b8dce0", "2c5c6c")]:
        for f in (1, 2):
            p = new(name, 7, 6)
            if name == "butterfly":
                span = 3 if f == 1 else 1
                for s in (-1, 1):
                    for k in range(1, span + 1):
                        for y in (1, 2, 3):
                            p.px(3 + s * k, y + (k == span and y == 1), rgb(wing))
                        p.px(3 + s * k, 4, rgb("c89840"))
                for y in range(1, 5):
                    p.px(3, y, rgb(body))
            else:
                for s in (-1, 1):
                    for k in range(1, 4):
                        p.px(3 + s * k, 2 - (k // 3 if f == 1 else -(k // 3)), rgb(wing, 210))
                        p.px(3 + s * k, 3, rgb(wing, 150))
                for y in range(0, 6):
                    p.px(3, y, rgb(body))
            save("movers", "%s_%d" % (name, f), p, crop=False)
    for f in (1, 2):
        p = new("leaf", 7, 7)
        p.leaf(1, 5 if f == 1 else 3, -0.6 if f == 1 else 0.2, 5, 3, GREEN, 3, rib=False)
        save("movers", "leaf_%d" % f, p, crop=False)


def sheet_of_all(path):
    """Every piece side by side at 4x, on the game's grass green, with names."""
    from PIL import ImageDraw
    names = [k for k in OUT]
    cols = 9
    cw, ch = 240, 150
    rows = (len(names) + cols) // cols
    sheet = Image.new("RGB", (cols * cw, rows * ch), (92, 116, 64))
    d = ImageDraw.Draw(sheet)
    surv = Image.open(os.path.join(ROOT, "survivor", "down.png")).convert("RGBA")
    surv = surv.crop((0, 0, surv.height, surv.height)) if surv.width > surv.height else surv
    for i, k in enumerate(["survivor"] + names):
        x, y = (i % cols) * cw, (i // cols) * ch
        im = surv if k == "survivor" else OUT[k]
        z = 2 if im.width > 56 else 4
        big = im.resize((im.width * z, im.height * z), Image.NEAREST)
        sheet.paste(big, (x + (cw - big.width) // 2, y + max(2, ch - 18 - big.height)), big)
        d.text((x + 6, y + ch - 14), k.split("/")[-1], fill=(240, 240, 225))
    sheet.save(path)


if __name__ == "__main__":
    plants()
    wood()
    rocks()
    debris()
    shore()
    ground()
    movers()
    print(len(OUT), "pieces")
    import sys
    if len(sys.argv) > 1:
        sheet_of_all(sys.argv[1])
