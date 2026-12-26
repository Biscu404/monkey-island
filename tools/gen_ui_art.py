"""Paints the wood and paper of the wheel and the crafting table's menu (art/ui/), and the blueprint pictures
of the small things that had none (art/builds/): tools/gen_ui_art.py
Painted at half size and doubled, so one painted pixel is two on screen, the same as everything else.
Overwrites those files, so don't run it over art that was replaced by hand."""
import math, os, random
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def h(s, a=255):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


EDGE, DEEP, DARK, MID, LITE, PALE = h("241811"), h("38261a"), h("4f3624"), h("6c4a30"), h("8a623c"), h("a87d4f")
PAPER, PAPER_LT, PAPER_DK, PAPER_EDGE = h("d6c39a"), h("e2d2ac"), h("b9a276"), h("6f5a3c")
GOLD, GOLD_DK = h("e8bd5e"), h("a67c34")
CLEAR = (0, 0, 0, 0)


def save(folder, name, im, scale=2):
    path = os.path.join(ROOT, "art", folder, name + ".png")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.resize((im.width * scale, im.height * scale), Image.NEAREST).save(path)


def rings(size, bands):
    """A round thing: bands = [(radius from the middle, colour)], outermost first."""
    im = Image.new("RGBA", (size, size), CLEAR)
    px = im.load()
    c = (size - 1) / 2.0
    for y in range(size):
        for x in range(size):
            r = math.hypot(x - c, y - c)
            for radius, col in bands:
                if r <= radius:
                    px[x, y] = col
    return im


def grain(im, rng, colours, count, length, where):
    """Short strokes of wood grain, only over pixels that are `where` already."""
    px = im.load()
    for _ in range(count):
        x, y = rng.randrange(im.width), rng.randrange(im.height)
        col = rng.choice(colours)
        for i in range(rng.randint(length // 2, length)):
            if x + i < im.width and px[x + i, y] == where:
                px[x + i, y] = col


def light_from_above(im, top, bottom):
    """A one pixel highlight under every top edge of the shape and a shade above every bottom edge."""
    src = im.copy().load()
    px = im.load()
    for y in range(1, im.height - 1):
        for x in range(im.width):
            if src[x, y][3] and src[x, y] != EDGE:
                if src[x, y - 1] == EDGE or not src[x, y - 1][3]:
                    px[x, y] = top
                elif src[x, y + 1] == EDGE or not src[x, y + 1][3]:
                    px[x, y] = bottom


def disc():
    rng = random.Random(7)
    im = rings(196, [(98, EDGE), (96, DARK), (92, LITE), (90, MID), (88, EDGE), (86, DARK), (38, DEEP), (36, MID)])
    grain(im, rng, [MID, DEEP], 420, 14, DARK)
    grain(im, rng, [DARK, LITE], 40, 8, MID)
    d = ImageDraw.Draw(im)
    for i in range(16):   # pegs round the rim
        a = math.tau * (i + 0.5) / 16
        x, y = round(97.5 + math.cos(a) * 93), round(97.5 + math.sin(a) * 93)
        d.rectangle((x - 1, y - 1, x + 1, y + 1), fill=DEEP)
        d.point((x - 1, y - 1), fill=PALE)
    return im


def hub():
    rng = random.Random(3)
    im = rings(64, [(32, EDGE), (30, LITE), (27, MID), (26, EDGE), (25, PAPER), (22, PAPER_LT)])
    px = im.load()
    for _ in range(90):
        x, y = rng.randrange(64), rng.randrange(64)
        if px[x, y] == PAPER_LT:
            px[x, y] = PAPER
    return im


def plaque(rim, rim_dk, face, face_lt):
    im = rings(40, [(20, EDGE), (18.5, rim), (16.5, rim_dk), (15.5, EDGE), (14.5, face), (12, face_lt)])
    d = ImageDraw.Draw(im)
    d.arc((2, 2, 37, 37), 200, 300, fill=PALE if rim == LITE else PAPER_LT)
    return im


def plank(w, ht, face, top, bottom, grain_col, seed):
    rng = random.Random(seed)
    im = Image.new("RGBA", (w, ht), CLEAR)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, w - 1, ht - 1), 3, fill=face, outline=EDGE)
    grain(im, rng, [grain_col], w // 3, 9, face)
    light_from_above(im, top, bottom)
    return im


def spot(face, lip):
    im = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, 31, 31), 4, fill=face, outline=EDGE)
    d.line((3, 1, 28, 1), fill=DEEP)        # carved in: dark along the top, light along the bottom
    d.line((1, 3, 1, 28), fill=DEEP)
    d.line((3, 30, 28, 30), fill=lip)
    d.line((30, 3, 30, 28), fill=lip)
    return im


