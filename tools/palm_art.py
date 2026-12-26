"""Cut palms: for each of the six palm pictures in art/decor.png, three cut depths, a stump and a short fall.
Writes art/palm_cut.png and scripts/palm_art.gd. Pixels are only moved whole (rows shifted, quarter turns)."""
import math
from pathlib import Path
from PIL import Image

from soft_art import soften

ROOT = Path(__file__).resolve().parent.parent
# Pictures 0 and 1 are the young palms already in art/decor.png. Pictures 2 to 7 are the six drawn in art-lab
# (tools/palm_src/, written by export.lua there): planned, wind bent, old giant, heavy, storm broken, twin.
OLD = [((0, 0, 58, 49), (27, 44)), ((292, 0, 58, 49), (30, 44))]
DRAWN_FOOT = [33, 12, 42, 42, 38, 44]     # where palm.lua roots each one, x; all stand on row 97
CUT_UP = [7, 7] + [11, 11, 11, 14, 11, 11]     # the cut, this many art pixels above the foot
SWING = [-1, 0, 0, 1, 2]                  # how far the outer leaves reach in each wind frame
BROWN = {(46, 36, 30), (64, 50, 38), (84, 66, 48), (102, 82, 60)}
SAND = {(154, 141, 108), (174, 148, 104), (199, 174, 124), (206, 189, 146), (217, 196, 143)}
WOOD, WOOD_MID, DARK = (206, 172, 116, 255), (166, 128, 82, 255), (46, 36, 30, 255)
YOUNG_PLACES = [(-4, 0), (2, 1), (-1, 5), (5, 5), (-8, 5), (-4, 9)]
NEAR = [(0, 0), (-7, 2), (7, 2), (-3, 6), (4, 6), (0, -5), (-10, 6), (10, 6), (0, 10)]
ANGLES = [4, 18, 40, 68, 90]             # the fall, step by step


def brown(p):
    return p[3] == 255 and p[:3] in BROWN


def shadow(p):
    return 0 < p[3] < 255


def wood(p):
    return brown(p)


def trunk_span(im, y, fx):
    """The run of trunk pixels on row y nearest the foot."""
    xs = [x for x in range(im.width) if wood(im.getpixel((x, y)))]
    if not xs:
        return None
    runs = [[xs[0]]]
    for x in xs[1:]:
        runs[-1].append(x) if x - runs[-1][-1] <= 2 else runs.append([x])
    run = min(runs, key=lambda r: abs(sum(r) / len(r) - fx))
    return run[0], run[-1]


def cut_picture(im, foot, up, depth):
    """A notch from the right, deeper each time: overlaid on the standing palm."""
    out = Image.new("RGBA", im.size)
    y0 = foot[1] - up
    l, r = trunk_span(im, y0, foot[0])
    deep = max(2, round((r - l + 1) * [0.5, 0.72, 0.92][depth]))
    tall = 1 + depth
    for dy in range(-tall, tall + 1):
        span = trunk_span(im, y0 + dy, foot[0])
        if span is None:
            continue
        a, b = span
        reach = round(deep * (1.0 - abs(dy) / (tall + 1.0)))
        for i in range(reach):
            x = b - i
            edge = i >= reach - 1 or abs(dy) == tall
            out.putpixel((x, y0 + dy), DARK if edge else (WOOD if dy <= 0 else WOOD_MID))
    return out


def stump_picture(im, foot, up):
    out = Image.new("RGBA", im.size)
    top = foot[1] - up
    for y in range(im.height):
        for x in range(im.width):
            p = im.getpixel((x, y))
            if (brown(p) and y >= top) or (shadow(p) and ((x - foot[0] - 3) / (im.width / 9.0)) ** 2 + ((y - foot[1]) / 5.0) ** 2 <= 1.0):
                out.putpixel((x, y), p)
    l, r = trunk_span(im, top, foot[0])
    for x in range(l, r + 1):
        rim = x in (l, r)
        out.putpixel((x, top), DARK if rim else WOOD)
        out.putpixel((x, top - 1), (0, 0, 0, 0) if rim else (WOOD if (x - l) % 3 else WOOD_MID))
        if not rim:
            out.putpixel((x, top - 2), DARK)
    return out


