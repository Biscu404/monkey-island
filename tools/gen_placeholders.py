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

# --- tools, new materials, small trees and the new builds -----------------------------------

FLINT, FLINT_D, FLINT_L = (84, 90, 102), (54, 58, 70), (150, 160, 176)
ROPE, ROPE_D = (182, 152, 96), (132, 106, 66)
FIBRE, FIBRE_D = (170, 188, 110), (116, 138, 74)
RESIN, RESIN_L = (214, 138, 40), (250, 204, 110)
CUT = (196, 166, 116)


def art(w, h, draw):
    img, d = canvas(w, h)
    draw(d)
    return outline(img)


def flint():
    # A glossy black shard with a pale chalky crust and a white glint: nothing like the round grey stone.
    black, crust = (26, 24, 34), (214, 160, 92)
    return art(16, 16, lambda d: (d.polygon([(2, 13), (5, 3), (9, 6), (13, 2), (14, 8), (9, 13)], fill=black),
                                  d.polygon([(2, 13), (9, 13), (14, 8), (9, 11), (4, 11)], fill=crust),
                                  d.line((5, 9, 6, 5), fill=(255, 255, 255)),
                                  d.line((11, 6, 13, 4), fill=(178, 196, 255))))


def log():
    def f(d):
        d.line((3, 11, 12, 6), fill=WOOD, width=5)
        d.line((3, 10, 11, 5), fill=WOOD_L)
        d.ellipse((10, 4, 14, 8), fill=CUT)
        d.point((12, 6), fill=WOOD_D)
    return art(16, 16, f)


def resin():
    return art(16, 16, lambda d: (d.ellipse((4, 7, 11, 13), fill=RESIN), d.polygon([(5, 9), (8, 3), (10, 9)], fill=RESIN),
                                    d.ellipse((6, 8, 8, 10), fill=RESIN_L)))


def fibre():
    def f(d):
        for x in (4, 6, 8, 10, 12):
            d.line((8, 8, x, 2), fill=FIBRE)
            d.line((8, 8, 16 - x, 14), fill=FIBRE_D)
        d.line((5, 8, 11, 8), fill=ROPE_D, width=2)
    return art(16, 16, f)


def rope():
    def f(d):
        for box, col in (((2, 6, 13, 13), ROPE_D), ((2, 4, 13, 11), ROPE), ((5, 6, 10, 9), ROPE_D)):
            d.ellipse(box, outline=col, width=2)
        d.line((12, 8, 14, 14), fill=ROPE, width=1)
    return art(16, 16, f)


def plank():
    def f(d):
        for y in (4, 9):
            d.rectangle((1, y, 14, y + 3), fill=CUT)
            d.line((1, y + 3, 14, y + 3), fill=WOOD)
            d.point((3, y + 1), fill=WOOD_D)
            d.point((12, y + 1), fill=WOOD_D)
    return art(16, 16, f)


def handle(d):
    d.line((3, 14, 11, 3), fill=WOOD, width=2)


def axe_head(col, light):
    def f(d):
        d.polygon([(7, 2), (12, 0), (15, 5), (12, 9), (10, 6)], fill=col)
        d.line((12, 1, 14, 5), fill=light)
    return f


def binding(d):
    d.line((8, 4, 12, 7), fill=ROPE, width=2)


def rod_pole(d):
    d.line((2, 14, 13, 2), fill=WOOD_L, width=1)
    d.line((2, 14, 6, 10), fill=WOOD, width=2)


def rod_line(d):
    d.line((13, 2, 13, 11), fill=(226, 224, 208))
    d.point((13, 12), fill=RUST)


def axe(col, light):
    return art(16, 16, lambda d: (handle(d), axe_head(col, light)(d), binding(d)))


def rod():
    return art(16, 16, lambda d: (rod_pole(d), rod_line(d)))


def small_tree():
    def f(d):
        d.line((15, 22, 16, 38), fill=WOOD, width=3)
        d.line((14, 24, 15, 38), fill=WOOD_D)
        for box, col in (((3, 9, 20, 25), LEAF_D), ((12, 8, 29, 24), LEAF_D), ((7, 2, 25, 20), LEAF), ((10, 4, 19, 12), LEAF_L)):
            d.ellipse(box, fill=col)
        for x, y in ((8, 17), (22, 14), (14, 21), (20, 7)):
            d.ellipse((x, y, x + 3, y + 2), fill=LEAF_D)
    return art(32, 40, f)


