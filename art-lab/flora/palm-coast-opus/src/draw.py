import sys,os,math,random
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import C,curve
G=['1c3626','2a4a30','406838','62884a','8c9e54','b2bd70']   # the palms' own greens, dark to light
WH=['b9c0ae','e2e2d0','fffdf2']; YE='e9bf4a'
SU=['b9822c','f0bf45','ffe184']; BR='6b4526'
VI=['7a4a86','ab78b6','d3a9d8','f3e3ee']
WD=['4a3626','6f5236','967550','b99a6c']
SA=['a98f60','c2a975','dcc68f','ecd9a6']
def bez(a,b,c,n=260):
    for i in range(n+1):
        t=i/n;u=1-t
        yield t,u*u*a[0]+2*u*t*b[0]+t*t*c[0],u*u*a[1]+2*u*t*b[1]+t*t*c[1]
def strap(c,a,b,e,w,k=2,rib=None,edge=True,full=.35):
    """one leaf, widest near its middle: light upper side, dark lower side, 1 px dark seam over older leaves"""
    P={}
    L=list(bez(a,b,e))
    for i,(t,x,y) in enumerate(L):
        x2,y2=L[min(i+4,len(L)-1)][1:]; x1,y1=L[max(i-4,0)][1:]
        d=math.hypot(x2-x1,y2-y1) or 1; nx,ny=-(y2-y1)/d,(x2-x1)/d
        if ny<0 or (abs(ny)<.05 and nx<0): nx,ny=-nx,-ny          # n points to the shaded side
        W=w*(.55+.45*min(1,t/full)) if t<full else w*(1-((t-full)/(1-full))**2.2)
        W=max(W,.45)
        for j in range(-8,9):
            o=j/8*W/2; P.setdefault((round(x+nx*o),round(y+ny*o)),[]).append((o/(W/2),W,t))
    if edge:
        for (x,y) in P:
            for d in((1,0),(0,1),(-1,0)):
                q=(x+d[0],y+d[1])
                if q not in P and q in c.p: c.set(*q,G[max(0,k-2)])
    for q,l in P.items():
        v=sum(z[0] for z in l)/len(l); W=max(z[1] for z in l); t=l[0][2]
        g=k+(1 if v<-.25 else 0 if v<.3 else -1) if W>1.6 else k+(1 if .3<t<.75 else 0)
        if t<.16: g-=1
        c.set(*q,G[max(0,min(5,g))])
    if rib is not None:
        for t,x,y in L:
            if .1<t<.82: c.set(x,y,G[rib])
def foot(c,x0,x1,y):               # a few grains of sand break the lower edge
    for x in range(x0,x1+1,5): c.set(x,y,SA[1]); c.set(x+1,y,SA[2])
# ------------------------------------------------------------- spider lily
STAR=['w.......w','.e..w..e.','..e.w.e..','ww.wyw.ww','..ewwwe..','.e..s..e.','w.......w']
STARS=['w..w..w','.e.w.e.','..wyw..','ewewewe','.e.s.e.','w.....w']
WK={'w':WH[2],'e':WH[1],'s':WH[0],'y':YE}
def spider_lily_a():
    c=C(34,18)
    for tip,b,w,k in [((9,5),(12,2),2.6,1),((25,5),(22,2),2.6,1),((17,4),(16,6),2.4,1),((2,9),(8,0),3,2),((32,10),(26,0),3,1),((5,14),(8,5),3,2),((29,15),(26,6),3,2),((12,9),(12,4),2.4,3),((22,9),(23,4),2.4,2)]:
        strap(c,(17,15),b,tip,w,k)
    for i,(x,y) in enumerate([(2,2),(12,0),(22,3)]): c.art(x,y,STAR,WK,i==1)
    foot(c,10,22,16); return c,[(7,28,15)]
MOP=['.....w.w.....','.w...www...w.','..w..wyw..ww.','wwwe.ewe.ewww','..wyweseewyw.','.wwwwe.sewwww','.w.w..s...w.w','w..w.......w.']
def spider_lily_b():                 # crinum: two tall stems, each with a whole crown of hanging flowers
    c=C(42,27)
    for x0,x1,h in [(19,13,6),(24,28,3)]:
        for d in(0,1): c.curve((x0+d,23),(x0+d,h+9),(x1+d,h+3),G[2-d],G[3-d],.5)
    for tip,b,w,k in [((9,14),(14,8),3,1),((34,14),(28,8),3,1),((2,20),(9,6),3.8,2),((40,21),(32,6),3.8,1),((7,25),(11,13),3.6,3),((35,25),(31,13),3.6,2),((18,18),(17,13),2.6,3),((28,19),(25,14),2.6,2)]: strap(c,(21,24),b,tip,w,k)
    c.art(8,4,MOP,WK); c.art(23,0,MOP,WK,True)
    foot(c,13,27,25); return c,[(9,34,24)]
