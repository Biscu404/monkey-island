# Old Forest: giants, a closed roof, and two holes where a giant fell. Everything bright grows in the holes.
from core import *
O=LAB+'forests/old/'; F=LAB+'flora/old_forest_pale_wood/'
W,H=1100,840
def make():
    s=Scene(W,H,(0x4c,0x66,0x40),21); r=s.rnd
    n=lambda k:im(O+k+'.png'); f=lambda k:im(F+k+'.png')
    PATH=[(560,839),(545,760),(450,690),(380,600),(420,500),(540,450),(660,420),(760,330),(740,220),(650,130),(640,0)]
    HOLES=[(590,395,120,56),(235,560,78,40)]        # big light gap, small light gap
    WIN=HOLES+[(800,600,58,34),(400,230,54,32),(900,210,50,30),(130,300,46,30),(560,760,60,36)]
    def dpath(x,y):
        b=1e9
        for (ax,ay),(bx,by) in zip(PATH,PATH[1:]):
            L=(bx-ax)**2+(by-ay)**2; t=max(0,min(1,((x-ax)*(bx-ax)+(y-ay)*(by-ay))/L)); b=min(b,math.hypot(x-ax-t*(bx-ax),y-ay-t*(by-ay)))
        return b
    def inhole(x,y,k=1): return any(((x-a)/(rx*k))**2+((y-b)/(ry*k))**2<1 for a,b,rx,ry in HOLES)
    def shut(x,y,name,win=WIN):
        t=TREES[name]; c=t['crowns'][0]; return any(((x-a)/(rx+c.width*.4))**2+((y-t['up']-b)/(ry+c.height*.4))**2<1 for a,b,rx,ry in win)
    s.patches(30,(.90,.93,.95)); s.patches(8,(1.12,1.10,1.0),lambda x,y:inhole(x,y,1.3))
    T=[]
    def put(kinds,tries,gap,rank,pad):
        for _ in range(tries):
            x,y=r.randint(6,W-6),r.randint(24,H-4); k=r.choice(kinds)
            if dpath(x,y)<TREES[k]['half']+pad or inhole(x,y,1.05) or shut(x,y,k): continue
            if any(math.hypot(x-t[1],y-t[2])<gap[t[3]] for t in T): continue
            T.append((k,x,y,rank))
    # giants of two kinds, then the ones still waiting for light, then saplings round the holes
    put(['Kapok','Strangler fig','Strangler fig'],3000,[112,0,0],0,16)
    put(['Sea almond'],500,[60,92,0],1,14)
    for _ in range(900):
        a=r.choice(WIN); q=r.uniform(1.05,1.75); g=r.random()*6.28; x,y=a[0]+a[2]*q*math.cos(g),a[1]+a[3]*q*math.sin(g)+20; k=r.choice(['Young round','Twin stem','Twin stem'])
        if 8<x<W-8 and 40<y<H-6 and dpath(x,y)>19 and not inhole(x,y,.95) and not shut(x,y,k,HOLES) and all(math.hypot(x-t[1],y-t[2])>(36,36,44)[t[3]] for t in T) and sum(t[3]==2 for t in T)<26: T.append((k,round(x),round(y),2))
    for k,x,y,_ in T: s.tree(k,x,y)
    big=[t for t in T if t[3]==0]
    for gy in range(11):
        for gx in range(15):
            x,y=gx*76+r.randint(0,50),gy*78+r.randint(30,80); k=r.choice(['Kapok','Strangler fig'])
            if r.random()<.42 and not any(((x-a)/(rx+72))**2+((y-59-b)/(ry+60))**2<1 for a,b,rx,ry in WIN): s.canopy.append((k,x,y,r.randrange(3)))
    # ---- leaf mould in one bed under the giants, bare light grass in the holes
    for i,(k,x,y,_) in enumerate(big):
        s.flat('mould_1',x+r.randint(-8,8),y+4,n('mould_1'))
        for _,a,b,_ in big[i+1:]:
            if math.hypot(x-a,y-b)<170 and not inhole((x+a)/2,(y+b)/2): q=r.choice(['mould_1','mould_2']); s.flat(q,(x+a)/2,(y+b)/2,n(q))
    for a,b,rx,ry in HOLES: s.sun.append((a+14,b-4)); s.sun.append((a-rx*.4,b+8))
    # ---- fallen giants are the reason for the holes
    logs=[]
    for i,kind,x,y in [(0,'moss',560,404),(2,'moss',228,566),(1,'moss',870,520),(3,'dry',330,300),(1,'dry',860,730)]:
        g=FALLEN[i]; k=f'log{i}{kind}'; s.spr(k,g[kind]); s.plants.append([k,x,y,0,0,g['foot'][0],g['foot'][1]]); logs.append((g,x,y))
        for t in range(8): s.solid.append((round(x+g['a'][0]+(g['b'][0]-g['a'][0])*t/7),round(y+g['a'][1]+(g['b'][1]-g['a'][1])*t/7),7,5))
    def up(k,img,x,y,lift): s.spr(k,img); s.plants.append([k,round(x),round(y),0,1,img.width//2,img.height+lift])
    # bromeliads sit on the wood: along the logs, and in twos and threes on a few trunks
    for g,x,y in logs[:3]:
        for j,t in enumerate((.28,.40,.72)):
            k=f'bromeliad_{(1,2,3)[j]}'; up(k,f(k),x+g['a'][0]+(g['b'][0]-g['a'][0])*t,y+2,round(-(g['a'][1]+(g['b'][1]-g['a'][1])*t))+round(g['thick']*.55)-4)
        k='glow_shroom_1'; s.plant(k,x+g['a'][0]+(g['b'][0]-g['a'][0])*.55,y+g['a'][1]+(g['b'][1]-g['a'][1])*.55+9,f(k))
    host=sorted(big,key=lambda t:min(math.hypot(t[1]-a,t[2]-b) for a,b,_,_ in WIN))[:9]
    for k,x,y,_ in host:
        for dx,l,q in [(-6,34,'bromeliad_top_1'),(5,48,'bromeliad_top_2')][:r.choice([1,2,2])]: up(q,f(q),x+dx,y+1,l)
    used=[]
    def ok(x,y,gap,path=14): return 6<x<W-6 and 14<y<H-3 and s.near(x,y,used)>gap and dpath(x,y)>path and all(((x-a)/(rx+8))**2+((y-b)/(ry+5))**2>1 for a,b,rx,ry in s.solid)
    def group(cx,cy,rx,ry,kinds,src=n):
        for k,c,gap in kinds:
            for _ in range(c):
                for _ in range(50):
                    a=r.random()*6.28;q=math.sqrt(r.random()); x,y=cx+rx*q*math.cos(a),cy+ry*q*math.sin(a)
                    if ok(x,y,gap): s.plant(k,x,y,src(k) if src else None,new=src is not None); used.append((x,y)); break
    # heliconia: thick stands on the bright side of each hole, big in the middle and small at the rim
    def helis(cx,cy,rx,ry,m=1):
        group(cx,cy,rx*.55,ry*.55,[('heliconia_big_1',2*m,24)]); group(cx,cy,rx*.85,ry*.9,[('heliconia_big_2',3*m,18)]); group(cx,cy,rx,ry,[('heliconia_big_3',4*m,13)])
    helis(668,372,44,22); helis(505,372,34,17); helis(196,540,32,14); helis(815,592,34,16); helis(405,226,28,13)
    # shade leaves: long connected carpets between the giants, ferns along their edge
    cs=[]
    for _ in range(900):
        t=r.choice(big); x,y=t[1]+r.randint(-60,60),t[2]+r.randint(-14,36)
        if s.near(x,y,cs)<88 or inhole(x,y,.9): continue
        cs.append((x,y)); group(x,y,40,17,[('shade_leaf_1',11,11),('shade_leaf_2',9,9)]); group(x,y,56,24,[('shade_leaf_3',9,9)])
        if r.random()<.6: group(x+r.choice([-1,1])*46,y+6,24,12,[('fern_1',2,15),('fern_2',3,13)],None)
    for a,b,rx,ry in HOLES: group(a,b+8,rx*.95,ry*.8,[('grass_low_1',7,14),('grass_low_2',7,13),('fern_1',5,15),('fern_2',4,13)],None)
    for a,b,rx,ry in WIN[2:]: group(a,b,rx,ry,[('fern_1',2,15),('grass_low_3',5,13),('big_leaf_1',1,18)],None)
    for k,x,y,_ in big[::3]: q=r.choice(['glow_shroom_1','glow_shroom_2']); s.plant(q,x+r.choice([-1,1])*r.randint(20,26),y+r.randint(2,8),f(q))
    old=['ground_leaf_1','ground_leaf_2','leaf_litter_1','leaf_litter_2','grass_low_3','fern_1','fern_2','big_leaf_1','big_leaf_2','bush_large_1','bush_large_2']; o=[]
    for _ in range(900):
        x,y=r.randint(8,W-8),r.randint(20,H-6)
        if s.near(x,y,o)<27 or any(((x-a)/(rx+10))**2+((y-b)/(ry+6))**2<1 for a,b,rx,ry in s.solid): continue
        k=r.choices(old,[5,5,4,4,5,3,3,1,1,.6,.6])[0]; s.spr(k); s.old.append([k,x,y,int(r.random()<.5),0]); o.append((x,y))
    s.start=(556,790)
    return s
