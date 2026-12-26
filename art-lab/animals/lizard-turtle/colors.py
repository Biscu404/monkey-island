"""python -I colors.py : look A lizard in four colours, round and slim -> colors/, colors.png, lizard_<pick>.gif"""
import os, sys
from PIL import Image
sys.path.insert(0, ".")
import draw, pack

# back dark, body, light, belly, deep line ; tail colours when they differ
COLORS = {
    "stonegrey": (("4a5058", "79828c", "aab2ba", "e4e6e0", "23272c"), ("1c3f86", "3487dc", "84d2f4")),
    "sand": (("5a4028", "d8c28a", "f2e4b4", "fbf4d8", "2a1c10"), None),
    "bluegreen": (("14505a", "1f8a8a", "e6f6c8", "bfe8d8", "0c2a30"), None),
    "slate": (("20242e", "3a4252", "5c6880", "cbe84a", "101218"), None),
}
draw.LH = draw.SLIM_HEADS
os.makedirs("colors", exist_ok=True)
draw.BAND = True
names = []
for name, (vals, tail) in COLORS.items():
    draw.PAL.update(zip(("d", "L", "l", "e", "x"), vals))
    draw.TAILPAL = dict(zip("dLl", tail)) if tail else None
    for shape in ("slim",):
        draw.SLIM = shape == "slim"
        n = f"{shape}_{name}"
        names.append(n)
        draw.sheet(f"lizard_{n}", 24, 14, draw.lizard_tags(), outdir="colors")
        draw.sheet(f"lizard_notail_{n}", 24, 14, draw.lizard_tags(notail=True), outdir="colors")

grounds = [(143, 152, 146), (179, 164, 94), (205, 182, 130), (116, 146, 74)]
o = Image.new("RGBA", (4 * 104, len(names) * 18))
for r, n in enumerate(names):
    im = Image.open(f"colors/lizard_{n}.png").convert("RGBA")
    for g, col in enumerate(grounds):
        o.paste(col + (255,), (g * 104, r * 18, g * 104 + 104, r * 18 + 18))
        for k, (row, f) in enumerate(((0, 0), (1, 0), (2, 0), (9, 0))):
            o.alpha_composite(im.crop((f * 24, row * 14, f * 24 + 24, row * 14 + 14)), (g * 104 + 2 + k * 25, r * 18 + 2))
o = o.resize((o.width * 3, o.height * 3), 0)
g = Image.new("RGBA", (o.width, o.height * 2))
g.paste(o, (0, 0))
g.paste(o.convert("L").convert("RGBA"), (0, o.height))
g.save("colors.png")

pick = "colors/lizard_slim_bluegreen.png"
pack.gif([(t, pick, t) for t in pack.meta(pick)["tags"]], "lizard_all.gif")