def spider_lily_c():                 # bird's nest fern: broad wavy blades in a bowl
    c=C(34,19)
    for tip,b,w,k in [((10,3),(14,6),4,1),((24,3),(20,6),4,1),((17,1),(17,7),4.4,2),((2,8),(9,2),4,3),((32,6),(25,2),4,2),((4,15),(7,8),4.2,3),((30,14),(27,7),4.2,2),((11,17),(11,11),3.4,4)]:
        strap(c,(17,16),b,tip,w,k,rib=max(0,k-2),full=.6)
    for x,y in [(16,14),(17,15),(18,14),(17,13),(16,15),(18,15)]: c.set(x,y,WD[1+(x==16)])
    foot(c,11,22,17); return c,[(8,29,16)]
def spider_lily_2():
    c=C(24,15)
    for tip,b,w,k in [((7,4),(9,2),2.4,1),((17,4),(16,2),2.4,1),((1,8),(6,0),2.8,2),((22,9),(18,0),2.8,1),((4,12),(6,5),2.6,3),((20,13),(18,5),2.6,2)]: strap(c,(12,12),b,tip,w,k)
    c.art(3,2,STARS,WK); c.art(13,1,STARS,WK); foot(c,8,16,13); return c,[(5,19,12)]
def spider_lily_3():
    c=C(17,12)
    for tip,b,w,k in [((3,3),(6,2),2.2,1),((14,4),(11,1),2.2,1),((1,8),(4,2),2.4,3),((15,9),(13,3),2.4,2)]: strap(c,(8,10),b,tip,w,k)
    c.art(5,0,STARS,WK); return c,[(4,13,10)]
# ------------------------------------------------------------- sea grape
R7=['..333..','.334332','2333321','1332221','.11110.']
R6=['.333..','334332','233321','122210','.1110.']
R5=['.33..','33432','23321','.1110']
R4=['.33.','3432','2331','.110']
def disc(c,x,y,rows,t=0,flip=False):
    w=max(map(len,rows))
    for j in range(len(rows)):       # dark seam to the leaf below
        for i in range(w):
            r=rows[j][::-1] if flip else rows[j]
            if i<len(r) and r[i]!='.':
                for d in((1,0),(0,1),(-1,0)):
                    q=(x+i+d[0],y+j+d[1])
                    if q in c.p: c.set(*q,G[0])
    c.art(x,y,rows,{str(i):G[max(0,min(5,i+t))] for i in range(6)},flip)
def bush(c,L):
    for x,y,s,t in L: disc(c,x,y,{7:R7,6:R6,5:R5,4:R4}[s],t,(x+y)%3==0)
RL={'1':'5a3a26','2':'855a32','3':'ab8046','4':'c49a5a'}
def sea_grape_a():                   # hedge piece: uneven top, bare feet, ends low so that pieces join
    c=C(42,18)
    for x in range(6,36):
        for y in range(9,14): c.set(x,y,G[0])
    for x in (9,10,19,27,28,34): c.set(x,15,WD[0]); c.set(x,14,WD[1])
    bush(c,[(9,1,6,-1),(16,3,5,-1),(25,0,6,-1),(31,3,5,-1),(5,4,7,0),(12,4,6,1),(20,3,7,0),(28,3,6,0),(34,6,6,-1),(1,8,6,1),(8,8,7,1),(15,7,6,0),(22,7,7,1),(30,8,6,0),(37,10,5,-1),(4,11,5,0),(13,11,6,-1),(20,12,5,-1),(26,11,6,-1),(33,12,5,-1)])
    c.art(17,14,['.32.','3221','.11.'],RL); foot(c,8,34,16); return c,[(4,39,15)]
