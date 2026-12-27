import sys,os,math,random
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode=True
from kit import C,curve
RG=['444527','666a34','917c3a','87492d','a55c35','c68a50','e6c084']      # red grass: green foot, rust top
WG=['414a2a','5d6a36','7c8848','9ba25c','b9b878']                       # leaves of the beard grass
PL=['9d8a5e','c6b588','e3d8b2','f6efd6']                                # plumes
VL=['3f5240','5a7156','7b9272','a0b391','c6d2b2']                       # velvet leaf
EA=['4a2a22','68392b','87503a','a56d4d','c08c66','d8b088']              # termite earth
TW=['5f4628','856437','a98549','ccab6b','e4cd94']                       # tumbleweed
def nz(x,y,s,k):
    r=lambda i,j: math.modf(abs(math.sin(i*127.1+j*311.7+k*74.7)*43758.5453))[0]
    x,y=x/s,y/s; i,j=math.floor(x),math.floor(y); f,g=x-i,y-j; f=f*f*(3-2*f); g=g*g*(3-2*g)
    return (r(i,j)*(1-f)+r(i+1,j)*f)*(1-g)+(r(i,j+1)*(1-f)+r(i+1,j+1)*f)*g
def blade(c,b,m,e,R,k0,k1,w=0):            # one leaf: k0 at the foot, k1 at the tip; w = share of its length that is two pixels wide
    P=curve(b,m,e)
    for i,(x,y) in enumerate(P):
        t=i/max(1,len(P)-1); k=max(0,min(len(R)-1,round(k0+(k1-k0)*t))); 
        if t<w: c.set(x+1,y,R[max(0,k-1)])
        c.set(x,y,R[k])
def tuft(c,cx,y,rx,h,n,seed,R,lo,hi,lean=0,w=.55,sag=.25,spread=.45):
    """a full tussock: short dark blades fill the middle first, then longer light ones on top, so it never falls apart into sticks"""
    r=random.Random(seed)
    q=rx*spread
    for x in range(round(-q)-1,round(q)+2):                     # ragged foot, never a flat slab
        if abs(x)<q*.8 and r.random()<.6: c.set(cx+x,y,R[0])
        if abs(x)<=q or r.random()<.5: c.set(cx+x,y-1,R[0 if x%3 else 1])
    for d in range(3):
        m=n if d else round(n*.8)
        for i in range(m):
            u=(i+.5)/m*2-1+r.uniform(-.1,.1); hh=h*(1-.42*u*u)*(.72,.95,.7)[d]*r.uniform(.86,1.05); bx=cx+u*rx*spread; ex=cx+u*rx*(.85,1,.8)[d]+lean*hh/h
            dk=(-1,0,0)[d]-(1 if u>.45 else 0)
            blade(c,(bx,y-(0 if d<2 else -0)),(bx+(ex-bx)*.35,y-hh*1.05),(ex,y-hh+abs(u)*hh*sag),R,lo+dk,hi+dk+(1 if d==2 and u<.1 else 0),w)
# ------------------------------------------------------------- red grass
def seeds(c,L,R=RG):                       # hanging seed: a small hook, not a dot
    for x,y,s in L: c.set(x,y,R[5]); c.set(x+s,y,R[6]); c.set(x+s,y+1,R[5]); c.set(x+2*s,y+2,R[6])
def red_a(s=1):                            # fountain tussocks that have grown together
    if s==1: c=C(33,14); tuft(c,9,12,9,8.5,9,1,RG,1,5); tuft(c,24,12,8,7.5,8,3,RG,1,5); tuft(c,16,13,8,10,9,2,RG,1,5); seeds(c,[(12,4,-1),(19,3,1),(5,5,-1),(27,5,1)])
    if s==2: c=C(23,12); tuft(c,7,10,7,7.5,8,5,RG,1,5); tuft(c,15,11,7,8.5,8,6,RG,1,5); seeds(c,[(12,3,-1),(18,4,1)])
    if s==3: c=C(14,10); tuft(c,6,9,6,8,7,8,RG,1,5); seeds(c,[(8,2,1)])
    return c
