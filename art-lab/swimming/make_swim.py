"""Draws the swimming survivor, frame by frame, out of the same parts as the walking one (scripts/pose.gd).
Run: python make_swim.py   ->  frames.json (every frame as letters), swim_sheet.png, swim_shirt.png, review.png

A frame is 32 x 32 art pixels (1 art pixel = 2 world units), facing right; mirror it for left.
The survivor's foot point is at FOOT. Letters are art.gd's palette; W = foam, w = light water,
m = open mouth, q = the soft rim of an arm (no black lines on the water).
The picture holds the WHOLE body, also what is under water: the game cuts it at the waterline (see README.md).
"""
import json, os, re
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
W, H = 32, 32
OX, OY = 10, 7                 # where the 12 x 17 walking figure sits in a frame
FOOT = (16, 24)
WATER = 15                     # first row under water at full swim depth (sink = (24 - 15) * 2 = 18 units)

src = open(os.path.join(ROOT, "scripts", "pose.gd"), encoding="utf-8").read()
def rows(name):
    body = re.search(r"const %s := \[(.*?)\n\]" % name, src, re.S).group(1)
    return re.findall(r'"([^"]+)"', body)
HEAD, TORSO = rows("HEAD"), rows("TORSO")
_l = re.search(r"const LEGS := \[(.*?)\n\]", open(os.path.join(ROOT, "scripts", "art.gd"), encoding="utf-8").read(), re.S).group(1)
_l = re.findall(r'"([^"]+)"', _l)
_b = re.search(r"const BODY := \[(.*?)\n\]", open(os.path.join(ROOT, "scripts", "art.gd"), encoding="utf-8").read(), re.S).group(1)
BODY = re.findall(r'"([^"]+)"', _b)
LEGS = [_l[i:i + 5] for i in range(0, 20, 5)]

GASP = HEAD[:3] + ["..OHSSSSHO..", "..OSeSSeSO..", "..OSSmmSsO..", "...OBmmBO..."]   # mouth wide open
SHUT = HEAD[:4] + ["..OSssssSO..", "..OSSSSSsO..", "...OBbBBO..."]                   # eyes pressed shut


class Frame:
    def __init__(s):
        s.c, s.fx, s.head = {}, {}, (0, 0)

    def stamp(s, rs, x, y):
        for j, r in enumerate(rs):
            for i, ch in enumerate(r):
                if ch != ".":
                    s.c[(x + i, y + j)] = ch

    def arm(s, path, dx=0, dy=0, far=False):
        """A path of cells from shoulder to hand, with the same rim as pose.gd's arms. far = behind head and body."""
        mine = {}
        pts = [(path[i] + dx, path[i + 1] + dy) for i in range(0, len(path), 2)]
        for i, p in enumerate(pts):
            mine[p] = "s" if far or i == len(pts) - 1 else "S"
        for (x, y) in list(mine):
            for n in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if n in mine or (y >= SURF and n[1] < SURF):   # no dark rim in the air over an arm that is under water
                    continue
                if far:
                    s.c.setdefault(n, "q")
                elif s.c.get(n, ".") in ".Tt":
                    s.c[n] = "q"
        for p, ch in mine.items():
            if far:
                if s.c.get(p, "q") == "q":
                    s.c[p] = ch
            else:
                s.c[p] = ch

    def foam(s, *cells, ch="W"):
        for i in range(0, len(cells), 2):
            s.fx[(cells[i], cells[i + 1])] = ch

    def rows(s):
        g = [["."] * W for _ in range(H)]
        for d in (s.c, s.fx):
            for (x, y), ch in d.items():
                if 0 <= x + OX < W and 0 <= y + OY < H:
                    g[y + OY][x + OX] = ch
        return ["".join(r) for r in g]


SURF = WATER - OY              # the waterline in figure rows (8)


def mirror(path):
    return [11 - v if i % 2 == 0 else v for i, v in enumerate(path)]


