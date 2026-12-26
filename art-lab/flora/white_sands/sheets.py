"""Overview sheet, 1920x1080 scene (colour and grey) and gallery page.
Run from the project root: python -I art-lab/flora/white_sands/sheets.py <ref dir>"""
import os, sys, math, random, io, base64
from PIL import Image, ImageDraw, ImageFont
H = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(H, '..', '..', '..'))
REF = sys.argv[1]
GROUND = (0xea, 0xdf, 0xb4, 255)
def p(n): return Image.open(os.path.join(H, n + '.png')).convert('RGBA')
def ref(n): return Image.open(os.path.join(REF, n + '.png')).convert('RGBA')
def up(im, k): return im.resize((im.width*k, im.height*k), Image.NEAREST)
def font(s): return ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', s)

ROWS = [('1  Sea oats', 'sea_oats', 3), ('2  Salt cushion', 'salt_cushion', 3), ('3  White glory', 'white_glory', 3),
        ('4  Wrack line', 'wrack_line', 3), ('5  Ghost crab', 'ghost_crab', 2), ('6  Sanderling', 'sanderling', 2)]

sheet = Image.new('RGBA', (1200, 1400), GROUND); d = ImageDraw.Draw(sheet); y = 8
for title, n, k in ROWS:
    d.text((10, y), title, font=font(18), fill=(30, 20, 10))
    ims = [p(f'{n}_{l}') for l in 'abc']
    for i, im in enumerate(ims):
        sheet.alpha_composite(up(im, 7), (10 + i*330, y + 26))
        sheet.alpha_composite(up(im, k), (1000 + i*66, y + 26) if im.width < 25 else (1040, y + 2 + i*28))
    y += max(i.height for i in ims)*7 + 36
w = p('wild_compass_grass'); sheet.alpha_composite(up(w, 7), (10, y)); sheet.alpha_composite(up(w, 3), (300, y))
sheet.crop((0, 0, 1200, y + 150)).save(os.path.join(H, 'sheet.png'))

# ---- scene: world in COARSE pixels, shown 3x ----
random.seed(5)
S = Image.new('RGBA', (640, 360), GROUND); d = ImageDraw.Draw(S)
def edge(x): return int(round(298 + 6*math.sin(x/130)))
shore = [(x, edge(x)) for x in range(0, 641, 2)]
def below(dy, col): d.polygon([(x, y+dy) for x, y in shore] + [(640, 360), (0, 360)], fill=col)
below(-12, (0xd6, 0xc6, 0x99)); below(0, (0x86, 0xbf, 0xb6)); below(16, (0x5a, 0xa3, 0xa8)); below(40, (0x3f, 0x87, 0x97))
d.line(shore, fill=(0xf6, 0xf8, 0xee), width=2)
d.line([(x, y+8) for x, y in shore], fill=(0xb4, 0xdc, 0xd2), width=1)
def dune(pts, lift):   # a soft ridge: bright crest, shaded south side
    top = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        for i in range(20):
            t = i/20; top.append((x0+(x1-x0)*t, y0+(y1-y0)*t))
    n = len(top)
    low = [(x, y + lift*math.sin(math.pi*i/(n-1))) for i, (x, y) in enumerate(top)]
    d.polygon(top + low[::-1], fill=(0xdc, 0xcd, 0x9e))
    d.line(top, fill=(0xf6, 0xee, 0xcb), width=2)