def red_b(s=1):                            # combed by the wind: one long wave
    L=[(5,10,5),(11,11,6),(17,10,7),(23,11,8)] if s==1 else [(5,9,5),(11,10,7)]; c=C(40,14) if s==1 else C(27,13)
    for i,(x,y,sd) in enumerate(L): tuft(c,x,y,5,9-(i%2),8,sd,RG,1,5,lean=8,w=.6,sag=.15,spread=.7)
    seeds(c,[(x+10,y-7,1) for x,y,_ in L[1::2]]); return c
def red_c(s=1):                            # a low carpet: many tiny tufts, no taller than a hand, ragged outline
    c=C(38,17) if s==1 else C(22,12); r=random.Random(4+s); X,Y,rx,ry=(19,10,16,5.4) if s==1 else (11,7,8.5,3.4); L=[]
    for y in range(3,c.h-1,2):
        for x in range(2,c.w-2,4):
            a,b=x+r.randint(-1,1)+(y%4),y+r.choice((0,0,1)); u=((a-X)/rx)**2+((b-Y)/ry)**2
            if u<.8+.45*nz(a,b,5,s): L.append((b,a))
    for b,a in sorted(L):
        k=r.choice((3,4,4,5)); c.set(a-1,b,RG[1]); c.set(a,b,RG[0]); c.set(a+1,b,RG[1])
        c.set(a,b-1,RG[3]); c.set(a+1,b-1,RG[3]); c.set(a-1,b-1,RG[k]); c.set(a,b-2,RG[k]); c.set(a+1,b-2,RG[4]); c.set(a-2,b-2,RG[k])
        if r.random()<.6: c.set(a+r.choice((0,2)),b-3,RG[5])
    return c
# ------------------------------------------------------------- beard grass
def plume(c,x,y,p,flip=False): c.art(x,y,p,{str(i):PL[i] for i in range(4)},flip)
def feather(c,a,m,e,n):                    # a slim plume along the last n steps of a stem: light spine, soft hairs that alternate sides
    P=curve(a,m,e)
    for x,y in P[:-n]:
        c.set(x,y,WG[3])
    Q=P[-n:]; s=1 if e[0]>=a[0] else -1
    for i,(x,y) in enumerate(Q):
        if 0<i<n-1: c.set(x+1,y,PL[1])
        if i%2 and i<n-1: c.set(x-1,y,PL[2]); 
        if i%3==1: c.set(x+2,y-1,PL[1])
    for i,(x,y) in enumerate(Q): c.set(x,y,PL[1] if i==0 else PL[3] if i>n*.35 else PL[2])
def beard_a(s=1):                          # fountain of slim feather plumes
    if s==1: c=C(33,18); tuft(c,16,16,11,8,13,4,WG,0,3,sag=.4); S=[(-13,6,6),(13,7,6),(-9,2.5,7),(10,3,7),(-5,1,7),(5.5,1.5,7),(0,.5,7)]; X,Y=16,15
    if s==2: c=C(22,15); tuft(c,10,13,7,6.5,9,7,WG,0,3,sag=.4); S=[(-8,5,5),(8,4.5,6),(-4,1.5,6),(3,.5,6)]; X,Y=10,12
    if s==3: c=C(14,12); tuft(c,6,10,5,5,6,9,WG,0,3); S=[(-4,3,4),(4,1.5,5)]; X,Y=6,9
    for d,y,n in S: feather(c,(X+d*.25,Y),(X+d*.5,y-1),(X+d,y),n)
    return c
def beard_b(s=1):                          # the real beard: stems arch over and the hair hangs down from them
    if s==1: c=C(33,18); tuft(c,14,16,9,6,11,2,WG,0,3); S=[(12,-9,2,1),(14,11,0,2),(16,15,5,3),(11,-10,7,4)]; Y=15
    else: c=C(21,14); tuft(c,9,12,6,5,8,5,WG,0,3); S=[(8,-6,2,1),(10,9,0,2)]; Y=11
    for x,d,y,sd in S:
        r=random.Random(sd); P=curve((x,Y),(x+d*.25,y-2),(x+d,y+3)); n=len(P)
        for i,(a,b) in enumerate(P):
            if i<n*.42: c.set(a,b,WG[3]); continue
            l=round((2.2+3*math.sin((i/n-.42)/.58*math.pi))*r.uniform(.7,1.15))
            for j in range(1,l+1): c.set(a+(j>2)*(1 if d>0 else -1),b+j,PL[(2 if i%2 else 1) if j<l else 0])
            c.set(a,b,PL[3])
    return c
