"""Options sheet, set-check picture and 1920x1080 test scene from the PNGs. Run: python -I sheets.py <refdir>"""
import os, sys, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter

H = os.path.dirname(os.path.abspath(__file__))
REF = sys.argv[1]
ROOT = os.path.abspath(os.path.join(H, '..', '..', '..'))
def load(p): return Image.open(p).convert('RGBA')
def p(n): return load(os.path.join(H, n + '.png'))
def up(im, k): return im.resize((im.width*k, im.height*k), Image.NEAREST)
def font(s): return ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', s)
GROUND = (0x5d, 0x75, 0x56, 255)

# ---- options sheet: every plant, A B C big and at game size ----
rows = [('1  Bracken', ['bracken_a','bracken_b','bracken_c'], 3, 0),
        ('2  Fan palmetto', ['fan_palmetto_a','fan_palmetto_b','fan_palmetto_c'], 3, 0),
        ('3  Needle bed', ['needle_bed_a','needle_bed_b'], 3, 0),
        ('4  Pine cones', ['pine_cones_a','pine_cones_b'], 3, 0),
        ('5  Pine pink', ['pinepink_a','pinepink_b','pinepink_c'], 3, 0),
        ('6  Yellowthroat (bird)', ['yellowthroat_a','yellowthroat_b','yellowthroat_c'], 2, 0),
        ('Wild card: owl in a stump', ['wild_owl_1','wild_owl_2'], 3, 0)]
sizes = {'3': [], }
def rowh(r):
    h = max(p(n).height for n in r[1])
    if p(r[1][0]).width > 40: return h*6 + h*3 + 110
    return h*r[2]*4 + 96
