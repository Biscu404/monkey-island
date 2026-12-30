"""Vines that grow ON the trunks: one overlay per tree, same frame as its trunk picture, plus the falling frames.
Run from the repo: python3 vines.py OUTDIR"""
import re, sys, math, random, json, os
from PIL import Image
SRC=open('scripts/tree_art.gd').read()
A=Image.open('art/trees/trees.png').convert('RGBA')
def rects(tag,one=True):
    return [[int(float(v)) for v in m.split(',')] for m in re.findall(r'"%s": \[*Rect2\(([^)]*)\)'%tag,SRC)]
heads=re.findall(r'"name": "([^"]+)", "half": (\d+), "up": (\d+), "crown": Vector2\((\d+), (\d+)\), "foot": Vector2\((\d+), (\d+)\)',SRC)
TR=rects('trunk'); CR=rects('crowns')
TREES={}
for h,t,c in zip(heads,TR,CR):
    TREES[h[0]]=dict(half=int(h[1]),up=int(h[2]),fx=int(h[5]),fy=int(h[6]),t=t,c=c,low=int(h[2])-c[3]//2+3)
def crop(r): return A.crop((r[0],r[1],r[0]+r[2],r[1]+r[3]))
hexc=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4))
LEAF=[hexc(x) for x in('1f3326','2f4a30','44683a','5f8646','83a555','a9bf6c')]
WOOD=[hexc(x) for x in('2b2a1c','454029','655c38','887b4c')]          # the woody liana
SOFT=[hexc(x) for x in('24361f','3a5230','55703c','74904c')]          # a green stem
BIG=[["..45.","3454.","24443",".3332","..21."],[".54..",".4543","34443","2333.",".12.."],["..5..",".454.","34443","23332","..1.."]]
MID=[["45.","443","232",".1."],[".54","344","232",".1."],["44..","3443",".221"],["..54","3443","122."]]
TINY=[["45","23"],["54","32"],["4.","33",".2"],[".4","33","2."]]
SH=(16,20,12,96)

class Rope:
    def __init__(s,pts,thick,pal,stage,order,rel,kick=0,depth=0):
        s.p=[list(q) for q in pts]; s.o=[list(q) for q in pts]; s.thick=thick; s.pal=pal; s.stage=stage
        n=len(pts); s.rest=[math.dist(pts[i],pts[i+1]) for i in range(n-1)]
        s.rel=[rel*(i/(n-1) if order=='first' else 1-i/(n-1)) for i in range(n)]
        s.free=[False]*n; s.leaves=[]; s.kick=kick; s.floor=None; s.depth=depth