dune([(0, 96), (50, 70), (115, 62), (180, 74), (245, 100)], 22)
dune([(385, 70), (420, 54), (465, 45), (505, 52), (545, 76)], 16)
items = []
def add(im, x, y, flat=False):     # x,y = bottom middle
    if isinstance(im, str): im = p(im)
    items.append((0 if flat else 1, y, len(items), im, x - im.width//2, y - im.height))
# sea oats: one row along each dune top
for n, x, y in [(3, 40, 78), (2, 55, 73), (1, 76, 69), (1, 100, 66), (2, 121, 66), (1, 142, 70), (3, 160, 74), (2, 174, 78), (3, 194, 84)]:
    add(f'sea_oats_{n}', x, y)
for n, x, y in [(3, 420, 52), (2, 434, 48), (1, 454, 46), (1, 478, 47), (2, 498, 51), (3, 512, 55)]: add(f'sea_oats_{n}', x, y)
# salt cushions, two or three at the foot of a dune
for n, x, y in [(1, 90, 102), (2, 110, 106), (3, 74, 108), (1, 452, 80), (3, 470, 84)]: add(f'salt_cushion_{n}', x, y)
# one long white glory line across bare sand
for n, x, y in [(2, 250, 138), (1, 277, 142), (1, 310, 148), (2, 337, 151)]: add(f'white_glory_{n}', x, y, True)
# wrack: one long joined line above the waves (pieces share their end height)
x = -6
for n in [1, 2, 3, 1, 1, 2, 3, 2, 1, 1, 3, 2, 1, 1, 2, 1, 3, 1, 2]:
    w = p(f'wrack_line_{n}').width
    if x >= 640: break
    if not (398 < x < 430):     # one gap where a wave took it
        add(f'wrack_line_{n}', x + w//2, edge(x + w//2) - 20, True)
    x += w - 1
add('wild_compass_grass', 160, 210, True)
for _, _, _, im, x, y in sorted(items, key=lambda t: t[:3]):
    S.paste(im, (x, y), im)
S = up(S, 3)
def fine(n, x, y, flip=False):
    im = p(n) if isinstance(n, str) else n
    if flip: im = im.transpose(Image.FLIP_LEFT_RIGHT)
    S.alpha_composite(up(im, 2), (x - im.width, y - im.height*2))
surv = Image.open(os.path.join(ROOT, 'art', 'review', 'visual-foundation-01', 'sprites', 'survivors-26.png')).convert('RGBA').crop((0, 0, 48, 48))
surv = surv.crop(surv.getbbox())
fine(surv, 330, 250)                 # behind the oats line: how much of a person shows
fine(surv, 1010, 560)
for n, x, y in [('ghost_hole', 1390, 450), ('ghost_crab_sit_1', 1422, 452), ('ghost_crab_run_1', 1510, 484), ('ghost_hole', 1600, 430),
                ('ghost_crab_down_1', 1602, 432), ('ghost_hole', 250, 740), ('ghost_crab_sit_2', 310, 752), ('ghost_crab_run_3', 760, 650)]:
    fine(n, x, y)
for n, x, y in [('stand', 1150, 850), ('peck_1', 1178, 868), ('run_1', 1210, 846), ('run_2', 1244, 876), ('peck_2', 1280, 858),
                ('run_3', 1118, 880), ('stand', 1316, 882), ('fly_1', 1366, 842), ('fly_2', 1402, 820)]:
    fine('sanderling_' + n, x, y)
S.convert('RGB').save(os.path.join(H, 'white_sands_scene.png'))
S.convert('L').save(os.path.join(H, 'white_sands_scene_grey.png'))
bare = sum(t[3].getchannel('A').histogram()[255] for t in items)
print('plant pixels share of ground: %.1f%%' % (100*bare/(640*296)))

# ---- next to the game's own pictures ----
C = Image.new('RGBA', (360, 40), GROUND); x = 4
for t in (ref('tall_grass_1'), p('sea_oats_1'), ref('shells'), ref('seaweed_1'), p('wrack_line_1'), ref('beach_vine_1'), p('white_glory_1'), ref('beach_4').crop((3, 0, 27, 20)), p('salt_cushion_1')):
    C.alpha_composite(t, (x, 36 - t.height)); x += t.width + 5
    if x > 330: break
C = up(C.crop((0, 0, max(x, 10), 40)), 3)

def uri(im):
    b = io.BytesIO(); im.save(b, 'PNG'); return 'data:image/png;base64,' + base64.b64encode(b.getvalue()).decode()
def img(im, k, cls=''): return f'<img class="{cls}" src="{uri(im)}" width="{im.width*k}" height="{im.height*k}" alt="">'
def card(letter, n, k, star, note, big=None):
    im = p(n); big = big or min(k*4, max(3, 270 // im.width))
    return (f'<figure><figcaption><b>{letter}</b>{" ★ favourite" if star else ""}</figcaption><div class="g">{img(im, big)}{img(im, k)}</div>'
            f'<p>{note}</p></figure>')
NOTES = {
 'sea_oats': ('Four thin stems that nod one way, flat gold seed flakes.', 'Swept flat by the wind, long flags of seed.', "Hare's tail grass: soft pale tufts on grey-green stems."),
 'salt_cushion': ('Gallery "Beach plants" number 4, redrawn lower, sand heaped on its left.', 'A hump of sand with the plant riding on top.', 'Sandwort: little star columns, like a green coral.'),
 'white_glory': ('Thin runner, small leaves, white trumpets.', 'Fewer and bigger flowers standing up like horns.', 'Beach evening primrose: silver rosettes, yellow cups.'),
 'wrack_line': ('Dry brown-gold weed with shell bits.', 'A heavy tide heap: kelp, a bleached stick, a scrap of net.', 'A line of lost things: feathers, shells, cuttlebone.'),
 'ghost_crab': ('Pale square body, eyes on stalks.', 'Horned ghost crab: tall eye tufts, one big claw up.', 'Mole crab: a smooth egg with feelers that digs backwards.'),
 'sanderling': ('Pale grey and white, black legs and bill.', 'A black and white stilt-legged bird with a long bill.', 'Plover chick: a ball of fluff on long legs.')}
WHY = {'sea_oats': 'you can see a person straight through it, and it cannot be taken for tall grass.',
       'salt_cushion': 'the sand on one side shows which way the wind blows.',
       'white_glory': 'one long quiet line that leads the eye across empty sand.',
       'wrack_line': 'its long dark line shows the edge of the water, even in grey.',
       'ghost_crab': 'the two eye stalks make it a crab even this small.',
       'sanderling': 'a flock of these running at the waves reads at once.'}
EXTRA = {'sea_oats': (['sea_oats_1', 'sea_oats_2', 'sea_oats_3'], 'the finished sizes'),
         'salt_cushion': (['salt_cushion_1', 'salt_cushion_2', 'salt_cushion_3'], 'the finished sizes'),
         'white_glory': (['white_glory_1', 'white_glory_2'], 'the finished sizes'),
         'wrack_line': (['wrack_line_1', 'wrack_line_2', 'wrack_line_3'], 'the finished sizes'),
         'ghost_crab': (['ghost_crab_sit_1', 'ghost_crab_sit_2'] + [f'ghost_crab_run_{i}' for i in range(1, 5)] + ['ghost_crab_down_1', 'ghost_crab_down_2', 'ghost_hole'], 'sit, sit, run x4, into the hole x2, the hole'),
         'sanderling': (['sanderling_stand', 'sanderling_peck_1', 'sanderling_peck_2'] + [f'sanderling_run_{i}' for i in range(1, 5)] + ['sanderling_fly_1', 'sanderling_fly_2'], 'stand, peck x2, run x4, fly x2')}
scene = Image.open(os.path.join(H, 'white_sands_scene.png')); grey = Image.open(os.path.join(H, 'white_sands_scene_grey.png'))
out = ['<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
 '<title>Beyond the Reef: plants of White Sands</title><meta name="claude:search" content="Pixel art drafts of plants and small animals for the White Sands beach area of a game, options A, B and C with a test scene."><style>'
 'body{margin:0;background:#18181b;color:#eee;font:15px/1.45 system-ui,sans-serif;padding:16px;max-width:1000px;margin-inline:auto}'
 'h1{font-size:28px;line-height:1.2}h2{color:#ffd56c;font-size:19px;margin:28px 0 8px}img{image-rendering:pixelated;max-width:100%;height:auto}'
 '.row{display:flex;flex-wrap:wrap;gap:8px}figure{margin:0;flex:1 1 290px;background:#242428;border-radius:8px;padding:8px}'
 'figcaption b{font-size:28px;margin-right:8px}.g{background:#eadfb4;color:#222;border-radius:6px;padding:12px;display:flex;justify-content:space-between;align-items:flex-end;gap:12px;min-height:90px}'
 'p{margin:6px 2px}.sc{width:100%}.sm{background:#eadfb4;border-radius:6px;padding:12px;display:flex;flex-wrap:wrap;gap:20px;align-items:flex-end}'
 '</style></head><body><h1>Beyond the Reef: plants of White Sands</h1>'
 '<p>Drafts, nothing is in the game. In each card the big picture is enlarged and the small one is real game size. Answer with a name and a letter, such as "sea oats A, sanderling C". Mixes are welcome.</p>'
 '<h2>The test scene at real game size (1920×1080)</h2>'
 f'{img(scene, 1, "sc")}<p>Uses my favourites. Dunes, water and wet sand are only sketched for this picture.</p>'
 f'<h2>The same scene in grey (colorblind check)</h2>{img(grey, 1, "sc")}']
for title, n, k in ROWS:
    out.append(f'<h2>{title}</h2><div class="row">' + ''.join(card(l.upper(), f'{n}_{l}', k, l == 'a', NOTES[n][i]) for i, l in enumerate('abc')) + '</div>')
    out.append(f'<p>★ A: {WHY[n]}</p>')
    e, what = EXTRA[n]
    out.append(f'<p>Favourite, {what}:</p><div class="sm">' + ''.join(img(p(q), k*2) for q in e) + '</div>')
out.append('<h2>Wild card: compass grass</h2><div class="row">' + card('', 'wild_compass_grass', 3, False,
           'One bent stem that the wind has swung round until its tip drew a circle in the sand. Why: you stop to see who drew it.') + '</div>')
out.append("<h2>Next to the game's own pictures</h2><p>Tall grass, then the new sea oats; shells and seaweed, then wrack; the old vine, then white glory; the gallery cushion, then the new one.</p>"
           f'<img class="sc" src="{uri(C)}" alt="Set check"></body></html>')
open(os.path.join(H, 'index.html'), 'w', encoding='utf-8').write(''.join(out))
