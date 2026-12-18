#!/usr/bin/env python3
"""Paints the island art kit: reusable map pieces for building the big island.

Run from the project folder:  python tools/gen_art_kit.py     (or tools/build_art_kit.py for the whole chain)
Needs Python 3 with numpy and Pillow. Same palette (tools/art_palette.py) and pixel scale as gen_island_art.py:
one art pixel = 2 world units, one tile = 16 art pixels = 32 world units.

Modules: kit_common (palettes, canvas), kit_terrain (ground, water, blends), kit_plants (palms, trees, fruit),
kit_rocks (rocks, waterfall, bridge, ford, islet), kit_props (wreck, fire, effects, small pieces).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit_common import *
from kit_terrain import *
from kit_plants import *
from kit_rocks import *
from kit_props import *

FRAME_TIME = 0.45        # seconds a water frame is shown: 8 frames = a calm 3.6 s loop


def save_png(arr, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA").save(path)


def build_props():
    props = []          # (name, category, frames, anchor, fps, flags)

    def add(name, cat, frames, anchor, fps=0, flags=""):
        props.append((name, cat, frames if isinstance(frames, list) else [frames], anchor, fps, flags))

    # palms: three sizes, two leans each, five wind-sway frames (the game plays them in gusts only)
    for size, H, lean in (("s", 44, 5), ("m", 72, 9), ("l", 108, 12)):
        for v, sgn in (("a", 1), ("b", -1)):
            sp, an = palm_big(H, lean * sgn, H + (3 if v == "a" else 11), fronds=10 if H < 60 else 12)
            add("palm_%s_%s" % (size, v), "plants", sway_frames(sp, an, H, max(2.0, H / 20)), an, 0, "sway")
    for i, (H, pal) in enumerate([(64, 0), (64, 1), (64, 2), (64, 0), (88, 0), (88, 1), (88, 2)]):
        t, an = broadleaf(H, 30 + i * 5, pal)
        add("tree_%s_%d" % ("m" if H < 80 else "l", i), "plants", t, an)
    add("bush", "plants", bush_fruit(0, -1, 3), (14, 19))
    for k, nm in enumerate(("red", "blue", "purple", "gold")):
        for lv, ln in ((2, "full"), (1, "half"), (0, "empty")):
            add("berry_bush_%s_%s" % (nm, ln), "plants", bush_fruit(k, lv, 11 + k), (14, 19))
    for nm in ("coconut", "coconut_open", "banana", "mango", "berries", "papaya"):
        add("fruit_" + nm, "plants", fruit(nm), (6, 10))
    add("banana_plant", "plants", banana_plant(), (24, 48))
    for i in range(3):
        add("fern_" + "abc"[i], "plants", fern(i + 1, 6 + i), (14, 19))
        add("reeds_" + "abc"[i], "plants", reeds(i + 4), (10, 31))
    add("flowers_pink", "plants", flowers(3, [(206, 128, 150), (232, 176, 190)]), (9, 12))
    add("flowers_yellow", "plants", flowers(4, [(206, 172, 70), (238, 214, 120)]), (9, 12))
    add("flowers_blue", "plants", flowers(5, [(92, 110, 176), (150, 170, 220)]), (9, 12))
    add("tuft_a", "plants", grass_tuft(1), (7, 11)); add("tuft_b", "plants", grass_tuft(2), (7, 11))
    add("islet_tree", "plants", islet_tree(), (64, 100))

    # rocks: 14 single shapes, each lit from its own side, plus spires, clusters, crab rock, cairn
    shapes = [(14, 11, 0), (18, 13, 1), (22, 14, 2), (26, 18, 3), (30, 20, 0), (36, 24, 1), (44, 30, 2), (52, 34, 0),
              (16, 16, 3), (24, 12, 1), (32, 14, 3), (20, 20, 0), (40, 18, 2), (28, 26, 1)]
    for i, (w, h, t) in enumerate(shapes):
        r, an = rock_shape(w, h, 10 + i * 3, t, moss=(i % 4 == 2))
        add("rock_%02d" % (i + 1), "rocks", r, an)
    for i, (w, h, t) in enumerate([(16, 38, 0), (20, 50, 3), (14, 30, 1)]):
        r, an = rock_shape(w, h, 200 + i, t, spire=True)
        add("rock_spire_%s" % "abc"[i], "rocks", r, an)
    for size, (w, h, n) in (("s", (44, 30, 3)), ("m", (72, 44, 5)), ("l", (104, 62, 8))):
        for v in "ab":
            add("rock_cluster_%s_%s" % (size, v), "rocks", rock_cluster(w, h, ord(v) * 3 + w, n, 0 if v == "a" else 1), (w // 2, h - 4))
    cr = []
    for f in range(2):
        s, an = rock_shape(26, 17, 24, 0)
        crab(s, 15 + f, 12, f)
        cr.append(s)
    add("crab_rock", "rocks", cr, an, 2)
    add("cairn", "rocks", cairn(), (8, 20))
    add("spring", "water", [spring_frame(f) for f in range(PF)], (12, 12), 2.2)
    add("spring_dry", "depleted", spring_frame(0, True), (12, 12))
    add("rain_pool", "water", [pool_frame(f) for f in range(PF)], (12, 9), 2.2)
    add("fishing_spot", "water", [fishing_frame(f) for f in range(PF)], (8, 8), 2.2)
    add("waterfall_5", "water", [waterfall_big(5, f, 7) for f in range(NF)], (46, 100), 2.2)
    add("waterfall_8", "water", [waterfall_big(8, f, 9) for f in range(NF)], (70, 100), 2.2)
    add("bridge_log_wide", "water", log_bridge_wide(96), (58, 24))
    add("ford_wide", "water", [ford_wide(96, f) for f in range(NF)], (48, 28), 2.2)

    add("plane_cockpit", "wreck", plane_piece("cockpit"), (17, 24))
    add("plane_fuselage", "wreck", plane_piece("fuselage"), (32, 22))
    add("plane_tail", "wreck", plane_piece("tail"), (20, 28))
    add("plane_engine", "wreck", plane_piece("engine"), (13, 21))
    add("plane_wing", "wreck", plane_piece("wing"), (30, 26))
    add("plane_wing_r", "wreck", plane_piece("wing", True), (30, 26))
    add("luggage_bag", "wreck", plane_piece("bag"), (8, 11))
    add("rain", "effects", [rain_frame(f) for f in range(PF)], (0, 0), 12)
    add("campfire", "effects", [campfire_frame(f) for f in range(PF)], (10, 14), 8)
    add("smoke", "effects", [smoke_frame(f) for f in range(6)], (8, 30), 5)
    add("puff_footstep", "effects", [puff_frame(f, "foot") for f in range(PF)], (7, 9), 10)
    add("puff_splash", "effects", [puff_frame(f, "splash") for f in range(PF)], (7, 10), 10)
    add("depleted_patch", "depleted", depleted_piece("patch"), (8, 8))
    add("depleted_rubble", "depleted", depleted_piece("rubble"), (8, 10))
    add("depleted_stump", "depleted", depleted_piece("stump"), (8, 12))
    return props


def main():
    # ---- terrain atlas: each tile owns a slot of NF frames side by side, 8 slots a row
    tiles = []          # (frames list of RGBA, tl, tr, br, bl, centre, probability)
    for t in range(len(TERRAIN_NAMES)):
        n = VARIANTS[t]
        for var in range(n):
            frames = [rgba(water_frame(t, var, f)) for f in range(NF)] if t in WATERS else [rgba(ground_tile(t, var))]
            tiles.append((frames, t, t, t, t, t, 1.0 / n))
    for a, b, style in PAIRS:
        for mask in range(1, 15):
            corners = [b if (mask >> i) & 1 else a for i in range(4)]   # TL TR BR BL
            animated = a in WATERS or b in WATERS
            frames = [rgba(blend_tile(a, b, mask, f, style)) for f in range(NF)] if animated else [rgba(blend_tile(a, b, mask, 0, style))]
            nb = bin(mask).count("1")
            center = b if nb > 2 else a if nb < 2 else (a if a in WATERS or a < b else b)
            tiles.append((frames, corners[0], corners[1], corners[2], corners[3], center, 1.0))
    SLOTS = 8
    rows = (len(tiles) + SLOTS - 1) // SLOTS
    atlas = np.zeros((rows * T, SLOTS * NF * T, 4), np.float32)
    terr_table = []
    for i, (frames, tl, tr, br, bl, center, prob) in enumerate(tiles):
        cx, cy = (i % SLOTS) * NF, i // SLOTS
        for f, fr in enumerate(frames):
            atlas[cy * T:(cy + 1) * T, (cx + f) * T:(cx + f + 1) * T] = fr
        terr_table.append((cx, cy, len(frames), tl, tr, br, bl, center, prob))
    save_png(atlas, os.path.join(ROOT, "art/kit/terrain.png"))
    print("terrain tiles:", len(tiles), "atlas", atlas.shape[1], "x", atlas.shape[0])

    props = build_props()
    SHEET_W = 1536
    x = y = rowh = 0
    place = []
    for name, cat, frames, anchor, fps, flags in props:
        w, h = frames[0].w, frames[0].h
        tw = w * len(frames)
        if x + tw > SHEET_W:
            x, y, rowh = 0, y + rowh + 1, 0
        place.append((x, y))
        x += tw + 1
        rowh = max(rowh, h)
    sheet = np.zeros((y + rowh + 1, SHEET_W, 4), np.float32)
    for (name, cat, frames, anchor, fps, flags), (px, py) in zip(props, place):
        for f, s in enumerate(frames):
            sheet[py:py + s.h, px + f * s.w:px + (f + 1) * s.w] = s.a
    save_png(sheet, os.path.join(ROOT, "art/kit/props.png"))
    print("props:", len(props), "sheet", sheet.shape[1], "x", sheet.shape[0])

    out = ["extends RefCounted", "## Made by tools/gen_art_kit.py. Do not edit by hand: change the script and run it again.", "",
           "const TILE := 16                 # art pixels per tile (one art pixel = 2 world units)",
           "const FRAMES := %d               # frames of an animated water tile" % NF,
           "const FRAME_TIME := %.2f         # seconds per water frame: a slow, calm loop" % FRAME_TIME,
           "const TERRAIN_NAMES := %s" % repr(TERRAIN_NAMES),
           "const TERRAIN_COLORS := [%s]" % ", ".join("Color8(%d, %d, %d)" % c for c in TERRAIN_COLORS), "",
           "# terrain tiles: [atlas column, atlas row, frames, TL, TR, BR, BL corner terrain, centre terrain, probability]",
           "const TERRAIN_TILES := ["]
    for e in terr_table:
        out.append("\t[%d, %d, %d, %d, %d, %d, %d, %d, %.3f]," % e)
    out += ["]", "", "# props (props.png): name -> frame rect (first frame), frame count, anchor (base point in the frame), fps, category, sway", "const PROPS := {"]
    for (name, cat, frames, anchor, fps, flags), (px, py) in zip(props, place):
        out.append('\t"%s": {"rect": Rect2i(%d, %d, %d, %d), "frames": %d, "anchor": Vector2(%d, %d), "fps": %.1f, "cat": "%s", "sway": %s},'
                   % (name, px, py, frames[0].w, frames[0].h, len(frames), anchor[0], anchor[1], fps, cat, "true" if flags == "sway" else "false"))
    out.append("}")
    with open(os.path.join(ROOT, "scripts/kit_data.gd"), "w", newline="\n") as fh:
        fh.write("\n".join(out) + "\n")

    make_preview(tiles, props)
    print("wrote art/kit/, scripts/kit_data.gd, art/kit-preview.png")


# ============================================================ preview sheet
def make_preview(tiles, props):
    font = ImageFont.load_default()
    W = 1800
    cells = []     # (title, section, image RGBA PIL, scale)

    def im(a):
        return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")
    i = 0
    for t in range(len(TERRAIN_NAMES)):
        for var in range(VARIANTS[t]):
            cells.append((TERRAIN_NAMES[t] if var == 0 else "", "GROUND AND WATER: every variant (water shows frame 0 of 8; it animates slowly, one frame every %.2f s)" % FRAME_TIME, im(tiles[i][0][0]), 3))
            i += 1
    for t in WATERS:                                    # the 8 frames of one water tile, to judge the motion
        for f in range(NF):
            cells.append((("%s frames" % TERRAIN_NAMES[t]) if f == 0 else "", "WATER MOTION: the 8 frames of one tile, left to right", im(rgba(water_frame(t, 0, f))), 3))
    base = i
    for pi, (a, b, style) in enumerate(PAIRS):
        for mask in range(1, 15):
            cells.append((("%s>%s" % (TERRAIN_NAMES[a][:5], TERRAIN_NAMES[b][:5])) if mask == 1 else "",
                          "EDGE BLENDS: 14 corner tiles per neighbouring pair (45 degree chamfers, trapezoids and cones)", im(tiles[base + pi * 14 + mask - 1][0][0]), 3))
    cats = {"plants": "PLANTS, TREES, FRUIT (palms show their 5 wind-sway frames)", "rocks": "ROCKS: shapes, spires, clusters", "water": "WATER FEATURES: waterfalls, bridge, ford, springs, pools",
            "wreck": "WRECK AND LOOT", "effects": "EFFECTS (rain shows frame 1)", "depleted": "DEPLETED LOOKS"}
    for name, cat, frames, anchor, fps, flags in props:
        a = np.concatenate([fr.img() for fr in (frames[:5] if flags == "sway" or len(frames) <= 8 else frames[:6])], axis=1) if name != "rain" else frames[0].img()
        w = a.shape[1]
        sc = 3 if w <= 90 else 2 if w <= 260 else 1
        if name.startswith("waterfall"):
            a, sc = frames[0].img(), 2
            name += " (frame 1 of 8)"
        cells.append((name + (" x%d" % len(frames) if len(frames) > 1 and "waterfall" not in name else ""), cats[cat], im(a), sc))
    sections = []
    for title, sec, img, sc in cells:
        if not sections or sections[-1][0] != sec:
            sections.append((sec, []))
        sections[-1][1].append((title, img, sc))
    pad, lab = 8, 14
    y = 8
    placed = []
    for sec, items in sections:
        placed.append(("H", sec, 8, y))
        y += 22
        x, rowh = 8, 0
        for title, img, sc in items:
            w, h = img.width * sc, img.height * sc
            cw = max(w, 12 * 5 if title else w)
            if x + cw > W - 8:
                x, y, rowh = 8, y + rowh + lab + pad, 0
            placed.append(("I", (title, img, sc), x, y))
            x += cw + pad
            rowh = max(rowh, h)
        y += rowh + lab + pad + 8
    sheet = Image.new("RGBA", (W, y + 8), (58, 66, 62, 255))
    d = ImageDraw.Draw(sheet)
    for kind, payload, x, yy in placed:
        if kind == "H":
            d.text((x, yy), payload, fill=(236, 226, 190), font=font)
        else:
            title, img, sc = payload
            big = img.resize((img.width * sc, img.height * sc), Image.NEAREST)
            d.rectangle([x - 1, yy - 1, x + big.width, yy + big.height], fill=(84, 96, 90))
            sheet.alpha_composite(big, (x, yy))
            d.text((x, yy + big.height + 2), title, fill=(210, 214, 200), font=font)
    sheet.convert("RGB").save(os.path.join(ROOT, "art/kit-preview.png"))


if __name__ == "__main__":
    main()
