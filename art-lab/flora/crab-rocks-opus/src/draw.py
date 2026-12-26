import sys,os,math,random
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode=True
from kit import C,curve
FA=['2c3d2e','45583a','627c48','89a25e','b3bf7a','d6d79c']    # fat salty green
SI=['33453f','50645a','74877a','9aaa92','bfc9ab','dde1c6']    # silver leaves
RD=['4e1c28','74293a','96423a','b0583c']                       # red stems, wine tips
WO=['3f362e','5f5346','837561','a99a80','c9bc9f']             # grey salt-worn wood
ST=['3f3f3a','56554c','6a685c','7d7a6c','938f7e']             # the game's rock tones
PK={'p':'cf86b0','w':'f6e3e4','q':'a5588c'}
YL={'y':'f3cf4e','l':'ffe99a','d':'c08f2a','b':'7a5320'}
OL=['34351c','4f5024','706d2e','969040','bcb45c']             # olive weed
GO=['5a3f18','85601f','b1842c','d8ad45','f0d47c']             # golden weed and golden glasswort
LE=['2c5a34','43803e','66a64c','92c868','c2e48e']             # sea lettuce
ROCK=os.path.join(os.path.dirname(os.path.abspath(__file__)),'ref','rock_group_2.png')
def bez(a,b,e,n=260):
    for i in range(n+1):
        t=i/n;u=1-t; yield t,u*u*a[0]+2*u*t*b[0]+t*t*e[0],u*u*a[1]+2*u*t*b[1]+t*t*e[1]
def stamp(c,x,y,rows,R,t=0,flip=False,seam=0):      # small picture in ramp numbers; a dark seam where it covers something
    x,y=round(x),round(y); w=max(map(len,rows)); P={}
    for j,r in enumerate(rows):
        r=r.ljust(w,'.'); r=r[::-1] if flip else r
        for i,ch in enumerate(r):
            if ch!='.': P[x+i,y+j]=R[max(0,min(len(R)-1,int(ch)+t))]
    if seam is not None:
        for (a,b) in P:
            for d in((1,0),(0,1),(-1,0)):
                q=(a+d[0],b+d[1])
                if q in c.p and q not in P: c.set(*q,R[seam])
    for q,v in P.items(): c.set(*q,v)
def twig(c,a,b,e,R=None):
    P=curve(a,b,e)
    for i,(x,y) in enumerate(P):
        c.set(x,y,WO[2])
        if i<len(P)*.55: c.set(x,y+1,WO[1])
def limb(c,a,b,e,w0,w1,R,twist=0):                  # round wood: light above left, dark below, winding grain
    P={}; L=list(bez(a,b,e))
    for i,(t,x,y) in enumerate(L):
        x1,y1=L[max(i-5,0)][1:]; x2,y2=L[min(i+5,len(L)-1)][1:]; d=math.hypot(x2-x1,y2-y1) or 1
        nx,ny=-(y2-y1)/d,(x2-x1)/d
        if nx+ny*1.3<0: nx,ny=-nx,-ny
        w=w0+(w1-w0)*t
        for j in range(-10,11):
            o=j/10; q=(round(x+nx*o*w/2),round(y+ny*o*w/2))
            if q not in P or abs(P[q][0])>abs(o): P[q]=(o,w,t)
    for q in P:
        for d in((1,0),(0,1)):
            z=(q[0]+d[0],q[1]+d[1])
            if z in c.p and z not in P: c.set(*z,R[0])
    for q,(o,w,t) in P.items():
        g=3 if o<-.35 else 2 if o<.35 else 1
        if w<1.7: g=2
        elif w>2.6 and twist and math.sin(t*twist+o*2.2)>.72: g-=1
        if w>3.4 and o<-.72: g=4
        c.set(*q,R[max(0,g)])
