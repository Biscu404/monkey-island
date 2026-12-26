"""White Sands to walk in. python walk/make.py -> walk/index.html. Ideas from art-lab/forests (read only, nothing changed there)."""
import os,io,re,json,math,random,base64,sys
import numpy as np
from PIL import Image,ImageDraw,ImageOps
def edt(m,cap=110):          # distance to the nearest False, up to cap
    h,w=m.shape; ix=np.arange(w)[None]; l=np.maximum.accumulate(np.where(m,-9999,ix),1); q=np.minimum.accumulate(np.where(m,9999,ix)[:,::-1],1)[:,::-1]
    d=np.minimum(np.minimum(ix-l,q-ix),cap).astype('float32')**2; o=d.copy()
    for k in range(1,cap): o[k:]=np.minimum(o[k:],d[:-k]+k*k); o[:-k]=np.minimum(o[:-k],d[k:]+k*k)
    return np.sqrt(np.minimum(o,cap*cap))
sys.dont_write_bytecode=True
H0=os.path.dirname(os.path.abspath(__file__)); L=os.path.dirname(H0)
A='D:/Monkey Island/.claude/worktrees/tree-families/art/'          # the game's art, read only
W,H=1400,900; r=random.Random(12)
im=lambda p:Image.open(p).convert('RGBA'); ga=lambda k:im(A+k+'.png'); my=lambda k:im(f'{L}/{k}.png')
def b64(i,q=0):
    b=io.BytesIO(); (i.convert('RGB').quantize(255,dither=0) if q else i).save(b,'PNG',compress_level=9); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