def sea_grape_b():                   # old creeping one: bare arms on the sand, leaves in fans at the ends
    c=C(56,19)
    def arm(a,b,e):
        for d,k in((0,3),(1,2),(2,0)): c.curve((a[0],a[1]+d),(b[0],b[1]+d),(e[0],e[1]+(d>0)),WD[k])
    arm((23,14),(16,15),(8,9)); arm((25,14),(26,6),(18,5)); arm((25,14),(36,18),(46,11)); arm((30,15),(33,8),(35,7))
    bush(c,[(5,3,5,-1),(0,5,6,0),(9,6,5,-1),(4,8,7,1),(13,0,5,-1),(19,1,5,-1),(15,3,7,1),(33,2,5,-1),(36,4,6,-1),(31,5,6,1),(45,5,6,-1),(50,8,5,-1),(42,9,6,1),(47,11,6,0)])
    c.art(24,15,['.32','321'],RL)
    return c,[(4,16,14),(20,29,16),(34,53,16)]
def sea_grape_c():                   # beach naupaka: rosettes of spoon leaves, white half flowers
    c=C(42,20)
    def ros(x,y,t,q=1):              # x,y = heart
        for dx,dy,k in [(-3,-6,1),(3,-6,1),(-7,-3,2),(7,-3,2),(-8,1,2),(8,1,2),(0,-6,2),(-5,4,3),(5,4,2),(0,5,3)]:
            strap(c,(x,y),(x+dx*.5*q,y+dy*.7*q),(x+dx*q,y+dy*q),3,k+t,full=.8)
        for d in((0,0),(-1,0),(0,1)): c.set(x+d[0],y+d[1],G[5])
    for q in [(21,7,0,1),(9,9,0,.95),(33,10,0,.95),(21,13,1,.9)]: ros(*q)
    for x,y in [(14,7),(28,8),(15,14)]: c.art(x,y,['wyw','w.w'],WK)
    foot(c,8,34,18); return c,[(4,37,17)]
def sea_grape_2():
    c=C(26,14)
    for x in range(4,22):
        for y in range(6,11): c.set(x,y,G[0])
    for x in(8,15,16): c.set(x,11,WD[0])
    bush(c,[(5,1,5,-1),(10,0,6,0),(16,2,6,-1),(2,4,6,0),(8,4,7,1),(15,6,6,-1),(20,7,4,-1),(4,8,5,-1),(10,8,6,0)])
    return c,[(3,23,11)]
def sea_grape_3():
    c=C(17,11)
    for x in range(4,13):
        for y in range(5,8): c.set(x,y,G[0])
    bush(c,[(5,0,5,0),(9,2,5,-1),(1,3,6,1),(6,4,6,0),(11,5,4,-1)]); return c,[(3,14,8)]
# ------------------------------------------------------------- beach sunflower
D4=['..k..','.kkj.','kkbkj','.kjj.','..j..'][1:4]; D3=['.k.','kbj','.j.']
D4=['.k.k.','kkbkj','.jkj.']
D5=['.k.k.','kkkkk','.kbj.','kjjjj','.j.j.']
DK={'k':SU[2],'j':SU[1],'i':SU[0],'b':BR}
LF=[['.3.','232','.1.'],['33.','.21','..0'],['.33','12.','0..']]
def mat(c,cells,r,t=0):              # small pointed leaves laid like tiles, back to front
    for x,y,k in sorted(cells,key=lambda q:q[1]):
        c.art(x,y,LF[r.randrange(3)],{str(i):G[max(0,min(5,i+k+t))] for i in range(4)})
