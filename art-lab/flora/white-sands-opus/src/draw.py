import random,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import C,curve
# tones, dark to light
ST=['574a2e','7a6538','a08748']                       # straw stem
HD=['755a30','9d7a3e','c49f56','e6cd8a']              # seed head
GG=['3d5649','557160','748e74','9aae8c','c0cba6']     # salt green-grey
VG=['345038','4b6f42','6b9150','95b268']              # vine green
RN=['6b4938','8f6749']                                # runner
WH=['cfcab8','f1ecdc','fffef6']; YE='e3b53c'
SA=['bfae82','cdbf95','e4dab2','ede3bf']              # blown sand, on the game's sand d8cea6
WR=['3f2d1c','5f4326','86602f','b08643']              # dry seaweed

# ---------------------------------------------------------------- sea oats
def cubic(a,b,c,d):
    out=[]
    for i in range(401):
        t=i/400;u=1-t
        q=tuple(round(u**3*a[k]+3*u*u*t*b[k]+3*u*t*t*c[k]+t**3*d[k]) for k in(0,1))
        if not out or out[-1]!=q: out.append(q)
    i=1
    while i<len(out)-1:
        p,r=out[i-1],out[i+1]
        if abs(p[0]-r[0])==1 and abs(p[1]-r[1])==1: out.pop(i)
        else: i+=1
    return out
SEEDS=[['cb.','cba','.a.'],['cb','ba'],['cb.','.ba'],['c','b','a']]   # flat papery seeds, never two the same side by side
def oat(c,foot,b1,b2,tip,seeds):     # one nodding stem; seeds = (how far along, which seed picture)
    p=cubic(foot,b1,b2,tip); n=len(p)
    for i,(x,y) in enumerate(p): c.set(x,y,ST[0] if i<n*.35 else ST[1] if i<n*.62 else ST[2])
    for k,j in seeds:
        x,y=p[min(n-1,round(k*(n-1)))]; c.art(x-(j==1),y+1,SEEDS[j],{'a':HD[0],'b':HD[1],'c':HD[2]})
    x,y=p[-1]; c.set(x,y,HD[2]); c.set(x+1,y+1,HD[1])
def blades(c,x,y,L):
    for dx,h,b,col in L: c.curve((x,y),(x+dx*.35,y-h*1.25),(x+dx,y-h+b),GG[col],GG[min(4,col+1)],.55)
def foot(c,x,y,w):                    # little heap of caught sand
    for i in range(-w,w+1): c.set(x+i,y,SA[2] if i<=0 else SA[0])
    for i in range(-w+1,1): c.set(x+i,y-1,SA[3])
def sea_oats_a():
    c=C(30,22)
    oat(c,(12,20),(12,6),(15,-4),(25,8),[(.60,3),(.70,0),(.81,1),(.91,0)])
    oat(c,(8,20),(7,12),(8,3),(15,12),[(.62,3),(.77,2),(.9,1)])
    oat(c,(17,20),(17,14),(21,5),(27,15),[(.62,3),(.77,0),(.9,1)])
    blades(c,8,20,[(-6,5,2,1),(-3,7,0,2)]); blades(c,12,20,[(-3,5,0,1),(4,6,2,2)]); blades(c,17,20,[(6,5,2,1),(-2,5,0,2)])
    return c,[(5,20,20)]
def sea_oats_b():                    # storm oats: bent low by the wind, long flags
    c=C(36,20)
    oat(c,(6,18),(5,6),(14,-3),(32,9),[(.45,3),(.54,0),(.63,2),(.72,0),(.81,1),(.91,2)])
    oat(c,(10,18),(10,12),(16,5),(31,16),[(.45,3),(.57,2),(.69,0),(.8,1),(.91,3)])
    blades(c,6,18,[(-4,4,2,1),(8,6,2,2)]); blades(c,10,18,[(9,4,2,1),(4,6,0,2),(13,3,2,2)])
    return c,[(3,18,18)]
