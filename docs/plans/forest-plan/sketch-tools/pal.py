import numpy as np, math
from PIL import Image
BAYER=np.array([0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5]).reshape(4,4)
def hx(h): return tuple(int(h[i:i+2],16) for i in(0,2,4))+(255,)
def ramp(s): return [hx(x) for x in s.split()]
def H(x,y,s):
    x=np.asarray(x).astype(np.int64);y=np.asarray(y).astype(np.int64)
    n=(x*374761393+y*668265263+int(s)*1274126177)&0x7fffffff
    n=((n^(n>>13))*1103515245)&0x7fffffff
    return (n%10007)/10007
def noise(x,y,size,s):
    x=np.asarray(x)/size;y=np.asarray(y)/size
    ix=np.floor(x);iy=np.floor(y);fx=x-ix;fy=y-iy
    fx=fx*fx*(3-2*fx);fy=fy*fy*(3-2*fy)
    a=H(ix,iy,s)*(1-fx)+H(ix+1,iy,s)*fx;b=H(ix,iy+1,s)*(1-fx)+H(ix+1,iy+1,s)*fx
    return a*(1-fy)+b*fy
def rng(seed):
    n=[0]
    def f(): n[0]+=1; return float(H(n[0],seed*7+3,seed))
    return f
def new(w,h): return np.zeros((h,w,4),np.uint8)
def grid(im): 
    h,w=im.shape[:2]; return np.meshgrid(np.arange(w),np.arange(h))
def by(X,Y): return (BAYER[Y%4,X%4]+.5)/16
def clump(im,ram,cx,cy,rad,tone,squash,idn,seed,edge=5,cut=99):
    ry=rad*squash;n=len(ram);h,w=im.shape[:2]
    x0=max(0,int(cx-rad-4));x1=min(w,int(cx+rad+5));y0=max(0,int(cy-ry-4));y1=min(h,int(cy+ry+5))
    if x0>=x1 or y0>=y1:return
    X,Y=np.meshgrid(np.arange(x0,x1),np.arange(y0,y1))
    dx=(X+.5-cx)/rad;dy=(Y+.5-cy)/ry;d=np.hypot(dx,dy);a=np.arctan2(dy,dx)
    bump=(noise(a*rad+500,np.full_like(a,idn*9.),4.2,seed)-.5)*(edge/rad)*1.6+(noise(X,Y,2.,seed+idn)-.5)*.22
    L=-(dx*.55+dy*.78)
    v=.52+L*.36+tone*.42+(noise(X,Y,3.,seed*3+idn)-.5)*.34
    v=v-.24*((dy>.45)&(d>.66))+.2*((L>.35)&(noise(X,Y,2.,seed*5+idn)>.74))
    i=np.clip(np.floor(v*(n-1)+(by(X,Y)-.5)*.55+.5).astype(int),0,n-1)
    m=d<1+bump
    im[y0:y1,x0:x1][m]=np.array(ram,np.uint8)[i[m]]
def tidy(im):
    A=im[...,3]>0;P=np.pad(A,1)
    s=P[:-2,1:-1].astype(int)+P[2:,1:-1]+P[1:-1,:-2]+P[1:-1,2:]
    im[A&(s==0)]=0
    fill=~A&(s==4);im[fill]=np.roll(im,1,1)[fill]
    return im