def stump():
    def f(d):
        d.rectangle((5, 6, 10, 11), fill=WOOD)
        d.ellipse((5, 3, 10, 8), fill=CUT)
        d.point((7, 5), fill=WOOD_D)
        d.line((3, 12, 6, 10), fill=WOOD_D)
        d.line((12, 12, 10, 10), fill=WOOD_D)
    return art(16, 14, f)


def table_leg(d):
    for x in (4, 19):
        d.line((x, 10, x, 21), fill=WOOD_D, width=2)


def table_top(d):
    d.rectangle((2, 7, 21, 12), fill=CUT)
    d.line((2, 12, 21, 12), fill=WOOD)
    d.line((8, 8, 14, 9), fill=WOOD_D)


def table_tie(d):
    d.line((5, 8, 5, 14), fill=ROPE, width=2)
    d.line((18, 8, 18, 14), fill=ROPE, width=2)


TABLE_PARTS = {"log_1": lambda: art(24, 24, table_leg), "log_2": lambda: art(24, 24, table_top),
               "fibre_1": lambda: art(24, 24, table_tie)}


def wall_log(x):
    def f(d):
        d.rectangle((x, 4, x + 4, 22), fill=WOOD)
        d.line((x + 1, 5, x + 1, 22), fill=WOOD_L)
        d.ellipse((x, 2, x + 4, 6), fill=CUT)
    return art(16, 24, f)


LOG_WALL_PARTS = {"log_1": lambda: wall_log(0), "log_2": lambda: wall_log(5), "log_3": lambda: wall_log(11),
                  "rope_1": lambda: art(16, 24, lambda d: d.line((0, 13, 15, 13), fill=ROPE, width=2))}


def chest_board(y, col):
    return lambda: art(24, 20, lambda d: (d.rectangle((3, y, 20, y + 2), fill=col), d.line((3, y + 2, 20, y + 2), fill=WOOD_D)))


CHEST_PARTS = {"plank_1": chest_board(14, WOOD), "plank_2": chest_board(11, WOOD_L), "plank_3": chest_board(8, WOOD),
               "plank_4": chest_board(4, CUT),
               "rope_1": lambda: art(24, 20, lambda d: (d.line((6, 4, 6, 17), fill=ROPE, width=2),
                                                          d.line((17, 4, 17, 17), fill=ROPE, width=2))),
               "resin_1": lambda: art(24, 20, lambda d: d.ellipse((10, 9, 13, 13), fill=RESIN))}


def whole(parts):
    """The finished picture: every part, back to front."""
    pics = [p() for p in parts.values()]
    img = pics[0]
    for pic in pics[1:]:
        img.alpha_composite(pic)
    return img


def part16(draw):
    return lambda: art(16, 16, draw)


def rope_loop(y):
    return part16(lambda d: d.ellipse((2, y, 13, y + 6), outline=ROPE, width=2))


ITEM_PARTS = {
    "fibre": {"vine_1": vine, "palm_leaf_1": palm_leaf},
    "rope": {"fibre_1": rope_loop(2), "fibre_2": rope_loop(5), "fibre_3": rope_loop(8)},
    "plank": {"log_1": log},
    "stone_axe": {"branch_1": part16(handle), "stone_1": part16(axe_head(STONE, STONE_L)), "fibre_1": part16(binding)},
    "flint_axe": {"branch_1": part16(handle), "flint_1": part16(axe_head(FLINT, FLINT_L)), "fibre_1": part16(binding)},
    "fishing_rod": {"branch_1": part16(rod_pole), "fibre_1": part16(rod_line)},
}

ART.update({
    "materials/flint": flint, "materials/log": log, "materials/resin": resin, "materials/fibre": fibre,
    "materials/rope": rope, "materials/plank": plank, "items/stone_axe": lambda: axe(STONE, STONE_L),
    "items/flint_axe": lambda: axe(FLINT, FLINT_L), "items/fishing_rod": rod, "spots/small_tree": small_tree,
    "spots/small_tree_stump": stump, "builds/crafting_table": lambda: whole(TABLE_PARTS),
    "builds/log_wall": lambda: whole(LOG_WALL_PARTS), "builds/chest": lambda: whole(CHEST_PARTS),
})

