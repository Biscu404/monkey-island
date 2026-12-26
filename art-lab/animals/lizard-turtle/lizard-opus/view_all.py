"""python -I view_all.py : enlarged check sheets in build/"""
from PIL import Image
names = ["grey-blue", "sand", "sea-blue", "slate-lime"]
g = [(143, 152, 146), (179, 164, 94), (205, 182, 130), (116, 146, 74)]
sh = [(0, 0), (1, 0), (2, 0), (5, 0)]
o = Image.new("RGBA", (4 * 116, 4 * 17))
for r, n in enumerate(names):
    im = Image.open(n + "/lizard.png")
    for k, c in enumerate(g):
        o.paste(c + (255,), (k * 116, r * 17, k * 116 + 116, r * 17 + 17))
        for i, (row, f) in enumerate(sh):
            o.alpha_composite(im.crop((f * 28, row * 16, f * 28 + 28, row * 16 + 16)), (k * 116 + i * 29, r * 17))
o = o.resize((o.width * 3, o.height * 3), 0)
q = Image.new("RGBA", (o.width, o.height * 2)); q.paste(o, (0, 0)); q.paste(o.convert("L").convert("RGBA"), (0, o.height)); q.save("build/grounds.png")
