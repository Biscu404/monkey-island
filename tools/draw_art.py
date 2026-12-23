"""Paints the alpha art (one PNG per thing) with one shared palette: tools/draw_art.py [repo root]
1 pixel here = 2 world units, the same as the survivor. Outlines are a darker shade of the colour beside them."""
import math, os, random, sys
from PIL import Image, ImageDraw

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def h(s):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


# three tones per colour (shade, base, light); water has five
PAL = {
    "1": "5d3f29", "2": "8a623c", "3": "b48854",   # wood
    "q": "a48452", "w": "c8a768", "e": "e6cc90",   # rope, cut wood
    "a": "62655f", "s": "8c8e85", "d": "b4b4a4",   # stone
    "z": "485061", "x": "6a7589", "c": "9ba7b6",   # flint, metal
    "r": "35532f", "t": "56803a", "y": "82a54a",   # leaf
    "f": "6c8c3a", "g": "99b352", "h": "c6d578",   # fibre
    "j": "7c3035", "k": "ac473c", "l": "d26f50",   # red
    "u": "c45a2a", "i": "eb9638", "o": "ffd56c",   # fire
    "m": "8c5c32", "n": "bd8c3e", "b": "e2bc62",   # dry grass
    "N": "bab29a", "v": "dbd3bc", "B": "f4eeda",   # white
    "P": "8a4a34", "Q": "b26744", "R": "d08a60",   # clay
    "Z": "2a4a58", "X": "386572", "C": "4c8886", "V": "79aea2", "M": "c4e6d6",   # water
}
C = {k: h(v) for k, v in PAL.items()}
CLEAR = (0, 0, 0, 0)
BLUEPRINT = (255, 244, 190, 170)


def new(w, ht):
    return Image.new("RGBA", (w, ht), CLEAR)


def outline(im, k=0.5):
    """A one pixel rim around the shape, a darker shade of the pixel it touches."""
    src = im.load()
    out = im.copy()
    px = out.load()
    for y in range(im.height):
        for x in range(im.width):
            if src[x, y][3]:
                continue
            for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
                a, b = x + dx, y + dy
                if 0 <= a < im.width and 0 <= b < im.height and src[a, b][3] == 255:
                    r, g, bl, _ = src[a, b]
                    px[x, y] = (int(r * k), int(g * k), int(bl * k * 1.08), 255)
                    break
    return out


def grid(rows, line=True, size=16):
    """A picture typed as text, one letter per pixel, centred on a square canvas."""
    w = max(len(r) for r in rows)
    im = new(size, size)
    ox, oy = (size - w) // 2, (size - len(rows)) // 2
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                im.putpixel((ox + x, oy + y), C[ch])
    return outline(im) if line else im


class P:
    """A canvas with a few brushes."""
    def __init__(self, w, ht):
        self.im = new(w, ht)
        self.d = ImageDraw.Draw(self.im)

    def poly(self, pts, c):
        self.d.polygon(pts, fill=C.get(c, c))
        return self

    def rect(self, x0, y0, x1, y1, c):
        self.d.rectangle((x0, y0, x1, y1), fill=C.get(c, c))
        return self

    def oval(self, x0, y0, x1, y1, c):
        self.d.ellipse((x0, y0, x1, y1), fill=C.get(c, c))
        return self

    def line(self, pts, c, w=1):
        self.d.line(pts, fill=C.get(c, c), width=w)
        return self

    def dot(self, x, y, c):
        if 0 <= x < self.im.width and 0 <= y < self.im.height:
            self.im.putpixel((x, y), C.get(c, c))
        return self

    def add(self, other, at=(0, 0)):
        self.im.alpha_composite(other.im if isinstance(other, P) else other, at)
        self.d = ImageDraw.Draw(self.im)
        return self


OUT = {}


def save(name, im):
    OUT[name] = im.im if isinstance(im, P) else im


# ---------------------------------------------------------------- materials
save("materials/branch", grid([
    "..........3.", ".....3...32.", ".....32.32..", "......3321..", ".....332....",
    "..3.332.....", "..2332.32...", "...32...3...", "..321.......", ".321........", "321........."]))
save("materials/stone", grid([
    "....dddd....", "..ddddddss..", ".dddddsssss.", ".ddsssssssa.", "dsssssssssaa",
    "ssssssssaaaa", ".sssssaaaaa.", "..aaaaaaaa.."]))
save("materials/flint", grid([
    "......c.....", ".....ccx....", "....cccxz...", "...ccxxxz...", "..cccxxxxz..",
    ".ccxxxxzzzz.", ".cxxxxzzzzz.", "..xxzzzzzz.."]))
save("materials/palm_leaf", grid([
    "..........yy.", ".......y.yyt.", ".....yyytyt.y", "....y.yyqttyt", "..yyyyyqtttt.",
    "..y.ytqttr.t.", ".ytytqrrr.r..", "..ttqrr.r....", ".ttqr.r......", "..qr.........", ".q..........."]))
save("materials/vine", grid([
    "..r....r....", "..t....t....", ".yt....ty...", ".yyr...t....", "..t...ytt...",
    "..t....t.r..", ".yt....t.ty.", "..ty..ytyty.", "..t....r.t..", "..r......r.."]))
save("materials/moss", grid([
    "............", "............", "....hgg.....", "..hgggfgh...", ".hggfggggf..",
    ".gggggfggff.", "gfggfgggfff.", ".ffffffffff."]))
save("materials/dry_grass", grid([
    "..b......b..", "..bn..b..n..", "...n..b.n...", "b..n..n.n..b", "bn..n.n.n.nb",
    ".nn.nnnnn.n.", "..nnnnnnnnn.", "...mnmnmnm..", "....mmmmm...", "....1mmm1..."]))