# --- coconuts, fire, torches and clay ----------------------------------------------
BROWN, BROWN_D, MEAT = (130, 90, 56), (86, 58, 36), (232, 222, 196)
CLAY, CLAY_D = (176, 104, 74), (132, 72, 52)
METAL, METAL_D, METAL_L = (160, 168, 172), (104, 112, 120), (220, 226, 228)


def cup(d, inside):
    d.pieslice((2, 1, 13, 14), 0, 180, fill=BROWN)
    d.ellipse((2, 5, 13, 10), fill=BROWN_D)
    d.ellipse((3, 6, 12, 9), fill=inside)


def half_coconut():
    return art(16, 16, lambda d: (cup(d, MEAT), d.ellipse((6, 7, 9, 8), fill=(206, 222, 214))))


def shell():
    return art(16, 16, lambda d: cup(d, BROWN))


def shell_water():
    return art(16, 16, lambda d: (cup(d, (94, 160, 190)), d.line((5, 7, 7, 7), fill=(196, 232, 240))))


def husk():
    def f(d):
        for a in ((2, 11, 9, 4), (4, 13, 13, 6), (7, 13, 14, 10), (2, 8, 7, 5)):
            d.line(a, fill=WOOD_L, width=2)
        d.line((4, 12, 11, 7), fill=WOOD_D)
    return art(16, 16, f)


def tinder():
    def f(d):
        r = random.Random(7)
        for _ in range(22):
            x, y = r.randint(3, 11), r.randint(6, 12)
            d.line((x, y, x + r.randint(-2, 3), y + r.randint(-3, 1)), fill=r.choice((DRY, DRY_L, DRY_D)))
    return art(16, 16, f)


def fire_bow():
    def f(d):
        d.line([(3, 14), (1, 10), (2, 6), (6, 2), (10, 1), (14, 3)], fill=WOOD, width=2)   # the bent branch
        d.line((3, 14, 14, 3), fill=(232, 226, 200))                                          # the taut string
        d.line((6, 7, 12, 13), fill=WOOD_L, width=2)                                          # the spindle it turns
    return art(16, 16, f)


def steel():
    return art(16, 16, lambda d: (d.polygon([(2, 12), (6, 4), (14, 3), (11, 7), (13, 10), (7, 13)], fill=METAL),
                                  d.line((6, 5, 12, 4), fill=METAL_L), d.line((4, 12, 11, 9), fill=METAL_D),
                                  d.point((7, 9), fill=METAL_D), d.point((10, 6), fill=METAL_D)))


def clay():
    return art(16, 16, lambda d: (d.ellipse((2, 7, 13, 13), fill=CLAY_D), d.ellipse((4, 4, 11, 11), fill=CLAY),
                                  d.line((6, 6, 8, 5), fill=(214, 148, 112))))


def torch_stick(d):
    d.line((5, 14, 9, 6), fill=WOOD, width=2)


def torch_resin(d):
    d.ellipse((8, 4, 11, 7), fill=RESIN)


def torch_grass(d):
    d.polygon([(6, 6), (8, 1), (13, 3), (11, 8)], fill=DRY)


def torch_tie(d):
    d.line((7, 6, 11, 8), fill=FIBRE, width=2)


def torch(lit):
    def f(d):
        torch_stick(d)
        torch_grass(d)
        torch_resin(d)
        torch_tie(d)
        if lit:
            d.polygon([(7, 5), (6, 2), (9, 3), (10, 0), (12, 3), (14, 2), (13, 7), (10, 8)], fill=FLAME)
            d.polygon([(8, 5), (10, 2), (12, 6), (10, 7)], fill=FLAME_M)
            d.point((10, 5), fill=FLAME_L)
    return art(16, 16, f)


def flame():
    return art(12, 16, lambda d: (d.polygon([(6, 1), (10, 8), (9, 13), (6, 14), (2, 12), (2, 7), (4, 9)], fill=FLAME),
                                  d.polygon([(6, 6), (8, 10), (6, 13), (4, 11)], fill=FLAME_M), d.point((6, 11), fill=FLAME_L)))


def smoke():
    img, d = canvas(12, 12)
    for box in ((1, 4, 7, 10), (4, 1, 10, 7), (5, 5, 10, 10)):
        d.ellipse(box, fill=(150, 146, 140, 150))
    return img


