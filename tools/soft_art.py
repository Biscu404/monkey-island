"""The softer outline and the soft rocks Biscu picked (2026-12-26): used by palm_art.py and rock_art.py."""
from gen_scenery_art import STONE, Piece


def luma(c):
    return (c[0] * 3 + c[1] * 5 + c[2]) / 9


def soften(im, keep=0.72, dark=62):
    """A dark pixel on the silhouette takes the colour just inside it, only a little darker."""
    out = im.copy()
    w, h = im.size

    def solid(x, y):
        return 0 <= x < w and 0 <= y < h and im.getpixel((x, y))[3] == 255
    for y in range(h):
        for x in range(w):
            if not solid(x, y) or luma(im.getpixel((x, y))) > dark:
                continue
            if all(solid(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                continue
            inner = []
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1), (2, 0), (-2, 0), (0, 2), (0, -2)):
                if solid(x + a, y + b) and luma(im.getpixel((x + a, y + b))) > dark - 7:
                    inner.append(im.getpixel((x + a, y + b)))
            if inner:
                c = sorted(inner, key=luma)[len(inner) // 2]
                out.putpixel((x, y), (int(c[0] * keep), int(c[1] * keep), int(c[2] * keep), 255))
    return out


def rock(w, h, blobs, moss=0, seed=1):
    """One rock the way the scenery's rock groups are drawn: rounded masses, rim only below and to the right."""
    p = Piece(w, h, seed)
    p.shadow(w / 2, h - 2.5, w * 0.48, 2.5)
    for b in blobs:
        p.blob(b[0] * w, b[1] * h, b[2] * w, b[3] * h, STONE, 2, 0.08, True)
        p.edge(0.8)
    spots = [(x, y) for y in range(h) for x in range(w) if p.get(x, y)[3] == 255 and y < h * 0.55]
    for _ in range(moss):
        x, y = p.r.choice(spots)
        p.blob(x, y + 0.6, max(1.8, w * 0.12), max(1.3, h * 0.08), S["GREEN"], 3, 0.35)
    return p.im


BOXES = [(14, 12), (18, 14), (26, 20), (36, 26)]
SHAPES = [
    [(0.53, 0.56, 0.43, 0.52), (0.36, 0.48, 0.28, 0.40)],
    [(0.40, 0.52, 0.34, 0.55), (0.66, 0.66, 0.30, 0.38)],
    [(0.52, 0.53, 0.44, 0.52), (0.22, 0.73, 0.18, 0.26)],
]


def soft_rock(box, look):
    w, h = BOXES[box]
    return rock(w, h, SHAPES[look], 0, 10 * box + look + 3)


def rubble(box):
    w, h = BOXES[box]
    p = Piece(w, h, 77 + box)
    for x, y, rx, ry in [(.22, .74, .16, .2), (.55, .66, .14, .22), (.8, .8, .14, .16), (.42, .86, .11, .13)][:2 + min(box, 2)]:
        p.blob(x * w, y * h, max(1.6, rx * w), max(1.3, ry * h), STONE, 2, 0.08, True)
        p.edge(0.8)
    return p.im
