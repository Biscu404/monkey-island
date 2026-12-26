"""The lizard, drawn again on the same animations.  Run from this folder: python -I draw.py
Writes <colour>/lizard.png + .json, <colour>/lizard_notail.png + .json, build/<colour>__<sheet>__<layer>.png"""
import json, os
from PIL import Image

W, H, G = 28, 16, 14            # frame, and the row the feet stand on
# d far legs, m marking, L body, l light, e belly, T throat ; 1 2 3 tail light / body / marking
SETS = {
    "grey-blue":  dict(d="727c88", m="5f6a78", L="a6b0b8", l="d0d7da", e="edeee6", T="edeee6", t1="7cc8f2", t2="3a8fdc", t3="2767b4", pat="spots"),
    "sand":       dict(d="a88a5e", m="7a5a3c", L="e2cd98", l="f6eac0", e="fff9e2", T="fff9e2", t1="f6eac0", t2="e2cd98", t3="7a5a3c", pat="bands"),
    "sea-blue":   dict(d="155a70", m="d8f4dc", L="1f86a0", l="45b2c2", e="8fc6cc", T="bfe6e2", t1="45b2c2", t2="1f86a0", t3="176c86", pat="stripe"),
    "slate-lime": dict(d="2a3040", m="2c3344", L="444e64", l="6b7890", e="a3adb4", T="cfe653", t1="6b7890", t2="444e64", t3="2c3344", pat="spots"),
}
FIX = dict(K="1a1c22", B="fdfbf0", p="ee8490", q="b9505f", v="dbd3bc", w="5b4a4a")
C = {}


def rgb(k):
    if k == "x":  # soft shadow where the animal lies on itself
        return tuple(int(v * .58) for v in rgb("L")[:3]) + (255,)
    h = C[k] if k in C else FIX[k]
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


class Fr:
    """one frame: pixels as letters, per layer; the outline comes last, once"""
    def __init__(s):
        s.px, s.fx, s.open = {}, {}, True

    def dot(s, x, y, ch, lay="animal"):
        if ch != ".":
            s.px[(x, y)] = (ch, lay)

    def art(s, rows, x, y, lay="animal", flip=False):
        for r, row in enumerate(rows):
            for c, ch in enumerate(row[::-1] if flip else row):
                s.dot(x + c, y + r, ch, lay)

    def eff(s, rows, x, y):
        for r, row in enumerate(rows):
            for c, ch in enumerate(row):
                if ch != ".":
                    s.fx[(x + c, y + r)] = ch

    def line(s, pts):
        out = [pts[0]]
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = max(abs(x1 - x0), abs(y1 - y0))
            for i in range(1, n + 1):
                out.append((x0 + round((x1 - x0) * i / n), y0 + round((y1 - y0) * i / n)))
        return out

    def leg(s, pts, near=True, thigh=False):
        ch = "L" if near else "d"
        p = s.line(pts)
        for i, (x, y) in enumerate(p):
            s.dot(x, y, ch)
        if thigh:
            s.dot(p[1][0] + 1, p[1][1], ch)

    def tail(s, pts, fat=4):
        """from the hip to the tip: 2 thick for the first `fat` pixels, then 1"""
        p = s.line(pts)
        for i, (x, y) in enumerate(p):
            band = i % 4 == 2
            if i < fat:
                s.dot(x, y + 1, "3" if band else "2", "tail")
            s.dot(x, y, "3" if band else "1", "tail")

    def body(s, hx, hy, sx, sy, low=0):
        """back line from hip to shoulder; a long drop: thin hips, fuller ribs. The marking sits on the same place always."""
        n = sx - hx
        for i in range(n + 1):
            y = round(hy + (sy - hy) * i / n + (0.01 if sy > hy else -0.01))
            th = 3 if i < 2 or i > n - 1 else 4
            th -= low
            k = i * 9 // (n + 1)
            for r in range(th):
                ch = "e" if r == th - 1 else ("l" if r == 0 else "L")
                pat = C["pat"]
                if pat == "stripe":
                    ch = "Lm"[r] if r < 2 else ("e" if r == 3 else "L")
                elif pat == "bands" and k in (1, 4, 7) and ch != "e":
                    ch = "m"
                elif pat == "spots" and ((r == 0 and k in (1, 4, 7)) or (r == 1 and k in (2, 5)) ) and ch != "e":
                    ch = "m"
                s.dot(hx + i, y + r, ch)

    def head(s, kind, x, y, flip=False):
        s.art(HEAD[kind], x, y, flip=flip)

    def clip(s, x0):
        s.px = {k: v for k, v in s.px.items() if k[0] >= x0}

    def shift(s, dx, dy):
        s.px = {(x + dx, y + dy): v for (x, y), v in s.px.items()}
        s.fx = {(x + dx, y + dy): v for (x, y), v in s.fx.items()}

    def render(s):
        lay = {n: Image.new("RGBA", (W, H)) for n in ("tail", "animal", "effects")}
        tr = {"1": "t1", "2": "t2", "3": "t3"}
        col = {}
        for p, (ch, ly) in s.px.items():
            col[p] = (rgb(tr.get(ch, ch)), ly)
        s.cut = [p for p in col if not (1 <= p[0] < W - 1 and 1 <= p[1] < H - 1)]
        edge = {}
        for (x, y) in col:
            for dx, dy in ((0, 1), (1, 0), (-1, 0), (0, -1)):
                q = (x + dx, y + dy)
                gap = q[1] >= 13 and all((q[0] + i, q[1]) in col for i in (-1, 1)) and s.open
                if q not in col and q not in edge and not gap:   # ground stays visible between the legs
                    for ex, ey in ((0, -1), (-1, 0), (1, 0), (0, 1)):
                        n = (q[0] + ex, q[1] + ey)
                        if n in col:
                            c, ly = col[n]
                            if c == rgb("K"): c = rgb("L")
                            edge[q] = (tuple(int(v * f) for v, f in zip(c, (.62, .63, .68))) + (255,), ly)
                            break
        for src in (edge, col):
            for (x, y), (c, ly) in src.items():
                if 0 <= x < W and 0 <= y < H:
                    lay[ly].putpixel((x, y), c)
        for (x, y), ch in s.fx.items():
            if 0 <= x < W and 0 <= y < H:
                lay["effects"].putpixel((x, y), rgb(ch))
        flat = Image.new("RGBA", (W, H))
        for n in lay:
            flat.alpha_composite(lay[n])
        return lay, flat


