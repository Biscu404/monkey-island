# Draft art for the first dangers. Run: python build.py  (writes PNGs next to this file)
import math, os, random
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))

def c(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (255,)
INK = c('1e181e'); CLEAR = (0, 0, 0, 0)
BONE = [c(x) for x in '75736f a29c8c c9c0a6 f4eeda'.split()]
RUST = [c(x) for x in '5c2f22 803f22 a2592a c45a2a e87828'.split()]
RED = [c(x) for x in '3a2028 5e2a2a 873a30 a95238 d26f50'.split()]
WOOD = [c(x) for x in '2e1f16 453120 5d3f29 8a623c b48854 e6cc90'.split()]
SAND = [c(x) for x in '9a8d6c ae9468 c7ae7c cebd92 d9c48f'.split()]
OLIVE = [c(x) for x in '203426 2a4232 3c5634 526a3e 6c7e4a 8c9a58'.split()]
STONE = [c(x) for x in '292824 46453e 68665c 7c796c 8a8676 a4a090'.split()]
GOLD = [c(x) for x in '803f22 c45a2a eb9638 ffd56c f4eeda'.split()]

def new(w, h): return Image.new('RGBA', (w, h), CLEAR)
def put(im, x, y, col):
    x, y = int(round(x)), int(round(y))
    if 0 <= x < im.width and 0 <= y < im.height: im.putpixel((x, y), col)
def get(im, x, y):
    return im.getpixel((x, y)) if 0 <= x < im.width and 0 <= y < im.height else CLEAR

def line(im, pts, col):
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = int(max(abs(x1-x0), abs(y1-y0))) + 1
        for i in range(n+1):
            put(im, x0+(x1-x0)*i/n, y0+(y1-y0)*i/n, col)

def outline(im, col=INK, open_top=None):
    src = im.copy()
    for y in range(im.height):
        for x in range(im.width):
            if src.getpixel((x, y))[3]: continue
            n = [get(src, x+dx, y+dy)[3] for dx, dy in ((1,0),(-1,0),(0,1),(0,-1))]
            if any(n):
                # broken on top, where the light hits
                if open_top and get(src, x, y+1)[3] and (x*7+y*3) % 5 < open_top: continue
                put(im, x, y, col)

# ---------------- thorns (coarse, plant: no ink outline) ----------------
def thorn(im, x, y, dx, dy, length, tip=2):
    """a pale spike with a red point"""
    d = math.hypot(dx, dy); dx, dy = dx/d, dy/d
    for i in range(1, length+1):
        col = RED[3] if i > length-tip else (BONE[2] if dy < -0.3 else SAND[1])
        if i == length: col = RED[4]
        put(im, x+dx*i, y+dy*i, col)

def cane(im, p0, p1, p2, width, light, seed, spikes=True, spike_len=4):
    r = random.Random(seed)
    pts = []
    for i in range(25):
        t = i/24
        pts.append(((1-t)**2*p0[0]+2*(1-t)*t*p1[0]+t*t*p2[0], (1-t)**2*p0[1]+2*(1-t)*t*p1[1]+t*t*p2[1]))
    body, hi, lo = light
    for i, (x, y) in enumerate(pts):
        w = width if i < 17 else 1
        for k in range(w):
            put(im, x+k, y, hi if k == 0 and w > 1 else body)
            if w > 1: put(im, x+k, y+1, lo)
    if not spikes: return
    side = 1
    for i in range(5, 23, 5):
        x, y = pts[i]; tx, ty = pts[i+1][0]-x, pts[i+1][1]-y
        side = -side
        nx, ny = -ty*side, tx*side
        thorn(im, x, y, nx+tx*0.7, ny+ty*0.7, spike_len + r.choice((-1, 0, 0, 1)))
    x, y = pts[-1]; px, py = pts[-3]
    thorn(im, x, y, x-px, y-py, 3)

def leaf(im, x, y, flip, tone):
    a, b = OLIVE[tone], OLIVE[tone+1]
    for dx, dy, col in ((0,0,a),(1,0,b),(2,-1,b),(1,-1,b),(2,0,a),(3,-1,a)):
        put(im, x+dx*flip, y+dy, col)

def tuft(im, y, x0, x1, seed):
    r = random.Random(seed)
    for x in range(x0, x1, 2):
        h = r.choice((1, 2, 2, 3))
        for i in range(h): put(im, x, y-i, OLIVE[2 if i == 0 else 3])
        if r.random() < .5: put(im, x+1, y, OLIVE[1])

BACK = (RED[0], RED[1], c('171319'))
MID = (RED[1], c('6e3a34'), RED[0])
FRONT = (WOOD[2], WOOD[3], RED[0])

def thorn_a():
    """the game's own round bush, darker, with bare thorny canes coming out of it"""
    base = Image.open(os.path.join(HERE, '_game_bush_1.png')).convert('RGBA')
    base = base.crop(base.getbbox())
    im = new(46, 34)
    ox, oy = (46-base.width)//2, 33-base.height
    def long_cane(pts, spikes):
        line(im, pts, WOOD[1]); line(im, [(x, y+1) for x, y in pts], RED[0])
        for x, y, dx, dy in spikes:
            d = math.hypot(dx, dy); dx, dy = dx/d, dy/d
            put(im, x-dy, y+dx, WOOD[1])                       # wide foot, so it reads as a point
            for i, col in enumerate((SAND[1], SAND[2], RED[3], RED[2]), 1):
                put(im, x+dx*i, y+dy*i, col)
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):          # small teeth along the cane
            put(im, (x0+x1)/2, (y0+y1)/2-1, SAND[1]); put(im, (x0+x1)/2, (y0+y1)/2-2, RED[3])
    # canes behind, poking out of the top and sides
    long_cane([(20,18),(14,8),(7,7),(3,11)], ((14,8,0,-1),(8,7,-.7,-1),(3,11,-1,.4)))
    long_cane([(25,18),(30,7),(37,5),(42,9)], ((30,7,-.3,-1),(36,5,.3,-1),(42,9,1,.5)))
    long_cane([(22,16),(23,8),(20,3)], ((23,9,1,-.3),(21,5,-1,-.2),(20,3,-.5,-1)))
    # leaf mass: same shading as the game bush, shifted darker
    dark = base.copy()
    for y in range(dark.height):
        for x in range(dark.width):
            r, g, b, al = dark.getpixel((x, y))
            if al: dark.putpixel((x, y), (int(r*.82), int(g*.76), int(b*.80), al))
    for x, y in ((0,10),(1,10),(0,11),(8,1),(9,1),(9,2),(24,2),(25,3),(34,12),(33,12),(34,13),(16,0),(17,1)):
        if x < dark.width and y < dark.height: dark.putpixel((x, y), CLEAR)
    im.alpha_composite(dark, (ox, oy))
    # canes in front
    long_cane([(22,31),(15,23),(8,21),(3,24)], ((15,23,-.2,-1),(9,21,-.5,-1),(3,24,-1,.3)))
    long_cane([(24,31),(30,21),(37,19),(42,23)], ((30,21,-.5,-1),(36,19,.3,-1),(42,23,1,.4)))
    long_cane([(23,30),(21,20),(25,13)], ((21,23,-1,-.4),(22,18,1,-.5),(25,13,.6,-1)))
    return im

