"""Options sheet and 1920x1080 test scene. Run from the project root: python -I art-lab/flora/palm_coast/sheets.py <scratch dir>"""
import os, sys, re, random, subprocess, io
from PIL import Image, ImageDraw, ImageFont

H = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(H, '..', '..', '..'))
def p(n): return Image.open(os.path.join(H, n + '.png')).convert('RGBA')
def up(im, k): return im.resize((im.width*k, im.height*k), Image.NEAREST)
def font(s): return ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', s)
def git(path): return subprocess.check_output(['git', '-C', ROOT, 'show', 'claude/chop-sounds:' + path])
SAND = (0xcd, 0xb6, 0x82, 255)

# ---- options sheet ----
rows = [('1  Spider lily', 'spider_lily', 3, 'A'), ('2  Sea grape', 'sea_grape', 3, 'B'),
        ('3  Beach sunflower', 'beach_sunflower', 3, 'A'), ('4  Beach vine', 'beach_vine', 3, 'B'),
        ('5  Hermit crab', 'hermit_crab', 2, 'A')]
sheet = Image.new('RGBA', (1560, 1420), (24, 24, 27, 255))
d = ImageDraw.Draw(sheet)
d.text((30, 18), 'Palm Coast: pick a letter for each  (big = enlarged, small = real game size, star = my favourite)', font=font(28), fill='white')
y = 70
def card(x, y, w, h, label, im, k, big, star=False):
    d.rectangle([x, y, x+w, y+h], fill=SAND)
    b = up(im, big); s = up(im, k)
    sheet.alpha_composite(b, (x+14, y+h-14-b.height))
    sheet.alpha_composite(s, (x+w-s.width-14, y+h-14-s.height))
    d.text((x+w-14, y+6), label + (' ★' if star else ''), font=ImageFont.truetype('C:/Windows/Fonts/seguisym.ttf', 32), fill=(40, 30, 20), anchor='ra')
