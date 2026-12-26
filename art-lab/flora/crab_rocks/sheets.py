"""Overview sheet, set check, 1920x1080 scene and gallery page.
Run from the project root: python -I art-lab/flora/crab_rocks/sheets.py <ref dir>   (ref dir: game pngs)"""
import os, sys, math, random, io, base64
from PIL import Image, ImageDraw, ImageFont, ImageChops

H = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(H, '..', '..', '..'))
REF = sys.argv[1]
GROUND = (0xbb, 0xa7, 0x72, 255)
def p(n): return Image.open(os.path.join(H, n + '.png')).convert('RGBA')
def ref(n): return Image.open(os.path.join(REF, n + '.png')).convert('RGBA')
def up(im, k): return im.resize((im.width*k, im.height*k), Image.NEAREST)
def font(s): return ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', s)

ROWS = [('1  Sea purslane', 'sea_purslane', 3, 'A'), ('2  Glasswort', 'glasswort', 3, 'A'),
        ('3  Buttonwood', 'buttonwood', 3, 'A'), ('4  Pool weed', 'pool_weed', 3, 'A'),
        ('5  Small rock crab', 'rock_crab_small', 2, 'A'), ('6  Pool fish', 'pool_fish', 3, 'B')]

# ---- overview sheet (for checking by eye) ----
sheet = Image.new('RGBA', (1200, 1100), GROUND); d = ImageDraw.Draw(sheet); y = 8
for title, n, k, fav in ROWS:
    d.text((10, y), title, font=font(18), fill=(30, 20, 10))
    ims = [p(f'{n}_{l}') for l in 'abc']
    h = max(i.height for i in ims) * 8
    for i, im in enumerate(ims):
        sheet.alpha_composite(up(im, 8), (10 + i*300, y + 28))
        sheet.alpha_composite(up(im, k), (1000 + i*66, y + 28))
    y += h + 38
sheet.alpha_composite(up(p('wild_octopus'), 8), (10, y))
sheet.alpha_composite(up(p('wild_octopus'), 3), (400, y))
x = 600
for n in ('sea_purslane_2', 'sea_purslane_3', 'glasswort_2', 'glasswort_3', 'buttonwood_2', 'pool_weed_2', 'pool_weed_3'):
    sheet.alpha_composite(up(p(n), 3), (x, y)); x += p(n).width*3 + 10
sheet.crop((0, 0, 1200, y + 100)).save(os.path.join(H, 'sheet.png'))

# ---- wet rock (scene only): the game's rock group, darkened towards sea green ----
def wet(im):
    a = im.getchannel('A')
    r = ImageChops.multiply(im.convert('RGB'), Image.new('RGB', im.size, (140, 158, 150))).convert('RGBA')
    r.putalpha(a); return r

# ---- test scene, world in COARSE pixels, shown 3x ----
random.seed(3)
S = Image.new('RGBA', (640, 360), GROUND); d = ImageDraw.Draw(S)
def blob(cx, cy, rx, ry, col, seed, rough=0.22, grow=0):
    rr = random.Random(seed); n = 22
    pts = []
    for i in range(n):
        a = i/n*math.tau; m = 1 + rr.uniform(-rough, rough)
        pts.append((cx + math.cos(a)*(rx*m+grow), cy + math.sin(a)*(ry*m+grow)))
    d.polygon(pts, fill=col)
def shelf(cx, cy, rx, ry, seed):          # dark wet stone with a damp rim
    rr = random.Random(seed+7)
    lobes = [(cx, cy, rx*0.82, ry*0.86, seed)] + [(cx+dx*rx, cy+dy*ry, rx*rr.uniform(.3,.45), ry*rr.uniform(.4,.55), seed+i)
             for i, (dx, dy) in enumerate([(-.7,.15),(.65,-.3),(.55,.45),(-.35,-.55)])]
    for col, g, dy in [((0x97,0x88,0x5f),4,0), ((0x45,0x48,0x3e),0,2), ((0x5e,0x60,0x50),0,0)]:
        for x, y, a, b, sd in lobes: blob(x, y+dy, a, b, col, sd, 0.14, g)
    for i in range(int(rx/9)):          # cracks and loose stones break the flat stone
        x, y = cx + rr.uniform(-.7,.7)*rx, cy + rr.uniform(-.6,.6)*ry
        pts = [(x, y), (x+rr.randint(4,9), y+rr.randint(-2,3)), (x+rr.randint(11,17), y+rr.randint(-1,4))]
        d.line(pts, fill=(0x45,0x48,0x3e)); d.line([(a, b+1) for a, b in pts[:2]], fill=(0x75,0x78,0x64))
    for i in range(int(rx/14)):
        x, y = cx + rr.uniform(-.9,.9)*rx, cy + rr.uniform(-.8,.8)*ry
        d.ellipse((x, y, x+6, y+3), fill=(0x45,0x48,0x3e)); d.ellipse((x, y-1, x+5, y+2), fill=(0x78,0x7a,0x66))