save("materials/log", grid([
    "........ee..", "......33eeee", "....33332ewe", "..3333322eee", ".33323222ee.",
    "33222222222.", ".2222122211.", "..21111111..", "...1111....."]))
save("materials/resin", grid([
    ".....i......", ".....ii.....", "....ioiu....", "....ooiu....", "...ioiiiu...",
    "...iiiiiuu..", "...uiiiuuu..", "....uuuuu..."]))
save("materials/fibre", grid([
    ".h..g.h..g..", ".gh.g.g.hg..", "..ggghgggf..", "...gghggf...", "....qwwq....",
    "....qwwq....", "...gghggf...", "..ggfgfggf..", ".gf.g.f.gf..", ".f..f.f..f.."]))
save("materials/rope", grid([
    "...wwwwww...", "..weeeeeew..", ".weqqqqqqww.", ".wq.wwww.qw.", ".wqwqqqqwqw.",
    ".wwqwwwwqww.", "..qwwwwwwqw.", "...qqqqqq.ww", "..........qw", "...........q"]))
save("materials/plank", grid([
    "..........eee.", "........eewwqq", "......eewwqq..", "....eewwqq.eee", "..eewwqq.eewwq",
    "eewwqq.eewwqq.", "22qq.eewwqq...", "...eewwqq.....", "...22qq......."]))
save("materials/husk", grid([
    "...222222...", "..21111112..", ".2111111112.", "211111111112", "212111111212",
    ".2121111212.", "..22222222..", "....2..2...."]))
save("materials/tinder", grid([
    "............", "...b..e.....", "..n.bbn.b.e.", ".e.nbenbbn..", "..bnnbbnmbb.",
    ".nbmnbnbnmn.", "bmnnmnmnnmnb", ".mmnmmmnmm..", "..1mm1mm1..."]))
save("materials/steel", grid([
    "........cc..", "..c...ccccx.", "..ccccBccxx.", "...ccBccxxz.", "...cBccxxz..",
    "..cccxxxxzz.", ".ccxxxxzz...", ".xxz.zz.z...", ".z.........."]))
save("materials/clay", grid([
    "............", "....RRR.....", "..RRRQQQR...", ".RRQQQQQQQ..", ".RQQPQQQQQP.",
    "RQQQQQQPQPP.", "QQQPQQQPPPP.", ".PPPPPPPPP.."]))
save("materials/charcoal", grid([
    "............", "....aa......", "...azzx.....", "..1zzz1.aa..", ".11zz11azz1.",
    ".111111azz11", "..11111.1111", "........111."]))

# ---------------------------------------------------------------- coconut family: one shape
HALF = [
    "...222222222...", "..2.........2..", ".3...........2.", "3.............2", "333.........221",
    ".32222222222211", "..322222222111.", "...2222211111..", ".....111111...."]


def half(rim, inside, body=("3", "2", "1"), water=None):
    """The same half shell every time; only what is inside and the colour change."""
    lt, mid, dk = body
    p = P(16, 16)
    p.oval(1, 6, 14, 14, dk).oval(1, 5, 13, 13, mid).oval(2, 6, 9, 11, lt)
    p.rect(1, 3, 14, 7, CLEAR)
    p.oval(1, 4, 14, 10, mid)      # rim
    p.oval(2, 5, 13, 9, rim)
    p.oval(3, 6, 12, 9, inside)
    if water:
        p.oval(4, 7, 11, 9, water).line([(5, 7), (7, 7)], "M")
    return outline(p.im)


save("items/half_coconut", half("B", "v", water="V"))
save("items/shell", half("3", "1"))
save("items/shell_water", half("3", "1", water="C"))
dark = half("2", "1", body=("2", "1", "1")).point(lambda v: v)
save("materials/husk", dark)      # husk: the shell, darker


def coconut():
    p = P(16, 16)
    p.oval(3, 3, 13, 14, "1").oval(3, 3, 12, 12, "2").oval(4, 4, 8, 7, "3")
    for x, y in ((7, 6), (10, 6), (9, 9)):
        p.rect(x, y, x + 1, y, "1")
    p.line([(8, 1), (8, 3)], "q").line([(5, 11), (7, 12)], "1")
    return outline(p.im)


save("items/coconut", coconut())

# ---------------------------------------------------------------- food
save("items/berries", grid([
    "......ty....", ".....tyyy...", ".....rt.....", "..llkr.llk..", ".lkkkjlkkkj.",
    ".kkkjjkkkjj.", "..jj.llk.j..", "....lkkkj...", "....kkkjj...", ".....jjj...."]))
FISH = ["......cc......", "...cccccx...x.", ".cccccccxx.xx.", "cBzccccccxxx..",
        "vvvcvvvvxxxx..", ".vvvvvvvx..zz.", "...vvvv.....z."]
save("items/fish", grid(FISH))
BIG = ["......yyy.......", "....tttttt....t.", "..ttttttttt..tt.", ".ttttttttttttt..", "tBrtttttttttr...",
       "eeeetteeetrrrr..", ".eeeeeeeeer..rr.", "..eeeeeee.....r.", ".....ee........."]
save("items/big_fish", grid(BIG))


def cooked(rows):
    swap = str.maketrans({"c": "3", "x": "2", "z": "1", "v": "w", "B": "1", "t": "2", "y": "3", "r": "1", "e": "w"})
    rows = [r.translate(swap) for r in rows]
    mid = len(rows) // 2
    for y in range(mid - 1, mid + 2):
        r = list(rows[y])
        for x in (5, 8, 11):
            x -= y - mid
            if x < len(r) and r[x] != ".":
                r[x] = "1"
        rows[y] = "".join(r)
    return grid(rows)


