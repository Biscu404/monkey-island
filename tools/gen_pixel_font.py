"""The game's own bold pixel lettering (no downloaded font): tools/gen_pixel_font.py
Writes art/ui/font.png (white letters), art/ui/font_edge.png (the same with a dark edge) and
scripts/pix_data.gd (where each letter is). One font pixel is two screen units in the game, like the art.
Capitals are 8 pixels tall, small letters 6, stems are 2 wide."""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HIGH = 13          # rows in a letter's box: 2 for accents, 8 capital, 3 below the line
CAP, LOW = 2, 4    # the row a capital and a small letter start on
EDGE = (36, 24, 17, 255)

# letter: (first row, its rows from there, '#' = ink)
G = {}


def put(ch, top, rows):
    G[ch] = (top, rows.split())


put("A", CAP, "..##.. ..##.. .####. .#..#. ##..## ###### ##..## ##..##")
put("B", CAP, "####. ##.## ##.## ####. ##.## ##.## ##.## ####.")
put("C", CAP, ".#### ##..# ##... ##... ##... ##... ##..# .####")
put("D", CAP, "####.. ##.##. ##..## ##..## ##..## ##..## ##.##. ####..")
put("E", CAP, "##### ##... ##... ####. ##... ##... ##... #####")
put("F", CAP, "##### ##... ##... ####. ##... ##... ##... ##...")
put("G", CAP, ".#### ##..# ##... ##... ##.## ##..# ##..# .####")
put("H", CAP, "##..## ##..## ##..## ###### ##..## ##..## ##..## ##..##")
put("I", CAP, "#### .##. .##. .##. .##. .##. .##. ####")
put("J", CAP, ".### ..## ..## ..## ..## ..## ..## ###.")
put("K", CAP, "##..# ##.## ####. ###.. ###.. ####. ##.## ##..#")
put("L", CAP, "##... ##... ##... ##... ##... ##... ##... #####")
put("M", CAP, "##...## ###.### ####### ##.#.## ##...## ##...## ##...## ##...##")
put("N", CAP, "##..## ###.## ###.## ###### ##.### ##.### ##..## ##..##")
put("O", CAP, ".####. ##..## ##..## ##..## ##..## ##..## ##..## .####.")
put("P", CAP, "####. ##.## ##.## ##.## ####. ##... ##... ##...")
put("Q", CAP, ".####. ##..## ##..## ##..## ##..## ##.### ##..#. .###.#")
put("R", CAP, "####. ##.## ##.## ##.## ####. ###.. ##.## ##.##")
put("S", CAP, ".#### ##..# ##... .###. ..### ...## #..## ####.")
put("T", CAP, "###### ..##.. ..##.. ..##.. ..##.. ..##.. ..##.. ..##..")
put("U", CAP, "##..## ##..## ##..## ##..## ##..## ##..## ##..## .####.")
put("V", CAP, "##..## ##..## ##..## .#..#. .####. .####. ..##.. ..##..")
put("W", CAP, "##...## ##...## ##...## ##.#.## ##.#.## ####### .##.##. .##.##.")
put("X", CAP, "##..## ##..## .####. ..##.. ..##.. .####. ##..## ##..##")
put("Y", CAP, "##..## ##..## .####. .####. ..##.. ..##.. ..##.. ..##..")
put("Z", CAP, "##### ...## ..##. ..##. .##.. .##.. ##... #####")

put("a", LOW, ".###. ...## .#### ##.## ##.## .####")
put("b", CAP, "##... ##... ####. ##.## ##.## ##.## ##.## ####.")
put("c", LOW, ".### ##.. ##.. ##.. ##.. .###")
put("d", CAP, "...## ...## .#### ##.## ##.## ##.## ##.## .####")
put("e", LOW, ".###. ##.## ##### ##... ##... .####")
put("f", CAP, ".### ##.. #### ##.. ##.. ##.. ##.. ##..")
put("g", LOW, ".#### ##.## ##.## ##.## ##.## .#### ...## #..## .###.")
put("h", CAP, "##... ##... ####. ##.## ##.## ##.## ##.## ##.##")
put("i", CAP, "## .. ## ## ## ## ## ##")
put("j", CAP, ".## ... .## .## .## .## .## .## .## .## ##.")
put("k", CAP, "##... ##... ##.## ####. ###.. ###.. ####. ##.##")
put("l", CAP, "## ## ## ## ## ## ## ##")
put("m", LOW, "#######. ##.##.## ##.##.## ##.##.## ##.##.## ##.##.##")
put("n", LOW, "####. ##.## ##.## ##.## ##.## ##.##")
put("o", LOW, ".###. ##.## ##.## ##.## ##.## .###.")
put("p", LOW, "####. ##.## ##.## ##.## ##.## ####. ##... ##... ##...")
put("q", LOW, ".#### ##.## ##.## ##.## ##.## .#### ...## ...## ...##")
put("r", LOW, "#### ###. ##.. ##.. ##.. ##..")
put("s", LOW, ".### ##.. ###. .### ..## ###.")
put("t", CAP + 1, "##.. ##.. #### ##.. ##.. ##.. .###")
put("u", LOW, "##.## ##.## ##.## ##.## ##.## .####")
put("v", LOW, "##.## ##.## ##.## .###. .###. ..#..")
put("w", LOW, "##.##.## ##.##.## ##.##.## ##.##.## .######. .##..##.")
put("x", LOW, "##.## ##.## .###. .###. ##.## ##.##")
put("y", LOW, "##.## ##.## ##.## ##.## .###. .###. ..##. .##.. .##..")
put("z", LOW, "#### ..## .##. .##. ##.. ####")

