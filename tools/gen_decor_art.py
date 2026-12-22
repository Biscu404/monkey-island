"""Packs the art the island decoration uses into art/decor.png, from art the game already has.

- giant tree canopies, trunks and bushes: cut out of art/canopy.png and art/trunks.png
- palms: copied from the art kit on branch claude/art-kit (PR 11), palms only
- rocks and grass tufts: simple placeholders in muted colours (no finished art yet)
- art/grain.png (speckle) and art/water.png (seamless tile cut from art/ground.png)

Also writes scripts/decor_art.gd (where each sprite sits in the atlas). Run: python tools/gen_decor_art.py
"""
import io, os, random, subprocess
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def path(*p): return os.path.join(ROOT, *p)

canopy = Image.open(path("art", "canopy.png")).convert("RGBA")
trunks = Image.open(path("art", "trunks.png")).convert("RGBA")
ground = Image.open(path("art", "ground.png")).convert("RGB")


def git_bytes(spec):
    return subprocess.check_output(["git", "show", spec], cwd=ROOT)


# --- giant tree canopies: two whole clumps of the old leaf roof, hand traced on a 2x view starting at (230, 190)
def traced(points):
    pts = [(x / 2 + 230, y / 2 + 190) for x, y in points]
    mask = Image.new("L", canopy.size, 0)
    ImageDraw.Draw(mask).polygon(pts, fill=255)
    a = np.minimum(np.array(canopy.getchannel("A")), np.array(mask))
    out = canopy.copy()
    out.putalpha(Image.fromarray(a))
    return out.crop(Image.fromarray(a).getbbox())


BLOBS = [
    traced([(505, 605), (525, 555), (560, 545), (575, 510), (610, 505), (650, 510), (675, 530), (710, 540), (715, 575), (740, 600),
            (747, 645), (720, 668), (690, 672), (665, 703), (630, 702), (603, 722), (575, 706), (545, 690), (532, 660), (518, 640), (520, 615)]),
    traced([(228, 540), (255, 505), (258, 450), (290, 422), (330, 418), (372, 430), (378, 462), (408, 476), (418, 505), (408, 540),
            (392, 562), (362, 572), (342, 602), (310, 600), (278, 582), (248, 568)]),
]
# only these two clumps of the old roof are whole (the rest are partly hidden); mirrored they make four
BLOBS += [b.transpose(Image.FLIP_LEFT_RIGHT) for b in BLOBS]
# the trunks: three of the thirteen
TRUNK_SRC = [(395, 417, 40, 62), (381, 296, 36, 49), (483, 482, 38, 52)]
TRUNK_IMGS = [trunks.crop((x, y, x + w, y + h)) for x, y, w, h in TRUNK_SRC]


# --- bushes: a few small leaf lumps cut from the middle of the canopy
def bush(cx, cy, seed, r):
    rnd = random.Random(seed)
    size = r * 2 + 8
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    c = size // 2
    d.ellipse((c - r * 0.7, c - r * 0.5, c + r * 0.7, c + r * 0.6), fill=255)
    for i in range(6):
        ox, oy = rnd.uniform(-r * .6, r * .6), rnd.uniform(-r * .45, r * .35)
        rr = rnd.uniform(r * .3, r * .5)
        d.ellipse((c + ox - rr, c + oy - rr, c + ox + rr, c + oy + rr), fill=255)
    src = canopy.crop((cx - c, cy - c, cx - c + size, cy - c + size))
    a = np.minimum(np.array(src.getchannel("A")), np.array(mask))
    rgb = np.array(src.convert("RGB")).astype(float)
    ys = np.linspace(1.18, 0.72, size)[:, None, None]      # lit from above, dark underneath
    rgb = np.clip(rgb * ys, 0, 255)
    edge = (a > 0) & ~((np.roll(a, -1, 0) > 0) & (np.roll(a, 1, 1) > 0) & (np.roll(a, -1, 1) > 0))
    rgb[edge] *= 0.6
    out = np.dstack([rgb.astype(np.uint8), a])
    img = Image.fromarray(out, "RGBA")
    return img.crop(img.getchannel("A").getbbox())


BUSHES = [bush(540, 495, 1, 12), bush(390, 445, 2, 10), bush(300, 362, 3, 14), bush(470, 440, 4, 8)]


