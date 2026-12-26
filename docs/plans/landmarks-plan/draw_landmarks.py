# landmark concept art, 1 px = 2 world units, palette from tools/draw_art.py
import math, random
import numpy as np
from PIL import Image, ImageDraw
def h(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))
STONE=[h(x) for x in ('34332f','45433d','5a574e','706d61','8a8778','a6a392')]
PALE=[h(x) for x in ('55524a','726e62','8f8b7b','aaa592','c3bea9','d8d3bf')]
WOOD=[h(x) for x in ('2f2016','452e1f','5d3f29','75522f','8a623c','a87b4b')]
GREY=[h(x) for x in ('3a332c','50473d','6b6052','857967','a09480','b9ae98')]
BONE=[h(x) for x in ('6f6856','948c76','bab29a','d0c8b0','e2dac4','f4eeda')]
RED=[h(x) for x in ('3d1a1b','5a2325','7c3035','96403a','ac473c','d26f50')]
LEAF=[h(x) for x in ('22382a','2c4a2c','35532f','466a34','56803a','82a54a')]
STRAW=[h(x) for x in ('5c3d24','8c5c32','a47636','bd8c3e','d0a24e','e2bc62')]
RUST=[h(x) for x in ('3b2a22','573524','764427','8f5630','a96b3e','c08655')]
rng=np.random.default_rng(5)
def dist(m):
    d=np.zeros(m.shape); cur=m.copy(); i=0
    while cur.any():
        d+=cur; p=np.pad(cur,1); 
        n=p[:-2,1:-1]&p[2:,1:-1]&p[1:-1,:-2]&p[1:-1,2:]
        if i%2: n&=p[:-2,:-2]&p[2:,2:]&p[:-2,2:]&p[2:,:-2]
        cur=cur&n; i+=1
    return d
def smooth(a,n=1):
    for _ in range(n):
        p=np.pad(a,1,mode='edge'); a=(p[:-2,1:-1]+p[2:,1:-1]+p[1:-1,:-2]+p[1:-1,2:]+p[1:-1,1:-1]*2)/6
    return a