def socket(rim, rim_lt, face, face_lt):
    """An item slot: a hollow carved in wood, with a light bed so the thing in it reads."""
    im = Image.new("RGBA", (34, 34), CLEAR)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, 33, 33), 6, fill=rim, outline=EDGE)
    d.line((5, 1, 28, 1), fill=rim_lt)
    d.line((1, 5, 1, 28), fill=rim_lt)
    d.rounded_rectangle((3, 3, 30, 30), 4, fill=face, outline=EDGE)
    d.line((6, 4, 27, 4), fill=PAPER_EDGE)
    d.line((4, 6, 4, 27), fill=PAPER_EDGE)
    d.line((6, 29, 27, 29), fill=face_lt)
    d.line((29, 6, 29, 27), fill=face_lt)
    return im


def tray():
    """The board the slots sit in: nine-piece, 8 pixel margins, nails in the corners."""
    rng = random.Random(21)
    im = Image.new("RGBA", (32, 32), DARK)
    d = ImageDraw.Draw(im)
    grain(im, rng, [DEEP, MID], 34, 9, DARK)
    d.rectangle((0, 0, 31, 31), outline=EDGE)
    d.line((1, 1, 30, 1), fill=LITE)
    d.line((1, 1, 1, 30), fill=MID)
    d.line((1, 30, 30, 30), fill=DEEP)
    for x, y in ((3, 3), (27, 3), (3, 27), (27, 27)):
        d.rectangle((x, y, x + 1, y + 1), fill=EDGE)
        d.point((x, y), fill=PALE)
    for corner in ((0, 0), (31, 0), (0, 31), (31, 31)):
        im.putpixel(corner, CLEAR)
    return im


def paper():
    rng = random.Random(11)
    im = Image.new("RGBA", (24, 24), PAPER)
    px = im.load()
    for _ in range(46):
        px[rng.randrange(24), rng.randrange(24)] = rng.choice([PAPER_LT, PAPER_LT, PAPER_DK])
    for i in range(24):
        for edge in ((i, 0), (i, 23), (0, i), (23, i)):
            px[edge] = PAPER_EDGE
        if i % 5 == 2:   # a ragged edge
            px[i, 0] = CLEAR
            px[23, i] = CLEAR
    for corner in ((0, 0), (23, 0), (0, 23), (23, 23)):
        px[corner] = CLEAR
    return im


def wood_frame():
    rng = random.Random(5)
    im = Image.new("RGBA", (48, 48), DEEP)
    d = ImageDraw.Draw(im)
    for y in range(10, 38, 7):   # the boards behind everything
        d.line((10, y, 37, y), fill=EDGE)
    grain(im, rng, [DARK], 26, 10, DEEP)
    d.rectangle((0, 0, 47, 47), outline=EDGE)
    for box in ((1, 1, 46, 8), (1, 39, 46, 46), (1, 1, 8, 46), (39, 1, 46, 46)):
        d.rectangle(box, fill=MID)
    grain(im, rng, [DARK, LITE], 90, 8, MID)
    d.rectangle((1, 1, 46, 46), outline=LITE)
    d.rectangle((9, 9, 38, 38), outline=EDGE)
    for x, y in ((4, 4), (42, 4), (4, 42), (42, 42)):   # nails
        d.rectangle((x, y, x + 1, y + 1), fill=EDGE)
        d.point((x, y), fill=PALE)
    for corner in ((0, 0), (47, 0), (0, 47), (47, 47)):
        im.putpixel(corner, CLEAR)
    return im


def tabletop():
    rng = random.Random(9)
    im = Image.new("RGBA", (32, 32), MID)
    d = ImageDraw.Draw(im)
    for y in (6, 16, 26):
        d.line((0, y, 31, y), fill=DEEP)
        d.line((0, y + 1, 31, y + 1), fill=LITE)
    grain(im, rng, [DARK], 14, 9, MID)
    d.rectangle((0, 0, 31, 31), outline=EDGE)
    d.rectangle((1, 1, 30, 30), outline=LITE)
    d.rectangle((2, 2, 29, 29), outline=DARK)
    return im