HEAD = {   # long flat wedge, the eye on top; chin is the throat colour
    "open": ["..lll....", ".llBKl...", "LLLKKLll.", "LLLLLLLLl", ".TTTTTTT."],
    "shut": [".........", ".lllll...", "LLdddLll.", "LLLLLLLLl", ".TTTTTTT."],
    "half": ["..lll....", ".lllll...", "LLLKKLll.", "LLLLLLLLl", ".TTTTTTT."],
    "gape": ["..lll..ll", ".llBKlLL.", "LLLKKLq..", "LLLLqpp..", ".TTTTTTT."],
    "yawn": ["....l.ll.", "..lllLLl.", ".lddLLqq.", "LLLLqqp..", "LLLqppp..", ".TTTTTTT."],
}


def stand(f, near_f, near_h, far_f, far_h, hip=(9, 9), sh=(17, 8), head="open", hd=(17, 5), tail=None, notail=False, low=0):
    """far legs, tail, body, head, near legs. Legs: list of points from inside the body to the toe, or None."""
    for l in (far_f, far_h):
        if l: f.leg(l, near=False)
    if notail:
        f.art(["2", "e"], hip[0] - 1, hip[1], "tail")
    elif tail:
        f.tail(tail)
    f.body(*hip, *sh, low=low)
    if head: f.head(head, *hd)
    if near_h: f.leg(near_h, thigh=True)
    if near_f: f.leg(near_f)
    return f


# standing legs (toes on row G)
NF, NH = [(16, 11), (15, 12), (16, 14), (17, 14)], [(10, 11), (11, 13), (10, 14), (11, 14)]
FF, FH = [(17, 10), (18, 12), (19, 14), (20, 14)], [(12, 11), (13, 13), (13, 14), (14, 14)]
REST = [(9, 10), (7, 11), (5, 13), (3, 13), (1, 12)]     # lies out behind in a soft S, tip a little up
FLY = ["vv.", ".ww"]


