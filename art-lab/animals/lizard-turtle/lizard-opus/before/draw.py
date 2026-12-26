"""Lizard and turtle drafts. Run from this folder:  python -I draw.py
Writes looks/*.png, the sheets + .json, items, hatchlings, nests, and build/ layer sheets for to_aseprite.lua."""
import json, os
from PIL import Image

PAL = dict(
    # lizard: warm brown
    d="5d3f29", L="96673f", l="bd8c52", e="e6cc90",
    # turtle: olive shell, green skin
    g="39502f", G="56713a", H="7d9a4c", t="c8a768", s="6f9c62", S="96bf7c", Y="f0d878",
    # flat mossy shell / box shell
    r="5a4636", R="7a6248", q="98805c", m="4f7a2c", M="7da83c", f="f4eeda",
    o="7a3f22", O="a85f2c", y="e8b450",
    # gecko / skink
    n="4a3a32", N="6e5646", b="3f8fd0", c="7cc4ee", z="c9a878", Z="e0c496",
    x="33200f", K="1c1a19", B="f4eeda", p="ee8490", q2="b9505f", v="dbd3bc", u="d8f2ea", w="4c8886", W="7ab8b0",
    F="4a7ad8", V="86b4f4", P="b9505f", a="62655f", A="8c8e85",
)


BAND = False
SLIM = False
TAILPAL = None  # other colours for the tail only: {letter: hex}


def rgb(k):
    h = PAL[k]
    return (int(h[:2], 16), int(h[2:4], 16), int(h[4:], 16), 255)


def paint(img, part, ox, oy, swap=None):
    for r, row in enumerate(part):
        for c, ch in enumerate(row):
            if ch == ".":
                continue
            if swap:
                ch = swap.get(ch, ch)
            x, y = ox + c, oy + r
            if 0 <= x < img.width and 0 <= y < img.height:
                img.putpixel((x, y), rgb(ch))


def outline(img):
    src = img.copy()
    for y in range(img.height):
        for x in range(img.width):
            if src.getpixel((x, y))[3]:
                continue
            for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
                a, b = x + dx, y + dy
                if 0 <= a < img.width and 0 <= b < img.height and src.getpixel((a, b))[3]:
                    p = src.getpixel((a, b))
                    img.putpixel((x, y), (int(p[0] * .45), int(p[1] * .45), int(p[2] * .49), 255))
                    break
    return img


def at(part, x, y, layer="animal", swap=None):
    return (part, x, y, layer, swap)


def fx(part, x, y):
    return (part, x, y, "effects", None)


def render(w, h, parts):
    """-> dict layer->image (the outline goes to the layer of the pixel it hugs), and the flat frame"""
    body = Image.new("RGBA", (w, h))
    owner = {}
    for part, x, y, layer, swap in parts:
        if layer == "effects":
            continue
        tmp = Image.new("RGBA", (w, h))
        paint(tmp, part, x, y, swap)
        for yy in range(h):
            for xx in range(w):
                if tmp.getpixel((xx, yy))[3]:
                    body.putpixel((xx, yy), tmp.getpixel((xx, yy)))
                    owner[(xx, yy)] = layer
    if BAND:  # rings on the tail: reads as scales, not fur
        for (xx, yy), lay in owner.items():
            if lay == "tail" and (xx + yy // 2) % 3 == 0 and body.getpixel((xx, yy)) in (rgb("L"), rgb("l")):
                body.putpixel((xx, yy), rgb("d"))
    if TAILPAL:
        swap = {rgb(k): tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) + (255,) for k, v in TAILPAL.items()}
        for (xx, yy), lay in owner.items():
            if lay == "tail":
                body.putpixel((xx, yy), swap.get(body.getpixel((xx, yy)), body.getpixel((xx, yy))))
    outline(body)
    layers = {n: Image.new("RGBA", (w, h)) for n in ("animal", "tail", "effects")}
    for yy in range(h):
        for xx in range(w):
            if not body.getpixel((xx, yy))[3]:
                continue
            lay = owner.get((xx, yy))
            if lay is None:
                for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
                    if (xx + dx, yy + dy) in owner:
                        lay = owner[(xx + dx, yy + dy)]
                        break
            layers[lay].putpixel((xx, yy), body.getpixel((xx, yy)))
    for part, x, y, layer, swap in parts:
        if layer == "effects":
            paint(layers["effects"], part, x, y, swap)
    flat = Image.new("RGBA", (w, h))
    for n in ("tail", "animal", "effects"):
        flat.alpha_composite(layers[n])
    # tail drawn over animal or under it follows the paint order already (pixels never overlap)
    return layers, flat