# --- blueprint pictures of small things -------------------------------------------

RIM = (255, 244, 190, 170)   # the same as the other outlines (tools/draw_art.py)


def art(path):
    return Image.open(os.path.join(ROOT, "art", path + ".png")).convert("RGBA")


def rim(im):
    out = Image.new("RGBA", im.size, CLEAR)
    src, px = im.load(), out.load()
    for y in range(im.height):
        for x in range(im.width):
            if not src[x, y][3] and any(0 <= x + a < im.width and 0 <= y + b < im.height and src[x + a, y + b][3]
                                        for a, b in ((0, -1), (-1, 0), (1, 0), (0, 1))):
                px[x, y] = RIM
    return out


def only(im, keep):
    out = Image.new("RGBA", im.size, CLEAR)
    src, px = im.load(), out.load()
    for y in range(im.height):
        for x in range(im.width):
            if src[x, y][3] and keep(src[x, y]):
                px[x, y] = src[x, y]
    return out


def corner(path):
    """A tool that only gets used: small, in the bottom right corner."""
    im = art(path)
    small = im.crop(im.getbbox())
    small.thumbnail((7, 7), Image.NEAREST)
    out = Image.new("RGBA", (16, 16), CLEAR)
    out.alpha_composite(small, (16 - small.width, 16 - small.height))
    return out


def blueprint(kind, item, parts):
    """parts = [(material, picture)]"""
    save("builds", kind + "_outline", rim(art(item)), 1)
    for material, picture in parts:
        save("builds", "%s_part_%s_1" % (kind, material), picture, 1)


def blueprints():
    bow = art("items/fire_bow")
    string = {h("c8a768")[:3], h("e6cc90")[:3], h("dbd3bc")[:3]}
    blueprint("fire_bow", "items/fire_bow", [("branch", only(bow, lambda c: c[:3] not in string)),
                                             ("fibre", only(bow, lambda c: c[:3] in string))])
    blueprint("half_coconut", "items/half_coconut", [("coconut", art("items/half_coconut")), ("stone", corner("materials/stone"))])
    for kind, material in (("tinder_husk", "husk"), ("tinder_grass", "dry_grass"), ("tinder_branch", "branch")):
        blueprint(kind, "materials/tinder", [(material, art("materials/tinder")), ("stone", corner("materials/stone"))])
    blueprint("pen", "items/pen", [("branch", art("items/pen")), ("flint", corner("materials/flint"))])
    dipped = art("items/pen_charcoal")
    black = {h("242834")[:3], h("485061")[:3], h("62655f")[:3]}
    blueprint("pen_charcoal", "items/pen_charcoal", [("pen", only(dipped, lambda c: c[:3] not in black)),
                                                     ("charcoal", only(dipped, lambda c: c[:3] in black))])


# --- the HUD: key caps, slot number tabs, little pictures --------------------------

INK_DK = h("2b1c12")


def cap(face, hi, lip):
    """A key cap with a dark lip under it: nine-piece, 4 pixels at the sides and top, 6 at the bottom."""
    im = Image.new("RGBA", (12, 13), CLEAR)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, 11, 12), 2, fill=EDGE)
    d.rectangle((1, 1, 10, 11), fill=lip)
    d.rectangle((1, 1, 10, 9), fill=face)
    d.line((2, 1, 9, 1), fill=hi)
    d.line((1, 2, 1, 8), fill=hi)
    return im


def num_tab(face, hi):
    """The little tab a slot's number stands on, above the slot."""
    im = Image.new("RGBA", (13, 12), CLEAR)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, 12, 13), 2, fill=face, outline=EDGE)
    d.line((2, 1, 10, 1), fill=hi)
    d.line((0, 11, 12, 11), fill=EDGE)
    return im


def bitmap(rows, colours):
    im = Image.new("RGBA", (len(rows[0]), len(rows)), CLEAR)
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in colours:
                im.putpixel((x, y), colours[c])
    return im


