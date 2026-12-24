"""Stand-in pictures for the animal things that have no art yet (docs/art-list.md): the snare, and the small things
made from feathers and claws. Run tools/gen_animal_standins.py. Overwrites those files, so don't run it over art
that was drawn by hand."""
from PIL import Image, ImageDraw
from gen_ui_art import CLEAR, art, blueprint, corner, h, only, rim, save

WOOD, WOOD_LT, ROPE, ROPE_LT, INK = h("5a3b24"), h("8a623c"), h("b0925c"), h("d8bd86"), h("241811")
RED, RED_LT, STEEL = h("a32929"), h("d0533f"), h("dbd3bc")


def snips():
    im = Image.new("RGBA", (16, 16), CLEAR)
    d = ImageDraw.Draw(im)
    d.line((3, 2, 9, 9), fill=RED, width=2)     # two claw blades
    d.line((12, 2, 6, 9), fill=RED_LT, width=2)
    d.line((9, 10, 11, 14), fill=ROPE, width=2)
    d.line((6, 10, 4, 14), fill=ROPE_LT, width=2)
    d.rectangle((7, 8, 8, 9), fill=INK)
    return im


def hook_rod():
    im = art("items/fishing_rod").copy()
    d = ImageDraw.Draw(im)
    d.line((12, 10, 12, 13), fill=RED)          # a claw for a hook
    d.line((12, 13, 14, 13), fill=RED)
    d.point((14, 12), fill=RED_LT)
    return im


def feather_pen():
    im = Image.new("RGBA", (16, 16), CLEAR)
    d = ImageDraw.Draw(im)
    d.line((3, 13, 12, 3), fill=h("cfd3cc"))
    for i in range(5):                          # the vane
        d.line((8 + i, 8 - i, 8 + i + 2, 8 - i + 1), fill=h("f4f4ee"))
        d.line((8 + i, 8 - i, 8 + i - 1, 8 - i - 2), fill=h("dfe3da"))
    d.point((2, 14), fill=INK)
    d.point((3, 13), fill=INK)
    return im


def red_pen():
    im = art("items/pen_charcoal").copy()
    black = {h(c)[:3] for c in ("242834", "485061", "62655f")}
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            if px[x, y][3] and px[x, y][:3] in black:
                px[x, y] = RED if sum(px[x, y][:3]) < 240 else RED_LT
    return im


def snare(sprung, rope=True, stake=True):
    """20 x 14: a stake in the ground and a loop of rope lying by it."""
    im = Image.new("RGBA", (20, 14), CLEAR)
    d = ImageDraw.Draw(im)
    if rope:
        if sprung:
            d.line((4, 3, 10, 9), fill=ROPE)
            d.ellipse((9, 7, 13, 11), outline=ROPE_LT)
        else:
            d.ellipse((5, 6, 18, 12), outline=ROPE)
            d.arc((5, 6, 18, 12), 200, 320, fill=ROPE_LT)
            d.line((4, 3, 7, 7), fill=ROPE)
    if stake:
        d.rectangle((2, 2, 4, 11), fill=WOOD, outline=INK)
        d.line((3, 3, 3, 9), fill=WOOD_LT)
    return im


def main():
    for name, im in (("snips", snips()), ("hook_rod", hook_rod()), ("pen_quill", feather_pen()), ("pen_red", red_pen())):
        save("items", name, im, 1)
    save("builds", "snare", snare(False), 1)
    save("builds", "snare_sprung", snare(True), 1)
    save("builds", "snare_outline", rim(snare(False)), 1)
    save("builds", "snare_part_rope_1", snare(False, stake=False), 1)
    save("builds", "snare_part_branch_1", snare(False, rope=False), 1)
    feather = h("f4f4ee")
    blueprint("quill_pen", "items/pen_quill", [("feather_white", art("items/pen_quill")), ("charcoal", corner("materials/charcoal"))])
    blueprint("rod_lure", "items/fishing_rod", [("fishing_rod", art("items/fishing_rod")), ("feather_white", corner("materials/feather_white"))])
    blueprint("snips", "items/snips", [("red_claw", only(art("items/snips"), lambda c: c[:3] in (RED[:3], RED_LT[:3]))),
                                       ("fibre", only(art("items/snips"), lambda c: c[:3] not in (RED[:3], RED_LT[:3])))])
    blueprint("hook_rod", "items/hook_rod", [("fishing_rod", art("items/fishing_rod")), ("red_claw", corner("materials/red_claw"))])
    blueprint("pen_red", "items/pen_red", [("pen", art("items/pen")), ("red_claw", corner("materials/red_claw"))])


if __name__ == "__main__":
    main()