def wall_clay():
    img, d = canvas(16, 16)
    for box in ((1, 3, 7, 7), (8, 6, 14, 11), (3, 10, 8, 14), (10, 1, 13, 4)):
        d.ellipse(box, fill=CLAY + (235,))
        d.line((box[0] + 1, box[3], box[2] - 1, box[3]), fill=CLAY_D + (235,))
    return img


def wall_resin():
    img, d = canvas(16, 16)
    for x, y in ((3, 4), (11, 3), (7, 9), (12, 11), (2, 11)):
        d.ellipse((x, y, x + 2, y + 3), fill=RESIN)
        d.point((x + 1, y + 1), fill=RESIN_L)
    return img


ART.update({
    "items/half_coconut": half_coconut, "items/shell": shell, "items/shell_water": shell_water,
    "materials/husk": husk, "materials/tinder": tinder, "items/fire_bow": fire_bow, "materials/steel": steel,
    "materials/clay": clay, "items/torch": lambda: torch(False), "items/torch_lit": lambda: torch(True),
    "builds/flame": flame, "builds/smoke": smoke, "builds/wall_clay": wall_clay, "builds/wall_resin": wall_resin,
})
ITEM_PARTS["torch"] = {"branch_1": part16(torch_stick), "resin_1": part16(torch_resin), "dry_grass_1": part16(torch_grass),
                       "fibre_1": part16(torch_tie)}

# --- drawing on maps and signs (art/ui is the drawing screen) ------------------------------------------------------
def charcoal():
    img, d = canvas(16, 16)
    d.polygon([(2, 11), (4, 7), (9, 6), (11, 9), (9, 12), (4, 13)], fill=CHAR)
    d.polygon([(8, 8), (11, 4), (14, 6), (13, 10), (11, 11)], fill=(34, 30, 28))
    d.line((4, 8, 8, 7), fill=(96, 90, 86))
    d.point((12, 6), fill=(96, 90, 86))
    return outline(img)


def pen(dipped):
    def paint():
        img, d = canvas(16, 16)
        d.line((3, 13, 12, 4), fill=WOOD, width=2)
        d.line((4, 11, 11, 4), fill=WOOD_L)
        d.polygon([(11, 3), (14, 1), (13, 5)], fill=(34, 30, 28) if dipped else CUT)
        if dipped:
            d.line((10, 5, 11, 6), fill=(34, 30, 28))
        return outline(img)
    return paint


def sign_post(d):
    d.rectangle((10, 13, 13, 21), fill=WOOD_D)
    d.line((11, 13, 11, 21), fill=WOOD)


def sign_top(d):
    d.rectangle((2, 3, 21, 8), fill=WOOD_L)
    d.line((3, 4, 20, 4), fill=CUT)
    d.line((2, 8, 21, 8), fill=WOOD_D)
    sign_post(d)


def sign_bottom(d):
    d.rectangle((2, 9, 21, 14), fill=WOOD)
    d.line((3, 10, 20, 10), fill=WOOD_L)
    d.line((2, 14, 21, 14), fill=WOOD_D)
    for x in (4, 19):
        d.point((x, 6), fill=WOOD_D)
        d.point((x, 12), fill=WOOD_D)


SIGN_PARTS = {"plank_1": lambda: art(24, 24, sign_top), "plank_2": lambda: art(24, 24, sign_bottom)}


