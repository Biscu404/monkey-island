# the test coast: real sand grain, water, grass, palms, rocks, wood and survivor; the five sand tones are painted here
import sys,os,math,random
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sheet import A,H
from PIL import Image,ImageOps
W,Q=640,360
B=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
def dit(x,y,v): return v*16>B[y%4][x%4]+.5
grain=Image.open(A+r'\grain.png').convert('RGB').load(); wt=Image.open(A+r'\water.png').convert('RGB').load()
MIX={ # open sand, pale crest, shade under palms, damp, wet
 'a':['dfc68d','ead7a6','bd9e6b','c8aa73','a88a5e'],
 'b':['d9c497','e4d3ac','c0a880','c9b286','a99474'],
 'c':['e3bf86','efd6a4','b98f63','cf9f72','a97a5a']}
MIXN=sys.argv[1] if len(sys.argv)>1 else 'a'
T=[tuple(int(h[i:i+2],16) for i in(0,2,4)) for h in MIX[MIXN]]; GR=(120,146,78); GD=(100,126,70)
def nz(x,y,s,k):                     # smooth noise 0..1
    def r(i,j): 
        v=math.sin(i*127.1+j*311.7+k*74.7)*43758.5453; return v-math.floor(v)
    X,Y=x/s,y/s; i,j=math.floor(X),math.floor(Y); f,g=X-i,Y-j; f=f*f*(3-2*f); g=g*g*(3-2*g)
    return (r(i,j)*(1-f)+r(i+1,j)*f)*(1-g)+(r(i,j+1)*(1-f)+r(i+1,j+1)*f)*g
def shore(x): return 306-34*math.exp(-((x-60)/110)**2)-26*math.exp(-((x-600)/100)**2)+4*math.sin(x/31)+2*math.sin(x/13)
def edge(x): return 62+34*math.exp(-((x-70)/85)**2)+40*math.exp(-((x-560)/95)**2)+5*math.sin(x/23)+2.5*math.sin(x/9)
SH=[(118,190,70,24),(520,196,76,26)]      # shade beds under the palm groups
s=Image.new('RGB',(W,Q)); P=s.load(); rnd=random.Random(5)
for x in range(W):
    sh,ed=shore(x),edge(x)
    for y in range(Q):
        g=grain[x%256,y%256]; n=nz(x,y,34,1)*.65+nz(x,y,13,2)*.35
        if y<ed:
            c=GD if dit(x,y,(nz(x,y,40,5)-.5)*3+max(0,(y-ed+6)/12)) else GR
        else:
            c=T[0]
            crest=nz(x+y*.6,y*2.6,46,3)
            if dit(x,y,(crest-.6)*5): c=T[1]
            v=max(1.25-((x-a)/p)**2-((y-b)/q)**2 for a,b,p,q in SH)+(n-.5)*1.3
            if dit(x,y,v*1.6): c=T[2]
            d=(y-(sh-40-6*math.sin(x/60)))/40+(n-.5)*.35
            if dit(x,y,d*4): c=T[3]
            if dit(x,y,(d-.66)*4.5): c=T[4]
            if y-ed<4 and dit(x,y,1-(y-ed)/4): c=T[2]
        c=tuple(min(255,int(a*b/236)) for a,b in zip(c,g))
        e=y-sh
        if e>=0:
            w=wt[x%128,y%128]; pale=(170,216,188); mid=tuple(int(a+(b-a)*.45) for a,b in zip(pale,w))
            t=e/44; c=w if dit(x,y,(t-.62)*2.8) else (mid if dit(x,y,(t-.14)*2.4) else pale)
            hole=math.sin(x/7.3)+math.sin(x/17+1)
            if e<2+(hole>.3): c=(244,246,232)
            f2=sh+13+3*math.sin(x/23)
            if 0<=y-f2<1 and math.sin(x/11)+math.sin(x/29+2)>.3: c=(224,238,220)
        P[x,y]=c
s=s.convert('RGBA')
if MIXN=='a': s.copy().crop((0,0,W,Q)).save(H+'/check/ground.png')
def im(f): return Image.open(f if ':' in f else os.path.join(H,f+'.png')).convert('RGBA')
def ga(f): return im(A+'\\'+f+'.png')
def shadow(cx,y,rx,ry,a=60):
    o=Image.new('RGBA',(W,Q)); q=o.load()
    for yy in range(int(y-ry),int(y+ry)+1):
        for xx in range(int(cx-rx),int(cx+rx)+1):
            if 0<=xx<W and 0<=yy<Q and ((xx-cx)/rx)**2+((yy-y)/ry)**2<=1: q[xx,yy]=(10,20,12,a)
    s.alpha_composite(o)