def pool(cx, cy, rx, ry, seed):
    blob(cx, cy, rx, ry, (0x7d, 0x80, 0x68), seed, 0.18, grow=2)
    blob(cx, cy, rx, ry, (0x2c, 0x4e, 0x50), seed, 0.18)
    blob(cx+2, cy+2, rx*0.8, ry*0.72, (0x3f, 0x72, 0x70), seed, 0.18)
    d.line([(cx-rx*0.4, cy-ry*0.35), (cx-rx*0.1, cy-ry*0.42)], fill=(0x9c, 0xc2, 0xb4))
shore = [(int(555 + 16*math.sin(y/41) + 7*math.sin(y/12)), y) for y in range(0, 361, 3)]
d.polygon(shore + [(640, 360), (640, 0)], fill=(0x96, 0x86, 0x5e))
d.polygon([(x+9, y) for x, y in shore] + [(640, 360), (640, 0)], fill=(0x52, 0x94, 0x90))
d.polygon([(x+34, y) for x, y in shore] + [(640, 360), (640, 0)], fill=(0x37, 0x7a, 0x84))
d.line([(x+9, y) for x, y in shore], fill=(0xdc, 0xe4, 0xd0), width=2)
shelf(215, 190, 150, 72, 5); shelf(452, 88, 82, 42, 9); shelf(470, 300, 60, 30, 14)
pool(190, 196, 48, 24, 21); pool(292, 214, 26, 14, 33); pool(458, 98, 30, 14, 41)