def standing_only(im):
    return Image.frombytes("RGBA", im.size, bytes(b for p in im.getdata() for b in ((0, 0, 0, 0) if shadow(p) else p)))


def lean(im, foot, deg, size, pose_foot):
    """The palm tipping to the right: whole rows slid over; past halfway, a quarter turn and whole columns slid."""
    out = Image.new("RGBA", size)
    a = math.radians(deg)
    for y in range(im.height):
        for x in range(im.width):
            p = im.getpixel((x, y))
            if p[3] == 0:
                continue
            h, side = foot[1] - y, x - foot[0]
            if deg <= 45:
                nx, ny = side + h * math.sin(a), -h * math.cos(a)
            else:   # lying: along = height, across = the old left and right
                nx, ny = h * math.sin(a), side * math.sin(a) - h * math.cos(a)
            # rows and columns are filled twice over so no holes open up between them
            for ex in (0.0, 0.49):
                px, py = int(math.floor(pose_foot[0] + nx + ex)), int(math.floor(pose_foot[1] + ny + ex))
                if 0 <= px < size[0] and 0 <= py < size[1]:
                    out.putpixel((px, py), p)
    return out

def runs_of(im, y):
    xs = [x for x in range(im.width) if im.getpixel((x, y))[3] == 255]
    runs = []
    for x in xs:
        runs[-1].append(x) if runs and x - runs[-1][-1] <= 1 else runs.append([x])
    return [(r[0], r[-1]) for r in runs if len(r) > 2]


def drawn_cut(trunk, foot, up, depth):
    """A notch from the right in every stem, deeper each time."""
    out = Image.new("RGBA", trunk.size)
    y0 = foot[1] - up
    tall = 1 + depth
    for l, r in runs_of(trunk, y0):
        deep = max(2, round((r - l + 1) * [0.5, 0.72, 0.92][depth]))
        for dy in range(-tall, tall + 1):
            near = [s for s in runs_of(trunk, y0 + dy) if s[0] <= r and s[1] >= l]
            if not near:
                continue
            b = near[0][1]
            reach = round(deep * (1.0 - abs(dy) / (tall + 1.0)))
            for i in range(reach):
                edge = i >= reach - 1 or abs(dy) == tall
                out.putpixel((b - i, y0 + dy), DARK if edge else (WOOD if dy <= 0 else WOOD_MID))
    return out


def drawn_stump(trunk, foot, up):
    out = Image.new("RGBA", trunk.size)
    top = foot[1] - up
    out.paste(trunk.crop((0, top, trunk.width, trunk.height)), (0, top))
    for l, r in runs_of(trunk, top):
        for x in range(l, r + 1):
            rim = x in (l, r)
            out.putpixel((x, top), DARK if rim else WOOD)
            out.putpixel((x, top - 1), (0, 0, 0, 0) if rim else (WOOD if (x - l) % 3 else WOOD_MID))
            if not rim:
                out.putpixel((x, top - 2), DARK)
    return out


def blown(crown, heart, s):
    """The crown in a gust: a leaf moves more the farther it is from the heart. Whole pixels, no holes."""
    out = Image.new("RGBA", crown.size)
    for y in range(crown.height):
        for x in range(crown.width):
            d = math.hypot(x - heart[0], y - heart[1])
            sx = x - round(s * min(1.0, d / 30.0))
            if 0 <= sx < crown.width:
                out.putpixel((x, y), crown.getpixel((sx, y)))
    return out


def left(cut, im, *args):
    """The same notch in the other side."""
    flip = Image.Transpose.FLIP_LEFT_RIGHT
    foot, up, d = args
    return cut(im.transpose(flip), (im.width - 1 - foot[0], foot[1]), up, d).transpose(flip)


