"""Contact sheets and test composites.  python sheet.py camp [ground] -> sheet_camp.png (x2 on ground with survivor)."""
import sys, os, glob
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
REF = os.path.join(HERE, '..', '_reference')
beach = Image.open(os.path.join(REF, 'game-beach.png')).convert('RGBA')
meadow = Image.open(os.path.join(REF, 'game-meadow-top-half.png')).convert('RGBA')

def small(img, box):  # screenshot crop -> art pixels
    c = img.crop(box); return c.resize((c.width // 2, c.height // 2), Image.NEAREST)

import random
def chips(img, region, base, n=60):
    """Small details (tufts, pebbles) cut from a real screenshot, masked from the plain ground colour."""
    c = small(img, region); px = c.load(); out = []
    for y in range(0, c.height - 10, 10):
        for x in range(0, c.width - 12, 12):
            t = c.crop((x, y, x + 12, y + 10)); q = t.load(); hit = 0
            for j in range(10):
                for i in range(12):
                    if sum(abs(q[i, j][k] - base[k]) for k in range(3)) < 14: q[i, j] = (0, 0, 0, 0)
                    else: hit += 1
            if 3 < hit < 45 and all(q[i, j][3] == 0 or sum(q[i, j][:3]) > 260 for i in range(12) for j in range(10)): out.append(t)
    return out

def ground_(kind, w, h):
    img, region, base = {'sand': (beach, (330, 390, 610, 640), None), 'grass': (meadow, (230, 420, 610, 690), (103, 126, 63))}[kind]
    if base is None:
        base = max(img.crop(region).getcolors(100000))[1][:3]
    out = Image.new('RGBA', (w, h), tuple(base) + (255,))
    cs = chips(img, region, base); r = random.Random(7)
    for _ in range(w * h // 900):
        out.alpha_composite(r.choice(cs), (r.randrange(0, w - 12), r.randrange(0, h - 10)))
    return out

def survivor():
    c = small(meadow, (624, 308, 660, 360))
    bg = [(104, 127, 63), (100, 123, 62)]
    px = c.load()
    ref = [px[0, y][:3] for y in range(c.height)] + [px[c.width - 1, y][:3] for y in range(c.height)]
    for y in range(c.height):
        for x in range(c.width):
            p = px[x, y][:3]
            if p[1] > p[0] * 1.04 and p[1] > p[2] * 1.3:
                px[x, y] = (0, 0, 0, 0)
    return c.crop(c.getbbox())
SURV = survivor()

def shadow(canvas, cx, cy, rx, ry):
    s = Image.new('RGBA', canvas.size)
    ImageDraw.Draw(s).ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=(20, 24, 40, 55))
    canvas.alpha_composite(s)

def scene(path, ground, w, h):
    """One option at art-pixel size, standing on ground, survivor beside it."""
    spr = Image.open(path).convert('RGBA')
    w = max(w, spr.width + 40); h = max(h, spr.height + 16)
    c = ground_(ground, w, h)
    x = (w - spr.width) // 2 - 8; y = h - spr.height - 8
    bb = spr.getbbox()
    foot = y + bb[3]
    shadow(c, x + spr.width // 2, foot - 6, int((bb[2] - bb[0]) * 0.4), 6)
    c.alpha_composite(spr, (x, y))
    sx, sy = min(w - SURV.width - 4, x + bb[2] + 3), foot - SURV.height - 2
    shadow(c, sx + SURV.width // 2, sy + SURV.height - 1, 8, 3)
    c.alpha_composite(SURV, (sx, sy))
    return c

def sheet(asset, ground, w, h, cols=3, scale=2):
    cells = [scene(os.path.join(HERE, f'{asset}_{i}.png'), ground, w, h) for i in range(1, 7)
             if os.path.exists(os.path.join(HERE, f'{asset}_{i}.png'))]
    cw = max(c.width for c in cells); ch = max(c.height for c in cells)
    out = Image.new('RGBA', (cw * cols, ch * ((len(cells) + cols - 1) // cols)), (20, 20, 24, 255))
    for i, c in enumerate(cells):
        d = ImageDraw.Draw(c); d.text((3, 2), str(i + 1), fill=(255, 255, 255, 255))
        out.paste(c, ((i % cols) * cw, (i // cols) * ch))
    out = out.resize((out.width * scale, out.height * scale), Image.NEAREST)
    out.save(os.path.join(HERE, f'sheet_{asset}.png'))
    print(out.size)

if __name__ == '__main__':
    a = sys.argv
    sheet(a[1], a[2] if len(a) > 2 else 'grass', int(a[3]) if len(a) > 3 else 210, int(a[4]) if len(a) > 4 else 150,
          scale=int(a[5]) if len(a) > 5 else 2)