class Cv:
    def __init__(s,w,ht): s.w,s.h=w,ht; s.im=Image.new('RGBA',(w,ht),(0,0,0,0)); s.d=ImageDraw.Draw(s.im)
    def mask(s,fn):
        m=Image.new('L',(s.w,s.h),0); fn(ImageDraw.Draw(m)); return np.array(m)>0
    def form(s,fn,ramp,r=9,grain=.5,rim=True,light=0,cut=None):
        """a rounded shape lit from the upper left; r = how far in it keeps curving"""
        m=s.mask(fn)
        if cut is not None: m&=~s.mask(cut)
        if not m.any(): return s
        d=np.minimum(dist(m),r)/r; z=np.sqrt(np.clip(1-(1-d)**2,0,1))*r
        z=smooth(z,2); gy,gx=np.gradient(z); n=np.sqrt(gx**2+gy**2+1)
        l=(0.55*gx+0.75*gy+0.55)/n                      # light from upper left
        nz=smooth(rng.normal(0,1,m.shape),2)*2.2
        v=2.35+l*2.6+nz*grain+light
        yy,xx=np.mgrid[0:s.h,0:s.w]; v+=((xx+yy)%2)*.22-.11
        i=np.clip(v,0,5).astype(int); a=np.array(ramp,dtype=np.uint8)[i]
        out=np.dstack([a,np.where(m,255,0).astype(np.uint8)])
        im=Image.fromarray(out,'RGBA')
        s.add(edge(im,ramp[0]) if rim else im); return s
    def add(s,im,at=(0,0)): s.im.alpha_composite(im,at); s.d=ImageDraw.Draw(s.im); return s
    def poly(s,p,c): s.d.polygon(p,fill=c); return s
    def line(s,p,c,w=1): s.d.line(p,fill=c,width=w); return s
    def oval(s,b,c): s.d.ellipse(b,fill=c); return s
    def dot(s,x,y,c): s.d.point((x,y),fill=c); return s
    def ground(s,b,a=70):
        m=Image.new('RGBA',(s.w,s.h),(0,0,0,0)); ImageDraw.Draw(m).ellipse(b,fill=(24,30,18,a)); m.alpha_composite(s.im); s.im=m; s.d=ImageDraw.Draw(s.im); return s
    def tufts(s,pts,seed=1,cols=(LEAF[3],LEAF[4],LEAF[5])):
        r=random.Random(seed)
        for x,y in pts:
            for k in (-4,-2,-1,1,2,4): s.line([(x+k//2,y),(x+k,y-r.randint(3,7)+abs(k)//2)],r.choice(cols))
        return s
    def moss(s,pts,seed=2):
        r=random.Random(seed); px=s.im.load()
        for x,y,n in pts:
            for _ in range(n*7):
                a,b=int(r.gauss(x,n*.55)),int(r.gauss(y,n*.28))
                if 0<=a<s.w and 0<=b<s.h and px[a,b][3]==255: px[a,b]=LEAF[r.choice((2,3,4,4,5))]+(255,)
        return s
def edge(im,c):
    a=np.array(im); m=a[...,3]>0; p=np.pad(m,1); n=(p[:-2,1:-1]|p[2:,1:-1]|p[1:-1,:-2]|p[1:-1,2:])&~m
    k=tuple(int(v*.72) for v in c); a[n]=k+(255,); return Image.fromarray(a,'RGBA')
P=lambda *p:(lambda d:d.polygon(p,fill=255))
O=lambda *b:(lambda d:d.ellipse(b,fill=255))
L=lambda w,*p:(lambda d:(d.line(p,fill=255,width=w,joint='curve'),[d.ellipse((x-w/2+.5,y-w/2+.5,x+w/2-.5,y+w/2-.5),fill=255) for x,y in p]))
def U(*f): return lambda d:[g(d) for g in f]
K=(24,20,18,255)
ART={}
def art(f): ART[f.__name__]=f().im; return f

def head(c,x,y,s,flip=1,moss=True):
    q=lambda *p:[(x+a*s*flip,y+b*s) for a,b in p]
    c.form(lambda d:d.polygon(q((-17,0),(-19,-22),(-17,-44),(-9,-55),(6,-56),(16,-47),(18,-24),(15,0)),fill=255),STONE,r=int(12*s))
    for e in (-19,17): c.form(lambda d:d.ellipse((*q((e-4,-37))[0],*q((e+5,-12))[0]) if flip>0 else (*q((e+5,-37))[0],*q((e-4,-12))[0]),fill=255),STONE,r=int(4*s)+1,light=-.2)
    c.form(lambda d:d.polygon(q((-13,-36),(-2,-34),(10,-37),(13,-33),(4,-30),(-3,-29),(-13,-31)),fill=255),STONE,r=3,light=.5,rim=False)
    for a in (-8,8): 
        c.line(q((a-5,-27),(a,-24),(a+5,-27)),STONE[0],2); c.line(q((a-4,-29),(a+4,-29)),STONE[1],1)
    c.form(lambda d:d.polygon(q((-2,-32),(3,-32),(6,-15),(1,-12),(-5,-15)),fill=255),STONE,r=int(4*s)+1,light=.4)
    c.line(q((-6,-7),(0,-5),(7,-7)),STONE[0],2)
@art
def stone_heads():
    c=Cv(170,92)
    head(c,52,80,1.25); head(c,104,72,.95,-1)
    # the third lies on its cheek
    d=Cv(70,70); head(d,34,64,.85); f=d.im.rotate(-78,Image.NEAREST,expand=True); f=f.crop(f.getbbox()); c.add(f,(112,88-f.height))
    c.moss([(46,14,9),(100,20,6),(66,60,5),(140,50,7),(36,50,4)])
    c.tufts([(28,86),(44,88),(74,84),(92,78),(118,88),(150,89)]); return c.ground((18,72,166,91))
@art
def giant_hand():
    c=Cv(120,128)
    for p,w in (([(30,84),(20,58),(14,36)],13),([(46,72),(41,38),(38,12)],14),([(62,70),(63,32),(64,5)],15),([(78,74),(84,40),(88,16)],13)):
        c.form(L(w,*p),PALE,r=6)
        for i in (1,): x,y=p[1]; c.line([(x-5,y),(x+5,y-1)],PALE[1]); 
        x,y=p[2]; c.form(O(x-4,y-3,x+3,y+6),PALE,r=3,light=.9,rim=False)
    c.form(P((22,112),(24,82),(38,68),(62,64),(84,70),(92,88),(90,112)),PALE,r=14)
    c.form(L(14,(88,100),(104,82),(110,66)),PALE,r=6)
    c.line([(34,92),(50,84),(74,88)],PALE[1]); c.line([(40,102),(54,94),(66,82)],PALE[1]); c.line([(47,48),(44,52),(47,56)],PALE[0]); c.line([(66,64),(72,74),(70,84),(76,92)],PALE[0])
    for x0,y0,x1,y1 in ((8,104,60,122),(46,106,112,124)): c.form(O(x0,y0,x1,y1),[h('b99f6c'),h('c4aa76'),h('cfb582'),h('d6be8c'),h('dcc593'),h('e4cf9f')],r=5,grain=.2,rim=False)
    c.moss([(28,86,4)]); return c.ground((6,108,116,127),50)
@art
def shoe_tree():
    c=Cv(150,160)
    br=[(12,((76,140),(74,104),(70,72),(60,44))),(8,((72,84),(48,66),(24,58),(10,40))),(8,((74,96),(100,72),(124,66),(140,46))),(6,((62,50),(44,30),(36,12))),(6,((66,60),(84,34),(88,10))),(5,((100,72),(108,46),(120,28))),(4,((24,58),(20,42)))]
    c.form(P((68,120),(82,118),(90,140),(110,152),(84,148),(76,156),(68,148),(44,154),(62,140)),GREY,r=7)
    for w,p in br[::-1]: c.form(L(w,*p),GREY,r=max(2,w//2),rim=w<9)
    c.oval((70,112,78,124),K)
    r=random.Random(3); cols=['ac473c','dbd3bc','386572','ffd56c','46413d','56803a','d08a60','9ba7b6']
    for x,y in ((14,46),(24,60),(34,63),(44,66),(20,44),(40,24),(50,36),(56,66),(86,24),(80,42),(92,78),(104,72),(114,70),(126,64),(134,54),(112,44),(118,32),(64,56),(98,62),(38,16)):
        l=r.randint(6,16); c.line([(x,y),(x,y+l)],h('c8a768')); col=h(r.choice(cols)); dk=tuple(int(v*.6) for v in col); f=r.choice((1,-1))
        c.poly([(x-2,y+l),(x+2,y+l),(x+2,y+l+3),(x+5*f,y+l+5),(x+5*f,y+l+6),(x-2*f,y+l+6)],col); c.line([(x-2*f,y+l+7),(x+5*f,y+l+7)],K); c.line([(x-2,y+l),(x+2,y+l)],dk)
    c.tufts([(50,154),(96,152),(112,154)],4); return c.ground((34,142,122,159))
@art
def lonely_door():
    c=Cv(70,92)
    c.form(P((14,84),(14,10),(56,10),(56,84),(50,84),(50,16),(20,16),(20,84)),GREY,r=3)
    c.form(P((20,16),(48,21),(48,86),(20,84)),[h(x) for x in ('1f3a3c','2a4a4c','38605f','477472','5b8984','79aea2')],r=2,grain=.5)
    for y in (26,54):
        c.d.rectangle((26,y,42,y+20),fill=h('2a4a4c')); c.line([(26,y+20),(42,y+20),(42,y)],h('5b8984')); 
    c.oval((43,50,46,53),h('ffd56c')); c.line([(20,16),(20,84)],K); c.poly([(48,21),(50,20),(50,85),(48,86)],(18,16,14,255))
    c.form(O(4,80,30,90),STONE,r=4); c.form(P((16,84),(58,84),(62,90),(12,90)),STONE,r=3); c.tufts([(8,88),(62,89),(66,87),(12,91)],5); return c.ground((2,82,69,91))
@art
def split_egg():
    c=Cv(140,104)
    c.form(P((10,92),(4,66),(12,34),(30,12),(50,8),(56,30),(50,52),(60,72),(58,94)),PALE,r=20)
    c.form(P((82,95),(84,72),(74,54),(82,30),(78,12),(100,16),(122,36),(132,64),(126,92)),PALE,r=20,light=-.3)
    c.poly([(56,30),(50,52),(60,72),(58,94),(52,92),(53,74),(44,53),(50,30)],PALE[0]); c.poly([(82,30),(74,54),(84,72),(82,95),(88,94),(90,72),(81,54),(88,30)],PALE[1])
    c.form(L(6,(70,96),(69,74),(66,52),(68,34)),WOOD,r=3)
    for x,y,a,b in ((56,26,17,12),(80,24,18,12),(68,14,22,13),(66,32,14,8)): c.form(O(x-a,y-b,x+a,y+b),LEAF,r=9,grain=1.3)
    c.moss([(20,40,6),(110,30,6),(118,78,5),(14,74,4)]); c.tufts([(12,96),(40,98),(66,99),(94,99),(124,96)],6); return c.ground((2,84,138,103))
@art
def red_pool():
    c=Cv(190,110)
    c.form(P((22,64),(40,44),(80,36),(124,38),(158,52),(168,72),(148,92),(104,100),(56,96),(28,84)),[h(x) for x in ('4a3a2a','5c4630','6e5438','7d6141','8a6c49','97794f')],r=5,grain=.5,rim=False)
    c.form(P((36,66),(50,51),(84,44),(122,46),(150,57),(156,72),(138,85),(102,92),(62,89),(40,80)),RED,r=6,grain=.12,light=-1.1)
    for a in ((58,60,76),(96,54,118),(108,74,136),(66,78,88),(128,64,142)): c.line([(a[0],a[1]),(a[2],a[1])],RED[4])
    for x,y,t in ((52,56,30),(134,54,38),(96,88,24)):
        c.form(L(5,(x,y+4),(x+1,y-t//2),(x-2,y-t)),BONE,r=2); c.form(L(3,(x+1,y-t//2),(x+11,y-t//2-12)),BONE,r=2); c.form(L(3,(x,y-t//2+6),(x-10,y-t//2-6)),BONE,r=2)
    for x,y in ((26,70),(164,76),(116,100),(78,40),(150,46)): c.form(O(x-7,y-4,x+7,y+4),STONE,r=3)
    return c
def shroom(c,x,y,s,cap=None):
    cap=cap or [h(v) for v in ('4c2b34','6b3a42','8a4c50','a4615e','bd7a6e','d6a08a')]
    c.form(P((x-3*s,y),(x-2*s,y-12*s),(x+2*s,y-12*s),(x+3*s,y)),BONE,r=max(2,int(3*s)))
    c.form(lambda d:d.pieslice((x-10*s,y-23*s,x+10*s,y-3*s),180,360,fill=255),cap,r=int(7*s)+1); c.oval((x-10*s,y-14.5*s,x+10*s,y-11*s),h('caa98c'))
    for a,b,q in ((-5,-17,1.4),(1,-20,1.6),(5,-16,1.2)): c.oval((x+(a-q)*s,y+(b-q*.7)*s,x+(a+q)*s,y+(b+q*.7)*s),h('ecdcc0'))
@art
def mushroom_ring():
    c=Cv(180,120); c.oval((26,34,154,112),(62,88,48,150)); 
    ps=[(90+66*math.cos(t),76+34*math.sin(t),s) for t,s in ((-2.7,1.5),(-2.0,1.1),(-1.4,1.7),(-.8,1.2),(-.25,1.9),(.35,1.2),(.95,1.6),(1.6,1.1),(2.2,1.9),(2.85,1.2))]
    for x,y,s in sorted(ps,key=lambda q:q[1]): shroom(c,x,y,s)
    for x,y in ((60,66),(110,60),(96,94),(76,84),(120,84)): shroom(c,x,y,.4)
    c.tufts([(30,96),(152,98),(100,113)],7); return c
@art
def shark_jaw():
    c=Cv(150,122)
    c.form(L(13,(14,112),(12,74),(28,36),(60,14),(90,14),(122,36),(138,74),(136,112)),BONE,r=6)
    def teeth(pts,s):
        for (x,y),(dx,dy) in pts: c.poly([(x-4*abs(dy)-1,y-4*abs(dx)),(x+4*abs(dy)+1,y+4*abs(dx)),(x+dx*s,y+dy*s)],h('f4eeda')); c.line([(x+4*abs(dy)+1,y+4*abs(dx)),(x+dx*s,y+dy*s)],BONE[1])
    teeth([((45,33),(.4,.9)),((56,25),(.2,1)),((68,21),(0,1)),((81,21),(0,1)),((93,25),(-.2,1)),((104,33),(-.4,.9))],15)
    teeth([((33,47),(1,.4)),((25,62),(1,.2)),((20,78),(1,0)),((117,47),(-1,.4)),((125,62),(-1,.2)),((130,78),(-1,0))],14)
    for x0,x1 in ((0,34),(116,150)): c.form(O(x0,104,x1,118),[h('b99f6c'),h('c4aa76'),h('cfb582'),h('d6be8c'),h('dcc593'),h('e4cf9f')],r=4,grain=.2,rim=False)
    return c.ground((4,106,146,121),45)
@art
def straw_man():
    c=Cv(90,122)
    c.form(L(5,(45,116),(45,20)),WOOD,r=2); c.form(L(4,(8,46),(82,40)),WOOD,r=2)
    c.form(P((34,40),(56,40),(60,66),(56,84),(34,84),(30,64)),STRAW,r=7,grain=1.2)
    c.form(P((30,42),(60,42),(62,62),(50,58),(46,68),(38,59),(28,64)),[h(x) for x in ('2a3140','38435a','4b5870','5f6d86','7584a0','8c9ab0')],r=5)
    for x,d in ((12,-1),(80,1)):
        for k in range(-3,4): c.line([(x,43),(x+d*(6+abs(k)),43+k*3)],STRAW[random.Random(k).randint(2,5)])
        c.line([(x+2*d*-4,46),(x+2*d*-4-1,62)],h('ac473c'),2)
    c.form(O(32,8,58,38),[h(x) for x in ('5a4a30','75613f','907a50','a99262','bda778','cfbb8c')],r=9); c.line([(33,36),(57,37)],h('7c3035'),2)
    c.oval((37,18,43,25),K); c.oval((48,18,54,25),K); c.dot(39,20,h('ffd56c')); c.dot(50,20,h('ffd56c')); c.line([(38,30),(42,32),(46,30),(50,32),(53,30)],K)
    c.form(P((26,12),(64,12),(56,8),(52,-2),(38,-2),(34,8)),GREY,r=3)
    for i in range(16): x=random.Random(i).randint(34,57); c.line([(x,82),(x+random.Random(i*7).randint(-4,4),94)],STRAW[i%4+2])
    for x,y in ((34,114),(56,113),(45,119)): c.form(O(x-6,y-4,x+6,y+4),STONE,r=3)
    return c.ground((18,108,74,121))
@art
def sun_stones():
    c=Cv(200,130); c.oval((22,40,178,124),(140,126,86,150)); c.oval((34,48,166,116),(150,138,98,120))
    r=random.Random(9); ring=[]
    for i in range(9):
        t=-math.pi/2+i*math.tau/9; ring.append((100+74*math.cos(t),84+36*math.sin(t),i))
    def slab(x,y,ht,w,lean=0): c.form(P((x-w,y),(x-w+1+lean,y-ht+4),(x-w//3+lean,y-ht),(x+w-2+lean,y-ht+3),(x+w,y)),STONE,r=5,light=.2)
    mid=False
    for x,y,i in sorted(ring,key=lambda q:q[1]):
        if y>84 and not mid:
            mid=True; c.poly([(102,94),(140,104),(104,98)],(60,56,40,170)); c.form(P((93,98),(96,68),(100,62),(104,68),(107,98)),PALE,r=5)
        ht=r.randint(26,38) if i not in (4,) else 12; slab(int(x),int(y),ht,8,r.randint(-2,2)); 
        if ht>20:
            for k in range(1+i%4): c.line([(int(x)-3+k*2,int(y)-ht+12),(int(x)-3+k*2,int(y)-ht+18)],PALE[5])
    c.moss([(100,20,4),(30,60,4),(170,62,5)]); c.tufts([(20,100),(60,122),(150,120),(182,96)],8); return c
@art
def standing_boat():
    c=Cv(96,150)
    c.form(P((20,132),(16,90),(22,48),(36,18),(48,4),(60,18),(74,48),(80,90),(76,132)),WOOD,r=10)
    c.form(P((28,132),(25,92),(30,54),(40,28),(48,18),(56,28),(66,54),(71,92),(68,132)),[h(x) for x in ('1c130d','2a1c13','38261a','452e1f','533724','5d3f29')],r=4)
    for y,a,b in ((52,30,66),(82,26,70),(110,26,70)): c.form(P((a,y),(b,y),(b,y+6),(a,y+6)),GREY,r=2,light=.6)
    c.line([(48,18),(48,132)],WOOD[0]); 
    for x0,x1 in ((19,22),(74,77)): c.line([(x0,96),(x1-3,128)],h('79aea2'),2)
    for x,y in ((22,120),(74,114),(70,104),(27,60)): c.oval((x-2,y-2,x+2,y+1),h('dbd3bc'))
    c.form(O(4,120,92,144),[h('b99f6c'),h('c4aa76'),h('cfb582'),h('d6be8c'),h('dcc593'),h('e4cf9f')],r=6,grain=.2,rim=False); c.form(L(4,(80,130),(90,92),(88,70)),WOOD,r=2); c.form(O(82,50,94,76),WOOD,r=4,light=.4)
    return c.ground((0,128,95,149),45)
@art
def stone_arch():
    c=Cv(190,124)
    c.form(P((8,114),(6,80),(18,44),(46,18),(84,8),(124,14),(158,34),(178,70),(182,112),(140,114),(138,86),(124,62),(98,50),(72,56),(56,76),(54,114)),STONE,r=16)
    for p in (((20,70),(34,64),(48,68)),((70,24),(86,30),(104,24)),((146,60),(156,74),(154,92)),((112,20),(118,34),(134,40))): c.line(list(p),STONE[0])
    c.form(O(150,96,176,116),STONE,r=6); c.form(O(38,102,58,117),STONE,r=5); c.moss([(60,16,12),(110,14,12),(150,36,7),(18,56,5),(90,10,10)])
    for x in (76,84,118,126): 
        for y in range(52,52+(x%7)*3+12): c.dot(x+(y//4)%2,y,LEAF[3+y%3])
    c.tufts([(12,116),(48,118),(142,117),(180,115)],3); return c.ground((4,104,186,122))

SM={}
def sm(f): SM[f.__name__]=f().im; return f
@sm
def cairn():
    c=Cv(34,50)
    for x,y,a,b in ((17,44,14,6),(16,35,11,5),(18,27,9,4),(16,20,7,4),(17,13,5,3),(17,8,3,3)): c.form(O(x-a,y-b,x+a,y+b),STONE,r=4,light=.3)
    return c.tufts([(4,49),(30,49)]).ground((2,40,33,49))
@sm
def propeller():
    c=Cv(50,64)
    M=[h(x) for x in ('30353f','485061','6a7589','8894a3','9ba7b6','ccd6dc')]
    c.form(P((22,30),(17,4),(23,1),(29,6),(28,30)),M,r=3); c.form(P((26,32),(46,46),(48,53),(40,54),(22,38)),M,r=3); c.form(P((24,32),(8,44),(4,54),(12,58),(28,38)),M,r=3)
    c.form(O(17,25,33,41),RED,r=6); c.line([(18,6),(27,7)],h('ffd56c'),2); c.form(O(0,50,18,60),[h(x) for x in ('4a3a2a','5c4630','6e5438','7d6141','8a6c49','97794f')],r=3); return c.tufts([(6,62),(40,58)]).ground((2,50,48,62))
@sm
def lone_seat():
    c=Cv(38,48); B=[h(x) for x in ('1d2f3f','294459','386572','477a86','5a909a','79aea2')]
    c.form(P((8,34),(8,6),(13,2),(26,2),(30,6),(30,34)),B,r=5); c.d.rectangle((13,4,25,10),fill=h('dbd3bc')); c.form(P((5,30),(33,30),(35,40),(3,40)),B,r=4,light=.5)
    c.line([(5,28),(5,36)],h('9ba7b6'),2); c.line([(33,28),(33,36)],h('9ba7b6'),2); c.line([(10,35),(28,35)],h('b4b4a4')); 
    for x in (7,31): c.line([(x,41),(x,46)],h('485061'),2)
    return c.ground((2,40,37,47))
@sm
def umbrella():
    c=Cv(60,66); c.form(L(3,(30,62),(30,10)),WOOD,r=2)
    c.form(lambda d:d.pieslice((2,6,58,58),180,360,fill=255),RED,r=12)
    for a,b in ((12,20),(38,46)): c.poly([(30,7),(a+0,31),(b,31)],h('e2dac4'))
    c.line([(3,32),(57,32)],RED[0]); c.poly([(40,14),(46,20),(42,24)],(60,30,28,255)); return c.ground((18,58,44,65))
@sm
def hand_rock():
    c=Cv(64,46); c.form(P((4,42),(6,20),(18,6),(38,3),(54,14),(60,42)),STONE,r=12)
    for x,y,col in ((16,20,'d26f50'),(32,14,'e6cc90'),(45,24,'d26f50'),(27,30,'e6cc90')):
        k=h(col); c.d.rectangle((x-2,y,x+2,y+4),fill=k); [c.line([(x+i,y-1),(x+i,y-4+abs(i)//2)],k) for i in (-2,0,2)]; c.dot(x+4,y+1,k); c.dot(x+3,y+2,k)
    return c.tufts([(6,44),(56,44),(34,45)]).ground((2,34,63,45))
@sm
def anchor():
    c=Cv(56,64); c.form(L(5,(26,54),(30,10)),RUST,r=3); c.form(L(4,(16,18),(44,21)),RUST,r=2); c.form(O(24,1,37,13),RUST,r=2,cut=O(28,4,33,9))
    c.form(L(6,(6,40),(12,52),(26,57),(40,54),(49,42)),RUST,r=3); c.form(P((2,44),(6,32),(13,42)),RUST,r=2); c.form(P((44,42),(51,33),(54,46)),RUST,r=2)
    c.form(O(10,52,44,63),[h('b99f6c'),h('c4aa76'),h('cfb582'),h('d6be8c'),h('dcc593'),h('e4cf9f')],r=3,grain=.2,rim=False); return c
@sm
def stone_foot():
    c=Cv(74,56); c.form(P((44,2),(66,4),(68,46),(10,48),(4,40),(12,32),(34,26)),PALE,r=12)
    for x in (8,14,20,26): c.form(O(x-5,36+(x-8)//-4,x+4,47),PALE,r=3,light=.3)
    c.line([(44,3),(50,8),(58,4),(66,6)],PALE[5]); c.moss([(58,10,6),(40,30,3)]); return c.tufts([(6,51),(36,52),(68,50)]).ground((2,42,73,54))
@sm
def skull_pole():
    c=Cv(30,66); c.form(L(3,(15,62),(15,16)),WOOD,r=2); c.form(O(6,2,24,19),BONE,r=7); c.form(P((10,15),(20,15),(19,23),(11,23)),BONE,r=3)
    c.oval((9,9,13,14),K); c.oval((17,9,21,14),K); c.line([(15,14),(15,16)],K); c.line([(12,20),(18,20)],BONE[0])
    for x,l in ((10,14),(20,18)): c.line([(15,28),(x,28+l)],h('ac473c'),2)
    c.form(L(2,(7,30),(23,28)),WOOD,r=1); return c.tufts([(10,64),(20,64)]).ground((6,58,24,65))
@sm
def eye_rock():
    c=Cv(58,48); c.form(P((4,44),(3,24),(14,8),(34,3),(50,14),(55,44)),STONE,r=14)
    c.poly([(12,26),(20,18),(30,15),(40,18),(47,26),(38,33),(28,35),(18,32)],h('f4eeda')); c.oval((22,17,37,33),h('386572')); c.oval((26,21,33,29),K); c.dot(27,22,h('f4eeda')); c.line([(12,26),(20,18),(30,15),(40,18),(47,26)],K); return c.tufts([(6,46),(50,46)]).ground((2,36,57,47))
@sm
def bathtub():
    c=Cv(68,48); W=[h(x) for x in ('6d7472','8d9691','b0b8b1','cfd4cb','e4e6dc','f6f5ec')]
    c.form(P((4,16),(64,16),(58,38),(48,42),(18,42),(9,38)),W,r=10); c.oval((3,9,65,23),W[4]); c.oval((7,11,61,21),h('35532f'))
    r=random.Random(4)
    for i in range(34): x,y=r.randint(10,58),r.randint(3,18); c.line([(x,16),(x,y)],LEAF[r.choice((3,4,5))]); c.d.rectangle((x-1,y-1,x,y),fill=h(r.choice(('e6a0b4','ffd56c','f4eeda','a88ad0','d26f50'))))
    for x in (17,49): c.line([(x,42),(x-2,46)],h('bd8c3e'),3)
    return c.ground((6,38,62,47))
@sm
def ladder():
    c=Cv(40,92); c.form(L(3,(8,88),(15,4)),GREY,r=2); c.form(L(3,(30,88),(27,2)),GREY,r=2)
    for i in range(8): y=80-i*10; c.line([(9+i*.8,y),(30-i*.35,y+1)],GREY[3],2); c.line([(9+i*.8,y+2),(30-i*.35,y+3)],GREY[0])
    return c.tufts([(6,90),(32,90)]).ground((3,82,37,91))
@sm
def bottle_stick():
    c=Cv(56,74); 
    for p in (((28,70),(28,34),(26,10)),((28,46),(12,24)),((28,42),(44,20)),((27,30),(18,8)),((28,34),(38,8))): c.form(L(3,*p),GREY,r=2)
    for x,y,col in ((26,6,'4c8886'),(11,20,'82a54a'),(45,16,'c45a2a'),(17,4,'79aea2'),(39,4,'9ba7b6')): k=h(col); c.poly([(x-3,y+9),(x-3,y+2),(x-1,y),(x-1,y-3),(x+1,y-3),(x+1,y),(x+3,y+2),(x+3,y+9)],k); c.line([(x-2,y+2),(x-2,y+7)],h('f4eeda')); c.line([(x+3,y+2),(x+3,y+9)],tuple(v//2 for v in k))
    return c.tufts([(24,72),(34,72)]).ground((18,64,40,73))

CL={}
def cl(f): CL[f.__name__]=f().im; return f
@cl
def c_shoe():
    c=Cv(16,11); c.poly([(2,2),(6,2),(7,5),(13,7),(13,8),(2,8)],h('ac473c')); c.line([(2,9),(13,9)],K); c.line([(2,2),(6,2)],h('7c3035')); c.dot(8,6,h('f4eeda')); return c.ground((1,7,15,10))
@cl
def c_tooth():
    c=Cv(15,13); c.form(P((2,10),(7,1),(12,10)),BONE,r=3); return c.ground((1,8,14,12),50)
@cl
def c_shroom():
    c=Cv(26,24); shroom(c,9,21,.8); shroom(c,19,23,.45); return c.ground((2,18,24,23),50)
@cl
def c_ribbon():
    c=Cv(16,30); c.form(L(2,(8,27),(8,5)),WOOD,r=1); c.line([(8,8),(13,10),(12,15)],h('ac473c'),2); c.line([(8,8),(4,13)],h('ac473c'),2); return c.tufts([(8,29)]).ground((3,25,13,29),50)
@cl
def c_chip():
    c=Cv(24,18); c.form(P((3,15),(4,7),(10,3),(18,6),(21,15)),STONE,r=5); c.line([(8,8),(12,6),(15,9),(12,12)],STONE[0]); return c.tufts([(4,17),(20,17)]).ground((1,12,23,17),50)
@cl
def c_finger():
    c=Cv(24,14); c.form(L(7,(6,9),(18,6)),PALE,r=4); c.form(O(14,3,20,8),PALE,r=2,light=.9,rim=False); return c.ground((2,9,23,13),50)
@cl
def c_plank():
    c=Cv(26,14); c.form(P((2,9),(20,3),(24,6),(5,12)),GREY,r=2); c.dot(7,9,K); c.dot(19,5,K); return c.ground((2,9,25,13),50)
@cl
def c_marker():
    c=Cv(12,22); c.form(P((2,19),(3,6),(6,2),(9,6),(10,19)),STONE,r=4); c.line([(5,8),(5,12)],PALE[5]); c.line([(7,8),(7,12)],PALE[5]); return c.tufts([(6,21)]).ground((1,16,11,21),50)
@cl
def c_redbush():
    c=Cv(26,22)
    for p in (((13,20),(12,10),(6,3)),((13,14),(20,5)),((12,12),(3,10)),((13,16),(23,13))): c.form(L(2,*p),RED,r=1)
    return c.ground((5,17,21,21),50)
@cl
def c_step():
    c=Cv(24,12); c.form(O(2,2,21,10),PALE,r=3); return c
if __name__=='__main__':
    import os; os.makedirs('art',exist_ok=True); W=1230; sheet=Image.new('RGB',(W,1500),(118,136,72)); x=y=10; rowh=0
    for n,im in {**ART,**SM,**CL}.items():
        im.save(f'art/{n}.png'); b=im.resize((im.width*2,im.height*2),Image.NEAREST)
        if x+b.width>W: x=10; y+=rowh+10; rowh=0
        sheet.paste(b,(x,y),b); x+=b.width+10; rowh=max(rowh,b.height)
    sheet.crop((0,0,W,y+rowh+10)).save('sheet.png')
