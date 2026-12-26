from life import *
from scipy import ndimage as ndi
W,H=150*Z,126*Z
b=bgs('edge',(640-W//2,360-60,640-W//2+W,360-60+H))
T=5.0
def window(a,cx,cy,R0,clear):
    # stepped edge: whole blocks of 3 art pixels, then one broken row of foam blocks
    yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]
    bx=(xx//3)*3+1; by=(yy//3)*3+1
    r=np.hypot(bx-cx,(by-cy)/.64)
    m=r<R0; e=(r>=R0)&(r<R0+3.6)&(((xx//3)+(yy//3))%2==0); e2=(r<R0)&(r>=R0-3.6)&(((xx//3)+(yy//3))%2==0)
    wet=(a[...,2].astype(int)>=a[...,0].astype(int)-12); wet=ndi.binary_opening(ndi.binary_fill_holes(wet),iterations=2)   # only over water, never over sand
    m&=wet; e&=wet; e2&=wet
    a[m]=(a[m]*(1-clear)+np.array((70,132,140))*clear).astype('u1')
    d=(r<R0*.72)|((r<R0*.86)&(((xx//3)+(yy//3))%2==0))
    d&=wet
    a[d]=(a[d]*(1-.45*clear)+np.array((40,98,112))*.45*clear).astype('u1')
    a[e]=(a[e]*.45+np.array((214,238,228))*.55).astype('u1')
    a[e2]=(a[e2]*.6+np.array((150,206,200))*.4).astype('u1')
def frame(i,R1,clear,fish,flee,big,delay,al):
    a=b[i].copy(); t=i/10; cx,cy=75,57+R1*.64
    op=min(1,max(0,(t-delay)/.6)) if t<4.4 else max(0,1-(t-4.4)/.4)
    st=round(op*5)/5; R0=R1*st
    if R0<4: return a
    window(a,cx,cy,R0,clear)
    inn=R0-(12 if not big else 12)          # a whole fish always stays inside this
    for q in range(fish):
        L=4; f=al
        if flee:
            u=((t-delay)/2.6+q*.23)%1; sp=R1-12
            x=cx+(-.62+1.24*u)*sp; y=cy+(((q*37)%7)/6-.5)*sp*.64*.95; ang=math.sin(t*3+q)*.12
            f=al*min(1,u/.18,(1-u)/.18)     # they come up from below and dive before the edge
        else:
            r=(R1-12)*(.95 if q%2 or big else .5); w=2*math.pi/T; th=(q*2*math.pi/fish if big else (q//2)*2*math.pi/max(1,(fish+1)//2)+(q%2)*.5)+w*t
            x=cx+r*math.cos(th); y=cy+r*.64*math.sin(th); ang=th+math.pi/2
        if math.hypot(x-cx,(y-cy)/.64)<=inn+.5: shadow(a,x,y,ang,t,L=L,al=f)
    if big:
        w=2*math.pi/T; th=w*t+2; r=(R1-17)*.12
        x=cx+r*math.cos(th);y=cy+r*.64*math.sin(th)
        if R0>R1*.9: shadow(a,x,y,th+math.pi/2,t*.6,L=9,al=.85)
    return a
spec=[(24,.45,4,0,0,1.6,.5),(33,.6,8,0,0,1.0,.65),(40,.78,5,1,0,.6,.75),(48,.88,9,0,1,.2,.75)]
fr=[[frame(i,*s) for i in range(N)] for s in spec]
sheet(fr,['Level 8: small and murky','Level 12: wider and clearer','Level 16: tired fish swim to better water','Level 20: at once, and big fish show'],2,'Read the water grows with your Fishing level','out/read-the-water.gif')