# --- side stroke: front crawl with the head up. One arm's way round, 8 steps; the other arm is 4 steps behind.
CRAWL = [
    [9, 8, 10, 8, 11, 7, 12, 7, 13, 7, 14, 7],        # reaching out
    [9, 8, 10, 8, 11, 8, 12, 8, 13, 8, 14, 9],        # the hand goes in
    [9, 8, 10, 9, 11, 10, 11, 11, 11, 12],            # pulling, under water
    [7, 9, 7, 10, 7, 11, 6, 12],
    [4, 8, 3, 8, 2, 8, 1, 8, 0, 8],                   # comes out behind
    [4, 7, 3, 6, 2, 5, 1, 5, 0, 6],                   # the elbow lifts
    [4, 7, 3, 6, 3, 5, 2, 4, 2, 3, 3, 2],             # over the top
    [9, 7, 10, 7, 11, 6, 12, 5, 13, 5, 14, 5],        # and forward
]
CRAWL_IN = {0: [], 1: [15, 7, 16, 6, 14, 6, 17, 8], 2: [15, 7, 17, 7], 4: [-1, 7, 1, 7], 5: [0, 7, -1, 8], 6: [2, 6]}


def trailing(f, dx, dy, kick, lean=1.0):
    """The body under the surface when swimming sideways: it lies back, the legs kick."""
    for r in range(1, 5):
        f.stamp([TORSO[r]], dx + round((1 - r) * 1.0 * lean), SURF - 1 + r + dy)
    k = [0, 1, 1, 0, 0, -1, -1, 0][kick]
    hip = dx + (0 if lean >= 1 else 2)
    for side, s in ((0, k), (1, -k)):
        y = SURF + 3 + dy + side
        pts = [(hip + 1, y), (hip, y), (hip - 1, y + (s > 0)), (hip - 2, y + s), (hip - 3, y + s), (hip - 4, y + s)]
        for i, (x, yy) in enumerate(pts):
            f.c[(x, yy)] = "F" if i >= 4 else ("P" if side else "p")
            if i < 4:
                f.c[(x, yy + 1)] = "p"


def side(n, tired=0):
    f = Frame()
    dx = [2, 3, 3, 2, 2, 3, 3, 2][n]
    dy = [-1, -1, 0, 0, -1, -1, 0, 0][n]
    far = (n + 4) % 8
    f.arm(CRAWL[far], dx - 1, min(dy, 0) - (1 if far == 0 else 0), far=True)
    trailing(f, dx, dy, n)
    f.stamp([TORSO[0]], dx, 7 + dy)
    f.stamp(HEAD, dx + 1, dy)
    f.head = (dx + 1, dy)
    f.arm(CRAWL[n], dx - 1, 0)
    for ph in (n, far):
        c = CRAWL_IN.get(ph, [])
        f.foam(*[v + (dx - 1 if i % 2 == 0 else 0) for i, v in enumerate(c)], ch="W" if ph == n else "w")
    # the feet churn the water a little
    f.foam(*[[-5, 9, -3, 8], [-6, 9], [-4, 8, -6, 10], [-5, 9], [-5, 9, -3, 8], [-6, 8], [-4, 9, -6, 9], [-5, 8]][n], ch="w")
    return f


# --- up and down the screen: breaststroke. Left arm's way round; the right one is its mirror image.
BREAST = [
    [2, 8, 3, 9, 4, 9, 5, 9],
    [2, 8, 2, 9, 3, 10, 4, 10],
    [2, 8, 1, 8, 0, 7, -1, 7],
    [2, 8, 1, 7, 0, 7, -1, 7, -2, 7, -3, 7],
    [2, 8, 1, 7, 0, 7, -1, 7, -2, 8, -2, 9],
    [2, 8, 1, 8, 0, 9, -1, 10],
    [2, 8, 1, 9, 1, 10, 2, 11],
    [2, 8, 2, 9, 3, 10, 4, 10],
]
BREAST_DY = [0, 0, -1, -1, -2, -2, -1, 0]
BREAST_FX = [[], [], [-2, 7], [-4, 7, -3, 6], [-3, 8, -4, 7, -2, 6], [-2, 8], [], []]


