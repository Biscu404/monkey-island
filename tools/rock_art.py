"""Rocks and pickaxes: three looks for each rock box (look 0 is the old picture), rubble, stone chips,
the two pickaxes with their blueprint pictures and the "pick" sound mark. Muted pixel art, light from the upper left.
Run from the repo root: python tools/rock_art.py   (writes art/rocks.png and its own files only)"""
from PIL import Image

decor = Image.open("art/decor.png").convert("RGBA")
BOXES = [(434, 377, 18, 14), (454, 377, 26, 20), (482, 377, 36, 26), (520, 377, 14, 12)]
CW, CH = 40, 28                                   # one cell of art/rocks.png: look across, box down


def luma(p):
    return p[0] * 3 + p[1] * 5 + p[2]


def opaque(img, x, y):
    return 0 <= x < img.width and 0 <= y < img.height and img.getpixel((x, y))[3] == 255


def rim_of(img):
    """The darkest colour of the old picture: its outline."""
    return min((p for p in img.getdata() if p[3] == 255), key=luma)


def rerim(img, rim):
    out = img.copy()
    for y in range(img.height):
        for x in range(img.width):
            if opaque(img, x, y) and any(not opaque(img, x + dx, y + dy) for dx, dy in ((0, -1), (-1, 0), (1, 0))):
                out.putpixel((x, y), rim)
    return out


def shade(p, k):
    return (min(255, int(p[0] * k)), min(255, int(p[1] * k)), min(255, int(p[2] * k)), p[3])


def pointed(img):
    """Shoulders cut away to one off-centre point, the right face darker."""
    w, h = img.size
    peak = int(w * 0.38)
    out = img.copy()
    top = min(y for y in range(h) for x in range(w) if opaque(img, x, y))
    for x in range(w):
        limit = top + (peak - x) * 0.75 if x < peak else top + (x - peak) * 0.55
        for y in range(h):
            if y < limit:
                out.putpixel((x, y), (0, 0, 0, 0))
    for y in range(h):
        for x in range(w):
            if opaque(out, x, y) and x > peak + (y - top) * 0.45:
                out.putpixel((x, y), shade(out.getpixel((x, y)), 0.84))
    return rerim(out, rim_of(img))


def veined(img):
    """A paler vein running down across it and a little moss on top."""
    w, h = img.size
    out = img.copy()
    rim = rim_of(img)
    for x in range(int(w * 0.18), int(w * 0.86)):
        y = int(h * 0.30 + (x - w * 0.18) * 0.42 + (1 if (x // 3) % 2 else 0))
        for dy, k in ((0, 1.28), (1, 1.12)):
            if opaque(img, x, y + dy) and img.getpixel((x, y + dy)) != rim:
                out.putpixel((x, y + dy), shade(img.getpixel((x, y + dy)), k))
    moss = [(86, 128, 58, 255), (116, 148, 66, 255), (62, 96, 50, 255)]
    for x in range(int(w * 0.16), int(w * 0.62)):
        ys = [y for y in range(h) if opaque(img, x, y)]
        if not ys:
            continue
        for i in range(1, 2 + (x * 7 + w) % 3):
            y = ys[0] + i
            if opaque(img, x, y) and img.getpixel((x, y)) != rim:
                out.putpixel((x, y), moss[(x + i * 2) % 3])
    return out


def rubble(img):
    """A few low pieces where it stood."""
    w, h = img.size
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ramp = sorted({p for p in img.getdata() if p[3] == 255}, key=luma)
    rim, mid, lit = ramp[0], ramp[len(ramp) // 2], ramp[-1]
    spots = [(0.10, 4, 3), (0.34, 5, 4), (0.62, 3, 2), (0.74, 4, 3), (0.22, 3, 2), (0.50, 3, 2)]
    for i, (at, pw, ph) in enumerate(spots[: 3 + w // 12]):
        x0, y0 = int(at * w), h - ph - (2 if i > 3 else 0)
        for y in range(ph):
            for x in range(pw):
                if (y == 0 and x in (0, pw - 1)) or x0 + x >= w:
                    continue
                edge = x == pw - 1 or y == ph - 1 or x == 0
                out.putpixel((x0 + x, y0 + y), rim if edge else (lit if y == 1 and x == 1 else mid))
    return out


atlas = Image.new("RGBA", (CW * 4, CH * 4 + 4), (0, 0, 0, 0))
for i, (x, y, w, h) in enumerate(BOXES):
    old = decor.crop((x, y, x + w, y + h))
    for look, pic in enumerate((old, pointed(old), veined(old), rubble(old))):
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