def strap(c,a,b,e,w,R,k=2,edge=0,full=.6):          # fat leaf, widest late, light above left
    P={}; L=list(bez(a,b,e))
    for i,(t,x,y) in enumerate(L):
        x1,y1=L[max(i-4,0)][1:]; x2,y2=L[min(i+4,len(L)-1)][1:]; d=math.hypot(x2-x1,y2-y1) or 1; nx,ny=-(y2-y1)/d,(x2-x1)/d
        if nx+ny<0: nx,ny=-nx,-ny
        W=w*(.55+.45*min(1,t/full)) if t<full else w*(1-((t-full)/(1-full))**3*.6)
        for j in range(-8,9): P.setdefault((round(x+nx*j/16*W),round(y+ny*j/16*W)),(j/8,t))
    if edge is not None:
        for q in P:
            for d in((1,0),(0,1),(-1,0)):
                z=(q[0]+d[0],q[1]+d[1])
                if z in c.p and z not in P: c.set(*z,R[edge])
    for q,(v,t) in P.items(): c.set(*q,R[max(0,min(5,k+(1 if v<-.2 else 0 if v<.45 else -1)-(t<.15)))])
# ------------------------------------------------------------- sea purslane
BD=[['..44.','.4433','33322','.221.'],['.44..','4333.','23332','..11.'],['344.','2333','.221'],['44.','332']]
STAR3=['p.p','pwp','.p.']; 
def pearl(c,x,y,s=0,t=0,f=False): stamp(c,x,y,BD[s],FA,t,f,seam=0)
def strings(c,A,r,step=4,small=.75):                 # red stems with fat leaves in pairs
    Q=[]
    for a in A:
        p=[]
        for i in range(0,len(a)-2,2): p+=curve(a[i],a[i+1],a[i+2])
        for i,(x,y) in enumerate(p): c.set(x,y,RD[1] if i%5 else RD[2])
        for n,i in enumerate(range(2,len(p),step)):
            x,y=p[i]
            if i>len(p)*small: Q.append((x-1,y-1,3,1,False))
            else:
                up=n%2; Q.append((x-2+r.choice((-1,0,1)),y-3 if up else y,r.choice((0,1,2)),1 if up else 0,bool(n%3==0)))
        x,y=p[-1]; Q.append((x-1,y-1,3,1,False))
    for q in sorted(Q,key=lambda q:q[1]): pearl(c,*q)
def sea_purslane_a():                 # flat fan out of a crack: longer than deep, stems show at the rim
    c=C(42,15); r=random.Random(3)
    A=[[(20,4),(11,1),(2,4)],[(20,4),(10,6),(3,10)],[(20,5),(15,9),(11,12)],[(20,5),(21,9),(22,12)],[(20,5),(28,8),(32,12)],[(20,4),(31,5),(39,9)],[(20,4),(30,1),(38,3)]]
    strings(c,A,r); 
    for x,y in[(8,1),(15,6),(26,2),(31,8),(21,9)]: c.art(x,y,STAR3,PK)
    return c,[]
def sea_purslane_b():                 # the pour: a thick lip of leaves on top, strings of uneven length run down from it
    c=C(36,27); r=random.Random(5)
    A=[[(8,4),(5,8),(5,13),(5,18),(2,24)],[(12,4),(10,9),(10,14),(10,16),(8,18)],[(16,4),(15,10),(16,15),(17,20),(15,24)],[(21,4),(22,8),(22,11),(22,13),(23,15)],[(26,4),(28,9),(28,13),(28,17),(31,21)]]
    strings(c,A,r,3,.86)
    for y,xs in((0,(5,10,15,20,25)),(3,(2,7,12,17,22,27)),(6,(5,14,24))):
        for i,x in enumerate(xs): pearl(c,x+(i%2),y+(i*7%3==1),i%3,1 if y==0 else 0,i%2)
    for x,y in[(8,1),(24,2),(15,6),(3,12),(14,16),(27,12)]: c.art(x,y,STAR3,PK)
    return c,[]