save("items/cooked_fish", cooked(FISH))
save("items/cooked_big_fish", cooked(BIG))
save("items/can", grid([
    "..dddddd..", ".dBBddddd.", ".sssssssa.", ".kkkkkkkj.", ".klwwwkkj.", ".klwkwkkj.",
    ".klwwwkkj.", ".kkkkkkkj.", ".dssssssa.", "..aaaaaa.."]))
save("items/bottle", grid([
    "...zz...", "...xx...", "...VC...", "..VVCC..", ".MVVCCX.", ".MVVCCX.", ".vBvvNN.", ".vvvvNN.",
    ".MCCCXX.", ".MCCCXX.", ".CCCXXX.", "..XXXX.."]))

# ---------------------------------------------------------------- icons (heart, food, water)
save("icons/heart", grid(["..lk....lk..", ".lBkk..lkkj.", ".lkkkkkkkkj.", ".kkkkkkkkkj.",
                          "..kkkkkkkj..", "...kkkkkj...", "....kkkj....", ".....kj....."]))
save("icons/food", coconut())
save("icons/water", grid([".....V......", ".....VC.....", "....VVCC....", "...VMVCCX...", "..VMVCCCCX..",
                          "..VVCCCCCX..", "..CCCCCCXX..", "...XXXXXX..."]))


# ---------------------------------------------------------------- tools, built from layers so blueprints line up
def handle():
    p = P(16, 16)
    p.line([(2, 13), (10, 5)], "2", 2).line([(2, 12), (9, 5)], "3").line([(2, 14), (3, 14)], "1")
    return p


def axe_head(lt, mid, dk):
    p = P(16, 16)
    p.poly([(7, 2), (11, 1), (14, 4), (13, 9), (11, 7), (9, 5)], mid)
    p.line([(7, 2), (11, 1), (14, 4)], lt).line([(13, 5), (13, 9)], dk).line([(12, 8), (10, 6)], dk)
    return p


def binding():
    p = P(16, 16)
    p.line([(8, 4), (11, 7)], "g").line([(7, 5), (10, 8)], "h").line([(9, 3), (12, 6)], "f")
    return p


def rod_pole():
    p = P(16, 16)
    p.line([(2, 14), (12, 2)], "2").line([(2, 13), (11, 2)], "3").line([(2, 14), (4, 12)], "1", 2)
    return p


def rod_line():
    p = P(16, 16)
    p.line([(12, 2), (13, 5), (13, 11)], "v").line([(13, 12), (13, 13), (12, 13), (11, 12)], "c")
    p.dot(13, 8, "k").dot(13, 9, "B")
    return p


def layered(*layers):
    p = P(16, 16)
    for i, l in enumerate(layers):
        p.add(outline(l.im) if i < 2 else l.im)
    return p.im


PARTS = {}
PARTS["stone_axe"] = {"branch_1": handle(), "stone_1": axe_head("d", "s", "a"), "fibre_1": binding()}
PARTS["flint_axe"] = {"branch_1": handle(), "flint_1": axe_head("c", "x", "z"), "fibre_1": binding()}
PARTS["fishing_rod"] = {"branch_1": rod_pole(), "fibre_1": rod_line()}
for k in ("stone_axe", "flint_axe", "fishing_rod"):
    save("items/" + k, layered(*PARTS[k].values()))


def torch_stick():
    p = P(16, 16)
    p.line([(4, 14), (9, 7)], "2", 2).line([(4, 13), (8, 7)], "3")
    return p


def torch_head(cols):
    p = P(16, 16)
    p.poly([(7, 6), (9, 3), (12, 3), (13, 6), (11, 9), (8, 9)], cols[0])
    p.line([(9, 3), (8, 6)], cols[1]).line([(11, 3), (10, 7)], cols[1])
    return p


def torch_resin():
    p = P(16, 16)
    p.rect(9, 6, 11, 7, "u").dot(10, 6, "i").dot(12, 5, "u")
    return p


def torch_tie():
    p = P(16, 16)
    p.line([(7, 8), (11, 10)], "g").line([(8, 9), (10, 10)], "f")
    return p


PARTS["torch"] = {"branch_1": torch_stick(), "dry_grass_1": torch_head("nb"), "resin_1": torch_resin(), "fibre_1": torch_tie()}
TORCH = layered(*PARTS["torch"].values())
save("items/torch", TORCH)
lit = P(16, 16).add(TORCH)
flame = P(16, 16)
flame.poly([(7, 6), (8, 3), (10, 4), (11, 0), (12, 3), (14, 2), (13, 7), (10, 8)], "u")
flame.poly([(8, 6), (10, 3), (11, 3), (12, 5), (10, 7)], "i").rect(10, 5, 11, 6, "o")
save("items/torch_lit", lit.add(outline(flame.im)).im)


def fire_bow():
    p = P(16, 16)
    p.line([(2, 11), (3, 6), (6, 3), (11, 2), (13, 3)], "2", 2).line([(3, 6), (6, 3), (11, 2)], "3")
    p.line([(3, 11), (13, 4)], "v")
    p.line([(6, 4), (11, 13)], "w", 2).line([(6, 4), (8, 7)], "e").dot(11, 14, "1")
    return outline(p.im)


save("items/fire_bow", fire_bow())
save("items/fire_axe", layered(handle(), axe_head("l", "k", "j"), (lambda p: p.line([(13, 3), (14, 8)], "c"))(P(16, 16))))


def slices(im, cuts):
    """Splits a finished picture into the pieces a blueprint fills in, left to right."""
    out, x0 = [], 0
    for x1 in cuts + [im.width]:
        p = P(*im.size)
        p.add(im.crop((x0, 0, x1, im.height)), (x0, 0))
        out.append(p)
        x0 = x1
    return out


