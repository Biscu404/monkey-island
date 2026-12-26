"""Draws the campfire's flames, embers, log and charcoal heaps: python tools/fire_art.py
1 pixel = 2 world units, like the rest of the alpha art. Redrawing overwrites art/builds/fire_*.png and charcoal_*.png."""
import math, os, random
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "art", "builds")


def c(s, a=255):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


RED, ORANGE, YELLOW = c("c45a2a"), c("eb9638"), c("ffd56c")
BLACK, DARK, CHAR = c("1c1a19"), c("2b2724"), c("46413d")
WOOD = [c("5d3f29"), c("8a623c"), c("b48854")]


def flames(w, h, frame, tongues):
    """One frame: a few tongues with a red edge, orange body and yellow heart."""
    im = Image.new("RGBA", (w, h))
    for y in range(h):
        for x in range(w):
            best = 0.0
            for i, (cx, th, tw) in enumerate(tongues):
                sway = math.sin(frame * 2.1 + i * 1.7)
                tall = th * (1.0 + 0.14 * math.sin(frame * 2.1 + i * 2.6))
                up = (h - 1 - y) / tall
                if up >= 1.0:
                    continue
                mid = cx + sway * up * up * 2.0
                half = tw * (1.0 - up) ** 0.7 * (0.75 + 0.5 * min(1.0, up * 3.0))
                if half > 0:
                    best = max(best, 1.0 - abs(x + 0.5 - mid) / half - up * 0.25)
            if best > 0.5:
                im.putpixel((x, y), YELLOW)
            elif best > 0.22:
                im.putpixel((x, y), ORANGE)
            elif best > 0.0:
                im.putpixel((x, y), RED)
    return im


def strip(name, w, h, tongues):
    im = Image.new("RGBA", (w * 3, h))
    for f in range(3):
        im.paste(flames(w, h, f, tongues), (w * f, 0))
    im.save(os.path.join(OUT, name + ".png"))


strip("fire_low", 12, 10, [(6.0, 9, 3.2), (3.5, 6, 2.2), (8.5, 5, 2.2)])
strip("fire_big", 24, 20, [(12.0, 18, 5.5), (6.5, 13, 4.0), (17.5, 12, 4.0), (10.0, 9, 3.5), (15.0, 8, 3.0)])

# embers: a bed of glowing bits with a soft orange wash around it
random.seed(7)
im = Image.new("RGBA", (20, 12))
for y in range(12):
    for x in range(20):
        d = math.hypot((x - 9.5) / 9.5, (y - 5.5) / 5.5)
        if d < 1.0:
            im.putpixel((x, y), c("c45a2a", int(110 * (1.0 - d))))
for _ in range(26):
    x, y = int(random.gauss(9.5, 2.8)), int(random.gauss(6, 1.6))
    if 2 <= x < 18 and 2 <= y < 10:
        im.putpixel((x, y), random.choice([RED, ORANGE, ORANGE, YELLOW, CHAR]))
im.save(os.path.join(OUT, "fire_embers.png"))


def log(name, tones, crack):
    im = Image.new("RGBA", (18, 7))
    lo, mid, hi = tones
    for x in range(1, 17):
        for y in range(1, 6):
            im.putpixel((x, y), lo if y >= 4 else hi if y == 2 else mid)
    for x in range(1, 17):
        im.putpixel((x, 0), BLACK)
        im.putpixel((x, 6), BLACK)
    for y in range(1, 6):
        im.putpixel((0, y), BLACK)
        im.putpixel((17, y), BLACK)
        im.putpixel((15, y), hi if 1 < y < 5 else mid)
    for x, y in crack:
        im.putpixel((x, y), ORANGE)
    im.save(os.path.join(OUT, name + ".png"))


log("fire_log", WOOD, [])
log("fire_log_black", [BLACK, DARK, CHAR], [(5, 2), (5, 3), (6, 4), (11, 1), (11, 2), (12, 3), (12, 4)])

# charcoal heaps of 2, 4 and 6 pieces, and the pixels of their edges that glow (white, tinted by the game)
for n, (w, h) in enumerate([(9, 6), (13, 8), (17, 10)], 1):
    random.seed(n * 31)
    heap = Image.new("RGBA", (w, h))
    edge = Image.new("RGBA", (w, h))
    for y in range(h):
        for x in range(w):
            dx, up = (x + 0.5 - w / 2.0) / (w / 2.0), (h - y - 0.5) / h
            if dx * dx + (up * 1.05) ** 2 < 1.0 - random.random() * 0.12:
                heap.putpixel((x, y), random.choice([BLACK, BLACK, DARK, CHAR]))
    solid = lambda x, y: 0 <= x < w and 0 <= y < h and heap.getpixel((x, y))[3] > 0
    for y in range(h):
        for x in range(w):
            if solid(x, y) and (not solid(x, y - 1) or not solid(x - 1, y) or not solid(x + 1, y) or y == h - 1):
                if random.random() < 0.7:
                    edge.putpixel((x, y), c("ffffff"))
            elif solid(x, y) and random.random() < 0.07:
                edge.putpixel((x, y), c("ffffff"))
    heap.save(os.path.join(OUT, "charcoal_heap_%d.png" % n))
    edge.save(os.path.join(OUT, "charcoal_glow_%d.png" % n))
