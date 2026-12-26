# the walkable boulder field -> page/ground_a|b|c.png and page/walk-data.js. Shadows are made here, one for every standing or lying thing.
import sys,os,math,random,json,io,base64
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.path.insert(1,r'D:\Monkey Island\art-lab\forests\src'); sys.dont_write_bytecode=True
import numpy as np
from PIL import Image,ImageOps,ImageFilter
from sheet import A,H
from person import person
W,Q=1200,700; rnd=random.Random(12)
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])
Y,X=np.mgrid[0:Q,0:W].astype(float); BA=np.tile(B4,(Q//4+1,W//4+1))[:Q,:W]
dit=lambda v:v*16>BA+.5
def nz(x,y,s,k):
    r=lambda i,j:np.modf(np.abs(np.sin(i*127.1+j*311.7+k*74.7)*43758.5453))[0]
    x,y=x/s,y/s; i,j=np.floor(x),np.floor(y); f,g=x-i,y-j; f=f*f*(3-2*f); g=g*g*(3-2*g)
    return (r(i,j)*(1-f)+r(i+1,j)*f)*(1-g)+(r(i,j+1)*(1-f)+r(i+1,j+1)*f)*g
hx=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],float)
hs=lambda i,j,k:np.modf(np.abs(np.sin(i*91.7+j*47.3+k*13.9)*9631.7))[0]
# the dry stone river: a pale band of small stones that winds down through the meadow
mid=lambda x:392-.13*(x-600)+58*np.sin(x/165+.6)+16*np.sin(x/61)
wid=lambda x:40+15*np.sin(x/97+1)+8*np.sin(x/37)
SIDE=[(250,150,60,24),(900,170,74,26),(640,140,44,18),(1080,560,70,26),(150,610,60,22),(560,600,46,17)]
def river(x,y): return np.maximum(1-np.abs(y-mid(x))/wid(x),np.max([1-np.hypot((x-a)/p,(y-b)/q) for a,b,p,q in SIDE],axis=0)*.8)
grain=np.array(Image.open(A+'/grain.png').convert('RGB')).astype(float); grain=np.tile(grain,(Q//grain.shape[0]+1,W//grain.shape[1]+1,1))[:Q,:W]
CW,CH=5.6,3.9; gi,gj=np.floor(X/CW),np.floor(Y/CH); best=np.full((Q,W),1e9); second=best.copy(); SI_,SJ_=gi.copy(),gj.copy()
for di in(-1,0,1):
    for dj in(-1,0,1):
        i,j=gi+di,gj+dj; d=np.hypot((X-(i+.12+.76*hs(i,j,1))*CW)/1.35,Y-(j+.12+.76*hs(i,j,2))*CH); k=d<best
        second=np.where(k,best,np.minimum(second,d)); SI_[k]=i[k]; SJ_[k]=j[k]; best[k]=d[k]
px,py=(SI_+.5)*CW,(SJ_+.5)*CH
MIX={'a':('8f9c79','81906c','a0ab88',0),'b':('7f9b62','708d56','93ad72',-.06),'c':('a1a387','92967a','b1b297',.16)}
GR_=[hx(h) for h in('8a8d7f','a0a294','b2b3a4','c2c2b2','d0cfbf')]
def ground(m):
    a,b,l,more=MIX[m]; c=np.ones((Q,W,3))*hx(a); n=nz(X,Y,38,1)*.6+nz(X,Y,14,2)*.4
    c[dit((n-.56)*5)]=hx(b); c[dit((nz(X+Y*.5,Y*2,44,3)-.62)*5)]=hx(l); v=river(px,py)+(nz(px,py,26,7)-.5)*.75+(hs(SI_,SJ_,5)-.5)*.34+more
    gs=v>.02; bed=river(X,Y)+(nz(X,Y,26,7)-.5)*.75+more
    c[dit(bed*4.2+.5)&~gs]=hx('a3a68c'); inn=dit(bed*3.4)
    k=np.floor(1.2+hs(SI_,SJ_,8)*2.1+(nz(px,py,30,9)-.5)*1.6).clip(1,3).astype(int)
    gap=second-best<.55; k=np.where(gap,0,k); up=(np.roll(SI_*999+SJ_,1,0)!=SI_*999+SJ_); k=np.where(up&~gap,np.minimum(4,k+1),k)
    R=np.stack(GR_)[k]; soft=hx('a7a997'); R=np.where(gap[...,None]&inn[...,None],soft*.94,R)
    big=hs(SI_,SJ_,11)>.42                               # not every pebble is drawn: the rest is fine grit
    grit=np.where(dit(nz(X,Y,9,17)-.1)[...,None],hx('b0b1a1'),hx('a8aa98')); R=np.where(big[...,None],R,grit)
    return Image.fromarray(np.clip(np.where(gs[...,None],R,c)*grain/236,0,255).astype('uint8'))
for m in MIX: ground(m).quantize(255,dither=0).save(H+f'/page/ground_{m}.png',optimize=True)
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
NOSH=b64(Image.new('RGBA',(1,1)))
def over(k,i,x,y,s,slot,opt):       # painted or grown on a boulder: no shadow of its own, drawn right after its stone
    if k not in S: S[k]=[b64(i),NOSH,0,0]
    IT.append([k,round(x),round(y),s,0,slot,opt,0,0])

rf=ga
RS=Image.open(A+'/rocks_sheet.png').convert('RGBA'); RK={}
for r_,(y0,y1) in enumerate([(0,16),(24,51),(52,84),(83,98)]):
    for c_ in range(4):
        i=clean(RS.crop((c_*40,y0,c_*40+40,y1))); RK['SMLX'[r_]+str(c_+1)]=i.crop(i.getbbox())
for n in('rock_group_1','rock_group_2'):
    i=ga(n); RK['G'+n[-1]]=i.crop(i.getbbox())
def paint(i,o,seed):                # what grows on the stone: pale lichen (a rings, b splashes) and the red moss blanket (c)
    a=np.array(i); h,w=a.shape[:2]; y,x=np.mgrid[0:h,0:w].astype(float); op=a[...,3]>0; L=a[...,:3]@np.array([.3,.59,.11]); out=np.zeros_like(a); r=random.Random(seed)
    top=np.argmax(op,0); dep=y-top[None,:]; put=lambda m,c:out.__setitem__(m&op,(*hx(c).astype(int),255))
    if o=='a':
        for _ in range(3 if w<26 else 5):
            u,v,R=r.uniform(.12,.8)*w,r.uniform(.15,.75)*h,r.choice((1.6,2.2,3))
            d=np.hypot(x-u,(y-v)*1.15)+(nz(x,y,2,seed)-.5)*.9; put(d<R,'a9b19a'); put((d<R)&(x+y<u+v),'c3cab2'); put(d<R-1.4,'8d9580')
    if o=='b':
        n=nz(x,y,6,seed)*.7+nz(x,y,2.4,seed+1)*.3; k=(n>.57)&(dep>0)&(L>85); put(k,'9aa78c'); put(k&(n>.63),'b3bea2'); put(k&~np.roll(k,1,0),'c8d0b6')
    if o=='c':
        T=['47262b','693533','8b4a40','a76351','c08469']; lim=h*.26+(nz(x,y*.4,5,seed)-.35)*h*.46+(nz(x,y,2.2,seed+8)-.5)*5-np.abs(x-w*.45)/w*2; k=op&(dep<lim); n=nz(x,y*1.4,2.3,seed+2)
        for q in range(1,5): put(k&(np.clip(np.round(3.4-dep/h*5+(n-.5)*4.4-(x/w-.4)*1.4),1,4)==q),T[q])
        ed=k&~np.roll(k,-1,0); ed[-1]=False; put(ed,T[0]); g=k&(nz(x,y,5,seed+5)>.56); put(g,'558040'); put(g&(n>.5),'769f52'); put(g&ed,'28452c')
    return Image.fromarray(out)
STONES=[]
def stone(k,x,y):
    i=RK[k]; w,h=i.size; X0,Y0=round(x-w/2),round(y-h); d=max(3,h*.3)
    add('r'+k,i,x,y,solid=[X0+w/2,y-d*.8,w/2-1,d]); STONES.append((k,X0,Y0,w,h,round(y)))
    if w>14 and k[1]!='4':
        for o in'ab': over(f'li{o}{k}',paint(i,o,sum(map(ord,k))+3),X0,Y0,round(y)+.1,'lich',o)
NEST=[[('L3',22,-9),('G1',-6,0),('M1',34,4),('S2',-31,3),('X1',10,8)],[('L2',0,0),('M3',25,4),('S1',-23,2)],[('L1',-10,-6),('L3',14,4),('X3',-18,6),('S4',34,8)],[('G2',0,0),('M2',-26,-4),('S3',25,3)],[('M3',0,0),('S2',17,4)],[('L3',0,0),('X2',-20,4)]]
PLACE=[(70,96,0),(172,78,1),(262,112,3),(356,82,2),(456,118,0),(560,80,1),(652,100,3),(756,86,0),(862,120,2),(960,84,3),(1058,108,0),(1148,84,1),
 (118,180,5),(330,186,0),(420,206,4),(560,196,2),(742,186,1),(850,220,4),(1010,206,2),(250,170,2),(500,150,4),(700,150,1),(895,160,5),(1080,250,4),(130,132,4),(800,262,2),(1130,196,3),(60,268,3),(214,248,4),(650,262,5),(940,284,0),
 (96,430,1),(300,350,5),(500,330,3),(770,330,4),(1120,300,5),(230,520,0),(420,500,2),(660,520,0),(850,470,1),(980,430,4),(1120,450,3),(60,610,5),(330,630,4),(540,650,1),(760,640,5),(930,590,3),(1150,600,1)]
START=(600,420)
for x,y,n in PLACE:
    for k,dx,dy in NEST[n]: stone(k,x+dx,y+dy)
for _ in range(400):                # single stones lie about everywhere, more in the north
    x,y=rnd.uniform(14,W-14),rnd.uniform(40,Q-30)
    if len(STONES)>205: break
    if rnd.random()<y/Q*.75 or math.hypot(x-START[0],y-START[1])<40 or any(abs(x-a-w/2)<w/2+15 and abs(y-s)<17 for _,a,_,w,_,s in STONES): continue
    stone(rnd.choice(('S1','S2','S3','X1','X2','X3','X4','M4','S4')),x,y)
SOL=[t[7] for t in IT if t[7]]; USED=[]
def free(x,y,r=9,gap=0): return 14<x<W-14 and 30<y<Q-26 and all(((x-a)/(p+r))**2+((y-b)/(q+r*.6))**2>1 for a,b,p,q in SOL) and all(math.hypot(x-a,(y-b)*1.4)>r+q+gap for a,b,q in USED) and math.hypot(x-START[0],y-START[1])>26
rv=lambda x,y:float(river(np.float64(x),np.float64(y)))
def spots(n,r,ok,gap=0,tries=9000):
    o=[]
    for _ in range(tries):
        if len(o)==n: break
        x,y=round(rnd.uniform(16,W-16)),round(rnd.uniform(36,Q-28))
        if free(x,y,r,gap) and ok(x,y): USED.append((x,y,r)); o.append((x,y))
    return o
def by(x,y,lo=0,hi=20,right=None): # close to the foot of a bigger boulder
    return any(w>18 and lo<abs(x-a-w/2)-w/2+abs(y-s)*.6<hi and (right is None or (x>a+w/2)==right) for _,a,_,w,_,s in STONES)
# ---- game trees, few and apart
from core import TREES,regrass
def tree(n,x,y,l=0):
    t=TREES[n]; c=t['crowns'][l]; f=t['foot']; tr=regrass(t['trunk'],(139,152,118)); w,h=260,260; b=Image.new('RGBA',(w,h)); fx,fy=130,220
    b.alpha_composite(clean(tr),(fx-f[0],fy-f[1])); b.alpha_composite(clean(c),(fx-c.width//2,fy-t['up']-c.height//2)); bb=b.getbbox(); b=b.crop(bb)
    add('T'+n+str(l),b,x,y,fx-bb[0],fy-bb[1],'palm',solid=[x,y-2,t['half']+1,4],tall=1); SOL.append([x,y-2,t['half']+3,5]); USED.append((x,y,8))
for q in[('Sea almond',150,330),('Young round',36,360),('Twin stem',385,425),('Young round',888,372,1),('Sea almond',1040,360,1),('Twin stem',705,226),('Young round',505,560),('Twin stem',1060,640),('Young round',255,215,1)]: tree(*q)
def pick(n,L): return L[n%len(L)]
def put(slot,opt,n,names,x,y,low=False,flip=None):
    k=pick(n//3,names); add(k,own(k),x,y,mode='low' if low else 'cast',slot=slot,opt=opt+('m' if 'abc'[n%3]==opt else ''),flip=(n%4==1) if flip is None else flip)
BIG=[t for t in STONES if t[3]>=22 and 60<t[1]+t[3]/2<W-30 and t[5]>70]
# ---- red moss: mats in the gravel and the short grass, rings, or a blanket on the boulders
for n,(x,y) in enumerate(spots(24,20,lambda x,y:-.75<rv(x,y)<.5)): 
    put('red','a',n,['red_moss_a','red_moss_a2','red_moss_a','red_moss_a3'],x,y,True); put('red','b',n,['red_moss_b','red_moss_b2'],x,y,True)
for n,t in enumerate(BIG[2::4]):
    k,a,b,w,h,s=t; over('rm'+k,paint(RK[k],'c',ord(k[0])+int(k[1])*7),a,b,s+.2,'red','cm' if n%2==0 else 'c')
# ---- cushion moss: in the shade at the feet of the boulders
for n,(x,y) in enumerate(spots(26,13,lambda x,y:by(x,y,1,20))):
    put('moss','a',n,['moss_a','moss_a2','moss_a3'],x,y); put('moss','b',n,['moss_b2','moss_b'],x,y); put('moss','c',n,['moss_c2','moss_c'],x,y,True)
# ---- prickly pear: sunny gravel
for n,(x,y) in enumerate(spots(18,14,lambda x,y:rv(x,y)>-.05 and y>150)):
    put('cact','a',n,['cactus_a','cactus_a2','cactus_a3'],x,y); put('cact','b',n,['cactus_b','cactus_b2'],x,y); put('cact','c',n,['cactus_c','cactus_c2'],x,y,True)
# ---- rock daisies: warm feet of stones and the gravel edge, or hanging out of the cracks
for n,(x,y) in enumerate(spots(40,8,lambda x,y:by(x,y,0,26) or -.3<rv(x,y)<.1)):
    put('dais','a',n,['daisy_a','daisy_a2'],x,y); put('dais','b',n,['daisy_b','daisy_b2','daisy_b'],x,y)
for n,t in enumerate(BIG[0::3]):
    k,a,b,w,h,s=t; q='daisy_c' if w>30 else 'daisy_c2'; i=own(q); over(q,i,a+w*.62-i.width/2,b+h*.22,s+.3,'dais','cm' if n%2==0 else 'c')
# ---- extras
jt=[t for t in BIG if t[0] in('G1','L3','L1')][1::4]
for k,a,b,w,h,s in jt: i=own('juniper_top'); over('juniper_top',i,a+w/2-i.width/2+1,b-3,s+.35,'juni','y')
for x,y in spots(8,15,lambda x,y:by(x,y,1,16)): add('juniper_gap',own('juniper_gap'),x,y,slot='juni',opt='y')
add('silver_sword',own('silver_sword'),672,372,slot='silv',opt='y',solid=[672,371,6,3]); USED.append((672,372,14))
for x,y in[(642,384),(700,362),(655,352)]+spots(5,11,lambda x,y:rv(x,y)>.1): add('silver_young',own('silver_young'),x,y,slot='silv',opt='y'); USED.append((x,y,9))
# ---- what the game already has: ferns in the shade, grass, pebbles, flint
for x,y in spots(20,8,lambda x,y:by(x,y,0,12) and rv(x,y)<-.2): k='fern_%d'%rnd.randint(1,2); add(k,ga(k),x,y)
for x,y in spots(26,7,lambda x,y:rv(x,y)<-.4,2): k='tall_grass_%d'%rnd.randint(1,3); add(k,ga(k),x,y)
for x,y in spots(230,4,lambda x,y:rv(x,y)<-.12): k='grass_low_%d'%rnd.randint(1,4); add(k,ga(k),x,y)
for x,y in spots(14,6,lambda x,y:rv(x,y)>-.1): add('pebbles',ga('pebbles'),x,y,mode='low')
for x,y in spots(16,6,lambda x,y:rv(x,y)>.05): add('flint',ga('flint'),x,y,mode='low')
NOGO=(Y>Q-22)
LZ=spots(13,7,lambda x,y:rv(x,y)>-.5)
nb=io.BytesIO(); Image.fromarray((NOGO*255).astype('uint8')).convert('1').save(nb,'PNG'); nogo='data:image/png;base64,'+base64.b64encode(nb.getvalue()).decode()
D=dict(W=W,H=Q,me=b64(person()),liz=b64(ga('lizard_grey') if 0 else Image.open(A+'/lizard_grey.png').convert('RGBA')),lizards=LZ,nogo=nogo,spr=S,items=IT,start=START)
open(H+'/page/walk-data.js','w').write('const WALK='+json.dumps(D,separators=(',',':'))+';')
print(len(IT),'things',len(S),'sprites',len(STONES),'stones',len(LZ),'lizards')
if __name__=='__main__':             # still picture as the page opens, in colour and in grey
    pk=dict(red='m',dais='m',moss='m',cact='m',lich='a',juni='y',silv='y'); im=lambda u:Image.open(io.BytesIO(base64.b64decode(u.split(',')[1]))).convert('RGBA')
    g=Image.open(H+'/page/ground_a.png').convert('RGBA'); live=[t for t in IT if not t[5] or pk[t[5]] in t[6]]; sh=Image.new('L',(W,Q),0)
    for t in live: q=S[t[0]]; m=im(q[1]).split()[3]; sh.paste(66,(t[1]+q[2],t[2]+q[3]),m)
    g=Image.composite(Image.new('RGBA',(W,Q),(0,0,0,255)),g,sh)
    for t in sorted(live,key=lambda t:(t[4]!=1,t[3])): j=im(S[t[0]][0]); g.paste(j,(t[1],t[2]),j)
    p=person().crop((0,0,12,18)); g.paste(p,(START[0]-6,START[1]-18),p)
    g=g.convert('RGB'); g.save(H+'/scene.png'); ImageOps.grayscale(g).save(H+'/scene_grey.png')
