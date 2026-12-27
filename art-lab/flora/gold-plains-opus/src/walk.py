# the walkable Gold Plains with a corner of the green meadow and the lake -> page/ground.png and page/walk-data.js. Pieces and shadows as in boulder-fields-opus.
import sys,os,math,random,json,io,base64
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.path.insert(1,r'D:\Monkey Island\art-lab\forests\src'); sys.dont_write_bytecode=True
import numpy as np
from PIL import Image,ImageOps
from sheet import A,H
from person import person
W,Q=1400,760; rnd=random.Random(21); START=(560,400)
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])
Y,X=np.mgrid[0:Q,0:W].astype(float); BA=np.tile(B4,(Q//4+1,W//4+1))[:Q,:W]
dit=lambda v:v*16>BA+.5
def nz(x,y,s,k):
    r=lambda i,j:np.modf(np.abs(np.sin(i*127.1+j*311.7+k*74.7)*43758.5453))[0]
    x,y=x/s,y/s; i,j=np.floor(x),np.floor(y); f,g=x-i,y-j; f=f*f*(3-2*f); g=g*g*(3-2*g)
    return (r(i,j)*(1-f)+r(i+1,j)*f)*(1-g)+(r(i,j+1)*(1-f)+r(i+1,j+1)*f)*g
hx=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],float)
wob=lambda x,y,k,a:(nz(x,y,46,k)-.5)*a+(nz(x,y,17,k+9)-.5)*a*.45
el=lambda x,y,L:np.max([1-np.hypot((x-a)/p,(y-b)/q) for a,b,p,q in L],axis=0)
# the places, all with bent edges; above 0 = inside
lake =lambda x,y:el(x,y,[(1330,455,255,205),(1395,620,190,120)])+wob(x,y,3,.22)
meadow=lambda x,y:(x-(985+70*np.sin(y/120+.8)+26*np.sin(y/47)))/150+wob(x,y,5,.7)       # 0..1 while gold turns green
dry  =lambda x,y:el(x,y,[(215,165,215,105),(400,120,90,60)])+wob(x,y,7,.4)
TALL=[(610,215,175,92),(720,270,130,70),(170,400,150,68),(850,440,105,78),(300,440,80,40)]
tall =lambda x,y:el(x,y,TALL)+wob(x,y,11,.5)
red  =lambda x,y:1-np.abs(y-(612+36*np.sin(x/130)+.05*x))/86+wob(x,y,13,.75)-np.maximum(0,(x-800)/110)    # one long belt in the south, a third of the plain
beard=lambda x,y:el(x,y,[(430,300,74,44),(680,470,88,42),(400,500,50,24),(930,250,62,44),(90,300,46,30)])+wob(x,y,17,.45)
grain=np.array(Image.open(A+'/grain.png').convert('RGB')).astype(float); grain=np.tile(grain,(Q//grain.shape[0]+1,W//grain.shape[1]+1,1))[:Q,:W]
def ground():
    c=np.ones((Q,W,3))*hx('c2b468'); n=nz(X,Y,40,1)*.6+nz(X,Y,15,2)*.4
    c[dit((n-.56)*5)]=hx('b4a55c'); c[dit((nz(X+Y*.4,Y*2,46,3)-.62)*5)]=hx('cfc37c')
    t=tall(X,Y); c[dit(t*3+.2)]=hx('ab9b55'); 
    d=dry(X,Y); c[dit(d*5+.5)]=hx('b79a62'); k=dit(d*5-.4); c[k]=hx('a87f56'); c[k&dit((n-.52)*5)]=hx('9b7049'); c[k&dit((nz(X,Y*1.7,24,8)-.6)*5)]=hx('b8906a')
    q=random.Random(5); kk=dry(X,Y)>.12                                   # thin cracks: open crooked lines with a side branch
    for _ in range(70):
        x,y=q.uniform(20,W//2),q.uniform(20,Q-20); a=q.choice((0,3.14))+q.uniform(-.5,.5)
        for n_,a0 in((q.randint(9,20),a),(q.randint(4,8),a+q.choice((-1,1))*1.1)):
            u,v,b=x,y,a0
            for _ in range(n_):
                u+=math.cos(b); v+=math.sin(b)*.7; b+=q.uniform(-.45,.45)
                if 0<=u<W and 0<=v<Q and kk[int(v),int(u)]: c[int(v),int(u)]=hx('875f40')
    m=meadow(X,Y); c[dit(m*1.5+.5)]=hx('a5ac60'); c[dit(m*1.5-.1)]=hx('87a35e'); g=dit(m*1.5-.75); c[g]=hx('6f9a5c'); c[g&dit((n-.56)*5)]=hx('648f53'); c[g&dit((nz(X+Y*.4,Y*2,46,3)-.62)*5)]=hx('7ea766')
    l=lake(X,Y); wet=l>0; gy,gx=np.gradient(l); ds=l/np.maximum(np.hypot(gx,gy),2e-3)      # ds = steps from the shore
    c[dit(ds/9+1.9)&~wet]=hx('8a7650'); c[(ds>-10)&~wet]=hx('6f5a40'); c[(ds>-4)&~wet]=hx('584634')   # mud bank
    out=c*grain/236
    w=np.ones((Q,W,3))*hx('7f8f6a'); w[dit(l*16-.3)]=hx('6a9c8d'); w[dit(l*10-.75)]=hx('558b88'); w[dit(l*6-1.05)]=hx('4a8080'); w[dit(l*4.5-1.6+(n-.5))]=hx('3b6d72')
    w[ds<4.2]=hx('cfdcc8'); w[ds<2.4]=hx('6b7a5c')
    gl=(np.modf(np.abs(np.sin(np.floor(X/9)*17.3+Y*91.7)*5211.3))[0]>.993)&(l>.09); w[gl]=hx('9cc4bd')
    return Image.fromarray(np.clip(np.where(wet[...,None],w,out),0,255).astype('uint8'))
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
        if mode=='palm':
            green=(a[...,1].astype(int)>=a[...,0])&m; k=~green[yy,xx]; up=fy-yy[k]; lay(xx[k]+up*.42,fy+up*.24-1)
            yy,xx=np.nonzero(green); cy=yy.mean(); up=fy-cy; lay(xx+up*.42,fy+up*.24+(yy-cy)*.5)
        else: up=np.maximum(0,fy-1-yy); lay(xx+up*.42,fy-1+up*.24)
        base=np.nonzero(m[max(0,int(fy)-5):int(fy)+1].any(0))[0]
        if len(base):
            cx,rx=(base[0]+base[-1])/2+1,(base[-1]-base[0])/2+2; gy,gx=np.mgrid[0:h+2*P,0:w+2*P]; o|=((gx-P-cx)/rx)**2+((gy-P-fy+1)/max(2,min(4,rx*.3)))**2<=1
    r=np.zeros(o.shape+(4,),'uint8'); r[o,3]=255; r=Image.fromarray(r); bb=r.getbbox(); return r.crop(bb),bb[0]-P,bb[1]-P
S={}; IT=[]
def add(k,i,x,y,fx=None,fy=None,mode='cast',flip=False,slot='',opt='',solid=None,tall=0,wind=0):
    if fx is None: fx=i.width/2; fy=i.height if mode!='low' else i.height/2
    if flip: i=ImageOps.mirror(i); fx=i.width-fx; k+='_m'
    if k not in S:
        bb=i.getbbox(); s,sx,sy=shade(i,fx,fy if mode=='palm' else (bb[3] if mode=='cast' else 0),mode); S[k]=[b64(i),b64(s),sx,sy]
    if mode=='cast': fy=i.getbbox()[3]
    IT.append([k,round(x-fx),round(y-fy),round(y),{'low':1,'palm':2,'cast':0}[mode],slot,opt,solid or 0,tall,wind])
NOSH=b64(Image.new('RGBA',(1,1)))
def decal(k,x,y):                  # soft patches that lie in the ground itself, so no shadow
    i=Image.open(f'{A}/{k}.png').convert('RGBA'); S.setdefault(k,[b64(i),NOSH,0,0]); IT.append([k,x-i.width//2,y-i.height//2,y-900,1,'','',0,0,0])
class Near(list):                   # remembers places in squares, so a look round is quick
    def __init__(s): s.g={}
    def append(s,u): s.g.setdefault((int(u[0])//60,int(u[1])//60),[]).append(u)
    def near(s,x,y): return (u for i in(-1,0,1) for j in(-1,0,1) for u in s.g.get((int(x)//60+i,int(y)//60+j),()))
SOL=[]; USED=Near(); f_=lambda fn:(lambda x,y:float(fn(np.float64(x),np.float64(y))))
def quick(f):                        # the whole map once, then only look the place up
    m=f(X,Y); return lambda x,y:float(m[min(Q-1,max(0,round(y))),min(W-1,max(0,round(x)))])
LK,MD,DR,TL,RD,BD=map(quick,(lake,meadow,dry,tall,red,beard))
def free(x,y,r=9,gap=0,start=24): return 12<x<W-12 and 30<y<Q-24 and all(((x-a)/(p+r))**2+((y-b)/(q+r*.6))**2>1 for a,b,p,q in SOL) and all(math.hypot(x-a,(y-b)*1.5)>r+q+gap for a,b,q in USED.near(x,y)) and math.hypot(x-START[0],y-START[1])>start
def spots(n,r,ok,gap=0,tries=9000,box=(14,34,W-14,Q-26)):
    o=[]
    for _ in range(tries):
        if len(o)==n: break
        x,y=round(rnd.uniform(box[0],box[2])),round(rnd.uniform(box[1],box[3]))
        if ok(x,y) and free(x,y,r,gap): USED.append((x,y,r)); o.append((x,y))
    return o
# ---- game trees, few and far apart
from core import TREES,regrass
TR=[('Sea almond',470,372),('Sea almond',905,340,1),('Young round',75,520),('Sea almond',330,660,1),('Tall narrow',1085,130),('Young round',1150,205,1),('Sea almond',1010,640),('Twin stem',1060,325),('Young round',780,125),('Tall narrow',1290,110),('Young round',1180,690)]
def tree(n,x,y,l=0):
    t=TREES[n]; c=t['crowns'][l]; f=t['foot']; tr=regrass(t['trunk'],(111,154,92) if MD(x,y)>.6 else (168,168,96)); b=Image.new('RGBA',(260,260)); fx,fy=130,220
    b.alpha_composite(clean(tr),(fx-f[0],fy-f[1])); b.alpha_composite(clean(c),(fx-c.width//2,fy-t['up']-c.height//2)); bb=b.getbbox(); b=b.crop(bb)
    add('T'+n+str(l)+str(MD(x,y)>.6),b,x,y,fx-bb[0],fy-bb[1],'palm',solid=[x,y-2,t['half']+1,4],tall=1); SOL.append([x,y-2,t['half']+3,5]); USED.append((x,y,8))
for q in TR: tree(*q)
RS=Image.open(A+'/rocks_sheet.png').convert('RGBA')
def rock(r,c): y0,y1=[(0,16),(24,51),(52,84),(83,98)][r]; i=clean(RS.crop((c*40,y0,c*40+40,y1))); return i.crop(i.getbbox())
for r,c,x,y in((1,0,520,140),(0,1,541,146),(2,1,1012,455),(0,2,1033,461),(1,2,60,650),(1,1,770,390),(0,0,1230,240)):
    i=rock(r,c); s=[x,y-3,i.width/2-1,max(3,i.height*.28)]; add(f'r{r}{c}',i,x,y,solid=s); SOL.append(s); USED.append((x,y,i.width/2))
def put(slot,opt,n,names,x,y,low=False,wind=0,solid=None):
    k=names[(n//3)%len(names)]; add(k,own(k),x,y,mode='low' if low else 'cast',slot=slot,opt=opt+('m' if 'abc'[n%3]==opt else ''),flip=n%4==1,solid=solid,wind=wind)
# ---- termite mounds: on the dry earth in the north-west, one to three together, solid
MO=[[(150,178,0),(192,196,1),(116,200,2)],[(290,150,0),(326,166,1)],[(395,132,1),(372,146,2)],[(66,128,1)],[(232,232,2),(255,240,2)]]
for n,grp in enumerate(MO):
    for x,y,z in grp:
        for o in 'abc':
            k=dict(a=['mound_a','mound_a2','mound_a3'],b=['mound_b','mound_b2','mound_b2'],c=['mound_c','mound_c2','mound_c2'])[o][z]; i=own(k); w=i.width/2-3
            add(k,i,x,y,slot='mound',opt=o+('m' if 'abc'[n%3]==o else ''),solid=[x,y-4,w,5],flip=z==1 and n%2==1)
        SOL.append([x,y-4,16 if z==0 else 11,6]); USED.append((x,y,17 if z==0 else 11))
# ---- velvet leaf: at the feet of the trees and in the green change
for n,(x,y) in enumerate([(452,380),(490,383),(886,349),(926,346),(94,527),(312,669),(350,668)]+spots(9,12,lambda x,y:-.25<MD(x,y)<.5 and LK(x,y)<-.2)):
    if n<7: USED.append((x,y,12))
    k=('velvet','velvet2')[n%2]; add(k,own(k),x,y,slot='velvet',opt='y',flip=n%3==1)
# ---- the three grasses grow into each other: each keeps its heart, and between the hearts they mix in small drifts
def drift(k): return (nz(X,Y*1.3,58,k)-.5)*2.1+(nz(X,Y*1.3,22,k+5)-.5)*1.5     # big and small drifts, as maps
KIND=('tall','beard','red'); _t,_b,_r=tall(X,Y),beard(X,Y),red(X,Y)
# an open plain: the tall grass stands in a few loose islands, red and beard grass only here and there in small groups
VAL=dict(tall=np.clip(_t,-.6,.5)*1.1+drift(61)*.6-.02, beard=np.clip(_b,-.3,.3)*.5+drift(71)*.95-.52, red=np.clip(_r,-.3,.3)*.35+drift(81)*.95-.54)
OK=(meadow(X,Y)<.35)&(lake(X,Y)<-.2)&(dry(X,Y)<-.02)
PL=[]; MOST=dict(tall=600,beard=170,red=190); GAP=dict(tall=6.1,beard=7.2,red=6.8); LONE=dict(tall=.0,beard=.012,red=.010)
for k in('red','beard','tall'):
    m=0
    for _ in range(16000):
        if m==MOST[k]: break
        x,y=round(rnd.uniform(14,1080)),round(rnd.uniform(34,Q-26))
        if not OK[y,x]: continue
        v=float(VAL[k][y,x])+rnd.uniform(-.1,.1)
        if (v>0 or rnd.random()<LONE[k]) and free(x,y,GAP[k]): USED.append((x,y,GAP[k])); PL.append((x,y,k,v)); m+=1
for n,(x,y,k,v) in enumerate(PL):
    e=v<.16
    if k=='beard': put('beard','a',n,['beard_a3','beard_a2'] if e else ['beard_a','beard_a2'],x,y,wind=1); put('beard','b',n,['beard_b2'] if e else ['beard_b','beard_b2'],x,y,wind=1); put('beard','c',n,['beard_c2'] if e else ['beard_c','beard_c2'],x,y,wind=1)
    elif k=='red': put('red','a',n,['red_a3','red_a2'] if e else ['red_a','red_a2','red_a'],x,y,wind=1); put('red','b',n,['red_b2'] if e else ['red_b','red_b','red_b2'],x,y,wind=1); put('red','c',n,['red_c2'] if e else ['red_c','red_c2'],x,y+(0 if e else 3),True)
    else: t=rnd.choice(('tall_grass_edge_1','tall_grass_edge_2','tall_grass_2') if v<.1 else ('tall_grass_1','tall_grass_2','tall_grass_3','tall_grass_seed','tall_grass_seed')); add(t,ga(t),x,y,flip=rnd.random()<.4,wind=1)
for x,y in spots(26,8,lambda x,y:TL(x,y)<-.1 and RD(x,y)<0 and MD(x,y)<.2 and DR(x,y)<-.2): k='dry_grass_patch_%d'%rnd.randint(1,2); decal(k,x,y)
for x,y in spots(28,6,lambda x,y:DR(x,y)<.1 and MD(x,y)<.8 and LK(x,y)<-.2): k='tall_grass_%d'%rnd.randint(1,3); add(k,ga(k),x,y,wind=1)
for x,y in spots(200,4,lambda x,y:DR(x,y)<-.05 and LK(x,y)<-.1): k='grass_low_%d'%rnd.randint(1,4); add(k,ga(k),x,y)
for x,y in spots(44,6,lambda x,y:MD(x,y)>.75 and LK(x,y)<-.12 and nz(np.float64(x),np.float64(y),60,31)>.45): k='flowers_'+rnd.choice(('white','yellow','violet')); add(k,ga(k),x,y)
for x,y in spots(14,7,lambda x,y:MD(x,y)>.75 and LK(x,y)<-.12): k='fern_%d'%rnd.randint(1,2); add(k,ga(k),x,y)
for x,y in spots(8,6,lambda x,y:DR(x,y)>.05): add('pebbles',ga('pebbles'),x,y,mode='low')
# ---- lake edge, drafts from the lake gallery as scenery: reeds and cattails in the mud, lily pads on the water
def piece(n,j=0):
    i=ga(n); c=(np.array(i)[...,3]>0).any(0); r=[]; s=None
    for q,v in enumerate(list(c)+[False]):
        if v and s is None: s=q
        if not v and s is not None: r.append((s,q)); s=None
    i=i.crop((r[j][0],0,r[j][1],i.height)); i=i.crop(i.getbbox())
    if n[:4]=='lily':                 # one pad at a time
        a=(np.array(i)[...,3]>0).any(1); z=[q for q in range(1,i.height-1) if not a[q]]
        if z: i=i.crop((0,z[-1]+1,i.width,i.height) if j%2 else (0,0,i.width,z[0])); i=i.crop(i.getbbox())
    return i
REED=[]; UNDER=[]; import reeds
_l=lake(X,Y); _gy,_gx=np.gradient(_l); DS=np.clip(_l/np.maximum(np.hypot(_gx,_gy),2e-3),-60,60)
def shore(x,y,w=8):                 # 1 stands in the water, -1 in the mud, 0 would straddle the foam
    if not(w<x<W-w and 40<y<Q-30): return 0
    d=[float(DS[y+v,x+u]) for u,v in((0,0),(-w,-2),(w,-2),(0,4),(0,-5))]
    return 1 if min(d)>4.5 and d[0]<17 else -1 if max(d)<-1.5 and d[0]>-10 else 0
def plant(k,x,y,wet,own_=None):
    f=rnd.random()<.5; i=own_ or piece(k); i=ImageOps.mirror(i) if f else i; sd=sum(map(ord,k))+f
    if own_: a=np.array(i); q=[u for u in range(i.width) if a[-1,u,3]]; pi,cx,rx,cut=i,sum(q)/len(q),2,{u:i.height-1 for u in q}
    else: pi,cx,rx,cut=reeds.foot(i,wet,sd)
    key=f"{k}_{'w' if wet else 'm'}{int(f)}"; x0,y0=round(x-cx),y-pi.height+4 if not own_ else y-pi.height+1
    if key not in S:
        lo=np.array(pi); lo[:round(pi.height*.5)]=0; s_,sx,sy=shade(Image.fromarray(lo),cx,pi.height-3 if not own_ else pi.height,'cast'); S[key]=[b64(pi),NOSH if wet else b64(s_),0 if wet else sx,0 if wet else sy]
    IT.append([key,x0,y0,y,0,'','',0,0,1]); UNDER.append((pi,x0,y0,cx,rx,cut,wet,len(UNDER)+1) if not own_ else (pi,x0,y0-0,cx,1.5,cut,wet,None)); return pi,x0
BED=[]
for _ in range(60000):
    if len(BED)==46: break
    x,y=rnd.randint(960,W-10),rnd.randint(50,Q-32); q=shore(x,y)
    if q and nz(np.float64(x),np.float64(y),70,41)>.47 and free(x,y,4) and all(math.hypot(x-a,(y-b)*1.7)>13 for a,b in BED):
        BED.append((x,y)); k=rnd.choice(('reed_1','reed_1','reed_2','reed_3','cattail_1','cattail_2','cattail_3')); pi,x0=plant(k,x,y,q>0); a=np.array(pi)[...,3]>0; t=int(np.argmax(a.any(1))); REED.append((x0+int(np.nonzero(a[t])[0].mean()),y,pi.height-4-t))
n_=0
for _ in range(60000):
    if n_==38: break
    x,y=rnd.randint(960,W-10),rnd.randint(50,Q-32); q=shore(x,y,3)
    if q and any(9<math.hypot(x-a,(y-b)*1.5)<20 for a,b in BED) and all(math.hypot(x-a,(y-b)*1.5)>9 for a,b in BED): v=rnd.randint(1,4); plant(f'shoot_{v}',x,y,q>0,reeds.shoot(v)); BED.append((x,y)) if rnd.random()<.0 else None; n_+=1
LIL=[]
for _ in range(60000):
    if len(LIL)==13: break
    x,y=rnd.randint(980,W-40),rnd.randint(60,Q-50)
    if .09<LK(x,y)<.3 and DS[y,x]>16 and all(math.hypot((x-a)*.8,y-b)>21 for a,b in LIL) and all(math.hypot(x-a,y-b)>24 for a,b in BED): LIL.append((x,y)); k=rnd.choice(('lily_1','lily_2')); j_=rnd.choice((0,1,1)); add(f'{k}_{j_}',piece(k,j_),x,y,mode='low')
NOGO=(lake(X,Y)>0)|(Y>Q-22)
# ---------------- insects: pictures and homes; walk.js moves them
sp=lambda ok,n,r=30: [p for p in (lambda U:[q for q in U])(_sp(ok,n,r))]
def _sp(ok,n,r):
    o=[]
    for _ in range(20000):
        if len(o)==n: break
        x,y=rnd.randint(40,W-40),rnd.randint(60,Q-50)
        if ok(x,y) and all(math.hypot(x-a,y-b)>r for a,b in o): o.append((x,y))
    return o
from bugs import OUT
raw=lambda n:b64(Image.open(f'{H}/{n}.png').convert('RGBA'))
BUG=dict(pic={n:raw(n) for n in OUT},tumble=[raw(f'tumble_{i}') for i in(1,2,3,4)],
 gold=[(610,372),(520,440)]+sp(lambda x,y:MD(x,y)<0 and DR(x,y)<.1,19,85),
 blue=sp(lambda x,y:MD(x,y)>.3 and LK(x,y)<-.05,6,75),white=sp(lambda x,y:MD(x,y)>-.1 and LK(x,y)<-.05,6,75),
 hop=[(600,425),(530,380)]+sp(lambda x,y:MD(x,y)<.2 and DR(x,y)<.2 and TL(x,y)<0,26,58),
 drag=sp(lambda x,y:-.1<LK(x,y)<.22 and y<Q-60,4,110),damsel=sp(lambda x,y:-.06<LK(x,y)<.08,4,100),
 water=sp(lambda x,y:.13<LK(x,y)<.4,6,70),fire=sp(lambda x,y:MD(x,y)>.1 and LK(x,y)<.1,48,24)+sp(lambda x,y:TL(x,y)>0,24,32)+sp(lambda x,y:.02<LK(x,y)<.2,10,40)+sp(lambda x,y:MD(x,y)<0 and TL(x,y)<0 and DR(x,y)<0,12,60),reeds=[r for r in REED if r[0]<W-20])
NB=io.BytesIO(); Image.fromarray((NOGO*255).astype('uint8')).convert('1').save(NB,'PNG'); nogo='data:image/png;base64,'+base64.b64encode(NB.getvalue()).decode()
if __name__=='__main__':
    gr=ground(); ga_=np.array(gr); [reeds.under(ga_,*u) for u in sorted((u for u in UNDER if u[7]),key=lambda u:u[2])]; gr=Image.fromarray(ga_); gr.quantize(255,dither=0).save(H+'/page/ground.png',optimize=True)
    D=dict(W=W,H=Q,me=b64(person()),nogo=nogo,spr=S,items=IT,start=START,bug=BUG)
    open(H+'/page/walk-data.js','w').write('const WALK='+json.dumps(D,separators=(',',':'))+';')
    print(len(IT),'things',len(S),'sprites',{k:len(v) for k,v in BUG.items()},{k:sum(t[5]==k and 'm' in t[6] for t in IT) for k in('red','beard','mound')},'tall',sum(t[0].startswith('tall') for t in IT))
    pk=dict(red='m',beard='m',mound='m',velvet='y'); im=lambda u:Image.open(io.BytesIO(base64.b64decode(u.split(',')[1]))).convert('RGBA')
    PI={k:(im(v[0]),im(v[1]).split()[3]) for k,v in S.items()}; g=gr.convert('RGBA'); live=[t for t in IT if not t[5] or pk[t[5]] in t[6]]; sh=Image.new('L',(W,Q),0)
    for t in live: q=S[t[0]]; sh.paste(66,(t[1]+q[2],t[2]+q[3]),PI[t[0]][1])
    g=Image.composite(Image.new('RGBA',(W,Q),(0,0,0,255)),g,sh)
    for t in sorted(live,key=lambda t:(t[4]!=1,t[3])): j=PI[t[0]][0]; g.paste(j,(t[1],t[2]),j)
    p=person().crop((0,0,12,18)); g.paste(p,(START[0]-6,START[1]-18),p)
    g=g.convert('RGB'); g.save(H+'/scene.png'); ImageOps.grayscale(g).save(H+'/scene_grey.png')