class Vine:
    def __init__(s,name,style):
        s.T=TREES[name]; s.im=crop(s.T['t']); s.a=s.im.getchannel('A').load(); s.W,s.H=s.im.size
        s.R=random.Random(name+style+'7'); s.ropes=[]; s.fx,s.fy=s.T['fx'],s.T['fy']; s.big=s.T['half']>10
        s.edge=[]
        for y in range(s.H):
            uy=min(max(y,12),s.fy-3)
            xs=[x for x in range(s.W) if s.a[x,uy]>200]; s.edge.append((min(xs),max(xs)) if xs else (s.fx-1,s.fx+1))
        getattr(s,style)()
    def at(s,v,u):           # v -1..1 across the trunk, u up from the foot
        y=s.fy-u; l,r=s.edge[int(min(max(y,0),s.H-1))]; return [(l+r)/2+v*(r-l)/2,y]
    def path(s,v0,u0,u1,wander,slope=0):
        pts=[];v=v0;u=u0;d=0
        while u<u1:
            d=d*.8+s.R.uniform(-1,1)*wander; v=max(-.93,min(.93,v+d*.1+slope)); pts.append(s.at(v,u)); u+=2
        return pts
    def dress(s,r,gap,spread,kinds,lo=0,hi=1,thin=0):
        i=s.R.uniform(0,gap)/2; n=len(r.p); side=1
        while i<n:
            f=i/n
            if lo<=f<=hi and s.R.random()>thin*f:
                side=-side; k=s.R.choice(kinds); st=s.R.choice({'b':BIG,'m':MID,'t':TINY}[k])
                r.leaves.append((int(i),side*s.R.uniform(.4,1)*spread,s.R.uniform(-1.5,1.5),st,s.R.choice([0,0,0,-1,1])))
            i+=gap/2*s.R.uniform(.7,1.3)
    def clump(s,r,i,size,sx=0):
        """a tuft with its own light and shade: dark leaves under, bright ones up and to the left"""
        R=s.R; i=int(max(0,min(len(r.p)-1,i))); w=1.6*size
        K=[TINY,MID,MID,BIG] if size>1 else [TINY,MID]
        for n,d,ox,oy in((size+1,-1.5,.7,1.2),(size+1,-.2,0,0),(max(1,size-1),1.1,-.8,-1.2)):
            for _ in range(n): r.leaves.append((i,sx+ox*size*.6+R.uniform(-w,w),oy*size*.6+R.uniform(-w,w)*.8,R.choice(R.choice(K)),d))
    # --- A: ivy that climbs up the bark, thick at the foot, thinner higher up
    def ivy(s):
        low=s.T['low']; b=s.big; R=s.R
        plan=[(-.8,1.25,3,3),(-.42,.5,1,3),(.02,.32,2,2),(.3,1.7,3,2),(.86,.7,1,3)] if b else [(-.7,.5,2,2),(.35,1.45,3,2),(.8,.3,1,2)]
        for v,h,st,sz in plan:
            top=min(low*h*R.uniform(.9,1.1),s.T['up']-20)
            r=Rope(s.path(v,1,top,.6),1,SOFT,st,'last',.28,kick=(1 if v>0 else -1)*R.uniform(20,50))
            n=len(r.p); i=0
            while i<n:
                f=i*2/low; z=sz if f<.35 else sz-1 if f<.8 else 1
                if R.random()<(.95 if f<.4 else .7): s.clump(r,i,max(1,z),R.uniform(-1,1)*z*.7)
                i+=R.uniform(1.6,2.6)*(.7+max(1,z)*.45)*(1.0 if f<.4 else 1.5)
            s.ropes.append(r)
    # --- B: a woody liana that winds round the trunk, tufts of leaves here and there
    def liana(s):
        low=s.T['low']; b=s.big; R=s.R; dip=5 if b else 2.5
        for u0,rise,thick,gap in ([(1,33,4,58),(27,24,2,50)] if b else [(1,24,3,42),(20,15,1,40)]):
            u=u0;k=0
            while u<s.T['up']-24:
                pts=[];ph=R.uniform(0,6);wv=R.uniform(.8,1.8) if b else .6; e=s.edge[int(s.fy-u)]; n=int((e[1]-e[0]+rise)/2.2)
                for i in range(n+1):
                    a=-math.pi/2+math.pi*i/n; q=s.at(math.sin(a)*1.04,u+rise*i/n+wv*math.sin(i*.55+ph))
                    q[1]+=dip*math.cos(a)*.6; pts.append(q)
                f=u/low; st=(1 if thick>2 else 2) if f<.7 else 3
                r=Rope(pts,thick,WOOD if thick>1 else SOFT,st,R.choice(['first','last']),.22,kick=R.uniform(-45,45))
                spots=([.06,.5,.93] if k%2==0 else [.3,.97]) if b else ([.1,.8] if thick>2 else [.6])
                for c in spots: s.clump(r,(c+R.uniform(-.06,.06))*len(pts),R.choice([2,3]) if b else R.choice([1,2]),R.uniform(-1,1))
                for _ in range(3 if b else 1): r.leaves.append((R.randrange(len(pts)),R.uniform(-2,2),R.uniform(-3,-1),R.choice(TINY+MID),0))
                s.ropes.append(r)
                if b and thick>2 or (not b and k==0 and thick>2):    # a loose end that hangs from the turn
                    i=int(len(pts)*R.uniform(.55,.75)); x,y=pts[i]; ln=int(R.uniform(6,11) if b else 5); ph=R.uniform(0,6)
                    t=Rope([[x+1.6*math.sin(j*.5+ph)-1.6*math.sin(ph),y+2*j] for j in range(ln)],1,SOFT,st,'first',.1,kick=R.uniform(-40,40))
                    for j in range(2,ln,2): t.leaves.append((j,R.choice([-1.6,1.6]),0,R.choice(TINY),0))
                    s.clump(t,ln-1,1); s.ropes.append(t)
                u+=gap; k+=1
    # --- C: strands that hang down over the trunk from the crown, all different lengths
    def curtain(s):
        low=s.T['low']; b=s.big; R=s.R
        plan=[(-.95,.5,2),(-.62,1.02,1),(-.1,.36,3),(.22,.86,2),(.42,.5,3),(.98,.68,1)] if b else [(-.85,.9,1),(-.2,.45,3),(.7,.68,2)]
        for v,ln,st in plan:
            top=min(low+R.uniform(8,34),s.T['up']-12); end=max(2,low*(1-ln)+2)
            pts=[];u=top;ph=R.uniform(0,6);amp=R.uniform(.05,.1) if b else .12
            while u>end:
                pts.append(s.at(v+amp*math.sin(u*.13+ph),u)); u-=2
            r=Rope(pts,1,SOFT,st,'first',.1,kick=R.uniform(-45,45)); n=len(pts); i=2; side=1
            while i<n-2:
                side=-side; r.leaves.append((int(i),side*(2 if b else 1.5),0,R.choice(MID if b and R.random()<.6 else TINY),R.choice([0,0,-1,.6])))
                if b and R.random()<.15: s.clump(r,i,1)
                i+=R.uniform(1.3,2.6)
            s.clump(r,n-2,2 if b else 1); s.ropes.append(r)

    # ---- the fall: ropes let go, drop and lie on the ground at the foot
    def let_go(s,stage,frames=10,fps=12):
        R=s.R
        for r in s.ropes:
            if r.stage==stage and r.floor is None:
                r.hump=R.uniform(0,2.5)+(stage-1)*2.2; base=R.uniform(.5,5); ph=R.uniform(0,6); r.floor=[s.fy+base+2.4*math.sin(i*.42+ph)+R.uniform(-.5,.5) for i in range(len(r.p))]
                lim=s.fy+12-3; r.floor=[min(f,lim) for f in r.floor]
        out=[];sub=8;dt=1/fps/sub;t=0
        for f in range(frames):
            for _ in range(sub):
                t+=dt
                for r in s.ropes:
                    if r.floor is None: continue
                    n=len(r.p)
                    for i in range(n):
                        if not r.free[i]:
                            if r.stage==stage and t>=r.rel[i]+.02:
                                r.free[i]=True; j=r.kick*dt*(.4+.6*abs(i/n-.5)*2); r.o[i]=[r.p[i][0]-j,r.p[i][1]+R.uniform(0,20)*dt]
                            continue
                        x,y=r.p[i]; vx,vy=(x-r.o[i][0])*.995,(y-r.o[i][1])*.995; r.o[i]=[x,y]
                        r.p[i]=[x+vx,y+vy+520*dt*dt]
                    for _k in range(6):
                        for i in range(n-1):
                            a,b=r.p[i],r.p[i+1]; dx,dy=b[0]-a[0],b[1]-a[1]; L=math.hypot(dx,dy) or .01; e=(L-r.rest[i])/L
                            wa,wb=r.free[i],r.free[i+1]
                            if not(wa or wb): continue
                            q=.5 if wa and wb else 1
                            if wa: a[0]+=dx*e*q; a[1]+=dy*e*q
                            if wb: b[0]-=dx*e*q; b[1]-=dy*e*q
                    for i in range(n):
                        if r.free[i]:
                            fl=r.floor[i]-r.hump*math.exp(-((r.p[i][0]-s.fx)/(s.T['half']*.8+3))**2)
                            if r.p[i][1]>fl:
                                r.p[i][1]=fl; r.o[i]=[r.p[i][0]-(r.p[i][0]-r.o[i][0])*.55,r.p[i][1]]
                            m=4; r.p[i][0]=min(max(r.p[i][0],m),s.W-1-m)
            out.append(s.draw())
        return out
    def draw(s):
        im=Image.new('RGBA',(s.W,s.H)); px=im.load(); sh=set(); mid=s.fx; half=s.T['half']; low=s.T['low']
        def tone(x,y,loose):
            if loose and y>s.fy-4: return 0
            t=0; v=(x-mid)/half
            if v>.45: t-=1
            if v<-.35: t+=.4
            if s.fy-y>low-5: t-=1
            return t
        def put(x,y,c): 
            if 0<=x<s.W and 0<=y<s.H: px[x,y]=c+(255,)
        stems=[];lv=[]
        for r in sorted(s.ropes,key=lambda r:(r.floor is not None,r.floor[0] if r.floor else 0)):
            cells=[];seen=set()
            for i in range(len(r.p)-1):
                a,b=r.p[i],r.p[i+1]; n=max(1,int(max(abs(b[0]-a[0]),abs(b[1]-a[1]))*1.5))
                for k in range(n):
                    q=(round(a[0]+(b[0]-a[0])*k/n),round(a[1]+(b[1]-a[1])*k/n))
                    if q not in seen: seen.add(q); cells.append((q,r.free[i],b[0]-a[0],b[1]-a[1],i))
            for (x,y),fr,dx,dy,i in cells:
                steep=abs(dy)>abs(dx); t=int(math.floor(tone(x,y,fr)))
                for w in range(r.thick):
                    X,Y=(x+w,y) if steep else (x,y+w)
                    base=(3 if w==0 else 1 if w==r.thick-1 else 2) if r.thick>1 else 2
                    if r.thick==1 and i%5==0: base=1
                    if r.thick>1 and w==0 and i%6==0: base=2
                    stems.append((X,Y,r.pal[max(0,min(3,base+min(0,t)))]))
                    sh.add((X+1,Y+1,fr)); 
                    if r.thick>1 and w==r.thick-1: sh.add((X+1,Y+2,fr))
            for i,ox,oy,st,d in r.leaves:
                x,y=r.p[i]; fr=r.free[i]; w=len(st[0]);h=len(st); X0=round(x+ox-w/2);Y0=round(y+oy*(.5 if fr else 1)-h/2)
                t=tone(x+ox,y,fr)+d*.7; rim=2 if d>-1 else 1
                for j,row in enumerate(st):
                    for k,c in enumerate(row):
                        if c!='.':
                            lv.append((X0+k,Y0+j,LEAF[max(0,min(5,round(max(rim,int(c))+t)))])); sh.add((X0+k+1,Y0+j+1,fr)); 
                            if s.big: sh.add((X0+k+1,Y0+j+2,fr))
            for q in stems: put(*q)
            for q in lv: put(*q)
            stems=[];lv=[]
        for x,y,fr in sh:   # the shade it throws on the bark (and on the ground once it lies there)
            if 0<=x<s.W and 0<=y<s.H and px[x,y][3]==0 and (s.a[x,y]>200 or (fr and y>=s.fy-1)): px[x,y]=SH
        return im
