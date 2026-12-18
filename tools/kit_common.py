"""Shared helpers for the art kit generators: palettes, dithering, tileable noise, the Spr pixel canvas."""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from art_palette import GRASS, SAND, WET, WATER, CANOPIES, TRUNK, PALM_LEAF

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = 16                  # tile size in art pixels
NF = 8                  # frames of an animated water tile (slow, smooth: see FRAME_T in kit_data)
PF = 8                  # frames of a small animated prop
BAYER = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + 0.5) / 16.0

# extra palettes, built from the approved colours
LAKE = [(44, 76, 78), (54, 90, 88), (66, 104, 98), (84, 120, 108), (108, 138, 118), (136, 162, 140)]
FOREST = [(30, 44, 34), (40, 58, 40), (52, 72, 44), (66, 86, 50), (80, 98, 56)]
ROCK = [(62, 62, 60), (78, 76, 72), (100, 98, 90), (124, 120, 108), (148, 142, 126)]
CLIFF = [(54, 52, 52), (72, 68, 64), (92, 88, 80), (116, 110, 98)]
FOAM = (214, 214, 196)
HULL = [(92, 102, 108), (128, 138, 142), (166, 172, 172), (198, 202, 198)]
STRIPE = [(110, 52, 48), (150, 70, 62)]
BERRY = [(104, 40, 58), (150, 62, 78), (190, 98, 98)]
EMBER = [(150, 76, 48), (200, 118, 58), (230, 168, 80), (244, 218, 140)]
SMOKE = (186, 186, 178)
SHADOW = (20, 34, 40)
# grass sits between the light grass and the forest floor: a mix, so the two meet through an in-between shade
GRASSD = [tuple(int(round(g * .5 + f * .5)) for g, f in zip(GRASS[i], FOREST[min(i, 4)])) for i in range(5)]
# clean teal water for swamp ponds and clean spawns (Cliffside Forest water, redrawn in our palette family)
SWAMP = [(28, 84, 96), (36, 108, 116), (50, 134, 136), (78, 160, 154), (128, 194, 178)]
ROCKH = [(96, 94, 88), (120, 116, 106), (146, 140, 126), (172, 164, 146), (198, 188, 164)]   # sunlit mountain top
LILY = [(40, 96, 52), (58, 122, 62), (84, 150, 74)]
PETAL = [(206, 128, 150), (232, 176, 190)]


def bay(w, h, ox=0, oy=0):
    return np.tile(BAYER, (h // 4 + 2, w // 4 + 2))[oy:oy + h, ox:ox + w]


def pick(pal, v, dith=1.0, b=None):
    pal = np.array(pal, np.float32)
    b = bay(v.shape[1], v.shape[0]) if b is None else b
    i = np.floor(np.clip(v, 0, 1) * (len(pal) - 1) + (b - 0.5) * dith + 0.5).astype(int)
    return pal[np.clip(i, 0, len(pal) - 1)]


def pn(cell, seed, size=T):
    """Value noise that wraps at `size`, so a tile has no seam against itself."""
    n = max(size // cell, 1)
    g = np.random.default_rng(seed).random((n, n)).astype(np.float32)
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    fy, fx = (yy + .5) / cell - .5, (xx + .5) / cell - .5
    y0, x0 = np.floor(fy).astype(int), np.floor(fx).astype(int)
    ty, tx = fy - y0, fx - x0
    ty, tx = ty * ty * (3 - 2 * ty), tx * tx * (3 - 2 * tx)
    y0, x0, y1, x1 = y0 % n, x0 % n, (y0 + 1) % n, (x0 + 1) % n
    return (g[y0, x0] * (1 - tx) + g[y0, x1] * tx) * (1 - ty) + (g[y1, x0] * (1 - tx) + g[y1, x1] * tx) * ty


def pna(nx, ny, seed, size=T):
    """Value noise with nx cells across and ny cells down, wrapping at `size`: long streaks when ny < nx."""
    g = np.random.default_rng(seed).random((max(ny, 1), max(nx, 1))).astype(np.float32)
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    fy, fx = (yy + .5) / (size / ny) - .5, (xx + .5) / (size / nx) - .5
    y0, x0 = np.floor(fy).astype(int), np.floor(fx).astype(int)
    ty, tx = fy - y0, fx - x0
    ty, tx = ty * ty * (3 - 2 * ty), tx * tx * (3 - 2 * tx)
    y0, x0, y1, x1 = y0 % ny, x0 % nx, (y0 + 1) % ny, (x0 + 1) % nx
    return (g[y0, x0] * (1 - tx) + g[y0, x1] * tx) * (1 - ty) + (g[y1, x0] * (1 - tx) + g[y1, x1] * tx) * ty


def rgba(rgb, a=255):
    out = np.zeros(rgb.shape[:2] + (4,), np.float32)
    out[..., :3] = rgb
    out[..., 3] = a
    return out


# ============================================================ sprite helper
class Spr:
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.a = np.zeros((h, w, 4), np.float32)

    def px(s, x, y, c, al=255):
        x, y = int(x), int(y)
        if 0 <= x < s.w and 0 <= y < s.h:
            s.a[y, x] = (c[0], c[1], c[2], al)

    def rect(s, x, y, w, h, c, al=255):
        for yy in range(int(y), int(y + h)):
            for xx in range(int(x), int(x + w)):
                s.px(xx, yy, c, al)

    def shadow(s, cx, cy, rx, ry, al=78):
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                dx, dy = (x + .5 - cx) / rx, (y + .5 - cy) / ry
                if dx * dx + dy * dy < 1 and 0 <= x < s.w and 0 <= y < s.h and s.a[y, x, 3] < al:
                    s.a[y, x] = (*SHADOW, al)

    def blob(s, cx, cy, rx, ry, pal, seed=0, noise=.18, light=(-.55, -.8), dark_rim=True):
        rr = np.random.default_rng(seed)
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                dx, dy = (x + .5 - cx) / rx, (y + .5 - cy) / ry
                d = dx * dx + dy * dy
                if d >= 1:
                    continue
                v = .55 + .4 * (dx * light[0] * -1 * -1 * 1 + dy * light[1] * -1 * -1) * -1 + .22 * (1 - math.sqrt(d)) + noise * (rr.random() - .5)
                if dark_rim and d > .72:
                    v -= .28
                i = int(np.clip(v * (len(pal) - 1) + (BAYER[y % 4, x % 4] - .5) * .8 + .5, 0, len(pal) - 1))
                s.px(x, y, pal[i])

    def line(s, x0, y0, x1, y1, c, al=255):
        n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
        for i in range(n + 1):
            t = i / max(n, 1)
            s.px(round(x0 + (x1 - x0) * t), round(y0 + (y1 - y0) * t), c, al)

    def paste(s, o, x, y):
        for yy in range(o.h):
            for xx in range(o.w):
                a = o.a[yy, xx, 3]
                if a > 0 and 0 <= x + xx < s.w and 0 <= y + yy < s.h:
                    s.a[y + yy, x + xx] = o.a[yy, xx]

    def img(s):
        return np.clip(s.a, 0, 255).astype(np.uint8)




def _in_poly(x, y, pts):
    inside = False
    j = len(pts) - 1
    for i in range(len(pts)):
        xi, yi = pts[i]; xj, yj = pts[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi + 1e-9) + xi:
            inside = not inside
        j = i
    return inside