def tags(nt):
    S = lambda *a, **k: stand(Fr(), *a, notail=nt, **k)
    calm = lambda head="open", hd=(17, 5), tail=REST, **k: S(NF, NH, FF, FH, head=head, hd=hd, tail=tail, **k)
    T = []

    # idle: breath and blink
    T.append(("idle", True, [(1300, calm()), (500, calm("shut", (17, 6), sh=(17, 9), tail=[(9, 10), (7, 11), (5, 13), (3, 13), (1, 13)]))]))

    # walk: diagonal legs together, tail swings the other way
    T.append(("walk", True, [
        (130, S([(16, 11), (18, 12), (20, 14), (21, 14)], [(10, 11), (9, 13), (7, 14), (8, 14)], [(17, 11), (16, 13), (14, 14), (15, 14)], [(12, 11), (14, 13), (14, 14), (15, 14)],
                hd=(17, 5), tail=[(9, 10), (7, 11), (5, 12), (3, 13), (1, 13)])),
        (130, S([(16, 11), (16, 13), (17, 14), (18, 14)], [(10, 11), (11, 13), (9, 13)], [(17, 10), (18, 12), (19, 13)], [(12, 11), (13, 13), (12, 14), (13, 14)],
                hip=(9, 8), sh=(17, 8), hd=(17, 6), tail=[(9, 9), (7, 10), (5, 11), (3, 10), (1, 9)])),
        (130, S([(16, 11), (15, 13), (14, 14), (15, 14)], [(10, 11), (12, 13), (12, 14), (13, 14)], [(17, 10), (19, 12), (20, 14), (21, 14)], [(11, 11), (10, 13), (8, 14), (9, 14)],
                hd=(17, 5), tail=[(9, 10), (7, 11), (5, 12), (3, 12), (1, 11)])),
        (130, S([(16, 11), (15, 13), (17, 13)], [(10, 11), (11, 13), (10, 14), (11, 14)], [(17, 10), (18, 12), (18, 14), (19, 14)], [(12, 11), (13, 13), (11, 13)],
                hip=(9, 8), sh=(17, 8), hd=(17, 6), tail=[(9, 9), (7, 10), (5, 12), (3, 13), (1, 13)]))]))

    # run: chest up, legs far out, then gathered under the body
    R = dict(hip=(8, 9), sh=(16, 6), hd=(16, 3))
    R2 = dict(hip=(8, 10), sh=(16, 7), hd=(16, 4))
    T.append(("run", True, [
        (70, S([(16, 8), (18, 10), (20, 12), (21, 12)], [(9, 11), (7, 12), (6, 13), (5, 13), (5, 14), (4, 14)], [(15, 9), (18, 12), (19, 13)], [(10, 11), (9, 13), (7, 14)],
               tail=[(8, 9), (6, 9), (4, 8), (2, 6), (1, 6)], **R)),
        (70, S([(15, 9), (17, 11), (17, 14), (18, 14)], [(9, 11), (11, 13), (10, 14)], [(14, 10), (14, 12), (12, 13)], [(10, 12), (13, 13), (14, 14)],
               tail=[(8, 10), (6, 10), (4, 9), (2, 9), (1, 8)], **R2)),
        (70, S([(15, 8), (14, 11), (12, 12)], [(9, 10), (12, 12), (14, 14), (15, 14)], [(16, 8), (17, 11), (15, 12)], [(10, 10), (12, 11), (11, 13)],
               tail=[(8, 9), (6, 10), (4, 9), (2, 7), (1, 7)], **R)),
        (70, S([(15, 9), (15, 11), (18, 12)], [(9, 11), (9, 13), (7, 14), (8, 14)], [(16, 9), (18, 11), (20, 13), (21, 13)], [(10, 12), (12, 13), (12, 14)],
               tail=[(8, 10), (6, 11), (4, 11), (2, 9), (1, 9)], **R2))]))

    # eat: stares, snaps, gulps, licks
    a = calm(); a.eff(FLY, 25, 3)
    b = S([(17, 9), (16, 11), (18, 14), (19, 14)], NH, [(18, 9), (19, 11), (20, 14), (21, 14)], FH, sh=(17, 6), hd=(17, 2), head="gape", tail=REST)
    b.eff(["ppp", "..w"], 23, 4)
    c = calm("half", (17, 6), sh=(17, 9)); c.eff(["vv"], 25, 10)
    d = calm("shut"); d.eff([".p", "pp"], 24, 8)
    T.append(("eat", False, [(600, a), (90, b), (300, c), (400, d)]))

    # hide: goes flat and slips backwards under the stone (the game draws the stone)
    flat = lambda legs=True: S([(16, 12), (17, 14), (18, 14)] if legs else None, [(10, 12), (9, 14), (8, 14)] if legs else None, None, None,
                               hip=(9, 11), sh=(17, 11), hd=(17, 9), low=0 if legs else 1, tail=[(9, 12), (7, 12), (4, 13), (1, 13)])
    h1 = flat(False)
    h2 = flat(False); h2.shift(0, 1); h2.clip(15)
    h3 = flat(False); h3.shift(0, 1); h3.clip(19)
    T.append(("hide", False, [(110, flat()), (110, h1), (110, h2), (600, h3)]))

    # sleep: belly and chin on the ground, eyes shut, legs lying back; the back rises with the breath
    def sl(up):
        f = Fr()
        if not nt: f.tail([(9, 11), (7, 12), (5, 13), (3, 13), (1, 12)])
        else: f.art(["2", "2"], 8, 11, "tail")
        f.body(9, 10, 17, 10)
        if up:
            f.body(10, 9, 17, 9)
            for x in range(10, 18): f.dot(x, 12, "L")
        f.head("shut", 17, 9)
        for p in ([(11, 12), (10, 13), (10, 14), (12, 14)], [(17, 13), (16, 14), (18, 14)]):
            for x, y in f.line(p): f.dot(x, y, "d")
        return f
    T.append(("sleep", True, [(1000, sl(0)), (1000, sl(1))]))

    # held: upright behind the front legs, paws paddle, tail swings
    def held(a, b, tl):
        f = Fr()
        if nt: f.art(["22", "ee"], 13, 11, "tail")
        else: f.tail(tl, fat=0)
        if not nt: f.dot(14, 11, "1", "tail"); f.dot(14, 12, "2", "tail")
        up, dn = [(0, 0), (2, 0), (3, -1)], [(0, 0), (1, 1), (2, 2)]
        for side in (1, -1):
            base = 15 if side > 0 else 12
            arm, foot = (a, b) if side > 0 else (b, a)
            f.leg([(base + side * x, 6 + y) for x, y in (up if arm else dn)], near=True)
            f.leg([(base + side * x, 10 + y) for x, y in (up if foot else dn)], near=True)
        f.art(["LTTL", "LeeL", "LeeL", "leeL", "leeL", "LeeL", ".LL."], 12, 5)
        f.head("open", 11, 1)
        return f
    t1, t2, t3 = [(13, 11), (13, 12), (11, 13), (9, 14)], [(13, 11), (13, 13), (14, 14)], [(13, 11), (14, 12), (16, 13), (18, 14)]
    T.append(("held", True, [(110, held(1, 0, t1)), (110, held(0, 1, t2)), (110, held(1, 0, t3)), (110, held(0, 1, t2))]))

    # shed: a jump, the tail stays behind
    s0 = S(NF, NH, FF, FH, hip=(9, 11), sh=(17, 10), hd=(17, 7), tail=[(9, 12), (7, 13), (4, 13), (1, 13)])
    s1 = stand(Fr(), [(17, 6), (19, 8), (21, 9)], [(11, 9), (10, 10), (8, 10)], [(16, 7), (18, 9), (19, 10)], [(12, 9), (13, 10), (12, 11)],
               hip=(10, 7), sh=(17, 4), hd=(17, 1), notail=True)
    s2 = stand(Fr(), *[[(x + 1, y) for x, y in l] for l in (NF, NH, FF, FH)], hip=(10, 10), sh=(18, 9), hd=(18, 6), notail=True)
    if not nt:
        s1.tail([(7, 14), (4, 14), (3, 13), (1, 13)], fat=0); s1.eff(["B..", "...", ".B."], 7, 9)
        s2.tail([(7, 13), (5, 14), (3, 13), (1, 13)], fat=2)
    T.append(("shed", False, [(120, s0), (140, s1), (400, s2)]))

    # dead: on its back, belly up, limp
    f = Fr()
    f.body(9, 3, 17, 3)
    f.head("shut", 17, 2)
    f.px = {(x, 16 - y): v for (x, y), v in f.px.items()}
    for x in (10, 16): f.leg([(x, 10), (x, 9), (x + 1, 8)], near=True)
    for x in (12, 18): f.leg([(x, 10), (x + 1, 9)], near=False)
    if nt: f.art(["2", "e"], 8, 12, "tail")
    else: f.tail([(8, 12), (6, 13), (4, 14), (1, 14)], fat=2)
    T.append(("dead", False, [(600, f)]))

    # push-ups: hind feet and tail tip stay down, the back is one slope
    hi = lambda head="open", up=0: S([(17, 8 - up), (17, 11), (17, 14), (18, 14)], NH, [(18, 6 - up), (19, 8), (19, 11), (19, 14), (20, 14)], FH,
                                     hip=(9, 9), sh=(17, 5 - up), hd=(17, 2 - up), head=head, tail=REST)
    lo = lambda: S([(16, 12), (15, 12), (15, 14), (16, 14)], NH, [(19, 12), (20, 14), (21, 14)], FH, hip=(9, 10), sh=(17, 10), hd=(17, 8), head="shut", tail=REST)
    T.append(("pushups", False, [(140, hi()), (140, lo()), (140, hi()), (140, lo()), (140, hi()), (800, hi("half", 1))]))

    # tail_curl, or without a tail: looks round for it, puzzled
    if not nt:
        sp = calm(tail=[(9, 10), (7, 10), (5, 9), (3, 7), (1, 4)]); sp.eff(["B..", "..B"], 2, 2)
        T.append(("tail_curl", False, [
            (150, calm()),
            (150, calm(tail=[(9, 10), (7, 12), (5, 12), (3, 10), (2, 8)])),
            (150, calm(tail=[(9, 10), (7, 12), (4, 12), (2, 10), (2, 8), (4, 7), (5, 8)])),
            (500, calm("half", tail=[(9, 10), (7, 12), (4, 12), (2, 10), (1, 8), (2, 6), (4, 5), (6, 6), (6, 8), (5, 9), (4, 8)])),
            (80, sp), (300, calm())]))
    else:
        q = ["BB.", "..B", ".B.", "...", ".B."]
        def look(ex=None, head="open"):
            f = S(NF, NH, FF, FH, head=None)
            f.art(["LL.", "LLL", "LLL", "LLL"], 17, 5); f.head(head, 10, 3, flip=True); f.art(["xxxxxx"], 11, 8)
            if ex: f.eff(q, *ex)
            return f
        T.append(("tail_curl", False, [(300, calm()), (300, look()), (700, look((5, 3))), (200, look(head="shut")), (600, look((5, 2))), (300, calm())]))

    # yawn: huge, tongue stays out a moment, embarrassed
    y3 = calm("open"); y3.eff(["pp", ".p"], 23, 9)
    y4 = calm("half", (17, 6), sh=(17, 9)); y4.eff(["pp"], 20, 9)
    big = S([(17, 10), (16, 11), (17, 14), (18, 14)], NH, [(19, 10), (19, 12), (19, 14), (20, 14)], FH, sh=(17, 6), hd=(17, 2), head="yawn", tail=REST)
    T.append(("yawn", False, [(300, calm("half")), (200, calm("gape", (17, 4))), (600, big), (500, y3), (600, y4)]))
    return T