STYLES=['ivy','liana','curtain']
USE=['Kapok','Strangler fig','Great pine','Great pale tree','Sea almond','Pale tree','Island pine']
def whole(name,ov,crown=True,s=1):
    T=TREES[name]; w=max(T['c'][2],T['t'][2])+4; H=T['up']+T['c'][3]//2+16
    L=Image.new('RGBA',(w,H)); fx,fy=w//2,H-14
    L.alpha_composite(crop(T['t']),(fx-T['fx'],fy-T['fy']))
    if ov: L.alpha_composite(ov,(fx-T['fx'],fy-T['fy']))
    if crown: L.alpha_composite(crop(T['c']),(fx-T['c'][2]//2,fy-T['up']-T['c'][3]//2))
    return L
if __name__=='__main__':
    out=sys.argv[1]; os.makedirs(out,exist_ok=True); BG=(88,112,70,255)
    for st in STYLES:
        sheet=Image.new('RGBA',(640,190),BG); fall=Image.new('RGBA',(1000,240),BG);x=0
        for n in USE:
            v=Vine(n,st); f0=v.draw(); fr=[f0]; w=whole(n,f0); W=100 if v.big else 60
            c=w.crop((w.size[0]//2-W//2,max(0,w.size[1]-90),w.size[0]//2+W//2,w.size[1])); sheet.alpha_composite(c,(x,0))
            t=v.im.copy(); t.alpha_composite(f0); sheet.alpha_composite(t.crop((0,max(0,v.H-98),v.W,v.H)),(x+(W-v.W)//2,92)); x+=W-8
            for g in(1,2,3): fr+=v.let_go(g)
            strip=Image.new('RGBA',(v.W*len(fr),v.H))
            for i,f in enumerate(fr): strip.paste(f,(i*v.W,0))
            strip.save(f'{out}/{st}_{n.lower().replace(" ","_")}.png')
            if n in('Kapok','Sea almond'):
                for i,k in enumerate([0,3,5,7,10,14,16,20,24,27,30]):
                    t=v.im.copy();t.alpha_composite(fr[k]); fall.alpha_composite(t.crop((0,20 if v.big else 0,v.W,v.H)),(i*90,0 if v.big else 118))
        sheet.resize((1920,570),0).save(f'{out}/_sheet_{st}.png'); fall.resize((2000,480),0).save(f'{out}/_fall_{st}.png')