def thorn_b():
    """upright spear bush: stiff blades with red points and teeth"""
    im = new(38, 36); bx, by = 19, 33
    def blade(tx, ty, w, ramp, teeth=True):
        dark, mid, hi = ramp
        n = int(math.hypot(tx-bx, ty-by))
        dx, dy = (tx-bx)/n, (ty-by)/n
        px, py = -dy, dx
        for i in range(n+1):
            t = i/n
            hw = w*(1-t)**0.7
            x, y = bx+dx*i, by+dy*i
            for k in range(-int(hw+.5), int(hw+.5)+1):
                col = mid if k < 0 else dark
                if k == -int(hw+.5) and t > .15: col = hi
                put(im, x+px*k, y+py*k, col)
            if t > .86: put(im, x, y, RED[3] if t < .95 else RED[4])
            if teeth and i % 6 == 3 and .25 < t < .8:
                for s in (-1, 1):
                    ex, ey = x+px*s*(hw+.6), y+py*s*(hw+.6)
                    put(im, ex+px*s*.6+dx*.6, ey+py*s*.6+dy*.6, BONE[2])
                    put(im, ex+px*s*1.3+dx*1.4, ey+py*s*1.3+dy*1.4, RED[4])
    back = (c('121f1f'), c('1f4542'), c('2a574e'))
    mid = (c('1f4542'), c('2a574e'), c('37685a'))
    front = (c('2a574e'), c('487a66'), c('5c8c72'))
    blade(3, 16, 2.6, back); blade(35, 14, 2.6, back); blade(12, 3, 2.6, back); blade(29, 4, 2.6, back)
    blade(1, 26, 2.4, mid); blade(37, 25, 2.4, mid); blade(19, 1, 3, mid); blade(7, 9, 2.6, mid); blade(32, 9, 2.6, mid)
    blade(9, 19, 2.8, front); blade(30, 20, 2.8, front); blade(22, 11, 3, front); blade(14, 13, 2.6, front)
    blade(5, 31, 2, front); blade(34, 31, 2, mid)
    tuft(im, 34, 10, 30, 5)
    return im

