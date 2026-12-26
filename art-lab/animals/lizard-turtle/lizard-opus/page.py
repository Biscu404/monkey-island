"""python -I page.py : page.html, lineup.png and one GIF per colour"""
import base64, io, json, sys
from PIL import Image
sys.path.insert(0, "..")
import pack
SETS = [("grey-blue", "Light grey, blue tail", "Small dark spots on its back. The blue tail is the part it can drop."),
        ("sand", "Pale sand, dark bands", "The lightest one."),
        ("sea-blue", "Sea blue, pale stripe", "One pale stripe from hip to shoulder."),
        ("slate-lime", "Dark slate, lime throat", "The darkest one, with a bright throat.")]
CELLS = [("lizard", "idle", "lies in the sun"), ("lizard", "walk", "walks"), ("lizard", "run", "runs"), ("lizard", "eat", "eats a fly"),
         ("lizard", "hide", "hides under a stone"), ("lizard", "sleep", "sleeps"), ("lizard", "held", "held"), ("lizard", "shed", "drops its tail"),
         ("lizard", "dead", "dead"), ("lizard", "pushups", "push-ups"), ("lizard", "tail_curl", "curls its tail"), ("lizard", "yawn", "yawns"),
         ("lizard_notail", "idle", "no tail: rests"), ("lizard_notail", "run", "no tail: runs"), ("lizard_notail", "sleep", "no tail: sleeps"), ("lizard_notail", "tail_curl", "no tail: looks for it")]
im = lambda p: Image.open(p).convert("RGBA")
def uri(i):
    b = io.BytesIO(); i.save(b, "PNG"); return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()
who = [im("../build/survivor.png"), im("../ref/chicken.png").crop((0, 0, 20, 16)), im("../ref/crab.png").crop((0, 0, 20, 14)), im("../ref/monkey.png").crop((0, 0, 26, 21)), im("../turtle.png").crop((0, 0, 26, 18))]
who[1:1] = [im(f"{n}/lizard.png").crop((0, 0, 28, 16)) for n, _, _ in SETS]
line = Image.new("RGBA", (sum(i.width + 3 for i in who), 28)); x = 1
for i in who: line.alpha_composite(i, (x, 28 - i.height)); x += i.width + 3
line.save("lineup.png")
if "gif" in sys.argv:
    for n, _, _ in SETS:
        if len(sys.argv) < 3 or n == sys.argv[2]:
            pack.gif([(lab, f"{n}/{sh}.png", t) for sh, t, lab in CELLS], f"{n}.gif", k=7, cols=4, bg=(116, 146, 74, 255))
data = {"tags": json.load(open("sand/lizard.json"))["tags"], "no": json.load(open("sand/lizard_notail.json"))["tags"], "cells": CELLS,
        "sets": [[n, a, b, uri(im(f"{n}/lizard.png")), uri(im(f"{n}/lizard_notail.png"))] for n, a, b in SETS]}
open("page.html", "w", encoding="utf-8").write(open("page_template.html", encoding="utf-8").read().replace("/*DATA*/", json.dumps(data)).replace("LINEUP", uri(line)))