def sea_oats_c():                    # quaking oats: each stem hooks over and hangs one chain of flat papery lockets
    c=C(26,22)
    def locket(x,y,s=1):
        c.set(x+1,y,ST[1])
        if s: c.art(x,y+1,['cdb','cdb','bba','.a.'],{'a':HD[0],'b':HD[1],'c':HD[2],'d':HD[3]})
        else: c.art(x+1,y+1,['c','b'],{'b':HD[1],'c':HD[2]})
    c.curve((10,20),(9,4),(14,2),ST[0],ST[1],.5); c.curve((14,2),(18,1),(19,5),ST[2])
    locket(18,5); locket(18,10,0)
    c.curve((7,20),(5,10),(8,7),ST[0],ST[1],.5); c.curve((8,7),(11,6),(12,9),ST[2]); locket(11,9)
    c.curve((13,20),(15,14),(17,13),ST[0],ST[1],.5); c.curve((17,13),(21,11),(22,13),ST[2]); locket(21,13)
    blades(c,7,20,[(-5,5,2,1),(-2,7,0,2)]); blades(c,11,20,[(-3,5,0,1),(4,5,1,2),(8,4,2,1)])
    return c,[(4,17,21)]
def sea_oats_2():
    c=C(22,21)
    oat(c,(7,19),(7,6),(9,-2),(18,9),[(.60,3),(.71,0),(.82,1),(.92,0)])
    oat(c,(11,19),(12,13),(14,6),(20,15),[(.62,3),(.77,2),(.9,1)])
    blades(c,7,19,[(-5,5,2,1),(-2,6,0,2)]); blades(c,11,19,[(6,4,2,2),(3,5,0,1)])
    return c,[(4,14,19)]
def sea_oats_3():
    c=C(15,18)
    oat(c,(4,16),(4,6),(6,-1),(12,9),[(.60,3),(.74,0),(.9,1)])
    blades(c,4,16,[(-3,4,1,1),(4,4,1,2)])
    return c,[(2,8,16)]

# ---------------------------------------------------------------- salt cushion
def lobe(c,cx,cy,rx,ry,t=0,tips=True):   # one round clump of fat leaves: light cap, dark foot, leaf tips on the rim
    import math
    P=[(x,y) for x in range(int(cx-rx)-1,int(cx+rx)+2) for y in range(int(cy-ry)-1,int(cy+ry)+2) if ((x-cx)/rx)**2+((y-cy)/ry)**2<=1]
    for x,y in P:
        v=(x-cx)/rx*.55+(y-cy)/ry; g=4 if v<-.95 else 3 if v<-.35 else 2 if v<.25 else 1 if v<.8 else 0
        c.set(x,y,GG[max(0,min(4,g+t))])
    S=set(P); bot={x:max(b for a,b in P if a==x) for x,_ in P}; top={x:min(b for a,b in P if a==x) for x,_ in P}
    for x in bot: c.set(x,bot[x],GG[0])
    if tips:
        xs=sorted(top)
        for x in xs[1:-1:3]: c.set(x,top[x]-1,GG[max(0,min(4,3+t))])
        for x in xs[2:-1:3]: c.set(x,top[x]+1,GG[max(0,min(4,1+t))]); c.set(x,top[x]+2,GG[max(0,min(4,1+t))])
def drift(c,L):
    for x0,x1,y,k in L:
        for x in range(x0,x1+1): c.set(x,y,SA[k])
def salt_cushion_a():
    c=C(30,12)
    for a in [(12,4,4,2.6,0),(18,4,4,2.6,-1),(8,6.5,3.6,2.6,1),(22.5,6.5,3.6,2.6,-1),(15,7,4.4,2.8,0),(10,8.6,2.6,1.8,0),(20,8.8,3,1.6,-1)]: lobe(c,*a)
    drift(c,[(5,6,6,3),(3,7,7,3),(2,8,8,3),(1,10,9,2),(3,11,10,2),(5,11,11,0)])
    return c,[(8,26,10)]
