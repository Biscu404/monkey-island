"""The files for the game, under their final names.  Run after draw.py: python -I final.py"""
import os, shutil, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import draw as D
from PIL import Image

NAMES = {"grey-blue": "grey", "sand": "sand", "sea-blue": "blue", "slate-lime": "slate"}
BODY = [".......lll....",
        "......llBKl...",
        ".....LLLKKLll.",
        ".....LLLLLLLLl",
        "....lLLTTTTTT.",
        "...lLLLLL.....",
        "..lLLLLLL.....",
        "..LLLLLee.....",
        "..eeeeeed.....",
        "..L..d.LL.d..."]
TAIL = [".11...........",
        "3..1..........",
        "1.............",
        "1.............",
        "33............",
        "12............",
        ".22..........."]
MARK = {"spots": {(3, 5): "m", (3, 6): "L", (5, 6): "m", (3, 7): "m", (5, 7): "L"},
        "bands": {(4, 5): "m", (3, 6): "L", (4, 6): "m", (5, 6): "m", (3, 7): "L", (5, 7): "m", (7, 5): "m", (7, 6): "m"},
        "stripe": {(5, 5): "m", (4, 5): "m", (3, 6): "m", (4, 6): "m", (5, 6): "L", (3, 7): "L", (5, 7): "L"}}
CUT = [".11...........",
       "1..1..........",
       "3.............",
       "11.....111....",
       ".33..3311133..",
       "..1113222211q.",
       "...222...322qp",
       "..........22q."]
D.W = D.H = 16
sheet = Image.new("RGBA", (4 * 144, 288), (116, 146, 72, 255))
for i, (old, new) in enumerate(NAMES.items()):
    for n in ("", "_notail"):
        for e in ("png", "json"):
            shutil.copyfile(f"{old}/lizard{n}.{e}", f"lizard_{new}{n}.{e}")
    D.C.clear(); D.C.update(D.SETS[old])
    for r, name in enumerate(("lizard", "lizard_tail")):
        f = D.Fr(); f.open = not r
        if r: f.art(CUT, 1, 4, "tail")
        else:
            f.art(TAIL, 1, 4, "tail"); f.art(BODY, 1, 4)
            for (x, y), ch in MARK[D.C["pat"]].items(): f.dot(x + 1, y + 4, ch)
        img = f.render()[1]
        if f.cut: print("CHECK cut", name, f.cut)
        if D.parts(img) != 1: print("CHECK parts", name)
        img.save(f"item_{name}_{new}.png")
        p = img.resize((128, 128), 0); sheet.paste(p, (i * 144 + 8, r * 144 + 8), p)
        sheet.paste(img, (i * 144 + 120, r * 144 + 120), img)
sheet.save("build/items.png")