BY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]); TH=(np.tile(BY,(H//4,W//4))+.5)/16
dit=lambda v:v>TH
Y,X=np.mgrid[0:H,0:W].astype(float)
def noise(cell,seed):
    g=np.random.default_rng(seed).random((H//cell+3,W//cell+3)); y,x=Y/cell,X/cell; yi,xi=y.astype(int),x.astype(int); fy,fx=y-yi,x-xi; fy=fy*fy*(3-2*fy); fx=fx*fx*(3-2*fx)
    return (g[yi,xi]*(1-fx)+g[yi,xi+1]*fx)*(1-fy)+(g[yi+1,xi]*(1-fx)+g[yi+1,xi+1]*fx)*fy
# ---- coast: a long bay, then the bare point where the sea comes round
def smooth(P,n=14):
    o=[]; P=[P[0]]+P+[P[-1]]
    for a,b,c,d in zip(P,P[1:],P[2:],P[3:]):
        for i in range(n):
            t=i/n; o.append(tuple(.5*((2*b[k])+(c[k]-a[k])*t+(2*a[k]-5*b[k]+4*c[k]-d[k])*t*t+(3*b[k]-a[k]-3*c[k]+d[k])*t**3) for k in(0,1)))
    return o+[P[-1]]
COAST=smooth([(-60,690),(90,700),(250,655),(430,622),(600,640),(760,690),(910,712),(1050,752),(1170,800),(1262,782),(1290,700),(1262,600),(1230,500),(1250,390),(1310,300),(1360,190),(1375,80),(1390,-60)])
m=Image.new('1',(W,H)); ImageDraw.Draw(m).polygon([(-60,-60)]+COAST+[(1390,-80)],fill=1); land=np.array(m)
sea=np.where(land,-edt(land)+.5,edt(~land)-.5)+(noise(17,3)-.5)*5+(noise(40,4)-.5)*8          # distance into the water, minus on sand
S=lambda x,y:sea[min(H-1,max(0,int(y))),min(W-1,max(0,int(x)))]
# ---- sand
a=np.ones((H,W,3))*np.array([0xea,0xdf,0xb4],float)
def mul(mask,k): a[mask]*=np.array(k)
big=noise(150,5)*.7+noise(60,6)*.3
mul(dit((big-.60)*5),(1.025,1.022,1.01)); mul(dit((.38-big)*5),(.965,.96,.955))
# dunes: crest line, bright windward side above it, soft shaded face below
DUNES=[(30,430,208,24,30),(300,800,150,22,28),(560,1010,262,20,24),(860,1190,170,18,20)]
def crest(d,x): x0,x1,y,am,_=d; t=(x-x0)/(x1-x0); return y-am*np.sin(np.pi*t)*1.25+6*np.sin(x/43+x0)+2.2*np.sin(x/17+x0)
def fade(d,x): x0,x1=d[:2]; return np.clip(np.minimum((x-x0)/80,(x1-x)/110),0,1)**.8
for d in DUNES:
    c=np.floor(crest(d,X)); f=fade(d,X); q=Y-c; h=d[4]*f; ok=f>.02
    mul(ok&(q<0)&(q>-34*f)&dit(.95*(1+q/(34*f+.01))),(1.045,1.04,1.02)); mul(ok&(q<0)&(q>=-3*f),(1.045,1.04,1.03))
    t=1-q/(h+.01); lo=ok&(q>=0)&(q<h); mul(lo&dit(t*1.5),(.865,.855,.865)); mul(lo&~dit(t*1.5)&dit(t*2.6),(.935,.93,.93)); mul(lo&(q<2)&(f>.3),(.95,.95,.95))
# grass comes in from the land side
gl=96+26*np.sin(X/140+1)+12*np.sin(X/47)+(noise(26,8)-.5)*34-np.clip((X-900)/500,0,1)*70
e=(gl-Y)/34; g1=dit(e+.55); g2=dit(e-.25); g3=dit(e-1.1)
for mk,c in((g1,(0xc9,0xbd,0x82)),(g2,(0xa4,0xa6,0x6c)),(g3,(0x7f,0x92,0x59))): a[mk&(sea<-70)]=c
# damp sand
w1=dit((sea+34)/16); w2=dit((sea+15)/11)
mul((sea<0)&w1,(.93,.91,.86)); mul((sea<0)&w2,(.91,.92,.92))
G=Image.fromarray(np.clip(a,0,255).astype('uint8')).convert('RGBA')
def comp(b,i,x,y):
    x,y=round(x),round(y); p,q=max(0,-x),max(0,-y); c,d=min(i.width,b.width-x),min(i.height,b.height-y)
    if c>p and d>q: b.alpha_composite(i,(x+p,y+q),(p,q,c,d))
R=ga('ground/sand_ripples')
for x,y in[(110,300),(486,236),(720,378),(330,486),(1050,330),(1082,570),(1010,696),(600,462)]: comp(G,R,x-36,y-20)
for x,y,k in[(210,62,1),(470,52,2),(740,58,1)]: comp(G,ga(f'ground/dry_grass_patch_{k}'),x-40,y-26)
grain=np.array(Image.open(A+'grain.png').convert('L')).astype(float); grain=np.tile(grain,(5,7))[:H,:W]/255
G=np.clip(np.array(G.convert('RGB')).astype(float)*(1+(grain[...,None]/.924-1)*.85)*.924,0,255)
# ---- things. a sprite loses its painted shadow: all shadows go into one mask, so none is missing and none is doubled
ART={}; items=[]; solid=[]; pal=[]; sha=[np.zeros((H,W),bool),np.zeros((H,W),bool)]; taken=[]
def dark(s,xs,ys): xs,ys=np.round(xs).astype(int),np.round(ys).astype(int); k=(xs>=0)&(xs<W)&(ys>=0)&(ys<H); sha[s][ys[k],xs[k]]=True
def split(k,i):
    n=np.array(i); v=n[...,3]; low=(v>0)&(v<200); b=n.copy(); b[low]=0
    if k not in ART: ART[k]=Image.fromarray(b)
    return v>=200,low
def cast(s,m,x,y,kind):
    yy,xx=np.nonzero(m)
    if not len(yy): return
    up=yy.max()-yy; X0=x+xx
    if kind=='tall':
        for o in(0,.5,1): dark(s,X0+up*.52+o,y+yy.max()+up*.20-1+o*.5)
    else:
        base=y+yy
        for j in range(1,kind+1): dark(s,X0+j,base+j*.5)
def put(k,i,x,foot,new=0,kind=2,sol=None,sway=0,low=0,painted=True):
    m,l=split(k,i); x0,y0=round(x-i.width/2),round(foot-i.height)
    if painted: yy,xx=np.nonzero(l); dark(new,xx+x0,yy+y0)
    cast(new,m,x0,y0,kind); b=np.nonzero(m)[0].max()+1
    items.append([k,x0,y0,round(y0+b),new,sway,low]); taken.append((x,foot))
    if sol: solid.append([round(x0+i.width/2+sol[2]) if len(sol)>2 else round(x),round(y0+b-sol[1]),sol[0],sol[1],new])
free=lambda x,y,g:all(math.hypot(x-p,(y-q)*1.4)>g for p,q in taken)
sheet=im(A+'palm_cut.png'); PALM={0:(0,9,58,49,27,44,5),2:(0,376,72,87,33,84,7),4:(0,1009,56,91,27,88,6),5:(0,1319,88,70,41,67,7)}
for n,(x,y,w,h,fx,fy,_) in PALM.items():
    st=Image.new('RGBA',(w*5,h))
    for j in range(5):
        f=np.array(sheet.crop((x+j*w,y,x+j*w+w,y+h))); f[f[...,3]<200]=0; st.paste(Image.fromarray(f),(j*w,0))
    ART[f'palm{n}']=st
def palm(n,x,y):
    _,_,w,h,fx,fy,rad=PALM[n]; m=np.array(ART[f'palm{n}'].crop((0,0,w,h)))[...,3]>0; yy,xx=np.nonzero(m); up=fy-yy
    for o in(0,.5,1): dark(0,x-fx+xx+up*.5+o,y+up*.33+o*.5)
    ex,ey=np.meshgrid(np.arange(-9,14),np.arange(-3,4)); k=((ex-2)/9)**2+(ey/2.6)**2<=1; dark(0,x+ex[k],y+ey[k])
    pal.append([f'palm{n}',x,y,fx,fy,w,h,round(r.random()*6,2)]); solid.append([x,y-1,rad,4,0]); taken.append((x,y))
for n,x,y in[(2,96,92),(4,136,118),(0,60,130),(5,300,86),(2,520,84),(0,560,102),(4,612,70),(5,800,74),(2,850,102),(4,1010,52),(0,1046,66),
             (4,196,392),(2,232,420),(0,170,424),(5,1080,404),(2,1126,434),(2,700,520)]: palm(n,x,y)
def rock(k,x,y): i=ga('rocks/'+k); put(k,i,x,y,0,6,(i.width*.46,7 if i.height>18 else 5))
rock('rock_group_1',52,604); rock('rock_group_2',92,622); rock('rock_pile',26,628); rock('rock_group_2',960,470); rock('rock_group_1',994,486); rock('flat_rock',930,488); rock('rock_group_1',1196,232); rock('rock_pile',640,196)
for x,y in[(118,628),(1020,494),(906,482),(1222,240),(664,204),(70,640)]: put('pebbles',ga('rocks/pebbles'),x,y,0,1,low=1)
for x,y in[(380,102),(404,110),(700,96),(940,86),(20,108),(240,108),(1120,84),(248,428),(1146,440)]: k=f'beach_shrub_{r.choice([1,2])}'; put(k,ga('plants/'+k),x,y,0,3,(8,4))
for _ in range(300):
    x,y=r.randint(8,W-150),r.randint(12,118)
    if S(x,y)<-90 and gl[y,x]>y+6 and free(x,y,17): k=r.choice(['tall_grass_1','tall_grass_2','grass_low_3','grass_low_4','grass_low_2','grass_low_1','grass_low_1']); put(k,ga('plants/'+k),x,y,0,2,sway=1 if k[0]=='t' else 0)
for x,y,k in[(640,532,1),(278,438,2),(1040,420,1)]: put(f'beach_vine_{k}',ga(f'plants/beach_vine_{k}'),x,y,0,1,low=1)
# oats: one loose row on each crest, in twos and threes with gaps
for d in DUNES:
    x=d[0]+44
    while x<d[1]-60:
        for _ in range(r.choice([1,2,2,3])):
            k=r.choice(['sea_oats_a','sea_oats_2','sea_oats_2','sea_oats_3']); i=my(k); y=float(crest(d,x))
            if x<d[1]-50 and free(x,y,13): put(k,i,x,y+2,1,'tall',sway=1)
            x+=r.randint(17,27)
        x+=r.randint(26,62)
# cushions in the lee, two or three together
for d,xs in zip(DUNES,[(170,330),(430,650),(700,880),(1010,)]):
    for x in xs:
        y=float(crest(d,x))+d[4]+14
        for k,dx,dy in[('salt_cushion_a',0,0),('salt_cushion_3',27,8),('salt_cushion_2',-31,7)][:r.choice([2,3])]:
            i=my(k); 
            if free(x+dx,y+dy,14): put(k,i,x+dx,y+dy,1,3,(max(4,i.width*.32),4,i.width*.09))
# white runners: long single lines over bare sand
for x,y,parts in[(236,566,'a2+5a-9'),(566,404,'a-4a+2_2+7a+3'),(884,592,'2+5a+4a-6_a-32'),(800,318,'a+42')]:
    for k,sg,n,gap in re.findall(r'([a2])(?:([+-])(\d))?(_?)',parts):
        k='white_glory_'+k; i=my(k); put(k,i,x+i.width/2,y+i.height,1,1,low=1); x+=i.width-3+(r.randint(13,20) if gap else 0); y+=int(sg+n) if n else 0
# high water mark: driftwood first, then the weed line around it
def mark_y(x,lev=-37):
    c=[y for y in range(H-1,300,-1) if sea[y,x]<lev]; return c[0] if c else None
wood=[(392,1),(470,2),(820,2),(1000,1),(152,2),(538,2)]
WF={}
for x,k in wood: WF[x]=mark_y(x)-r.randint(4,13); put(f'driftwood_{k}',ga(f'wood/driftwood_{k}'),x,WF[x],0,3,(12,3))
for x in(392,538,1000): put('wild_spider_lily',my('wild_spider_lily'),x+22,WF[x]+1,1,2,(9,4))
def weed(k,x,y): put(k,my(k),x,y+5,1,1,low=1)
x=6; run=3
while x<1225:
    y=mark_y(x+15); sl=(mark_y(min(1262,x+30)) or y)-mark_y(x); st=abs(sl)/30>.24
    k='wrack_line_3' if st else r.choice(['wrack_line_a','wrack_line_2','wrack_line_2','wrack_line_3']); w=my(k).width
    weed(k,x+w/2,mark_y(min(1240,x+w//2))+r.randint(-1,1)); run-=1; x+=w-(6 if st else 1)
    if run<=0: x+=r.randint(20,58); run=r.choice([2,3,4,5])
y=722; run=3
while y>150:       # east side of the point: small heaps, two to four close together
    xs=[x for x in range(W-1,900,-1) if sea[y,x]<-37][0]; weed('wrack_line_3',xs-6+r.randint(-3,3),y); run-=1; y-=r.randint(7,11)
    if run<=0: y-=r.randint(26,52); run=r.choice([1,2,3])
for _ in range(400):
    x,y=r.randint(10,W-20),r.randint(250,H-10); s=S(x,y)
    if -30<s<-9 and free(x,y,46): k=r.choice(['shells','shells','seaweed_1','seaweed_2']); put(k,ga('shore/'+k),x,y,0,1,low=1)
crabs=[]
for _ in range(900):
    x,y=r.randint(30,W-60),r.randint(300,H-20)
    if -30<S(x,y)<-12 and free(x,y,18) and all(math.hypot(x-c[0],y-c[1])>150 for c in crabs): crabs.append((x,y))
# ---- write
sha[1]&=~sha[0]
for q in(0,1): sha[q]&=sea<2
layer=np.zeros((H,W,4),'uint8'); layer[sha[1]]=(10,20,12,66)
g=np.random.default_rng(8); n1=noise(9,31); lv=-37+(noise(7,33)-.5)*4        # crumbs of weed and shell grit tie the heaps into one line
for wd,thr,c in((.75,.40,(0x5e,0x42,0x26,215)),(2.4,.86,(0x8a,0x62,0x34,200)),(3.6,.965,(0xf4,0xee,0xd8,235))): layer[(abs(sea-lv)<wd)&(n1*.5+g.random((H,W))*.5>thr*.9)&(Y>150)]=c
G=G*np.where(sha[0],1-66/255,1)[...,None]
gi=Image.fromarray(G.astype('uint8'))
dm=np.zeros((H,W,3),'uint8'); dm[...,0]=np.clip(sea+60,0,255); dm[...,1]=noise(34,21)*255; dm[...,2]=noise(11,22)*255
crab=ga('animals/crab'); crab=np.array(crab.crop((0,0,80,70))); crab[crab[...,3]<200]=0
src=open('D:/Monkey Island/art-lab/forests/src/build.py',encoding='utf8').read(); ns={'Image':Image}; exec(src[src.index('LEG='):src.index("D={'me'")],ns)
D=dict(W=W,H=H,ground=b64(gi,1),plantshade=b64(Image.fromarray(layer)),sea=b64(Image.fromarray(dm)),water=b64(im(A+'water.png')),me=b64(ns['person']()),crab=b64(Image.fromarray(crab)),
  art={k:b64(i) for k,i in ART.items()},items=items,palms=pal,solid=solid,crabs=crabs,start=[352,560])
open(H0+'/index.html','w',encoding='utf8').write(open(H0+'/page.html',encoding='utf8').read().replace('/*DATA*/null',json.dumps(D,separators=(',',':'),default=float)))
cov=np.zeros((H,W),bool)
for k,x,y,*_ in items:
    if True:
        n=np.array(ART[k])[...,3]>0; y0,x0=max(0,-y),max(0,-x); c=cov[max(0,y):y+n.shape[0],max(0,x):x+n.shape[1]]; c|=n[y0:y0+c.shape[0],x0:x0+c.shape[1]]
sd=(sea<0)&(Y>150); print(len(items),'things',len(pal),'palms',len(crabs),'crabs; bare sand %.1f%%'%(100-100*cov[sd].mean()))