G={'kapok':ramp('16241e 203426 2c442c 3c5634 526a3e 6c7e4a 7c8a4c'),'fig':ramp('121f1f 16241e 203426 2a4232 385238 4c6442 62764c'),
'almond':ramp('203426 2c442c 3c5634 526a3e 6c7e4a 7e8e52 8c9a58'),'pine':ramp('122420 1a302a 234036 2f5040 3f624a 557654 6e8a5e'),
'trumpet':ramp('26402c 34543a 456a42 5c804c 7a9858 98ae68 b0c07c'),'willow':ramp('1c3024 2a4630 3c5c38 547440 6f8c4a 8ca65a a6ba6c')}
BARK=ramp('2e241e 403226 544230 66523c 7a6448');PALE=ramp('3c362e 5a5244 78705c 948c74 aca48a')
def crown(kind,w,h,cl,seed,edge=5,layers=False,squash=1,pad=6):
    im=new(w+2*pad,h+2*pad);r=rng(seed);rx,ry=w/2,h/2;out=[];lo,hi=cl
    def add(x,y,rad,z,t): out.append((z,x,y,rad,t))
    if layers:
        for li,(y0,half,t) in enumerate([(-ry*.55,rx*.66,.35),(-ry*.05,rx*.92,.1),(ry*.48,rx,-.15)],1):
            x=-half+hi
            while x<=half-lo:
                rad=lo+r()*(hi-lo);add(x,y0+(r()-.5)*7,rad,li*100+r()*10,t+(r()-.5)*.25);x+=rad*1.05
            for i in range(5): add((r()-.5)*half*1.3,y0-9-r()*5,lo*.9,li*100-20+r(),t+.1)
    else:
        mean=(lo+hi)/2;ring=int(2*math.pi*((rx+ry)/2-mean)/(mean*1.05))
        for i in range(ring):
            a=i/ring*2*math.pi+r()*.25;rad=lo+r()*(hi-lo);p=.97-r()*.1
            y=math.sin(a)*(ry-rad)*p;add(math.cos(a)*(rx-rad)*p,y,rad,y,(r()-.5)*.3)
        st=mean*1.15;gy=-ry+hi
        while gy<=ry-hi:
            gx=-rx+hi
            while gx<=rx-hi:
                x=gx+(r()-.5)*st*.8;y=gy+(r()-.5)*st*.8
                if (x/(rx-mean))**2+(y/(ry-mean))**2<1: add(x,y,lo+r()*(hi-lo),3+y,(r()-.5)*.3)
                gx+=st
            gy+=st
    out.sort()
    for k,(z,x,y,rad,t) in enumerate(out,1): clump(im,G[kind],im.shape[1]/2+x,im.shape[0]/2+y*squash,rad,t,squash,k,seed,edge)
    return tidy(im)
def trunk(style,girth,length,seed,bark=BARK,fade=16,W=90,lean=0):
    H_=length+10;im=new(W,H_);fx,fy=W/2,H_-7
    X,Y=grid(im);v=X+.5-fx;u=fy-Y-.5
    w=girth+np.maximum(0,(girth*.9)-u)**2*(.6/girth);m=np.zeros_like(u)
    if style=='twist': m=np.sin(u/17)*1.5
    if lean: m=m+lean*np.maximum(u,0)**1.3
    if style in('straight','slim'): w=girth-u*(.025 if style=='slim' else .02)*girth/8+np.maximum(0,7-u)**2*.07
    dv=v-m;ins=np.abs(dv)<=w;root=np.zeros_like(ins)
    k=girth/10
    if style=='buttress':
        for side,reach,high in((-1,20*k,20*k),(1,21*k,17*k),(-.4,8*k,12*k),(.5,9*k,11*k)):
            e=side*(w-2+(reach-w+2)*np.maximum(0,1-np.maximum(u,0)/high)**2.6)
            q=(u<high)&(u>=-3)&(((side<0)&(dv<0)&(dv>=e))|((side>0)&(dv>0)&(dv<=e)))
            root|=q&(np.abs(dv)>w-2);ins|=q
    else:
        for f in (-1.55,-.8,.75,1.6):
            at=f*girth*(1-np.maximum(u,0)/9);q=(u<7)&(u>=-3)&(np.abs(dv-at)<2.2*max(k,.7)-np.maximum(u,0)*.12);ins|=q;root|=q
    # ragged foot: the base follows a curve and never ends as a straight line
    foot=-3+ (np.abs(dv)/np.maximum(girth*1.4,1))**2*2.2 + (noise(X,Y*0,2.,seed+3)-.5)*2.4
    ins&=u>=foot
    side=dv/np.maximum(w,1)
    t=2.6-side*1.5+(noise(v*2.3+300,u*.35+50,3.,seed+9)-.5)*1.5
    if style=='twist':
        s=np.sin((dv*.55+u*.19)*1.35*10/girth*1.1);t+=s*.7;t=np.where(np.abs(s)<.22,.9,t)
    elif style=='buttress':
        for q in(.42,-.5,.05): t=t-1.3*((u<24*k)&(np.abs(dv-q*girth)<.8))
        t=np.where(root,np.where(side<0,3.4-np.abs(dv)*.03,1.5),t)
        for q,hi_ in((-1.45,13),(-.95,24),(.98,24),(1.5,12)):
            c=q*girth*(1-.42*np.clip(u/ (hi_*1.6),0,1));t=np.where((np.abs(dv-c)<1.1)&(u<hi_),.3,t)
            t=np.where((np.abs(dv-c+2)<1)&(u<hi_),np.maximum(t,3.1-(side>0)*1.2),t)
    else: t=t-.9*(np.floor(u+noise(v+99,u+99,4.,5)*3)%(9 if style=='straight' else 7)==0)
    t=t+.6*(side<-.82)-.8*(side>.8)-np.maximum(0,u-40)*.02
    i=np.clip(np.floor(t+(by(X,Y)-.5)*.6+.5).astype(int),0,4)
    if fade: ins&=(u<length-fade)|(by(X,Y)<(length-u)/fade)
    ins&=u<=length
    im[ins]=np.array(bark,np.uint8)[i[ins]]
    return im,(int(fx),int(fy))