def upright(f, dy, legs):
    f.stamp(LEGS[legs], 0, 12 + dy)
    f.stamp(TORSO, 0, 7 + dy)


def front(n):
    f = Frame()
    dy = BREAST_DY[n]
    upright(f, dy, [0, 1, 3, 1, 0, 0, 1, 0][n])
    f.stamp(HEAD, 0, dy)
    f.head = (0, dy)
    for m in (False, True):
        p = BREAST[n]
        f.arm(mirror(p) if m else p)
        c = BREAST_FX[n]
        f.foam(*(mirror(c) if m else c))
    return f


# --- standing still in deep water: hands sweep out and in just under the surface
TREAD = [
    [2, 8, 1, 8, 0, 8, -1, 8], [2, 8, 1, 8, 0, 7, -1, 7, -2, 8], [2, 8, 1, 8, 0, 8, -1, 7, -2, 7, -3, 8], [2, 8, 1, 8, 0, 8, -1, 8, -2, 8, -3, 8],
    [2, 8, 1, 8, 0, 8, -1, 8, -2, 8], [2, 8, 1, 8, 0, 8, -1, 9], [2, 8, 1, 8, 1, 9, 0, 9], [2, 8, 1, 8, 1, 9, 0, 9]]


def tread(n):
    f = Frame()
    dy = [-1, -1, -1, -1, 0, 0, 0, -1][n]
    upright(f, dy, [0, 1, 1, 0, 2, 3, 3, 2][n])
    f.stamp(HEAD, 0, dy)
    f.head = (0, dy)
    f.arm(TREAD[n])
    f.arm(mirror(TREAD[(n + 1) % 8]))
    return f


# --- strength runs low. Three pictures of getting worse; each is 8 steps of: up for air, arms slap, head goes under.
UP_L = [[2, 8, 1, 7, 0, 6, -1, 5, -1, 4, -1, 3], [2, 8, 1, 7, 0, 7, -1, 6, -2, 5, -3, 5], [2, 8, 1, 7, 0, 7, -1, 7, -2, 7, -3, 8]]
TIRED_DY = [
    [-1, 0, 1, 2, 3, 2, 0, -2],
    [-1, 1, 3, 5, 5, 3, 0, -2],
    [1, 3, 6, 8, 8, 6, 2, 0],
]