def salt_cushion_b():                # the ring: the old middle died, a dish of blown sand lies inside
    c=C(36,17)
    for x in range(5,31):
        for y in range(4,14):
            if ((x-17.5)/12)**2+((y-9)/4.6)**2<1: c.set(x,y,SA[0] if y<=6 else SA[1] if y==7 else SA[2] if y<12 else SA[3])
    for a,b,y in [(12,16,9),(19,24,8),(15,20,11)]:
        for x in range(a,b): c.set(x,y,SA[1])
    for a in [(12,3.6,3.4,2.2,1),(18.5,3,3.6,2.2,0),(25,4,3.4,2.4,0),(30,7,3,2.6,-1),(6.5,6,3.2,2.6,1),(4.5,9.6,2.8,2.2,1),(8.5,12.4,3.6,2.4,0),(29.5,11,3.2,2.4,-1),(24.5,13.2,3.8,2.4,-1)]: lobe(c,*a)
    drift(c,[(12,20,13,3),(13,19,14,2),(14,18,15,2)])
    return c,[(6,12,15),(21,32,15)]
def leaf(c,x0,y0,x1,y1,w,t):         # broad leaf with a pale middle rib: lit half, shaded half, dark under-edge
    import math
    dx,dy=x1-x0,y1-y0; n=math.hypot(dx,dy); ux,uy=dx/n,dy/n; px,py=-uy,ux
    if py<0 or (py==0 and px<0): px,py=-px,-py      # p points down/right = shaded side
    P={}
    for i in range(int(n*4)+1):
        k=i/(n*4); W=w*(math.sin(min(1,k*1.15+.12)*math.pi)**.7 if k<.95 else .3)
        for j in range(-12,13):
            o=j/12*W; q=(round(x0+dx*k+px*o),round(y0+dy*k*1+py*o)); v=o/w
            P.setdefault(q,[]).append((v,W/w,k))
    for (x,y) in list(P):              # dark gap where this leaf lies over an older one
        for d in((1,0),(-1,0),(0,1),(0,-1)):
            q=(x+d[0],y+d[1])
            if q not in P and q in c.p: c.set(*q,GG[0])
    for q,l in P.items():
        v=sum(a[0] for a in l)/len(l); c.set(*q,GG[max(0,min(4,(3 if v<-.15 else 2 if v<.35 else 1)+t))])
    for q in P:
        if (q[0],q[1]+1) not in P: c.set(*q,GG[max(0,0+(t>0))])
    for i in range(int(n*.8)): c.set(x0+ux*i,y0+uy*i,GG[4] if t>=0 else GG[3])
KALE=["..........33...22...........",
      ".........3432.3321..........",
      "..3333...3431.3421...2222...",
      ".34443333.3421342103332221..",
      ".333344432.341342.3223332210",
      "..00133344203413033332211000",
      ".....011334433433322110.....",
      "...3333303434334302222220...",
      ".33444443303433403433332221.",
      ".0333332221034430332222111..",
      "..00111100..0110..00111100.."]
def salt_cushion_c():                # sea kale: one silver rosette of broad leaves
    c=C(32,14); c.art(2,1,KALE,{str(i):GG[i] for i in range(5)})
    drift(c,[(2,8,11,3),(1,10,12,3),(3,13,13,1)])
    return c,[(9,28,12)]
def salt_cushion_2():
    c=C(21,10)
    for a in [(10,3.6,3.6,2.4,0),(14.5,5.2,3.4,2.4,-1),(7.5,5.6,3,2.2,1),(11,6.8,3.2,1.9,0)]: lobe(c,*a)
    drift(c,[(3,5,5,3),(1,6,6,3),(1,8,7,2),(3,9,8,2)])
    return c,[(6,18,8)]
def salt_cushion_3():
    c=C(14,8)
    lobe(c,8,3.8,3.6,2.6,0); drift(c,[(3,5,4,3),(2,6,5,3),(2,8,6,2)])
    return c,[(5,12,6)]