M = OUT["materials/fibre"]
PARTS["fibre"] = dict(zip(("palm_leaf_1", "vine_1"), slices(M, [8])))
PARTS["rope"] = dict(zip(("fibre_1", "fibre_2", "fibre_3"), slices(OUT["materials/rope"], [6, 10])))
PARTS["plank"] = {"log_1": slices(OUT["materials/plank"], [])[0]}


# ---------------------------------------------------------------- builds (bottom middle = where it stands)
def stones_ring(p, pick):
    spots = [(4, 17), (8, 15), (14, 15), (19, 17), (2, 19), (21, 19), (5, 20), (10, 21), (15, 21), (18, 20)]
    for i in sorted(pick, key=lambda i: spots[i][1]):
        x, y = spots[i]
        q = P(24, 24)
        q.oval(x - 1, y - 1, x + 3, y + 2, "s").line([(x, y - 1), (x + 2, y - 1)], "d").line([(x, y + 2), (x + 2, y + 2)], "a")
        p.add(outline(q.im))
    return p


def fire_log(a, b):
    q = P(24, 24)
    q.line([a, b], "2", 3).line([(a[0], a[1] - 1), (b[0], b[1] - 1)], "3").dot(a[0], a[1], "e").dot(b[0], b[1], "1")
    return P(24, 24).add(outline(q.im))


def fire_flame():
    q = P(24, 24)
    q.poly([(7, 18), (6, 13), (8, 14), (9, 8), (11, 11), (12, 3), (15, 10), (16, 8), (17, 13), (18, 12), (16, 18), (12, 20)], "u")
    q.poly([(9, 17), (9, 13), (11, 14), (12, 8), (14, 13), (15, 14), (14, 18), (11, 19)], "i")
    q.poly([(11, 17), (12, 13), (13, 16), (12, 18)], "o")
    return outline(q.im, 0.65)


grass = P(24, 24)
for x, y in ((8, 11), (10, 9), (12, 10), (14, 9), (16, 12), (11, 12), (13, 12)):
    grass.line([(12, 18), (x, y)], "n").dot(x, y, "b")
camp = {"stone_1": stones_ring(P(24, 24), [0, 1, 4, 6, 7]), "stone_2": stones_ring(P(24, 24), [2, 3, 5, 8, 9]),
        "branch_1": fire_log((6, 19), (17, 15)), "branch_2": fire_log((17, 19), (6, 15)), "dry_grass_1": P(24, 24).add(outline(grass.im))}
PARTS["campfire"] = camp
lit = P(24, 24)
for k in ("stone_1", "stone_2", "branch_1", "branch_2"):
    lit.add(camp[k])
save("builds/campfire_lit", lit.add(fire_flame()).add(stones_ring(P(24, 24), [7, 8])).im)
ash = P(24, 24).add(camp["stone_1"]).add(camp["stone_2"])
a = P(24, 24)
a.oval(6, 15, 17, 20, "a").oval(8, 16, 15, 19, "s").line([(8, 17), (14, 19)], "1", 2).line([(10, 16), (13, 16)], "z").dot(12, 17, "d")
save("builds/campfire_out", ash.add(a).add(stones_ring(P(24, 24), [7, 8])).im)


def stash_box(left):
    p = P(24, 20)
    p.poly([(3, 9), (20, 9), (19, 18), (4, 18)], "1").rect(5, 11, 18, 13, "2").rect(5, 15, 18, 16, "2")
    rng = random.Random(3)
    for i in range(46):   # a heap of fronds, duller than the living leaves so it hides on the forest floor
        x, y = rng.randint(3, 20), rng.randint(4, 11)
        if (x - 11.5) ** 2 / 90 + (y - 8) ** 2 / 16 > 1:
            continue
        c = "r" if y > 8 else ("t" if rng.random() < .75 else "f")
        d = -1 if x < 12 else 1
        p.line([(x, y), (x + d * 3, y + 2)], c).dot(x, y - 1, c)
    im = outline(p.im)
    return slices(im, [12])[0 if left else 1]


PARTS["leaf_stash"] = {"palm_leaf_1": stash_box(True), "palm_leaf_2": stash_box(False)}
save("builds/leaf_stash", P(24, 20).add(PARTS["leaf_stash"]["palm_leaf_1"]).add(PARTS["leaf_stash"]["palm_leaf_2"]).im)


def post(x0, x1):
    p = P(16, 24)
    p.rect(x0, 3, x1, 22, "2").line([(x0, 3), (x0, 22)], "3").line([(x1, 4), (x1, 22)], "1").line([(x0, 3), (x1, 3)], "e")
    return P(16, 24).add(outline(p.im))


def leaves():
    p = P(16, 24)
    p.rect(0, 6, 15, 21, "r")
    for row in range(5):     # calm woven bands, not speckle
        y = 6 + row * 3
        for x in range(-4 + (row % 2) * 4, 16, 8):
            p.line([(x, y + 2), (x + 3, y), (x + 6, y)], "t", 2).line([(x + 2, y), (x + 5, y)], "y")
    p.line([(0, 5), (15, 5)], "t").line([(0, 22), (15, 22)], (28, 40, 24, 255))
    for x in (1, 5, 9, 13):
        p.dot(x, 4, "t")
    return p


vine = P(16, 24)
vine.line([(0, 11), (5, 12), (10, 11), (15, 11)], "q").line([(0, 17), (6, 16), (15, 17)], "q")
moss = P(16, 24)
for x, y in ((5, 8), (9, 19), (4, 15), (10, 14)):
    moss.oval(x, y, x + 2, y + 1, "g").dot(x, y, "h")
