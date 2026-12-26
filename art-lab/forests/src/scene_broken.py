# Broken Wood: one healthy forest, laid out once. make(True) burns that same forest round the crash.
from core import *
B=LAB+"burnt/"
W,H=1150,880
SCAR=(300,430)                      # left end and middle line of the scar the plane cut
N1=noise(W,H,95,31); N2=noise(W,H,38,32)
def at(n,x,y): return n[max(0,min(H-1,int(y))),max(0,min(W-1,int(x)))]
def fresh(i):
    """The game's plane parts are overgrown. This one just crashed: vines become soot, or nothing at the edge."""
    a=np.array(i).astype(int); g=(a[...,3]>0)&(a[...,1]>a[...,0]+8)&(a[...,1]>a[...,2]+8); e=np.pad(a[...,3]>0,1)
    for _ in range(3): edge=g&(a[...,3]>0)&~(e[:-2,1:-1]&e[2:,1:-1]&e[1:-1,:-2]&e[1:-1,2:]); a[edge,3]=0; e=np.pad(a[...,3]>0,1)
    a[g&(a[...,3]>0),:3]=(0x4d,0x37,0x2e); return Image.fromarray(a.astype('uint8'))
def heat(x,y):
    """1 and more: burnt black. 0 to 1: leaves killed by the heat. Under 0: untouched."""
    ax,bx=SCAR[0]+10,870; px=max(ax,min(bx,x)); d=math.hypot(x-px,(y-SCAR[1]-(12 if x>600 else 0))*1.25)
    r=84+44*max(0,min(1,(px-ax)/380)); d+=(at(N1,x,y)-.5)*90+(at(N2,x,y)-.5)*36
    return 1+(r-d)/72
