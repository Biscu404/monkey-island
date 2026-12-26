#!/usr/bin/env python3
"""The chicken pen, its bowls, nest and icons, the egg pictures, the beak sound mark and the petted chicken's
frames. Run from the project folder: python tools/chicken_art.py. 1 pixel = 2 world units (chicken: 4/3)."""
import json
from PIL import Image, ImageDraw

LINE = (58, 40, 30, 255)
WOOD = (132, 96, 62, 255)
WOOD_LIT = (170, 130, 86, 255)
ROPE = (196, 170, 120, 255)
LEAF = (98, 128, 70, 255)
LEAF_LIT = (132, 158, 88, 255)
STRAW = (190, 160, 94, 255)
STRAW_DARK = (146, 116, 66, 255)
EARTH = (122, 98, 70, 150)
CLAY = (156, 108, 82, 255)
BERRY = (150, 58, 74, 255)
WATER = (110, 160, 170, 255)
CREAM = (236, 222, 186, 255)
CREAM_LIT = (250, 242, 218, 255)
SPECK = (150, 112, 74, 255)
WHITE = (242, 238, 226, 255)
YOLK = (232, 172, 62, 255)
SHELL = (204, 180, 140, 255)


def new(w, h):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def outline(im, colour=LINE):
    out = im.copy()
    for y in range(im.height):
        for x in range(im.width):
            if im.getpixel((x, y))[3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < im.width and 0 <= ny < im.height and im.getpixel((nx, ny))[3] > 200:
                    out.putpixel((x, y), colour)
                    break
    return out


# --- the pen ---------------------------------------------------------------------
# 50 x 42 px: the 48 x 32 footprint with 8 px of fence and roof above it. Footprint top left is (1, 9).
PW, PH = 50, 42


def post(d, x, y, h=7):
    d.rectangle([x, y - h, x + 1, y], fill=WOOD)
    d.point((x, y - h), fill=WOOD_LIT)


def rail(d, x0, y0, x1, y1):
    d.line([x0, y0, x1, y1], fill=WOOD_LIT)
    d.line([x0, y0 + 1, x1, y1 + 1], fill=LINE)


def pen_layers():
    layers = {}
    # six branches: back fence, left, right, front left, front right, the roof's posts
    im, d = new(PW, PH)
    for x in (1, 13, 25, 37, 47):
        post(d, x, 10)
    rail(d, 2, 5, 47, 5)
    rail(d, 2, 8, 47, 8)
    layers["branch_1"] = im
    for name, x in (("branch_2", 1), ("branch_3", 47)):
        im, d = new(PW, PH)
        for y in (20, 30):
            post(d, x, y)
        rail(d, x, 6, x, 36)
        layers[name] = im
    for name, xs, a, b in (("branch_4", (1, 11, 21), 2, 24), ("branch_5", (27, 37, 47), 26, 47)):
        im, d = new(PW, PH)
        for x in xs:
            post(d, x, 40)
        rail(d, a, 35, b, 35)
        rail(d, a, 38, b, 38)
        layers[name] = im
    im, d = new(PW, PH)
    for x, y in ((30, 14), (44, 14), (30, 24), (44, 24)):
        post(d, x, y, 10)
    layers["branch_6"] = im
    im, d = new(PW, PH)
    for x in (1, 13, 25, 37, 47):
        d.line([x, 5, x + 1, 5], fill=ROPE)
    for x in (1, 47):
        d.line([x, 15, x + 1, 15], fill=ROPE)
    for x in (1, 11, 21, 27, 37, 47):
        d.line([x, 35, x + 1, 35], fill=ROPE)
    layers["rope_1"] = im
    for n, (x0, x1) in enumerate(((28, 38), (37, 47)), 1):
        im, d = new(PW, PH)
        d.polygon([(x0, 6), (x1, 3), (x1 + 1, 9), (x0 + 1, 13)], fill=LEAF)
        d.line([x0 + 1, 9, x1, 6], fill=LEAF_LIT)
        d.line([x0 + 2, 12, x1, 9], fill=LINE)
        layers["palm_leaf_%d" % n] = im
    return layers


def pen():
    layers = pen_layers()
    ground, d = new(PW, PH)
    d.rounded_rectangle([2, 10, 47, 40], radius=5, fill=EARTH)
    for x, y in ((6, 20), (14, 32), (22, 17), (27, 30), (40, 34), (18, 26), (10, 14)):
        d.line([x, y, x + 1, y], fill=STRAW_DARK)
    d.ellipse([32, 17, 43, 24], fill=STRAW_DARK)   # the nest, under the roof
    d.ellipse([33, 17, 42, 22], fill=STRAW)
    d.ellipse([35, 19, 40, 21], fill=STRAW_DARK)
    back = ground.copy()
    for name in ("branch_1", "branch_2", "branch_3", "branch_6", "palm_leaf_1", "palm_leaf_2"):
        back.alpha_composite(layers[name])
    back.alpha_composite(layers["rope_1"].crop((0, 0, PW, 20)), (0, 0))
    front = Image.new("RGBA", (PW, PH), (0, 0, 0, 0))
    front.alpha_composite(layers["branch_4"])
    front.alpha_composite(layers["branch_5"])
    front.alpha_composite(layers["rope_1"].crop((0, 30, PW, PH)), (0, 30))
    back.save("art/builds/chicken_pen.png")
    front.save("art/builds/chicken_pen_front.png")
    whole = back.copy()
    whole.alpha_composite(front)
    rim = outline(whole, (255, 255, 255, 255))
    for y in range(PH):
        for x in range(PW):
            if whole.getpixel((x, y))[3] > 200:
                rim.putpixel((x, y), (0, 0, 0, 0))
    rim.save("art/builds/chicken_pen_outline.png")
    for name, im in layers.items():
        im.save("art/builds/chicken_pen_part_%s.png" % name)


def bowls():
    for kind, stuff in (("food", BERRY), ("water", WATER)):
        for level in range(3):
            im, d = new(10, 7)
            d.ellipse([1, 1, 8, 5], fill=CLAY)
            d.ellipse([2, 1, 7, 3], fill=(92, 62, 48, 255))
            if level == 1:
                d.line([3, 3, 6, 3], fill=stuff)
            if level == 2:
                d.ellipse([2, 1, 7, 3], fill=stuff)
                d.point((4, 1) if kind == "food" else (3, 2), fill=CREAM_LIT if kind == "water" else (198, 100, 110, 255))
                if kind == "food":
                    d.point((6, 1), fill=BERRY)
            outline(im).save("art/builds/pen_bowl_%s_%d.png" % (kind, level))


def nest():
    for n in range(1, 4):
        im, d = new(12, 7)
        for x in ((5,), (3, 7), (1, 5, 8))[n - 1]:
            d.ellipse([x, 1, x + 2, 4], fill=CREAM)
            d.point((x + 1, 1), fill=CREAM_LIT)
            d.point((x + 1, 3), fill=SPECK)
        outline(im, (100, 74, 50, 255)).save("art/builds/pen_nest_%d.png" % n)


def icons():
    for name in ("food", "water", "sun"):
        im, d = new(14, 14)
        if name == "sun":
            d.ellipse([4, 4, 9, 9], fill=YOLK)
            for a, b in (((6, 1), (7, 2)), ((6, 11), (7, 12)), ((1, 6), (2, 7)), ((11, 6), (12, 7)),
                         ((2, 2), (2, 2)), ((11, 2), (11, 2)), ((2, 11), (2, 11)), ((11, 11), (11, 11))):
                d.rectangle([a, b], fill=YOLK)
        else:
            d.chord([2, 1, 11, 11], 0, 180, fill=CLAY)
            d.ellipse([2, 4, 11, 8], fill=(92, 62, 48, 255))
            if name == "food":
                d.ellipse([5, 1, 8, 4], fill=BERRY)
            else:
                d.polygon([(6, 0), (8, 3), (6, 5), (4, 3)], fill=WATER)
        outline(im).save("art/builds/pen_need_%s.png" % name)


def eggs():
    im, d = new(16, 16)
    d.ellipse([4, 3, 11, 13], fill=CREAM)
    d.ellipse([5, 4, 7, 7], fill=CREAM_LIT)
    for p in ((9, 6), (6, 10), (9, 10), (8, 12)):
        d.point(p, fill=SPECK)
    outline(im).save("art/items/egg.png")
    im, d = new(16, 16)
    d.chord([2, 3, 13, 14], 0, 180, fill=SHELL)   # the half shell it sits in
    d.ellipse([2, 5, 13, 11], fill=WHITE)
    d.ellipse([5, 5, 10, 9], fill=YOLK)
    d.point((6, 6), fill=CREAM_LIT)
    for p in ((4, 12), (10, 13)):
        d.point(p, fill=SPECK)
    outline(im).save("art/items/cooked_egg.png")


def beak():
    im, d = new(16, 16)
    d.polygon([(3, 3), (13, 7), (3, 8)], fill=(255, 255, 255, 255))
    d.polygon([(3, 10), (10, 9), (3, 13)], fill=(255, 255, 255, 255))
    outline(im, (30, 26, 24, 255)).save("art/ui/noise_beak.png")


def wiggle():
    """A row under the chicken sheet: eyes shut, the head going left and right."""
    meta = json.load(open("art/animals/chicken.json"))
    sheet = Image.open("art/animals/chicken.png").convert("RGBA")
    w, h = meta["frame"]
    row = meta["tags"].get("wiggle", {}).get("row", sheet.height // h)
    base = sheet.crop((0, 0, w, h))
    shut = base.getpixel((11, 8))
    for y in range(h):
        for x in range(w):
            if base.getpixel((x, y))[:3] == (0x1c, 0x1a, 0x19):
                base.putpixel((x, y), (0x3a, 0x2c, 0x2c, 255))
                base.putpixel((x - 1, y), (0x3a, 0x2c, 0x2c, 255))
    out = Image.new("RGBA", (sheet.width, max(sheet.height, (row + 1) * h)), (0, 0, 0, 0))
    out.paste(sheet, (0, 0))
    head_box = (10, 0, w, 8)
    for i, dx in enumerate((-1, 0, 1, 0)):
        f = base.copy()
        head = base.crop(head_box)
        f.paste(Image.new("RGBA", head.size, (0, 0, 0, 0)), head_box[:2])
        f.paste(head, (head_box[0] + dx, head_box[1]))
        for x in range(9, 14):   # no gap at the neck
            if f.getpixel((x, 8))[3] == 0 and shut[3]:
                f.putpixel((x, 8), shut)
        out.paste(f, (i * w, row * h))
    out.save("art/animals/chicken.png")
    meta["tags"]["wiggle"] = {"row": row, "ms": [110, 110, 110, 110], "loop": True}
    json.dump(meta, open("art/animals/chicken.json", "w"), separators=(",", ":"))


if __name__ == "__main__":
    pen()
    bowls()
    nest()
    icons()
    eggs()
    beak()
    wiggle()