def planks(w, h, step, base, dark, light, line, seed):
    img = Image.new("RGBA", (w, h), base + (255,))
    d = ImageDraw.Draw(img)
    r = random.Random(seed)
    for y in range(0, h, step):
        d.line((0, y, w, y), fill=light)
        d.line((0, y + step - 2, w, y + step - 2), fill=dark)
        d.line((0, y + step - 1, w, y + step - 1), fill=line)
        for _ in range(w * step // 90):
            x, gy = r.randrange(w), y + 2 + r.randrange(step - 5)
            d.line((x, gy, x + 3 + r.randrange(14), gy), fill=dark if r.randrange(3) else light)
        for x in (3, w - 5):
            d.rectangle((x, y + step // 2 - 1, x + 1, y + step // 2), fill=line)
            d.point((x, y + step // 2 - 1), fill=light)
    return img


def map_paper():
    w, h = 256, 160
    img = Image.new("RGBA", (w, h), (217, 192, 138, 255))
    d = ImageDraw.Draw(img)
    r = random.Random(7)
    for _ in range(w * h // 14):
        x, y = r.randrange(w), r.randrange(h)
        d.line((x, y, x + r.randrange(3), y), fill=r.choice([(207, 180, 124), (227, 205, 156), (210, 184, 129)]))
    edge = (182, 152, 96)
    for x in range(0, w, 2):
        d.rectangle((x, 0, x + 1, r.randrange(3)), fill=edge)
        d.rectangle((x, h - 1 - r.randrange(3), x + 1, h - 1), fill=edge)
    for y in range(0, h, 2):
        d.rectangle((0, y, r.randrange(3), y + 1), fill=edge)
        d.rectangle((w - 1 - r.randrange(3), y, w - 1, y + 1), fill=edge)
    return img


ART.update({
    "materials/charcoal": charcoal, "items/pen": pen(False), "items/pen_charcoal": pen(True),
    "builds/sign": lambda: whole(SIGN_PARTS),
    "ui/draw_frame": lambda: planks(220, 192, 24, (122, 92, 62), (84, 64, 42), (150, 118, 80), (34, 30, 26), 3),
    "ui/sign_board": lambda: planks(128, 76, 19, (182, 152, 96), (150, 118, 80), (196, 166, 116), (84, 64, 42), 5),
    "ui/map_paper": map_paper,
})

for kind, parts in (("sign", SIGN_PARTS), ("campfire", FIRE_PARTS), ("leaf_stash", STASH_PARTS), ("leaf_wall", WALL_PARTS),
                    ("crafting_table", TABLE_PARTS), ("log_wall", LOG_WALL_PARTS), ("chest", CHEST_PARTS),
                    *ITEM_PARTS.items()):
    ART["builds/%s_outline" % kind] = lambda parts=parts: silhouette(parts)
    for part, paint in parts.items():
        ART["builds/%s_part_%s" % (kind, part)] = paint

# --- alarms, plank tiles, bridge supports, the tied survivor, the cutlass ---
TIN, TIN_D, TIN_L = (174, 183, 192), (122, 132, 142), (214, 220, 226)
SHELL_C, SHELL_D, SHELL_L = (112, 72, 40), (78, 48, 26), (150, 104, 62)
WATER_D = (44, 92, 104)
ROPE_C, ROPE_D = (176, 146, 92), (128, 104, 62)


def empty_can():
    img, d = canvas(16, 16)
    d.rectangle((4, 4, 11, 13), fill=TIN)
    d.rectangle((4, 7, 11, 10), fill=TIN_D)
    d.ellipse((4, 2, 11, 6), fill=TIN_L)
    d.ellipse((5, 3, 10, 5), fill=(70, 70, 72))
    return outline(img)


def cutlass():
    img, d = canvas(16, 16)
    d.line([(13, 1), (11, 6), (6, 11)], fill=TIN_L, width=2)
    d.line([(14, 2), (12, 7), (7, 12)], fill=TIN_D, width=1)
    d.line((3, 9, 8, 14), fill=(202, 166, 84), width=2)
    d.line((5, 12, 2, 15), fill=WOOD_D, width=2)
    return outline(img)


def deck(bridge):
    img, d = canvas(16, 16)
    d.rectangle((0, 0, 15, 15), fill=WOOD)
    for x in (0, 4, 8, 12):
        d.line((x, 0, x, 15), fill=WOOD_D)
        d.line((x + 1, 0, x + 1, 15), fill=WOOD_L)
    for y in (2, 13):
        d.line((0, y, 15, y), fill=ROPE_C)
    if bridge:   # the water shows along the sides
        d.line((0, 0, 15, 0), fill=WATER_D)
        d.line((0, 15, 15, 15), fill=WATER_D)
    return img


def support_top():
    img, d = canvas(16, 16)
    d.rectangle((0, 0, 15, 15), fill=STONE)
    d.rectangle((2, 2, 13, 13), fill=WOOD)
    for y in (5, 9):
        d.line((2, y, 13, y), fill=WOOD_D)
    for x, y in ((0, 0), (12, 0), (0, 12), (12, 12)):
        d.ellipse((x, y, x + 3, y + 3), fill=WOOD_D)
        d.point((x + 1, y + 1), fill=ROPE_C)
    return img


def alarm_post():
    img, d = canvas(8, 12)
    d.rectangle((3, 2, 4, 10), fill=WOOD)
    d.line((2, 4, 5, 4), fill=ROPE_C)
    return outline(img)


def shell_at(d, x, y):
    d.pieslice((x, y - 3, x + 6, y + 3), 0, 180, fill=SHELL_C)
    d.line((x + 1, y, x + 5, y), fill=SHELL_L)


def can_at(d, x, y):
    d.rectangle((x + 1, y, x + 4, y + 5), fill=TIN)
    d.line((x + 1, y + 2, x + 4, y + 2), fill=TIN_D)


def alarm_shell():
    img, d = canvas(8, 8)
    d.line((3, 0, 3, 2), fill=ROPE_D)
    shell_at(d, 1, 3)
    return outline(img)


def alarm_can():
    img, d = canvas(8, 10)
    d.line((3, 0, 3, 2), fill=ROPE_D)
    can_at(d, 1, 3)
    return outline(img)


def alarm_moss():
    img, d = canvas(8, 8)
    d.ellipse((1, 1, 6, 6), fill=MOSS)
    d.ellipse((2, 2, 4, 3), fill=MOSS_L)
    return outline(img)


def alarm_line(img_d):
    d = img_d
    d.line((2, 6, 21, 6), fill=ROPE_C)


def alarm_posts(d):
    for x in (1, 21):
        d.rectangle((x, 4, x + 1, 14), fill=WOOD)


def alarm_whole(noise):
    img, d = canvas(24, 16)
    alarm_posts(d)
    alarm_line(d)
    for x in (5, 13):
        (shell_at if noise == "shell" else can_at)(d, x, 8)
    return outline(img)


def layer(w, h, draw):
    def f():
        img, d = canvas(w, h)
        draw(d)
        return outline(img)
    return f


def tied_rope():
    img, d = canvas(18, 12)
    for x in (4, 9, 13):
        d.line((x, 2, x - 1, 9), fill=ROPE_C, width=2)
        d.point((x, 5), fill=ROPE_D)
    return outline(img)


ALARM_PARTS = lambda noise, at: {
    "rope_1": layer(24, 16, lambda d: (alarm_posts(d), alarm_line(d))),
    noise + "_1": layer(24, 16, lambda d: at(d, 5, 8)),
    noise + "_2": layer(24, 16, lambda d: at(d, 13, 8)),
}
ITEM_PARTS["plank_tile"] = {
    "plank_1": layer(16, 16, lambda d: d.rectangle((1, 1, 7, 14), fill=WOOD)),
    "plank_2": layer(16, 16, lambda d: d.rectangle((8, 1, 14, 14), fill=WOOD_L)),
    "rope_1": layer(16, 16, lambda d: [d.line((1, y, 14, y), fill=ROPE_C) for y in (3, 12)]),
}
ITEM_PARTS["bridge_support"] = {
    **{"stone_%d" % (n + 1): layer(16, 16, lambda d, x=1 + (n % 2) * 7, y=11 - (n // 2) * 3: d.rectangle((x, y, x + 5, y + 2), fill=(STONE, STONE_D)[n % 2])) for n in range(4)},
    **{"log_%d" % (n + 1): layer(16, 16, lambda d, x=2 + n * 3: d.rectangle((x, 1, x + 2, 8), fill=(WOOD, WOOD_D)[n % 2])) for n in range(4)},
    "rope_1": layer(16, 16, lambda d: d.line((2, 3, 13, 3), fill=ROPE_C)),
    "rope_2": layer(16, 16, lambda d: d.line((2, 6, 13, 6), fill=ROPE_C)),
}
ITEM_PARTS["shell_alarm"] = ALARM_PARTS("shell", shell_at)
ITEM_PARTS["can_alarm"] = ALARM_PARTS("empty_can", can_at)
ART.update({
    "items/empty_can": empty_can, "items/cutlass": cutlass, "survivor/tied_rope": tied_rope,
    "builds/plank_floor": lambda: deck(False), "builds/plank_bridge": lambda: deck(True), "builds/bridge_support": support_top,
    "builds/alarm_post": alarm_post, "builds/alarm_shell": alarm_shell, "builds/alarm_can": alarm_can,
    "builds/alarm_moss": alarm_moss, "builds/shell_alarm": lambda: alarm_whole("shell"), "builds/can_alarm": lambda: alarm_whole("can"),
})
for kind in ("plank_tile", "bridge_support", "shell_alarm", "can_alarm"):
    ART["builds/%s_outline" % kind] = lambda kind=kind: silhouette(ITEM_PARTS[kind])
    for part, paint in ITEM_PARTS[kind].items():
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