def carpet(w,h,n,seed,inside):
    c=C(w,h); r=random.Random(seed); cells=[]
    for y in range(1,h-3,2):
        for x in range(0,w-2,3):
            X=x+(y//2%2)+r.choice((0,0,1))
            if inside(X+1.5,y+1.5): 
                for i in range(3):
                    for j in range(3):
                        if inside(X+i,y+j,.8): c.set(X+i,y+j,G[1])
                cells.append((X,y,(1 if y<h*.3 else 0) if r.random()<.75 else -1))
    mat(c,cells,r); return c
def beach_sunflower_a():
    f=lambda x,y,m=1:((x-13)/12.5)**2+((y-6.5)/5.2)**2<m or ((x-25)/11)**2+((y-6)/4)**2<m or ((x-6)/6)**2+((y-8.5)/3)**2<m
    c=carpet(38,14,0,4,f)
    for x,y,d in [(4,4,D4),(11,2,D3),(14,5,D4),(20,2,D4),(29,3,D4),(24,7,D3),(8,8,D3),(26,5,D3)]: c.art(x,y,d,DK)
    return c,[]
def beach_sunflower_b():             # taller, every face turned to the sea
    c=C(36,18); r=random.Random(2)
    b=carpet(36,18,0,8,lambda x,y,m=1:((x-17.5)/16)**2+((y-13.2)/3.2)**2<m)
    S=[(5,4),(12,1),(20,3),(27,0),(31,5),(9,8),(24,7)]
    for x,y in S[:5]: c.curve((x+1,y+4),(x+1,y+7),(x+1+(17-x)*.12,14),G[1])
    c.p.update(b.p)
    for x,y in S: c.art(x-1,y,D5,DK)
    return c,[(4,31,16)]
RO=['....3....3...','.3..32..32.3.','..32.2221.32.','333222122221.','..22112112333','.32212221222.','32.21.12..222','...2..21...2.','..2....2.....']
def beach_sunflower_c():             # evening primrose: single stars on bare sand, one big pale cup each
    c=C(42,20); K={str(i):G[i] for i in range(5)}; K2={str(i):G[min(5,i+1)] for i in range(5)}
    CUP=['.kk.kj.','kkkikkj','.kijij.','kkkikjj','.kj.jj.']
    for x,y,k,f in [(1,2,K2,0),(15,0,K,1),(28,4,K,0),(10,10,K2,1)]:
        c.art(x,y,RO,k,f); 
        c.art(*((x+3,y+1,CUP) if x!=15 else (x+5,y+2,['.k.','kki','.j.'])),DK)
    return c,[]
def beach_sunflower_2():
    f=lambda x,y,m=1:((x-10)/9.6)**2+((y-6)/4.4)**2<m or ((x-18)/7)**2+((y-5.6)/3.4)**2<m
    c=carpet(26,12,0,6,f)
    for x,y,d in [(4,3,D4),(12,2,D3),(13,6,D4),(20,4,D3)]: c.art(x,y,d,DK)
    return c,[]
def beach_sunflower_3():
    c=carpet(15,9,0,5,lambda x,y,m=1:((x-7)/6.8)**2+((y-4.4)/3.4)**2<m)
    c.art(3,2,D4,DK); c.art(9,4,D3,DK); return c,[]
# ------------------------------------------------------------- beach vine
HF=['33.33.','344343','234332','.2321.','..11..']      # two-lobed leaf from above
HL=['.33..','3443.','23433','.1221']                      # turned to the side
HS=['.33.','3432','.21.']                                # small, near the tip
TR=['.q.q.','qqpqp','.pwp.','qqwpp','.p.p.']
VK={'p':VI[1],'q':VI[2],'w':VI[3],'o':VI[0]}
def hoof(c,x,y,t=0,s=0,f=False):    # s: 0 full, 1 small, 2 side
    disc(c,x,y,[HF,HS,HL][s],t,f)
def vine(c,pts,leaves,flowers):
    for i in range(0,len(pts)-2,2):
        for j,(x,y) in enumerate(curve(pts[i],pts[i+1],pts[i+2])): c.set(x,y,WD[1] if j%5<3 else WD[2])
    for x,y,t,s,f in leaves: hoof(c,x,y,t,s,f)
    for x,y in flowers: c.art(x,y,TR,VK)
def along(c,p,step,start=2,end=None,small=.8,seed=0):   # leaves left and right of a stem, smaller towards the tip
    r=random.Random(seed); L=[]; n=0
    for i in range(start,(end or len(p))-1,step):
        x,y=p[i]; s=1 if i>len(p)*small else r.choice((0,2,2)); w=[6,4,5][s]; h=[5,3,4][s]
        up=n%2; L.append((x-w//2+r.choice((-1,0,1)),y-h+1 if up else y,1 if up else 0,s,n%3==1)); n+=1
    if not end: L.append((p[-1][0]-3,p[-1][1]-2,1,1,0))
    for q in sorted(L,key=lambda q:q[1]): hoof(c,*q)
def run(c,pts):
    p=[]
    for i in range(0,len(pts)-2,2): p+=curve(pts[i],pts[i+1],pts[i+2])
    for j,(x,y) in enumerate(p): c.set(x,y,WD[1] if j%5<3 else WD[2])
    return p
def beach_vine_a():                  # slanting runner: top left to lower right, pieces join end to end
    c=C(52,29); p=run(c,[(0,5),(8,3),(14,9),(20,15),(28,14),(37,13),(41,20),(45,25),(51,25)])
    along(c,p,4,end=len(p),small=2,seed=4)
    c.art(17,7,TR,VK); c.art(37,10,TR,VK); return c,[]
def beach_vine_b():                  # the hand: one root, five fingers, all reaching for the sea
    c=C(60,38)
    A=[[(30,5),(15,5),(5,17)],[(30,5),(19,14),(17,29)],[(30,5),(34,18),(30,35)],[(30,5),(41,14),(43,28)],[(30,5),(47,5),(55,18)]]
    P=[run(c,a) for a in A]
    for i,p in enumerate(P): along(c,p,4,5,small=.62,seed=i+3)
    for q in [(23,1,0,0,0),(31,0,-1,0,1),(27,4,1,0,0)]: hoof(c,*q)
    for x,y in [(12,9),(33,14),(42,8)]: c.art(x,y,TR,VK)
    return c,[]
def beach_vine_c():                  # the tongue: a thick mat that narrows to a point
    c=C(44,38); r=random.Random(12); cells=[]
    for x in range(44):
        for y in range(1,27):
            h=16*(1-(y/33)**1.6)+1.5*math.sin(y/2.6); m=20+y*.25
            if m-h+2<x<m+h-1: c.set(x,y,G[0])
    for y in range(0,30,4):
        h=17*(1-(y/33)**1.6)+2*math.sin(y/2.6); m=20+y*.25; x=m-h+(y//4%2)*2
        while x<m+h-3: cells.append((round(x),y+r.choice((0,1,1,2)))); x+=5.6
    for i,(x,y) in enumerate(cells): hoof(c,x,y,1 if (x<16 and y<22) or i%5==0 else 0 if i%3 else -1,r.choice((0,0,2)),i%2)
    for a in [[(28,28),(28,33),(33,36)],[(12,17),(9,21),(8,25)],[(37,16),(41,19),(41,24)]]: along(c,run(c,a),4,2,small=.3)
    for x,y in [(9,5),(23,3),(17,13),(29,11),(24,21)]: c.art(x,y,TR,VK)
    return c,[]
def beach_vine_2():
    c=C(32,20); along(c,run(c,[(0,5),(8,3),(13,9),(19,16),(31,16)]),4,end=32,small=2,seed=9); return c,[]
def beach_vine_3():                  # growing tip
    c=C(28,17); along(c,run(c,[(0,5),(7,3),(12,8),(17,13),(24,13)]),4,small=.45,seed=6); return c,[]
# ------------------------------------------------------------- extra: screw palm
def screw_palm():
    c=C(58,56)
    def limb(a,b,e,w):
        for t,x,y in bez(a,b,e):
            for d in range(w): c.set(x+d,y,WD[3] if d==0 and w>2 else WD[2] if d<w/2 else WD[1] if d<w-1 or w<3 else WD[0])
    for e,b,k in [(14,22,0),(45,36,0),(20,25,1),(38,33,1),(29,29,1)]:      # stilt roots
        limb((28,37),(b,43),(e,53),2)
    limb((28,42),(27,34),(29,26),4); limb((29,28),(27,22),(19,20),3); limb((30,28),(33,22),(41,24),3); limb((29,28),(30,20),(31,13),3)
    for y in range(27,41,3):
        for d in range(4):
            if (28+d,y) in c.p: c.set(28+d,y,WD[0 if d>1 else 1])
    def head(x,y,s,L):
        for dx,dy,bx,by,w,k in L: strap(c,(x,y),(x+bx*s,y+by*s),(x+dx*s,y+dy*s),w,k)
    H=[(-8,-7,-5,-8,2.2,1),(8,-7,5,-8,2.2,1),(-2,-12,-1,-7,2.2,1),(4,-11,2,-7,2.2,2),(-14,-1,-9,-10,2.6,3),(14,0,9,-10,2.6,2),(-13,7,-11,-5,2.6,2),(13,8,12,-5,2.6,1),(-6,9,-7,-2,2.4,3),(6,10,8,-2,2.4,2),(-9,-4,-4,-7,2,4)]
    head(42,23,.85,H); head(18,20,.95,H); head(31,13,1.05,H)
    return c,[(13,46,52)]
ALL='spider_lily_a spider_lily_b spider_lily_c spider_lily_2 spider_lily_3 sea_grape_a sea_grape_b sea_grape_c sea_grape_2 sea_grape_3 beach_sunflower_a beach_sunflower_b beach_sunflower_c beach_sunflower_2 beach_sunflower_3 beach_vine_a beach_vine_b beach_vine_c beach_vine_2 beach_vine_3 screw_palm'.split()
if __name__=='__main__':
    for n in sys.argv[1:] or ALL: c,sh=globals()[n](); c.save(n,sh)