items = []
def add(im, x, y):                      # x,y = bottom middle
    if isinstance(im, str): im = p(im)
    items.append((y, len(items), im, x - im.width//2, y - im.height))
# rock groups
r1, r2 = wet(ref('rock_group_1')), wet(ref('rock_group_2'))
add(r1, 120, 156); add(r2, 154, 162); add(r2, 232, 240); add(r1, 470, 76); add(ref('rock_group_1'), 70, 84); add(ref('rock_group_2'), 100, 92)
# one buttonwood per rock group
add('buttonwood_1', 82, 160); add('buttonwood_2', 44, 100); add('buttonwood_2', 514, 80)
# purslane: one connected patch creeping along the foot of the dry rocks, one by the shelf crack
for n, x, y in [(1, 66, 96), (1, 92, 100), (2, 113, 97), (3, 128, 95), (2, 78, 104), (3, 102, 107), (1, 120, 104), (3, 54, 93)]:
    add(f'sea_purslane_{n}', x, y)
for n, x, y in [(1, 330, 150), (2, 351, 155), (3, 366, 150), (3, 317, 156), (2, 340, 161)]:
    add(f'sea_purslane_{n}', x, y)
# glasswort: an arc on the far rim of the big pool and a little on the small one
for n, x, y in [(3, 146, 190), (2, 154, 181), (1, 167, 175), (1, 184, 172), (2, 197, 173), (1, 213, 177), (3, 224, 182), (2, 173, 167), (3, 190, 164),
                (2, 312, 208), (1, 322, 216), (3, 316, 224)]:
    add(f'glasswort_{n}', x, y)
# pool weed hanging over the near wet edges
for n, x, y in [(1, 188, 224), (2, 205, 222), (3, 172, 221), (2, 292, 231), (1, 462, 115), (3, 243, 243)]:
    add(f'pool_weed_{n}', x, y)
# loose heaps of seaweed at the tide line (reused as they are)
for n, x, y in [('seaweed_1', 522, 190), ('seaweed_2', 532, 201), ('seaweed_1', 526, 213), ('seaweed_2', 538, 322)]:
    add(ref(n), x, y)
add('wild_octopus', 205, 206)
for x0, x1, y0 in [(190, 199, 207), (209, 222, 206), (196, 212, 209)]: items.append((207, len(items), Image.new('RGBA', (x1-x0, 1), (0x9c, 0xc2, 0xb4, 255)), x0, y0-1))
for x, y, n in [(170, 196, 1), (178, 205, 2), (222, 200, 1), (290, 213, 2), (450, 100, 1), (470, 104, 2)]:
    add(f'pool_fish_{n}', x, y)
# the bottom shelf: a crack full of purslane, a rock and a second glasswort rim
add(r2, 492, 296)
for n, x, y in [(1, 440, 300), (1, 463, 306), (2, 482, 311), (3, 424, 303)]: add(f'sea_purslane_{n}', x, y)
# a palm at the back so the newest trees are in the scene
atlas = ref('palm_cut'); palm = atlas.crop((0, 0, 1, 1))
import re
src = open(os.path.join(REF, 'palm_art.gd')).read()
m = [list(map(int, g)) for g in re.findall(r'"frame": Rect2\((\d+), (\d+), (\d+), (\d+)\), "foot": Vector2\((\d+), (\d+)\)', src)]
def palmf(i):
    x, y, w, h, fx, fy = m[i]; return atlas.crop((x, y, x+w, y+h)), fx, fy
for i, fx, fy in [(2, 36, 300), (5, 345, 66)]:
    im, ox, oy = palmf(i); items.append((fy, len(items), im, fx-ox, fy-oy))
for _, _, im, x, y in sorted(items, key=lambda t: t[:2]):
    S.alpha_composite(im, (x, y)) if x >= 0 and y >= 0 else S.paste(im, (x, y), im)
S = up(S, 3)
# FINE things, 2x
def fine(im, x, y): S.alpha_composite(up(im, 2), (x - im.width, y - im.height*2))
surv = Image.open(os.path.join(ROOT, 'art', 'review', 'visual-foundation-01', 'sprites', 'survivors-26.png')).convert('RGBA').crop((0, 0, 48, 48))
fine(surv.crop(surv.getbbox()), 960, 620)
# small crabs in one group on the shelf and its rocks
for n, x, y in [('sit', 196, 205), ('run_1', 232, 226), ('sit', 262, 248), ('run_2', 300, 214), ('sit', 330, 262), ('run_1', 240, 262)]:
    fine(p('rock_crab_small_' + n), x, y)
crab = ref('crab').crop((0, 0, 20, 14)); fine(crab, 1010, 800)
S.convert('RGB').save(os.path.join(H, 'crab_rocks_scene.png'))

# ---- set check: batch beside the game's own pictures ----
C = Image.new('RGBA', (400, 76), GROUND)
x = 4
def put(im):
    global x
    C.alpha_composite(im, (x, 70 - im.height)); x += im.width + 5
im, ox, oy = palmf(0)
for t in (wet(ref('rock_group_1')), ref('rock_group_1'), im, ref('berry_bush'), ref('tall_grass_1'),
          p('sea_purslane_1'), p('glasswort_1'), p('buttonwood_1'), p('pool_weed_1')):
    if x + t.width > C.width: break
    put(t)
C2 = Image.new('RGBA', (C.width*3, C.height*3 + 0), GROUND); C2.alpha_composite(up(C, 3))
big = Image.new('RGBA', (C2.width + 160, C2.height), GROUND); big.alpha_composite(C2)
big.alpha_composite(up(crab, 2), (C2.width + 10, C2.height - 50)); big.alpha_composite(up(p('rock_crab_small_sit'), 2), (C2.width + 80, C2.height - 32))
big.convert('RGB').save(os.path.join(H, 'set_check.png'))

# ---- gallery page ----
def uri(im):
    b = io.BytesIO(); im.save(b, 'PNG'); return 'data:image/png;base64,' + base64.b64encode(b.getvalue()).decode()
def img(im, k, cls=''):
    return f'<img class="{cls}" src="{uri(im)}" width="{im.width*k}" height="{im.height*k}" alt="">'
def card(letter, n, k, star, note):
    im = p(n); big = k*3 if im.width*k*3 <= 280 else k*2
    return (f'<figure><figcaption><b>{letter}</b>{" ★ favourite" if star else ""}</figcaption><div class="g">{img(im, big)}{img(im, k)}</div>'
            f'<p>{note}</p></figure>')
NOTES = {
 'sea_purslane': ('Low mat, red stems in the gaps, tiny pink stars.', 'Long wine-red arms crawling out, bigger beads.', 'Ice plant: frosted silver rosettes on runners.'),
 'glasswort': ('Upright blunt fingers, green below, wine tips.', 'Thick branching arms, like a tiny blunt cactus forest.', 'Salt beads: a low cushion of round joints, red on top.'),
 'buttonwood': ('Trunk lying flat, every leaf blown to one side.', 'A tall wooden arch with leaves streaming off the end.', 'Sea heliotrope: silver rosettes on bare forked legs, white curls.'),
 'pool_weed': ('Bright and olive strands dripping over the edge.', 'Heavy olive ribbons sweeping one way.', 'Sea lettuce: bright ruffled sheets.'),
 'rock_crab_small': ('Flat dark shell, red legs, two pale eyes.', 'Both claws held up.', 'A mudskipper instead: a hopping fish with goggle eyes.'),
 'pool_fish': ('The dark dash from the brief.', 'Longer, forked tail, pale eye.', 'A pale see-through shrimp.')}
WHY = {'sea_purslane': 'reads as a mat from far off and stays quieter than food.', 'glasswort': 'the two-colour fingers are clear and cannot be grass or thorns.',
       'buttonwood': 'the wind shape says coast at once and most of it is bare wood.', 'pool_weed': 'it hangs, so it tells you where the wet edge is.',
       'rock_crab_small': 'it is clearly a crab and clearly not the food crab.', 'pool_fish': 'the plain 4x2 dash all but disappears in the water.'}
EXTRA = {'sea_purslane': ['sea_purslane_1', 'sea_purslane_2', 'sea_purslane_3'], 'glasswort': ['glasswort_1', 'glasswort_2', 'glasswort_3'],
         'buttonwood': ['buttonwood_1', 'buttonwood_2'], 'pool_weed': ['pool_weed_1', 'pool_weed_2', 'pool_weed_3'],
         'rock_crab_small': ['rock_crab_small_sit', 'rock_crab_small_run_1', 'rock_crab_small_run_2']}
out = ['<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
 '<title>Beyond the Reef: plants of Crab Rocks</title><meta name="claude:search" content="Pixel art drafts of plants and small animals for the Crab Rocks area of a game. Each has options A, B and C shown enlarged and at game size, plus a test scene."><style>'
 'body{margin:0;background:#18181b;color:#eee;font:15px/1.45 system-ui,sans-serif;padding:16px;max-width:1000px;margin-inline:auto}'
 'h1{font-size:28px;line-height:1.2}h2{color:#ffd56c;font-size:19px;margin:28px 0 8px}img{image-rendering:pixelated;max-width:100%;height:auto}'
 '.row{display:flex;flex-wrap:wrap;gap:8px}figure{margin:0;flex:1 1 290px;background:#242428;border-radius:8px;padding:8px}'
 'figcaption b{font-size:28px;margin-right:8px}.g{background:#bba772;color:#222;border-radius:6px;padding:12px;display:flex;justify-content:space-between;align-items:flex-end;gap:12px;min-height:90px}'
 'p{margin:6px 2px}.sc{width:100%}.sm{background:#bba772;border-radius:6px;padding:12px;display:flex;flex-wrap:wrap;gap:24px;align-items:flex-end}'
 '</style></head><body><h1>Beyond the Reef: plants of Crab Rocks</h1>'
 '<p>Drafts, nothing is in the game. In each card the big picture is enlarged and the small one is real game size. Answer with a name and a letter, such as "buttonwood A, pool weed C". Mixes are welcome.</p>'
 '<h2>The test scene at real game size (1920×1080)</h2>'
 f'<a href="#full"><img class="sc" src="{uri(Image.open(os.path.join(H, "crab_rocks_scene.png")))}" alt="Crab Rocks test scene"></a>'
 '<p>Uses my favourites. The wet rocks are the game\'s rock groups darkened just for this picture, and the pools are sketched for the test.</p>']
for title, n, k, fav in ROWS:
    out.append(f'<h2>{title}</h2><div class="row">' + ''.join(card(l.upper(), f'{n}_{l}', k, l.upper() == fav, NOTES[n][i]) for i, l in enumerate('abc')) + '</div>')
    out.append(f'<p>★ {fav}: {WHY[n]}</p>')
    if n in EXTRA:
        what = 'sit, run, run' if n == 'rock_crab_small' else 'the finished sizes'
        out.append(f'<p>Favourite, {what}:</p><div class="sm">' + ''.join(img(p(e), k*2) for e in EXTRA[n]) + '</div>')
out.append('<h2>Wild card: an octopus in the pool</h2><div class="row">' + card('', 'wild_octopus', 3, False,
           'It peeks out and curls one arm up. Why: you walk past a pool and something looks back.') + '</div>')
out.append('<h2>Next to the game\'s own pictures</h2><p>Wet rock, rock, palm, berry bush, tall grass, then the new plants, the food crab and the small crab.</p>'
           f'<img class="sc" src="{uri(big)}" alt="Set check"></body></html>')
open(os.path.join(H, 'index.html'), 'w', encoding='utf-8').write(''.join(out))
