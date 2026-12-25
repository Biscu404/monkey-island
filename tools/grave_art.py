"""The grave: board, mound, heap of earth, moss and dust puffs, one file each (docs/art-list.md).
Adapted from the example art in the grave plan. Run from the repo root: python tools/grave_art.py.
The game draws every one of these at twice its size. Overwrites its own files only."""
import random
from PIL import Image

HI, LT, MD, SH, DK = (200, 167, 104), (180, 142, 90), (160, 121, 74), (132, 94, 58), (100, 70, 45)
OL = (58, 40, 28)
E_OL, E_D, E_M, E_L, E_H = (58, 40, 28), (84, 58, 38), (112, 80, 52), (134, 98, 64), (150, 112, 74)
MOSS = ((84, 104, 48), (108, 128, 58))
TOP = [3, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 3]   # the rounded top, as in scripts/graves.gd
W, H = 16, 21


def outline(x, y):
    return x in (0, W - 1) or y == TOP[x] or (x and TOP[x - 1] > y) or (x < W - 1 and TOP[x + 1] > y)


def board():
    r = random.Random(4)
    im = Image.new("RGBA", (W, H))
    for x in range(W):
        for y in range(TOP[x], H):
            c = LT
            if x in (5, 10):
                c = DK                                   # gaps between three planks
            elif x in (1, 6, 11):
                c = HI if y < H * .45 else LT            # lit left edge of each plank
            elif x in (4, 9):
                c = MD
            elif x >= 13:
                c = SH                                   # the side turned away from the sun
            if c in (LT, MD) and r.random() < .13:
                c = MD if c == LT else SH
            if y == TOP[x] + 1 and x not in (0, W - 1):
                c = HI if x < 12 else MD
            if y >= 10 and c == LT and (x + y) % 2:
                c = MD                                   # darker towards the ground
            if y >= 13:
                c = {HI: MD, LT: MD, MD: SH, SH: DK}.get(c, c)
            if outline(x, y):
                c = OL
            im.putpixel((x, y), c + (255,))
    return im


def moss():
    b = board()
    im = Image.new("RGBA", (W, H))
    m = random.Random(9)
    for x in range(W):
        for y in range(TOP[x], TOP[x] + m.choice((0, 1, 2, 3) if x < 10 else (0, 0, 1))):
            im.putpixel((x, y), MOSS[(x + y) % 2] + (255,))
    for x, y in ((1, 12), (2, 13), (1, 14), (13, 12), (2, 14)):
        im.putpixel((x, y), MOSS[0] + (255,))
    return Image.composite(im, Image.new("RGBA", (W, H)), b.split()[3])


def mound():
    mw, mh = 30, 13
    r = random.Random(2)
    im = Image.new("RGBA", (mw, mh))
    for y in range(mh):
        for x in range(mw):
            u = (x - mw / 2 + .5) / (mw / 2)
            v = (y - mh / 2 + .5) / (mh / 2)
            q = u * u + v * v + r.uniform(-.07, .07)
            if q > 1:
                continue
            c = E_OL if q > .86 and v > -.2 else E_D if v > .35 or q > .86 else E_M if v > -.35 or u > .45 else E_L
            if r.random() < .08:
                c = E_D if c == E_M else E_H if c == E_L else c
            im.putpixel((x, y), c + (255,))
    return im


def heap():
    r = random.Random(6)
    im = Image.new("RGBA", (20, 6))
    for x, h in enumerate([1, 2, 3, 3, 4, 4, 3, 4, 5, 4, 4, 5, 4, 3, 4, 4, 3, 3, 2, 1]):
        for y in range(6 - h, 6):
            c = E_H if y == 6 - h and x < 13 else E_L if y == 6 - h else E_M
            if y == 5 or r.random() < .12:
                c = E_D if y == 5 and r.random() < .4 else E_M
            im.putpixel((x, y), c + (255,))
    return im


def puffs():
    """Four 8x8 frames: a whole round puff, then breaking up into single pixels."""
    cols = ((206, 186, 150), (184, 160, 122), (158, 132, 98))
    r = random.Random(8)
    im = Image.new("RGBA", (32, 8))
    for f, keep in enumerate((1.0, .8, .45, .18)):
        for y in range(8):
            for x in range(8):
                dx, dy = (x + .5 - 4) / 4, (y + .5 - 4) / 4
                q = dx * dx + dy * dy
                if q > 1 or r.random() > keep:
                    continue
                c = cols[0 if dy + dx * .6 < -.2 else 2 if q > .62 and dy > 0 else 1]
                im.putpixel((f * 8 + x, y), c + (255,))
    return im


whole = board()
whole.save("art/builds/grave_marker.png")
edge = Image.new("RGBA", (W, H))
for x in range(W):
    for y in range(TOP[x], H):
        if outline(x, y) or y == H - 1:
            edge.putpixel((x, y), (255, 244, 190, 170))
edge.save("art/builds/grave_marker_outline.png")
for name, box in (("plank", (0, 0, 10, H)), ("branch", (10, 0, W, H))):
    part = Image.new("RGBA", (W, H))
    part.paste(whole.crop(box), box[:2])
    part.save("art/builds/grave_marker_part_%s_1.png" % name)
moss().save("art/things/grave_moss.png")
mound().save("art/things/grave_mound.png")
heap().save("art/things/grave_heap.png")
puffs().save("art/things/grave_puffs.png")