def sheet(name, w, h, tags, outdir="."):
    cols = max(len(fr) for _, _, fr in tags)
    full = Image.new("RGBA", (cols * w, len(tags) * h))
    lay = {n: full.copy() for n in ("animal", "tail", "effects")}
    meta = {"frame": [w, h], "foot": [w // 2, h - 1], "tags": {}}
    for row, (tag, loop, frames) in enumerate(tags):
        meta["tags"][tag] = {"row": row, "loop": loop, "ms": [ms for ms, _ in frames]}
        for col, (_, parts) in enumerate(frames):
            layers, flat = render(w, h, parts)
            full.paste(flat, (col * w, row * h))
            for n in layers:
                lay[n].paste(layers[n], (col * w, row * h))
    full.save(f"{outdir}/{name}.png")
    json.dump(meta, open(f"{outdir}/{name}.json", "w"), separators=(",", ":"))
    os.makedirs("build", exist_ok=True)
    for n in lay:
        lay[n].save(f"build/{name}__{n}.png")


def one(name, w, h, parts):
    render(w, h, parts)[1].save(name)


# =================================================================== LIZARD (24x14, ground row 12)
LH = {  # heads, 7x5, big eye
    "open": ["..lll..", ".lBKlL.", ".lKKLLl", "LLLLLLL", ".eeeee."],
    "shut": ["..lll..", ".llllL.", ".dddLLl", "LLLLLLL", ".eeeee."],
    "back": ["..lll..", ".KBllL.", ".KKLLLl", "LLLLLLL", ".eeeee."],     # looking back
    "half": ["..lll..", ".llllL.", ".lKKLLl", "LLLLLLL", ".eeeee."],
    "gape": ["..lll..", ".lBKlLl", ".lKKLLl", "LLLPPPP", ".eeee..", "..eeee."],
    "yawn": [".lll..L", ".lllLLl", ".dddLPP", "LLLPPpp", ".LPPpp.", "..eeee."],
}
LB = ["lLlLlLl", "LdLLdLL", ".eeeeee"]                      # body 7x3
LBc = ["..lLlLl", "lLLdLLL", "LdLeeee", ".eee..."]          # chest up
# legs: (part) drawn from row 11
LEG_stand = ["d....d..", "dd...dd."]
LEG_a = ["d......d", "d.......d"]
LEG_b = ["..d..d..", "..dd.dd."]
LEG_c = [".d....d.", "d......d"]
TAIL = {  # part, x, y  (rear of body is at x=9)
    "curl": (["..lll.", ".l...l", "LL.l.l", "LL.lll", "LL....", ".LL...", "..LLLL"], 3, 5),
    "curl1": ([".lll..", "l...l.", "L...l.", "LL....", ".LL...", "..LLLL"], 3, 6),
    "out": (["LL......", ".LLLLLLL"], 2, 10),
    "outup": (["ll......", ".LL.....", "..LLLLLL"], 2, 8),
    "outdn": (["...LLLLL", ".LLL....", "LL......"], 2, 10),
    "tight": ([".ll.", "l..l", "l.ll", "LL..", ".LL.", "..LLL"], 5, 6),
    "snail": ([".lll.", "l...l", "l.l.l", "l.lll", "LL...", ".LLLL"], 4, 6),
    "stump": (["LL", "eL"], 8, 9),
    "low": (["..LLLLL", "LLL...."], 3, 10),
}


def liz(head="open", hx=13, hy=6, tail="curl", body=LB, bx=9, by=8, legs=LEG_stand, lx=10, ly=11, extra=(), tx=0, ty=0, notail=False):
    if SLIM:
        return slim(head, hx, hy, tail, body, by, legs, ly, extra, ty, notail)
    parts = []
    if legs:
        parts.append(at([r.replace("d", "d") for r in legs], lx, ly))
    if notail:
        tail = "stump" if tail else None
    if tail:
        p, x, y = TAIL[tail]
        parts.append(at(p, x + tx, y + ty, "tail"))
    parts.append(at(body, bx, by))
    parts.append(at(LH[head], hx, hy))
    parts.extend(extra)
    return parts


# slim shape: long body, a neck, the tail trailing on the ground behind
SLIM_TAIL = {  # thin, tapering to a point, lying out behind; the right end meets the body
    "curl": (["......ll", "LLLLLLLL"], 1, 10),
    "curl1": ([".l......", "L.l.....", "L.......", ".LLLLLLL"], 1, 8),
    "tight": ([".ll.....", "l..l....", "l.......", ".LLLLLLL"], 1, 8),
    "snail": ([".lll....", "l...l...", "l.l.l...", "l.ll....", ".LLLLLLL"], 1, 7),
    "out": (["L.......", ".LLLLlll", "......LL"], 1, 9),
    "outup": (["L.......", ".L......", "..LL....", "....LLll", "......LL"], 1, 7),
    "outdn": (["......ll", "..LLLLLL", "LL......"], 1, 10),
    "low": (["......ll", "LLLLLLLL"], 1, 10),
    "stump": (["eL"], 6, 10),
}
SLIM_HEADS = {  # longer, flatter snout
    "open": ["..ll....", ".lBKll..", ".lKKLLLl", "LLLLLLLL", ".eeeeee."],
    "shut": ["..ll....", ".llllL..", ".dddLLLl", "LLLLLLLL", ".eeeeee."],
    "back": ["..ll....", ".KBllL..", ".KKLLLLl", "LLLLLLLL", ".eeeeee."],
    "half": ["..ll....", ".llllL..", ".lKKLLLl", "LLLLLLLL", ".eeeeee."],
    "gape": ["..ll....", ".lBKll..", ".lKKLLLl", "LLLPPPPP", ".eee....", "..eeeee."],
    "yawn": [".ll...Ll", ".lllLLl.", ".dddLPP.", "LLLPPpp.", ".LPPpp..", "..eeeee."],
}


def slim(head, hx, hy, tail, body, by, legs, ly, extra, ty, notail):
    bx, parts, legparts = 7, [], []
    head_x = min(hx + 2, 15)
    if notail and tail:
        tail = "stump"
    if tail:
        p, x, y = SLIM_TAIL[tail]
        parts.append(at(p, x, y, "tail"))
    if body is LBc:
        parts.append(at(["....lLL", "..lLLee", "lLLee.."], bx + 1, by + 1))
    else:
        parts.append(at(["lLlLlLl", "LdLLdLL"] if len(body) > 1 else ["lLlLlLl"], bx, by + 1))
        parts.append(at(["eeeee"], bx + 1, by + 3 if len(body) > 1 else by + 2))
    top, bottom = hy + 3, by + 1
    for y in range(min(top, bottom), max(top, bottom) + 1):
        parts.append(at(["LL"] if y < max(top, bottom) else ["ee"], head_x - 1, y))
    parts.append(at(LH[head], head_x, hy))
    if legs:  # every leg reaches the body: fill the gap above a foot that hangs below it
        solid = set()
        for p, x, y, _, _ in parts:
            solid |= {(x + c, y + r) for r, row in enumerate(p) for c, ch in enumerate(row) if ch != "."}
        for c, ch in enumerate(legs[0]):
            if ch == ".":
                continue
            x, gap = 8 + c, []
            y = ly - 1
            while y > ly - 6 and (x, y) not in solid:
                gap.append(y)
                y -= 1
            if (x, y) in solid:
                legparts += [at(["L"], x, g) for g in gap]
        legparts.append(at(legs, 8, ly, swap={"d": "L"}))
    parts = parts[:1] + legparts + parts[1:] if tail else legparts + parts
    parts.extend((p, x + (head_x - hx if x > 15 else 0), y, l, sw) if l == "effects" else (p, x, y, l, sw)
                 for p, x, y, l, sw in extra)
    return parts


FLY = ["vv.", ".KK"]
FLY2 = [".vv", "KK."]


def lizard_tags(notail=False):
    L = lambda **k: liz(notail=notail, **k)
    idle = [(1300, L(head="open")), (500, L(head="shut", by=8, hy=7, body=["lLlLlL.", "LdLLdLL", ".eeeeee"]))]
    walk = [  # the body bends like an S: head and tail swing opposite
        (130, L(legs=LEG_a, hy=6, tail="out", hx=14, by=9, body=["lLlLlLl", "LdLLdLL"], ty=0)),
        (130, L(legs=LEG_stand, hy=7, tail="outup", by=8)),
        (130, L(legs=LEG_b, hy=6, tail="out", hx=13, by=9, body=["lLlLlLl", "LdLLdLL"])),
        (130, L(legs=LEG_c, hy=7, tail="outdn", by=8))]
    run = [
        (70, L(body=LBc, by=6, hx=14, hy=3, legs=["d........d", "d.........d"], lx=8, tail="outup", ty=-1)),
        (70, L(body=LBc, by=7, hx=14, hy=4, legs=["..d....d..", "..dd...dd."], lx=9, tail="out", ty=-2)),
        (70, L(body=LBc, by=6, hx=14, hy=3, legs=["...d..d...", "..d....d.."], lx=9, tail="outup", ty=-1)),
        (70, L(body=LBc, by=7, hx=14, hy=4, legs=[".d......d.", "d........d"], lx=8, tail="out", ty=-2))]
    eat = [
        (600, L(head="open", extra=[fx(FLY, 20, 3)])),
        (90, L(head="gape", hx=15, hy=4, body=LBc, by=6, extra=[fx(["pppp"], 20, 7), fx(["KK"], 22, 6)])),
        (300, L(head="half", hy=7, extra=[fx(["vv"], 20, 10)])),
        (400, L(head="shut", extra=[fx(["p", "p"], 19, 10), fx(["p"], 20, 9)]))]
    hide = [  # slips flat under a stone edge (the stone is on the effects layer, the game has its own)
        (110, L(hy=8, by=10, body=["lLlLlLl", "LdLLdLL"], legs=["dd....dd"], ly=12, tail="low", hx=12)),
        (110, L(hy=8, by=10, body=["lLlLlLl"], legs=None, tail="low", hx=12, extra=[])),
        (110, [at(["..lll..", ".lBKlLl", "LLKKLLL", ".eeeee."], 12, 9)]),
        (600, [at([".lll.", "lBKll", "eeeee"], 13, 10)])]
    sleepA = [  # curled round its own tail
        at([".....lll....", "...llLLLLl..", "..lLdLLdLLl.", ".lLL....LLL."], 5, 7),
        at([".lll...", "llLLLl.", "LdddLLl", "eeeeee."], 11, 9),
    ]
    def sl(dy):  # curled: chin on its own tail, eyes shut
        back = ["...llll...", "..lLdLdLl.", ".lLLLLLLLl", "lLdLLLLdLL", "LLLLLLLLLL", "LLLLLLLLLL"]
        if dy:
            back = back[:1] + back
        parts = [at(back, 6, 7 - (1 if dy else 0)),
                 at(["..llll.", ".lllLLl", "lxxxLLl", "LLLLLLL", ".eeeee."], 13, 7)]
        if notail:
            parts.append(at(["eL"], 5, 11))
        else:
            parts.append(at(["ll.............", ".llxxxxxxxxxx..", "..lllllllllllll"], 3, 10, "tail"))
        return parts
    sleep = [(1000, sl(0)), (1000, sl(1))]

    def held(r, l, tl):  # upright, held behind the front legs: the paws paddle, the tail swings
        parts = [at(["LL", "eL"], 10, 10, "tail")] if notail else [at(tl, 8, 8, "tail")]
        parts.append(at(["LeL", "LeL", "LeL", "LeL", "LeL", ".L."], 10, 4))
        parts.append(at(LH["open"], 9, 0))
        flip = lambda g: [row[::-1] for row in g]
        parts += [at(r, 13, 4), at(flip(r), 7, 4), at(l if False else flip(l), 13, 8), at(l, 7, 8)]
        return parts
    t1 = ["...LL", "...L.", "..LL.", ".LL..", "lL..."]
    t2 = ["..LL.", "..LL.", "..LL.", "..lL.", "...ll"]
    t3 = ["..LL.", "...L.", "...LL", "....L", "...ll"]
    up_r, dn_r = ["..d", "LLd"], ["LL.", "..d", "..d"]
    up_l, dn_l = ["d..", "dLL"], [".LL", "d..", "d.."]
    held_r = [
        (110, held(up_r, dn_l, t1)), (110, held(dn_r, up_l, t2)),
        (110, held(up_r, dn_l, t3)), (110, held(dn_r, up_l, t2))]
    shed = [
        (120, L(hy=7, by=9, body=["lLlLlLl", "LdLLdLL"], head="open")),
        (140, liz(tail=None, hx=15, hy=2, by=5, bx=11, body=LBc, legs=["d....d", "d.....d"], ly=9, lx=12,
                  extra=[] if notail else [at(TAIL["out"][0], 2, 11, "tail"), fx(["B...", "....", ".B.."], 9, 7)])),
        (400, liz(tail="stump", tx=0, hx=14, head="open", bx=10, lx=11,
                  extra=[] if notail else [at(["LL.....", ".LLLLL."], 0, 10, "tail")]))]
    dead = [(600, ([] if notail else [at(TAIL["low"][0], 2, 11, "tail")]) + ([at(["eL"], 8, 10, "tail")] if notail else []) + [
        at(["eeeeeee", "LdLLdLL", "lLlLlLl"], 9, 9),
        at(["..eeee.", "LLLLLLL", ".dddLLl", ".llllL."], 13, 8),
        at(["d.....d", ".d...d."], 9, 7)])]
    up = lambda h: L(by=8 - h, hy=6 - h - (1 if h else 0), body=LBc if h else LB, legs=(["d....d..", "d....d..", "dd...dd."] if h > 1 else LEG_stand), ly=13 - (3 if h > 1 else 2))
    push = [(140, up(2)), (140, L(by=9, hy=8, body=["lLlLlLl", "LdLLdLL"])), (140, up(2)),
            (140, L(by=9, hy=8, body=["lLlLlLl", "LdLLdLL"])), (140, up(2)),
            (800, L(by=6, hy=2, hx=13, body=LBc, legs=["d....d..", "d....d..", "dd...dd."], ly=10, head="half"))]
    if not notail:
        curl = [(150, L(tail="out")), (150, L(tail="outup")), (150, L(tail="curl1")), (500, L(tail="snail", head="half")),
                (80, L(tail="outup", ty=-2, extra=[fx(["B.", ".B"], 1, 5)])), (300, L(tail="curl"))]
    else:  # looks round at its stump, puzzled
        q = ["BB.", "..B", ".B.", "...", ".B."]
        look = lambda ex=(): liz(notail=True, head="back", hx=11, hy=5, extra=ex)
        curl = [(300, L()), (300, look()), (700, look([fx(q, 6, 2)])), (200, L(head="shut")), (600, look([fx(q, 6, 1)])), (300, L())]
    yawn = [(300, L(head="half")), (200, L(head="gape", hy=5)), (600, L(head="yawn", hy=4, hx=14, by=7, body=LBc)),
            (500, L(head="open", extra=[fx(["pp", ".p"], 19, 10)])),
            (600, L(head="half", hy=7, extra=[fx(["pp", "pp"], 17, 7)]))]
    return [("idle", True, idle), ("walk", True, walk), ("run", True, run), ("eat", False, eat), ("hide", False, hide),
            ("sleep", True, sleep), ("held", True, held_r), ("shed", False, shed), ("dead", False, dead),
            ("pushups", False, push), ("tail_curl", False, curl), ("yawn", False, yawn)]


def lizard_looks():
    one("looks/lizard_a.png", 24, 14, liz())
    one("looks/lizard_b.png", 24, 14, [
        at(["d....d..", "dd...dd."], 9, 11),
        at(["LL.........", ".LLLLL.....", "....LLLLLL."], 0, 9),
        at(["d.d.d.d..", "LlLlLlLlL", "LLdLLdLLL", ".eeeeeee."], 8, 8),
        at(["..d.d..", "..lll..", ".lBKlLl", "LlKKLLl", ".eeeee."], 15, 6)])
    st = dict(L="b08a56", l="d8b878", e="f0e0b0", d="4a3a32")
    one("looks/lizard_c.png", 24, 14, [
        at(["d....d.", "dd...dd"], 10, 11, swap=None),
        at(["bb........", ".bbb......", "...cbbbbbb"], 2, 9, "tail"),
        at(["nNnNnNn", "ZZZZZZZ", "nNNNNNn", ".eeeeee"], 9, 8),
        at(["..NNN..", ".NBKNN.", ".NKKNNn", "ZZZZZZZ", ".eeeee."], 14, 6)])


# =================================================================== TURTLE (26x18, ground row 16)
TSH = {  # pond turtle shell 14x9: dome with plates
    "A": ["....HHHHHH....", "..HHGgGGgHHH..", ".HGGgGGGGgGGG.", ".GgggGGGGGgggG", "HGGGgGGGGgGGGG", "GGGGgggggggGGG", "GgGGgGGGGgGGgG", "tttttttttttttt", ".tt.tt.tt.tt.."],
}
TH = {  # heads 7x6
    "open": ["..SSS..", ".SBKSS.", ".SKKsSS", "sYYYYYS", ".sSSSs.", "..sss.."],
    "shut": ["..SSS..", ".SSSSS.", ".sssSSS", "sYYYYYS", ".sSSSs.", "..sss.."],
    "happy": ["..SSS..", ".SsssS.", ".sSSsSS", "sYpYYYS", ".sSSSs.", "..sss.."],
    "chew": ["..SSS..", ".SBKSS.", ".SKKsSS", "sYYSSSS", ".sSSSSS", "..ssSs."],
    "bite": ["..SSS..", ".SBKSS.", ".SKKsSS", "sYYYYSS", ".ssssP.", "..sssS."],
    "cross": ["..SSS..", ".SSBKS.", ".SSKKSS", "sYYYYYS", ".sSSSs.", "..sss.."],
    "back": ["..SSS..", ".KBSSS.", ".KKsSSS", "sYYYYYS", ".sSSSs.", "..sss.."],
}
NECK = ["sSS", "sYY", "sss"]
LEG = ["sSs.", "sSs.", "SSSS"]
LEGF = ["sss", "sss", "sss"]  # far legs
NUB = ["s.", "Ss"]


def shell_of(look, x, y, swap=None):
    return at(TSH[look], x, y, swap=swap)


def tur(head="open", hx=17, hy=4, sx=3, sy=5, legs=((0, 0), (0, 0), (0, 0), (0, 0)), neck=True, extra=(), tail=True):
    parts = []
    # far legs (rear, front), near legs
    fr, ff, nr, nf = legs
    if fr is not None:
        parts.append(at(LEGF, 7 + fr[0], 13 + fr[1]))
    if ff is not None:
        parts.append(at(LEGF, 15 + ff[0], 13 + ff[1]))
    if tail:
        parts.append(at(NUB, sx - 2, sy + 6))
    if head and neck:
        x = sx + 13
        while x < hx + 1:
            parts.append(at(NECK, x, hy + 3))
            x += 2
    if nr is not None:
        parts.append(at(LEG, 4 + nr[0], 14 + nr[1]))
    if nf is not None:
        parts.append(at(LEG, 13 + nf[0], 14 + nf[1]))
    parts.append(shell_of("A", sx, sy))
    if head:
        parts.append(at(TH[head], hx, hy))
    parts.extend(extra)
    return parts


def shell_only(dy=0, extra=(), eye=None):
    p = [at(TSH["A"], 5, 8 + dy), at(["gggggggggg"], 7, 16 + dy)]
    if eye:
        p.append(at(eye, 16, 12 + dy))
    p.extend(extra)
    return p


LEAFTUFT = ["M.M.", ".m..", "MmM."]


def turtle_tags():
    idle = [(1200, tur()), (400, tur(head="shut", hy=3))]
    walk = [(250, tur(legs=((-1, 0), (1, -1), (1, -1), (-1, 0)), sy=5)),
            (250, tur(legs=((0, 0), (0, 0), (0, 0), (0, 0)), sy=4, hy=4)),
            (250, tur(legs=((1, -1), (-1, 0), (-1, 0), (1, -1)), sy=5, hy=5)),
            (250, tur(legs=((0, 0), (0, 0), (0, 0), (0, 0)), sy=4, hy=4))]
    lettuce = ["..M.", "MmMM", ".mMm"]
    eat = [(250, tur(head="open", hx=18, hy=7, extra=[fx(lettuce, 22, 13)])),
           (180, tur(head="bite", hx=19, hy=10, extra=[fx(lettuce, 22, 14)])),
           (260, tur(head="chew", hx=18, hy=7, extra=[fx(["M"], 24, 11), fx(["mM."], 22, 15)])),
           (260, tur(head="shut", hx=18, hy=7, extra=[fx(["mM."], 22, 15)]))]
    hide = [(130, tur(head="half" if False else "shut", hx=14, hy=7, legs=((1, 0), (-1, 0), (1, 0), (-1, 0)), sy=6)),
            (90, shell_only(-2)),
            (500, shell_only(0, [fx(["B..", "...", "..."], 2, 14), fx(["..B"], 21, 14)]))]
    eyeo = ["BK", "KK"]
    nose = [".S.", "SSS"]
    peek = [(350, shell_only(0, [at(["SS", "sS"], 18, 13)])),
            (500, shell_only(0, [at(["SSS.", "SBKS", "SKKS", "sYYs"], 17, 11)])),
            (450, shell_only(0, [at(["SSS.", "KBSS", "KKSS", "sYYs"], 17, 11)])),
            (450, shell_only(0, [at(["SSS.", "SSBK", "SSKK", "sYYs"], 17, 11)])),
            (400, tur(sy=5))]
    clonk = [(90, shell_only(-1, [fx(["B.", ".B"], 4, 4), fx([".B", "B."], 20, 4), fx(["B", "B"], 12, 3)])),
             (400, shell_only(0, [fx(["B"], 3, 6), fx(["B"], 22, 6)]))]
    sleep = [(1100, shell_only(0, [fx(["ff.", ".f.", ".ff"], 20, 6)])),
             (1100, [at(TSH["A"][:3] + TSH["A"][2:], 5, 7), at(["gggggggggg"], 7, 16),
                     fx(["ff.", ".f.", ".ff"], 21, 3)])]
    def held(h, hx, hy, a, b, c, d):
        p = [at(a, 5, 12), at(b, 17, 12), at(NECK, 15, 7), at(TSH["A"], 4, 4), at(TH[h], hx, hy),
             at(c, 4, 13), at(d, 14, 13)]
        return p
    back = ["sS.", ".sS", "..S"]
    fwd = [".Ss", "Ss.", "S.."]
    side = ["sSSS", "...."]
    held_r = [(180, held("open", 17, 3, back, fwd, back, fwd)),
              (180, held("open", 17, 3, side, side, side, side)),
              (180, held("shut", 17, 4, fwd, back, fwd, back)),
              (180, held("back", 16, 3, side, side, side, side))]
    sniff = [(300, tur(hx=17, hy=3)),
             (350, tur(head="shut", hx=17, hy=0, extra=[fx(["u", ".", "u"], 24, 1)])),
             (350, tur(head="shut", hx=18, hy=0, extra=[fx(["u.", "..", ".u"], 24, 0)])),
             (900, tur(head="open", hx=19, hy=2, extra=[fx(["u..", ".u.", "u.."], 26 - 3, 8)]))]
    dead = [(600, [at(["sss", "sSS"], 3, 15), at(["SSS", "sss"], 17, 15), at(TSH["A"], 4, 8),
                   at(["..SSSS.", ".sssSSS", "sYYYYSS", ".sssss."], 18, 13), at(["sSSs"], 0, 16)])]
    wiggle = [(130, tur(head="happy", hx=16, hy=4, extra=[fx([".p.p.", "ppppp", ".ppp.", "..p.."], 8, 0)])),
              (130, tur(head="happy", hx=17, hy=3)),
              (130, tur(head="happy", hx=18, hy=4, extra=[fx([".p.p.", "ppppp", ".ppp.", "..p.."], 11, 0)])),
              (130, tur(head="happy", hx=17, hy=5))]
    out = dict(legs=((0, 0), (0, 0), None, (0, 0)))
    stretched = [at(["..sS", "sSSS", "Ss.."], 0, 13)]
    sunbath = [(300, tur()), (300, tur(head="shut", hx=19, hy=3)),
               (400, tur(head="happy", hx=19, hy=2, extra=stretched, legs=((0, 0), (0, 0), None, (0, 0)))),
               (900, tur(head="happy", hx=19, hy=1, extra=stretched + [fx(["y.y", ".y.", "y.y"], 14, 0)], legs=((0, 0), (0, 0), None, (0, 0)))),
               (900, tur(head="happy", hx=19, hy=2, extra=stretched + [fx(["y"], 16, 1)], legs=((0, 0), (0, 0), None, (0, 0)))),
               (300, tur(head="shut", hx=18))]
    sneeze = [(300, tur(extra=[fx(["y"], 24, 5)])),
              (400, tur(head="shut", hy=2, hx=17, extra=[fx(["y"], 24, 4)])),
              (300, tur(head="shut", hy=1, hx=16)),
              (120, tur(head="bite", hy=6, hx=19, extra=[fx(["u.u", "...", ".u.", "...", "u.u"], 23, 9)])),
              (250, shell_only(-1, [fx(["B", ".", "B"], 3, 9)])),
              (900, shell_only(0, [at(["SSS.", "SBKS", "SKKS", "ssss"], 17, 11)]))]
    fly1 = ["FV.VF", "FFKFF", ".F.F."]
    fly2 = [".V.V.", ".FKF.", ".F.F."]
    butterfly = [(250, tur(extra=[fx(fly1, 20, 0)])),
                 (200, tur(extra=[fx(fly2, 21, 2)])),
                 (600, tur(head="open", extra=[fx(fly1, 21, 4)])),
                 (900, tur(head="cross", extra=[fx(fly2, 21, 4)])),
                 (200, tur(head="cross", extra=[fx(fly1, 19, 1)])),
                 (500, tur(head="open", hy=3, extra=[fx(fly2, 13, 0)]))]
    return [("idle", True, idle), ("walk", True, walk), ("eat", True, eat), ("hide", False, hide), ("peek", False, peek),
            ("clonk", False, clonk), ("sleep", True, sleep), ("held", True, held_r), ("sniff", False, sniff),
            ("dead", False, dead), ("wiggle", True, wiggle), ("sunbath", False, sunbath), ("sneeze", False, sneeze),
            ("butterfly", False, butterfly)]


def turtle_looks():
    one("looks/turtle_a.png", 26, 18, tur())
    one("looks/turtle_b.png", 26, 18, [
        at(LEGF, 6, 13), at(LEGF, 16, 13), at(NUB, 0, 12), at(NECK, 16, 9), at(NECK, 18, 9),
        at(LEG, 3, 14), at(LEG, 14, 14),
        at([".....qqqqqq.....", "..qqqRRrRRrqqq..", ".qRRrRRRrRRRrRq.", "qRrRRRrRRRrRRRRq", "rrrrrrrrrrrrrrrr", "..tt.tt.tt.tt..."], 2, 9),
        at(["..M.M...", "...m....", "..Mm....", "MMmMMM..", "mMMMmMMm"], 5, 5),
        at(TH["open"], 18, 7)])
    one("looks/turtle_c.png", 26, 18, [
        at(LEGF, 7, 13), at(LEGF, 14, 13), at(NUB, 2, 12), at(NECK, 15, 8),
        at(LEG, 5, 14), at(LEG, 13, 14),
        at([".....OOOO.....", "...OOOyOOOO...", "..OoyyyOOoOO..", ".OoOOyOooyOOO.", ".ooOooooyyyoO.", "OOyOoOOoOyOooO", "OyyyOOOoOOoOyO", "ooyoooOOooooyo", "tttttttttttttt", ".tt.tt.tt.tt.."], 3, 4),
        at(TH["open"], 17, 4)])


# =================================================================== HATCHLINGS, NESTS, ITEMS
def hatch_tags():
    shell = ["..gGg..", ".gGGGg.", "tttttt."]
    head = ["SSS.", "SBKS", "sss."]

    def walk(f, dy=0):  # f = the two flippers
        return [at(["sS"], f[0], f[1]), at(["sS"], f[2], f[3]), at(shell, 1, 3 + dy), at(head, 5, 2 + dy)]

    def back(a, b):
        return [at(a, 2, 1), at(["tttttt.", ".gGGGg.", "..gGg.."], 1, 3), at(["sss.", "SBKS", "SSS."], 5, 3), at(b, 6, 1)]
    crawl = [(160, walk((1, 6, 5, 5))), (160, walk((2, 5, 6, 6), -1)), (160, walk((3, 6, 4, 6))), (160, walk((2, 5, 6, 6), -1))]
    tum = [(160, walk((1, 6, 5, 5))),
           (220, back(["s...s", ".s..."], ["s.", ".s"])),
           (220, back([".s..s", ".s..."], [".s", ".s"])),
           (120, [at(["..gG", "..gt", "..gt"], 1, 3), at(head, 3, 0), at(["sS"], 5, 5)]),
           (400, walk((1, 6, 5, 5)) + [fx(["B"], 8, 0)])]
    return [("crawl", True, crawl), ("tumble", False, tum)]


def nests():
    mound = [".......eeee.......", "....eeeeeeeeee....", "..eeeeetteeeeeee..", ".eeetteeeeeettee..", "tttttttttttttttttt"]
    open_ = [".......eeee.......", "....eee3333eee....", "..eee33222233eee..", ".eee3222222223ee..", "tttttttttttttttttt"]
    PAL["2"], PAL["3"] = "8a623c", "b48854"
    one("nest_closed.png", 20, 10, [at(mound, 1, 4)])
    one("nest_open.png", 20, 10, [at(open_, 1, 4), at(["B..", "BB."], 7, 5), at(["BB", ".B"], 12, 5), at(["B"], 17, 8), at(["BB"], 1, 8)])


def items():
    one("items/lizard.png", 16, 16, [
        at(["LL.....", "L.LL...", "L..L...", "LL.L...", ".LLL..."], 1, 3),
        at(["dd........dd", ".d........d."], 2, 11),
        at([".lLLl.", "lLdLLl", "LLLdLL", ".eeee."], 4, 8),
        at([".llllll.", "lBKllBKl", "lKKllKKl", "LLLLLLLL", ".LeeeeL."], 5, 3)])
    one("items/lizard_tail.png", 16, 16, [
        at(["......lll...", ".....l...L..", "........LLL.", ".......LLLe.", "......LLL.ee", "....LLLL....", "..LLLL......", "LLL........."], 2, 4)])
    one("items/turtle_shell.png", 16, 16, [
        at(["tttttttttttt", "tdddddddddt.", "GrrrrrrrrrrG", ".GGgGGGgGGG.", ".GGgGGGgGGG.", "..GgggggGG..", "...HGGGGH..."], 2, 5),
        at([".dddddddd.", "..dddddd.."], 3, 6)])
    one("items/turtle_shell_water.png", 16, 16, [
        at(["tttttttttttt", "twWWWWWWwwt.", "GwwwwWWwwwwG", ".GGgGGGgGGG.", ".GGgGGGgGGG.", "..GgggggGG..", "...HGGGGH..."], 2, 5),
        at(["wuuwwwww", ".wwwwwu."], 4, 6)])


if __name__ == "__main__":
    for d in ("looks", "items", "build"):
        os.makedirs(d, exist_ok=True)
    lizard_looks()
    turtle_looks()
    sheet("lizard", 24, 14, lizard_tags())
    sheet("lizard_notail", 24, 14, lizard_tags(notail=True))
    sheet("turtle", 26, 18, turtle_tags())
    sheet("hatchling", 10, 10 - 2, hatch_tags())
    nests()
    items()
    print("ok")