lw = {"palm_leaf_1": leaves(), "branch_1": post(1, 3), "branch_2": post(12, 14), "vine_1": vine, "moss_1": moss}
PARTS["leaf_wall"] = lw
full = P(16, 24)
for l in lw.values():
    full.add(l)
save("builds/leaf_wall", full.im)


def upright(x, top):
    p = P(16, 24)
    p.rect(x, top + 2, x + 4, 22, "2").line([(x, top + 2), (x, 22)], "3").line([(x + 4, top + 2), (x + 4, 22)], "1")
    p.line([(x + 2, 12), (x + 2, 17)], "1").oval(x, top, x + 4, top + 3, "e").dot(x + 2, top + 1, "q")
    return p


rope = P(16, 24)
for y in (8, 17):
    rope.line([(0, y), (15, y)], "w").line([(0, y + 1), (15, y + 1)], "q")
    for x in (2, 7, 12):
        rope.dot(x, y, "e")
PARTS["log_wall"] = {"log_1": upright(0, 2), "log_2": upright(5, 1), "log_3": upright(11, 3), "rope_1": rope}
full = P(16, 24)
for l in PARTS["log_wall"].values():
    full.add(l)
save("builds/log_wall", full.im)


def table_leg(x0, x1):
    p = P(24, 24)
    for x in (x0, x1):
        p.rect(x, 13, x + 2, 21, "2").line([(x, 13), (x, 21)], "3").line([(x + 2, 13), (x + 2, 21)], "1")
    return P(24, 24).add(outline(p.im))


legs = table_leg(3, 18).add(table_leg(6, 15))
top = P(24, 24)
top.poly([(4, 8), (19, 8), (22, 13), (1, 13)], "w").line([(4, 8), (19, 8)], "e").line([(3, 11), (20, 11)], "q")
top.rect(1, 14, 22, 15, "2").line([(1, 15), (22, 15)], "1").line([(8, 10), (11, 10)], "2").dot(16, 9, "s").dot(17, 9, "d")
lash = P(24, 24)
for x in (4, 19):
    lash.line([(x, 15), (x, 17)], "g").line([(x + 1, 15), (x + 1, 17)], "f")
PARTS["crafting_table"] = {"log_1": legs, "log_2": P(24, 24).add(outline(top.im)), "fibre_1": lash}
full = P(24, 24)
for l in PARTS["crafting_table"].values():
    full.add(l)
save("builds/crafting_table", full.im)


def chest_part(i):
    p = P(24, 20)
    if i == 0:    # back of the lid
        p.poly([(4, 4), (19, 4), (21, 9), (2, 9)], "3").line([(4, 4), (19, 4)], "e").line([(3, 7), (20, 7)], "2")
    elif i == 1:  # lid edge
        p.rect(2, 9, 21, 10, "2")
    elif i == 2:  # front, upper board
        p.rect(3, 11, 20, 14, "2").line([(3, 11), (20, 11)], "3")
    else:         # front, lower board
        p.rect(3, 15, 20, 18, "2").line([(3, 15), (20, 15)], "1").line([(3, 18), (20, 18)], "1")
    return P(24, 20).add(outline(p.im))


rp = P(24, 20)
for x in (6, 16):
    rp.line([(x + 1, 4), (x, 9), (x, 18)], "w").line([(x + 2, 4), (x + 1, 9), (x + 1, 18)], "q")
seal = P(24, 20)
seal.rect(10, 10, 13, 13, "z").rect(10, 10, 13, 10, "c").dot(11, 12, "i").dot(12, 12, "u")
PARTS["chest"] = {"plank_1": chest_part(0), "plank_2": chest_part(1), "plank_3": chest_part(2), "plank_4": chest_part(3),
                  "rope_1": rp, "resin_1": seal}
full = P(24, 20)
for l in PARTS["chest"].values():
    full.add(l)
save("builds/chest", full.im)

# what is smeared on a wall, fire and smoke
p = P(16, 16)
for x, y, r in ((3, 3, 3), (11, 6, 4), (5, 11, 3), (13, 13, 2)):
    p.oval(x - r, y - r + 1, x + r - 1, y + r - 2, "Q").line([(x - 1, y - r + 1), (x + 1, y - r + 1)], "R").dot(x, y + r - 1, "P")
save("builds/wall_clay", p)
p = P(16, 16)
for x, y, n in ((3, 2, 5), (8, 5, 7), (12, 1, 4), (13, 9, 3)):
    p.line([(x, y), (x, y + n)], "u").rect(x, y + n - 1, x + 1, y + n, "i").dot(x, y + n - 1, "o")
save("builds/wall_resin", p)
p = P(12, 16)
p.poly([(2, 12), (2, 8), (4, 9), (6, 1), (8, 7), (10, 5), (10, 12), (7, 15), (4, 15)], "u")
p.poly([(4, 12), (4, 9), (6, 5), (8, 10), (7, 14), (5, 14)], "i").poly([(5, 12), (6, 9), (7, 12), (6, 13)], "o")
save("builds/flame", outline(p.im, 0.65))
p = P(12, 12)
p.oval(1, 3, 8, 10, (132, 128, 122, 170)).oval(4, 1, 11, 8, (158, 154, 146, 170)).oval(5, 2, 9, 5, (190, 186, 176, 180))
save("builds/smoke", p)

# survivor extras: rope round a tied-up survivor (drawn over the lying figure, 12 x 17 turned on its side)
p = P(16, 12)
for x in (4, 7, 11):
    p.line([(x, 2), (x, 9)], "w").line([(x + 1, 2), (x + 1, 9)], "q")
p.line([(12, 9), (15, 11)], "w")
save("builds/tied_ropes", outline(p.im, 0.6))

