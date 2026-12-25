"""The flint knife and flint spear: rough, lashed together by hand. Stand-ins, one file each (docs/art-list.md).
Also their unfinished-blueprint pictures. Run from the repo root: python tools/weapon_art.py
Overwrites its own files only."""
from PIL import Image

PAL = {"1": "5d3f29", "2": "8a623c", "3": "b48854",   # wood
       "z": "485061", "x": "6a7589", "c": "9ba7b6",   # flint
       "f": "6c8c3a", "g": "99b352", "h": "c6d578"}   # fibre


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


# a knocked-off flint blade, one edge ragged, with fibre wound anyhow round the blunt end
blade = outlined(part([
    "................",
    "................",
    "...........cc...",
    "..........ccx...",
    ".........ccxx...",
    "........cxxx....",
    ".......ccxxz....",
    "........xxz.....",
    "......xxxz......",
    ".......xz.......",
]))
grip = outlined(part([
    "................", "................", "................", "................",
    "................", "................", "................", "................",
    "................",
    ".....gh.........",
    "....gfg.........",
    "...hfgf.........",
    "...gfg..........",
    "..fhf...........",
    "...f.f..........",
]))

# two crooked lengths of branch, a chip of flint and a loose turn of fibre
low = outlined(part([
    "................", "................", "................", "................",
    "................", "................", "................", "................",
    "................",
    "......32........",
    ".....32.........",
    "....321.........",
    "....32..........",
    "..32............",
    ".32.............",
]))
high = outlined(part([
    "................", "................", "................",
    "................",
    "..........32....",
    ".........32.....",
    "........32......",
    "........321.....",
    ".......32.......",
    "......32........",
]))
tip = outlined(part([
    "................",
    ".............cc.",
    "...........cccx.",
    "...........cxxz.",
    "..........cxxz..",
    "...........z....",
]))
lash = outlined(part([
    "................", "................", "................",
    "..........h.....",
    "..........gg....",
    "...........fg...",
    ".........h......",
    ".........gf.....",
    "...........f....",
    "...........f....",
]))

blueprint("flint_knife", [("flint_1", blade), ("fibre_1", grip)])
blueprint("flint_spear", [("branch_1", low), ("branch_2", high), ("flint_1", tip), ("fibre_1", lash)])