def tired(level, n):
    f = Frame()
    dy = TIRED_DY[level][n]
    dx = [0, 0, 1, 0, 0, -1, 0, 0][n]
    upright(f, dy, [1, 3, 1, 0, 1, 3, 1, 2][n])
    f.stamp(GASP if n in (0, 6, 7) else (SHUT if n in (2, 3, 4, 5) else HEAD), dx, dy)
    f.head = (dx, dy)
    lift = min(dy, 3 + level)
    # one arm reaches while the other slaps the water, then they change
    l = [2, 1, 0, 2, 1, 0, 1, 2][n]
    r = [1, 2, 1, 0, 0, 1, 2, 2][n]
    if level == 0:
        l, r = max(l, 1), max(r, 1)
    f.arm(UP_L[l], 0, lift // 2)
    f.arm(mirror(UP_L[r]), 0, lift // 2)
    a, b = [], []
    if l == 2: a += [-4, 7, -5, 6, -3, 6]
    if r == 2: b += mirror([-4, 7, -5, 6, -3, 6])
    if level >= 1:
        if l == 2: a += [-5, 4, -2, 5, -6, 7]
        if r == 2: b += mirror([-5, 4, -2, 5, -6, 7])
        if n in (2, 3): a += [1, 6, 10, 6, 3, 5]
    if level == 2:
        if n in (2, 5): a += [0, 4, 11, 5, -2, 6, 13, 6, 5, 3 if n == 2 else 5]
        if n in (3, 4): b += [4, 7, 7, 7, 5 + n % 2, 6]
    f.foam(*a)
    f.foam(*b)
    if level and n in (3, 4): f.foam(5, 7, 7, 6 + n % 2, ch="w")
    return f


# --- going under, once: a last breath, one hand stays up, then only rings and bubbles
UNDER_DY = [0, 2, 4, 6, 8, 9, 10, 11, 12, 13, 14, 15]


def under(n):
    f = Frame()
    dy = UNDER_DY[n]
    upright(f, dy, [1, 3, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0][n])
    f.stamp(GASP if n == 0 else SHUT, 0, dy)
    f.head = (0, dy)
    if n < 3:
        f.arm(UP_L[0], 0, n)
    if n < 9:                  # the hand that goes last
        y = [0, 1, 1, 2, 2, 3, 5, 6, 8][n]
        f.arm([9, 8 + y, 10, 7 + y, 10, 6 + y, 10, 5 + y, 10, 4 + y, 10, 3 + y])
        if n in (3, 4, 5):     # open fingers
            f.c[(9, 2 + y)] = f.c[(11, 2 + y)] = "S"
            f.c[(9, 1 + y)] = f.c[(11, 1 + y)] = f.c[(10, 1 + y)] = "q"
    f.foam(*[[-4, 6, 14, 6], [-3, 6, 12, 5, 1, 6], [0, 6, 4, 5, 9, 5, 13, 6], [2, 7, 5, 6, 7, 7], [4, 7, 7, 7], [5, 7], [8, 7, 12, 7], [9, 7, 11, 7], [5, 7], [6, 6, 4, 7], [5, 7], [6, 7]][n])
    f.foam(*[[], [], [], [3, 6], [5, 6], [6, 6, 4, 7], [5, 7, 6, 6], [4, 6, 6, 7], [6, 6, 7, 7], [7, 7], [6, 6], []][n], ch="w")
    return f


# --- from wading to swimming: knees bend, push off, lie down on the water. Backwards when the feet find the ground.
def push(n):
    f = Frame()
    dx, dy = [(0, 1), (1, 0), (1, 0), (2, -1)][n]
    if n < 2:
        upright(f, dy, 1)
    else:
        trailing(f, dx, dy, 0, 0.5 if n == 2 else 1.0)
        f.stamp([TORSO[0]], dx, 7 + dy)
    f.stamp(HEAD, dx + (n > 1), dy)
    f.head = (dx + (n > 1), dy)
    f.arm([[2, 8, 1, 8, 0, 9], [2, 8, 1, 8, 0, 7], [3, 8, 2, 8, 1, 8], [4, 8, 3, 8, 2, 8]][n])
    f.arm([[10, 8, 11, 9, 11, 10], [10, 8, 11, 8, 12, 8], [10, 8, 11, 7, 12, 7, 13, 7], CRAWL[0]][n], 1 if n == 3 else 0)
    f.foam(*[[], [13, 7], [-2, 7, 15, 7], [16, 7, -3, 8]][n])
    return f


# --- thrown about by the currents of the deep water: no stroke any more, arms wherever the water takes them
def tossed(n):
    f = Frame()
    dx = [0, 1, 1, 0, 0, -1, -1, 0][n]
    dy = [0, -1, 1, 2, 0, -1, 1, 2][n]
    upright(f, dy, [1, 3, 1, 0, 1, 3, 1, 0][n])
    f.stamp(GASP if n % 4 < 2 else SHUT, dx, dy)
    f.head = (dx, dy)
    high, flat = [2, 8, 1, 7, 0, 6, -1, 5, -1, 4, -2, 3], [2, 8, 1, 7, 0, 7, -1, 6, -2, 6, -3, 6]
    f.arm(high if n < 4 else flat, dx, dy // 2)
    f.arm(mirror(flat if n < 4 else high), dx, dy // 2)
    s = [12, 7, 14, 6, 15, 7, 13, 5]
    if n % 4 in (2, 3):
        f.foam(*(s if n < 4 else mirror(s)))
    return f


def walk(n):                   # today's own walk, only so the two can be laid side by side
    f = Frame()
    dy = -1 if n % 2 else 0
    f.stamp(LEGS[n], 0, 12 + dy)
    f.stamp(BODY, 0, dy)
    f.head = (0, dy)
    return f


ANIMS = {
    "walk": (8, True, [walk(n) for n in range(4)]),
    "push": (8, False, [push(n) for n in range(4)]),
    "side": (7, True, [side(n) for n in range(8)]),
    "front": (7, True, [front(n) for n in range(8)]),
    "tread": (5, True, [tread(n) for n in range(8)]),
    "tired_1": (6, True, [tired(0, n) for n in range(8)]),
    "tired_2": (7, True, [tired(1, n) for n in range(8)]),
    "tired_3": (8, True, [tired(2, n) for n in range(8)]),
    "under": (8, False, [under(n) for n in range(12)]),
    "tossed": (8, True, [tossed(n) for n in range(8)]),
}

PAL = {"O": (28, 24, 22), "H": (52, 40, 32), "S": (170, 128, 98), "s": (140, 102, 78), "e": (36, 30, 28), "B": (70, 54, 42),
       "b": (90, 70, 54), "P": (82, 86, 92), "p": (62, 66, 72), "F": (44, 36, 30), "m": (60, 28, 26), "q": (98, 72, 57),
       "W": (237, 247, 237), "w": (158, 208, 200)}


def picture(rs, shirt=None, only=None):
    im = Image.new("RGBA", (W, H))
    for y, r in enumerate(rs):
        for x, ch in enumerate(r):
            if ch == "." or (only and ch not in only) or (only is None and shirt is None and ch in "Tt"):
                continue
            c = PAL.get(ch) or shirt[0 if ch == "T" else 1]
            im.putpixel((x, y), (*c, 255))
    return im


if __name__ == "__main__":
    out = {"size": [W, H], "foot": FOOT, "water_row": WATER, "anims": {}}
    for k, (fps, loop, fs) in ANIMS.items():
        out["anims"][k] = {"fps": fps, "loop": loop, "head": [f.head for f in fs], "frames": [f.rows() for f in fs]}
    json.dump(out, open(os.path.join(HERE, "frames.json"), "w"), indent=0)
    n = len(ANIMS)
    sheet, shirt = Image.new("RGBA", (W * 12, H * n)), Image.new("RGBA", (W * 12, H * n))
    review = Image.new("RGBA", (W * 12, H * n), (63, 128, 136, 255))
    for j, (k, a) in enumerate(out["anims"].items()):
        for i, rs in enumerate(a["frames"]):
            sheet.paste(picture(rs), (i * W, j * H))
            shirt.paste(picture(rs, ((255,) * 3, (199,) * 3), "Tt"), (i * W, j * H))
            p = picture(rs, ((158, 113, 120), (123, 88, 94)))
            low = p.crop((0, WATER, W, H))
            low.putalpha(low.getchannel("A").point(lambda v: v * 4 // 10))
            q = Image.new("RGBA", (W, H)); q.paste(low, (0, WATER)); q.paste(p.crop((0, 0, W, WATER)), (0, 0))
            review.alpha_composite(q, (i * W, j * H))
    sheet.save(os.path.join(HERE, "swim_sheet.png"))
    shirt.save(os.path.join(HERE, "swim_shirt.png"))
    review.resize((review.width * 4, review.height * 4), 0).convert("RGB").save(os.path.join(HERE, "review.png"))