put("0", CAP, ".###. ##.## ##.## ##.## ##.## ##.## ##.## .###.")
put("1", CAP, "..##. .###. ..##. ..##. ..##. ..##. ..##. .####")
put("2", CAP, ".###. ##.## ...## ...## ..##. .##.. ##... #####")
put("3", CAP, "####. ...## ...## .###. ...## ...## ...## ####.")
put("4", CAP, "...##. ..###. .####. ##.##. ##.##. ###### ...##. ...##.")
put("5", CAP, "##### ##... ##... ####. ...## ...## #..## .###.")
put("6", CAP, ".###. ##... ##... ####. ##.## ##.## ##.## .###.")
put("7", CAP, "##### ...## ...## ..##. ..##. .##.. .##.. .##..")
put("8", CAP, ".###. ##.## ##.## .###. ##.## ##.## ##.## .###.")
put("9", CAP, ".###. ##.## ##.## ##.## .#### ...## ...## .###.")

put(" ", CAP, "...")
put(".", CAP + 6, "## ##")
put(",", CAP + 6, ".## .## ##.")
put(":", LOW, "## ## .. .. ## ##")
put(";", LOW, ".## .## ... ... .## .## ##.")
put("!", CAP, "## ## ## ## ## .. ## ##")
put("?", CAP, ".###. ##.## ...## ..##. .##.. ..... .##.. .##..")
put("'", CAP, "## ## #.")
put('"', CAP, "##.## ##.## #..#.")
put("(", CAP, "..# .## ##. ##. ##. ##. .## ..#")
put(")", CAP, "#.. ##. .## .## .## .## ##. #..")
put("-", CAP + 4, "### ###")
put("_", CAP + 8, "##### #####")
put("+", LOW, "..##.. ..##.. ###### ###### ..##.. ..##..")
put("=", LOW + 1, "##### ##### ..... ##### #####")
put("/", CAP, "...## ...## ..##. ..##. .##.. .##.. ##... ##...")
put("%", CAP, "##...#. ##..#.. ...#... ...#... ..#.... ..#..## .#...## ##.....")
put("*", CAP, "#.#.# .###. #####  .###. #.#.#")
put("<", CAP + 1, "...## ..##. .##.. ##... .##.. ..##. ...##")
put(">", CAP + 1, "##... .##.. ..##. ...## ..##. .##.. ##...")
put("·", LOW + 2, "## ##")


def stack(ch, base, mark_top, mark):
    """An accented letter: `base` with `mark` (rows) put on at row `mark_top`, centred."""
    top, rows = G[base]
    width = len(rows[0])
    grid = {(x, top + y) for y, row in enumerate(rows) for x, c in enumerate(row) if c == "#"}
    if base == "i":   # the dot makes way for the mark
        grid = {(x, y) for x, y in grid if y >= LOW}
    marks = mark.split()
    left = (width - len(marks[0])) // 2
    wide = max(width, len(marks[0]))
    shift = max(0, -left)
    grid = {(x + shift, y) for x, y in grid}
    grid |= {(x + max(0, left), mark_top + y) for y, row in enumerate(marks) for x, c in enumerate(row) if c == "#"}
    first = min(y for _, y in grid)
    last = max(y for _, y in grid)
    G[ch] = (first, ["".join("#" if (x, y) in grid else "." for x in range(wide)) for y in range(first, last + 1)])


BREVE, ROOF, COMMA = "#..# .##.", ".##. #..#", ".## ##."
for low, big in (("ă", "Ă"),):
    stack(low, "a", 1, BREVE)
    stack(big, "A", 0, "#..# .##.")
stack("â", "a", 1, ROOF)
stack("Â", "A", 0, ROOF)
stack("î", "i", 1, ROOF)
stack("Î", "I", 0, ROOF)
for ch, base in (("ș", "s"), ("Ș", "S"), ("ț", "t"), ("Ț", "T")):
    stack(ch, base, 11, COMMA)


def paint():
    order = sorted(G)
    cells, x = {}, 1
    for ch in order:
        cells[ch] = (x, len(G[ch][1][0]))
        x += cells[ch][1] + 3   # room for the edge on both sides
    white = Image.new("RGBA", (x, HIGH + 2), (0, 0, 0, 0))
    edge = white.copy()
    for ch in order:
        top, rows = G[ch]
        assert all(len(r) == len(rows[0]) for r in rows), ch
        assert top + len(rows) <= HIGH, ch
        ink = [(cells[ch][0] + dx, 1 + top + dy) for dy, row in enumerate(rows) for dx, c in enumerate(row) if c == "#"]
        for px, py in ink:
            white.putpixel((px, py), (255, 255, 255, 255))
        for px, py in ink:   # the dark edge: all round, and one more underneath
            for ax, ay in ((-1, -1), (0, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (0, 1), (1, 1)):
                if 0 <= py + ay < HIGH + 2:
                    edge.putpixel((px + ax, py + ay), EDGE)
    white.save(os.path.join(ROOT, "art", "ui", "font.png"))
    edge.save(os.path.join(ROOT, "art", "ui", "font_edge.png"))
    with open(os.path.join(ROOT, "scripts", "pix_data.gd"), "w", encoding="utf-8", newline="\n") as f:
        f.write("extends RefCounted\n## Painted by tools/gen_pixel_font.py: each letter's left edge and width in art/ui/font.png.\n\n")
        f.write("const HIGH := %d\nconst GLYPHS := {\n" % HIGH)
        for ch in order:
            key = '"\\""' if ch == '"' else '"%s"' % ch
            f.write("\t%s: Vector2i(%d, %d),\n" % (key, cells[ch][0], cells[ch][1]))
        f.write("}\n")
    return order, cells


if __name__ == "__main__":
    paint()
