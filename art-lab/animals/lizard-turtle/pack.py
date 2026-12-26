"""python -I pack.py : scenes, GIFs, look picture and the one page (page.html) for showing the drafts."""
import base64, io, json
from PIL import Image, ImageDraw, ImageFont

FONT = ImageFont.load_default()
REF = "ref/"


def img(p):
    return Image.open(p).convert("RGBA")


def frames(sheet, meta, tag):
    w, h = meta["frame"]
    t = meta["tags"][tag]
    return [(img_cache(sheet).crop((i * w, t["row"] * h, (i + 1) * w, (t["row"] + 1) * h)), ms) for i, ms in enumerate(t["ms"])]


_c = {}


def img_cache(p):
    if p not in _c:
        _c[p] = img(p)
    return _c[p]


def meta(p):
    return json.load(open(p.replace(".png", ".json")))


def gif(rows, path, k=4, cols=4, bg=(150, 170, 110, 255)):
    """rows: [(label, sheet, tag)] -> one GIF, every row playing with its name under it"""
    cells = []
    for label, sheet, tag in rows:
        fr = frames(sheet, meta(sheet), tag)
        cells.append((label, fr, sum(ms for _, ms in fr) + 600))
    w, h = meta(rows[0][1])["frame"]
    cw, ch = w * k + 12, h * k + 22
    step, total = 70, 8400
    out = []
    for t in range(0, total, step):
        canvas = Image.new("RGBA", (cw * cols, ch * ((len(cells) + cols - 1) // cols)), bg)
        d = ImageDraw.Draw(canvas)
        for n, (label, fr, length) in enumerate(cells):
            x, y = (n % cols) * cw + 6, (n // cols) * ch + 4
            u = t % length
            pick = fr[-1][0]
            for f, ms in fr:
                if u < ms:
                    pick = f
                    break
                u -= ms
            canvas.alpha_composite(pick.resize((w * k, h * k), Image.NEAREST), (x, y))
            d.text((x, y + h * k + 4), label, font=FONT, fill=(20, 30, 20, 255))
        out.append(canvas.convert("RGB"))
    out[0].save(path, save_all=True, append_images=out[1:], duration=step, loop=0)


if __name__ == "__main__":
    liz = [(t, "lizard.png", t) for t in meta("lizard.png")["tags"]]
    tur = [(t, "turtle.png", t) for t in meta("turtle.png")["tags"]]
    gif(liz + [("tail lost: " + t, "lizard_notail.png", t) for t in ("idle", "run", "tail_curl", "sleep")], "lizard_all.gif")
    gif(tur, "turtle_all.gif")
    gif([("hatchling " + t, "hatchling.png", t) for t in ("crawl", "tumble")], "hatchlings.gif", cols=2)
    gif([(t, "lizard.png", t) for t in ("pushups", "tail_curl", "yawn")], "cute_lizard.gif", cols=3, k=6)
    gif([(t, "turtle.png", t) for t in ("wiggle", "sunbath", "sneeze", "butterfly")], "cute_turtle.gif", cols=4, k=6)
