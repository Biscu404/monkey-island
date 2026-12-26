"""Rocks and pickaxes: three looks for each rock box (soft_art.py), rubble, stone chips,
the two pickaxes with their blueprint pictures and the "pick" sound mark. Muted pixel art, light from the upper left.
Run from the repo root: python tools/rock_art.py   (writes art/rocks.png and its own files only)"""
from PIL import Image

from soft_art import rubble, soft_rock

decor = Image.open("art/decor.png").convert("RGBA")
BOXES = [(434, 377, 18, 14), (454, 377, 26, 20), (482, 377, 36, 26), (520, 377, 14, 12)]
CW, CH = 40, 28                                   # one cell of art/rocks.png: look across, box down


def luma(p):
    return p[0] * 3 + p[1] * 5 + p[2]


def opaque(img, x, y):
    return 0 <= x < img.width and 0 <= y < img.height and img.getpixel((x, y))[3] == 255


atlas = Image.new("RGBA", (CW * 4, CH * 4 + 4), (0, 0, 0, 0))
for i, (x, y, w, h) in enumerate(BOXES):
    size = [1, 2, 3, 0][i]                        # soft_art counts from the smallest, this sheet does not
    for look, pic in enumerate((soft_rock(size, 0), soft_rock(size, 1), soft_rock(size, 2), rubble(size))):
        atlas.paste(pic, (look * CW, i * CH))
ramp = sorted({p for p in decor.crop((482, 377, 518, 403)).getdata() if p[3] == 255}, key=luma)
for i in range(3):                                 # stone chips, 4 x 4 each, on the last row
    for dx, dy in [(1, 0), (0, 1), (1, 1), (2, 1), (1, 2), (2, 2)][i:]:
        atlas.putpixel((i * 4 + dx, CH * 4 + dy), ramp[-1] if dy < 1 + (i == 2) else ramp[len(ramp) // 2])
atlas.save("art/rocks.png")

# ---------------------------------------------------------------- the pickaxes, 16 x 16
PAL = {"1": "5d3f29", "2": "8a623c", "3": "b48854",   # wood
       "a": "62655f", "s": "8c8e85", "d": "b4b4a4",   # stone
       "z": "485061", "x": "6a7589", "c": "9ba7b6",   # flint
       "f": "6c8c3a", "g": "99b352", "h": "c6d578",   # fibre
       "q": "a48452", "w": "c8a768", "e": "e6cc90"}   # rope


def part(rows):
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                img.putpixel((x, y), tuple(bytes.fromhex(PAL[ch])) + (255,))
    return img


def near(img, x, y):
    for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
        if 0 <= x + dx < 16 and 0 <= y + dy < 16:
            yield img.getpixel((x + dx, y + dy))


def outlined(img):
    out = img.copy()
    for y in range(16):
        for x in range(16):
            if img.getpixel((x, y))[3]:
                continue
            for p in near(img, x, y):
                if p[3] == 255:
                    out.putpixel((x, y), (p[0] // 2, p[1] // 2, int(p[2] * 0.54), 255))
                    break
    return out


def blueprint(kind, parts):
    union = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    for name, img in parts:
        img.save("art/builds/%s_part_%s.png" % (kind, name))
        union.alpha_composite(img)
    line = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    for y in range(16):
        for x in range(16):
            if union.getpixel((x, y))[3] and any(p[3] == 0 for p in near(union, x, y)):
                line.putpixel((x, y), (255, 244, 190, 170))
    line.save("art/builds/%s_outline.png" % kind)
    union.save("art/items/%s.png" % kind)


E = "................"
# feeble: a thin crooked stick, one splinter of flint tied across the top
stick = outlined(part([E, E, E, E,
    ".........2......", ".........3......", "........32......", ".......32.......",
    ".......2........", "......32........", ".....32.........", "....2...........",
    "...32...........", "..32............"]))
splinter = outlined(part([E, E,
    ".....cc.........", "......ccxx......", "........xxxx....", "..........xz....", "...........z...."]))
tie = outlined(part([E, E, E,
    ".........h......", "........gf......", ".........g......", ".......f........"]))
blueprint("flint_pickaxe", [("branch_1", stick), ("flint_1", splinter), ("fibre_1", tie)])

# solid: a thick handle, a heavy head pointed at both ends, bound with rope
handle = outlined(part([E, E, E, E, E,
    ".........32.....", "........321.....", ".......321......", "......321.......", ".....321........",
    "....321.........", "...321..........", "..321...........", "..21............"]))
head = outlined(part([E,
    "....dddd........", "...dssssdd......", "..da...ssssd....", ".d.......sssd...", "..........assd..",
    "............ss..", ".............sa.", ".............a..", "..............a."]))
head = outlined(part([E,
    "...ddddd........", "..ssssssddd.....", ".a...aasssssd...", "..........sssd..", "...........ssd..",
    "............ss..", "............ass.", ".............a..", "..............a."]))
rope = outlined(part([E, E, E,
    ".........we.....", "..........qwe...", ".........e.qw...", "........wq......", ".........q......"]))
blueprint("stone_pickaxe", [("branch_1", handle), ("stone_1", head), ("rope_1", rope)])

# the sound mark: a pick over a chip, in the colours of the axe's mark
axe = Image.open("art/ui/noise_axe.png").convert("RGBA")
cols = sorted({p for p in axe.getdata() if p[3] == 255}, key=luma)
C = {"o": cols[0], "m": cols[len(cols) // 2], "l": cols[-1], "w": cols[len(cols) * 2 // 3]}
sym = Image.new("RGBA", axe.size, (0, 0, 0, 0))
for y, row in enumerate([E, "....oooooo......", "...ollllllo.....", "..olmmmmmllo....", "..oo...omwlo....",
        "........owlo....", ".......owmolo...", "......owmo.olo..", ".....owmo...oo..", "....owmo........",
        "...owmo.....ll..", "..owmo.....lmm..", "..omo.......mm..", "..oo............", E, E]):
    for x, ch in enumerate(row):
        if ch in C:
            sym.putpixel((x, y), C[ch])
sym.save("art/ui/noise_pick.png")
