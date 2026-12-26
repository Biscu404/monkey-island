import re,io,base64,math,random
import numpy as np
from PIL import Image
G="D:/Monkey Island/.claude/worktrees/tree-families/"   # read only
LAB="D:/Monkey Island/art-lab/"
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])
def im(p): return Image.open(p).convert('RGBA')
ATL=im(G+"art/trees/trees.png"); SRC=open(G+"scripts/tree_art.gd",encoding='utf8').read()
RECT=r'Rect2\((\d+), (\d+), (\d+), (\d+)\)'
def V(s,k): return tuple(int(float(v)) for v in re.search(r'"%s": Vector2\(([-\d.]+), ([-\d.]+)\)'%k,s).groups())
def rc(m): x,y,w,h=map(int,m); return ATL.crop((x,y,x+w,y+h))
TREES={}
for part in SRC.split('{"name": "')[1:]:
    n=part[:part.index('"')]; t={}
    t['half']=int(re.search(r'"half": (\d+)',part)[1]); t['up']=int(re.search(r'"up": (\d+)',part)[1]); t['foot']=V(part,'foot')
    cl=re.search(r'"crowns": (.*)',part)[1]; r=re.findall(RECT,cl); t['crowns']=[rc(r[i]) for i in (0,3,6)]
    t['trunk']=rc(re.search(r'"trunk": '+RECT,part).groups()); t['stump']=rc(re.search(r'"stump": '+RECT,part).groups())
    TREES[n]=t
def brown(i):       # leaves killed by the heat: same crown, dead-leaf colours
    a=np.array(i); m=a[...,3]>0; l=a[...,:3]@np.array([.3,.59,.11]); q=np.quantile(l[m],[.12,.34,.62,.88])
    a[m,:3]=np.array([(0x42,0x30,0x26),(0x5a,0x40,0x2a),(0x75,0x54,0x33),(0x8e,0x69,0x3e),(0xa6,0x80,0x4c)])[np.digitize(l[m],q)]
    return Image.fromarray(a)
for n in list(TREES): TREES['Scorched '+n]=dict(TREES[n],crowns=[brown(c) for c in TREES[n]['crowns']])
FALLEN=[]
for part in SRC[SRC.index('const FALLEN'):].split('{"thick"')[1:]:
    FALLEN.append({'foot':V(part,'foot'),'dry':rc(re.findall(RECT,part)[0]),'moss':rc(re.findall(RECT,part)[4]),
      'a':tuple(float(v) for v in re.search(r'"a": Vector2\(([-\d.]+), ([-\d.]+)\)',part).groups()),'b':tuple(float(v) for v in re.search(r'"b": Vector2\(([-\d.]+), ([-\d.]+)\)',part).groups()),'thick':int(re.match(r': (\d+)',part)[1])})
SUN=rc(re.search(r'SUN := '+RECT,SRC).groups())
BL={(0x35,0x53,0x2f):.9,(0x56,0x80,0x3a):.97,(0x6c,0x8c,0x3a):1.03,(0x82,0xa5,0x4a):1.09}
def regrass(i,col):          # tree_grass.gd: the blades at the foot take the ground's colour
    a=np.array(i)
    for k,v in BL.items():
        m=(a[...,:3]==k).all(-1)&(a[...,3]>0); a[m,:3]=np.clip(np.array(col)*v,0,255)
    return Image.fromarray(a)
def art(name):
    for d in ('plants','wood','rocks','ground','movers'):
        try: return im(G+f"art/{d}/{name}.png")
        except FileNotFoundError: pass
    raise SystemExit('no '+name)
def b64(i,quant=False):
    b=io.BytesIO()
    if quant: i=i.convert('RGB').quantize(255,dither=0)
    i.save(b,'PNG',compress_level=9); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
