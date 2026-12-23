#!/usr/bin/env python3
"""Paints the placeholder art for materials, cooked fish and builds, one PNG each, in the island's muted colours.
A file that already exists is left alone, so an artist's replacement is never painted over (--force repaints all).

    python tools/gen_placeholders.py
"""
import os, random, sys
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INK = (34, 30, 26, 255)
WOOD, WOOD_D, WOOD_L = (122, 92, 62), (84, 64, 42), (150, 118, 80)
STONE, STONE_D, STONE_L = (132, 132, 126), (96, 96, 92), (170, 168, 156)
LEAF, LEAF_D, LEAF_L = (96, 126, 66), (62, 88, 48), (134, 160, 84)
MOSS, MOSS_L = (110, 138, 62), (150, 170, 86)
DRY, DRY_D, DRY_L = (188, 160, 96), (146, 120, 70), (214, 192, 128)
FISH, FISH_D = (176, 126, 74), (122, 82, 50)
FLAME, FLAME_M, FLAME_L = (206, 92, 46), (232, 142, 58), (250, 208, 110)
ASH, CHAR = (150, 146, 138), (52, 44, 38)
RUST, RUST_D, SEED = (166, 92, 40), (120, 64, 30), (248, 236, 196)


def outline(img):
    """A one-pixel dark edge round whatever was drawn, so it reads on any ground."""
    px = img.load()
    w, h = img.size
    edge = []
    for y in range(h):
        for x in range(w):
            if px[x, y][3] == 0 and any(0 <= x + i < w and 0 <= y + j < h and px[x + i, y + j][3] > 0 and px[x + i, y + j] != INK
                                        for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                edge.append((x, y))
    for p in edge:
        px[p] = INK
    return img


def canvas(w, h):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def branch():
    img, d = canvas(16, 16)
    d.line((2, 12, 13, 4), fill=WOOD, width=2)
    d.line((6, 9, 5, 4), fill=WOOD_D, width=1)
    d.line((9, 7, 13, 9), fill=WOOD_D, width=1)
    d.line((3, 11, 12, 4), fill=WOOD_L, width=1)
    return outline(img)


def stone():
    img, d = canvas(16, 16)
    d.polygon([(3, 12), (2, 8), (5, 5), (10, 4), (13, 7), (13, 12), (9, 13)], fill=STONE)
    d.polygon([(5, 6), (9, 5), (10, 8), (6, 9)], fill=STONE_L)
    d.line((5, 12, 12, 11), fill=STONE_D)
    return outline(img)


def palm_leaf():
    img, d = canvas(16, 16)
    d.polygon([(2, 14), (3, 8), (7, 3), (13, 2), (12, 7), (8, 12)], fill=LEAF)
    d.line((2, 14, 12, 3), fill=LEAF_L)
    for x, y in ((4, 9), (6, 7), (8, 5), (7, 11), (9, 9), (11, 6)):
        d.point((x, y), fill=LEAF_D)
    return outline(img)


def vine():
    img, d = canvas(16, 16)
    d.line([(5, 1), (7, 4), (5, 7), (8, 10), (6, 14)], fill=LEAF_D, width=1)
    d.line([(10, 1), (9, 5), (11, 8), (10, 12)], fill=LEAF_D, width=1)
    for x, y in ((3, 4), (8, 6), (3, 9), (9, 12), (11, 3), (12, 10)):
        d.ellipse((x, y, x + 2, y + 1), fill=LEAF_L)
    return outline(img)


def moss():
    img, d = canvas(16, 16)
    r = random.Random(4)
    for x, y, s in ((3, 8, 3), (6, 6, 4), (9, 9, 3), (5, 10, 3), (10, 7, 2)):
        d.ellipse((x, y, x + s, y + s - 1), fill=MOSS)
    for _ in range(12):
        d.point((r.randint(4, 12), r.randint(7, 11)), fill=MOSS_L)
    return outline(img)


def dry_grass():
    """Rust-brown stems with pale seed heads on a dark patch: the sand is pale yellow, so the tuft must not be."""
    img, d = canvas(16, 16)
    d.ellipse((2, 11, 13, 15), fill=(92, 62, 36))
    for x0, x1, y1, c in ((6, 1, 6, RUST_D), (7, 3, 2, RUST), (8, 8, 1, RUST), (9, 12, 2, RUST), (10, 14, 6, RUST_D), (7, 5, 4, RUST_D), (9, 10, 4, RUST_D)):
        d.line((x0, 13, x1, y1), fill=c, width=1)
    for x, y in ((1, 5), (3, 1), (8, 0), (12, 1), (14, 5)):
        d.rectangle((x, y, x, y + 1), fill=SEED)
    return outline(img)


def cooked(big):
    img, d = canvas(16, 16)
    x0, x1 = (1, 12) if big else (3, 11)
    d.ellipse((x0, 5 if big else 6, x1, 11 if big else 10), fill=FISH)
    d.polygon([(x1 - 1, 8), (x1 + 3, 5), (x1 + 3, 11)], fill=FISH_D)
    for x in range(x0 + 3, x1 - 1, 2):
        d.line((x, 7, x - 1, 9), fill=FISH_D)
    d.point((x0 + 2, 7), fill=INK)
    return outline(img)


def fire(lit):
    img, d = canvas(24, 24)
    for x, y in ((3, 17), (7, 20), (12, 21), (17, 20), (19, 17), (6, 15), (16, 15)):   # ring of stones
        d.ellipse((x - 2, y - 2, x + 3, y + 1), fill=STONE if (x + y) % 2 else STONE_D)
    d.line((6, 19, 17, 15), fill=WOOD_D, width=2)
    d.line((6, 15, 17, 19), fill=WOOD, width=2)
    if lit:
        d.polygon([(7, 16), (8, 9), (10, 12), (12, 3), (14, 11), (16, 8), (17, 16), (12, 18)], fill=FLAME)
        d.polygon([(9, 16), (10, 11), (12, 8), (14, 13), (15, 16), (12, 17)], fill=FLAME_M)
        d.polygon([(11, 16), (12, 12), (13, 16)], fill=FLAME_L)
    else:
        d.ellipse((7, 14, 17, 19), fill=ASH)
        for x, y in ((9, 16), (12, 15), (14, 17), (11, 17)):
            d.rectangle((x, y, x + 1, y), fill=CHAR)
    return outline(img)


def stash():
    img, d = canvas(24, 20)
    d.rectangle((3, 8, 20, 17), fill=WOOD_D)
    d.rectangle((4, 9, 19, 16), fill=WOOD)
    d.polygon([(1, 9), (6, 3), (13, 6), (18, 2), (22, 9), (12, 11)], fill=LEAF)
    d.line((2, 9, 8, 5), fill=LEAF_L)
    d.line((13, 9, 19, 4), fill=LEAF_L)
    d.line((8, 8, 12, 10), fill=LEAF_D)
    d.line((4, 13, 19, 13), fill=WOOD_D)
    return outline(img)


def wall():
    img, d = canvas(16, 24)
    d.rectangle((0, 7, 15, 22), fill=LEAF_D)
    r = random.Random(9)
    for _ in range(26):
        x, y = r.randint(0, 13), r.randint(5, 19)
        d.ellipse((x, y, x + 3, y + 2), fill=r.choice((LEAF, LEAF, LEAF_L, MOSS)))
    for x in (2, 13):   # the two branch posts
        d.line((x, 5, x, 22), fill=WOOD, width=2)
    d.line((0, 14, 15, 13), fill=WOOD_D)   # the vine that ties it
    return outline(img)


BERRY, BERRY_L = (162, 58, 84), (208, 108, 128)
WATER, WATER_D, WATER_L = (78, 120, 120), (46, 80, 88), (150, 186, 180)
MUD, MUD_D = (128, 108, 84), (98, 82, 64)


def berries():
    img, d = canvas(16, 16)
    d.line((8, 3, 8, 7), fill=LEAF_D)
    d.ellipse((8, 2, 12, 5), fill=LEAF)
    for x, y in ((3, 7), (8, 6), (6, 10), (10, 9)):
        d.ellipse((x, y, x + 4, y + 4), fill=BERRY)
        d.point((x + 1, y + 1), fill=BERRY_L)
    return outline(img)


def bush(full):
    img, d = canvas(32, 24)
    for box, col in (((2, 8, 18, 22), LEAF_D), ((13, 7, 30, 22), LEAF_D), ((7, 3, 24, 19), LEAF), ((10, 4, 18, 11), LEAF_L)):
        d.ellipse(box, fill=col)
    if full:
        for x, y in ((6, 12), (11, 7), (15, 14), (19, 8), (23, 14), (9, 17), (20, 18), (26, 11)):
            d.ellipse((x, y, x + 2, y + 2), fill=BERRY)
            d.point((x, y), fill=BERRY_L)
    return outline(img)


def pool(full):
    img, d = canvas(32, 20)
    d.ellipse((2, 3, 29, 17), fill=STONE_D)
    d.ellipse((4, 5, 27, 15), fill=WATER_D if full else MUD_D)
    d.ellipse((7, 7, 24, 14), fill=WATER if full else MUD)
    if full:
        d.line((10, 9, 15, 9), fill=WATER_L)
        d.line((17, 12, 21, 12), fill=WATER_L)
    else:
        d.line((11, 9, 15, 12), fill=MUD_D)
        d.line((15, 12, 20, 10), fill=MUD_D)
    for x, y in ((2, 8), (8, 2), (22, 2), (28, 9), (20, 16), (8, 15)):
        d.ellipse((x, y, x + 3, y + 2), fill=STONE)
    return outline(img)


def fished_out():
    """Calm water with one dull ring: no bubbles, no fish."""
    img, d = canvas(32, 16)
    d.ellipse((2, 2, 29, 13), outline=(96, 128, 134, 150))
    d.line((11, 8, 20, 8), fill=(96, 128, 134, 150))
    return img


# --- unfinished builds: one picture per material put in, plus a faint outline of the whole thing ---------------

def fire_stones(spots):
    img, d = canvas(24, 24)
    for x, y in spots:
        d.ellipse((x - 2, y - 2, x + 3, y + 1), fill=STONE if (x + y) % 2 else STONE_D)
    return outline(img)


def fire_log(line, col):
    img, d = canvas(24, 24)
    d.line(line, fill=col, width=2)
    return outline(img)


def fire_grass():
    img, d = canvas(24, 24)
    for x1, y1 in ((8, 13), (10, 10), (12, 9), (14, 11), (16, 14)):
        d.line((12, 18, x1, y1), fill=DRY_L if x1 % 4 else DRY)
    return outline(img)


def half(img, left):
    """Keeps one half of a picture."""
    w, h = img.size
    ImageDraw.Draw(img).rectangle((w // 2, 0, w, h) if left else (0, 0, w // 2 - 1, h), fill=(0, 0, 0, 0))
    return img


def wall_leaves():
    img, d = canvas(16, 24)
    d.rectangle((0, 7, 15, 22), fill=LEAF_D)
    r = random.Random(9)
    for _ in range(20):
        x, y = r.randint(0, 13), r.randint(5, 19)
        d.ellipse((x, y, x + 3, y + 2), fill=r.choice((LEAF, LEAF, LEAF_L)))
    return outline(img)


def wall_post(x):
    img, d = canvas(16, 24)
    d.line((x, 5, x, 22), fill=WOOD, width=2)
    return outline(img)


def wall_vine():
    img, d = canvas(16, 24)
    d.line((0, 14, 15, 13), fill=WOOD_L, width=2)
    return outline(img)


def wall_moss():
    img, d = canvas(16, 24)
    for x, y in ((4, 8), (9, 17), (6, 19), (10, 9)):
        d.ellipse((x, y, x + 3, y + 2), fill=MOSS_L)
    return outline(img)


FIRE_PARTS = {
    "stone_1": lambda: fire_stones(((3, 17), (6, 15), (7, 20), (12, 21))),
    "stone_2": lambda: fire_stones(((16, 15), (19, 17), (17, 20))),
    "branch_1": lambda: fire_log((6, 19, 17, 15), WOOD_D),
    "branch_2": lambda: fire_log((6, 15, 17, 19), WOOD),
    "dry_grass_1": fire_grass,
}
STASH_PARTS = {"palm_leaf_1": lambda: half(stash(), True), "palm_leaf_2": lambda: half(stash(), False)}
WALL_PARTS = {
    "palm_leaf_1": wall_leaves, "branch_1": lambda: wall_post(2), "branch_2": lambda: wall_post(13),
    "vine_1": wall_vine, "moss_1": wall_moss,
}


def silhouette(parts):
    """A thin pale line round every part, so what is still missing shows where it will go."""
    pics = [paint() for paint in parts.values()]
    img, _ = canvas(*pics[0].size)
    px = img.load()
    w, h = img.size
    for pic in pics:
        a = pic.load()
        for y in range(h):
            for x in range(w):
                if a[x, y][3] and any(not (0 <= x + i < w and 0 <= y + j < h) or not a[x + i, y + j][3]
                                      for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    px[x, y] = (255, 244, 190, 170)
    return img


ART = {
    "items/berries": berries, "spots/berry_bush": lambda: bush(True), "spots/berry_bush_empty": lambda: bush(False),
    "spots/water_pool": lambda: pool(True), "spots/water_pool_empty": lambda: pool(False), "spots/fish_empty": fished_out,
    "materials/branch": branch, "materials/stone": stone, "materials/palm_leaf": palm_leaf, "materials/vine": vine,
    "materials/moss": moss, "materials/dry_grass": dry_grass,
    "items/cooked_fish": lambda: cooked(False), "items/cooked_big_fish": lambda: cooked(True),
    "builds/campfire_lit": lambda: fire(True), "builds/campfire_out": lambda: fire(False),
    "builds/leaf_stash": stash, "builds/leaf_wall": wall,
}

for kind, parts in (("campfire", FIRE_PARTS), ("leaf_stash", STASH_PARTS), ("leaf_wall", WALL_PARTS)):
    ART["builds/%s_outline" % kind] = lambda parts=parts: silhouette(parts)
    for part, paint in parts.items():
        ART["builds/%s_part_%s" % (kind, part)] = paint

if __name__ == "__main__":
    for name, paint in ART.items():
        out = os.path.join(ROOT, "art", name + ".png")
        if os.path.exists(out) and "--force" not in sys.argv:
            print("kept ", out)
            continue
        os.makedirs(os.path.dirname(out), exist_ok=True)
        paint().save(out)
        print("wrote", out)