def thorn_stump():
    im = new(30, 16); by = 13
    def cut(x0, x, y, ramp):
        body, hi, lo = ramp
        for yy in range(y, by+1):
            xx = x0 + (x-x0)*(by-yy)/(by-y)
            put(im, xx, yy, hi); put(im, xx+1, yy, body); put(im, xx+2, yy, lo)
        xx = x
        line(im, [(xx, y), (xx+2, y)], SAND[4]); put(im, xx+1, y-1, BONE[3]); put(im, xx+2, y+1, SAND[1])
    cut(10, 5, 7, FRONT); cut(13, 12, 4, MID); cut(16, 20, 6, FRONT); cut(18, 24, 10, MID)
    for x, y, dx, dy in ((7,10,-1,-.3),(13,8,-1,-.5),(14,7,1,-.6),(19,9,-.8,-1),(22,11,1,-.5),(11,11,-1,.1)):
        thorn(im, x, y, dx, dy, 3)
    for x, y in ((2,14),(27,13),(8,15)):   # cut bits on the ground
        line(im, [(x, y), (x+2, y-1)], WOOD[2]); put(im, x+1, y-2, RED[4])
    tuft(im, 14, 8, 22, 7)
    return im

# ---------------- nests (fine, solid: ink outline) ----------------
def wasp_nest(empty=False):
    """grey paper nest, pear shaped, striped, hole at the bottom"""
    im = new(20, 26); cx = 10
    widths = [1,2,3,4,5,6,6,7,7,8,8,8,8,7,7,6,5,4,3]
    pal = [c('46453e'), c('68665c'), c('9a8d6c'), c('ae9468'), c('c7ae7c'), c('d9c48f')]
    if empty: pal = [c('292824'), c('46453e'), c('68665c'), c('7c796c'), c('8a8676'), c('a4a090')]
    for i, w in enumerate(widths):
        y = 4+i
        for x in range(cx-w, cx+w):
            u = (x-cx+.5)/w
            tone = 4 if u < -.45 else 3 if u < .1 else 2 if u < .6 else 1
            band = (y + int(abs(u)*2.4)) % 4     # curved paper layers
            if band == 0: tone -= 1
            if band == 1 and u < 0: tone += 1
            put(im, x, y, pal[max(0, min(5, tone))])
    for x, y in ((8,1),(9,2),(9,3),(10,3),(10,2)): put(im, x, y, WOOD[2])
    for y, x0, x1 in ((19,8,12),(20,8,12),(21,9,11)):
        for x in range(x0, x1): put(im, x, y, c('171319'))
    if empty:
        hole = [(10,11,13),(11,10,14),(12,9,15),(13,10,15),(14,10,14),(15,11,13),(16,11,12)]
        for y, x0, x1 in hole:
            for x in range(x0, x1): put(im, x, y, c('171319'))
            put(im, x0-1, y, pal[5]); put(im, x1, y, pal[1])
        for x, y in ((12,12),(11,14),(13,14)): put(im, x, y, pal[2])  # broken cells inside
        for x, y in ((5,21),(5,22),(14,20),(8,22),(9,22),(11,22),(12,22),(9,21),(10,21)): put(im, x, y, CLEAR)
        put(im, 6, 20, CLEAR)
    outline(im, INK, open_top=3)
    return im

