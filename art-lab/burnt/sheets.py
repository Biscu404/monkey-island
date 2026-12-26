"""Labelled sheet, game-size scene and grey copy. Run: python -I sheets.py <survivor.png> <art dir of the game>"""
import sys, random, os
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
SURV, ART = sys.argv[1], sys.argv[2]
GROUND = (0x7a, 0x7c, 0x56, 255)


def load(name):
    return Image.open(os.path.join(HERE, name + ".png")).convert("RGBA")


def game(rel):
    return Image.open(os.path.join(ART, rel)).convert("RGBA")


def big(im, k):
    return im.resize((im.width * k, im.height * k), Image.NEAREST)


def survivor():
    # the reference picture is the man at 10x; back to his own pixels, then 2x as in the game
    s = Image.open(SURV).convert("RGBA")
    px = s.load()
    for y in range(s.height):
        for x in range(s.width):
            if px[x, y][:3] > (245, 245, 245) and min(px[x, y][:3]) > 245:
                px[x, y] = (0, 0, 0, 0)
    s = s.crop((40, 130, 130, 410))
    s = s.crop(s.getbbox())
    s = s.resize((round(s.width / 10), round(s.height / 10)), Image.NEAREST)
    return big(s, 2)


def noisy_ground(w, h, seed):
    r = random.Random(seed)
    im = Image.new("RGBA", (w // 3 + 1, h // 3 + 1), GROUND)
    d = ImageDraw.Draw(im)
    for _ in range(w * h // 2600):
        x, y = r.randrange(im.width), r.randrange(im.height)
        c = r.choice([(0x72, 0x74, 0x50), (0x83, 0x84, 0x5d), (0x85, 0x78, 0x55)])
        d.line([(x, y), (x + r.randrange(1, 4), y)], fill=c)
    return big(im, 3).crop((0, 0, w, h))


def paste(canvas, im, x, y, k):
    """x, y is the bottom middle on the 1920x1080 screen."""
    b = big(im, k)
    canvas.alpha_composite(b, (int(x - b.width / 2), int(y - b.height)), ) if x - b.width / 2 >= 0 and y - b.height >= 0 else \
        canvas.paste(b, (int(x - b.width / 2), int(y - b.height)), b)


def scene():
    W, H = 1920, 1080
    s = noisy_ground(W, H, 7)
    man = survivor()
    # flat things: burnt ground as three layers (all rims, then all ash, then all middles)
    spots = [("burnt_ground_1", 330, 520), ("burnt_ground_2", 560, 640), ("burnt_ground_3", 120, 620),
             ("burnt_ground_1", 1560, 420), ("burnt_ground_2", 1330, 330), ("burnt_ground_3", 1760, 530),
             ("burnt_ground_1", 1180, 1010), ("burnt_ground_2", 1450, 1070), ("burnt_ground_3", 800, 330)]
    for layer in ("_rim", "_ash", "_core"):
        for n, x, y in spots:
            paste(s, load(n + layer), x, y, 3)
    # the scar: start, four middles, end, in one line
    x = 60
    for n in ["crash_scar_start"] + ["crash_scar_mid"] * 2 + ["crash_scar_end"]:
        im = big(load(n), 3)
        s.paste(im, (x, 660), im)
        x += im.width
    things = []  # (name or image, x, y, scale)

    def add(n, x, y, k=3):
        things.append((y, load(n) if isinstance(n, str) else n, x, k))

    add("charred_tree_big_1", 250, 450); add("charred_tree_medium_1", 560, 320); add("charred_tree_small_1", 700, 380)
    add("charred_tree_small_2", 80, 540); add("charred_tree_medium_2", 1780, 380); add("charred_tree_small_1", 1610, 250)
    add("charred_tree_medium_1", 1250, 250); add("charred_tree_big_c", 1880, 1075); add("charred_tree_small_2", 930, 250)
    add("snapped_trunk_2", 700, 560); add("snapped_trunk_1", 1240, 1000); add("burnt_log_2", 300, 960)
    add("burnt_log_1", 1520, 250); add("burnt_stump_1", 500, 500); add("burnt_stump_2", 130, 900)
    add("burnt_stump_1", 1700, 640)
    # wreck (FINE, 2x)
    add("wreck_wing_torn_1", 560, 1050, 2)
    add("wreck_engine_buried_1", 1180, 640, 2)
    add("wreck_prop_bent_1", 1560, 930, 2)
    add("wreck_cables_1", 1340, 620, 2); add("wreck_cables_2", 800, 940, 2)
    for n, x, y in [("body", 1600, 790), ("tail", 1470, 660), ("cockpit", 1730, 880)]:
        add(game("wreck/A_island_hopper/%s.png" % n), x, y, 2)
    for n, x, y in [("scraps", 960, 610), ("suitcase_open", 1080, 880)]:
        add(game("debris/%s.png" % n), x, y, 2)
    # grass in patches, not confetti
    r = random.Random(3)
    for cx, cy, n in [(180, 500, 14), (640, 440, 10), (880, 1010, 14), (1420, 250, 12), (1680, 1000, 8), (440, 900, 8)]:
        for _ in range(n):
            add("burnt_grass_%d" % r.choice([1, 1, 2, 2, 3]), cx + r.randrange(-110, 110), cy + r.randrange(-45, 45))
    for x, y in [(420, 420), (770, 490), (1380, 420), (210, 1010), (1010, 1040), (1620, 370)]:
        add("burnt_bush_1", x, y)
    things.append((900, man, 900, 1))
    things.append((470, man, 390, 1))
    for y, im, x, k in sorted(things, key=lambda t: t[0]):
        b = big(im, k)
        s.paste(b, (int(x - b.width / 2), int(y - b.height)), b)
    s.save(os.path.join(HERE, "scene.png"))
    s.convert("L").save(os.path.join(HERE, "scene_grey.png"))


def sheet():
    font = ImageFont.truetype("arial.ttf", 18)
    rows = [
        ("1  Charred trees, small and medium", ["charred_tree_small_1", "charred_tree_small_2", "charred_tree_medium_1", "charred_tree_medium_2"], 3),
        ("1  The big charred tree: A, B, C", ["charred_tree_big_a", "charred_tree_big_b", "charred_tree_big_c"], 3),
        ("2  Snapped trunks", ["snapped_trunk_1", "snapped_trunk_2"], 3),
        ("3  Burnt logs and stumps", ["burnt_log_1", "burnt_log_2", "burnt_stump_1", "burnt_stump_2"], 3),
        ("4  Burnt ground", ["burnt_ground_1", "burnt_ground_2", "burnt_ground_3"], 3),
        ("5  Burnt grass and bush", ["burnt_grass_1", "burnt_grass_2", "burnt_grass_3", "burnt_bush_1"], 3),
        ("7  Crash scar: start, middle, end", ["crash_scar_start", "crash_scar_mid", "crash_scar_end"], 3),
        ("8  Torn wing: A, B, C", ["wreck_wing_torn_a", "wreck_wing_torn_b", "wreck_wing_torn_c"], 2),
        ("8  Engine, propeller, cables", ["wreck_engine_buried_1", "wreck_prop_bent_1", "wreck_cables_1", "wreck_cables_2"], 2),
    ]
    man = survivor()
    W = 1600
    out = Image.new("RGBA", (W, 4000), GROUND)
    d = ImageDraw.Draw(out)
    y = 10
    for title, names, k in rows:
        d.text((12, y), title, fill=(20, 16, 12), font=font)
        y += 28
        ims = [big(load(n), k) for n in names]
        x, rh, line = 90, max(i.height for i in ims + [man]), []
        out.alpha_composite(man, (20, y + rh - man.height))
        for n, im in zip(names, ims):
            if x + im.width > W - 10:
                x, y = 90, y + rh + 28
                rh = im.height
            out.alpha_composite(im, (x, y + rh - im.height))
            d.text((x, y + rh + 3), n, fill=(20, 16, 12), font=font)
            x += max(im.width, int(d.textlength(n, font=font))) + 30
        y += rh + 40
    out.crop((0, 0, W, y)).save(os.path.join(HERE, "sheet.png"))


scene()
sheet()