def parts(img):
    a = {(x, y) for x in range(W) for y in range(H) if img.getpixel((x, y))[3]}
    n = 0
    while a:
        n += 1; st = [a.pop()]
        while st:
            x, y = st.pop()
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q in a: a.remove(q); st.append(q)
    return n


if __name__ == "__main__":
    os.makedirs("build", exist_ok=True)
    old = {n: json.load(open(f"before/{n}.json")) for n in ("lizard", "lizard_notail")}
    for name, c in SETS.items():
        C.clear(); C.update(c); os.makedirs(name, exist_ok=True)
        for nt, sheet in ((False, "lizard"), (True, "lizard_notail")):
            tg = tags(nt)
            full = Image.new("RGBA", (6 * W, len(tg) * H)); lay = {n: full.copy() for n in ("animal", "tail", "effects")}
            meta = {"frame": [W, H], "foot": [W // 2, H - 1], "tags": {}}
            for r, (tag, loop, frames) in enumerate(tg):
                meta["tags"][tag] = {"row": r, "loop": loop, "ms": [m for m, _ in frames]}
                for k, (_, f) in enumerate(frames):
                    ly, flat = f.render()
                    body = Image.new("RGBA", (W, H)); body.alpha_composite(ly["tail"]); body.alpha_composite(ly["animal"])
                    want = 2 if tag == "shed" and k and not nt else 1
                    if name == "sand" and (parts(body) != want or f.cut): print("CHECK", sheet, tag, k, "parts", parts(body), "edge", f.cut)
                    full.paste(flat, (k * W, r * H))
                    for n in ly: lay[n].paste(ly[n], (k * W, r * H))
            assert meta["tags"] == old[sheet]["tags"], "timing changed"
            full.save(f"{name}/{sheet}.png"); json.dump(meta, open(f"{name}/{sheet}.json", "w"), separators=(",", ":"))
            for n in lay: lay[n].save(f"build/{name}__{sheet}__{n}.png")