def ground(i,x,y,flip=False):
    if flip: i=ImageOps.mirror(i)
    x,y=int(x),int(y); s.alpha_composite(i,(max(x,0),max(y,0)),(max(-x,0),max(-y,0)))
items=[]
def put(i,x,foot,flip=False):        # x = middle, foot = lower edge
    if flip: i=ImageOps.mirror(i)
    items.append((foot,i,int(x-i.width/2),int(foot-i.height)))
sheet=im(A+r'\palm_cut.png')
PAL=[((0,9,58,49),(27,44)),((0,193,58,49),(30,44)),((0,376,72,87),(33,84)),((0,684,92,79),(12,76)),((0,1009,56,91),(27,88)),((0,1319,88,70),(41,67)),None,((0,1881,89,91),(44,88))]
def palm(n,x,y,flip=False):
    b,f=PAL[n]; i=sheet.crop((b[0],b[1],b[0]+b[2],b[1]+b[3])); fx=f[0]
    if flip: i=ImageOps.mirror(i); fx=b[2]-1-fx
    items.append((y,i,x-fx,y-f[1]))
def lily(n,x,y,f=False): put(im('spider_lily_'+n),x,y+2,f)
# edge of the grass: the game's own edge pieces are straight, so blades of grass_low stand along the curve
for x in range(4,W,9):
    if rnd.random()<.5: put(ga('plants\\grass_low_%d'%rnd.randint(1,4)),x,int(edge(x))+rnd.randint(-2,2))
for n,x,y in[('1',84,184),('2',140,200),('2',498,186),('1',548,204),('1',160,176)]: ground(ga('wood\\leaf_litter_'+n),x,y)
# left grove, right grove, one lone young palm
palm(2,96,166); palm(3,132,194); palm(0,60,200); palm(7,520,176); palm(5,566,206); palm(3,488,210,True); palm(4,30,120); palm(4,618,130)
# lilies: a ring at the feet, in the shade
for a in[('a',112,180),('2',84,176,True),('3',66,174),('2',154,204),('a',112,208,True),('3',88,208),('a',534,190),('2',506,190,True),('3',560,186),('a',586,216),('2',538,220,True),('3',562,222),('3',466,214)]: lily(*a)
# hedge along the edge of the grass
for n,x,f in[('a',18,0),('2',46,0),('3',64,1),('a',112,1),('2',138,0),('a',164,0),('3',188,0),('3',372,0),('a',396,0),('2',424,1),('a',452,1),('2',478,0),('3',496,0),('2',594,0),('a',626,1)]: put(im('sea_grape_'+n),x,int(edge(x))+7,f)
# sunflowers: one connected carpet in the sun
for n,x,y,f in[('2',270,72,1),('a',288,68,0),('a',318,71,1),('a',262,78,1),('a',294,76,0),('2',326,79,0),('2',276,86,0),('a',298,84,1),('3',330,87,0),('3',250,85,0),('2',312,95,0),('3',290,97,1)]: ground(im('beach_sunflower_'+n),x-18,y,f)
# vines: from the hedge down towards the sea, never mirrored
for x,y,L in[(170,72,'aa3'),(150,84,'23')]:
    for n in L: i=im('beach_vine_'+n); ground(i,x,y); x+=i.width-1; y+=20 if n=='a' else 11
x,y=424,76
for n in 'a2': i=im('beach_vine_'+n); x-=i.width-1; ground(i,x,y,True); y+=20
put(im('screw_palm'),384,216)
def rock(n,x,y): i=ga('rocks\\'+n); shadow(x+3,y-2,i.width/2+1,4); put(i,x,y)
rock('rock_group_1',208,236); ground(ga(r'rocks\pebbles'),232,232)
i=ga(r'wood\driftwood_2'); shadow(428,262,14,3); put(i,428,263)
ground(ga(r'shore\shells'),330,276); ground(ga(r'shore\shells'),178,268); ground(ga(r'shore\seaweed_1'),276,int(shore(290))-20); ground(ga(r'shore\seaweed_2'),470,int(shore(480))-18)
me=im(r'D:\Monkey Island\art-lab\1-character\now.png')
for x,y in[(134,216),(300,226),(356,118)]: shadow(x,y,6,2,70); put(me,x,y)
for f,i,x,y in sorted(items,key=lambda t:t[0]): s.alpha_composite(i,(max(x,0),max(y,0)),(max(-x,0),max(-y,0)))
s=s.convert('RGB'); t='' if MIXN=='a' else '_'+MIXN
s.save(H+f'/check/scene_1x{t}.png'); s.resize((1920,1080),0).save(H+f'/scene{t}.png')
if not t: ImageOps.grayscale(s).resize((1920,1080),0).save(H+'/scene_grey.png')
