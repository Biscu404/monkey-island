import sys,os,math,random
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode=True
from kit import C,curve
MO=['38543f','527152','74946b','9db98b','c5d6ae','e7efd6']     # frosted cushion
GR=['28452c','3c6335','558040','769f52','9cbd6c','c8da94']     # fresh green
RE=['47262b','693533','8b4a40','a76351','c08469','d8a888']     # red moss
CA=['22433e','325e50','4a7c66','6b9c80','97bd9c','d2e2c0']     # blue-green cactus
JU=['1d362e','2a4c3b','3d6447','577e52','7c9b62','a3b97c']     # juniper
SV=['4b5856','6d7d79','94a49b','bac8ba','dde5d3','f5f6e8']     # silver
WO=['3a3029','57483b','7a6753','a08d74','c2b094']
SN=['5f5f57','7d7c70','9b9a8c','b9b8a8']                      # small stones
YL={'y':'edc64a','l':'ffe795','d':'b98727','b':'70491f','w':'f6f4e6','v':'cdd3c6','p':'d9a0b4','q':'a9657f'}
def nz(x,y,s,k):
    def r(i,j): return math.modf(abs(math.sin(i*127.1+j*311.7+k*74.7)*43758.5453))[0]
    x,y=x/s,y/s; i,j=math.floor(x),math.floor(y); f,g=x-i,y-j; f=f*f*(3-2*f); g=g*g*(3-2*g)
    return (r(i,j)*(1-f)+r(i+1,j)*f)*(1-g)+(r(i,j+1)*(1-f)+r(i+1,j+1)*f)*g
def stamp(c,x,y,rows,R,t=0,flip=False,seam=0):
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
def layer(c,P,edge):                       # put a finished piece on top, with a dark seam where it covers another
    for (a,b) in P:
        for d in((1,0),(0,1),(-1,0),(0,-1)):
            q=(a+d[0],b+d[1])
            if q in c.p and q not in P: c.set(*q,edge)
    for q,v in P.items(): c.set(*q,v)
def bez(a,b,e,n=260):
    for i in range(n+1):
        t=i/n;u=1-t; yield t,u*u*a[0]+2*u*t*b[0]+t*t*e[0],u*u*a[1]+2*u*t*b[1]+t*t*e[1]
def limb(c,a,b,e,w0,w1,R,k=2,twist=0,edge=0):
    P={}; L=list(bez(a,b,e))
    for i,(t,x,y) in enumerate(L):
        x1,y1=L[max(i-5,0)][1:]; x2,y2=L[min(i+5,len(L)-1)][1:]; d=math.hypot(x2-x1,y2-y1) or 1; nx,ny=-(y2-y1)/d,(x2-x1)/d
        if nx+ny*1.3<0: nx,ny=-nx,-ny
        w=w0+(w1-w0)*t
        for j in range(-10,11):
            o=j/10; q=(round(x+nx*o*w/2),round(y+ny*o*w/2))
            if q not in P or abs(P[q][0])>abs(o): P[q]=(o,w,t)
    O={}
    for q,(o,w,t) in P.items():
        g=k+1 if o<-.35 else k if o<.4 else k-1
        if w<1.7: g=k
        elif twist and math.sin(t*twist+o*2.2)>.72: g-=1
        O[q]=R[max(0,min(len(R)-1,g))]
    layer(c,O,R[edge])
def dome(c,x,y,rx,h,R,tex=0,t=0,frost=0,seed=0,wob=.08):       # half ball standing on row y, lit from the upper left
    P={}; fl=max(1,h*.28)
    for j in range(-h-1,int(fl)+2):
        for i in range(-rx-1,rx+2):
            yy=j/h if j<0 else j/fl; a=math.atan2(yy,i/rx if rx else 0); r=math.hypot(i/(rx+.35),yy if j<0 else yy*.9)
            if r>1+wob*math.sin(a*3+seed)+wob*.6*math.sin(a*5+seed*2): continue
            u,v=i/(rx+.5),(j+h*.36)/(h*.68); z=math.sqrt(max(0,1-u*u-v*v)); L=.2-.42*u-.5*v+.62*z+(nz(i+50,j+50,2.2,seed)-.5)*tex
            if frost and v<-.25 and u<.45: L+=frost
            k=max(0,min(5,int(L*4.4)+t)); P[round(x+i),round(y+j)]=R[k]
    layer(c,P,R[0]); return P