# ---------------------------------------------------------------- signs, alarms, bridges
def sign(text):
    p = P(20, 22)
    p.rect(9, 11, 11, 20, "2").line([(9, 11), (9, 20)], "3").line([(11, 11), (11, 20)], "1")
    q = P(20, 22)
    q.poly([(2, 3), (17, 2), (18, 12), (1, 13)], "w").line([(2, 3), (17, 2)], "e").line([(2, 12), (17, 11)], "q")
    q.dot(3, 5, "2").dot(16, 4, "2")
    if text:
        for y, x0, x1 in ((5, 5, 14), (7, 4, 11), (9, 6, 15)):
            for x in range(x0, x1):
                if (x * 7 + y) % 4:
                    q.dot(x, y + (x % 3 == 0), "z")
    return P(20, 22).add(outline(p.im)).add(outline(q.im)).im


save("builds/sign", sign(False))
save("builds/sign_written", sign(True))


def rattle(cans):
    p = P(24, 14)
    p.line([(0, 3), (6, 5), (12, 6), (18, 5), (23, 3)], "w")
    for x, y in ((5, 6), (11, 8), (17, 6)):
        q = P(24, 14)
        p.line([(x + 1, y - 2), (x + 1, y)], "q")
        if cans:
            q.rect(x, y, x + 3, y + 4, "s").line([(x, y), (x + 3, y)], "d").line([(x, y + 2), (x + 3, y + 2)], "k")
        else:
            q.oval(x - 1, y - 1, x + 3, y + 4, "2").rect(x - 1, y - 1, x + 3, y, CLEAR).line([(x - 1, y + 1), (x + 3, y + 1)], "3")
        p.add(outline(q.im))
    return p.im


save("builds/rattle_shells", rattle(False))
save("builds/rattle_cans", rattle(True))
p = P(16, 16)      # joins on all sides: floor and bridge
p.rect(0, 0, 15, 15, "w")
for y in (0, 4, 8, 12):
    p.line([(0, y), (15, y)], "e").line([(0, y + 3), (15, y + 3)], "2")
    j = (y * 3 + 5) % 16
    p.line([(j, y), (j, y + 2)], "q").dot((j + 2) % 16, y + 1, "1").dot((j - 2) % 16, y + 1, "1")
save("builds/plank_tile", p)
p = P(16, 24)
for x in (2, 10):
    q = P(16, 24)
    q.rect(x, 3, x + 3, 21, "2").line([(x, 3), (x, 21)], "3").line([(x + 3, 3), (x + 3, 21)], "1").oval(x, 1, x + 3, 4, "e")
    p.add(outline(q.im))
p.line([(3, 7), (12, 15)], "1", 2).line([(12, 7), (3, 15)], "2", 2).line([(2, 6), (13, 6)], "w").line([(2, 7), (13, 7)], "q")
p.line([(1, 21), (6, 21)], "M").line([(9, 22), (15, 22)], "V")
save("builds/bridge_support", p)


# ---------------------------------------------------------------- places
def bush(full):
    p = P(32, 24)
    rng = random.Random(11)
    clumps = [(9, 14, 7), (22, 14, 7), (16, 9, 8), (12, 17, 6), (20, 17, 6)]
    for x, y, r in clumps:
        p.oval(x - r, y - r + 1, x + r, y + r - 1, "r")
    for x, y, r in clumps:
        for i in range(int(r * 2.2)):   # leaf shaped strokes, lit from the upper left
            a, d = rng.random() * 6.28, rng.random() ** .5 * (r - 2)
            lx, ly = int(x + math.cos(a) * d), int(y + math.sin(a) * d * .8)
            c = "y" if (lx - x) + (ly - y) < -3 else "t"
            p.line([(lx - 1, ly), (lx + 1, ly - 1)], c).dot(lx, ly, c)
    if full:
        for x, y in ((8, 12), (14, 7), (21, 11), (11, 18), (24, 16), (17, 15), (20, 6)):
            p.rect(x, y, x + 1, y + 1, "k").dot(x, y, "l").dot(x + 2, y + 1, "j").dot(x + 1, y + 2, "j")
    return outline(p.im)


save("spots/berry_bush", bush(True))
save("spots/berry_bush_empty", bush(False))


def rim(p, cx, cy, rx, ry, n, back, seed):
    rng = random.Random(seed)
    for i in range(n):
        a = 6.283 * i / n
        if (math.sin(a) < 0.05) != back:
            continue
        x, y = cx + math.cos(a) * rx, cy + math.sin(a) * ry
        s = rng.choice((2, 3, 3))
        q = P(*p.im.size)
        q.oval(x - s, y - s + 1, x + s, y + s - 1, "s").line([(x - 1, y - s + 1), (x + 1, y - s + 1)], "d").line([(x - 1, y + s - 1), (x + 1, y + s - 1)], "a")
        if rng.random() < .3:
            q.dot(int(x) - 1, int(y) - s + 2, "y").dot(int(x), int(y) - s + 2, "t")
        p.add(outline(q.im))


def pool(w, ht, full, n, seed, t=0):
    p = P(w, ht)
    cx, cy, rx, ry = (w - 1) / 2, (ht - 1) / 2, w / 2 - 4, ht / 2 - 4
    p.oval(cx - rx, cy - ry, cx + rx, cy + ry, "Z" if full else "1")
    if full:
        p.oval(cx - rx + 2, cy - ry + 3, cx + rx - 1, cy + ry, "X").oval(cx - rx + 5, cy - ry + 6, cx + rx - 3, cy + ry - 1, "C")
        p.line([(cx - 7 + t, cy), (cx - 3 + t, cy)], "M").line([(cx + 2 - t, cy + 3), (cx + 6 - t, cy + 3)], "V")
    else:
        p.oval(cx - rx + 2, cy - ry + 3, cx + rx - 2, cy + ry - 1, "2")
        p.line([(cx - 8, cy), (cx - 3, cy + 2), (cx + 2, cy - 1), (cx + 8, cy + 1)], "1").line([(cx - 3, cy + 2), (cx - 2, cy + 6)], "1")
        p.line([(cx + 2, cy - 1), (cx + 3, cy - 5)], "1")
    rim(p, cx, cy, rx + 1, ry + 1, n, True, seed)
    rim(p, cx, cy, rx + 1, ry + 1, n, False, seed + 1)
    return p.im