def young_picture(atlas_in, i):
    (rx, ry, w, h), foot = OLD[i]
    frames = [domed(atlas_in.crop((rx + f * w, ry, rx + (f + 1) * w, ry + h))) for f in range(5)]
    rest = frames[2]
    up = CUT_UP[i]
    def middle(f):
        xs = [px for px in range(w) for py in range(foot[1] - 34) if f.getpixel((px, py))[3] == 255]
        return sum(xs) / len(xs)
    span = trunk_span(rest, foot[1] - 20, foot[0]) or trunk_span(rest, foot[1] - 12, foot[0])
    cx = (span[0] + span[1]) // 2 if span else foot[0]
    return {"frames": frames, "foot": foot, "cuts": [cut_picture(rest, foot, up, d) for d in range(3)],
        "cuts_left": [left(cut_picture, rest, foot, up, d) for d in range(3)],
        "stump": stump_picture(rest, foot, up), "falls": standing_only(rest), "small": True,
        "nuts": [(cx - foot[0] + dx, -26 + dy) for dx, dy in YOUNG_PLACES],
        "sway": [round(middle(f) - middle(rest)) for f in frames]}


def bare_foot(trunk):
    """The painted sand heap and what outlines it come off: the ground the palm stands on shows instead."""
    out = trunk.copy()
    sandy = [(x, y) for y in range(85, out.height) for x in range(out.width) if out.getpixel((x, y))[:3] in SAND]
    top = min((y for _, y in sandy), default=out.height)
    for x, y in sandy:
        out.putpixel((x, y), (0, 0, 0, 0))
    wide = runs_of(out, top - 2)
    for y in range(top - 1, out.height):   # below the heap's top only the trunk's own width stays
        for x in range(out.width):
            if not any(l - 1 <= x <= r + 1 for l, r in wide) or y > 97:
                out.putpixel((x, y), (0, 0, 0, 0))
    return out


def upright(trunk, crown, painted):
    """The planned palm grew curved to the right. Each row of the trunk slides back over its foot, the crown with the top."""
    def at(t, a, b, c):
        return (1 - t) ** 2 * a + 2 * (1 - t) * t * b + t * t * c
    curve = [(at(n / 200, 97, 58, 31), at(n / 200, 33, 34, 48)) for n in range(201)]   # the curve in art-lab's palm.lua
    top_row = 31
    out = Image.new("RGBA", trunk.size)
    for y in range(trunk.height):
        x = min(curve, key=lambda c: abs(c[0] - max(top_row, min(97, y))))[1]
        out.paste(trunk.crop((0, y, trunk.width, y + 1)), (round(33 - x), y))
    over = 33 - 48
    moved = Image.new("RGBA", crown.size)
    moved.paste(crown, (over, 0))
    return out, moved, [(x + over, y) for x, y in painted]


def shaded(im, foot):
    """A soft shadow on the ground round the foot, a little to the right, as the other trees have."""
    out = Image.new("RGBA", im.size)
    for y in range(foot[1] - 4, min(im.height, foot[1] + 4)):
        for x in range(im.width):
            d = ((x - foot[0] - 3) / 11.0) ** 2 + ((y - foot[1]) / 3.0) ** 2
            if d <= 1.0:
                out.putpixel((x, y), (30, 24, 20, 90 if d < 0.45 else 55))
    out.alpha_composite(im)
    return out


def domed(frame):
    """The young palm's crown ran out of its picture and was cut flat: round it off with a ragged edge."""
    box = frame.getbbox()
    xs = [x for x in range(frame.width) if frame.getpixel((x, 0))[3] == 255]
    mid = (min(xs) + max(xs)) / 2.0
    out = frame.copy()
    for x in range(box[0], box[2]):
        lost = round(((x - mid) / 8.0) ** 2) + (x * 7 % 3)
        for y in range(min(lost, 12)):
            out.putpixel((x, y), (0, 0, 0, 0))
    return out