RS=['....33.33....','..234404432..','.r230444032r.','r234405404432r'[:6]+'04432r'[-7:],'.12304540321.','r12330403321r','..122303221..','...r12021r...']
RS[3]='r234405044 32r'.replace(' ','')
RM=['...3.3...','.2340432.','r23454032','.1230321r','r12303221','..r121r..']
RT=['..3.3..','.34043.','r24542r','.12321.','..r.r..']
def sea_purslane_c():                 # stone roses: leaf rosettes in a crack, short yellow flower sprays
    c=C(40,18); K={str(i):SI[i] for i in range(6)}; K['r']=RD[2]
    def put(x,y,rows,k=0):
        P={(x+i,y+j) for j,r in enumerate(rows) for i,ch in enumerate(r) if ch!='.'}
        for a,b in P:
            for d in((1,0),(0,1),(-1,0),(0,-1)):
                if (a+d[0],b+d[1]) in c.p and (a+d[0],b+d[1]) not in P: c.set(a+d[0],b+d[1],SI[0])
        c.art(x,y,rows,K)
    for x,y in curve((8,9),(9,4),(12,2)): c.set(x,y,RD[2])
    put(14,1,RT); put(0,5,RS); put(19,4,RM); put(12,7,RM); put(29,6,RT); put(24,10,RM); put(9,12,RT); put(33,11,RT)
    for x,y in[(10,0),(13,1),(8,1)]: c.art(x,y,['.l.','lyd','.d.'],YL)
    return c,[(2,34,16)]
def sea_purslane_2():
    c=C(27,12); strings(c,[[(13,3),(7,1),(2,4)],[(13,3),(9,7),(5,9)],[(13,4),(15,7),(16,10)],[(13,3),(20,4),(24,7)],[(13,3),(19,0),(23,2)]],random.Random(2))
    for x,y in[(6,1),(17,5),(11,7)]: c.art(x,y,STAR3,PK)
    return c,[]
def sea_purslane_3():
    c=C(16,9); strings(c,[[(7,3),(4,2),(2,4)],[(7,3),(7,5),(8,7)],[(7,3),(11,3),(13,5)]],random.Random(7),3); c.art(5,1,STAR3,PK); return c,[]
# ------------------------------------------------------------- glasswort: jointed blunt fingers, tips darker than the green
def finger(c,x,y,h,wine=3,back=0,w=2,lean=0,R=FA,T=RD):
    P={}
    for i in range(h):
        X=x+round(lean*i/max(1,h)); top=i>=h-wine
        for d in range(w):
            L=(3 if d==0 else 2 if d<w-1 or w<3 else 1)-back
            if i%3==2: L-=1                              # joint
            P[X+d,y-i]=T[max(0,(2 if d==0 else 1)-back-(i%3==2))] if top else R[max(0,L)]
    for q in P:                                          # dark gap to the finger behind
        for d in((1,0),(-1,0)):
            z=(q[0]+d[0],q[1])
            if z in c.p and z not in P: c.set(*z,R[0])
    for q,v in P.items(): c.set(*q,v)
def candle(c,x,y,h,arms,back=0,wine=3,**k):
    for dx,at,ah in arms:                                # arm: step out, then up
        s=1 if dx>0 else -1
        for i in range(1,abs(dx)+1): c.set(x+(1 if s>0 else 0)+s*i,y-at,(k.get('R') or FA)[1])
        finger(c,x+dx+(1 if s>0 else -1)*0,y-at-1,ah,min(wine,ah-1),back,**k)
    finger(c,x,y,h,wine,back,**k)
GWK={'4':FA[4],'3':FA[3],'2':FA[2],'1':FA[1],'R':RD[1],'r':RD[0]}; GWB={'4':FA[2],'3':FA[2],'2':FA[1],'1':FA[0],'R':RD[0],'r':RD[0]}
G1=['....Rr...','....Rr.Rr','.Rr.Rr.Rr','.Rr.42.42','.42.32.32','.32.21.21','.21.42421','..424211.','...321...','...32....']
G2=['..Rr....','..Rr.Rr.','Rr42.Rr.','Rr32.42.','4221.32.','3242421.','.2132...','..32....']
G3=['.Rr..','.RrRr','Rr2Rr','42142','32421','.232.','.32..']
def glasswort_a():                    # little candelabra trees with sand between the fingers
    c=C(32,14)
    for x,y,g,f in[(5,2,G3,0),(15,0,G1,1),(24,2,G3,1)]: c.art(x,y,g,GWB,bool(f))
    for x,y,g,f in[(0,5,G2,1),(9,2,G1,0),(19,4,G2,0),(26,6,G3,0)]: c.art(x,y,g,GWK,bool(f))
    return c,[(1,28,12)]
def glasswort_b():                    # organ pipes: few, thick and tall, wine red over half their height
    c=C(26,17); y=15
    for x,h in[(6,11),(12,14),(17,10)]: finger(c,x,y-2,h,6,1,3)
    for x,h in[(2,7),(8,10),(14,11),(20,8)]: finger(c,x,y,h,5,0,3)
    finger(c,5,y+1,4,2,0,3); finger(c,18,y+1,5,2,0,3)
    return c,[(2,24,15)]