# ---------------------------------------------------------------- white glory
FL=['.www.','wwyww','ewwwe','.ese.']
FK={'w':WH[2],'e':WH[1],'s':WH[0],'y':YE}
def flower(c,x,y): c.art(x,y,FL,FK)
def bud(c,x,y): c.art(x,y,['w.','ew','.g'],{'w':WH[2],'e':WH[1],'g':VG[1]})
def vleaf(c,x,y,up=True,f=False):    # small folded leaf on a short stalk
    c.art(x,y,['cd.','bcc','.ba'] if up else ['ccd','abb','.a.'],{'a':VG[0],'b':VG[1],'c':VG[2],'d':VG[3]},f)
def runner(c,pts):
    line=[]
    for i in range(len(pts)-2+1):
        if i%2==0 and i+2<len(pts): line+=c.curve(pts[i],pts[i+1],pts[i+2],RN[0])
    for i,(x,y) in enumerate(line):
        if i%5 in(0,1): c.set(x,y,RN[1])
def white_glory_a():
    c=C(44,11); runner(c,[(0,7),(6,3),(12,6),(18,9),(24,6),(30,3),(36,6),(40,8),(43,7)])
    for x,y,u,f in [(2,3,1,0),(5,6,0,1),(14,8,0,0),(19,4,1,1),(23,7,0,0),(29,6,0,1),(35,3,1,0),(37,7,0,0),(41,4,1,1)]: vleaf(c,x,y,u,f)
    flower(c,9,2); flower(c,28,1); bud(c,17,4)
    return c,[]
def white_glory_b():                 # the star: one root, five arms
    c=C(54,26); m=(26,13)
    arms=[[(26,13),(16,7),(2,9)],[(26,13),(20,20),(7,22)],[(26,13),(33,22),(46,21)],[(26,13),(38,8),(52,11)],[(26,13),(26,6),(33,2)]]
    for a in arms: runner(c,a)
    for x,y,u,f in [(18,7,1,0),(13,10,0,0),(8,6,1,1),(3,9,0,0),(20,17,0,1),(16,17,1,0),(12,21,0,0),(8,19,1,0),(30,18,0,0),(35,17,1,0),(39,21,0,0),(43,18,1,1),(33,8,1,0),(38,11,0,0),(43,7,1,1),(49,8,1,0),(26,6,1,1),(29,5,0,0)]: vleaf(c,x,y,u,f)
    vleaf(c,24,11,1,0); vleaf(c,27,12,0,1)
    for x,y in [(9,2+6),(45,9),(14,18),(38,17)]: flower(c,x,y)
    bud(c,33,1)
    return c,[]
def white_glory_c():                 # sand sedge: tufts in a straight line, smaller towards the growing tip
    c=C(54,13)
    def tuft(x,y,h,head):
        for dx,hh,col in [(-h*.8,h*.6,1),(-h*.35,h*.95,2),(h*.1,h,1),(h*.5,h*.85,2),(h*.95,h*.5,0)]:
            c.curve((x,y),(x+dx*.3,y-hh*.9),(x+dx,y-hh),VG[col],VG[col+1],.5)
        for d in(-1,0,1): c.set(x+d,y,VG[0])
        if head: c.art(round(x+h*.1)-1,round(y-h)-1,['.w.','wew','.s.'],FK)
    for x,h,hd in [(7,9,1),(18,8,1),(27,6.5,0),(35,5.5,1),(42,4,0),(48,3,0)]: tuft(x,11,h,hd)
    for x in list(range(11,15))+list(range(21,24))+[30,31,38,39,45,51,52]: c.set(x,11,SA[0]); c.set(x,10,SA[3])
    return c,[(4,10,12),(15,21,12),(25,29,12),(33,37,12)]
def white_glory_2():
    c=C(28,10); runner(c,[(0,6),(5,3),(10,5),(16,8),(20,6),(24,3),(27,4)])
    for x,y,u,f in [(2,2,1,0),(6,5,0,1),(16,3,1,1),(17,7,0,0),(23,5,0,0),(25,1,1,0)]: vleaf(c,x,y,u,f)
    flower(c,10,2); return c,[]