def icon_food():
    return bitmap([".....##......", "....#gg#.....", "...######....", "..#bbbbbb#...", ".#blbbbbbb#..",
                   ".#llbbdbbb#..", ".#lbbbbbbd#..", ".#bbdbbbbd#..", "..#bbbbdd#...", "...#dddd#....",
                   "....####....."], {"#": EDGE, "b": h("8a5a34"), "l": h("b07c48"), "d": h("5f3a20"), "g": h("7a9a3c")})


def icon_water():
    return bitmap([".....#.......", "....#w#......", "....#w#......", "...#bbb#.....", "..#bwbbb#....",
                   ".#bwbbbbb#...", ".#bwbbbbd#...", ".#bbbbbdd#...", "..#bbbdd#....", "...#####.....",
                   "............."], {"#": EDGE, "b": h("5a98b4"), "w": h("b4dce4"), "d": h("3c6c88")})


def icon_heart():
    return bitmap([".............", "..##...##....", ".#rr#.#rr#...", "#rwrr#rrrr#..", "#rwrrrrrrd#..",
                   "#rrrrrrrrd#..", ".#rrrrrrd#...", "..#rrrrd#....", "...#rrd#.....", "....#d#......",
                   ".....#......."], {"#": EDGE, "r": h("b8504a"), "w": h("e89a8a"), "d": h("80302e")})


def sun():
    im = rings(26, [(13, EDGE), (12, MID), (10, DEEP), (6.5, GOLD_DK), (5, GOLD), (2.5, h("fde29a"))])
    for x, y in ((12, 4), (12, 21), (4, 12), (21, 12), (7, 7), (18, 7), (7, 18), (18, 18)):
        im.putpixel((x, y), GOLD)
    return im


def mouse(button):
    """A mouse with its left (0) or right (1) button marked."""
    rows = ["...####...", "..#ff#ff#..", ".#fff#fff#.", ".#fff#fff#.", ".#fff#fff#.", ".#########.",
            ".#fffffff#.", ".#fffffff#.", ".#fffffff#.", "..#fffff#..", "...#####..."]
    rows = [r.ljust(11, ".")[:11] for r in rows]
    rows[0] = "...#####..."
    im = bitmap(rows, {"#": EDGE, "f": PAPER_LT})
    for y in range(1, 5):
        for x in (range(2, 5) if button == 0 else range(6, 9)):
            if im.getpixel((x, y)) == PAPER_LT:
                im.putpixel((x, y), GOLD_DK)
    return im


def hud_pieces():
    save("ui", "key", cap(PAPER_LT, h("f4ead0"), PAPER_DK))
    save("ui", "key_gold", cap(h("f6d37e"), h("fdeab0"), GOLD_DK))
    save("ui", "num_tab", num_tab(LITE, PALE))
    save("ui", "num_tab_on", num_tab(h("f6d37e"), h("fdeab0")))
    save("ui", "icon_food", icon_food())
    save("ui", "icon_water", icon_water())
    save("ui", "icon_heart", icon_heart())
    save("ui", "sun", sun())
    save("ui", "mouse_left", mouse(0))
    save("ui", "mouse_right", mouse(1))


def main():
    save("ui", "wheel_disc", disc())
    save("ui", "wheel_hub", hub())
    save("ui", "plaque", plaque(LITE, DARK, PAPER_DK, PAPER))
    save("ui", "plaque_hot", plaque(GOLD, GOLD_DK, PAPER, PAPER_LT))
    save("ui", "plaque_dark", plaque(MID, DARK, DEEP, DARK))
    save("ui", "tab", plank(56, 18, MID, PALE, DARK, DARK, 1))
    save("ui", "tab_on", plank(56, 18, PAPER, PAPER_LT, PAPER_DK, PAPER_DK, 2))
    save("ui", "table_spot", spot(DARK, LITE))
    save("ui", "table_spot_full", spot(PAPER_DK, PAPER_LT))
    save("ui", "slot", socket(MID, LITE, PAPER_DK, PAPER))
    save("ui", "slot_on", socket(GOLD, PAPER_LT, PAPER, PAPER_LT))
    save("ui", "slot_tray", tray())
    save("ui", "paper", paper())
    save("ui", "wood_frame", wood_frame())
    save("ui", "tabletop", tabletop())
    blueprints()
    hud_pieces()


if __name__ == "__main__":
    main()