def noise(W,H,cell,seed):
    r=np.random.default_rng(seed).random((H//cell+3,W//cell+3))
    y,x=np.mgrid[0:H,0:W]/cell; yi,xi=y.astype(int),x.astype(int); fy,fx=y-yi,x-xi
    fy=fy*fy*(3-2*fy); fx=fx*fx*(3-2*fx)
    return (r[yi,xi]*(1-fx)+r[yi,xi+1]*fx)*(1-fy)+(r[yi+1,xi]*(1-fx)+r[yi+1,xi+1]*fx)*fy
def comp(base,i,x,y):      # paste only where the picture is
    x,y=round(x),round(y); a,b=max(0,-x),max(0,-y); c,d=min(i.width,base.width-x),min(i.height,base.height-y)
    if c>a and d>b: base.alpha_composite(i,(x+a,y+b),(a,b,c,d))
class Scene:
    def __init__(s,W,H,ground,seed=1):
        s.W,s.H=W,H; s.rnd=random.Random(seed); s.ground=np.array(ground,float)
        a=np.ones((H,W,3))*s.ground
        g=np.array(Image.open(G+"art/grain.png").convert('L')).astype(float)
        g=np.tile(g,(H//g.shape[0]+1,W//g.shape[1]+1))[:H,:W]/255/.924
        s.base=a; s.grain=(1+(g-1)*.8)[...,None]
        s.flats=[]; s.trees=[]; s.plants=[]; s.canopy=[]; s.sun=[]; s.solid=[]; s.old=[]; s.sprites={}; s.birds=[]
    def patches(s,n,mul,area=lambda x,y:True):      # the game's soft grass patches, in this area's own ground colour
        for j in range(n):
            x,y=s.rnd.randint(0,s.W),s.rnd.randint(0,s.H)
            if not area(x,y): continue
            k='dark_grass_%d'%(1+j%2); q='gp%d%s'%(1+j%2,mul)
            if q not in s.sprites:
                a=np.array(art(k)); m=a[...,3]>0; l=a[...,:3].mean(-1); l=l/l[m].mean(); a[...,:3]=np.clip(s.ground*np.array(mul)*l[...,None],0,255); s.sprites[q]=Image.fromarray(a)
            s.flat(q,x,y)
    def spr(s,k,i=None):
        if k not in s.sprites: s.sprites[k]=i or art(k)
        return s.sprites[k]
    def flat(s,k,x,y,i=None): s.spr(k,i); s.flats.append((k,x,y))
    def plant(s,k,x,y,i=None,new=True,solid=0): 
        s.spr(k,i); 
        soft=re.match(r'(fern|bush|big_leaf|ground_leaf|grass|leaf_litter|bracken|fan_|palm_tall|ivy_\d|seedling|pinepink|pine_cones|tall_grass|burnt_grass|burnt_bush)',k)   # only soft plants may be mirrored: the light stays upper left
        s.plants.append([k,round(x),round(y),int(bool(soft) and s.rnd.random()<.5),int(new)])
        if solid: s.solid.append((round(x),round(y),solid,round(solid*.6)))
    def tree(s,n,x,y,look=None):
        look=s.rnd.randrange(3) if look is None else look
        s.trees.append((n,round(x),round(y),look)); s.solid.append((round(x),round(y),TREES[n]['half'],round(TREES[n]['half']*.6)))
    def near(s,x,y,lst): return min([math.hypot(x-a[0],(y-a[1])*1.0) for a in lst] or [1e9])
    def anchor(s,big):
        """Drop every loose roof crown whose lower edge can be seen: it would hang there without a trunk."""
        m={}
        def mask(n,l):
            if (n,l) not in m: m[n,l]=np.array(TREES[n]['crowns'][l])[...,3]>127
            return m[n,l]
        def box(q): k=mask(q[0],q[3]); return round(q[1]-k.shape[1]/2),round(q[4]-k.shape[0]/2)
        P=160; fix=[(n,x,y,l,y-TREES[n]['up']) for n,x,y,l in big]; loose=[(n,x,y,l,y-59) for n,x,y,l in s.canopy]
        while True:
            n=np.zeros((s.H+2*P,s.W+2*P),'int16')
            for q in fix+loose:
                k=mask(q[0],q[3]); X,Y=box(q); X+=P; Y+=P
                if X<0 or Y<0 or X+k.shape[1]>n.shape[1] or Y+k.shape[0]>n.shape[0]: continue
                n[Y:Y+k.shape[0],X:X+k.shape[1]]+=k
            n[P+s.H:]+=2; bad=[]
            for q in loose:
                k=mask(q[0],q[3]); X,Y=box(q); h,w=k.shape; low=[]
                for i in range(w//4,w*3//4,3):
                    yy=Y+int(np.nonzero(k[:,i])[0].max())+4 if k[:,i].any() else 0; xx=X+i
                    if 0<=xx<s.W: low.append(n[min(n.shape[0]-1,max(0,yy+P)),xx+P]>0)
                if low and sum(low)<.8*len(low): bad.append((1-sum(low)/len(low),q))
            if not bad: break
            bad.sort(key=lambda b:-b[0]); drop=[b[1] for b in bad[:max(1,len(bad)//4)]]; loose=[q for q in loose if q not in drop]
        print('  roof crowns kept',len(loose),'of',len(s.canopy)); s.canopy=[q[:4] for q in loose]
    def casts(s):
        """Ground shadows of things without a crown: lying trunks and wreck pieces, bare trees, tiny trees."""
        d=np.zeros((s.H,s.W),bool)
        def lay(m,x,y):
            h,w=m.shape; x,y=round(x),round(y); x0,y0,x1,y1=max(0,x),max(0,y),min(s.W,x+w),min(s.H,y+h)
            if x1>x0 and y1>y0: d[y0:y1,x0:x1]|=m[y0-y:y1-y,x0-x:x1-x]
        for p in s.plants:
            k,x,y=p[:3]; i=s.sprites[k]; m=np.array(i)[...,3]>127; h,w=m.shape; fx,fy=(p[5],p[6]) if len(p)>5 else (w//2,h)
            if k.startswith('wreck'):
                if k in('wreck_scraps','wreck_cables_1','wreck_cables_2'): continue
                m=np.array(i.resize((max(1,w*2//3),max(1,h*2//3)),0))[...,3]>127; lay(m,x-m.shape[1]/2+4,y-m.shape[0]+4)
            elif re.match(r'torn_pine|log\d|snapped_trunk|burnt_log|fallen',k):
                for j in range(1,11 if k[0] in 'ts' else 7): lay(m,x-fx+j,y-fy+j)
            elif re.match(r'charred_tree|snag|burnt_stump',k):
                yy,xx=np.nonzero(m); up=h-1-yy; X=np.round(x-fx+xx+up*.42).astype(int); Y=np.round(y+up*.24-1).astype(int)
                for a,b in((0,0),(1,0)): q=(X+a>=0)&(X+a<s.W)&(Y+b>=0)&(Y+b<s.H); d[Y[q]+b,X[q]+a]=True
            elif re.match('seedling|palm_tall',k):
                e=np.hypot(*np.meshgrid(np.linspace(-1,1,max(5,int(w*.9))),np.linspace(-1,1,max(4,int(w*.45)))))<=1; lay(e,x-e.shape[1]/2+3,y-e.shape[0]/2)
        return np.where(d,.76,1)
    def build(s):
        W,H=s.W,s.H
        g=Image.fromarray(np.clip(s.base,0,255).astype('uint8')).convert('RGBA')
        for k,x,y in s.flats:
            i=s.sprites[k]; comp(g,i,x-i.width/2,y-i.height/2)
        a=np.array(g.convert('RGB')).astype(float)*s.grain
        big=[t for t in s.trees if TREES[t[0]]['up']>=110]
        s.anchor(big)
        cano=[(y,x,y-TREES[n]['up'],TREES[n]['crowns'][l]) for n,x,y,l in big]+[(y,x,y-59,TREES[n]['crowns'][l]) for n,x,y,l in s.canopy]
        shade=np.ones((H,W))
        for n,x,y,l in s.trees+s.canopy:      # every crown shades the ground, small trees too
            m=np.array(TREES[n]['crowns'][l])[...,3]>127; h,w=m.shape
            if TREES[n]['up']>=110: X,Y=round(x-w/2+7),round(y-h/2-11)      # giants: as the game lays it
            else:                 # smaller trees: the a flat leafy patch as wide as the crown
                hh=round(w*.56); h=hh; ys,xs=np.mgrid[0:h,0:w]; u,v=(xs-w/2)/(w*.5),(ys-h/2)/(h*.5); g=np.arctan2(v,u); m=np.hypot(u,v)<.88+.06*np.sin(5*g+x)+.05*np.sin(9*g+y); X,Y=round(x-w/2+w*.09),round(y-h/2)
            x0,y0,x1,y1=max(0,X),max(0,Y),min(W,X+w),min(H,Y+h)
            if x1>x0 and y1>y0: shade[y0:y1,x0:x1]*=np.where(m[y0-Y:y1-Y,x0-X:x1-X],.76,1)
        out=Image.fromarray(np.clip(a*shade[...,None],0,255).astype('uint8')).convert('RGBA')
        for x,y in s.sun:
            comp(out,SUN,x-70,y-61)
        q=np.array(out).astype(float); q[...,:3]*=s.casts()[...,None]; out=Image.fromarray(q.astype('uint8'))
        P=130; can=Image.new('RGBA',(W,H+P))
        for y,x,cy,c in sorted(cano,key=lambda q:q[0]):
            comp(can,c,x-c.width/2,round(cy-c.height/2)+P)
        sh=np.zeros((H,W,4),'uint8'); sh[...,3]=((1-shade)*255).astype('uint8')
        art_={k:b64(i) for k,i in s.sprites.items() if any(p[0]==k for p in s.plants+s.old)}
        T=[]; ground=np.array(out.convert('RGB'))
        for n,x,y,l in s.trees:
            t=TREES[n]; key='T'+n
            col=ground[min(H-1,max(0,y+2)),min(W-1,max(0,x-int(t['half'])-3))]
            q=tuple(int(v)//12*12 for v in col); kk=key+str(q); art_.setdefault(kk,b64(regrass(t['trunk'],q)))
            ck=''
            if t['up']<110: ck=key+'c'+str(l); art_.setdefault(ck,b64(t['crowns'][l]))
            T.append([kk,x,y,t['foot'][0],t['foot'][1],ck,t['up']])
        s.debug=(out,can)
        return dict(W=W,H=H,P=P,ground=b64(out,False),canopy=b64(can),shade=b64(Image.fromarray(sh)),art=art_,trees=T,plants=s.plants,old=s.old,solid=s.solid,birds=s.birds)
