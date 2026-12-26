# Draft height art for Beyond the Reef. 1 px = 2 world units. Run: python3 -I height.py <reference_dir> <repo_art_dir> <out_dir>
import sys, math, random
import numpy as np
from PIL import Image, ImageDraw
REF, ART, OUT = sys.argv[1:4]
def load(p): return Image.open(p).convert('RGBA')
def hx(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
STONE = [hx(c) for c in ('35342f', '46453e', '57554c', '68665c', '7c796c', '8a8676', 'a4a090')]
MEADOW, BOULDER, SAND = (104,128,63), (134,143,104), (208,185,135)
def up(c, k=1.0): return (min(255,int(c[0]*(1+.09*k))+int(3*k)), min(255,int(c[1]*(1+.07*k))+int(2*k)), min(255,int(c[2]*(1+.03*k))))
def mul(c, f): return (int(c[0]*f[0]), int(c[1]*f[1]), int(c[2]*f[2]))
MOSS = [(60,86,50), (86,112,58), (112,140,68)]
def chk(x, y): return (x + y) & 1

class Piece:
    """stone tones plus a colour overlay; baked to an RGBA sprite"""
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.t = np.full((h, w), np.nan); s.over = np.zeros((h, w, 4), np.uint8)
    def px(s, x, y, c):
        if 0 <= x < s.w and 0 <= y < s.h: s.over[y, x] = (*c, 255)
    def rock(s, cx, cy, rx, ry, rng, light=0.0, p=2.6, moss=0.0):
        n = 9
        ang = [i/n*6.283 + rng.uniform(-.22,.22) for i in range(n)]
        pts = []
        for a in ang:
            ca, sa = math.cos(a), math.sin(a); r = rng.uniform(.86, 1.1)
            pts.append((cx + rx*r*math.copysign(abs(ca)**(2/p), ca), cy + ry*r*math.copysign(abs(sa)**(2/p), sa)))
        im = Image.new('1', (s.w, s.h)); ImageDraw.Draw(im).polygon(pts, fill=1); m = np.array(im)
        if not m.any(): return
        # faceted faces: one flat tone each, lit from the upper left
        seeds = [(-.55,-.6), (.05,-.45), (.6,-.1), (-.45,.25), (.15,.45), (.55,.6)]
        seeds = [(a+rng.uniform(-.22,.22), b+rng.uniform(-.22,.22)) for a, b in seeds]
        tone = [3.55 - 1.15*a - 1.25*b + rng.uniform(-.4,.4) + light for a, b in seeds]
        m2 = np.pad(m, 2)
        def inside(x, y): return m2[y+2, x+2]
        for y, x in zip(*np.nonzero(m)):
            nx, ny = (x-cx)/rx, (y-cy)/ry
            k = min(range(6), key=lambda i: (nx-seeds[i][0])**2 + (ny-seeds[i][1])**2 + .9*(nx-seeds[i][0])*(ny-seeds[i][1]))
            t = tone[k] - .15*nx - .25*ny
            if not inside(x, y+1) or not inside(x+1, y): t = min(t - 1.5, 2.2 + light)
            elif not inside(x, y+2): t -= .6
            elif not inside(x, y-1) or not inside(x-1, y): t += .9
            s.t[y, x] = t
        # soft shadow this rock throws on the stone behind it
        sh = np.zeros_like(m)
        sh[2:, 1:] = m[:-2, :-1]; sh[1:, :] |= m[:-1, :]
        sh &= ~m & ~np.isnan(s.t)
        s.t[sh] -= 1.35
        s.over[m] = 0
        if rng.random() < moss:
            mx, my = cx + rng.uniform(-.55,.2)*rx, cy - ry*rng.uniform(.5,.85)
            for _ in range(int(rx*1.6)):
                x, y = int(rng.gauss(mx, rx*.28)), int(rng.gauss(my, 1.3))
                if 0 <= x < s.w and 0 <= y < s.h and m[y, x]:
                    s.px(x, y, MOSS[2] if y < my else MOSS[1]); 
                    if y+1 < s.h and m[y+1, x]: s.px(x, y+1, MOSS[0] if y >= my else MOSS[1])
    def crack(s, x, y, n, rng):
        for i in range(n):
            if 1 <= x < s.w-1 and 0 <= y < s.h and not np.isnan(s.t[y, x]):
                s.t[y, x] = 0 if i < n*.6 else 1
                if not np.isnan(s.t[y, x+1]) and i % 3: s.t[y, x+1] = max(s.t[y, x+1], 5.0)
            y += 1; x += rng.choice((-1,0,0,0,1))
    def bake(s):
        out = np.zeros((s.h, s.w, 4), np.uint8)
        for y, x in zip(*np.nonzero(~np.isnan(s.t))):
            t = s.t[y, x]; i = math.floor(t); f = t - i
            if f > .62 or (f > .38 and chk(x, y)): i += 1
            out[y, x] = (*STONE[max(0, min(6, i))], 255)
        o = s.over[..., 3] > 0; out[o] = s.over[o]
        return Image.fromarray(out)

def tuft(P, x, y, c, rng, h=4):
    for dx in (-2, 0, 2):
        hh = rng.randint(2, h)
        for i in range(hh):
            P.px(x+dx+(1 if dx > 0 and i > hh//2 else -1 if dx < 0 and i > hh//2 else 0), y-i, mul(c,(.68,.74,.75)) if i < 2 else (up(c,1.4) if i == hh-1 else c))

def lip(P, grass, rng, base=8, x0=0, x1=None):
    """grass hanging over the top edge"""
    x1 = P.w if x1 is None else x1
    d = base; hang = [0]*P.w
    for x in range(x0, x1):
        d = max(base-2, min(base+2, d + rng.choice((-1,0,0,1)))); hang[x] = d
    for _ in range(max(2, (x1-x0)//11)):
        c = rng.randint(x0+2, x1-3); L = rng.randint(3, 8)
        for k in range(-2, 3): hang[c+k] += max(0, L - abs(k)*2 - rng.randint(0,1))
    for x in range(x0, x1):
        d = hang[x]; edge = min(x-x0, x1-1-x)
        for y in range(0, d):
            if y < 2 and (edge < 3 or rng.random() < .4): continue
            c = grass
            if y >= d-4: c = up(grass, 1.6)            # crest catches the light
            if y >= d-2: c = mul(grass, (.72,.78,.72))  # blades turning under
            if y == d-1: c = mul(grass, (.55,.64,.66))
            if y < d-4 and rng.random() < .06: c = mul(grass, (.85,.88,.85))
            if y == 1 and not chk(x, y): continue
            P.px(x, y, c)
        for y in range(d, min(P.h, d+3)):               # shadow under the overhang
            if not np.isnan(P.t[y, x]) and not (y == d+2 and chk(x, y)): P.t[y, x] -= 1.6
    for x in range(x0+3, x1-3, rng.randint(6, 9)):
        if rng.random() < .55: tuft(P, x, hang[x]-5, grass, rng, 4)

def front(w, h, seed, grass, light=0.0, side=0):
    """side: +1 outer corner (turns away on the right), -1 inner corner"""
    rng = random.Random(seed); P = Piece(w, h)
    pad = 6
    # dark mass behind so no gaps show
    for y in range(11, h-4):
        a = rng.randint(2,5); b = w - rng.randint(2,5)
        for x in range(a, b): P.t[y, x] = 1.7 + light
    cols = 2 if w < 36 else 3
    cuts = [2] + sorted(int(w*(i/cols) + rng.randint(-4,4)) for i in range(1, cols)) + [w-2]
    order = list(range(cols)); rng.shuffle(order)
    for i in order:
        a, b = cuts[i], cuts[i+1]; cx = (a+b)/2
        l = light + (side and -1.4*side*((cx/w-.5)*2) if side else 0)
        split = rng.random()
        top = rng.randint(1, 9)
        if split < .68:   # two stacked blocks with a ledge
            mid = rng.randint(int(h*.34), int(h*.7))
            P.rock(cx+rng.uniform(-1,1), (top+mid)/2+1, (b-a)/2+2.5, (mid-top)/2+1, rng, l+.3, 2.8, .3)
            P.rock(cx+rng.uniform(-2,2), (mid+h-4)/2, (b-a)/2+3, (h-4-mid)/2+1.5, rng, l-.2, 2.7, .2)
        else:
            P.rock(cx, (top+h-5)/2, (b-a)/2+2.5, (h-5-top)/2, rng, l, 3.0, .3)
    for _ in range(rng.randint(1,3)):   # fallen blocks leaning at the foot
        rx = rng.uniform(4.5, 9); ry = rx*rng.uniform(.6,.85)
        cx = rng.uniform(rx+1, w-rx-1)
        P.rock(cx, h-ry-1.5, rx, ry, rng, light+.15+(side and -1.2*side*((cx/w-.5)*2) if side else 0), 2.4, .5)
    P.crack(rng.randint(8, w-9), rng.randint(11, 18), rng.randint(9, 18), rng)
    for y in range(h):    # darker toward the foot
        P.t[y] += np.interp(y, [0, h*.35, h*.75, h], [.45, .2, -.25, -.55])
    lip(P, grass, rng)
    for _ in range(rng.randint(2,4)):
        tuft(P, rng.randint(3, w-4), h-rng.randint(1,2), mul(grass,(.9,.95,.9)), rng, 6)
    return P.bake()

def shoulder(seed, grass, side):
    """side -1 = left (lit), +1 = right (dark)"""
    rng = random.Random(seed); w, h = 40, 34; P = Piece(w, h)
    l = .55 if side < 0 else -1.5
    X = lambda x: x if side < 0 else w-1-x
    for cx, cy, rx, ry in ((29,9,10,8), (19,13,10,9), (31,20,9,9), (12,21,9,8), (23,25,11,8), (7,28,6,5), (34,30,5,4)):
        P.rock(X(cx+rng.uniform(-2,2)), cy+rng.uniform(-2,2), rx*rng.uniform(.85,1.1), ry*rng.uniform(.85,1.1), rng, l, 2.7, .3)
    for x, y in ((24,6),(31,5),(36,13),(15,9),(35,8)):
        tuft(P, X(x+rng.randint(-2,2)), y+rng.randint(0,3), grass, rng, 5)
    tuft(P, X(rng.randint(8,20)), 33, grass, rng, 6)
    return P.bake()

def back(seed, grass):
    rng = random.Random(seed); w, h = 40, 40; P = Piece(w, h)
    spots = [(8,22,8,6), (22,19,10,8), (34,24,7,6), (15,30,7,5), (29,31,8,5), (6,34,4,3)]
    for cx, cy, rx, ry in spots:
        P.rock(cx+rng.uniform(-3,3), cy+rng.uniform(-3,3), rx*rng.uniform(.75,1.05), ry*rng.uniform(.75,1.1), rng, .1, 2.4, .3)
    for _ in range(9):
        tuft(P, rng.randint(3,36), rng.randint(27,38), grass, rng, 5)
    return P.bake()

EARTH = [(108,88,62), (134,110,76), (156,132,92), (176,154,110), (192,173,128)]
def slope(seed, grass, horiz=False):
    """horiz=False: climbs up the screen. horiz=True: climbs to the left, on a right hand side."""
    rng = random.Random(seed); w, h = (64, 74) if horiz else (80, 66)
    P = Piece(w, h); floor = Image.new('RGBA', (w, h)); f = floor.load()
    L = w if horiz else h
    lo, hi, j0, j1 = (13, 57, 0, 0) if horiz else (18, 62, 0, 0)
    for i in range(L):          # i runs from the top of the climb to the foot
        u = i/(L-1)
        j0 = max(-3, min(3, j0+rng.choice((-1,0,0,1)))); j1 = max(-3, min(3, j1+rng.choice((-1,0,0,1))))
        flare = int(max(0, u-.72)*22)
        a, b = lo+j0-flare, hi+j1+flare
        for c in range(max(0,a), min((h if horiz else w)-1,b)+1):
            v = 3.7 - 2.3*u + rng.uniform(-.25,.25) - (1.0 if c < a+5 else 0) - (.3 if c > b-3 else 0)
            x, y = (i, c) if horiz else (c, i)
            if x >= w or y >= h: continue
            k = max(0, min(4, int(v + (.5 if chk(x,y) else 0))))
            fade = min(i, L-1-i) / 12
            if fade < 1 and ((x*7+y*13) % 11)/11 > fade: continue
            if c in (a, b) and chk(x,y): continue
            f[x, y] = (*EARTH[k], 255)
    d = ImageDraw.Draw(floor)
    for i, c, r in ((14,26,6), (24,40,5), (31,22,4), (39,33,7), (49,42,4), (55,25,5)):   # trodden flat stones, never evenly spaced
        i += rng.randint(-2,2); c += rng.randint(-3,3)
        x, y = (i, c+3) if horiz else (c+8, i)
        d.ellipse([x-r, y-r//2+1, x+r, y+r//2+1], fill=(*EARTH[0], 255))
        d.ellipse([x-r, y-r//2, x+r-1, y+r//2], fill=(*STONE[5], 255))
        d.line([x-r+2, y-r//2, x+1, y-r//2], fill=(*STONE[6], 255))
    for i in range(0, L, 1):    # grass creeping in from both edges
        for c, s in ((lo, 1), (hi, -1)):
            if rng.random() < .17:
                cc = c + s*rng.randint(0, 6)
                x, y = (i, cc) if horiz else (cc, i)
                for dx, dy in ((0,0),(1,-1),(-1,-1),(0,-2),(2,0)):
                    if 0 <= x+dx < w and 0 <= y+dy < h and f[x+dx, y+dy][3]: f[x+dx, y+dy] = (*(grass if dy > -2 else up(grass,1.4)), 255)
    # rock flanks
    if horiz:
        for i in range(8, 58, 9):
            P.rock(i+rng.uniform(-2,2), 10+rng.uniform(-2,2), rng.uniform(6,8), rng.uniform(5,7), rng, -.3, 2.7, .25)
        for i in range(8, 58, 9):
            P.rock(i+rng.uniform(-2,2), 61+rng.uniform(-2,2), rng.uniform(6,8.5), rng.uniform(6,7), rng, .2, 2.7, .25)
    else:
        for i, dx, rr in ((15,5,6.5), (22,1,5), (28,8,8.5), (37,2,6), (43,6,9), (52,3,7), (57,9,4)):
            P.rock(dx+9+rng.uniform(-1,1), i+rng.uniform(-1,1), rr, rr*rng.uniform(.65,.85), rng, -.7, 2.5, .3)
        for i, dx, rr in ((14,58,5.5), (21,62,7.5), (31,57,6), (36,62,8), (46,59,9.5), (54,63,6), (58,55,4.5)):
            P.rock(dx+7+rng.uniform(-1,1), i+rng.uniform(-1,1), rr, rr*rng.uniform(.65,.85), rng, .5, 2.5, .3)
        for x, y in ((20,13), (58,12), (22,34), (59,27), (24,55), (55,57)):
            tuft(P, x, y, grass, rng, 4)
        for x in (5, 59):
            tuft(P, x+rng.randint(-2,2), 12, grass, rng, 6); tuft(P, x, 62, grass, rng, 6)
    floor.alpha_composite(P.bake())
    return floor

# ---------- the set
def make_set(grass):
    S = {}
    for i, (w, h) in enumerate(((40,44), (32,46), (44,42), (28,40), (36,45), (42,43))):
        S['cliff_front_%d' % (i+1)] = front(w, h, 11+i*7, grass)
    for i in (1, 2):
        S['cliff_left_%d' % i] = shoulder(100+i, grass, -1)
        S['cliff_right_%d' % i] = shoulder(200+i, grass, 1)
        S['cliff_back_%d' % i] = back(300+i*3, grass)
    S['cliff_corner_out'] = front(40, 44, 401, grass, side=1)
    S['cliff_corner_in'] = front(40, 44, 502, grass, side=-1)
    S['slope_1'] = slope(7, grass)
    S['slope_side'] = slope(9, grass, True)
    return S

# ---------- ground and props
rg = load(REF+'/rock_group_1.png'); rg2 = load(REF+'/rock_group_2.png'); pile = load(REF+'/rock_pile.png')
flat = load(REF+'/flat_rock.png'); peb = load(REF+'/pebbles.png'); man = load(REF+'/survivor-17px.png')
grain = np.asarray(Image.open(REF+'/grain.png').convert('L'), float)
decor = load(ART+'/decor.png'); water = np.asarray(Image.open(ART+'/water.png').convert('RGB'), float)/255
def cut(box):
    s = decor.crop(box); return s.crop(s.getbbox())
crown = cut((727,255,847,367)); crown2 = cut((848,255,946,350))
TRUNK = decor.crop((208,372,250,420)); TRUNK = TRUNK.crop(TRUNK.getbbox())

def vnoise(W, H, cell, seed):
    r = np.random.RandomState(seed)
    g = (r.rand(H//cell+2, W//cell+2)*255).astype(np.uint8)
    return np.asarray(Image.fromarray(g).resize(((W//cell+2)*cell, (H//cell+2)*cell), Image.BICUBIC), float)[:H,:W]/255
def dither_of(W, H):
    B = (np.array([0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5]).reshape(4,4)+.5)/16
    return np.tile(B, (H//4+1, W//4+1))[:H,:W]

def ground(W, H, base, seed):
    rng = random.Random(seed); n = vnoise(W,H,40,seed); n2 = vnoise(W,H,14,seed+1); D = dither_of(W,H)
    a = np.zeros((H,W,3), np.uint8); a[:] = base
    a[n*.75+n2*.25 + (D-.5)*.14 < .36] = mul(base, (.86,.88,.92))
    a[n*.75+n2*.25 + (D-.5)*.14 > .70] = up(base, .7)
    im = Image.fromarray(a).convert('RGBA'); d = ImageDraw.Draw(im)
    for _ in range(W*H//420):
        x, y = rng.randrange(W), rng.randrange(H)
        c = mul(base, (.78,.82,.8)) if rng.random() < .55 else up(base, 1.1)
        d.point([(x,y-1),(x+2,y-1),(x+1,y),(x+1,y+1)] if rng.random()<.5 else [(x,y),(x+1,y)], fill=(*c,255))
    return im
def tufts(im, n, base, seed, mask=None):
    rng = random.Random(seed); P = Piece(im.width, im.height)
    for _ in range(n):
        x, y = rng.randrange(4, im.width-4), rng.randrange(6, im.height-2)
        if mask is None or mask[y, x]: tuft(P, x, y, up(base,.3) if rng.random()<.5 else mul(base,(.9,.94,.9)), rng, 4)
    im.alpha_composite(P.bake())
def put(im, s, x, y):       # s drawn with its bottom middle at x, y
    im.alpha_composite(s, (int(x - s.width//2), int(y - s.height)), ) if int(x-s.width//2) >= 0 and int(y-s.height) >= 0 else im.paste(s, (int(x-s.width//2), int(y-s.height)), s)
def shade(im, m, f=(.74,.76,.84)):
    a = np.array(im); a[m, :3] = (a[m, :3]*np.array(f)).astype(np.uint8); return Image.fromarray(a)
def ellipse_shadow(im, x, y, rx, ry):
    W, H = im.size; yy, xx = np.mgrid[0:H, 0:W]
    return shade(im, ((xx-x)/rx)**2 + ((yy-y)/ry)**2 < 1, (.76,.8,.84))
def person(im, x, y):
    im = ellipse_shadow(im, x+1, y, 6, 2.6); put(im, man, x, y+1); return im
def tree(im, x, y):
    im = ellipse_shadow(im, x+14, y+2, 44, 15)
    put(im, TRUNK, x, y+3)
    put(im, crown2, x+30, y-22); put(im, crown, x-4, y-18)
    return im
def poly_mask(W, H, pts):
    m = Image.new('1', (W,H)); ImageDraw.Draw(m).polygon(pts, fill=1); return np.array(m)
def along(pts, step):
    """points spaced along a polyline"""
    out = []; carry = 0
    for (x0,y0),(x1,y1) in zip(pts, pts[1:]):
        L = math.hypot(x1-x0, y1-y0); d = carry
        while d < L:
            out.append((x0+(x1-x0)*d/L, y0+(y1-y0)*d/L)); d += step
        carry = d - L
    return out

def build(W, H, S, fronts=(), lefts=(), rights=(), backs=(), extra=(), seed=3):
    """one RGBA layer of edge pieces; runs are polylines of ground lines"""
    rng = random.Random(seed); lay = Image.new('RGBA', (W+120, H+120)); O = 60
    items = []
    def run(pts, names, step):
        last = None
        jx = 2 if step != 19 else 7
        for x, y in along(pts, step):
            n = rng.choice([k for k in names if k != last]); last = n
            items.append((y + rng.randint(-4,3), x + rng.randint(-jx,jx), S[n]))
    for pts in backs: run(pts, ['cliff_back_1','cliff_back_2'], 30)
    for pts in lefts: run(pts, ['cliff_left_1','cliff_left_2'], 19)
    for pts in rights: run(pts, ['cliff_right_1','cliff_right_2'], 19)
    for it in items: put(lay, it[2], it[1]+O, it[0]+O)
    items = []
    for pts in fronts:     # closer together on a slant, so the steps stay small
        for seg in zip(pts, pts[1:]):
            (x0,y0),(x1,y1) = seg
            run(list(seg), ['cliff_front_%d' % i for i in range(1,7)], 25 - 11*abs(y1-y0)/math.hypot(x1-x0,y1-y0))
    items += [(y, x, S[n]) for n, x, y in extra]
    for y, x, s in sorted(items, key=lambda t: t[0]): put(lay, s, x+O, y+O)
    return lay.crop((O, O, O+W, O+H))

def cast(im, lay, high):
    """short soft shadow to the right of and below the rock, never on the high ground"""
    a = np.array(lay)[..., 3] > 0
    def sh(dx, dy): 
        o = np.zeros_like(a); o[dy:, dx:] = a[:a.shape[0]-dy, :a.shape[1]-dx]; return o
    near = (sh(3,2) | sh(6,4) | sh(9,3)) & ~a & ~high
    far = (sh(8,6) | sh(10,7)) & ~a & ~high & ~near & (dither_of(*im.size) > .5)
    return shade(shade(im, near), far)

def foot_stones(im, pts, seed, every=44):
    rng = random.Random(seed)
    for x, y in along(pts, every):
        s = rng.choice((peb, peb, pile, peb, peb))
        put(im, s, x+rng.randint(-10,10), y+rng.randint(4,11))

def finish(im):
    a = np.array(im.convert('RGB')).astype(np.int16)
    H, W = a.shape[:2]
    g = np.tile(grain, (H//256+1, W//256+1))[:H,:W]
    a += ((g - g.mean())*.22).astype(np.int16)[..., None]
    return Image.fromarray(np.clip(a,0,255).astype(np.uint8))

# ---------- sea, ported from the sea plan's shader
def sea(im, shore_y, beach_w, t=1.6, seed=5):
    W, H = im.size; D = dither_of(W,H)
    X, Y = np.meshgrid(np.arange(W), np.arange(H))
    n1r, n1g = vnoise(W,H,90,seed), vnoise(W,H,90,seed+1); n2r, n2g = vnoise(W,H,24,seed+2), vnoise(W,H,24,seed+3)
    d = (Y - shore_y[None,:])*2.0 + (n1r-.5)*70 + (n2r-.5)*30 - 26
    reach = min(46, beach_w*.45); ph = (t/5 + n1g*.9) % 1
    sm = lambda x: x*x*(3-2*x)
    rise = np.where(ph < .38, sm(np.clip(ph/.38,0,1)), 1 - sm(np.clip((ph-.38)/.62,0,1)))
    front_ = 4 - (reach+4)*rise + (n2g-.5)*16
    a = np.array(im.convert('RGB'), float)/255
    def mix(m, col, al):
        al = np.broadcast_to(al, (H,W))[..., None]
        a[:] = np.where(m[..., None], a*(1-al) + np.asarray(col)*al, a)
    wet = np.clip((d+reach+12)/(reach+12), 0, 1)
    dry = np.where(ph > .38, 1 - .45*(ph-.38)/.62, .55)
    k = np.floor(wet*3*dry + D)/3
    mix(d < front_, (.45,.34,.22), np.clip(k*.52,0,1))
    mix((d < front_) & (ph > .38) & (ph < .85) & (np.abs(d+reach-(n2g-.5)*16) < 2.5) & (n2r > .55+(ph-.38)*.7), (.9,.95,.9), .35)
    j = D - .5; dd = d + (n1r-.5)*60
    sh, wa, sw, de = map(np.array, ((.545,.765,.69), (.392,.655,.624), (.247,.502,.533), (.133,.282,.376)))
    col = np.where((dd + j*60 >= 70)[...,None], wa, sh)
    col = np.where((dd + j*50 >= 190)[...,None], (wa+sw)/2, col)
    tile = water[(Y % 128), ((X + int(t*5)) % 128)]
    col = col + (tile - np.array((.18,.31,.365)))*.55
    al = np.where(d < 60, .62 + .33*np.clip(np.floor(d/60*3 + D)/3, 0, 1), 1.0)
    sp = (d/105 + t/5 + n1g*.9) % 1
    near = 1 - np.vectorize(lambda v: v*v*(3-2*v))(np.clip((d-90)/430, 0, 1))
    br = (sp > .955-.045*near) & (n2g > .60-.2*near) & (d > 30) & (near > 0)
    fa = np.where(D <= np.where(sp > .97, 1, .35+.4*near), .45+.55*near, 0)[...,None]
    col = np.where(br[...,None], col*(1-fa) + np.array((.86,.94,.9))*fa, col)
    trough = ~br & (sp < .10) & (n2g > .55-.22*near) & (d > 26) & (near > 0)
    col = np.where(trough[...,None], col*.9, col)
    edge = d - front_
    lace = (edge >= 5) & (edge < 26) & (n2r > .50 + edge*.006 + np.where(ph > .38, 0, .05)) & (D > .3)
    col = np.where(lace[...,None], (.86,.94,.9), col); col = np.where((edge < 5)[...,None], (.93,.97,.93), col)
    al = np.where(lace | (edge < 5), 1.0, al)[...,None]
    a = np.where((d >= front_)[...,None], a*(1-al) + col*al, a)
    return Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)).convert('RGBA'), d

def soft_bank(im, x0, x1, ytop, grass, depth=8, seed=8, earth=((150,122,84),(122,98,68),(96,76,56))):
    """low bank you can walk down: hanging grass, a little earth and roots. ytop = height of the edge per column"""
    rng = random.Random(seed); P = Piece(im.width, im.height); hang = 0
    for x in range(x0, x1):
        y0 = int(ytop[x]); taper = min(1, (x-x0)/10+.4)
        d = max(3, int(depth*taper) + rng.choice((-1,0,0,0,1)))
        for i in range(d):
            c = earth[0] if i < d*.45 else earth[1] if i < d*.8 else earth[2]
            if i == d-1 and chk(x, y0): continue
            P.px(x, y0+i, c)
        for i in range(d, d+4):     # shadow and crumbs on the sand
            if chk(x, y0+i) and (i < d+2 or rng.random() < .3): P.px(x, y0+i, earth[0] if rng.random()<.3 else (170,148,108))
        if rng.random() < .10:      # roots
            rx = x
            for i in range(1, d+2):
                P.px(rx, y0+i, (86,62,44)); P.px(rx+1, y0+i, (176,150,104)); rx += rng.choice((-1,0,1))
        hang = max(0, min(4, hang + rng.choice((-1,0,0,1))))
        P.px(x, y0-2, up(grass,1.6)); P.px(x, y0-1, up(grass,1.6) if chk(x,y0) else grass)
        for i in range(hang): P.px(x, y0+i, grass if i < hang-1 else mul(grass,(.66,.74,.7)))
    for x in range(x0+4, x1-3, 7):
        if rng.random() < .7: tuft(P, x+rng.randint(-2,2), int(ytop[x])+rng.randint(-1,1), grass, rng, 5)
    im.alpha_composite(P.bake())

# ---------- scenes
W, H = 427, 240
def scene_a(new):
    hi = up(BOULDER,1.4)
    S = make_set(hi)
    im = ground(W, H, BOULDER, 21); tufts(im, 120, BOULDER, 4)
    topedge = [(-20,108), (66,116)], [(122,120), (178,122), (236,104), (268,76)]
    top = poly_mask(W, H, [(-30,-30), (262,-30), (276,40), (270,76), (236,104), (178,122), (122,120), (66,116), (-30,108)])
    if new:
        g2 = ground(W, H, hi, 31); tufts(g2, 45, hi, 6)
        im.paste(g2, (0,0), Image.fromarray(top))
        lay = build(W, H, S, fronts=[[(-10,149),(52,157)], [(150,161),(176,162),(228,146)]],
                    rights=[[(262,-2),(276,30),(286,62),(278,96),(266,120)]], backs=[],
                    extra=[('cliff_corner_out', 250, 134), ('cliff_right_1', 270, 138), ('cliff_front_5', 232, 148), ('cliff_front_2', 57, 156), ('cliff_front_4', 140, 160)])
        im = cast(im, lay, top)
        im.alpha_composite(lay); sl = S['slope_1']
        im.alpha_composite(sl, (58, 108))
        foot_stones(im, [(0,150),(60,158)], 2); foot_stones(im, [(140,164),(228,150),(262,122),(272,70)], 9)
        put(im, pile, 40, 60); put(im, peb, 150, 40)
    put(im, rg, 66 if new else 66, 201); put(im, rg2, 396, 70); put(im, peb, 320, 190)
    im = person(im, 30, 107)          # on top, near the edge
    im = person(im, 99, 138)          # on the slope
    im = person(im, 186, 178)         # in front of the wall
    im = tree(im, 318, 186)
    return finish(im)

def scene_b(new):
    hi, low = MEADOW, mul(MEADOW, (.9,.92,.95))
    S = make_set(up(MEADOW,.6))
    X = np.arange(W)
    shore = 190 + 7*np.sin(X/57.0) + 4*np.sin(X/23.0+1)
    n = vnoise(W, 1, 18, 9)[0]
    if new:
        edge = np.where(X < 200, 132, 128 + (X-200)*.04 + 5*np.sin(X/31.0)) + (n-.5)*5
        edge = edge.astype(float)
        g = ground(W, H, up(MEADOW,.6), 41)
        sand = ground(W, H, SAND, 43)
        ytop = edge.copy(); ytop[:200] = 118
        m = np.arange(H)[:,None] < ytop[None,:]
        im = sand.copy(); im.paste(g, (0,0), Image.fromarray(m))
        tufts(im, 110, up(MEADOW,.6), 5, m)
        im, d = sea(im, shore, 120)
        high = poly_mask(W, H, [(-10,-10), (206,-10), (206,100), (-10,100)])
        lay = build(W, H, S, fronts=[[(-6,138),(70,143),(150,139),(180,132)]], extra=[('cliff_corner_out', 184, 133), ('cliff_right_2', 204, 134), ('cliff_right_1', 198, 122)])
        lay_a = np.array(lay); lay_a[:90] = lay_a[:90]; 
        im = cast(im, lay, high); im.alpha_composite(lay)
        soft_bank(im, 208, W, edge, up(MEADOW,.6), 9)
        foot_stones(im, [(10,146),(90,148),(190,140)], 4, 34)
        put(im, pile, 208, 140); put(im, rg2, 236, 134)
    else:
        m = np.arange(H)[:,None] < (128 + 4*np.sin(X/31.0) + (n-.5)*6)[None,:]
        im = ground(W, H, SAND, 43); g = ground(W, H, MEADOW, 41); im.paste(g, (0,0), Image.fromarray(m))
        tufts(im, 110, MEADOW, 5, m)
        d_ = ImageDraw.Draw(im)
        pts = [(-5,200), (150,212), (432,176)]
        d_.polygon(pts + [(432,245), (-5,245)], fill=(112,161,150,255))
        d_.line(pts, fill=(176,212,196,255), width=1)
        put(im, rg2, 236, 134)
    put(im, rg, 352, 62); put(im, peb, 300, 160); put(im, peb, 90, 172)
    im = person(im, 134, 74 if new else 74)
    im = person(im, 300, 182)
    im = tree(im, 44, 52)
    return finish(im)

def save(im, name): im.save('%s/%s.png' % (OUT, name))
def x3(im): return im.resize((im.width*3, im.height*3), Image.NEAREST)

if __name__ == '__main__':
    for sc, fn in (('a', scene_a), ('b', scene_b)):
        for new, tag in ((False,'today'), (True,'new')):
            save(fn(new), 'scene_%s_%s' % (sc, tag))
    S = make_set(up(MEADOW))
    for k, v in S.items(): save(v, k)
    # proof: the same pieces on a level line and on 20 and 45 degrees
    im = ground(660, 320, MEADOW, 61)
    lines = [[(16,100),(216,100)], [(250,80),(438,148)], [(478,80),(620,222)]]
    lay = build(660, 320, S, fronts=lines, seed=12)
    im = cast(im, lay, np.zeros((320,660), bool)); im.alpha_composite(lay)
    for i, x in enumerate((116, 330, 540)): im = person(im, x, (118, 134, 182)[i])
    save(finish(im), 'proof_angles')
    # the small hill
    hi = up(MEADOW); W2, H2 = 340, 220
    im = ground(W2, H2, MEADOW, 71); tufts(im, 60, MEADOW, 1)
    top = poly_mask(W2, H2, [(40,62), (90,38), (170,28), (250,40), (298,70), (300,108), (268,132), (190,142), (80,140), (38,116)])
    g2 = ground(W2, H2, hi, 72); tufts(g2, 40, hi, 2); im.paste(g2, (0,0), Image.fromarray(top))
    lay = build(W2, H2, S, backs=[[(44,82),(92,58),(170,48),(252,60),(300,90)]],
                lefts=[[(38,84),(36,118),(52,146)]], rights=[[(302,92),(298,136)]],
                fronts=[[(68,166),(84,170)], [(166,176),(222,174),(262,164)]],
                extra=[('cliff_corner_in',58,158), ('cliff_front_3',96,172), ('cliff_front_6',160,176), ('cliff_corner_out',284,154), ('cliff_front_1',258,168), ('cliff_right_1',284,166)], seed=8)
    a = np.array(lay); a[94:128, 268:W2] = 0; lay = Image.fromarray(a)
    im = cast(im, lay, top); im.alpha_composite(lay)
    a = np.array(im)
    im.alpha_composite(S['slope_1'], (88, 122)); im.alpha_composite(S['slope_side'], (262, 75))
    foot_stones(im, [(44,150),(92,174)], 3); foot_stones(im, [(164,180),(262,170),(312,140)], 5)
    put(im, flat, 170, 92); put(im, pile, 214, 78)
    for x, y in ((140,86), (128,158), (234,196)): im = person(im, x, y)
    save(finish(im), 'hill_small')
    # shore drop strip and river far bank
    W3, H3 = 320, 140; n = vnoise(W3, 1, 18, 19)[0]
    edge = 40 + 4*np.sin(np.arange(W3)/27.0) + (n-.5)*5
    im = ground(W3, H3, SAND, 81); g = ground(W3, H3, up(MEADOW,.6), 82)
    m = np.arange(H3)[:,None] < edge[None,:]; im.paste(g, (0,0), Image.fromarray(m)); tufts(im, 30, up(MEADOW,.6), 3, m)
    im, d = sea(im.crop((0,0,200,H3)), 92 + 5*np.sin(np.arange(200)/29.0), 110)
    soft_bank(im, 0, 200, edge[:200], up(MEADOW,.6))
    im = person(im, 60, 72); save(finish(im), 'shore_drop')
    im = ground(120, 70, up(MEADOW,.6), 83); edge = 26 + 3*np.sin(np.arange(120)/17.0)
    a = np.array(im); D = dither_of(120,70); Y = np.arange(70)[:,None]
    wm = Y >= (edge + 12)[None,:]; a[wm] = (100,152,142,255)
    a[wm & (Y >= (edge+22)[None,:] + D*8)] = (76,130,132,255)
    a[wm & (Y < (edge+16)[None,:])] = (64,100,96,255)
    a[wm & (((np.arange(120)[None,:]*3 + Y*11) % 97) < 2)] = (150,196,180,255)
    im = Image.fromarray(a)
    soft_bank(im, 0, 120, edge, up(MEADOW,.6), 12, 14, ((112,90,62),(88,70,50),(64,52,42)))
    save(finish(im), 'river_bank')
    names = [['cliff_front_%d' % i for i in range(1,7)] + ['cliff_corner_out','cliff_corner_in'],
             ['cliff_left_1','cliff_left_2','cliff_right_1','cliff_right_2','cliff_back_1','cliff_back_2','slope_1','slope_side']]
    sheet = ground(440, 160, MEADOW, 91)
    for j, row in enumerate(names):
        x = 6
        for n in row:
            y = 58 if j == 0 else 140
            sheet.alpha_composite(S[n], (x, y - S[n].height)); x += S[n].width + (6 if j == 0 else 4)
        if j == 0: sheet = person(sheet, x+8, 58)
    sheet = finish(sheet).convert('RGB')
    parts = [x3(sheet)] + [x3(Image.open('%s/%s.png' % (OUT, n))) for n in ('hill_small','shore_drop','river_bank','proof_angles')]
    hill, shore, river, proof = parts[1:]
    out = Image.new('RGB', (1980, parts[0].height + 660 + 960 + 90), (28,28,30)); d = ImageDraw.Draw(out)
    from PIL import ImageFont
    f = ImageFont.load_default(26); y = 0
    d.text((12,y+2), 'PIECES  (cliff fronts, corners, shoulders, back rim, two slopes)', fill=(240,232,205), font=f); y += 34
    out.paste(parts[0], (0,y)); y += parts[0].height + 8
    d.text((12,y), 'SMALL HILL', fill=(240,232,205), font=f); d.text((1032,y), 'SHORE DROP and RIVER BANK', fill=(240,232,205), font=f); y += 32
    out.paste(hill, (0,y)); out.paste(shore, (1020,y)); out.paste(river, (1020,y+shore.height+8)); y += max(hill.height, shore.height+river.height+8) + 8
    d.text((12,y), 'SAME PIECES ON A LEVEL LINE AND TWO SLANTS', fill=(240,232,205), font=f); y += 32
    out.paste(proof, (0,y))
    out.crop((0,0,1980,y+proof.height)).save(OUT+'/sheet_pieces.png')
    for t in ('a','b'):
        c = Image.new('RGB', (W*6+18, H*3+44), (28,28,30)); d = ImageDraw.Draw(c)
        for i, (tag, lab) in enumerate((('today','TODAY'), ('new','WITH HEIGHT'))):
            c.paste(x3(Image.open('%s/scene_%s_%s.png' % (OUT,t,tag)).convert('RGB')), (i*(W*3+18), 44))
            d.text((i*(W*3+18)+10, 8), lab, fill=(240,232,205), font=f)
        c.save('%s/compare_%s.png' % (OUT,t))