# ---------------------------------------------------------------- wrack line
SH=['.ww','wwe','ses']
def clump(c,x,y,w,r):                # a knot of weed: loops and forked ends, sand showing through
    for k in range(3):
        a=x-w/2+r.uniform(0,2); b=x+w/2-r.uniform(0,2); h=[-3.4,2.8,-1.2][k]*(1 if w>8 else .7)
        c.curve((a,y+[0,0,1][k]),(x+r.uniform(-1.5,1.5),y+h*1.5),(b,y+[1,0,0][k]),WR[[1,0,2][k]],WR[[2,1,3][k]],r.uniform(.35,.65))
    for k in range(int(w//3)):       # short curled ends
        px=x-w/2+1+k*3+r.uniform(-.5,.5); up=-1 if k%2 else 1
        c.curve((px,y),(px+1,y+up*2),(px+2.5,y+up*(2.2 if w>8 else 1.6)),WR[1],WR[3],.6)
def strand(c,x0,x1,y,r):
    xs=x0
    while xs<x1:
        e=min(x1,xs+r.randint(5,8)); c.curve((xs,y),((xs+e)/2,y+r.choice([-2,2])),(e,y),WR[1],WR[r.choice([0,2])],.5); xs=e
def wrack(w,sd,clumps,shells,twig=None,h=9):
    c=C(w,h); y=h//2; r=random.Random(sd)
    strand(c,0,w-1,y,r)
    if twig: c.curve(*twig,'8d8074','b3a698',.4)
    for x,cw in clumps: clump(c,x,y,cw,r)
    for x,yy in shells: c.art(x,yy,SH,FK)
    return c,[]
def wrack_line_a(): return wrack(52,21,[(8,9),(20,5),(35,11),(46,5)],[(26,5)],((22,3),(27,3),(31,1)))
def wrack_line_b():                  # scallops: the rounded edge every wave leaves, with shell grit under it
    c=C(60,13); r=random.Random(9)
    for a,b,t in [(0,22,5),(22,41,6),(41,59,5)]:
        p=curve((a,9),((a+b)/2,9-t*2.2+2),(b,9)); n=len(p)
        for i,(x,y) in enumerate(p):
            c.set(x,y,WR[1+(i%6 in(1,2))]); 
            if i%7 in(1,2,3): c.set(x,y+1,WR[0])
            if i%7==5: c.set(x+1,y-1,WR[2])
        for i in range(3,n-3,4):
            x,y=p[i]; c.set(x,y+3,WH[1] if i%8==3 else SA[0]); c.set(x+1,y+3,SA[0])
        clump(c,a+3 if a else 4,8,7,r)
    c.art(12,7,SH,FK); c.art(50,7,SH,FK)
    c.set(59,9,WR[1])
    return c,[]
def wrack_line_2(): return wrack(36,8,[(10,9),(25,12)],[])
def wrack_line_3(): return wrack(22,12,[(11,11)],[])

# ---------------------------------------------------------------- wild card: beach spider lily
def wild_spider_lily():
    c=C(32,13)
    for tip,b,col in [((6,3),(11,2),0),((26,3),(21,2),0),((3,6),(8,2),1),((29,7),(24,2),0),((11,3),(13,4),0),((21,3),(19,4),0),((5,9),(9,5),2),((27,10),(22,5),1)]:
        for o in(2,1,0): c.curve((15+(o==1),11),(b[0],b[1]+o),(tip[0],tip[1]+(o==2)),VG[max(0,col-(o==2))],VG[min(3,col+(o<2)+(o==0))],.5)
    F1=['.w...w.','..w.w..','wwwywww','..ewe..','.w.s.w.','w.....w']
    c.art(7,2,F1,FK); c.art(17,1,F1,FK,True); c.art(13,5,F1,FK)
    return c,[(9,24,11)]
if __name__=='__main__':
    G=globals()
    for n in sys.argv[1:] or ['sea_oats_a','sea_oats_b','sea_oats_c','sea_oats_2','sea_oats_3','salt_cushion_a','salt_cushion_b','salt_cushion_c','salt_cushion_2','salt_cushion_3','white_glory_a','white_glory_b','white_glory_c','white_glory_2','wrack_line_a','wrack_line_b','wrack_line_2','wrack_line_3','wild_spider_lily']:
        c,sh=G[n](); c.save(n,sh)