save("spots/water_pool", pool(32, 20, True, 13, 5))
save("spots/water_pool_empty", pool(32, 20, False, 13, 5))
save("spots/spring", pool(56, 36, True, 20, 9))
save("spots/spring_empty", pool(56, 36, False, 20, 9))


def fish_spot(frame, fish):
    p = P(48, 24)
    p.oval(3, 3, 44, 21, (56, 101, 114, 150))
    if fish:
        for i in range(2):   # two rings growing from the middle, and bubbles
            k = ((frame + i * 2) % 4) / 4.0
            rx, ry = 6 + k * 17, 3 + k * 8
            col = (196, 230, 214, int(235 * (1 - k * .8)))
            p.d.arc((24 - rx, 12 - ry, 23 + rx, 12 + ry), 195, 345, fill=col)
            p.d.arc((24 - rx, 12 - ry, 23 + rx, 12 + ry), 15, 165, fill=col)
        for j, (x, y) in enumerate(((18, 10), (29, 14), (24, 7), (21, 15), (30, 9))):
            if (frame + j) % 4 < 2:
                p.rect(x, y - (frame + j) % 2, x + 1, y - (frame + j) % 2, "M")
        x = 19 + frame * 2    # a fish shadow circling under the surface
        p.rect(x, 12, x + 7, 14, "Z").rect(x + 2, 11, x + 5, 11, "Z").dot(x - 1, 11, "Z").dot(x - 1, 15, "Z")
    else:
        p.line([(14, 11), (22, 11)], "V").line([(27, 16), (33, 16)], "C")
    return p.im


strip = P(192, 24)
for f in range(4):
    strip.add(fish_spot(f, True), (f * 48, 0))
save("spots/fish", strip)
save("spots/fish_empty", fish_spot(0, False))

# young tree: its own crown, rounder and yellower than the giants
p = P(32, 40)
p.rect(14, 24, 17, 38, "2").line([(14, 24), (14, 38)], "3").line([(17, 26), (17, 38)], "1").line([(12, 38), (19, 38)], "1")
t = outline(p.im)
q = P(32, 40)
rng = random.Random(6)
for x, y, r in ((10, 19, 6), (22, 19, 6), (16, 11, 8), (16, 20, 8), (11, 13, 5), (21, 12, 5)):
    q.oval(x - r, y - r, x + r, y + r, "r")
for i in range(190):
    lx, ly = rng.randint(5, 26), rng.randint(4, 26)
    if q.im.getpixel((lx, ly))[3]:
        c = "h" if (lx + ly < 24 and i % 5 == 0) else ("y" if lx + ly < 31 else ("t" if lx + ly < 41 else "r"))
        q.line([(lx - 1, ly + 1), (lx, ly), (lx + 1, ly + 1)], c)
save("spots/small_tree", P(32, 40).add(t).add(outline(q.im, 0.6)).im)
p = P(16, 14)
p.rect(4, 6, 11, 11, "2").line([(4, 6), (4, 11)], "3").line([(11, 6), (11, 11)], "1").line([(2, 12), (13, 12)], "1")
p.oval(4, 3, 11, 8, "e").oval(6, 4, 9, 6, "w").dot(8, 5, "q")
save("spots/small_tree_stump", outline(p.im))