def glasswort_c():                    # golden garland: one bent row of short fat fingers that follows the rim of a pool
    c=C(37,17); r=random.Random(3); Q=[]
    for i in range(13):
        u=(i-6)/6; Q.append((round(17.5+u*16),round(14-6*u*u),(6,4,5,7,4,6,5,7,4,6,5,4,5)[i]))
    for x,y,h in sorted(Q,key=lambda q:q[1]):
        finger(c,x,y,h,2 if h>4 else 1,0,2,0,GO,RD)
        for d in(-1,2):
            if (x+d,y) not in c.p: c.set(x+d,y,GO[1])
    return c,[(8,28,14)]
def glasswort_2():
    c=C(18,12); y=10
    for x,h in[(4,7),(10,8)]: finger(c,x,y-2,h,3,1)
    c.p.clear(); c.art(9,1,G2,GWB); c.art(0,4,G3,GWK); c.art(4,1,G1,GWK); c.art(12,4,G3,GWK,True); return c,[(1,16,10)]
def glasswort_3():
    c=C(10,9); c.art(1,0,G2,GWK); return c,[(1,8,7)]
# ------------------------------------------------------------- buttonwood
LV=[['..34','3432','.11.'],['.33.','3422','.11.'],['.344','2332','11..']]
def tuftle(c,x,y,rx,ry,seed,R=SI,t=0,n=1.0):          # one round clump: leaves like tiles, light upper left, dark lower right
    r=random.Random(seed); Q=[]
    for j in range(-ry,ry+1,2):
        for i in range(-rx,rx+1,4):
            X=i+(2 if (j//2)%2 else 0)+r.choice((0,0,1))
            if (X/(rx+.5))**2+(j/(ry+.5))**2<=1.05: v=-X/rx*.7-j/ry; Q.append((x+X,y+j,1 if v>.5 else -1 if v<-.55 else 0))
    for X,Y,k in Q:
        for a in range(4):
            for b in range(3): c.set(X+a-2,Y+b-1,R[0 if Y>y else 1])
    for X,Y,k in Q: stamp(c,X-2,Y-1,LV[r.choice((0,0,1,1,2))],R,k+t,r.random()<.3,seam=0 if k<0 else 1)
def buttonwood_a():                   # pushed over by the wind: bare trunk left, all leaves on the lee side
    c=C(47,24)
    twig(c,(26,13),(33,17),(40,15)); tuftle(c,37,15,5,2,3,t=-1)
    for a in[((8,20),(4,22),(0,22)),((8,21),(12,22),(16,21))]: twig(c,*a)
    limb(c,(6,21),(9,13),(17,15),5,3.6,WO,26); limb(c,(16,15),(23,17),(30,9),3.6,2,WO,20)
    twig(c,(10,16),(9,11),(3,9)); twig(c,(7,11),(6,8),(7,6)); twig(c,(18,14),(20,8),(15,4)); twig(c,(17,6),(13,6),(11,8)); twig(c,(24,13),(25,8),(31,6))
    tuftle(c,30,6,7,4,1); tuftle(c,39,9,5,3,2); return c,[(2,22,22)]
def buttonwood_b():                   # the arch: it fell over, touched the ground and grew on
    c=C(49,27)
    for a in[((7,22),(4,25),(0,25)),((8,23),(12,25),(15,24)),((36,22),(33,25),(30,25)),((37,22),(40,25),(44,24))]: twig(c,*a)
    limb(c,(7,24),(6,8),(20,7),5,4,WO,24); limb(c,(19,7),(34,6),(36,24),4,3,WO,24)
    twig(c,(8,13),(4,12),(3,6)); twig(c,(4,9),(2,8),(1,9)); twig(c,(14,8),(14,4),(9,2)); twig(c,(33,12),(38,11),(43,8))
    tuftle(c,27,6,8,4,4); tuftle(c,40,9,6,3,5); tuftle(c,42,15,3,2,6,t=-1); return c,[(1,15,24),(29,44,24)]
def buttonwood_c():                   # sits on the game's own rock and holds it with its roots
    from PIL import Image
    c=C(44,40); g=Image.open(ROCK).convert('RGBA')
    for y in range(g.height):
        for x in range(g.width):
            p=g.getpixel((x,y))
            if p[3]>200: c.set(x+2,y+14,'%02x%02x%02x'%p[:3])
    limb(c,(20,15),(16,20),(17,27),2.4,1.6,WO); limb(c,(24,15),(25,20),(23,24),2.6,1.6,WO); twig(c,(23,24),(23,28),(26,32)); twig(c,(17,27),(17,30),(14,33)); twig(c,(26,16),(31,17),(33,24)); twig(c,(24,21),(28,23),(28,28))
    limb(c,(22,17),(17,8),(26,6),5,3,WO,22); limb(c,(25,6),(31,6),(35,9),3,1.8,WO); twig(c,(19,10),(15,9),(13,4)); twig(c,(21,8),(21,4),(18,2))
    tuftle(c,30,4,7,3,7); tuftle(c,37,9,4,3,8,t=-1); return c,[(4,41,37)]
def buttonwood_2():
    c=C(33,19)
    for a in[((5,15),(3,17),(0,17)),((6,16),(9,17),(12,16))]: twig(c,*a)
    limb(c,(5,16),(6,10),(14,11),4,2.6,WO,20); limb(c,(13,11),(18,12),(22,7),2.6,1.6,WO); twig(c,(8,11),(6,8),(3,7)); twig(c,(13,10),(14,6),(10,3))
    tuftle(c,20,5,5,3,1); tuftle(c,27,8,4,2,2,t=-1); return c,[(1,16,17)]
# ------------------------------------------------------------- pool weed: hangs down over a wet edge
def ribbon(c,x,y,h,R,k,sway,ph,w=2,fork=False):
    P={}
    for i in range(h):
        X=x+round(sway*math.sin(i*.55+ph)); W=w if i<h-2 else 1
        for d in range(W): P[X+d,y+i]=R[max(0,min(4,k+(1 if d==0 else 0)-(1 if i<2 else 0)))]
    for q in P:
        for d in((1,0),(-1,0)):
            z=(q[0]+d[0],q[1])
            if z in c.p and z not in P: c.set(*z,R[0])
    for q,v in P.items(): c.set(*q,v)
def weed(w,L,seed,bright):
    h=max(q[1] for q in L)+3; c=C(w,h); r=random.Random(seed)
    for i,(x,l) in enumerate(L): ribbon(c,x,1+(i%3==1),l-2,OL,1,1,x)
    for i,(x,l) in enumerate(L): ribbon(c,x+1,0+(i%2),l,LE if i in bright else OL,1 if i in bright else 2,1,i*1.7)
    for x in range(1,L[-1][0]+2,3): stamp(c,x,r.choice((0,0,1)),['.33','222'],OL,r.choice((0,0,1)))
    return c,[]
def pool_weed_a(): return weed(30,[(1,5),(4,8),(7,11),(10,7),(13,9),(16,12),(19,8),(22,10),(25,6)],1,(2,6))
Y1=['..33...','..32...','..33...','.3422..','.32.32.','43..33.','32...32','44..44.','32..32.']
Y2=['.33..','.32..','.33..','3422.','32.32','43.43','32.32']
def pool_weed_b():                    # golden rockweed: forked flat arms, an air bubble at each end
    c=C(37,14)
    for x,y,p,t,f in[(3,0,Y2,-1,0),(10,1,Y1,-1,1),(19,0,Y1,-1,0),(27,1,Y2,-1,1),(0,2,Y2,0,1),(6,1,Y1,0,0),(14,3,Y1,1,1),(22,2,Y1,0,0),(30,0,Y2,0,0)]: stamp(c,x,y,p,GO,t,bool(f))
    for x in range(2,33,4): stamp(c,x,(x//4)%2,['.33.','3222'],GO,0,x%8==2)
    return c,[]
def pool_weed_c():                    # sea lettuce: thin folded sheets that hang from one point, light at the frilled rim
    c=C(34,15)
    for a,b,p,q,t in((9,1,8,8,-1),(26,1,7.5,8,-1),(17,0,8.5,10,0),(5,4,5,7.5,0),(29,5,4.6,6.5,0),(13,6,6,8,1),(23,6,5.5,8.4,0)):
        P={}
        for y in range(15):
            for x in range(34):
                dx,dy=(x-a)/p,(y-b)/q
                if dy<-.12: continue
                R=math.hypot(dx,dy); th=math.atan2(dy,dx); lim=.86+.14*math.sin(th*9+a)
                if R<lim: v=math.sin(th*9+a+.6); P[x,y]=4 if R>lim-.2 else 3 if v>.35 else 2 if v>-.5 else 1
        for (x,y) in P:
            for d in((1,0),(0,1),(-1,0)):
                z=(x+d[0],y+d[1])
                if z in c.p and z not in P: c.set(*z,LE[0])
        for z,k in P.items(): c.set(*z,LE[max(0,min(4,k+(t if k<4 else min(t,0))))])
    return c,[]
def pool_weed_2(): return weed(20,[(1,5),(4,8),(7,6),(10,9),(13,7),(16,4)],3,(3,))
def pool_weed_3(): return weed(12,[(1,4),(4,7),(7,5)],4,(1,))
# ------------------------------------------------------------- extras
DAY=['.l.l.y.','lylylyy','.ybbyy.','lyybyyd','.d.y.d.']; DAS=['l.y.l','lybyy','.dyd.']
UL=[['.4.','43.','432','32.','.1.'],['44.','432','.32','.21'],['.44','432','32.','21.']]
def oxbush(c,L,F):
    for x,y,k,t in sorted(L,key=lambda q:q[1]): stamp(c,x,y,UL[k],SI,t,seam=0)
    for x,y,p in F: c.art(x,y,p,YL)
def sea_oxeye():                      # small silver bush, upright spoon leaves, yellow daisies on top
    c=C(28,18)
    L=[(6,5,0,-1),(10,3,0,-1),(14,4,0,-1),(18,4,0,-1),(21,6,2,-1),(3,7,1,-1),(1,10,1,0),(5,9,1,0),(8,7,0,0),(12,7,0,0),(16,7,0,0),(20,9,2,-1),(24,10,2,-1),(4,12,1,1),(7,12,0,0),(11,11,0,1),(14,12,0,0),(18,12,2,0),(22,13,2,-1)]
    oxbush(c,L,[(2,2,DAY),(11,0,DAY),(19,2,DAY),(9,8,DAS)]); return c,[(2,25,16)]
def sea_oxeye_2():
    c=C(19,14); oxbush(c,[(4,4,0,-1),(8,3,0,-1),(12,4,0,-1),(1,6,1,0),(5,7,0,0),(9,6,0,0),(13,7,2,-1),(3,9,1,1),(7,9,0,0),(11,9,2,0)],[(1,1,DAY),(10,2,DAS)]); return c,[(2,16,12)]
def crab_star():                      # little sand balls laid in rays round a crab hole; sand coloured, no plant
    c=C(48,32); r=random.Random(4); A=['8a6a34','b48d45','f2dc9c']
    for k in range(16):
        a=k/16*6.283+.2
        if 1.2<a<1.9: continue                         # the crab's own path stays free
        for n in range(k%2*2,r.choice((4,5,5,6))):
            R0=6+n*3.5; q=a+n*.05; x,y=round(23+R0*math.cos(q)),round(15+R0*.66*math.sin(q))
            c.set(x,y,A[2]); c.set(x+1,y,A[1]); c.set(x,y+1,A[0]); c.set(x+1,y+1,A[0])
            if n>2: c.set(x+2,y+1,A[0])
    c.art(20,13,['.aaaaa.','a00000b','a00000b','.bb0bb.'],{'a':'8f6d33','0':'33251a','b':'f0d995'}); return c,[]
ALL='sea_purslane_a sea_purslane_b sea_purslane_c glasswort_a glasswort_b glasswort_c buttonwood_a buttonwood_b buttonwood_c pool_weed_a pool_weed_b pool_weed_c sea_oxeye crab_star sea_purslane_2 sea_purslane_3 glasswort_2 glasswort_3 buttonwood_2 pool_weed_2 pool_weed_3 sea_oxeye_2'.split()
if __name__=='__main__':
    for n in sys.argv[1:] or ALL: c,sh=globals()[n](); c.save(n,sh)