def beard_c(s=1):                          # feather grass: silver hair that streams over the ground
    c=C(37,14) if s==1 else C(23,11); r=random.Random(3 if s==1 else 6); L=[(5,11),(11,12),(17,11),(22,12)] if s==1 else [(4,9),(10,10)]
    for i,(x,y) in enumerate(L): tuft(c,x,y,4,5,6,i+3,WG,0,3,lean=3,spread=.7)
    for x,y in L:
        for j in range(6 if s==1 else 5):
            u=j-2; h=8.5-abs(u-.3)*1.3; e=(x+9+u*1.7,y-h+3.4); blade(c,(x+u*.7,y-3),(x+2+u,y-h-1.5),e,PL,0 if j%2 else 1,3 if j%2 else 2,0)
    return c
# ------------------------------------------------------------- velvet leaf: broad soft leaves, nearly flat
def leaf(c,x,y,a,l,w,k):
    P={}; ca,sa=math.cos(a),math.sin(a)*.62
    for i in range(41):
        t=i/40; ww=w*math.sin(math.pi*min(1,t*.86+.14))**.7
        for j in range(-8,9):
            v=j/8*ww/2; X=x+ca*l*t-math.sin(a)*v; Y=y+sa*l*t+math.cos(a)*v*.75-math.sin(math.pi*t)*1.1; q=(round(X),round(Y))
            lit=-(-math.sin(a)*v+math.cos(a)*v*1.2); P[q]=k+(1 if lit>.45 else -1 if lit<-.7 else 0) if abs(j)>1 else k+1
    for (a_,b_) in P:
        for d in((1,0),(0,1),(-1,0),(0,-1)):
            q=(a_+d[0],b_+d[1])
            if q in c.p and q not in P: c.set(*q,VL[0])
    for q,v in P.items(): c.set(*q,VL[max(0,min(4,v))])
def velvet(s=1):
    c=C(27,17) if s==1 else C(16,11); x,y,l=(13,9,11.5) if s==1 else (8,6,7); n=9 if s==1 else 7
    for i in sorted(range(n),key=lambda i:math.sin(i*2*math.pi/n+.4)): a=i*2*math.pi/n+.4; leaf(c,x,y,a,l*(.92+.12*math.sin(i*5)),4.6 if s==1 else 3.6,2 if math.cos(a)<.3 else 1)
    for i in range(5 if s==1 else 3): a=i*2*math.pi/(5 if s==1 else 3)+.9; leaf(c,x,y-1,a,l*.5,3,3)
    return c
# ------------------------------------------------------------- termite mounds: solid, earth, no dark outline
def tower(c,cx,by,h,r0,r1,lean,seed,fl=3.2,cap=None):
    P={}
    for y in range(int(by-h)-1,by+3):
        t=(by-y)/h; tt=max(0,min(1,t))
        r=r0+(r1-r0)*tt**.72+(nz(seed*9,y,3.1,seed)-.5)*1.7; r*=1 if tt<.86 else max(.35,(1-tt)/.14*.6+.4); x0=cx+lean*tt+(nz(seed*5,y,4.5,seed+3)-.5)*1.6
        if cap: r,x0=cap(tt,r,x0)
        if t>1.02: continue
        for x in range(math.floor(x0-r),math.ceil(x0+r)+1):
            u=(x-x0)/(r+.3)
            if abs(u)>1: continue
            if y>by+2.4*math.sqrt(max(0,1-u*u))-1: continue
            th=math.asin(max(-1,min(1,u))); f=math.sin(th*fl+seed*1.7+y*.09)
            L=2.75-1.75*u+f*.75+(nz(x,y,2.3,seed)-.5)*1.1+(.7 if tt>.8 else 0)-(1 if t<.06 else 0); P[x,y]=max(0,min(5,round(L)))
    for (a,b) in P:
        for d in((1,0),(-1,0),(0,-1)):
            q=(a+d[0],b+d[1])
            if q in c.p and q not in P: c.set(*q,EA[1])
    for q,v in P.items(): c.set(*q,EA[v])
def foot(c,L,seed=1):
    for i,(x,y,r,h) in enumerate(L): tuft(c,x,y,r,h,5,seed+i,WG,0,3)