# ---------------------------------------------------------------- landmarks
def whale():
    p = P(96, 56)
    def bone(pts, w):
        q = P(96, 56)
        q.line(pts, "v", w).line([(x, y - w // 3) for x, y in pts], "B", max(1, w // 3))
        p.add(outline(q.im, 0.55))
    spine = [(30, 34), (42, 30), (56, 29), (70, 32), (82, 38), (92, 44)]
    for i, (x, top) in enumerate(((38, 9), (46, 6), (54, 6), (62, 9), (70, 15))):   # far ribs
        bone([(x + 4, 30), (x + 8, top + 8), (x + 5, top + 3)], 2)
    bone(spine, 4)
    for x in range(36, 92, 6):
        y = 30 if x < 68 else 30 + (x - 68) // 2
        bone([(x, y - 3), (x + 1, y)], 3)
    for x, top in ((38, 14), (46, 11), (54, 11), (62, 15), (70, 21)):    # near ribs arch down to the sand
        bone([(x, 31), (x - 5, top + 10), (x - 7, 40), (x - 3, 50)], 3)
    q = P(96, 56)   # skull
    q.poly([(2, 40), (14, 28), (26, 25), (34, 30), (32, 40), (20, 42), (6, 44)], "v")
    q.poly([(4, 39), (14, 29), (26, 26), (30, 29), (16, 33)], "B").oval(23, 31, 28, 35, "1")
    q.poly([(2, 46), (24, 44), (33, 41), (28, 48), (8, 50)], "N").line([(8, 41), (20, 40)], "N")
    p.add(outline(q.im, 0.55))
    s = P(96, 56)
    for x, y in ((8, 50), (30, 49), (66, 50), (84, 47), (44, 52)):
        s.oval(x, y, x + 9, y + 3, (214, 195, 150, 255)).line([(x + 2, y), (x + 6, y)], (230, 214, 170, 255))
    for x in (18, 58, 78):
        for dx in (-2, 0, 2):
            s.line([(x, 52), (x + dx, 47 + abs(dx))], "n")
    return p.add(s).im


save("landmarks/whale_skeleton", whale())


def lone_tree():
    atlas = Image.open(os.path.join(SOURCE, "art", "decor.png")).convert("RGBA")
    crown = atlas.crop((722, 255, 844, 365))
    warm = Image.merge("RGBA", [c.point(lambda v, k=k: min(255, int(v * k))) for c, k in zip(crown.split(), (1.22, 1.14, 0.92, 1))])
    trunk = atlas.crop((222, 377, 262, 439))
    trunk = trunk.resize((80, 124), Image.NEAREST)
    p = new(232, 230)
    p.alpha_composite(trunk, (76, 104))
    for at in ((4, 58), (106, 60), (20, 12), (90, 8), (55, 0), (55, 46)):
        p.alpha_composite(warm, at)
    return p


save("landmarks/lone_tree", lone_tree())


def old_camp():
    p = P(96, 64)
    g = P(96, 64)
    g.oval(6, 34, 90, 62, (132, 116, 80, 140))
    p.add(g)
    t = P(96, 64)   # a torn lean-to
    t.rect(9, 14, 11, 44, "2").rect(46, 10, 48, 40, "2")
    t.poly([(9, 14), (47, 10), (58, 34), (50, 32), (46, 38), (40, 33), (20, 40), (4, 38)], "N")
    t.poly([(9, 14), (47, 10), (50, 18), (10, 23)], "v").poly([(30, 22), (37, 20), (40, 27), (33, 30)], "1")
    t.line([(10, 24), (50, 19)], "q").line([(22, 13), (14, 39)], "q")
    p.add(outline(t.im))
    c = P(96, 64)   # crate and a log seat
    c.poly([(60, 24), (76, 24), (79, 29), (57, 29)], "3").rect(57, 29, 79, 41, "2").line([(57, 35), (79, 35)], "1").line([(64, 29), (64, 41)], "1")
    c.line([(16, 54), (38, 50)], "2", 6).line([(16, 52), (37, 48)], "3", 1).oval(36, 46, 41, 53, "e")
    p.add(outline(c.im))
    for f in (camp["stone_1"], camp["stone_2"]):
        p.add(f.im, (48, 36))
    a = P(96, 64)
    a.oval(54, 51, 66, 56, "a").line([(56, 53), (64, 55)], "1", 2)
    p.add(a)
    for x, y in ((70, 50), (76, 46)):
        p.add(OUT["items/can"], (x, y))
    w = P(96, 64)
    for x, y in ((5, 48), (44, 26), (84, 40), (30, 58), (68, 60), (8, 56)):
        for dx, c2 in ((-3, "f"), (-1, "g"), (1, "t"), (3, "f")):
            w.line([(x, y), (x + dx, y - 6 + abs(dx))], c2)
    return p.add(w).im


save("landmarks/old_camp", old_camp())

# ---------------------------------------------------------------- blueprints: every part, and a thin pale outline
BUILD_SIZES = {}
for kind, parts in PARTS.items():
    union = None
    for name, part in parts.items():
        im = part.im if isinstance(part, P) else part
        save("builds/%s_part_%s" % (kind, name), im)
        union = im.copy() if union is None else Image.alpha_composite(union, im)
    src, line = union.load(), new(*union.size)
    for y in range(union.height):
        for x in range(union.width):
            if src[x, y][3] and any(not (0 <= x + dx < union.width and 0 <= y + dy < union.height) or not src[x + dx, y + dy][3]
                                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                line.putpixel((x, y), BLUEPRINT)
    save("builds/%s_outline" % kind, line)

# ---------------------------------------------------------------- ground grain and water (both repeat without a seam)
rng = random.Random(8)
g = Image.new("L", (256, 256), 236)


def wrap(x, y, v):
    g.putpixel((x % 256, y % 256), v)


for i in range(520):   # soft low tufts, pebbles and light flecks: calm from afar
    x, y = rng.randrange(256), rng.randrange(256)
    kind = rng.random()
    if kind < .55:
        for dx, dy in ((0, 0), (2, -1), (4, 0), (1, 1), (3, 1)):
            wrap(x + dx, y + dy, 214 if dy < 1 else 224)
    elif kind < .75:
        for dx, dy, v in ((0, 0, 255), (1, 0, 250), (0, 1, 212), (1, 1, 212)):
            wrap(x + dx, y + dy, v)
    else:
        for dx in range(rng.randint(3, 8)):
            wrap(x + dx, y, 248)
save("grain", g.convert("RGB"))
w = Image.new("RGB", (128, 128), C["Z"][:3])
rng = random.Random(21)


def wave(x, y, n, col):
    for dx in range(n):
        lift = 1 if 1 < dx < n - 2 else 0
        w.putpixel(((x + dx) % 128, (y - lift) % 128), C[col][:3])


for i in range(110):
    wave(rng.randrange(128), rng.randrange(128), rng.randint(8, 22), "X")
for i in range(36):
    x, y, n = rng.randrange(128), rng.randrange(128), rng.randint(5, 11)
    wave(x, y + 1, n + 3, "X")
    wave(x, y, n, "C")
for i in range(9):
    wave(rng.randrange(128), rng.randrange(128), rng.randint(3, 5), "V")
for i in range(7):
    w.putpixel((rng.randrange(128), rng.randrange(128)), C["M"][:3])
save("water", w)

for name, im in OUT.items():
    path = os.path.join(ROOT, "art", name + ".png")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.save(path)
print(len(OUT), "pictures written")
