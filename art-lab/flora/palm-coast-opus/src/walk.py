# the walkable coast -> page/ground_a|b|c.png and page/walk-data.js. Shadows are made here, one for every standing or lying thing.
import sys,os,math,random,json,io,base64
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode=True
import numpy as np
from PIL import Image,ImageOps
from sheet import A,H
from person import person
W,Q=1200,700; rnd=random.Random(8)
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])
Y,X=np.mgrid[0:Q,0:W].astype(float); BA=np.tile(B4,(Q//4+1,W//4+1))[:Q,:W]
dit=lambda v:v*16>BA+.5
def nz(x,y,s,k):
    r=lambda i,j:np.modf(np.abs(np.sin(i*127.1+j*311.7+k*74.7)*43758.5453))[0]
    x,y=x/s,y/s; i,j=np.floor(x),np.floor(y); f,g=x-i,y-j; f=f*f*(3-2*f); g=g*g*(3-2*g)
    return (r(i,j)*(1-f)+r(i+1,j)*f)*(1-g)+(r(i,j+1)*(1-f)+r(i+1,j+1)*f)*g
shore=lambda x:548-40*np.exp(-((x-90)/150)**2)-34*np.exp(-((x-1080)/160)**2)-22*np.exp(-((x-640)/130)**2)+5*np.sin(x/41)+2*np.sin(x/13)
edge=lambda x:128+44*np.exp(-((x-110)/120)**2)+34*np.exp(-((x-640)/110)**2)+52*np.exp(-((x-1090)/130)**2)+5*np.sin(x/23)+2.5*np.sin(x/9)
SHB=[(205,345,96,34),(640,262,74,26),(1010,372,104,36)]      # shade beds under the palm groups
MIX={'a':['dfc68d','ead7a6','bd9e6b','c8aa73','a88a5e'],'b':['d9c497','e4d3ac','c0a880','c9b286','a99474'],'c':['e3bf86','efd6a4','b98f63','cf9f72','a97a5a']}
WS=['eadfb4','f1e8c6','cfc08f','d8c897','bba97a']; CR=['dcbb62','e8cf82','b8944a','bf9c52','997a44']   # White Sands and Crab Rocks (from their own pages)
RK2=[(1010,330,80,34),(1120,420,60,30),(900,440,60,26),(640,430,60,24)]
RK=[(790,440,84,30),(66,434,66,28),(330,450,44,20)]        # rock groups
hx=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],float)
def tile(f): a=np.array(Image.open(A+f).convert('RGB')).astype(float); return np.tile(a,(Q//a.shape[0]+1,W//a.shape[1]+1,1))[:Q,:W]
grain,wt=tile('/grain.png'),tile('/water.png')
def ground(m):
    sh,ed=shore(X),edge(X); n=nz(X,Y,34,1)*.65+nz(X,Y,13,2)*.35; d1=Y-ed
    if m in('all','areas'):         # honey everywhere, pale high up by the grass, peach round rocks and down where the sea leaves shells
        w=np.zeros((Q,W),int); w[dit(1.05-(d1-8)/34+(n-.5)*2.2)]=1
        r=np.max([1.2-((X-a)/p)**2-((Y-b)/q)**2 for a,b,p,q in (RK if m=='all' else RK2)],axis=0); s=.5+(Y-(sh-66))/22+(n-.5)*1.6
        w[dit(np.maximum(r*1.4+(n-.5)*1.4,s))]=2
        if m=='areas':              # White Sands on the left, Crab Rocks on the right; the in-between colour lies at each crossing
            z=X+(n-.5)*150+(nz(X,Y,90,9)-.5)*300+(Y-330)*.25
            w[dit((520-z)/130)]=1; w[dit((390-z)/130)]=3; low=dit((Y-(sh-60))/26+(n-.5)*1.4); w[(w==3)&low]=1
            w[dit((z-720)/130)&~dit(r*1.4+(n-.5)*1.4)]=0; g=dit((z-850)/130); w[g]=4
            w[g&dit(1.1-(d1-6)/30+(n-.5)*2)]=0; w[g&dit(r*1.4+(n-.5)*1.4)]=2
        M=np.array([[hx(h) for h in k] for k in (MIX['a'],MIX['b'],MIX['c'],WS,CR)]); T=[M[w,i] for i in range(5)]
    else: T=[np.broadcast_to(hx(h),(Q,W,3)) for h in MIX[m]]
    c=T[0].copy()
    q_=dit((nz(X+Y*.6,Y*2.6,46,3)-.6)*5); c[q_]=T[1][q_]
    v=np.max([1.25-((X-a)/p)**2-((Y-b)/q)**2 for a,b,p,q in (SHB if m!='areas' else SHB[1:2])],axis=0)+(n-.5)*1.3; q_=dit(v*1.6); c[q_]=T[2][q_]
    d=(Y-(sh-46-7*np.sin(X/60)))/46+(n-.5)*.35; q_=dit(d*4); c[q_]=T[3][q_]; q_=dit((d-.66)*4.5); c[q_]=T[4][q_]
    q_=(d1<4)&dit(1-d1/4); c[q_]=T[2][q_]
    G=np.where(dit((nz(X,Y,40,5)-.5)*3+np.maximum(0,(d1+6)/12))[...,None],np.array((100,126,70.)),np.array((120,146,78.)))
    gr=d1<0
    if m in('all','areas'): gr&=~dit(1.0+d1/15+(n-.5)*2.6)      # sand shows through the last bit of grass
    c=np.where(gr[...,None],G,c); c=np.minimum(255,c*grain/236)
    e=Y-sh; t=e/60; pale=np.array((170,216,188.)); mid=pale+(wt-pale)*.45
    s=np.where(dit((t-.62)*2.8)[...,None],wt,np.where(dit((t-.14)*2.4)[...,None],mid,pale))
    f2=sh+15+3*np.sin(X/23); s[(Y-f2>=0)&(Y-f2<1)&(np.sin(X/11)+np.sin(X/29+2)>.3)]=(224,238,220)
    s[e<2+(np.sin(X/7.3)+np.sin(X/17+1)>.3)]=(244,246,232)
    return Image.fromarray(np.where((e>=0)[...,None],s,c).astype('uint8'))
for m in [m for m in('all','a','b','c') if m=='all' or not os.path.exists(H+f'/page/ground_{m}.png')]: ground(m).quantize(255,dither=0).save(H+f'/page/ground_{m}.png',optimize=True)
# ---------------- pieces
def b64(i): b=io.BytesIO(); i.save(b,'PNG',compress_level=9); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
def clean(i):                       # painted-in soft shadows go, the real ones below replace them
    a=np.array(i.convert('RGBA')); a[a[...,3]<200]=0; return Image.fromarray(a)
def own(n): return clean(Image.open(f'{H}/{n}.png'))
def ga(n): return clean(Image.open(f'{A}/{n}.png'))
def shade(i,fx,fy,mode):            # light from the upper left: shadows fall right and a little down
    a=np.array(i); m=a[...,3]>0; h,w=m.shape; P=70; o=np.zeros((h+2*P,w+2*P),bool)
    def lay(xx,yy):
        for p,q in((0,0),(1,0),(0,1)): o[np.clip(np.round(yy).astype(int)+q+P,0,h+2*P-1),np.clip(np.round(xx).astype(int)+p+P,0,w+2*P-1)]=True
    yy,xx=np.nonzero(m)
    if mode=='low': lay(xx+1,yy+1)
    else:
        green=(a[...,1].astype(int)>=a[...,0])&m
        if mode=='palm':
            k=~green[yy,xx]; up=fy-yy[k]; lay(xx[k]+up*.42,fy+up*.24-1)
            yy,xx=np.nonzero(green); cy=yy.mean(); up=fy-cy; lay(xx+up*.42,fy+up*.24+(yy-cy)*.5)
        else: up=np.maximum(0,fy-1-yy); lay(xx+up*.42,fy-1+up*.24)
        # contact shade hugging the foot
        base=np.nonzero(m[max(0,int(fy)-5):int(fy)+1].any(0))[0]
        if len(base):
            cx,rx=(base[0]+base[-1])/2+1,(base[-1]-base[0])/2+2; gy,gx=np.mgrid[0:h+2*P,0:w+2*P]; o|=((gx-P-cx)/rx)**2+((gy-P-fy+1)/max(2,min(4,rx*.3)))**2<=1
    r=np.zeros(o.shape+(4,),'uint8'); r[o,3]=255; r=Image.fromarray(r); bb=r.getbbox(); return r.crop(bb),bb[0]-P,bb[1]-P
S={}; IT=[]
def add(k,i,x,y,fx=None,fy=None,mode='cast',flip=False,slot='',opt='',solid=None,tall=0):
    """x,y = where the foot stands (cast, palm) or the middle (low)"""
    if fx is None: fx=i.width/2; fy=i.height if mode!='low' else i.height/2
    if flip: i=ImageOps.mirror(i); fx=i.width-1-fx; k+='_m'
    if k not in S:
        if mode!='low': bb=i.getbbox(); fy2=bb[3]
        s,sx,sy=shade(i,fx,fy if mode=='palm' else (bb[3] if mode=='cast' else 0),mode); S[k]=[b64(i),b64(s),sx,sy]
    if mode=='cast': fy=i.getbbox()[3]
    IT.append([k,round(x-fx),round(y-fy),round(y),{'low':1,'palm':2,'cast':0}[mode],slot,opt,solid or 0,tall])
sheet=Image.open(A+'/palm_cut.png').convert('RGBA')
PAL=[((0,9,58,49),(27,44)),((0,193,58,49),(30,44)),((0,376,72,87),(33,84)),((0,684,92,79),(12,76)),((0,1009,56,91),(27,88)),((0,1319,88,70),(41,67)),None,((0,1881,89,91),(44,88))]
def palm(n,x,y,flip=False):
    b,f=PAL[n]; i=clean(sheet.crop((b[0],b[1],b[0]+b[2],b[1]+b[3]))); add(f'palm{n}',i,x,y,f[0],f[1],'palm',flip,solid=[x,y,9 if n in(5,7) else 6,4],tall=1)
def E(x): return int(edge(np.float64(x)))
def SHO(x): return int(shore(np.float64(x)))
# ---- palms: three groups, single old ones along the grass, two far back
for p in [(2,176,318),(3,214,352),(0,118,360),(7,262,322),(5,1000,332),(7,1068,372),(3,948,388,True),(0,1112,398),(2,924,340),(3,634,250,True),(2,668,262),(0,600,272),(4,36,226),(4,1172,236),(4,450,118),(1,846,150),(2,300,96),(7,980,104),(5,130,92),(3,560,84)]: palm(*p)
# ---- behind the beach: the game's own bushes and grass
for k,x,y in [('bush_large_1',210,72),('bush_large_2',390,64),('bush_large_1',700,72),('bush_large_2',880,58),('bush_large_1',1100,96),('fern_1',240,84),('fern_2',360,82),('fern_1',730,88),('fern_2',906,76),('fern_1',500,72)]: add(k,ga('plants/'+k),x,y,solid=[x,y,13,6] if 'bush' in k else None)
for _ in range(46):
    x,y=rnd.choice([(330,40),(620,46),(800,96),(1030,56),(70,50)]); x+=rnd.gauss(0,34); y+=rnd.gauss(0,13)
    if 16<y<E(x)-18 and all(abs(x-q[1]-20)+abs(y-q[3])>14 for q in IT): k='tall_grass_%d'%rnd.randint(1,3); add(k,ga('plants/'+k),x,y)
for x in range(6,W,9):
    if rnd.random()<.5: k='grass_low_%d'%rnd.randint(1,4); add(k,ga('plants/'+k),x,E(x)+rnd.randint(-2,2))
for k,x,y in[('1',150,340),('2',230,352),('2',190,372),('1',640,268),('2',610,258),('1',980,356),('2',1040,384),('1',1090,366),('2',960,398)]: add('leaf_litter_'+k,ga('wood/leaf_litter_'+k),x,y,mode='low')
# ---- lilies: rings at the feet of the palms
LL=[('a',190,332),('2',156,330,1),('3',134,326),('2',240,362),('a',188,366,1),('3',160,372),('3',280,334),('a',244,336),
    ('a',1022,346),('2',976,342,1),('3',1046,344),('a',1088,386),('2',1036,392,1),('3',1066,396),('3',926,394),('2',966,400),('a',900,352),('3',946,350),('3',1130,406),
    ('a',648,274),('2',618,280,1),('3',690,272),('2',692,256),('3',586,280)]
for j,(n,x,y,*f) in enumerate(LL):      # Biscu picked all three: tall ones at the back, ferns in between
    k='3' if n=='3' else {0:'a',1:'b',2:'c',3:'2',4:'a',5:'c'}[sum(q[0]!='3' for q in LL[:j])%6]
    add('spider_lily_'+k,own('spider_lily_'+k),x,y,flip=bool(f) and k!='b')
# ---- hedge pieces along the edge, with gaps to walk through
for r,(a,b) in enumerate([(0,76),(120,330),(560,612),(690,770),(870,1050),(1110,1200)]):
    x=a; j=0; w=b-a; old={1:[2,5],3:[1],4:[0,3],5:[1]}.get(r,[])
    while x<b-8:
        n='b' if j in old else 'a23a2'[j%5]; i=own('sea_grape_'+n); add('sea_grape_'+n,i,x+i.width/2,E(x+i.width/2)+(10 if n=='b' else 8),flip=j%4==1 and n!='b'); x+=int(i.width*(.86 if n=='b' else .74)); j+=1
# ---- sunflowers: two connected carpets in the sun
def carpet(cx,cy,rx,ry):
    for yy in range(-ry,ry+1,9):
        half=rx*math.sqrt(max(0,1-(yy/(ry+4))**2)); x=-half+rnd.randint(0,8)
        while x<half: 
            n='a' if abs(x)<half-18 else rnd.choice('23'); add('beach_sunflower_'+n,own('beach_sunflower_'+n),cx+x,cy+yy+rnd.randint(-1,1),mode='low',slot='sun',opt='old'); x+=25 if n=='a' else 20
    pts=[]                              # new: leafy pieces with sand between them at the rim, few flowers
    for _ in range(4000):
        t=rnd.random()*6.283; q=rnd.random()**.55; x,y=cx+rx*1.12*q*math.cos(t),cy+(ry+8)*q*math.sin(t)
        if all(math.hypot((x-u)*.55,(y-v)*1.25)>10+7*q for u,v,_ in pts): pts.append((x,y,q))
    for j,(x,y,q) in enumerate(sorted(pts,key=lambda p:p[1])):
        n=(('d','d2','d2','d','d3') if q<.75 else ('d4','d3','d4','d2'))[j%(5 if q<.75 else 4)]; add('beach_sunflower_'+n,own('beach_sunflower_'+n),x,y,mode='low',slot='sun',opt='new')
carpet(438,188,74,27); carpet(884,212,50,20)
# ---- vines: from the hedge down to the sea
for x,L,mir in[(250,'aa3',0),(150,'b',0),(716,'a2a3',0),(1010,'a23',1),(588,'c',0),(320,'c',0),(700,'3',1),(912,'b',0),(1150,'c',1),(40,'23',0)]:
    y0=E(x)+4; xx,y=x,y0
    for n in L:
        i=own('beach_vine_'+n); h=20 if n=='a' else 11
        if mir: xx-=i.width-1
        add('beach_vine_'+n,i,xx+i.width/2,y+i.height/2-(4 if n in 'bc' else 0),mode='low',flip=bool(mir))
        if not mir: xx+=i.width-1
        y+=h
for n,x,y in[('1',470,408),('3',508,424),('4',872,470),('2',560,470),('3',110,476),('1',1150,470)]:
    i=own('stilt_palm_'+n); bb=i.getbbox(); add('stilt_palm_'+n,i,x,y,i.width/2,bb[3],'palm',flip=(x==1150),solid=[x,y-3,{'1':15,'2':17,'3':8,'4':21}[n],6],tall=1)
# ---- the game's own rocks, wood and shore finds
def rock(k,x,y,r): add(k,ga('rocks/'+k),x,y,solid=[x,y-2,r,7])
rock('rock_group_1',770,430,19); rock('rock_group_2',812,442,15); rock('rock_group_1',66,436,19); rock('rock_pile',330,452,9)
add('pebbles',ga('rocks/pebbles'),842,446,mode='low'); add('pebbles',ga('rocks/pebbles'),100,446,mode='low')
for k,x in[('driftwood_2',560),('driftwood_2',1140),('driftwood_1',250)]: add(k,ga('wood/'+k),x,SHO(x)-34)
for k,x,d in[('shells',360,28),('shells',690,24),('shells',900,40),('shells',140,30),('seaweed_1',480,9),('seaweed_2',760,10),('seaweed_1',1000,10),('seaweed_2',200,9)]: add(k,ga('shore/'+k),x,SHO(x)-d,mode='low')
D=dict(W=W,H=Q,me=b64(person()),spr=S,items=IT,shore=[SHO(x) for x in range(W)],start=[318,300])
open(H+'/page/walk-data.js','w').write('const WALK='+json.dumps(D,separators=(',',':'))+';')
print(len(IT),'things',len(S),'sprites')

# ---- the three beaches side by side, for the sand plan
o=ground('areas').convert('RGBA'); L=[]
def P(i,x,y,fx,fy,mode): L.append((y,i,x-fx,y-fy,*shade(i,fx,fy,mode)))
for k,x,y in[('rock_group_1',1010,338),('rock_group_2',1056,350),('rock_group_1',1120,428),('rock_pile',900,446),('rock_pile',640,438)]: i=ga('rocks/'+k); P(i,x,y,i.width//2,i.getbbox()[3],'cast')
for n,x,y in[(3,622,262),(2,668,268),(4,1130,240),(0,560,300),(1,880,236)]: b,f=PAL[n]; P(clean(sheet.crop((b[0],b[1],b[0]+b[2],b[1]+b[3]))),x,y,f[0],f[1],'palm')
i=own('stilt_palm_1'); P(i,740,400,i.width//2,i.getbbox()[3],'palm')
q=Image.new('L',(W,Q))
for y,i,x0,y0,s,sx,sy in L: q.paste(66,(int(x0+sx),int(y0+sy)),s.split()[3])
o.paste((0,0,0,255),(0,0),q)
for y,i,x0,y0,*_ in sorted(L,key=lambda t:t[0]): o.alpha_composite(i,(int(x0),int(y0)))
o.crop((0,96,1200,576)).convert('RGB').quantize(255,dither=0).save(H+'/page/sand_areas.png')