for title, n, k, fav in rows:
    d.text((30, y), title, font=font(26), fill=(255, 213, 108))
    for i, l in enumerate('abc'):
        im = p(f'{n}_{l}')
        big = 14 if n == 'hermit_crab' else (8 if im.width <= 40 else 6)
        card(30 + i*505, y+36, 495, 180, l.upper(), im, k, min(big, 370//im.width), l.upper() == fav)
    y += 232
d.text((30, y), 'Wild card: turtle hatchlings', font=font(26), fill=(255, 213, 108))
card(30, y+36, 1500, 150, '', p('wild_turtles'), 3, 8)
sheet.crop((0, 0, 1560, y+200)).convert('RGB').save(os.path.join(H, 'palm_coast_options.png'))

# ---- test scene ----
random.seed(7)
S = Image.new('RGBA', (640, 360), SAND)          # world in COARSE pixels, shown 3x
dr = ImageDraw.Draw(S)
def blob(cx, cy, rx, ry, col):
    dr.ellipse((cx-rx, cy-ry, cx+rx, cy+ry), fill=col)
# green edge on the left, grass with sand behind it
import math
edge = [(0, 0)] + [(int(150 + 24*math.sin(y/37) + 9*math.sin(y/11)), y) for y in range(0, 361, 4)] + [(0, 360)]
dr.polygon(edge, fill=(0x8a, 0x9c, 0x5a))
dr.polygon([(x-22 if x else 0, y) for x, y in edge], fill=(0x74, 0x92, 0x4a))
# sea on the right
shore = [(int(566 + 14*math.sin(y/43) + 5*math.sin(y/13)), y) for y in range(0, 361, 3)]
dr.polygon(shore + [(640, 360), (640, 0)], fill=(0xb4, 0xa4, 0x7c))
dr.polygon([(x+8, y) for x, y in shore] + [(640, 360), (640, 0)], fill=(0x5f, 0xa8, 0xa4))
dr.polygon([(x+30, y) for x, y in shore] + [(640, 360), (640, 0)], fill=(0x3f, 0x8c, 0x98))
dr.line([(x+8, y) for x, y in shore], fill=(0xe8, 0xf0, 0xe4), width=2)

items = []
def add(n, x, y): items.append((y, n if not isinstance(n, str) else p(n), x, y))
atlas = Image.open(io.BytesIO(git('art/palm_cut.png'))).convert('RGBA')
PALMS = []
for m in re.finditer(r'"frame": Rect2\((\d+), (\d+), (\d+), (\d+)\), "foot": Vector2\((\d+), (\d+)\)', git('scripts/palm_art.gd').decode()):
    x, y, w, h, fx, fy = map(int, m.groups()); PALMS.append((atlas.crop((x, y, x+w, y+h)), fx, fy))
groves = [(3, 150, 96), (2, 215, 140), (7, 120, 170), (0, 190, 190), (2, 230, 262), (5, 62, 300), (1, 262, 300)]
# ground pieces: vines run to the sea, joined end to end
def flat(n, x, y): S.alpha_composite(p(n), (x - p(n).width//2, y - p(n).height))
for x0, y0, parts in [(196, 222, ['beach_vine_3', 'beach_vine_3', 'beach_vine_4']), (176, 352, ['beach_vine_3', 'beach_vine_4'])]:
    x = x0
    for n in parts:
        im = p(n); S.alpha_composite(im, (x, y0 - (im.height-4))); x += im.width
# one sunflower carpet behind the palms, on open sand
for row in range(4):
    for col in range(5 - (row in (0, 3))):
        x = 300 + col*19 + (row % 2)*9 + (row == 0)*8 + random.randint(-2, 2)
        add('beach_sunflower_%d' % (1 if 0 < col < 3 and row < 3 else 2), x, 96 + row*5 + random.randint(-1, 1))
add('beach_sunflower_3', 290, 118); add('beach_sunflower_3', 408, 112)
# sea grape hedge along the grass line, one long run
for i, y in enumerate(range(196, 362, 7)):
    x = edge[1 + min(y, 356)//4][0]
    add('sea_grape_%d' % (1, 2, 1, 1, 2, 3)[i % 6], x - 18 + (i*5) % 9, y)
for i, y in enumerate(range(14, 70, 8)):
    add('sea_grape_%d' % (2, 1, 3)[i % 3], edge[1 + y//4][0] - 16 + (i*5) % 9, y + 8)
# lily rings at the feet of palms
for _, fx, fy in [groves[1], groves[4]]:
    for dx, dy, s in [(-18, -2, 1), (-10, 8, 2), (8, 9, 1), (19, 1, 2), (-24, 7, 3), (14, -7, 3)]:
        add(f'spider_lily_{s}', fx+dx, fy+dy)
for i, fx, fy in groves:
    im, ox, oy = PALMS[i % len(PALMS)]
    items.append((fy, im, fx - ox + im.width//2, fy - oy + im.height))
flat('wild_turtles', 512, 290)
for _, im, x, y in sorted(items, key=lambda t: t[0]):
    S.alpha_composite(im, (max(0, x - im.width//2), max(0, y - im.height)))
S = up(S, 3)
# FINE things, 2x
surv = Image.open(os.path.join(ROOT, 'art', 'review', 'visual-foundation-01', 'sprites', 'survivors-26.png')).convert('RGBA').crop((0, 0, 48, 48))
surv = up(surv.crop(surv.getbbox()), 2)
S.alpha_composite(surv, (900, 600))
for n, x, y in [('hermit_crab_sit', 720, 470), ('hermit_crab_walk_2', 610, 640), ('hermit_crab_hide', 760, 690)]:
    S.alpha_composite(up(p(n), 2), (x, y))
ImageDraw.Draw(S).text((12, 1054), 'Draft scene, real game size. Left: green edge and palm grove. Right: open beach and sea.', font=font(20), fill=(30, 20, 10, 255))
S.convert('RGB').save(os.path.join(H, 'palm_coast_scene.png'))