W = 1500
sheet = Image.new('RGBA', (W, 90 + sum(rowh(r) for r in rows)), (24, 24, 27, 255))
d = ImageDraw.Draw(sheet)
d.text((30, 24), 'The Pines: pick a letter for each  (big = enlarged, small = real game size)', font=font(30), fill='white')
y = 90
for title, names, k, _ in rows:
    h = rowh((title, names, k, _))
    d.text((30, y), title, font=font(28), fill=(255, 213, 108))
    for i, n in enumerate(names):
        x = 30 + i*490
        im = p(n)
        big = up(im, k*4) if im.width*k*4 <= 370 else up(im, max(1, 370//(im.width)))
        boxw, boxh = 470, h - 50
        d.rectangle([x, y+40, x+boxw, y+40+boxh-6], fill=GROUND)
        wide = im.width > 40
        sheet.alpha_composite(big, (x+10, y+52 if wide else y+40+boxh-18-big.height))
        sm = up(im, k)
        sheet.alpha_composite(sm, (x+boxw-sm.width-10, y+40+boxh-18-sm.height))
        label = ('asleep' if i == 0 else 'awake') if 'owl' in n else 'ABC'[i]
        d.text((x+boxw-14, y+46), label, font=font(34 if len(label) == 1 else 22), fill='white', anchor='ra')
    y += h
sheet.convert('RGB').save(os.path.join(H, 'pines_options.png'))

# ---- test scene at real game size ----
random.seed(4)
S = Image.new('RGBA', (1920, 1080), GROUND)
atlas = load(os.path.join(REF, '..', 'trees.png'))
crown = atlas.crop((1293, 1611, 1355, 1733)); trunk = atlas.crop((1671, 1611, 1715, 1707))
def shade(img, box, a):
    o = Image.new('RGBA', S.size, (0, 0, 0, 0)); ImageDraw.Draw(o).ellipse(box, fill=(6, 22, 24, a)); img.alpha_composite(o)
def put(n, x, y, k=3):   # x,y = bottom middle, on screen
    im = up(p(n) if isinstance(n, str) else n, k)
    S.alpha_composite(im, (int(x - im.width/2)//k*k, int(y - im.height)//k*k))
# heart in shade on the left, a lit clearing on the right
o = Image.new('RGBA', S.size, (6, 22, 24, 0)); m = Image.new('L', S.size, 0)
ImageDraw.Draw(m).ellipse((-500, -300, 1050, 1400), fill=62); o.putalpha(m.filter(ImageFilter.GaussianBlur(110))); S.alpha_composite(o)
pines = [(120,300),(380,210),(660,330),(90,640),(520,560),(850,190),(300,820),(760,760),(90,1010),(560,1040),(1100,170),(1830,240),(1780,930),(1000,1010)]
# ground pieces first
for n,x,y in [('needle_bed_a',420,660),('needle_bed_2',250,880),('needle_bed_b',690,860),('needle_bed_3',830,330),('needle_bed_2',180,400),('needle_bed_3',560,620),('needle_bed_a',1050,1060)]:
    put(n,x,y)
for n,x,y in [('pine_cones_a',390,640),('pine_cones_2',450,655),('pine_cones_b',700,840),('pine_cones_2',230,870)]: put(n,x,y)
items = []
# palmettos: a group of 4 between trunks
for n,x,y in [('fan_palmetto_a',220,520),('fan_palmetto_2',285,545),('fan_palmetto_3',175,560),('fan_palmetto_2',250,480),
              ('fan_palmetto_a',720,480),('fan_palmetto_3',780,500)]: items.append((y,n,x,y,3))
# bracken: forest rim and round a fallen log
log = load(os.path.join(REF, 'fallen_log_1.png'))
items.append((720, log, 1120, 720, 3))
for n,x,y in [('bracken_a',1040,690),('bracken_2',1100,738),('bracken_a',1185,678),('bracken_3',1150,750),('bracken_2',1228,708),('bracken_3',1008,726),('bracken_2',1060,666),
              ('bracken_a',950,410),('bracken_2',905,440),('bracken_a',1000,385),('bracken_3',968,452),('bracken_2',1040,422),('bracken_a',902,378),('bracken_3',1062,452)]:
    items.append((y,n,x,y,3))
# one patch of pinks in the clearing
for i,(x,y) in enumerate([(1500,520),(1524,534),(1488,540),(1548,522),(1530,556),(1508,562),(1560,546),(1578,562),(1466,556),(1544,576)]):
    items.append((y, ['pinepink_a','pinepink_2','pinepink_3'][(i*2)%3], x, y, 3))
items += [(700,'yellowthroat_a',1188,658,2), (770,'yellowthroat_stand2',1330,770,2), (900,'wild_owl_1',420,900,3)]
surv = load(os.path.join(ROOT, 'art', 'review', 'visual-foundation-01', 'sprites', 'survivors-26.png'))
cell = surv.crop((0, 0, 48, 48))
cell = cell.crop(cell.getbbox())
items.append((640, cell, 1360, 640, 2))
for x,y in pines: items.append((y, 'PINE', x, y, 3))
for _,n,x,y,k in sorted(items, key=lambda t: t[0]):
    if isinstance(n, str) and n == 'PINE':
        t = up(trunk, 3); c = up(crown, 3)
        S.alpha_composite(t, ((x - 22*3)//3*3, (y - 83*3)//3*3))
        S.alpha_composite(c, ((x - c.width//2)//3*3, (y - 76*3 - c.height//2 - 30)//3*3))
    else: put(n, x, y, k)
ImageDraw.Draw(S).text((24, 1044), 'Draft scene, real game size. Left: dense pine heart. Right: a clearing.', font=font(20), fill=(255,255,255,220))
S.convert('RGB').save(os.path.join(H, 'pines_scene.png'))

# ---- does it belong with the game's own things ----
C = Image.new('RGBA', (1500, 330), GROUND)
mine = ['bracken_a','fan_palmetto_a','pinepink_a','pine_cones_a','yellowthroat_a','wild_owl_1']
refs = ['rock_group_1.png','berry_bush.png','tall_grass_1.png','fern_1.png']
x = 20
for n in mine:
    im = up(p(n), 2 if 'yellow' in n else 3); C.alpha_composite(im, (x, 130-im.height)); x += im.width + 40
x = 20
for n in refs:
    im = up(load(os.path.join(REF, n)), 3); C.alpha_composite(im, (x, 300-im.height)); x += im.width + 40
crab = load(os.path.join(REF, 'crab.png')).crop((0, 0, 20, 14))
C.alpha_composite(up(crab, 2), (x, 300-28))
atl = load(os.path.join(REF, '..', 'trees.png'))
tw = Image.new('RGBA', (80, 130), (0,0,0,0))
tw.alpha_composite(atl.crop((1671,1611,1715,1707)), (18, 34)); tw.alpha_composite(atl.crop((1293,1611,1355,1733)), (9, 0))
C2 = Image.new('RGBA', (1500, 410), GROUND); C2.alpha_composite(C, (260, 40)); C2.alpha_composite(up(tw,3), (10, 10)); C = C2
C.convert('RGB').save(os.path.join(H, 'pines_set_check.png'))
