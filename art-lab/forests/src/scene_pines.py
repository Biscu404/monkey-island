from core import *
P="D:/Monkey Island/art-lab/forests/pines/"
def dist_line(x,y,pts):
    b=1e9
    for (ax,ay),(bx,by) in zip(pts,pts[1:]):
        L=(bx-ax)**2+(by-ay)**2; t=max(0,min(1,((x-ax)*(bx-ax)+(y-ay)*(by-ay))/L)); b=min(b,math.hypot(x-ax-t*(bx-ax),y-ay-t*(by-ay)))
    return b
def make():
    s=Scene(1000,740,(0x5d,0x75,0x56),5); r=s.rnd
    n=lambda k:im(P+k+'.png')
    edge=lambda x:585+24*math.sin(x/95+.6)+12*math.sin(x/37)
    PATH=[(430,739),(440,640),(385,540),(330,455),(400,380),(500,345),(590,352),(700,395),(790,340),(830,230),(900,130),(905,0)]
    GL=(610,262); inglade=lambda x,y,k=1:((x-GL[0])/(125*k))**2+((y-GL[1])/(66*k))**2<1
    ROCK=(190,330)
    # open windows: no crown may hang over these spots, so the floor is seen (x, y, half width, half height)
    WIN=[(608,262,112,50),(205,335,70,34),(395,425,46,26),(800,385,48,28),(425,150,44,28),(880,170,36,28)]
    def shut(x,y,up,cw,ch): return any(((x-a)/(rx+cw*.42))**2+((y-up-b)/(ry+ch*.42))**2<1 for a,b,rx,ry in WIN)
    s.patches(26,(.92,.94,.95)); s.patches(12,(1.06,1.05,1.0),lambda x,y:y>edge(x)-20)
    # ---- giants: a few set by hand, the rest by the game's own gap rule
    big=[(735,270),(482,262),(120,345),(300,330)]
    for _ in range(4000):
        x,y=r.randint(10,990),r.randint(20,520)
        if edge(x)-y<62 or s.near(x,y,big)<106 or shut(x,y,118,88,160) or dist_line(x,y,PATH)<34 or inglade(x,y,1.12) or math.hypot(x-ROCK[0],(y-ROCK[1])*1.4)<62: continue
        big.append((x,y))
    med=[]
    for _ in range(4000):
        x,y=r.randint(8,992),r.randint(30,600); d=edge(x)-y
        if d<4 or s.near(x,y,big)<46 or s.near(x,y,med)<60 or shut(x,y,76,48,108) or dist_line(x,y,PATH)<24 or inglade(x,y,1.05) or math.hypot(x-ROCK[0],y-ROCK[1])<48: continue
        if r.random()<(.5 if d<75 else .12): med.append((x,y))
    small=[(505,232),(690,222),(725,262),(498,300)]
    for _ in range(3000):
        x,y=r.randint(8,992),r.randint(60,650); d=edge(x)-y
        if d<-34 or d>90 or s.near(x,y,big+med)<34 or s.near(x,y,small)<30 or shut(x,y,37,26,48) or dist_line(x,y,PATH)<20: continue
        if r.random()<.10: small.append((x,y))
    for b in big: s.tree('Great pine',*b)
    for m in med: s.tree('Island pine',*m)
    for m in small: s.tree('Young pine',*m)
    s.trees=[q for q in s.trees if q[1:3]!=(498,300)]; s.solid=[q for q in s.solid if q[:2]!=(498,300)]   # the poison ivy's dead ground
    # ---- closed roof only in the heart
    for gy in range(0,8):
        for gx in range(0,14):
            x,y=gx*75+r.randint(0,60),gy*75+r.randint(0,60)
            if edge(x)-y<150 or inglade(x,y,1.5) or dist_line(x,y+59,PATH)<30 or shut(x,y,59,88,160) or r.random()<.5: continue
            s.canopy.append(('Great pine',x,y,r.randrange(3)))
    # ---- floor: needles under every pine and along the way
    beds=['needle_bed_1','needle_bed_2','needle_bed_3','needle_bed_4']
    for b in big: k=r.choice([0,3,0,1]); s.flat(beds[k],b[0]+r.randint(-8,8),b[1]+r.randint(0,8),n(beds[k]))
    for i,(ax,ay) in enumerate(big):       # neighbours' needles run together
        for bx,by in big[i+1:]:
            if math.hypot(ax-bx,ay-by)<150: k=r.choice([0,1,3]); s.flat(beds[k],(ax+bx)/2+r.randint(-9,9),(ay+by)/2+r.randint(-5,9),n(beds[k]))
    for m in med:
        if edge(m[0])-m[1]<45 and r.random()<.6: continue
        k=r.choice([1,2]); s.flat(beds[k],m[0],m[1]+3,n(beds[k]))
    for a,b in zip(PATH[2:],PATH[3:]):
        L=int(math.hypot(b[0]-a[0],b[1]-a[1])//26)
        for i in range(L): k=r.choice([1,2,1]); t=i/L; s.flat(beds[k],a[0]+(b[0]-a[0])*t+r.randint(-4,4),a[1]+(b[1]-a[1])*t+r.randint(-3,3),n(beds[k]))
    s.flat('bare_earth_1',540,262,art('bare_earth_1'))
    s.sun.append((625,262)); s.sun.append((668,240))
    # ---- helpers for groups
    used=[]
    def ok(x,y,gap,path=15): return s.near(x,y,used)>gap and all(((x-a)/(rx+8))**2+((y-b)/(ry+5))**2>1 for a,b,rx,ry in s.solid) and dist_line(x,y,PATH)>path and 6<x<994 and 14<y<738
    def group(cx,cy,rx,ry,kinds,gap=11,ang=0,tries=400):
        for k,count in kinds:
            c=0
            for _ in range(tries):
                if c>=count: break
                a=r.random()*6.28; q=math.sqrt(r.random())*(.65 if k.endswith('_1') else 1)
                dx,dy=math.cos(a)*rx*q,math.sin(a)*ry*q; x=cx+dx*math.cos(ang)-dy*math.sin(ang); y=cy+dx*math.sin(ang)+dy*math.cos(ang)
                g=gap*(1.5 if k.endswith('_1') else 1)
                if ok(x,y,g): s.plant(k,x,y,n(k)); used.append((x,y)); c+=1
    # the torn pine in its light: the reason for everything in the clearing
    s.plant('torn_pine',600,283,n('torn_pine')); s.plants[-1][3]=0
    for t in range(9): s.solid.append((556+t*12,278-round(t*1.6),9,5))
    s.solid.append((548,276,13,9))
    for x in range(535,665,14): used.append((x,278))
    # poison ivy on one old pine beside the way: nothing else grows on the withered ground round it
    ix,iy=482,262
    s.flat('withered_1',ix-9,iy+21,n('withered_1'))
    s.plant('ivy_trunk',ix,iy+2,n('ivy_trunk')); s.plants[-1][3]=0
    for k,x,y in [('ivy_1',ix+12,iy+27),('ivy_2',ix-22,iy+19),('ivy_3',ix-5,iy+33),('ivy_2',ix-44,iy+34),('ivy_3',ix-42,iy+15),('ivy_3',ix+30,iy+36)]: s.plant(k,x,y,n(k))
    for dx in range(-72,52,8):
        for dy in range(-6,50,8): used.append((ix+dx,iy+dy))
    group(692,284,36,22,[('bracken_1',3),('bracken_4',2),('bracken_2',4),('bracken_3',4)],10)
    group(545,306,34,14,[('bracken_1',2),('bracken_4',2),('bracken_2',3),('bracken_3',3)],10)
    group(640,230,30,14,[('pinepink_1',4),('pinepink_2',5),('pinepink_3',3)],7) if 0 else None
    for k in ('pinepink_1','pinepink_2','pinepink_3'):
        for _ in range({'pinepink_1':5,'pinepink_2':5,'pinepink_3':4}[k]):
            for _ in range(60):
                a=r.random()*6.28;q=math.sqrt(r.random()); x,y=655+34*q*math.cos(a),236+13*q*math.sin(a)
                if ok(x,y,8): s.plant(k,x,y,im(LAB+'flora/pines/'+k+'.png')); used.append((x,y)); break
    for x,y,k in [(528,222,1),(546,234,2),(575,216,1),(560,225,2),(596,228,2),(705,238,1),(690,250,2),(518,250,2)]: s.plant(f'seedling_{k}',x,y,n(f'seedling_{k}')); used.append((x,y))
    s.plant('snag_1',772,268,n('snag_1'),solid=6); s.plant('snag_2',88,552,n('snag_2'),solid=4)
    # thickets of tall dwarf palms between the trunks: you walk round them, only the small fans at their feet are soft
    for c in [(420,428,42,20,.1),(790,372,46,22,0),(405,145,40,20,0),(505,232,30,14,0),(880,160,34,20,.2),(600,470,46,18,.1),(95,200,40,20,0),(250,480,40,16,0)]:
        for k,count,sx in [('palm_tall_1',2,17),('palm_tall_2',2,14),('palm_tall_3',2,10)]:
            got=0
            for _ in range(300):
                if got>=count: break
                a=r.random()*6.28; q=math.sqrt(r.random())*(.7 if k!='palm_tall_3' else 1.1); x,y=c[0]+c[2]*q*math.cos(a),c[1]+c[3]*q*math.sin(a)
                if s.near(x,y,used)>17 and s.near(x,y,med+big)>24 and dist_line(x,y,PATH)>sx+14 and 22<x<978 and 40<y<730:
                    s.plant(k,x,y,n(k),solid=sx); s.solid[-1]=(round(x),round(y)-3,sx,6); used.append((x,y)); got+=1
        group(c[0],c[1]+7,c[2]*1.15,c[3],[('fan_palmetto_3',4)],10,c[4])
    # bracken belts in the half light of the rim
    for c in [(255,585,62,24,.12),(560,558,58,22,-.05),(880,556,60,22,.05),(60,600,38,20,0)]:
        group(c[0],c[1],c[2],c[3],[('bracken_1',6),('bracken_4',5),('bracken_2',9),('bracken_3',7)],10,c[4])
    # old rocks with bracken in their lee
    s.plant('rock_group_1',ROCK[0],ROCK[1],new=False,solid=17); s.plant('rock_group_2',ROCK[0]+44,ROCK[1]+16,new=False,solid=16); s.plant('rock_pile',ROCK[0]-36,ROCK[1]+17,new=False,solid=10)
    group(ROCK[0]+22,ROCK[1]+36,40,17,[('bracken_1',3),('bracken_4',2),('bracken_2',5),('bracken_3',4)],10)
    # logs from the game
    for i,kind,x,y in [(0,'moss',470,415),(2,'dry',835,300),(1,'moss',160,250),(3,'dry',335,612)]:
        f=FALLEN[i]; k=f'log{i}{kind}'; s.spr(k,f[kind]); s.plants.append([k,x,y,0,0,f['foot'][0],f['foot'][1]])
        for t in range(6): s.solid.append((round(x+f['a'][0]+(f['b'][0]-f['a'][0])*t/5),round(y+f['a'][1]+(f['b'][1]-f['a'][1])*t/5),6,4))
    group(470,425,42,7,[('bracken_3',4),('bracken_2',2)],11)
    # cones and branches lie under old pines
    for b in big[::2]:
        for _ in range(3):
            x,y=b[0]+r.randint(-34,34),b[1]+r.randint(4,24)
            if ok(x,y,9,8): k=r.choice(['pine_cones_1','pine_cones_2']); s.plant(k,x,y,n(k)); used.append((x,y))
    for x,y in [(300,420),(650,380),(860,205),(480,520)]:
        s.plant('dead_branch',x,y,n('dead_branch'))
    # seedlings come up where the light reaches the floor, low grass on the green between the needle beds
    for wx,wy,rx,ry in WIN[1:]:
        for _ in range(5):
            x,y=wx+r.uniform(-1,1)*rx,wy+r.uniform(-1,1)*ry
            if ok(x,y,15): k='seedling_%d'%r.choice([1,2]); s.plant(k,x,y,n(k)); used.append((x,y))
    for _ in range(500):
        x,y=r.randint(8,992),r.randint(120,560)
        if noise_at(x,y)>.6 and s.near(x,y,big+med)>42 and ok(x,y,15,12): s.plant(r.choice(['grass_low_3','grass_low_3','grass_low_1']),x,y,new=False); used.append((x,y))
    # outside: the game's own low grass, one tall patch, thinning out from the wood
    for _ in range(150):
        x,y=r.randint(8,992),r.randint(540,736)
        if y>edge(x)-10 and ok(x,y,17,14) and noise_at(x,y)>.45: s.plant(r.choice(['grass_low_1','grass_low_3','grass_low_2']),x,y,new=False); used.append((x,y))
    for _ in range(60):
        x,y=640+r.gauss(0,50),682+r.gauss(0,15)
        if ok(x,y,13,30) and y<732: s.plant(r.choice(['tall_grass_1','tall_grass_2','tall_grass_3']),x,y,new=False); used.append((x,y))
    s.birds=[[600,268],[430,630]]
    # ---- what grows there today: loose green leaves everywhere (groups.gd list)
    old=['ground_leaf_1','ground_leaf_2','leaf_litter_1','leaf_litter_2','grass_low_3','fern_1','fern_2','big_leaf_1','big_leaf_2','bush_large_1','bush_large_2']
    o=[]
    for _ in range(900):
        x,y=r.randint(8,992),r.randint(20,600)
        if edge(x)-y<0 or s.near(x,y,o)<26 or any(((x-a)/(rx+10))**2+((y-b)/(ry+6))**2<1 for a,b,rx,ry in s.solid): continue
        k=r.choices(old,[5,5,4,4,5,3,3,1,1,.6,.6])[0]; s.spr(k); s.old.append([k,x,y,int(r.random()<.5),0]); o.append((x,y))
    s.start=(434,642)
    return s
N=noise(1000,740,60,77)
def noise_at(x,y): return N[min(739,int(y)),min(999,int(x))]
