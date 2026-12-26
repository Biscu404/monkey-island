"""python -I page.py : page.html (all moving), looks.png and held_test.png"""
import base64, json, io
from PIL import Image

def uri(p):
    return "data:image/png;base64," + base64.b64encode(open(p, "rb").read()).decode()

def img(p):
    return Image.open(p).convert("RGBA")

# survivor draft, cropped to its picture
sur = img("../../1-character/survivor_1.png").crop((17, 19, 33, 45))
sur.save("build/survivor.png")

# held test: the turtle drawn in front of the survivor's chest
held = Image.new("RGBA", (34, 30))
t = img("turtle.png")
row = json.load(open("turtle.json"))["tags"]["held"]["row"]
held.alpha_composite(sur, (6, 3))
held.alpha_composite(t.crop((0, row * 18, 26, row * 18 + 18)), (6, 7))
bg = Image.new("RGBA", held.size, (116, 146, 74, 255))
bg.alpha_composite(held)
bg.resize((34 * 8, 30 * 8), 0).save("held_test.png")
held.save("build/held.png")

looks = Image.new("RGBA", (90, 36), (150, 170, 110, 255))
for i, c in enumerate("abc"):
    looks.alpha_composite(img(f"looks/lizard_{c}.png"), (i * 30 + 3, 1))
    looks.alpha_composite(img(f"looks/turtle_{c}.png"), (i * 30 + 2, 17))
looks.resize((720, 288), 0).save("looks.png")

sheets = {n: {"src": uri(n + ".png"), **json.load(open(n + ".json"))} for n in ("lizard", "lizard_notail", "turtle", "hatchling")}
for n in ("chicken", "crab"):
    sheets[n] = {"src": uri(f"ref/{n}.png"), **json.load(open(f"ref/{n}.json"))}
stills = {n: uri(p) for n, p in {
    "survivor": "build/survivor.png", "held": "build/held.png", "nest_closed": "nest_closed.png", "nest_open": "nest_open.png",
    **{f"look_{a}_{c}": f"looks/{a}_{c}.png" for a in ("lizard", "turtle") for c in "abc"},
    **{f"item_{n}": f"items/{n}.png" for n in ("lizard", "lizard_tail", "turtle_shell", "turtle_shell_water")}}.items()}

NEW = {"stonegrey": "1. stone grey, blue tail", "sand": "2. pale sand, dark bands", "bluegreen": "3. blue-green, pale stripes", "slate": "4. dark slate, lime throat"}
for n in NEW:
    s = f"colors/lizard_slim_{n}"
    sheets["c_" + n] = {"src": uri(s + ".png"), **json.load(open(s + ".json"))}
gifs = {n: "data:image/gif;base64," + base64.b64encode(open(n + "_all.gif", "rb").read()).decode() for n in ("lizard", "turtle")}

html = open("page_template.html", encoding="utf-8").read()
html = html.replace("__NEW__", json.dumps(NEW)).replace("__LGIF__", gifs["lizard"]).replace("__TGIF__", gifs["turtle"]).replace("__SHEETS__", json.dumps(sheets)).replace("__STILLS__", json.dumps(stills))
open("page.html", "w", encoding="utf-8").write(html)
print(len(html))