def make(burnt):
    s=Scene(W,H,(0x7a,0x7c,0x56),9); r=s.rnd
    WIN=[(505,812,60,40),(180,640,64,34),(930,690,66,34),(140,250,54,30),(560,100,70,34)]
    PATH=[(470,879),(485,800),(430,700),(470,610),(540,540),(560,440)]
    def dpath(x,y):
        b=1e9
        for (ax,ay),(bx,by) in zip(PATH,PATH[1:]):
            L=(bx-ax)**2+(by-ay)**2; t=max(0,min(1,((x-ax)*(bx-ax)+(y-ay)*(by-ay))/L)); b=min(b,math.hypot(x-ax-t*(bx-ax),y-ay-t*(by-ay)))
        return b
    def shut(x,y,n,win):
        t=TREES[n]; c=t['crowns'][0]; return any(((x-a)/(rx+c.width*.42))**2+((y-t['up']-b)/(ry+c.height*.42))**2<1 for a,b,rx,ry in win)
    # ---- the healthy wood
    s.patches(34,(.92,.94,.94)); s.patches(14,(1.06,1.05,1.0))
    T=[]
    def put(kinds,tries,gap,own):
        for _ in range(tries):
            x,y=r.randint(8,W-8),r.randint(26,H-4); n=r.choice(kinds); key='b' if own==0 else 'm' if own==1 else 's'
            if dpath(x,y)<TREES[n]['half']+16 or shut(x,y,n,WIN): continue
            if any(math.hypot(x-t[1],y-t[2])<gap[t[3]] for t in T): continue
            T.append((n,x,y,key))
    put(['Kapok','Kapok','Strangler fig'],2500,{'b':128,'m':0,'s':0},0)
    put(['Sea almond']*6+['Island pine'],700,{'b':58,'m':78,'s':0},1)
    put(['Twin stem','Young round','Young round'],420,{'b':42,'m':40,'s':40},2)
    P=[]; used=[]
    def ok(x,y,gap): return 6<x<W-6 and 12<y<H-3 and dpath(x,y)>13 and all(math.hypot(x-a,y-b)>gap for a,b in used) and all(math.hypot(x-t[1],(y-t[2])*1.6)>TREES[t[0]]['half']+9 for t in T)
    def group(cx,cy,rx,ry,kinds):
        for k,c in kinds:
            for _ in range(c):
                for _ in range(40):
                    a=r.random()*6.28;q=math.sqrt(r.random()); x,y=cx+rx*q*math.cos(a),cy+ry*q*math.sin(a)
                    if ok(x,y,20 if k[0]=='bush' else 13): P.append((k[0],r.choice(k[1:]),x,y)); used.append((x,y)); break
    BU=('bush','bush_large_1','bush_large_2'); FE=('fern','fern_1','fern_2'); GL=('low','ground_leaf_1','ground_leaf_2'); GR=('grass','grass_low_1','grass_low_2','grass_low_3'); BL=('leaf','big_leaf_1','big_leaf_2'); LI=('litter','leaf_litter_1','leaf_litter_2')
    cs=[]
    for _ in range(600):                 # connected groups at the feet of trees and round the light places
        t=r.choice(T); x,y=t[1]+r.randint(-46,46),t[2]+r.randint(-4,30)
        if s.near(x,y,cs)<92: continue
        cs.append((x,y)); group(x,y,44,19,[(BU,r.choice([0,1,1])),(BL,1),(FE,r.randint(2,4)),(GL,r.randint(2,4)),(GR,3)])
    for t in T:
        if t[3]=='b' and r.random()<.8: group(t[1],t[2]+12,46,16,[(LI,3)])
    for a,b,rx,ry in WIN: group(a,b,rx,ry,[(GR,8),(FE,2)])
    LOGS=[(0,'moss',250,745),(2,'dry',985,560),(1,'moss',700,760),(3,'dry',90,470)]
    roofs=[]
    for gy in range(11):
        for gx in range(15):
            x,y=gx*78+r.randint(0,50),gy*78+r.randint(30,80); n=r.choice(['Kapok','Strangler fig'])
            if r.random()<.34 and dpath(x,y-60)>70 and not any(((x-a)/(rx+75))**2+((y-59-b)/(ry+62))**2<1 for a,b,rx,ry in WIN): roofs.append((n,x,y,r.randrange(3)))
    r2=random.Random(4); look=random.Random(6)
    b=lambda k,x,y,sol=0:s.plant(k,x,y,im(B+k+'.png'),solid=sol)
    CR=[(610,435,300,80)]                # the open sky over the crash
    inscar=lambda x,y,m=0: SCAR[0]-10<x<SCAR[0]+375+m and abs(y-SCAR[1])<30+m
    THINGS=[(640,350,72,30),(812,440,62,34),(742,508,60,28),(905,395,40,24),(520,360,46,20),(420,505,52,24)]
    onthing=lambda x,y,m=8: any(abs(x-a)<w+m and -hh-m<y-b<m+6 for a,b,w,hh in THINGS)
    H_={}
    for n,x,y,kind in T:                 # a crown over the fire dies too, even when its foot is outside
        h=max(heat(x,y),heat(x,y-TREES[n]['up'])-.3) if burnt else -1
        if burnt and shut(x,y,n,CR) and h>.1: h=max(h,1.1)
        H_[x,y]=h
    if burnt:
        # ground: all rims, then all ash, then the black middles
        spots=[]
        for y in range(230,640,34):
            for x in range(230,1130,52):
                X,Y=x+r2.randint(-16,16),y+r2.randint(-10,10); h=heat(X,Y)
                if h>.92: spots.append((1 if h>1.5 else 2 if h>1.2 else 3,X,Y))
        for n,x,y,kind in T:              # every burnt tree stands in its own ash
            if H_[x,y]>=1 and not inscar(x,y,14): spots.append((3 if kind!='b' else 2,x,y-2))
        for lay in ('_rim','_ash'):
            for k,x,y in spots: q=f'burnt_ground_{k}{lay}'; s.flat(q,x,y,im(B+q+'.png'))
        for k,x,y in spots:
            if r2.random()<.30: q=f'burnt_ground_{k}_core'; s.flat(q,x,y,im(B+q+'.png'))
        x=SCAR[0]
        for k in ['crash_scar_start']+['crash_scar_mid']*2+['crash_scar_end']:
            i=im(B+k+'.png'); s.flat(k,x+i.width/2,SCAR[1],i); x+=i.width
    gone=[]
    for n,x,y,kind in T:
        h=H_[x,y]; l=look.randrange(3); q=look.random()
        if burnt and (inscar(x,y,14) or onthing(x,y)): gone.append((x,y,kind)); continue
        if h>=1:
            if kind=='b':
                if q<.2 or (SCAR[0]-20<x<SCAR[0]+390 and 0<y-SCAR[1]<115): b('burnt_stump_2',x,y,18)
                else: b(['charred_tree_big_1','charred_tree_big_1','charred_tree_big_b','charred_tree_big_c'][int(q*3.99)],x,y,17)
            elif kind=='m': b('burnt_stump_1' if q<.15 else 'charred_tree_medium_1' if q<.6 else 'charred_tree_medium_2',x,y,8)
            else: b('charred_tree_small_1' if q<.5 else 'charred_tree_small_2',x,y,4)
        elif h>0: s.tree('Scorched '+n,x,y,l)
        else: s.tree(n,x,y,l)
    for k,name,x,y in P:
        h=heat(x,y) if burnt else -1
        if burnt and (inscar(x,y,6) or onthing(x,y,2)): continue
        if h>=.75:
            if k in('low','litter') and look.random()<.6: continue
            if k=='bush': b('burnt_bush_1',x,y)
            else: b('burnt_grass_%d'%(1 if k in('fern','leaf') else look.choice([2,3])),x,y)
        elif h>.15 and k!='litter':
            q='dry_'+name; s.plant(q,x,y,brown(art(name)),new=False)
        else: s.plant(name,x,y,new=False)
    for i,kind,x,y in LOGS:
        f=FALLEN[i]; k=f'log{i}{kind}'; s.spr(k,f[kind]); s.plants.append([k,x,y,0,0,f['foot'][0],f['foot'][1]])
        for t in range(6): s.solid.append((round(x+f['a'][0]+(f['b'][0]-f['a'][0])*t/5),round(y+f['a'][1]+(f['b'][1]-f['a'][1])*t/5),6,4))
    for n,x,y,l in roofs:
        h=heat(x,y-59) if burnt else -1
        if burnt and (h>.35 or ((x-585)/(330+75))**2+((y-59-440)/(95+62))**2<1): continue
        s.canopy.append((('Scorched ' if h>-.1 else '')+n,x,y,l))
    if burnt:
        def lie(k,x,y,x0,x1,hh=6):
            b(k,x,y); [s.solid.append((round(x0+(x1-x0)*t/7),y-hh,9,6)) for t in range(8)]
        # trees the plane broke, thrown the way it flew
        lie('snapped_trunk_2',420,506,350,470,14); s.solid.append((354,500,17,10)); lie('snapped_trunk_1',520,360,468,560,8)
        lie('burnt_log_2',905,398,880,932,12); 
        G=G_
        wr=lambda k,p,x,y,w,hh=5: (s.plant('wreck_'+k,x,y,p),[s.solid.append((round(x-w+2*w*t/6),y-hh,8,6)) for t in range(7)])
        wr('body',fresh(im(G+'wreck/A_island_hopper/body.png')),812,440,40,8); wr('tail',fresh(im(G+'wreck/A_island_hopper/tail.png')),735,508,26,8); wr('cockpit',fresh(im(G+'wreck/A_island_hopper/cockpit.png')),888,470,22,8)
        wr('wing',im(B+'wreck_wing_torn_1.png'),640,352,46,10); wr('engine',im(B+'wreck_engine_buried_1.png'),700,392,18,5)
        s.plant('wreck_prop',820,512,im(B+'wreck_prop_bent_1.png')); s.plant('wreck_cables_1',770,470,im(B+'wreck_cables_1.png')); s.plant('wreck_cables_2',590,372,im(B+'wreck_cables_2.png'))
        s.plant('wreck_scraps',668,480,im(G+'debris/scraps.png')); s.plant('wreck_case',560,500,im(G+'debris/suitcase_open.png'))
    s.start=(478,838)
    return s
G_=G+'art/'
