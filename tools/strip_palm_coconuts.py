"""Takes the painted coconuts off the island's ordinary palms in art/decor.png, so that only the five groves (which
hang their own coconuts, one per coconut there is to pick) show any. Run after tools/gen_decor_art.py:
    python tools/strip_palm_coconuts.py
"""
import os, re
from collections import Counter
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BROWN = {(46, 36, 30), (64, 50, 38), (84, 66, 48), (102, 82, 60)}   # trunk and coconut colours
FRAMES = 5

atlas = Image.open(os.path.join(ROOT, "art", "decor.png")).convert("RGBA")
src = open(os.path.join(ROOT, "scripts", "decor_art.gd"), encoding="utf-8").read()
palms = src[src.index("const PALMS := ["):src.index("const BLOBS")]
px = atlas.load()
for x0, y0, w, h in (map(int, m) for m in re.findall(r"Rect2\((\d+), (\d+), (\d+), (\d+)\)", palms)):
    for f in range(FRAMES):
        left = x0 + w * f
        brown = {(x, y) for y in range(y0, y0 + h) for x in range(left, left + w) if px[x, y][3] and px[x, y][:3] in BROWN}
        groups, todo = [], set(brown)
        while todo:
            group, edge = set(), [todo.pop()]
            while edge:
                x, y = edge.pop()
                group.add((x, y))
                for n in [(x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)]:
                    if n in todo:
                        todo.remove(n)
                        edge.append(n)
            groups.append(group)
        if not groups:
            continue
        trunk = max(groups, key=lambda g: max(y for _, y in g))
        nuts = set().union(*[g for g in groups if g is not trunk and max(y for _, y in g) < y0 + h // 2] or [set()])
        if h < 60:   # on one small palm the coconuts touch the trunk: its top is under leaves there anyway
            nuts |= {(x, y) for x, y in brown if y < y0 + 14}
        # filled from the leaves round the edge inwards
        while nuts:
            filled = {}
            for x, y in nuts:
                near = Counter(px[i, j] for i in (x - 1, x, x + 1) for j in (y - 1, y, y + 1)
                               if (i, j) not in nuts and px[i, j][3] and px[i, j][:3] not in BROWN)
                if near:
                    filled[(x, y)] = near.most_common(1)[0][0]
            if not filled:   # nothing but air round it
                filled = {p: (0, 0, 0, 0) for p in nuts}
            for p, c in filled.items():
                px[p] = c
            nuts -= set(filled)
        print("palm at %d,%d frame %d: %d brown groups" % (x0, y0, f, len(groups)))
atlas.save(os.path.join(ROOT, "art", "decor.png"))