def comb(im, x0, x1, top, bottom, skew, cells=True):
    """one tongue of honeycomb hanging from y=top"""
    cx = (x0+x1)/2; half = (x1-x0)/2
    for y in range(top, bottom+1):
        t = (y-top)/(bottom-top)
        w = half * (1 if t < .55 else math.sqrt(max(0, 1-((t-.55)/.47)**2)))
        for x in range(int(cx-w+skew*t+.5), int(cx+w+skew*t+.5)):
            u = (x-cx-skew*t)/(half+.01)
            body = GOLD[3] if u < -.35 else GOLD[2] if u < .5 else GOLD[1]
            col = body
            if cells:
                row = (y-top)//2; k = (x + (row % 2)*2) % 4
                if (y-top) % 2 == 1 and k in (1, 2): col = GOLD[0] if u > -.35 else GOLD[1]
                elif k == 0: col = GOLD[2] if u < -.35 else GOLD[1]
            put(im, x, y, col)

def bee_nest(taken=False):
    im = new(26, 26)
    if not taken:
        comb(im, 2, 9, 4, 18, -1)
        comb(im, 16, 24, 4, 19, 1)
        comb(im, 7, 19, 3, 23, 0)
    else:
        comb(im, 2, 8, 4, 10, 0)
        comb(im, 8, 18, 3, 8, 0)
        comb(im, 17, 23, 4, 13, 0)
        for x, y in ((3,11),(4,10),(5,11),(9,9),(12,9),(13,8),(16,9),(19,14),(21,14),(22,13),(6,10)):
            put(im, x, y, GOLD[1])
    # wax cap where it is stuck to the trunk
    for x in range(3, 23):
        put(im, x, 3, WOOD[4]);
        if x % 3: put(im, x, 2, WOOD[3])
    for x in (6, 13, 19): put(im, x, 1, WOOD[2])
    for x, y in ((4,4),(5,4),(11,4),(12,4),(10,5),(8,4)): put(im, x, y, GOLD[4])
    outline(im, INK, open_top=3)
    # ink seams between the tongues
    if not taken:
        for y in range(6, 19): put(im, 7 - (y > 12), y, c('453120')); put(im, 18 + (y > 12), y, c('453120'))
    return im

# ---------------- insects (fine) ----------------
def sprite(rows, pal):
    im = new(max(map(len, rows)), len(rows))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != '.': put(im, x, y, pal[ch])
    return im

IP = {'K': INK, 'Y': c('ffd56c'), 'O': c('eb9638'), 'R': c('c45a2a'), 'W': c('f4eeda'), 'w': c('a8ccc8'),
      'B': c('453120'), 'A': c('b48854'), 'T': c('e6cc90')}
# wasp faces left: big, narrow waist, hard black and yellow, long red sting
W_BODY = ['.KK.KK.KKKK...',
          'KYYKOOKYKYKY..',
          'KKYKOOKKYKYKY.',
          '.KK.KK.KOKOKRR',
          '.K..K...KKK..R']
WINGS = {'up':   ['...ww.........', '..wWWw........', '..wWWWw.......', '...wWWw.......', '....ww........'],
         'mid':  ['..............', '..............', '...wwwwww.....', '...wWWWWWw....', '....wwwww.....'],
         'down': ['..............', '..............', '..............', '....wwww......', '....wWWWw.....']}
