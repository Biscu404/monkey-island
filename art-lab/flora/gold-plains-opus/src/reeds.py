# feet for the shore plants: every stem ends on a rounded footprint, and mud or water closes round it
from PIL import Image
import numpy as np, random, math
hx=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4)); mix=lambda a,b,t:tuple(round(a[i]+(b[i]-a[i])*t) for i in range(3))
def foot(i,wet,seed):
    """returns the plant with its new foot, foot centre x, half width, and the row where each stem meets the ground"""
    r=random.Random(seed); a=np.array(i.convert('RGBA')); h,w=a.shape[:2]; m=a[...,3]>0; base=np.nonzero(m[h-7:h-2].any(0))[0]; cx=(base[0]+base[-1])/2; rx=max(4,(base[-1]-base[0])/2+.5)
    pad=5; o=np.zeros((h+2,w+2*pad,4),'uint8'); o[:h,pad:pad+w]=a; cx+=pad; cut={}
    for x in range(w+2*pad):
        q=(x-cx)/rx; e=(math.sqrt(1-q*q) if abs(q)<1 else 0); c=h-6+round(e*4)-r.choice((0,0,1)); 
        if abs(q)>=1: c=h-6
        o[c+1:,x]=0
        if o[c-3:c+1,x,3].any() and abs(q)<=1.05:
            cut[x]=c; n=[y for y in range(h) if o[y,x,3]]; last=max(n); col=tuple(o[last,x,:3])
            for y in range(last,c+1): o[y,x]=(*col,255)                       # stems go all the way down, no loose ends
            for k,t in(((0,.42),(1,.2)) if wet else ((0,.3),(1,.12))): o[c-k,x]=(*mix(o[c-k,x,:3].astype(int),hx('2f5a55' if wet else '3a4a26'),t),255)
    if not wet:                                                               # earth pushed up round the stems, and young blades in front of it
        for _ in range(9):
            x=round(cx+r.uniform(-1.15,1.15)*rx); y=h-6+round(4*math.sqrt(max(0,1-((x-cx)/rx)**2)))+1; d=r.choice((-1,1)); g=r.choice(('4b8136','6f9a5c','8aab5e'))
            for k in range(r.randint(3,6)):
                u=x+(d if k>1 else 0)+(d if k>3 else 0)
                if 0<=u<o.shape[1] and 0<=y-k<h+2: o[y-k,u]=(*hx(g),255)
    return Image.fromarray(o),cx,rx,cut
def under(g,p,x0,y0,cx,rx,cut,wet,seed):
    """paints what lies in the ground: ripple and broken mirror picture in water, wet earth in mud. g = array of the ground"""
    r=random.Random(seed); H,W=g.shape[:2]; a=np.array(p); h=a.shape[0]
    def put(x,y,c,t):
        if 0<=x<W and 0<=y<H: g[y,x]=mix(g[y,x].astype(int),c,t)
    X,Y=x0+cx,y0+h-6
    if wet:
        for v in range(-3,8):                                                 # darker water between the stems
            for u in range(-math.ceil(rx)-1,math.ceil(rx)+2):
                if (u/(rx+1))**2+((v-1)/4.6)**2<1: put(round(X+u),Y+v,hx('2f5a55'),.45)
        for x,c in cut.items():
            for k in range(1,17):
                y=c-k
                if y>=0 and a[y,x,3] and k%4!=3: put(x0+x+(1 if (k//3)%2 else 0),y0+c+k,tuple(a[y,x,:3].astype(int)),.62-.034*k)
        for ry,t in((5.6,.75),(8.2,.38)):                                     # ripple rings, open at the back
            n=60
            for q in range(n):
                b=q/n*2*math.pi; s=math.sin(b)
                if s>-.55 and math.sin(b*3+seed)>-.45: put(round(X+math.cos(b)*(rx+ry-2.6)),round(Y+1+s*ry),hx('b9d6cb'),t)
    else:
        for v in range(-7,11):                                                # damp earth that frays out into the grass, darkest between the stems
            for u in range(-math.ceil(rx)-9,math.ceil(rx)+10):
                e=math.sqrt((u/(rx+7))**2+((v-1)/7.5)**2)+.13*math.sin(u*.55+seed)+.1*math.sin(v*.9+u*.3+seed*2); x,y=round(X+u),Y+v
                if not(0<=x<W and 0<=y<H) or g[y,x,2]>g[y,x,0]: continue       # never on the water
                d=((x*2+y*3)%5+.5)/5
                if e<.5: put(x,y,hx('584634'),.8)
                elif e<.72: put(x,y,hx('6f5a40'),.85)
                elif e<.72+.33*d: put(x,y,hx('8a7650'),.7)
def shoot(n):                                                                 # single young stems that loosen the edge of a bed
    i=Image.new('RGBA',(7,13)); p=i.load(); r=random.Random(n)
    for x,h,d in((3,r.randint(9,12),1),(1,r.randint(5,7),-1),(5,r.randint(4,7),1))[:2+n%2]:
        for k in range(h): p[max(0,min(6,x+(d if k>h*.6 else 0))),12-k]=(*hx('35613a' if k<2 else '4b8136' if k<h*.5 else '8aab5e'),255)
    return i
