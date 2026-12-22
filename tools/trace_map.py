"""Reads Biscu's level design (docs/maps/map-reef-gulf.png) by colour and returns shapely polygons in IMAGE pixels.
Used by gen_island_map.py. Run alone to write an overlay picture for checking:  python tools/trace_map.py out.png"""
import os, sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops
from shapely.geometry import Polygon, box
from shapely.ops import unary_union

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PNG = os.path.join(ROOT, "docs", "maps", "map-reef-gulf.png")
FRAME = (41, 81, 1180, 1007)      # the drawn sea inside the grid

# Things printed or drawn ON the sea that must not become land (label boxes, names, ship, sharks, bubbles)
SEA_JUNK = [(80, 308, 172, 336), (150, 338, 210, 380), (955, 93, 1125, 113), (1110, 136, 1172, 151), (998, 150, 1030, 164),
            (1055, 182, 1090, 197), (1076, 202, 1108, 217), (1083, 223, 1146, 237), (1062, 292, 1096, 307), (1100, 312, 1128, 325),
            (1066, 370, 1100, 384), (1104, 415, 1132, 428), (72, 455, 160, 470), (88, 470, 145, 486), (92, 431, 150, 447),
            (170, 636, 258, 652), (150, 665, 226, 684), (72, 894, 135, 910), (128, 866, 215, 881), (103, 944, 217, 962),
            (270, 930, 325, 946), (280, 946, 315, 962), (505, 955, 612, 973), (775, 690, 855, 710), (750, 714, 843, 730),
            (727, 708, 750, 738), (840, 704, 866, 728), (918, 746, 942, 772), (970, 810, 1070, 876), (1050, 937, 1108, 950),
            (940, 846, 990, 860), (1090, 628, 1166, 643), (1092, 677, 1153, 692), (1020, 858, 1052, 875)]
# fountains (sea stacks spraying water) are scenery in the water
SEA_SPOUTS = [(720, 128), (777, 101), (885, 101), (797, 192), (1093, 135), (1002, 260), (1050, 247), (1060, 330)]


def mask_from(im, test):
    w, h = im.size
    out = Image.new("L", (w, h), 0)
    src, dst = im.load(), out.load()
    for y in range(FRAME[1], FRAME[3]):
        for x in range(FRAME[0], FRAME[2]):
            if test(*src[x, y]):
                dst[x, y] = 255
    return out


def open_(m, k):
    return m.filter(ImageFilter.MinFilter(k)).filter(ImageFilter.MaxFilter(k))


def close_(m, k):
    return m.filter(ImageFilter.MaxFilter(k)).filter(ImageFilter.MinFilter(k))


def polys(m, min_area, holes=False, smooth=1.3):
    """Mask -> list of shapely polygons (run-length boxes merged)."""
    w, h = m.size
    px = m.load()
    rows = []
    for y in range(h):
        x = 0
        while x < w:
            if px[x, y]:
                a = x
                while x < w and px[x, y]:
                    x += 1
                rows.append(box(a, y, x, y + 1.02))
            x += 1
    u = unary_union(rows)
    gs = [u] if u.geom_type == "Polygon" else list(getattr(u, "geoms", []))
    out = []
    for g in gs:
        g = g if holes else Polygon(g.exterior)
        if g.area < min_area:
            continue
        g = g.simplify(smooth).buffer(1.2, join_style="round").buffer(-1.2)
        if g.geom_type == "Polygon":
            out.append(g)
    return sorted(out, key=lambda p: -p.area)


def is_water(r, g, b):
    return b > r + 18 and b > 185 and g > 160      # not the purple spawn discs or the dark blue icons


def is_fresh(r, g, b):
    return r < 122 and b > 195 and g > 150


def trace():
    im = Image.open(PNG).convert("RGB")
    water = mask_from(im, is_water)
    fresh = mask_from(im, is_fresh)
    sea = ImageChops.subtract(water, fresh)
    d = ImageDraw.Draw(sea)
    for r in SEA_JUNK:
        d.rectangle(r, fill=255)
    for x, y in SEA_SPOUTS:
        d.ellipse((x - 14, y - 18, x + 14, y + 16), fill=255)
    land = Image.new("L", im.size, 0)
    ImageDraw.Draw(land).rectangle((FRAME[0], FRAME[1], FRAME[2] - 1, FRAME[3] - 1), fill=255)
    land = ImageChops.subtract(land, sea)
    land = open_(land, 3)
    lake = open_(fresh, 17)        # the rivers are thinner than 17 px: only the lake survives
    beach = close_(open_(mask_from(im, lambda r, g, b: r > 240 and 185 < g < 236 and b < 180), 3), 11)
    ridge = open_(close_(mask_from(im, lambda r, g, b: 85 < r < 200 and abs(r - g) <= 12 and abs(g - b) <= 14 and b <= g + 10), 3), 7)
    return dict(land=polys(land, 260), lake=polys(lake, 3000), beach=polys(beach, 120), ridge=polys(ridge, 700))


if __name__ == "__main__":
    t = trace()
    im = Image.open(PNG).convert("RGB")
    d = ImageDraw.Draw(im, "RGBA")
    col = dict(land=(255, 0, 0), lake=(0, 0, 255), beach=(255, 140, 0), ridge=(0, 0, 0))
    for k, ps in t.items():
        print(k, len(ps), [int(p.area) for p in ps[:6]])
        for p in ps:
            d.line(list(p.exterior.coords), fill=col[k] + (255,), width=2)
            if k in ("ridge", "lake"):
                d.polygon(list(p.exterior.coords), fill=col[k] + (90,))
    im.resize((im.width * 2, im.height * 2), Image.LANCZOS).save(sys.argv[1])
