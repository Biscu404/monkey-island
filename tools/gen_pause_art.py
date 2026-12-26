"""Paints the Esc menu's driftwood planks, rope and spark (art/ui/): tools/gen_pause_art.py
Its own script so running it never repaints the other pictures."""
import random
from PIL import Image, ImageDraw
from gen_ui_art import CLEAR, DARK, DEEP, EDGE, GOLD, LITE, MID, PALE, h, plank, save


def driftwood(face, top, bottom, grain_col, seed):
    rng = random.Random(seed)
    im = plank(200, 24, face, top, bottom, grain_col, seed)
    d = ImageDraw.Draw(im)
    for x in (16, 183):   # the holes the ropes go through
        d.ellipse((x - 3, 9, x + 3, 15), fill=EDGE)
    px = im.load()
    for _ in range(14):   # weathered ends
        x, y = rng.choice((rng.randrange(0, 4), rng.randrange(196, 200))), rng.randrange(24)
        px[x, y] = CLEAR
    return im


def rope():
    im = Image.new("RGBA", (4, 8), CLEAR)
    px = im.load()
    for y in range(8):
        for x in range(4):
            px[x, y] = EDGE if x in (0, 3) else (h("c8ab74") if (x + y) % 4 < 2 else h("9c7f4f"))
    return im


def spark():
    im = Image.new("RGBA", (1, 2), h("ffd884"))
    im.putpixel((0, 1), h("f08a2e"))
    return im


def main():
    save("ui", "drift", driftwood(MID, LITE, DARK, DEEP, 11))
    save("ui", "drift_hot", driftwood(h("d9b97f"), h("f2dca8"), h("a8875a"), h("bd9a65"), 11))
    save("ui", "rope", rope())
    save("ui", "spark", spark())


if __name__ == "__main__":
    main()
