# Hill mock-up. 1 px = 2 world units. Run: python3 -I build.py <game repo> <out.html>
# Game art is read from the repo; the hill, banks and rock walls are drawn here (mock-up only).
import sys, math, random, re, io, base64, json
import numpy as np
from PIL import Image, ImageDraw
ROOT, OUT = sys.argv[1:3]
def load(p): return Image.open(ROOT+'/'+p).convert('RGBA')
W, H = 1000, 720
rng = random.Random(5)
X, Y = np.meshgrid(np.arange(W), np.arange(H))
B4 = (np.array([0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5]).reshape(4,4)+.5)/16
D = np.tile(B4, (H//4, W//4))
def noise(cell, seed):
    g = (np.random.RandomState(seed).rand(H//cell+2, W//cell+2)*255).astype(np.uint8)
    return np.asarray(Image.fromarray(g).resize(((W//cell+2)*cell, (H//cell+2)*cell), Image.BICUBIC), float)[:H,:W]/255
def mask(pts):
    m = Image.new('1', (W,H)); ImageDraw.Draw(m).polygon([(float(x),float(y)) for x,y in pts], fill=1); return np.array(m)
def move(m, dx, dy):
    o = np.zeros_like(m); o[max(dy,0):H+min(dy,0), max(dx,0):W+min(dx,0)] = m[max(-dy,0):H+min(-dy,0), max(-dx,0):W+min(-dx,0)]; return o
def mul(a, m, f): a[m] = np.clip(a[m]*np.array(f), 0, 255)

# ---------- ground: dry golden grass, sand by the water
GOLD = np.array((163,150,84))
a = np.zeros((H,W,3)); a[:] = GOLD
v = noise(48,1)*.75 + noise(14,2)*.25 + (D-.5)*.14
a[v < .38] = GOLD*(.90,.91,.93); a[v > .66] = GOLD*(1.07,1.06,1.03)
def speck(a, n, base, m):
    for _ in range(n):
        x, y = rng.randrange(2,W-3), rng.randrange(3,H-2)
        if not m[y,x]: continue
        c = np.array(base)*((.80,.82,.80) if rng.random()<.55 else (1.16,1.14,1.08))
        for dx,dy in ((0,-1),(2,-1),(1,0),(1,1)) if rng.random()<.5 else ((0,0),(1,0)): a[y+dy,x+dx] = c
speck(a, W*H//300, GOLD, np.ones((H,W),bool))
grain = np.asarray(load('art/grain.png').convert('L'), float)
g = np.tile(grain, (H//256+1, W//256+1))[:H,:W]/255/.924
a *= (1 + (g-1)*.8)[...,None]
# sand and sea along the bottom
edge = 612 + 9*np.sin(X/71.) + 5*np.sin(X/29.+1) + (noise(20,4)[0]-.5)*6
water_y = edge + 52 + 6*np.sin(X/97.+2)
sand = Y >= edge
sa = np.zeros((H,W,3)); sa[:] = (208,185,135); sa[noise(30,5)+(D-.5)*.2 < .4] = (198,174,126); speck(sa, 2600, (208,185,135), sand)
a[sand] = sa[sand]
mul(a, (Y > water_y-12) & (D < np.clip((Y-water_y+12)/10,0,1)), (.82,.80,.80))
water = np.asarray(load('art/water.png').convert('RGB'), float)
wt = np.tile(water, (H//128+1, W//128+1, 1))[:H,:W]
for lim, col, al in ((0,(139,195,176),.72), (16,(100,167,159),.85), (34,(63,128,136),.95)):
    m = Y > water_y+lim+(D-.5)*10
    a[m] = a[m]*(1-al) + (np.array(col)+(wt[m]-(46,79,93))*.55)*al
a[(Y > water_y-1) & (Y <= water_y+2)] = (226,242,226)
base = a.copy()                      # "today": flat

# ---------- with hills
hi = base.copy(); solid = np.zeros((H,W),bool); ramps = np.zeros((H,W),bool)
def shadow(a, m, n=10):
    s = np.zeros_like(m)
    for i in range(1,n+1): s |= move(m, i, i)
    s &= ~m
    mul(a, s, (.73,.73,.82))

# 1. soft grassy hill: no rock, only light, shade and a foot shadow
cx, cy, rx, ry = 205, 300, 150, 100
wob = 1 + (noise(95,7)-.5)*.26
r = np.sqrt(((X-cx)/rx)**2 + ((Y-cy)/ry)**2)/wob
h = np.clip(1 - r**2/1.25**2, 0, 1)**2.4 * 72       # flattens out into the plain: no edge
gy, gx = np.gradient(h)
nl = 1/np.sqrt(gx*gx+gy*gy+1)
light = ((gx*.60 + gy*.72 + .55)*nl) - .55          # light from the upper left
# shade changes smoothly and only multiplies the ground, so its patches and grain carry straight through
lit = np.clip(light*.95, -.24, .2); lit = np.round((lit + (D-.5)*.035)*40)/40
hi *= 1 + lit[...,None]*np.where(lit[...,None] > 0, np.array((1.0,.92,.45)), np.array((1.05,.95,.62)))
foot = np.zeros((H,W), bool)
for _ in range(520):     # grass blades lean with the slope: lit side bright, shaded side dark
    x, y = rng.randrange(cx-rx-10, cx+rx+10), rng.randrange(cy-ry-10, cy+ry+14)
    if abs(light[y,x]) < .07 + rng.random()*.12: continue
    l = light[y,x]; f = 1.22 if l > .05 else .72 if l < -.12 else .9
    for i,dx in enumerate((-2,0,2)):
        for j in range(2 + (dx==0)): hi[y-j, x+dx+(j>1)] = np.clip(hi[y-j, x+dx+(j>1)]*f, 0, 255)

# soft earth banks: a low step you can walk down (same idea as the shore one)
def bank(a, ytop, x0, x1, depth, grass=GOLD):
    r2 = random.Random(int(x0)+depth); hang = 0
    for x in range(x0, x1):
        y0 = int(ytop[x]); t = min(1, (x-x0)/30, (x1-1-x)/30)
        if t <= 0: continue
        d = max(1, int(depth*t + r2.choice((-.5,0,0,.6))))
        for i in range(d): a[y0+i, x] = (160,128,80) if i < d*.4 else (124,96,66) if i < d*.75 else (92,72,58)
        for i in range(d, d+int(7*t)): a[y0+i, x] = a[y0+i, x]*(.74,.75,.84)
        if r2.random() < .09:
            rx_ = x
            for i in range(1, d+2): a[y0+i, rx_] = (84,62,46); rx_ += r2.choice((-1,0,1))
        hang = max(0, min(int(4*t), hang + r2.choice((-1,0,0,1))))
        a[y0-2, x] = np.array(grass)*(1.3,1.27,1.1); a[y0-1, x] = np.array(grass)*((1.22,1.2,1.08) if (x+y0)&1 else (1,1,1))
        for i in range(hang): a[y0+i, x] = np.array(grass)*((1,1,1) if i < hang-1 else (.7,.74,.72))
# 2. a low step inland: the upper meadow ends in a bank
step = 478 + 14*np.sin(X[0]/63.) + 7*np.sin(X[0]/23.+2) + (noise(18,9)[0]-.5)*7
upper = (Y < step[None,:]) & (X > 40) & (X < 430) & (Y > 420)
ramp = np.clip(np.minimum(X-40, 430-X)/30, 0, 1)*np.clip((Y-420)/60, 0, 1)
mul(hi, upper & (D < ramp), (1.09,1.08,1.02))
bank(hi, step, 40, 430, 12)
# 3. the shore bank
mul(hi, Y < edge-1, (1.0,1.0,1.0))
bank(hi, edge[0], 0, W, 10)

# 4. Table Rock: stacked rock layers, so walls appear at every angle
MX, MY = 680, 250
ang = np.linspace(0, 2*math.pi, 90, endpoint=False)
jag = np.interp(ang, np.linspace(0,2*math.pi,23), [1+rng.uniform(-.09,.09) for _ in range(22)]+[1.0], period=2*math.pi)
def outline(i, extra=0):   # layer i, 0 = the flat top
    c, s = np.cos(ang), np.sin(ang)
    ex = np.sign(c)*np.abs(c)**.6; ey = np.sign(s)*np.abs(s)**.6
    j = jag * (1 + np.array([rng.uniform(-.012,.012) for _ in ang]))
    return np.stack([MX + ex*(165+10*i+extra)*j, MY + ey*(88+2.5*i+extra*.5)*j + 9*i], 1)
CLAY = [np.array(c,float) for c in ((66,40,44),(96,52,44),(128,68,48),(158,88,56),(184,112,68),(206,142,90),(224,174,116))]
def wavy(i):
    o = outline(i)
    if i: o[:,1] += np.interp(np.arange(90), np.arange(0,91,6), [rng.uniform(-3.5,3.5) for _ in range(15)]+[0])
    return o
shapes = [mask(wavy(i)) for i in range(5)]
drop = []
for s in shapes:
    f = s.copy()
    for k in range(1,11): f |= move(s, 0, k)
    drop.append(f)
whole = np.logical_or.reduce(drop)
shadow(hi, whole, 14)
for i in range(4, -1, -1):
    s, f = shapes[i], drop[i]
    face = f & ~s
    # break the face into blocks
    # break the face into uneven, leaning blocks
    lean = ((noise(9,50+i)-.5)*14).astype(int); xl = np.clip(X+lean, 0, W-1)
    b = []; x = 0
    while x < W:
        n = rng.randint(9,34); b.append((x, min(W,x+n), rng.choice((-1,0,0,1)))); x += n
    row = np.zeros(W)
    for x0, x1, t in b: row[x0:x1] = t
    tn = row[xl]
    side = np.clip((X-MX)/(170+10*i), -1, 1)                     # -1 lit side, +1 shaded side
    lvl = 3.3 - 1.7*side + tn*.7 + (noise(6,20+i)-.5)*1.2 - (i%2)*.55
    lv = np.clip(np.floor(lvl + (D-.5)*.8), 1, 5).astype(int)
    for k in range(1,6): hi[face & (lv==k)] = CLAY[k]
    under = face & ~move(s, 0, 7); hi[under] *= (.78,.76,.84)     # darker at the bottom of each layer
    for x0, x1, t in b:                                            # cracks
        if rng.random() < .7:
            c = face & (xl == x0); hi[c] = CLAY[1]
            c2 = face & (xl == x0+1); hi[c2] = np.minimum(255, hi[c2]*1.13)
    # ledge (top of this layer)
    top = s
    if i:
        lt = np.clip(np.floor(4.6 - 1.1*side + (noise(5,30+i)-.5)*2.2 + (D-.5)), 2, 6).astype(int)
        for k in range(2,7): hi[top & (lt==k)] = CLAY[k]
    lipm = s & ~move(s, 0, -2)
    hi[lipm & (X < MX+40)] = CLAY[6]; hi[lipm & (X >= MX+40)] = CLAY[4]
topm = shapes[0]
rimline = topm & ~move(topm,0,3) & (Y < MY)
# the flat top: a little lighter and drier than the plain
tg = base.copy(); mul(tg, topm, (1.09,1.07,1.0))
hi[topm] = tg[topm]
hi[topm & ~move(topm,2,2) & (D<.75)] = np.array((214,196,120))      # lit rim, upper left
mul(hi, topm & ~move(topm,-3,-2) & (D<.6), (.82,.80,.80))
def tuftat(a, x, y, c):
    for dx,hh in ((-3,3),(-1,5),(1,4),(3,2)):
        for j in range(hh):
            px, py = x+dx+(j>2)*(1 if dx>0 else -1), y-j
            if 0<=px<W and 0<=py<H: a[py,px] = np.array(c)*(1.18 if j>=hh-2 else .86)
hi[move(rimline,0,-2)] = CLAY[5]; hi[move(rimline,0,-4) & ~topm] = CLAY[2]
pts = outline(0)
for x,y in pts:                                   # grass hanging over the lip
    if rng.random() < .75:
        x, y = int(x), int(y)
        tuftat(hi, x+rng.randint(-3,3), y+2, (188,170,92))
        if y > MY:
            for k in range(rng.randint(2,7)): hi[y+2+k, x] = np.array((150,136,74))*(1-k*.03)
solid |= whole & ~(topm & move(topm,0,5) & move(topm,5,0) & move(topm,-5,0) & move(topm,0,-5))
# a thin rim behind, so you cannot hit across the back
back = mask(outline(0, 40)) & ~topm & ~whole & (Y < MY-20)
solid |= back

# two slopes up
def slope(a, p0, p1, half):
    """p0 at the top, p1 at the foot"""
    p0, p1 = np.array(p0,float), np.array(p1,float); d = p1-p0; L = np.linalg.norm(d); d /= L
    u = ((X-p0[0])*d[0] + (Y-p0[1])*d[1])/L
    c = (X-p0[0])*-d[1] + (Y-p0[1])*d[0]
    wide = half*(1 + np.clip(u-.7,0,1)*.9) + (noise(11,40)-.5)*9
    m = (u > 0) & (u < 1) & (np.abs(c) < wide)
    E = [np.array(c_,float) for c_ in ((122,88,60),(150,110,70),(176,134,84),(198,160,102),(214,184,122))]
    k = np.clip(np.floor(4.2 - 2.6*u + (noise(5,41)-.5)*1.6 + (D-.5) - (np.abs(c) > wide-5)), 0, 4).astype(int)
    fade = np.clip(np.minimum(u, 1-u)*L/12, 0, 1)
    for i in range(5): a[m & (k==i) & (D < fade+.05)] = E[i]
    for t in np.arange(.1, .95, 9/L):              # flat trodden stones, going up
        x, y = p0 + d*L*t + np.array((-d[1], d[0]))*rng.uniform(-half*.45, half*.45)
        rr = rng.randint(4,8)
        for yy in range(-3,4):
            for xx in range(-rr,rr+1):
                e = (xx/rr)**2 + (yy/3)**2
                if e < 1: a[int(y)+yy, int(x)+xx] = (214,178,128) if yy < 0 else (168,128,92)
                if e < 1 and yy == 2: a[int(y)+3, int(x)+xx] = (108,76,56)
    return m, d, L
slopes = []
for p0, p1, half in (((612, MY+70), (590, MY+168), 25), ((MX+150, MY-5), (MX+262, MY+28), 24)):
    m, d, L = slope(hi, p0, p1, half); ramps |= m; slopes.append((p0, p1, half, d, L))
solid &= ~ramps
# rock shoulders beside the slopes and fallen stones at the foot
def stone(a, cx_, cy_, rx_, ry_, lit=0):
    x0, x1, y0, y1 = int(cx_-rx_-6), int(cx_+rx_+7), int(cy_-ry_-3), int(cy_+ry_+6)
    if x0 < 0 or y0 < 0 or x1 >= W or y1 >= H: return
    xx, yy = X[y0:y1,x0:x1]-cx_, Y[y0:y1,x0:x1]-cy_
    sub = a[y0:y1,x0:x1]
    sh = (((xx-3)/(rx_+1))**2 + ((yy-3)/ry_)**2 < 1)
    sub[sh] *= (.74,.73,.82)
    an = np.arctan2(yy/ry_, xx/rx_); ph = rng.uniform(0,6)
    m = (np.abs(xx/rx_)**2 + np.abs(yy/ry_)**2) < (1 + .22*np.sin(an*3+ph) + .12*np.sin(an*7+ph*2))
    facet = np.where(-yy/ry_ - xx/rx_*.4 > .25, 1.5, np.where(xx/rx_ - yy/ry_*.3 > .2, -1.2, 0))
    lv = np.clip(np.floor(2.9 + facet + lit + (D[y0:y1,x0:x1]-.5)*.5), 1, 5).astype(int)
    for k in range(1,7): sub[m & (lv==k)] = CLAY[k]
for p0, p1, half, d, L in slopes:
    nrm = np.array((-d[1], d[0]))
    for side_ in (-1, 1):
        for t in (.2,.36,.52,.68):
            x, y = np.array(p0) + d*L*t + nrm*side_*(half+6+rng.uniform(0,4) + max(0,t-.6)*20)
            s_ = 9 - t*4 + rng.uniform(-1,2); stone(hi, x, y, s_, s_*.72, -.2 if side_ > 0 else .2)
onslope = lambda x,y: ramps[min(H-1,max(0,int(y))), min(W-1,max(0,int(x)))]
for x,y in outline(4, 4):
    if rng.random() < .45 and y > MY-30 and not onslope(x,y+12) and x < W-8:
        r_ = rng.uniform(2.5,7); stone(hi, x+rng.randint(-5,5), y+12+rng.randint(-2,5), r_, r_*.7)
for off, lo_, hi_, pr in ((12,2,5,.6), (5,4,9,.35)):
    for x,y in outline(0, off):
        if y < MY-22 and rng.random() < pr and not onslope(x,y):
            r_ = rng.uniform(lo_,hi_); stone(hi, x+rng.randint(-6,6), y+rng.randint(-3,4), r_, r_*rng.uniform(.55,.75), .2)
for x,y in outline(0, 3):
    if y < MY-10 and rng.random() < .5 and not onslope(x,y): tuftat(hi, int(x)+rng.randint(-4,4), int(y)+rng.randint(0,5), (176,160,88))
for x,y in outline(4, 6):
    if y > MY and rng.random()<.8 and not onslope(x,y+10) and x < W-6: tuftat(hi, int(x)+rng.randint(-5,5), int(y)+14, (150,140,78))
# grass growing on the rim
for _ in range(90):
    i = rng.randrange(1,5); x,y = outline(i)[rng.randrange(90)]
    if not onslope(x,y) and x < W-6: tuftat(hi, int(x), int(y), (168,154,84))
# deep sea blocks, both views
deep = Y > water_y+22
tx = np.clip(np.minimum(X-40, 430-X), 0, 30)/30
slow = ((Y > step[None,:]-9) & (Y < step[None,:]+22) & (tx > .15)) | ((Y > edge-9) & (Y < edge+20))

# ---------- sprites
def url(im):
    b = io.BytesIO(); im.save(b, 'PNG'); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
def rgb(a_): return Image.fromarray(np.clip(a_,0,255).astype(np.uint8))
def bits(m): return url(Image.fromarray((m*255).astype(np.uint8)))
src = open(ROOT+'/scripts/art.gd').read()
def rows(name):
    s = src[src.index('const %s :=' % name):]; s = s[:s.index('\n]')]
    return re.findall(r'"([.A-Za-z]{12})"', s)
legs = rows('LEGS'); body = rows('BODY')
SKIN = dict(O=(28,24,22),H=(52,40,32),S=(170,128,98),s=(140,102,78),e=(36,30,28),B=(70,54,42),b=(90,70,54),P=(82,86,92),p=(62,66,72),F=(44,36,30))
n = len(legs)//4
def person(shirt, frame):
    pal = dict(SKIN, T=shirt, t=tuple(int(c*.78) for c in shirt))
    rr = body + legs[frame*n:(frame+1)*n]
    im = Image.new('RGBA', (12, len(rr)))
    for y,row in enumerate(rr):
        for x,c in enumerate(row):
            if c in pal: im.putpixel((x,y), pal[c]+(255,))
    return im
art = {}
for nm, col in (('me',(152,96,112)), ('friend',(86,120,150)), ('third',(150,128,70))):
    sheet = Image.new('RGBA', (48, len(body)+n))
    for f in range(4): sheet.paste(person(col,f), (f*12,0))
    art[nm] = url(sheet)
trees = load('art/trees/trees.png')
tsrc = open(ROOT+'/scripts/tree_art.gd').read()
def rect(s): return tuple(map(int, s))
for key, name in (('trumpet','Trumpet tree'), ('round','Young round')):
    blk = tsrc[tsrc.index('"name": "%s"' % name):]
    foot = rect(re.search(r'"foot": Vector2\((\d+), (\d+)\)', blk).groups())
    up = int(re.search(r'"up": (\d+)', blk).group(1))
    R = r'Rect2\((\d+), (\d+), (\d+), (\d+)\)'
    cr = rect(re.search(r'"crowns": \[\[' + R, blk).groups()); tr = rect(re.search(r'"trunk": ' + R, blk).groups())
    cut = lambda r_: trees.crop((r_[0], r_[1], r_[0]+r_[2], r_[1]+r_[3]))
    art[key] = url(cut(tr)); art[key+'_c'] = url(cut(cr))
    art[key+'_m'] = dict(foot=foot, up=up, crown=cr[2:])
art['palm'] = url(load('art/palm.png'))
for k, p in (('rock1','rocks/rock_group_1'), ('rock2','rocks/rock_group_2'), ('pile','rocks/rock_pile'), ('flatrock','rocks/flat_rock'), ('peb','rocks/pebbles'),
             ('fire','builds/campfire_lit'), ('flame','builds/flame'), ('shade','builds/leaf_shade'), ('chest','builds/chest'), ('wall','builds/log_wall'),
             ('bush','plants/bush_large_1'), ('g1','plants/grass_low_1'), ('g2','plants/grass_low_2'), ('g4','plants/grass_low_4'), ('shells','shore/shells'), ('flowers','plants/flowers_yellow')):
    art[k] = url(load('art/%s.png' % p))
# props: kind, x, y of the foot, block radius, which view ('' both, 'h' hills only)
P = []
def put(k,x,y,r=0): P.append([k,int(x),int(y),r])
for x,y in ((MX-45,MY-22),(MX-29,MY-24),(MX-13,MY-25),(MX+3,MY-24)): put('wall',x,y,8)
put('shade',MX-55,MY+30); put('chest',MX+40,MY+8,10); put('fire',MX,MY+22,9)
for k,x,y,r in (('trumpet',455,300,6),('round',405,190,4),('round',60,170,4),('trumpet',920,520,6),('round',560,540,4),('round',305,452,4),('trumpet',90,560,6),
                ('palm',300,668,4),('palm',345,660,4),('palm',760,665,4),('palm',60,672,4),
                ('rock1',470,440,17),('rock2',965,160,16),('pile',530,455,10),('rock2',395,560,16),('flatrock',250,540,0),('peb',720,520,0),('peb',190,200,0),
                ('bush',850,520,9),('bush',350,110,9),('shells',520,650,0),('shells',210,655,0),('flowers',300,330,0),('flowers',170,360,0),('flowers',640,520,0)):
    put(k,x,y,r)
for _ in range(330):
    x, y = rng.randrange(20,W-20), rng.randrange(20,590)
    if not whole[y,x] and not back[y,x] and not ramps[y,x] and abs(y-step[x]) > 14: put(rng.choice(('g1','g2','g4')), x, y)
data = dict(W=W, H=H, hi=url(rgb(hi)), flat=url(rgb(base)), solid=bits(solid), deep=bits(deep), slow=bits(slow), props=P, art=art,
            wy=[int(v) for v in water_y[0]])
html = open(__file__.rsplit('/',1)[0]+'/page.html').read()
open(OUT,'w').write(html.replace('/*DATA*/null', json.dumps(data)))
rgb(hi).save('/tmp/hi.png'); rgb(base).save('/tmp/flat.png')