def wasp(pose):
    im = new(14, 10)
    im.alpha_composite(sprite(W_BODY, IP), (0, 4))
    wing = sprite(WINGS[pose], IP)
    if pose == 'down':
        im.alpha_composite(wing, (0, 5))
    else:
        im.alpha_composite(wing, (0, 0))
    return im
# bee: small, round, fuzzy, honey brown, short wings, no sting showing
def bee(up):
    im = new(8, 7)
    body = ['..BAAB..', 'KBTATBAB', 'BBAATBAB', '.BBABBB.', '..K.K...']
    im.alpha_composite(sprite(body, IP), (0, 2))
    wing = sprite(['...WW...', '..wWWw..', '...ww...'] if up else ['........', '...wwww.', '...wWWWw'], IP)
    im.alpha_composite(wing, (0, 0))
    return im

def swarm(frame):
    im = new(46, 36)
    spots = [(2,6,0),(19,0,1),(31,9,1),(10,17,0),(26,21,0),(4,26,1),(33,27,1)]
    poses = ['up', 'mid', 'down', 'mid']
    for i, (x, y, fl) in enumerate(spots):
        w = wasp(poses[(i+frame*2) % 4])
        if fl: w = w.transpose(Image.FLIP_LEFT_RIGHT)
        im.alpha_composite(w, (x + (frame*((i % 3)-1)), y + frame*(1 if i % 2 else -1) * (y > 1)))
    for x, y in ((17,12),(30,3),(22,31),(2,19),(42,22)):   # buzz marks
        put(im, x+frame, y, INK); put(im, x+2+frame, y-1, INK)
    return im

# ---------------- honeycomb items ----------------
def honey_shape(w, h, poly, holes_step, side=None):
    im = new(w, h)
    d = ImageDraw.Draw(im)
    if side: d.polygon(side, fill=GOLD[0])
    m = Image.new('1', (w, h), 0); ImageDraw.Draw(m).polygon(poly, fill=1)
    sx, sy = holes_step
    for y in range(h):
        for x in range(w):
            if not m.getpixel((x, y)): continue
            row = y//sy; k = (x + (row % 2)*(sx//2)) % sx
            u = (x/w + y/h)/2
            col = GOLD[3] if u < .5 else GOLD[2]
            if y % sy == 0 or k == 0: col = GOLD[3] if u < .62 else GOLD[2]
            elif y % sy == sy-1 or k == sx-1: col = GOLD[2] if u < .5 else GOLD[1]
            else: col = GOLD[1] if u < .55 else GOLD[0]
            put(im, x, y, col)
    return im

def honey_icon():
    top = [(3,7),(8,3),(19,5),(20,14),(15,16),(11,14),(8,17),(3,15)]
    side = [(x, y+4) for x, y in top]
    im = honey_shape(24, 24, top, (4, 3), side + top[::-1])
    d = ImageDraw.Draw(im); d.polygon(side, fill=GOLD[0]);
    body = honey_shape(24, 24, top, (4, 3)); im.alpha_composite(body)
    for x, y in ((4,7),(5,6),(6,5),(8,4),(9,4),(10,4),(5,8)): put(im, x, y, GOLD[4])
    for x, y0, y1 in ((6,20,21),(17,19,21)):   # drips
        for y in range(y0, y1+1): put(im, x, y, GOLD[2])
        put(im, x, y0, GOLD[3])
    outline(im, INK)
    return im

def honey_ground():
    top = [(3,3),(8,2),(14,3),(15,6),(11,7),(9,9),(4,8),(2,5)]
    im = new(20, 14)
    d = ImageDraw.Draw(im)
    d.polygon([(x, y+2) for x, y in top], fill=GOLD[0])
    im.alpha_composite(honey_shape(20, 14, top, (4, 3)))
    for x, y in ((4,3),(5,3),(6,3),(8,3)): put(im, x, y, GOLD[4])
    outline(im, INK)
    for x, y in ((16,10),(17,10),(3,12)): put(im, x, y, GOLD[2])
    put(im, 16, 11, GOLD[1]); put(im, 17, 9, GOLD[3])
    return im

