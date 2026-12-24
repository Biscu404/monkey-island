"""Stand-in pictures for the head band and its blueprints. Run from the repo root: python tools/gen_band_art.py
It overwrites what it wrote before."""
from PIL import Image

COLOURS = {"white": (240, 234, 216), "red": (192, 57, 43), "blue": (46, 111, 181)}
INK = (59, 47, 47, 255)
FIBRE = "art/materials/fibre.png"


def band(colour):
    im = Image.new("RGBA", (16, 16))
    for x in range(2, 14):                      # a strip of twisted fibre
        for y in (9, 10):
            im.putpixel((x, y), (168, 132, 82, 255))
        im.putpixel((x, 8), INK)
        im.putpixel((x, 11), INK)
    for y in range(2, 9):                       # one feather standing in it
        im.putpixel((9, y), colour + (255,))
        im.putpixel((10, y), colour + (255,))
        im.putpixel((8, y), INK)
        im.putpixel((11, y), INK)
    im.putpixel((9, 1), INK)
    im.putpixel((10, 1), INK)
    return im


band((240, 234, 216)).save("art/items/head_band.png")
size = Image.open("art/builds/quill_pen_outline.png").size
line = max(Image.open("art/builds/quill_pen_outline.png").convert("RGBA").getdata(), key=lambda p: p[3])
for name, colour in COLOURS.items():
    whole = band(colour)
    whole.save("art/builds/band_%s.png" % name)
    big = Image.new("RGBA", size)
    big.paste(whole, ((size[0] - 16) // 2, (size[1] - 16) // 2))
    edge = Image.new("RGBA", size)
    for x in range(size[0]):
        for y in range(size[1]):
            if big.getpixel((x, y))[3] and any(not (0 <= x + dx < size[0] and 0 <= y + dy < size[1])
                    or not big.getpixel((x + dx, y + dy))[3] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                edge.putpixel((x, y), line)
    edge.save("art/builds/band_%s_outline.png" % name)
    feather = Image.new("RGBA", size)
    fibre = Image.new("RGBA", size)
    for x in range(size[0]):
        for y in range(size[1]):
            p = big.getpixel((x, y))
            if p[3]:
                (fibre if y >= (size[1] - 16) // 2 + 8 else feather).putpixel((x, y), p)
    feather.save("art/builds/band_%s_part_feather_%s_1.png" % (name, name))
    fibre.save("art/builds/band_%s_part_fibre_1.png" % name)