def put(dst,src,x,y,a=1.):
    x=int(round(x));y=int(round(y));h,w=src.shape[:2];H_,W=dst.shape[:2]
    x0=max(0,-x);y0=max(0,-y);x1=min(w,W-x);y1=min(h,H_-y)
    if x0>=x1 or y0>=y1:return
    s=src[y0:y1,x0:x1];d=dst[y+y0:y+y1,x+x0:x+x1]
    if d.shape[2]==4 :
        m=s[...,3]>0
        if a>=1: 
            full=s[...,3]==255; d[full]=s[full]
            p=m&~full;al=s[p][:,3:]/255.
            if p.any():
                dn=d[p].astype(float);d[p]=np.concatenate([dn[:,:3]*(1-al)+s[p][:,:3]*al,np.maximum(dn[:,3:],s[p][:,3:])],1).astype(np.uint8)
def pix(im,x,y,c):
    x=int(math.floor(x));y=int(math.floor(y))
    if 0<=x<im.shape[1] and 0<=y<im.shape[0]: im[y,x]=c
# ---------- pine: a narrow spire of short drooping tiers
def pine(h=150,w=46,seed=5,foot=26):
    W=w+40;im=new(W,h+8);cx=W/2;r=rng(seed);ram=G['pine']
    t,f=trunk('slim',7,foot+34,seed,fade=0,W=40);put(im,t,cx-f[0],h-f[1])
    tiers=[];y=h-foot;k=0
    while y>12:
        q=(h-foot-y)/(h-foot-12);half=(w/2)*(1-q)**.72*(1 if k%2 else .84)+3;tiers.append((y,half));y-=5.5+(1-q)*5;k+=1
    for ti,(y,half) in enumerate(tiers):          # bottom first, upper tiers over it
        X0=int(cx-half-3);X1=int(cx+half+4)
        for x in range(X0,X1):
            dx=(x+.5-cx)/half
            if abs(dx)>1: continue
            droop=abs(dx)**1.6*half*.34;top=y-half*.34*(1-abs(dx))-1+droop*.7
            bot=y+4+droop+ (float(H(x//2,ti,seed))*4-1.2)
            for yy in range(int(top),int(bot)+1):
                qv=(yy-top)/max(1,bot-top)
                v=.86-dx*.24-qv*.62+(float(noise(x+90,yy+90,2.2,seed+ti))-.5)*.34
                b=(BAYER[yy%4,x%4]+.5)/16
                pix(im,x,yy,ram[max(0,min(6,int(math.floor(v*6+(b-.5)*.6+.5))))])
    for yy in range(4,16): 
        ww=(yy-3)//5
        for x in range(-ww,ww+1): pix(im,cx+x,yy,ram[4 if x<=0 else 2])
    return tidy(im),(int(cx),h-2)
# ---------- trumpet tree: slim pale ringed trunk, umbrellas of big leaves
def trumpet(h=128,seed=8):
    W=110;im=new(W,h+8);cx=W/2
    t,f=trunk('slim',6.5,h-34,seed,bark=PALE,fade=0,W=40)
    put(im,t,cx-f[0],h-f[1])
    arms=[(-19,50,17),(20,47,17),(0,56,16),(-11,33,16),(13,30,16),(0,42,16),(1,18,14)]
    for k,(ax,ay,rad) in enumerate(arms): umb(im,cx+ax,ay,rad,seed+k*3,G['trumpet'])
    return im,(int(cx),h-2)
def umb(im,cx,cy,rad,seed,ram):
    n=9
    for pas in(0,1):
      for i in range(n):
        a=(i+pas*.5)/n*2*math.pi+seed;L=rad*(1.05 if pas==0 else .72);sy=.62
        ex,ey=math.cos(a)*L,math.sin(a)*L*sy+ (3 if pas==0 else 0)
        lit=-(math.cos(a)*.5+math.sin(a)*.6)
        for s in range(int(L*2)):
            q=s/(L*2);wid=math.sin(min(1,q*1.05)*math.pi)**.7*rad*.21+.3
            px=cx+ex*q;py=cy+ey*q+q*q*3;nx,ny=-math.sin(a),math.cos(a)*sy
            o=-wid
            while o<=wid:
                v=.5+lit*.28+(.14 if pas else -.1)-(.2 if abs(o)<.5 else 0)+(o/wid*.08 if wid else 0)-q*.05
                pix(im,px+nx*o,py+ny*o,ram[max(0,min(6,int(v*6+.5)))]);o+=.5
# ---------- palms
PALMG={'coco':ramp('1e3826 2c5030 3c6a38 54843e 74a04a 98b85c b8ce74'),'royal':ramp('182f28 22443a 2f5c46 42764e 5c9058 7eaa64 a0c078'),'fan':ramp('2a4028 3c5a34 54763e 72904a 92aa5a aebf70 c6d08a')}
PB=ramp('4a3828 6a5238 8a6e4a a88a5e c2a678')
def palm_trunk(im,pts,w0,w1,seed,ramp_=PB,ring=5):
    n=len(pts)
    for i,(x,y) in enumerate(pts):
        q=i/(n-1);w=w0+(w1-w0)*q + (max(0,.07-q)*30)
        o=-w
        while o<=w:
            s=o/w;t=2.9-s*1.6
            if (i//2)%ring==0: t-=1.2
            t+=(float(H(int(x+o),int(y),seed))-.5)*.7
            pix(im,x+o,y,ramp_[max(0,min(4,int(t+.5)))]);o+=.5
def frond(im,cx,cy,a,L,droop,ram,seed,leaf=9,tone=0,sy=.62):
    pts=[];ca,sa=math.cos(a),math.sin(a)
    n=int(L*1.6)
    for i in range(n+1):
        q=i/n;pts.append((cx+ca*L*q*(1-.1*q),cy+sa*L*sy*q - math.sin(q*math.pi*.55)*L*.20+droop*L*q*q*q))
    lit=-(ca*.45+sa*.5)
    for i in range(1,n):
        q=i/n;x,y=pts[i];dx=pts[i+1][0]-pts[i-1][0];dy=pts[i+1][1]-pts[i-1][1];d=math.hypot(dx,dy) or 1;dx/=d;dy/=d
        ln=leaf*min(1,q*3.2+.25)*(1-q**3*.7)
        for side in(-1,1):
            # leaflets sweep to the tip and hang down
            vx=dx*.75-dy*side*.8;vy=dy*.75+dx*side*.8*.8+.55
            m=math.hypot(vx,vy);vx/=m;vy/=m
            if i%2 and leaf>5: continue
            for s in range(int(ln)):
                z=s/ln
                up=-side*(-dx)  # sort of facing up
                v=.56+lit*.24+tone-(z*.28)+(.16 if (vy<.45) else -.1)
                pix(im,x+vx*s,y+vy*s+z*z*2,ram[max(0,min(6,int(v*6+.5)))])
                if leaf>5: pix(im,x+vx*s+1,y+vy*s+z*z*2,ram[max(0,min(6,int(v*6-.3)))])
    for i,(x,y) in enumerate(pts[:-3]): pix(im,x,y,ram[min(6,5 if lit>-.1 else 4)])
def coco(h=104,lean=24,seed=3,nuts=0,flip=1,L=40):
    W=130;im=new(W,h+34);base=(W/2-lean*.55*flip,h+26)
    n=(h-24)*2;pts=[]
    for i in range(n):
        q=i/(n-1);pts.append((base[0]+flip*lean*(q**1.7),base[1]-(h-24)*q))
    tx,ty=pts[-1]
    A=[(-2.75,1.0,.25),(-2.2,.9,.05),(-.35,1.05,.28),(-.95,.92,.02),(-1.6,.72,-.08)]
    for k,(a,l,d) in enumerate(A): frond(im,tx,ty,a,L*l,d+.12,PALMG['coco'],seed+k,9,-.08)
    palm_trunk(im,pts,3.2,2.1,seed)
    B=[(2.95,1.02,.62),(.18,1.0,.66),(2.35,.86,.75),(.85,.9,.72),(1.6,.62,.7)]
    for k,(a,l,d) in enumerate(B): frond(im,tx,ty,a,L*l,d*.72,PALMG['coco'],seed+20+k,9,.05)
    for k in range(nuts):
        ox,oy=[(-4,5),(3,6),(0,8)][k];nut(im,tx+ox,ty+oy)
    return im,(int(base[0]),int(base[1]))
def nut(im,x,y):
    c=ramp('4a3020 6e4a2c 94683c b88850')
    for yy in range(-3,4):
        for xx in range(-3,4):
            if xx*xx+yy*yy<=10: pix(im,x+xx,y+yy,c[max(0,min(3,int(1.8-(xx+yy)*.35)))])
def royal(h=148,seed=9):
    W=120;im=new(W,h+20);bx=W/2;by_=h+12
    n=(h-40)*2;pts=[(bx+math.sin(i/n*3)*1.2,by_-(h-40)*i/(n-1)) for i in range(n)]
    tx,ty=pts[-1]
    for k,(a,l,d) in enumerate([(-2.7,.95,.2),(-.4,.95,.2),(-2.05,.95,0),(-1.05,.95,0),(-1.55,.85,-.1)]): frond(im,tx,ty-12,a,32*l,d,PALMG['royal'],seed+k,7,-.06)
    grey=ramp('55503f 7a745c 9c957a b8b094 cec8ac')
    palm_trunk(im,pts,3.6,2.8,seed,grey,8)
    gs=ramp('2f5030 45703a 5e8a46 7ea456 a0bc6c')     # the green neck under the crown
    palm_trunk(im,[(tx,ty-i*.5) for i in range(26)],2.7,1.8,seed+1,gs,99)
    for k,(a,l,d) in enumerate([(3.0,.95,.45),(.12,.95,.45),(2.3,.8,.5),(.8,.8,.5)]): frond(im,tx,ty-12,a,32*l,d,PALMG['royal'],seed+20+k,7,.06)
    return im,(int(bx),int(by_))
def fan(h=58,seed=4):
    W=96;im=new(W,h+14);bx=W/2;by_=h+6
    n=(h-28)*2;pts=[(bx+3*(i/n)**2,by_-(h-28)*i/(n-1)) for i in range(n)]
    palm_trunk(im,pts,2.8,2.6,seed,ramp('46392c 62523e 7e6c52 988668 b0a080'),3)
    tx,ty=pts[-1]
    for k,(ox,oy,b0,R,tn) in enumerate([(-9,-13,-2.1,17,-.12),(9,-13,-1.0,17,-.16),(0,-17,-1.57,18,-.05),(-14,-3,2.9,17,.02),(14,-3,.25,17,-.08),(-8,3,2.2,15,.06),(9,3,.9,15,-.02),(0,-5,-1.57,15,.12)]):
        for j in range(19):
            b=b0+(j-9)*.17
            for s in range(R*2):
                q=s/(R*2);v=.55+tn-(math.cos(b)*.1+math.sin(b)*.1)-(q*.2)+(.13 if j%2 else -.13)
                pix(im,tx+ox*.6+math.cos(b)*R*q,ty+oy*.6+math.sin(b)*R*q*.85+q**3*5,PALMG['fan'][max(0,min(6,int(v*6+.5)))])
    return im,(int(bx),int(by_))
def vines(im,foot,seed,side=-1,girth=10,n=3,length=60):
    g=ramp('24401f 3a6428 568a34 7cae48');r=rng(seed)
    for k in range(n):
        x=foot[0]+side*(girth-1-k*4.2);y=foot[1]-length+r()*8;ln=length-16-k*13+r()*6
        for i in range(int(ln)):
            xx=x+math.sin(i/7+k*2)*1.6
            pix(im,xx,y+i,g[0]);pix(im,xx+1,y+i,g[1])
            if i%4==k%2:
                s=1 if (i//4)%2 else -1
                for (a,b,c) in((1,0,2),(2,0,3),(3,0,3),(2,1,2),(1,1,1),(3,1,2),(2,-1,3)): pix(im,xx+s*a,y+i+b,g[c])