# ---------------- save ----------------
FINE = {'wasp_nest': wasp_nest(), 'wasp_nest_empty': wasp_nest(True), 'bee_nest': bee_nest(), 'bee_nest_taken': bee_nest(True),
        'wasp_1': wasp('up'), 'wasp_2': wasp('mid'), 'wasp_3': wasp('down'), 'wasp_swarm_1': swarm(0), 'wasp_swarm_2': swarm(1),
        'bee_1': bee(True), 'bee_2': bee(False), 'honeycomb_icon': honey_icon(), 'honeycomb_ground': honey_ground()}
COARSE = {'thorn_1': thorn_a(), 'thorn_2': thorn_b(), 'thorn_stump': thorn_stump()}
for k, v in list(FINE.items()) + list(COARSE.items()):
    v.save(os.path.join(HERE, k + '.png'))

def up(im, n): return im.resize((im.width*n, im.height*n), Image.NEAREST)
def font(s):
    try: return ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf', s)
    except OSError: return ImageFont.load_default()
GRASS = c('66803e')

def sheet():
    im = Image.new('RGBA', (1280, 1100), GRASS)
    d = ImageDraw.Draw(im)
    def label(x, y, t): d.text((x, y), t, font=font(22), fill=(255,255,255,255), stroke_width=3, stroke_fill=INK)
    def place(img, x, y, n=8):
        im.alpha_composite(up(img, n), (x, y))
    label(20, 10, 'Thorn bush 1 (new)'); label(440, 10, 'Thorn bush 2 (spears)'); label(820, 10, 'Cut stump')
    place(COARSE['thorn_1'], 20, 50); place(COARSE['thorn_2'], 450, 40); place(COARSE['thorn_stump'], 850, 180)
    label(20, 355, 'Wasp nest'); label(230, 355, 'Empty'); label(480, 355, 'Bee nest'); label(760, 355, 'Comb taken')
    place(FINE['wasp_nest'], 20, 395); place(FINE['wasp_nest_empty'], 230, 395)
    place(FINE['bee_nest'], 460, 395); place(FINE['bee_nest_taken'], 750, 395)
    label(20, 630, 'Wasp: 3 flying frames'); label(560, 630, 'Bee: 2 frames'); label(880, 630, 'Small angry swarm')
    for i, k in enumerate(('wasp_1', 'wasp_2', 'wasp_3')): place(FINE[k], 20+i*150, 690, 9)
    place(FINE['bee_1'], 560, 720, 9); place(FINE['bee_2'], 660, 720, 9)
    place(FINE['wasp_swarm_1'], 880, 670)
    label(20, 860, 'Honeycomb: item icon'); label(360, 860, 'Honeycomb on the ground')
    place(FINE['honeycomb_icon'], 40, 895); place(FINE['honeycomb_ground'], 380, 920)
    im.convert('RGB').save(os.path.join(HERE, 'sheet_enlarged.png'))