def drawn_picture(i, painted):
    src = ROOT / "tools/palm_src"
    trunk = Image.open(src / ("palm%d_trunk.png" % (i + 1))).convert("RGBA")
    crown = Image.open(src / ("palm%d_crown.png" % (i + 1))).convert("RGBA")
    foot = (DRAWN_FOOT[i], 97)
    trunk = bare_foot(trunk)
    if i == 0:
        trunk, crown, painted = upright(trunk, crown, painted)
    if i in (0, 2):   # the planned and the old giant wear the softer outline; the heavy one keeps its own
        trunk, crown = soften(trunk), soften(crown)
    heart = (sum(x for x, _ in painted) / len(painted), sum(y for _, y in painted) / len(painted) - 4)
    frames = []
    both = Image.alpha_composite(trunk, crown)
    box = both.getbbox()
    cut_to = (max(0, min(box[0] - 2, foot[0] - 14)), box[1], min(both.width, max(box[2] + 2, foot[0] + 16)), both.height)
    for s in SWING:
        frames.append(shaded(Image.alpha_composite(trunk, blown(crown, heart, s)), foot).crop(cut_to))
    nuts = list(painted[:6])
    for dx, dy in [(0, 5), (4, 4), (-4, 4), (0, -5), (5, 0)]:   # more than were painted: beside one of those, so none hangs in the air
        for x0, y0 in painted:
            at = (x0 + dx, y0 + dy)
            if len(nuts) < 6 and all(math.hypot(at[0] - x, at[1] - y) > 4.5 for x, y in nuts):
                nuts.append(at)
    falls = both.copy()
    up = CUT_UP[i + 2]
    moved = (foot[0] - cut_to[0], foot[1] - cut_to[1])
    return {"frames": frames, "foot": moved, "cuts": [drawn_cut(trunk, foot, up, d).crop(cut_to) for d in range(3)],
        "cuts_left": [left(drawn_cut, trunk, foot, up, d).crop(cut_to) for d in range(3)],
        "stump": shaded(drawn_stump(trunk, foot, up), foot).crop(cut_to), "falls": falls.crop(cut_to), "small": False,
        "nuts": [(x - foot[0], y - foot[1]) for x, y in nuts], "sway": [round(s * 0.4) for s in SWING]}