# ------------------------------------------------------------- mats of tiny leaves
TU=[['.4.','332','.1.'],['43.','.32','11.'],['.34','233','.11']]
def mat(c,inside,tone,seed,R=RE,alt=None,step=(3,2)):
    r=random.Random(seed); Q=[]
    for j in range(0,c.h//step[1]+1):
        for i in range(0,c.w//step[0]+1):
            x,y=i*step[0]+(j%2)*(step[0]//2+1)+r.choice((0,0,1)),j*step[1]
            if inside(x+1,y+1): Q.append((x,y))
    S=set()
    for x,y in Q:                                              # the dark thickness underneath
        for a in range(3):
            for b in range(3): c.set(x+a,y+b,(alt if alt and tone(x,y)[1] else R)[0])
    for x,y in Q:
        t,g=tone(x,y); stamp(c,x,y-0,TU[r.choice((0,0,1,2))],alt if g and alt else R,t,r.random()<.4,seam=None)
def blobs(L,n,s,seed): return lambda x,y: max(1-((x-a)/p)**2-((y-b)/q)**2 for a,b,p,q in L)+(nz(x,y,s,seed)-.5)*n>0
def felt(c,inside,size,seed,pick,flat=.5):    # soft lumps pressed together, each lit from the upper left; pick(x,y) gives the colours
    r=random.Random(seed); pts=[(i*size+r.uniform(-.42,.42)*size+(j%2)*size/2,j*size*.72+r.uniform(-.3,.3)*size) for j in range(-1,int(c.h/size/.72)+2) for i in range(-1,int(c.w/size)+2)]
    M={}
    for y in range(c.h):
        for x in range(c.w):
            if not inside(x,y): continue
            d=sorted((math.hypot(x-a,(y-b)*1.3),a,b) for a,b in pts); q=d[0]
            M[x,y]=(q,d[1][0]-q[0])
    for (x,y),((d,a,b),gap) in M.items():
        R,t=pick(a,b); u,v=(x-a)/size,(y-b)/size; k=2-(u*1.5+v*2.2)*1.25+t
        if gap<.75 and v>0: k-=.9
        k=round(k); 
        if (x,y+1) not in M: k=0
        elif (x+1,y) not in M or (x,y+2) not in M: k=min(k,1)
        elif (x,y-1) not in M: k=max(k,3)
        c.set(x,y,R[max(0,min(4 if flat else 5,k))])
WF=['.w.','wyw','.v.']; W1=['ww','v.']
def red_moss(c,L,seed,fl):
    f=blobs(L,.8,4,seed); val=lambda x,y:max(1-((x-a)/p)**2-((y-b)/q)**2 for a,b,p,q in L)
    felt(c,f,4.6,seed,lambda x,y:((GR if val(x,y)<.4 and nz(x,y,8,seed+9)>.45 else RE),(nz(x,y,9,seed+3)-.5)*1.6))
    for x,y in fl: c.set(x,y,YL['l']); c.set(x,y+1,GR[3])
def red_moss_a(s=1):          # ragged mat: green where it is young, red where it is old
    if s==1: c=C(48,24); red_moss(c,[(14,9,12,6),(27,13,13,7),(38,8,8,4.5),(8,16,6,3)],3,[])
    if s==2: c=C(30,16); red_moss(c,[(9,7,8,5),(19,9,9,5)],5,[])
    if s==3: c=C(17,10); red_moss(c,[(7,4.5,6.5,3.6)],8,[])
    return c,[]
def red_moss_b(s=1):          # rings: it grows outward and leaves grey gravel behind in the middle
    A=[(17,12,16,10.5),(37,14,12,8)] if s==1 else [(12,8,11.5,7)]; c=C(52,26) if s==1 else C(27,18); sd=11 if s==1 else 21
    def f(x,y):
        o=False
        for a,b,p,q in A:
            r=math.hypot((x-a)/p,(y-b)/q); th=math.atan2(y-b,x-a); w=.44+.13*math.sin(th*2+a)+.1*math.sin(th*5+a)+(nz(x,y,3,sd+5)-.5)*.3
            if 1-w-.12<r<.93+.07*math.sin(th*4+a)+(nz(x,y,4,sd+6)-.5)*.22 and not(.9<th<1.35 and a<20): o=True
        return o
    felt(c,f,4.2,sd,lambda x,y:((GR if nz(x,y,8,sd+2)>.55 else RE),(nz(x,y,6,sd)-.5)*1.4))
    r=random.Random(sd)
    for a,b,p,q in A:
        for _ in range(5 if s==1 else 3):
            x,y=a+r.uniform(-.38,.38)*p,b+r.uniform(-.35,.35)*q
            if not any(c.get(round(x)+i,round(y)+j) for i in(-1,0,1,2) for j in(-1,0,1)): c.art(round(x),round(y),['ab','.c'] if r.random()<.5 else ['bc'],{'a':MO[4],'b':MO[3],'c':MO[2]})
    return c,[]
# ------------------------------------------------------------- rock daisy
DA=['.l.','lby','.d.']; DB=['l.l.','.bby','y.d.']; DC=['.ly.','lyby','.dd.']; BU=['l','d']
WA=['.w.','wbw','vwv']; WB=['w.w.','wyyw','.vv.']
LF=[['.44','433','32.','1..'],['44.','334','.23','..1'],['.4.','.43','.32','.1.'],['443.','.332'],['.344','233.']]
def daisy_a(s=1):             # leafy cushion, a few short flowers
    if s==1: c=C(25,14); L=[(5,4,0),(9,3,2),(13,3,2),(17,4,1),(2,6,4),(7,6,0),(11,5,2),(15,6,1),(19,7,3),(1,9,4),(5,8,4),(9,8,0),(13,8,1),(17,9,3),(4,10,4),(11,10,2),(15,10,3)]; F=[(4,1,DC),(14,0,DB),(19,4,DA),(9,5,DA)]; w=(1,22,12)
    else: c=C(15,10); L=[(3,3,0),(7,2,2),(10,4,1),(1,5,4),(5,5,0),(8,6,3),(4,7,4)]; F=[(3,0,DB),(9,2,DA)]; w=(1,12,8)
    for x,y,k in L: stamp(c,x,y,LF[k],GR,-1 if y<5 else 0,seam=0)
    for x,y,p in F: c.art(x,y,p,YL)
    return c,[w]
def daisy_b(s=1):             # loose: thin stems lean out of the shade towards the light
    c=C(27,16) if s==1 else C(16,13); b=(17,13) if s==1 else (10,10)
    E=[((14,6),(5,5)),((15,4),(11,2)),((18,5),(17,1)),((20,7),(23,5)),((12,9),(8,9))] if s==1 else [((8,6),(3,4)),((10,3),(8,1)),((12,6),(13,3))]
    for i,(m,e) in enumerate(E): c.curve(b,m,e,GR[1],GR[3],.5)
    for dx,k in((-7,4),(-4,4),(-3,0),(0,2),(2,1),(4,3)) if s==1 else((-5,4),(-2,0),(1,1)): stamp(c,b[0]+dx,b[1]-3+(abs(dx)>3),LF[k],GR,0,seam=0)
    for (m,e),p in zip(E,[DB,DA,DC,DA,BU]): c.art(e[0]-1,e[1]-1,p,YL)
    return c,[(b[0]-8,b[0]+7,b[1]+1)] if s==1 else [(b[0]-5,b[0]+5,b[1]+1)]
def daisy_c(s=1):             # hangs out of a crack: leaf tufts on short runners down the stone, white flowers
    c=C(21,21) if s==1 else C(14,13); r=random.Random(4)
    T=[(10,2),(6,4),(14,4),(4,8),(11,7),(16,9),(7,11),(12,13),(5,16)] if s==1 else [(6,2),(3,4),(9,5),(5,8)]
    for a,b in zip(T,T[2:]): c.curve(a,((a[0]+b[0])/2,a[1]+1),b,GR[0])
    for i,(x,y) in enumerate(T): stamp(c,x-3,y-1,['.44..43','3343433','.232321','..1.1..'] if i%2 else ['34.443.','2343332','.12321.','...1...'],GR,0 if i%3 else -1,seam=0)
    for x,y,p in ([(4,2,WA),(13,1,WB),(9,6,WA),(15,8,WA),(4,10,WB),(11,12,WA)] if s==1 else [(5,1,WB),(2,4,WA),(8,6,WA)]): c.art(x,y,p,YL)
    return c,[]
# ------------------------------------------------------------- cushion moss
def moss_a(s=1):              # frosted cushions pressed together like a litter of small stones
    if s==1: c=C(31,14); L=[(9,6,4,5,1),(18,5,5,5,2),(25,8,3,4,3),(13,10,5,5,4),(21,11,4,4,5),(4,10,3,4,6),(28,12,2,2,7)]; w=(1,28,12)
    elif s==2: c=C(20,11); L=[(6,6,4,4,3),(13,6,4,4,2),(9,8,5,4,1),(16,9,2,2,5)]; w=(1,17,9)
    else: c=C(11,8); L=[(4,5,4,4,2),(8,6,2,2,1)]; w=(0,9,6)
    for x,y,rx,h,sd in L: dome(c,x,y,rx,h,MO,.25,0,.3,sd,.03)
    return c,[w]
def moss_b(s=1):              # the green pillow: swells over the ground like dough, bright and hard as wood
    if s==1: c=C(37,20); L=[(12,9,7,6),(21,8,8,7),(29,11,5,5),(6,12,5,5),(15,13,7,6),(25,14,7,6),(10,16,6,5),(19,17,6,5),(32,16,3,3)]; w=(2,33,18)
    else: c=C(22,13); L=[(7,6,5,4),(14,6,5,5),(5,9,4,4),(11,10,6,5),(17,10,3,3)]; w=(1,19,11)
    for i,(x,y,rx,h) in enumerate(L):
        P=dome(c,x,y,rx,h,GR,.2,0,.12,i+1,.04)
        if i%2==0: c.set(x-rx//3,y-h+2,GR[5]); c.set(x-rx//3+1,y-h+2,GR[5])
    return c,[w]
def moss_c(s=1):              # star moss: soft flat green that fills the spaces between small stones
    c=C(46,22) if s==1 else C(26,13); r=random.Random(6 if s==1 else 9)
    f=blobs([(14,9,12,7),(29,12,14,7.5),(38,7,6,4)] if s==1 else [(12,6,11,5.4)],1.0,6,6 if s==1 else 4)
    felt(c,f,3.6,6,lambda x,y:(GR,(nz(x,y,8,31)-.55)*1.6),0)
    for _ in range(26 if s==1 else 10):
        x,y=r.randrange(c.w),r.randrange(c.h)
        if c.get(x,y) and c.get(x,y+2) and c.get(x+1,y): c.set(x,y,GR[5])
    for x,y,k in ([(10,6,0),(20,11,1),(31,9,0),(27,15,2),(37,12,2),(15,13,2),(38,6,2)] if s==1 else [(7,4,0),(15,6,2)]):
        stamp(c,x,y,[['.33.','2332','1221','.00.'],['.333.','23332','12221','.000.'],['.3.','221','.0.']][k],SN,0,seam=None)
    return c,[]
# ------------------------------------------------------------- cactus
PD=['.4443..','4333320','4332321','3323320','3232221','.32210.','..100..']
PE=['.443.','43332','33231','32320','.210.']; PF=['.4443...','433333..','33233320','.3323321','..322210','....100.']; PG=[r[::-1] for r in ['.4443...','433333..','33233320','.3323321','..322210','....100.']]
PG=['....443.','..443332','.4332331','43323320','3233210.','.2100...']
def pads(c,L):
    for x,y,p,t in L:
        stamp(c,x,y,p,CA,t,seam=0); 
        for j,r in enumerate(p):
            for i,ch in enumerate(r):
                if ch in'32' and (i*2+j*3)%5==0 and j%2 and 0<i<len(r)-2: c.set(x+i,y+j,CA[5])
FY=['l.l.','lyyl','.dy.']
def cactus_a(s=1):            # prickly pear: chains of flat pads that creep over the gravel, one flower
    if s==1: c=C(36,18); pads(c,[(8,1,PE,-1),(21,3,PE,-1),(13,4,PD,-1),(4,5,PG,0),(24,7,PF,0),(18,8,PG,0),(9,8,PD,0),(1,10,PE,0),(28,11,PE,0),(14,11,PE,0)]); c.art(9,0,FY,YL); w=(2,33,16)
    elif s==2: c=C(22,14); pads(c,[(11,1,PE,-1),(4,2,PD,-1),(13,6,PF,0),(1,7,PG,0),(8,7,PE,0)]); c.art(12,0,['ly','d.'],YL); w=(1,19,12)
    else: c=C(12,11); pads(c,[(5,1,PE,-1),(1,3,PD,0)]); w=(0,9,9)
    return c,[w]
def ball(c,x,y,rx,h,t=0,fl=1):
    P={}
    for j in range(-h,2+h//5):
        for i in range(-rx,rx+1):
            v=j/h if j<0 else j/(2+h/5); 
            if (i/(rx+.4))**2+v*v>1.02: continue
            half=max(1,(rx+.4)*math.sqrt(max(.02,1-v*v))); th=math.asin(max(-1,min(1,i/half))); rib=round((th+1.57)/3.1416*(rx*1.05)*2)
            k=(3 if i<-rx*.3 else 2 if i<rx*.45 else 1)-(rib%2)+(1 if j<-h*.55 else 0)
            q=CA[max(0,min(4,k+t))]
            if rib%2==0 and j%2==0 and abs(i)<rx: q=CA[5] if i<rx*.4 else CA[4]
            P[x+i,y+j]=q
    layer(c,P,CA[0])
    c.art(x-2,y-h,['.www.','wvwvw'] if rx>3 else ['.ww','vwv'],YL)
    if fl: c.art(x-1,y-h-1,['pp.','qpp'],YL)
def cactus_b(s=1):            # ball cactus: a family of ribbed balls with woolly caps
    if s==1: c=C(33,18); L=[(20,11,6,9,-1,1),(8,12,5,8,0,0),(27,14,4,6,0,0),(15,15,5,7,0,1),(3,15,2,3,0,0),(22,16,2,3,0,0)]; w=(1,30,15)
    else: c=C(16,13); L=[(5,8,4,6,0,1),(11,10,3,4,0,0)]; w=(1,14,10)
    for q in L: ball(c,*q)
    return c,[w]
def snake(c,a,b,e,w=4.4,up=0):
    limb(c,a,b,e,w,w*.95,CA,2); L=list(bez(a,b,e))
    for n,(t,x,y) in enumerate(L):
        if n%22==8: c.set(x,y-1,CA[5]); c.set(x+1,y+1,CA[1])
        elif n%22==19: c.set(x,y+1,CA[4])
def cactus_c(s=1):            # the snake cactus: lies flat, lifts its heads, and creeps on while its tail dies off
    c=C(41,19) if s==1 else C(23,13)
    if s==1: S=[((33,4),(20,1),(12,6)),((38,13),(29,7),(20,11)),((20,11),(12,16),(5,10)),((12,6),(7,8),(5,3)),((27,16),(20,18),(14,15))]; E=[(5,2),(4,9),(13,14)]
    else: S=[((20,9),(13,4),(8,8)),((8,8),(4,10),(3,4))]; E=[(3,3)]
    for q in S: snake(c,*q)
    for x,y in E: c.art(x-2,y-2,['.44.','4554','3443'],{str(i):CA[i] for i in range(6)})
    for x,y in([(34,3),(35,4),(39,12),(39,13)] if s==1 else [(21,8),(21,9)]): c.set(x,y,WO[3]); c.set(x+1,y+1,WO[2])
    return c,[]
# ------------------------------------------------------------- creeping juniper
SP=[['...44','.4433','43322','.2211','..1..'],['44...','3344.','22334','1122.','..1..'],['.4.4.','43433','33322','.221.']]
def sprays(c,L,seed):
    r=random.Random(seed)
    for x,y,k,t in sorted(L,key=lambda q:q[1]): stamp(c,x,y,SP[k],JU,t,seam=0)
def juniper_top():            # its root sits in a crack, the branches lie over the top and hang down the shady side
    c=C(36,22); limb(c,(9,8),(12,4),(20,5),3,1.6,WO,2,14); limb(c,(19,5),(26,5),(31,12),1.8,1.2,WO,1); limb(c,(9,8),(6,6),(3,8),1.6,1.2,WO,1)
    sprays(c,[(13,1,0,-1),(17,0,2,0),(21,1,2,0),(25,3,1,0),(15,4,2,0),(20,4,0,-1),(23,6,1,0),(28,6,1,-1),(26,9,0,0),(30,10,1,0),(27,13,2,0),(31,14,0,-1),(29,17,2,0),(1,6,0,-1),(0,8,2,0)],1); return c,[]
def juniper_gap():            # low fan out of a gap at the foot
    c=C(33,14); limb(c,(16,10),(10,6),(4,7),2,1.2,WO); limb(c,(16,10),(22,6),(28,8),2,1.2,WO)
    sprays(c,[(9,1,0,-1),(14,0,2,-1),(18,1,1,-1),(5,3,0,0),(11,3,2,0),(16,3,2,0),(21,3,1,0),(25,5,1,0),(1,6,0,0),(6,6,2,0),(20,7,2,0),(12,7,0,0),(26,8,2,0),(16,8,1,0)],2); return c,[(2,30,12)]
# ------------------------------------------------------------- silver sword
def rosette(c,x,y,rx,h,back=0):
    B=[(math.pi*(.97-.94*i/12),1,1) for i in range(13)]+[(math.pi*(.93-.86*i/8),.74,0) for i in range(9)]+[(math.pi*(.8-.6*i/3),.42,0) for i in range(4)]
    for n,(a,l,far) in enumerate(B):
        u,v=math.cos(a)*l,math.sin(a)*l; e=(x+u*rx,y-v*h-1.5*l); P=curve((x+u*2,y),(x+u*rx*.8,y-v*h*.55),e); O={}
        for m,(p,q) in enumerate(P):
            t=m/len(P); k=(1 if far else 2)+(t>.35)+(t>.75)-(u>.3)+(n%2==0 and t>.5); O[p,q]=SV[max(1,min(5,k))]
            if t<.72: O[p+(1 if abs(v)>abs(u) else 0),q+(0 if abs(v)>abs(u) else 1)]=SV[max(0,k-2)]
        for q,vv in O.items(): c.set(*q,vv)
def silver_sword():           # one per field: silver ball of leaves, once in its life it sends up a tall stalk
    c=C(27,43); rosette(c,13,38,11,11)
    r=random.Random(5)
    for y in range(4,33):
        w=1+min(3,(y-2)//6)
        for x in range(-w,w+1): c.set(13+x,y,['4d3140','6b4553','4a5a4c'][0 if x>w*.4 else 1 if (x+y)%3 else 2])
    H=[]
    for y in range(3,32,3):
        w=1+min(3,(y-2)//6)
        for s in((-1,1) if (y//3)%2 else (-1,0,1)): H.append((13+s*(w+.4)-1,y+(1 if s else 0),s))
    for x,y,s in H: c.art(round(x),y,['.a.','abb','.c.'] if s<=0 else ['ab.','bbc','.c.'],{'a':'d2a3ad','b':'96616f','c':'5b3a4a'})
    c.set(13,2,'b98892'); c.set(13,1,SV[3]); c.set(12,3,SV[4])
    for u in(-7,-4,-2,2,5,7): c.curve((13+u*.2,37),(13+u*.7,32),(13+u,29+abs(u)//2),SV[2],SV[4 if u<0 else 3])
    return c,[(3,23,38)]
def silver_young():
    c=C(19,14); rosette(c,9,10,8,8); return c,[(2,16,10)]
SETS={'red_moss_a':3,'red_moss_b':2,'daisy_a':2,'daisy_b':2,'daisy_c':2,'moss_a':3,'moss_b':2,'moss_c':2,'cactus_a':3,'cactus_b':2,'cactus_c':2}
def names():
    for k,n in SETS.items():
        for s in range(1,n+1): yield (k if s==1 else f'{k}{s}'),(lambda k=k,s=s:globals()[k](s))
    for k in('juniper_top','juniper_gap','silver_sword','silver_young'): yield k,globals()[k]
if __name__=='__main__':
    for n,f in names(): c,sh=f(); c.save(n,sh)
    print(','.join(n for n,_ in names()))
