"""Puts frames.json and the game's two textures into page.html -> the page Biscu looks at. python build_page.py OUT.html"""
import base64, json, os, sys
here = os.path.dirname(os.path.abspath(__file__))
art = os.path.join(here, "..", "..", "art")
b = lambda n: "data:image/png;base64," + base64.b64encode(open(os.path.join(art, n), "rb").read()).decode()
s = open(os.path.join(here, "page.html"), encoding="utf-8").read()
s = s.replace("/*SWIRLS*/", open(os.path.join(here, "swirls.js"), encoding="utf-8").read().split("if(typeof module")[0])
s = s.replace("/*DATA*/", json.dumps(json.load(open(os.path.join(here, "frames.json"))), separators=(",", ":")))
s = s.replace("/*IMG*/", json.dumps([b("water.png"), b("grain.png")]))
open(sys.argv[1], "w", encoding="utf-8").write(s)