def main():
    atlas_in = Image.open(ROOT / "art/decor.png").convert("RGBA")
    painted = [[tuple(map(int, n.split())) for n in line.split(",")] for line in (ROOT / "tools/palm_src/nuts.txt").read_text().splitlines()]
    pictures = [young_picture(atlas_in, i) for i in range(2)] + [drawn_picture(i, painted[i]) for i in range(6)]
    nut = Image.open(ROOT / "tools/palm_src/nut.png").convert("RGBA")
    nut = nut.crop(nut.getbbox())
    little = Image.open(ROOT / "art/things/coconut_hang.png").convert("RGBA")
    places, records, y = [(nut, (0, 0)), (little, (nut.width + 1, 0))], [], max(nut.height, little.height) + 1
    for p in pictures:
        w, h = p["frames"][0].size
        rec = {"foot": p["foot"], "nuts": p["nuts"], "sway": p["sway"], "small": p["small"]}
        for f, frame in enumerate(p["frames"]):
            places.append((frame, (f * w, y)))
        rec["frame"] = (0, y, w, h)
        y += h + 1
        row = [*p["cuts"], p["stump"], *p["cuts_left"]]
        for i, pic in enumerate(row):
            places.append((pic, (i * (w + 1), y)))
        rec["cuts"] = [(i * (w + 1), y, w, h) for i in range(3)]
        rec["stump"] = (3 * (w + 1), y, w, h)
        rec["cuts_left"] = [(i * (w + 1), y, w, h) for i in range(4, 7)]
        y += h + 1
        foot = p["foot"]
        side = max(foot[0], w - foot[0])
        size = (foot[1] + 2 * side + 16, foot[1] + side + 8)
        rec["pose_foot"] = (side + 4, foot[1] + 4)
        rec["poses"] = []
        for i, deg in enumerate(ANGLES):
            places.append((lean(p["falls"], foot, deg, size, rec["pose_foot"]), (i * (size[0] + 1), y)))
            rec["poses"].append((i * (size[0] + 1), y, size[0], size[1]))
        y += size[1] + 1
        records.append(rec)
    sheet = Image.new("RGBA", (max(pic.width + at[0] for pic, at in places), y))
    for pic, at in places:
        sheet.paste(pic, at)
    sheet.save(ROOT / "art/palm_cut.png")

    def rect(r):
        return "Rect2(%d, %d, %d, %d)" % r

    def vec(v):
        return "Vector2(%d, %d)" % v
    out = ["extends RefCounted", "## Made by tools/palm_art.py. Do not edit by hand: change the script and run it again.",
           "## One record to each palm picture, in art pixels. `frame` is the first of five wind frames side by side;",
           "## cuts and the stump lie on it; `poses` fall to the right with the foot on `pose_foot`; `nuts` (their middles)",
           "## are from the foot; `sway` is how far they swing in each wind frame.", "",
           'const ATLAS := preload("res://art/palm_cut.png")',
           "const NUT := Rect2(0, 0, %d, %d)" % nut.size,
           "const LITTLE_NUT := Rect2(%d, 0, %d, %d)" % (nut.width + 1, little.width, little.height),
           "# which pictures a palm of each look (young 0 1, middle 2 3, big 4 5) may wear; its place picks one",
           "const WEARS := [[0], [0], [2, 4], [2, 4], [5], [5]]", "const PALMS := ["]
    for r in records:
        out.append('\t{"frame": %s, "foot": %s, "small": %s,' % (rect(r["frame"]), vec(r["foot"]), str(r["small"]).lower()))
        out.append('\t\t"cuts": [%s], "stump": %s,' % (", ".join(map(rect, r["cuts"])), rect(r["stump"])))
        out.append('\t\t"cuts_left": [%s],' % ", ".join(map(rect, r["cuts_left"])))
        out.append('\t\t"poses": [%s], "pose_foot": %s,' % (", ".join(map(rect, r["poses"])), vec(r["pose_foot"])))
        out.append('\t\t"nuts": [%s], "sway": %s},' % (", ".join(map(vec, r["nuts"])), r["sway"]))
    out.append("]")
    out += ["", "", "static func picture(look: int, at: Vector2) -> int:", "\tvar wears: Array = WEARS[look]",
            "\treturn wears[posmod(hash(Vector2i(at)), wears.size())]"]
    (ROOT / "scripts/palm_art.gd").write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")

    # a sheet to look at: standing full of coconuts, each cut, stump, the fall
    look = Image.new("RGBA", (1300, len(records) * 140), (206, 184, 138, 255))
    for i, (p, r) in enumerate(zip(pictures, records)):
        foot = p["foot"]
        base_y = i * 140 + 115
        full = p["frames"][2].copy()
        for nx, ny in p["nuts"]:
            n = little if p["small"] else nut
            full.alpha_composite(n, (foot[0] + nx - n.width // 2, foot[1] + ny - n.height // 2))
        pics = [full]
        for c in range(3):
            a = p["frames"][2].copy()
            a.alpha_composite(p["cuts"][c])
            pics.append(a)
        pics.append(p["stump"])
        x = 0
        for pic in pics:
            look.alpha_composite(pic, (x, base_y - foot[1]))
            x += pic.width + 4
        for rr in r["poses"][1:]:
            look.alpha_composite(sheet.crop((rr[0], rr[1], rr[0] + rr[2], rr[1] + rr[3])), (min(x, look.width - rr[2]), max(0, base_y - r["pose_foot"][1])))
            x += rr[2] // 2
    (ROOT / ".godot/palm").mkdir(parents=True, exist_ok=True)
    look.resize((look.width, look.height)).save(ROOT / ".godot/palm/look.png")


main()
