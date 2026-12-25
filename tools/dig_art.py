"""The digging stick (item and blueprint pieces), an open hole and fresh earth. Stand-ins, one file each
(docs/art-list.md). Run from the repo root: python tools/dig_art.py. Overwrites its own files only."""
from PIL import Image

PAL = {"L": "b48854", "M": "8a623c", "D": "5a442d",       # wood
       "s": "9ba7b6", "t": "6a7589", "u": "4d5362",       # stone
       "f": "babe9a", "o": "35281e",                      # fibre, outline
       "d": "2a1e16", "e": "3f2d1f", "m": "6e5034", "l": "8f6c45"}   # earth

STICK = ["................", "............oo..", "...........oLMo.", "..........oLMDo.", ".........oLMDo..",
         "........oLMDo...", ".......oLMDo....", "......fLMDo.....", "....oofMfo......", "...osstfo.......",
         "..osstuo........", "..ostuo.........", "..otuo..........", "...oo...........", "................",
         "................"]
HOLE = ["....llllllll....", "..llmmmmmmmmll..", ".lmmeeeeeeeemmm.", "lmeeddddddddeemm", "lmeddddddddddemm",
        ".mmeddddddddemm.", "..mmmeeeeeemmm..", "....mmmmmmmm...."]
EARTH = [".....llll.......", "...llmmmmlll....", "..lmmlmmmmmmll..", ".mmmmmmemlmmmme.", "..emmlmmmmmmee..",
         "....eemmmmee...."]


def img(rows, only=None):
    out = Image.new("RGBA", (len(rows[0]), len(rows)), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != "." and (only is None or ch in only):
                out.putpixel((x, y), tuple(bytes.fromhex(PAL[ch])) + (255,))
    return out


img(STICK).save("art/items/digging_stick.png")
union = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
for name, letters in (("branch", "LMD"), ("stone", "stu"), ("fibre", "f")):
    part = img(STICK, letters)
    part.save("art/builds/digging_stick_part_%s_1.png" % name)
    union.alpha_composite(part)
line = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
for y in range(16):
    for x in range(16):
        near = [(x + dx, y + dy) for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1))]
        if union.getpixel((x, y))[3] and any(not (0 <= a < 16 and 0 <= b < 16) or not union.getpixel((a, b))[3] for a, b in near):
            line.putpixel((x, y), (255, 244, 190, 170))
line.save("art/builds/digging_stick_outline.png")
img(HOLE).save("art/things/hole.png")
img(EARTH).save("art/things/fresh_earth.png")