# --- rocks and grass tufts: placeholders
def rock(seed, w, h):
    rnd = random.Random(seed)
    img = Image.new("RGBA", (w + 4, h + 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse((2, h - 3, w + 3, h + 3), fill=(0, 0, 0, 60))
    pts = [(2 + rnd.uniform(0, w * .2), h - rnd.uniform(0, 3)), (2, h * .55), (2 + w * rnd.uniform(.2, .35), 2 + rnd.uniform(0, 2)),
           (2 + w * rnd.uniform(.6, .8), 2 + rnd.uniform(0, 3)), (w + 2, h * rnd.uniform(.45, .65)), (w, h)]
    d.polygon(pts, fill=(104, 102, 92, 255), outline=(62, 60, 54, 255))
    d.polygon([pts[2], pts[3], (2 + w * .55, h * .5), (2 + w * .25, h * .48)], fill=(138, 134, 118, 255))
    return img


def tuft(seed, n, col):
    rnd = random.Random(seed)
    img = Image.new("RGBA", (14, 10), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for i in range(n):
        x = rnd.randint(3, 10)
        d.line((x, 9, x + rnd.randint(-3, 3), rnd.randint(1, 5)), fill=col[i % len(col)] + (255,))
    return img


ROCKS = [rock(1, 14, 10), rock(2, 22, 16), rock(3, 32, 22), rock(4, 10, 8)]
DARK, LIT = [(64, 84, 46), (78, 98, 54)], [(116, 136, 76), (138, 152, 88)]
TUFTS = [tuft(1, 6, DARK), tuft(2, 5, LIT), tuft(3, 7, DARK), tuft(4, 4, LIT)]

# --- palms, straight from the art kit (branch claude/art-kit; its files are not changed)
props = Image.open(io.BytesIO(git_bytes("origin/claude/art-kit:art/kit/props.png"))).convert("RGBA")
PALM_DEF = {  # name: (x, y, w, h, frames, anchor x, anchor y), copied from the kit's kit_data.gd
    "palm_s_a": (0, 0, 58, 49, 5, 27, 44), "palm_s_b": (291, 0, 58, 49, 5, 30, 44),
    "palm_m_a": (582, 0, 96, 80, 5, 44, 75), "palm_m_b": (0, 81, 96, 80, 5, 51, 75),
    "palm_l_a": (481, 81, 144, 120, 5, 67, 115), "palm_l_b": (0, 202, 144, 120, 5, 76, 115),
}

# --- pack everything, shelf by shelf
W = 1024
shelf_x = shelf_y = shelf_h = 0
atlas = Image.new("RGBA", (W, 1024), (0, 0, 0, 0))


def put(img):
    global shelf_x, shelf_y, shelf_h
    w, h = img.size
    if shelf_x + w > W:
        shelf_y += shelf_h + 2
        shelf_x = shelf_h = 0
    at = (shelf_x, shelf_y)
    atlas.paste(img, at)
    shelf_x += w + 2
    shelf_h = max(shelf_h, h)
    return (at[0], at[1], w, h)


def r2(r): return "Rect2(%d, %d, %d, %d)" % r


lines = ["extends RefCounted", "## Made by tools/gen_decor_art.py. Do not edit by hand: change the script and run it again.", "",
         'const ATLAS := preload("res://art/decor.png")', 'const GRAIN := preload("res://art/grain.png")',
         'const WATER := preload("res://art/water.png")', ""]
pal = []
for name, (x, y, w, h, n, ax, ay) in PALM_DEF.items():
    frames = props.crop((x, y, x + w * n, y + h))
    r = put(frames)
    pal.append("\t[%s, Vector2(%d, %d)]," % (r2((r[0], r[1], w, h)), ax, ay))
lines += ["const FRAMES := 5        # wind frames per palm, side by side; frame 2 is at rest",
          "# [first frame, trunk base inside it]: small a, small b, middle a, middle b, large a, large b",
          "const PALMS := ["] + pal + ["]"]
for key, imgs in [("BLOBS", BLOBS), ("TRUNKS", TRUNK_IMGS), ("BUSHES", BUSHES), ("ROCKS", ROCKS), ("TUFTS", TUFTS)]:
    lines.append("const %s := [%s]" % (key, ", ".join(r2(put(i)) for i in imgs)))

used = shelf_y + shelf_h
atlas = atlas.crop((0, 0, W, used + (-used % 4)))
atlas.save(path("art", "decor.png"))
open(path("scripts", "decor_art.gd"), "w", newline="\n").write("\n".join(lines) + "\n")


# --- ground tiles: seamless by cross-fading the patch with itself shifted by half
def seamless(a):
    n = a.shape[0]
    t = 1.0 - np.abs(np.linspace(-1, 1, n))
    wx = t[None, :] ** 1.0
    wy = t[:, None] ** 1.0
    w = np.minimum(wx, wy)
    w = np.clip(w * 2.0, 0, 1)
    if a.ndim == 3:
        w = w[:, :, None]
    b = np.roll(a, (n // 2, n // 2), (0, 1))
    return a * w + b * (1 - w)


# plain random speckle: any shape in it would repeat across the island as a visible pattern
rng = np.random.default_rng(20261222)
speck = rng.random((256, 256))
value = np.where(speck < 0.07, 0.93, np.where(speck > 0.96, 1.0, 0.965))
grain = (value * 255).astype(np.uint8)
Image.fromarray(grain, "L").convert("RGB").save(path("art", "grain.png"))
water = seamless(np.array(ground.crop((8, 8, 136, 136))).astype(float))
Image.fromarray(np.clip(water, 0, 255).astype(np.uint8), "RGB").save(path("art", "water.png"))
print("atlas", atlas.size, "grain mean", grain.mean(), "water mean", water.reshape(-1, 3).mean(0))