def mound_a(s=1):                          # cathedral: fluted towers grown together
    if s==1: c=C(30,34); tower(c,20,27,17,5.5,1.6,2,2); tower(c,8,28,12,5,1.5,-1.5,5); tower(c,14,30,28,7.5,1.7,-.5,1); tower(c,21,31,9,4,1.3,1,7); foot(c,[(3,32,3,4),(26,32,3,4.5)])
    if s==2: c=C(22,24); tower(c,14,19,12,4.5,1.3,1.5,4); tower(c,8,21,18,5.5,1.5,-.5,3); foot(c,[(17,23,3,4)],4)
    if s==3: c=C(13,14); tower(c,6,11,10,4.2,1.4,.8,6); foot(c,[(10,13,2,3)],6)
    return c
def hole(c,x,y,p): c.art(x,y,p,{'0':'2f1a17','1':EA[0],'4':EA[4],'5':EA[5]})
def mound_b(s=1):                          # the old chimney: thick, crooked, with openings
    if s==1:
        c=C(28,34); tower(c,18,30,10,6,2.4,3,3,2.2); tower(c,11,31,28,8,3.2,5,8,2.2); hole(c,14,4,['.555.','40004','10001','.111.']); hole(c,9,17,['.44','400','100','.1.']); hole(c,20,22,['44.','004','01.']); foot(c,[(3,33,3,4)],8)
    else: c=C(18,20); tower(c,8,17,14,5.5,2.6,2.5,9,2.2); hole(c,8,4,['.55.','4004','1001']); foot(c,[(13,19,3,4)],2)
    return c
def toad(c,x,y,w,h):                       # small mound with a rain cap
    tower(c,x,y,h-2,w*.33,w*.27,0,round(x+y),2.4); P={}
    ch=max(3,round(w*.42)); top=y-h
    for j in range(ch+1):
        r=(w/2)*math.sqrt(max(0,1-((ch-1-j)/ch)**2)) if j<ch else w/2-1.2
        for i in range(math.ceil(-r),math.floor(r)+1): 
            u=i/(w/2+.3); L=3.2-1.6*u-(j/ch)*1.5+(nz(x+i,j,2.2,x)-.5)*1.3+(.9 if j==0 else 0); P[x+i,top+j]=0 if j==ch else max(1,min(5,round(L)))
    for (a,b) in P:
        for d in((1,0),(-1,0),(0,-1)):
            q=(a+d[0],b+d[1])
            if q in c.p and q not in P: c.set(*q,EA[0])
    for q,v in P.items(): c.set(*q,EA[v])
def mound_c(s=1):                          # rain-cap mounds: a family of earth mushrooms
    if s==1: c=C(39,27); [toad(c,*q) for q in[(10,14,12,13),(26,17,15,16),(5,22,7,7),(16,24,9,8),(35,23,7,7)]]; foot(c,[(25,25,3,4)],3)
    else: c=C(20,17); [toad(c,*q) for q in[(7,13,11,12),(15,15,7,7)]]; foot(c,[(3,15,2,3)],3)
    return c
# ------------------------------------------------------------- tumbleweed, four turning pictures
def tumble(f=0):
    c=C(15,14); r=random.Random(7); a0=f*math.pi/8
    for n in range(17):
        a=n*2.4+a0*4; R1=6.2; b=a+1.5+r.uniform(-.4,.9); q=lambda a,k:(7+math.cos(a)*R1*k,6.6+math.sin(a)*R1*k*.95)
        A,B=q(a,1),q(b,.98); M=q((a+b)/2,r.choice((1.15,.3,1.2,.1)))
        k=1 if n<6 else 2 if n<11 else 3
        for i,(x,y) in enumerate(curve(A,M,B)):
            l=(-(x-7)-(y-7))/7; c.set(x,y,TW[max(0,min(4,round(k+l*.9)))])
    return c
SETS=dict(red_a=(red_a,3),red_b=(red_b,2),red_c=(red_c,2),beard_a=(beard_a,3),beard_b=(beard_b,2),beard_c=(beard_c,2),velvet=(velvet,2),mound_a=(mound_a,3),mound_b=(mound_b,2),mound_c=(mound_c,2))
def names():
    for k,(f,n) in SETS.items():
        for s in range(1,n+1): yield (k if s==1 else f'{k}{s}'),(lambda f=f,s=s:f(s))
    for i in range(4): yield f'tumble_{i+1}',(lambda i=i:tumble(i))
if __name__=='__main__':
    for n,f in names(): f().save(n)
    print(','.join(n for n,_ in names()))
