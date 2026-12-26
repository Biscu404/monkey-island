# the walkable stone coast -> page/ground_a|b|c.png and page/walk-data.js. Shadows are made here, one for every standing or lying thing.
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
from PIL import ImageFilter
shore=lambda x:566-14*np.exp(-((x-400)/90)**2)-18*np.exp(-((x-820)/100)**2)+5*np.sin(x/41)+2*np.sin(x/13)
edge=lambda x:78+22*np.exp(-((x-150)/130)**2)+16*np.exp(-((x-690)/100)**2)+26*np.exp(-((x-1100)/120)**2)+4*np.sin(x/23)+2*np.sin(x/9)
SHF=[(150,420,140,62),(190,540,130,60),(60,250,56,26),(585,372,132,50),(610,520,100,74),(980,318,128,50),(1050,470,120,78),(1000,590,90,44),(385,212,66,26),(790,196,64,24)]
# flat salt pools lying in the shelves: each one a few ellipses, no ring of stones (the ringed pool is the drinking water)
POOL=[[(130,420,38,15),(164,428,26,12)],[(214,520,40,17),(186,512,24,11)],[(560,372,40,15),(592,380,30,13)],[(622,500,36,18),(600,490,26,12)],[(965,316,36,14),(1000,322,24,10)],[(1070,462,42,19),(1036,452,28,13)],[(388,212,24,8)]]
hx=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],float)
MIX={'a':['dcbb62','e8cf82','b8944a','bf9c52','997a44'],'b':['d0b86c','ddc98a','ad9350','b39a5a','8f7a4a'],'c':['e3cf70','efe095','bfa352','c6ab5c','a18848']}
ST=[hx(h) for h in('2c302c','414438','55564a','6a6a5a','82806a','a09b7e')]
def tile(f): a=np.array(Image.open(A+f).convert('RGB')).astype(float); return np.tile(a,(Q//a.shape[0]+1,W//a.shape[1]+1,1))[:Q,:W]
grain,wt=tile('/grain.png'),tile('/water.png')
def fld(x,y): return np.max([1-((x-a)/p)**2-((y-b)/q)**2 for a,b,p,q in SHF],axis=0)+(nz(x,y,30,11)-.5)*.9
# broad slabs with cracks: the slab a pixel belongs to is the nearest point of a shaken grid
CW,CH=31,17; wx,wy=X+(nz(X,Y,11,21)-.5)*7,Y+(nz(X,Y,11,22)-.5)*5
hs=lambda i,j,k:np.modf(np.abs(np.sin(i*91.7+j*47.3+k*13.9)*9631.7))[0]
gi,gj=np.floor(wx/CW),np.floor(wy/CH); best=np.full((Q,W),1e9); SI_,SJ_=gi.copy(),gj.copy()
for di in(-1,0,1):
    for dj in(-1,0,1):
        i,j=gi+di,gj+dj; d=((wx-(i+.15+.7*hs(i,j,1))*CW)/1.7)**2+(wy-(j+.15+.7*hs(i,j,2))*CH)**2; k=d<best; best[k]=d[k]; SI_[k]=i[k]; SJ_[k]=j[k]
STONE=fld((SI_+.15+.7*hs(SI_,SJ_,1))*CW,(SJ_+.15+.7*hs(SI_,SJ_,2))*CH)>0.05
sid=SI_*1000+SJ_
sh_=lambda m,dx,dy:np.roll(np.roll(m,dy,0),dx,1)
def grow(m,n): return np.array(Image.fromarray(m.astype('uint8')*255).filter(ImageFilter.MaxFilter(2*n+1)))>0
WET=np.zeros((Q,W),bool)
for grp in POOL:
    v=np.max([1-((X-a)/p)**2-((Y-b)/q)**2 for a,b,p,q in grp],axis=0)+(nz(X,Y,9,31)-.5)*.5; WET|=v>0
WET&=STONE&~grow(~STONE,3)
FACE=~STONE&(sh_(STONE,0,1)|sh_(STONE,0,2)|sh_(STONE,0,3)|sh_(STONE,0,4)); FACE[:5]=False
def ground(m):
    T=[hx(h) for h in MIX[m]]; sh,ed=shore(X),edge(X); n=nz(X,Y,34,1)*.65+nz(X,Y,13,2)*.35; d1=Y-ed
    c=np.ones((Q,W,3))*T[0]
    c[dit((nz(X+Y*.6,Y*2.6,46,3)-.56)*5)]=T[1]
    near=np.array(Image.fromarray(((STONE|FACE)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(7))).astype(float)/255
    c[dit((near-.1)*3.4+(n-.5)*1.2)]=T[3]
    d=(Y-(sh-40-7*np.sin(X/60)))/40+(n-.5)*.35; c[dit(d*4)]=T[3]; c[dit((d-.66)*4.5)]=T[4]
    c[(d1<4)&dit(1-d1/4)]=T[2]
    G=np.where(dit((nz(X,Y,40,5)-.5)*3+np.maximum(0,(d1+6)/12))[...,None],np.array((138,132,62.)),np.array((156,148,72.)))
    c=np.where((d1<0)[...,None],G,c); c=np.minimum(255,c*grain/236)
    e=Y-sh; t=e/60; pale=np.array((170,216,188.)); mid=pale+(wt-pale)*.45
    s=np.where(dit((t-.62)*2.8)[...,None],wt,np.where(dit((t-.14)*2.4)[...,None],mid,pale))
    f2=sh+15+3*np.sin(X/23); s[(Y-f2>=0)&(Y-f2<1)&(np.sin(X/11)+np.sin(X/29+2)>.3)]=(224,238,220)
    s[e<2+(np.sin(X/7.3)+np.sin(X/17+1)>.3)]=(244,246,232)
    c=np.where((e>=0)[...,None],s,c); sea=e>=0
    # shadow of the shelf, then foam where the sea touches it
    low=~STONE&~FACE; sd=low&(sh_(FACE|STONE,1,2)|sh_(FACE|STONE,2,1)); c[sd&~sea]*=.76; c[sd&sea&(nz(X,Y,7,41)>.42)]=(232,240,224)
    k=2.6+(hs(SI_,SJ_,3)-.5)*1.5+(nz(X,Y,17,42)-.5)*1.4-np.clip((Y-sh+70)/70,0,1)*1.1-grow(WET,4)*.7
    kk=np.clip(np.floor(k)+dit(k-np.floor(k)),1,4).astype(int)
    diff=lambda dx,dy:(sh_(sid,dx,dy)!=sid)|~sh_(STONE,dx,dy)
    lit=diff(1,0)|diff(0,1); dark=diff(-1,0)|diff(0,-1); kk=np.where(lit,np.minimum(5,kk+1),kk); kk=np.where(dark,0,kk)
    R=np.stack(ST)[kk]
    R=R*(.55+.45*grain/236); c=np.where(STONE[...,None],R,c)
    c[FACE]=ST[1]; c[FACE&sh_(STONE,0,1)]=ST[2]; c[FACE&(nz(X,Y*.3,5,43)>.62)]=ST[0]
    # pools: dark far wall, deep water, light near rim, two glints
    wall=WET&~(sh_(WET,0,3)); deep=WET&~wall; c[deep]=hx('3f7270'); c[deep&dit((nz(X,Y,19,44)-.45)*4)]=hx('2c5a5c'); c[deep&~sh_(WET,0,-3)]=hx('6fa398'); c[wall]=ST[0]; c[wall&~sh_(WET,0,1)]=ST[1]
    c[deep&(nz(X*.35,Y*1.6,8,45)>.8)]=hx('9cc2b4'); c[~WET&STONE&sh_(WET,0,1)]=hx('a9a688'); c[~WET&STONE&sh_(WET,1,0)]=hx('8d8a70')
    return Image.fromarray(np.clip(c,0,255).astype('uint8'))
for m in MIX: ground(m).quantize(255,dither=0).save(H+f'/page/ground_{m}.png',optimize=True)
NOGO=WET|((Y>shore(X)+9)&~STONE)|(Y>Q-22)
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
REF=H+'/src/ref/'
def rf(n): return clean(Image.open(REF+n+'.png'))
def lichen(i,o,seed):               # golden crust on the lit upper faces of the game's own rock
    a=np.array(i); h,w=a.shape[:2]; y,x=np.mgrid[0:h,0:w]; L=a[...,:3]@np.array([.3,.59,.11]); op=a[...,3]>0
    warm=op&(a[...,1].astype(int)-a[...,2]<34)&(L>78)
    n=nz(x.astype(float),y.astype(float),3.4 if o=='a' else 8,seed); up=op&~np.roll(op,3 if o=='a' else 6,0)
    k=warm&((n>.66)if o=='a' else ((n>.62)|(up&(n>.34)))); sp=warm&~k&((x*7+y*5)%11==0)&(n>.4)      # crumbs around each patch
    t=np.digitize(L,[92,122]); R=np.array([hx('857040'),hx('a98f42'),hx('cdb257')])
    a[k]=np.concatenate([R[t[k]],np.full((k.sum(),1),255)],1).astype('uint8'); a[sp]=(*hx('857040').astype(int),255); return Image.fromarray(a)
def rock(k,x,y,r,d=7,f=False):
    i=rf(k)
    add(k,i,x,y,slot='lich',opt='n',solid=[x,y-2,r,d],flip=f)
    for o in 'ab': add(k+o,lichen(i,o,len(k)+ord(k[-1])%7),x,y,slot='lich',opt=o,solid=[x,y-2,r,d],flip=f)
def topof(x,y0,m):                  # first row below y0 where the mask begins
    c=np.nonzero(m[int(y0):,int(x)])[0]; return int(y0)+int(c[0]) if len(c) else None
# ---- few palms, all at the back, all leaning
for p in [(3,60,150),(5,118,132),(3,520,112,True),(7,730,128),(3,1010,128),(0,1120,150),(2,1160,132)]: palm(*p)
for _ in range(70):
    x,y=rnd.uniform(6,W-6),rnd.gauss(44,20)
    if 14<y<E(x)-4 and all(abs(x-q[1]-10)+abs(y-q[3])>13 for q in IT): k='tall_grass_%d'%rnd.randint(1,3); add(k,ga('plants/'+k),x,y)
for x in range(6,W,11):
    if rnd.random()<.6: k='grass_low_%d'%rnd.randint(1,4); add(k,ga('plants/'+k),x,E(x)+rnd.randint(-2,2))
# ---- the game's rocks standing on the shelves
for r in [('rock_group_1',66,400,19),('rock_group_2',250,560,18),('rock_group_1',500,362,19),('rock_pile',690,398,11),('rock_group_2',700,560,18),('rock_group_1',1066,320,19),('rock_group_2',890,322,18),('rock_group_1',1140,500,19),('rock_pile',960,470,11),('rock_group_2',30,246,18),('rock_pile',350,206,11),('rock_group_1',830,196,19),('rock_pile',116,548,11),('rock_group_1',560,560,19)]: rock(*r)
for x,y in[(300,300),(470,470),(860,440),(720,270)]: add('flat_rock',rf('flat_rock'),x,y,solid=[x,y-3,14,5])
for x,y in[(330,330),(250,300),(452,280),(870,470),(480,500),(760,330),(1120,220)]: add('pebbles',rf('pebbles'),x,y,mode='low')
# ---- buttonwoods: one per rock group
def bw(x,y,f=False,small=False):
    i=own('buttonwood_2' if small else 'buttonwood_a'); w=i.width; o=(-w/2+(12 if small else 19))*(-1 if f else 1)
    add('buttonwood_2' if small else 'buttonwood_a',i,x,y,slot='wood',opt='a',flip=f,solid=[x+o,y-2,10 if small else 15,4],tall=1)
    if small: return
    i=own('buttonwood_b'); add('buttonwood_b',i,x,y,slot='wood',opt='b',solid=[[x-i.width/2+8,y-2,7,4],[x-i.width/2+37,y-2,7,4]],tall=1)
    i=own('buttonwood_c'); add('buttonwood_c',i,x,y,slot='wood',opt='c',solid=[x,y-3,18,8],tall=1)
for q in[(120,372),(610,340,True),(1010,290),(420,192),(1010,500,True)]: bw(*q)
for q in[(800,222,True,True),(76,286,False,True),(660,452,False,True)]: bw(*q)
# ---- pool weed hangs from the far wall of the pools and from the shelf edges at the sea
spots=[]
for grp in POOL:
    for a_,b_,p,q in grp: spots+=[(a_-p*.45,b_-q-6,WET),(a_+p*.4,b_-q-6,WET)]
for x in(100,150,285,545,640,930,985,1090,1150): spots.append((x,0,None))
LS=[]
for n,(x,y0,m) in enumerate(spots):
    if m is None:
        c=np.nonzero(FACE[:Q-20,int(x)]&(Y[:Q-20,int(x)]>shore(x)-4))[0]; y=int(c[0]) if len(c) else None
    else: y=topof(x,max(0,y0),m)
    if y is None or any(abs(x-u)<17 and abs(y-v)<9 for u,v in LS) : continue
    if m is not None and abs(y-y0)>22: continue
    LS.append((x,y))
    for o in 'abc':
        k='pool_weed_'+(o if o!='a' or n%2==0 else '23'[n//2%2]); i=own(k); add(k,i,x,y,i.width/2,1,mode='low',slot='weed',opt=o)
# ---- glasswort stands in the damp sand and at the pool rims, in small troops
for x,y in[(300,430),(322,440),(290,446),(420,400),(440,412),(404,416),(760,430),(782,440),(748,446),(860,372),(838,382),(880,386),(470,236),(494,244),(456,250),(880,214),(904,222),(150,300),(172,310),(330,540),(352,532),(850,520),(872,514)]:
    j=len(IT)%3; n='a23'[j]; add('glasswort_'+n,own('glasswort_'+n),x,y,slot='glass',opt='a',flip=j==1)
    if j!=2: add('glasswort_b',own('glasswort_b'),x,y,slot='glass',opt='b')
for a_,b_,p,q in[g[0] for g in POOL]:
    c=np.nonzero(WET[:,int(a_)])[0]
    if len(c): add('glasswort_c',own('glasswort_c'),a_,int(c[c<b_+q+8].max())+9,slot='glass',opt='c')
for x,y in[(310,436),(424,408),(770,438),(860,380),(476,242),(892,218)]: add('glasswort_c',own('glasswort_c'),x,y,slot='glass',opt='c')
# ---- purslane: mats that start in a crack at the foot of a shelf and creep over the sand
P0=[(70,482),(226,478),(286,404),(484,424),(560,434),(700,430),(690,340),(872,352),(940,372),(1060,378),(930,440),(1160,410),(340,244),(420,240),(760,226),(56,284),(520,296),(1130,300)]
for n,(x,y) in enumerate(P0):
    c=np.nonzero(FACE[max(0,y-34):y+40,x])[0]; y=max(0,y-34)+int(c[-1]) if len(c) else y
    m='a2a3'[n%4]; i=own('sea_purslane_'+m); add('sea_purslane_'+m,i,x,y+4,mode='low',slot='purs',opt='a',flip=n%3==1)
    if n%4!=3:
        i=own('sea_purslane_b')
        if len(c): add('sea_purslane_b',i,x,y-15,i.width/2,0,mode='low',slot='purs',opt='b')
        i=own('sea_purslane_c'); add('sea_purslane_c',i,x,y-5,slot='purs',opt='c')
# ---- the two extras
for n,x,y in[('',650,300),('_2',622,306),('_2',676,310),('',200,250),('_2',228,256),('',1100,250),('_2',1072,256),('',420,330),('_2',446,336)]: add('sea_oxeye'+n,own('sea_oxeye'+n),x,y,slot='oxeye',opt='y')
for x,y in[(400,500),(360,380),(820,480),(790,300),(280,210),(940,196)]: add('crab_star',own('crab_star'),x,y,mode='low',slot='star',opt='y')
for k,x,d in[('shells',400,20),('shells',830,24),('shells',450,34),('seaweed_1',372,8),('seaweed_2',800,8),('seaweed_1',868,10),('seaweed_2',436,9)]: add(k,ga('shore/'+k),x,SHO(x)-d,mode='low')
add('driftwood_2',ga('wood/driftwood_2'),820,SHO(820)-44,solid=[820,SHO(820)-46,14,4])
CR=[(372,392),(412,512),(832,492),(800,312),(292,222),(952,208),(150,470),(560,410),(640,470),(1000,360),(1100,430),(330,470),(740,380),(480,320),(900,410),(1040,540),(180,350)]
nb=io.BytesIO(); Image.fromarray((NOGO*255).astype('uint8')).convert('1').save(nb,'PNG'); nogo='data:image/png;base64,'+base64.b64encode(nb.getvalue()).decode()
D=dict(W=W,H=Q,me=b64(person()),crab=b64(Image.open(REF+'crab.png').convert('RGBA')),crabs=CR,nogo=nogo,spr=S,items=IT,start=[404,452])
open(H+'/page/walk-data.js','w').write('const WALK='+json.dumps(D,separators=(',',':'))+';')
print(len(IT),'things',len(S),'sprites')
if __name__=='__main__':             # still pictures of the coast as it opens, in colour and in grey
    pk=dict(lich='a',wood='a',weed='a',glass='a',purs='a',oxeye='y',star='y'); im=lambda u:Image.open(io.BytesIO(base64.b64decode(u.split(',')[1]))).convert('RGBA')
    g=Image.open(H+'/page/ground_a.png').convert('RGBA'); live=[t for t in IT if not t[5] or pk[t[5]]==t[6]]; sh=Image.new('L',(W,Q),0)
    for t in live: q=S[t[0]]; m=im(q[1]).split()[3]; sh.paste(66,(t[1]+q[2],t[2]+q[3]),m)
    g=Image.composite(Image.new('RGBA',(W,Q),(0,0,0,255)),g,sh)
    for t in sorted(live,key=lambda t:(t[4]!=1,t[3])): j=im(S[t[0]][0]); g.paste(j,(t[1],t[2]),j)
    g=g.convert('RGB'); g.save(H+'/scene.png'); ImageOps.grayscale(g).save(H+'/scene_grey.png')