def scene():
    # real game size: coarse art x3, fine art x2
    W, H = 1360, 640
    im = Image.new('RGBA', (W, H), GRASS)
    r = random.Random(4)
    def lib(p): return Image.open(os.path.join(ROOT, p)).convert('RGBA')
    for _ in range(150):
        t = new(9, 5); tuft(t, 4, 1, 7, r.randrange(999))
        im.alpha_composite(up(t, 3), (r.randrange(0, W-30), r.randrange(0, H-20)))
    d = ImageDraw.Draw(im, 'RGBA')
    things = []   # (foot_y, image, x, shadow width)
    def add(img, n, fx, fy, sh=0.7):
        b = up(img, n); things.append((fy, b, fx - b.width//2, fy - b.height, sh))
    trees = lib('.claude/worktrees/overnight/art/trees/trees.png').crop((204, 155, 364, 334))
    tree = trees.crop(trees.getbbox())
    add(tree, 3, 760, 560, 0.45)
    add(tree, 3, 1150, 540, 0.45)
    for k, x, y in (('thorn_1', 190, 250), ('thorn_2', 285, 285), ('thorn_1', 150, 330), ('thorn_2', 205, 390), ('thorn_1', 300, 365),
                    ('thorn_stump', 275, 450)):
        img = COARSE[k]
        if (x, y) == (300, 365): img = img.transpose(Image.FLIP_LEFT_RIGHT)
        add(img, 3, x, y, 0.8)
    bush = lib('art-lab/4-plants-rivers-and-lake/bush_1.png'); add(bush, 3, 420, 170, 0.8)
    berry = lib('art-lab/4-plants-rivers-and-lake/berry_2.png'); add(berry, 3, 470, 560, 0.8)
    s = lib('art/review/visual-foundation-01/sprites/survivors-26.png').crop((0, 0, 40, 48))
    s = s.crop(s.getbbox())
    add(s.transpose(Image.FLIP_LEFT_RIGHT), 2, 390, 350, 0.9)
    add(s, 2, 660, 572, 0.9)
    for fy, b, x, y, sh in sorted(things, key=lambda t: t[0]):
        if sh:
            w = b.width*sh
            d.ellipse((x+b.width/2-w/2, fy-9, x+b.width/2+w/2, fy+7), fill=(20, 30, 20, 80))
        im.alpha_composite(b, (x, y))
    def at(img, x, y, fl=False):
        if fl: img = img.transpose(Image.FLIP_LEFT_RIGHT)
        im.alpha_composite(up(img, 2), (x, y))
    # wasp nest on the trunk, at head height (survivor head is about 48 px above the feet)
    nx, ny = 735, 560-80
    at(FINE['wasp_nest'], nx, ny)
    at(FINE['wasp_swarm_1'], nx-78, ny-34)
    at(FINE['wasp_1'], nx+52, ny-18, True); at(FINE['wasp_2'], nx+42, ny+40, True); at(FINE['wasp_3'], nx-22, ny-52)
    bx, by = 1124, 540-84
    at(FINE['bee_nest'], bx, by)
    for x, y, f, fl in ((-22,6,1,0),(66,14,2,1),(12,52,1,1),(60,-18,2,0),(-34,40,2,0)):
        at(FINE['bee_%d' % f], bx+x, by+y, fl)
    at(FINE['honeycomb_ground'], 1060, 556)
    def label(x, y, t): d.text((x, y), t, font=font(18), fill=(255,255,255,255), stroke_width=3, stroke_fill=INK)
    label(16, 12, 'Real game size')
    im.convert('RGB').save(os.path.join(HERE, 'scene_game_size.png'))

def compare():
    a = Image.open(os.path.join(HERE, '_game_bush_1.png')).convert('RGBA')
    b = Image.open(os.path.join(HERE, '_game_bush_2.png')).convert('RGBA')
    s = Image.open(os.path.join(ROOT, 'art/review/visual-foundation-01/sprites/survivors-26.png')).convert('RGBA').crop((0, 0, 40, 48))
    s = s.crop(s.getbbox())
    row = [(a, 3, 'Game bush'), (COARSE['thorn_1'], 3, 'New thorn bush 1'), (b, 3, 'Game bush'), (COARSE['thorn_2'], 3, 'Thorn bush 2'), (s, 2, 'Survivor')]
    im = Image.new('RGBA', (1100, 640), GRASS)
    d = ImageDraw.Draw(im)
    def label(x, y, t, z=18): d.text((x, y), t, font=font(z), fill=(255,255,255,255), stroke_width=3, stroke_fill=INK)
    label(16, 10, 'Real game size', 22); label(16, 250, 'Enlarged', 22)
    x = 30
    for img, n, t in row:
        g = up(img, n); im.alpha_composite(g, (x, 180-g.height)); label(x, 195, t); x += g.width + 70
    x = 30
    for img, n, t in row[:3]:
        g = up(img, 7 if n == 3 else 5); im.alpha_composite(g, (x, 570-g.height)); label(x, 585, t); x += g.width + 40
    im.convert('RGB').save(os.path.join(HERE, 'thorn_compare.png'))

sheet(); scene(); compare()
print('ok')
