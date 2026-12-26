#!/usr/bin/env python3
"""Paints art/title/beach_4_frames.png, the day picture of the title menu (from art-lab/menu-look).
The palms are not in it: scripts/title_menu.gd draws them, so they move."""
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
W,H=640,360
def op(p): return Image.open(ROOT/p).convert('RGBA')
BAY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
def bay(h=H,w=W): return np.tile(BAY,(h//4+1,w//4+1))[:h,:w]
def hexc(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))
def noise(seed,scales,h=H,w=W):
    r=np.random.default_rng(seed);t=np.zeros((h,w))
    for s,a in scales:
        g=Image.fromarray(r.random((h//s+3,w//s+3)).astype('float32')).resize(((w//s+3)*s,(h//s+3)*s),3);t+=(np.array(g)[:h,:w]-.5)*a
    return t
# the feet of the palms and how wide their shade is: the same spots as PALM_AT in scripts/title_menu.gd
PALM_FEET=((96,204,10),(58,232,16),(612,214,16),(108,286,22),(28,298,24),(540,326,10))
def shore(seed=5,ph=0):
    yy,xx=np.mgrid[0:H,0:W].astype(float)
    line=150+22*np.sin(xx/83+.6)+10*np.sin(xx/37+2)-.06*(xx-320)+noise(seed,[(40,14),(16,5)])
    d=line-yy+2.2*np.sin(ph*np.pi/2)*(line-yy<26)*(line-yy>-14)  # + = sea; ph 0..3 moves the surf
    # a second, broken line of reef far out
    reef=46+10*np.sin(xx/60)+noise(seed+1,[(50,26),(20,10)])
    rd=np.abs(yy-reef);gap=noise(seed+2,[(90,1.6),(30,.6)])
    depth=np.where(d>0,d,0)+noise(seed+3,[(30,14),(12,6)])*np.clip(d/40,0,1)
    rd=rd+np.clip(-gap*60,0,90)
    depth=np.where(d>30,np.minimum(depth,30+rd*2.6),depth)
    B=bay();pal=[hexc(c) for c in ('96cec4','4ea4ac','2c7c98','1f5c80','1a4e70')]
    lv=np.interp(depth,[0,14,30,58,105],[0,1,2,3,4]);i=np.floor(lv+(B-.5)*.55+.5).clip(0,4).astype(int)
    rgb=np.array(pal)[i].astype(int)
    r=np.random.default_rng(9)
    for _ in range(170):
        x,y=r.integers(0,W-12),r.integers(0,150)
        n=r.integers(3,10)
        if depth[y,x]>42: rgb[y,x:x+n]=hexc('48708e' if r.random()<.4 else '488eaa')
    # coral and foam on the reef
    on=(rd<8)&(gap>-.12)&(d>45);cn=r.random((H,W))
    for c,t in (('c0604e',.975),('d98a5a',.988),('2a5a5e',.93)):
        k=on&(cn>t)&(cn<t+.012);rgb[k]=hexc(c);rgb[np.roll(k,1,1)]=hexc(c)
    f=on&(np.abs(yy-reef+5)<1.2)&(noise(4,[(9,1)])>.02);rgb[f]=hexc('dcece4')
    # beach
    wet=d<=0;sand=np.array([hexc('e4cf9e'),hexc('dcc592'),hexc('ecd6a4')])
    sn=noise(seed+7,[(60,1),(24,.7),(9,.3)]);si=np.where(sn+(B-.5)*.3>.18,2,np.where(sn+(B-.5)*.3<-.2,1,0))
    rgb[wet]=sand[si][wet]
    k=wet&(d>-13-(B-.5)*5);rgb[k]=hexc('d0b684')
    k=wet&(d>-6-(B-.5)*3);rgb[k]=hexc('bfa474')
    f=np.abs(d-1)<2.2+noise(8,[(14,2)]);rgb[f]=hexc('f4f0dc')
    f=(np.abs(d-10-1.5*np.cos(ph*np.pi/2)+1.5)<1.1)&(noise(18,[(18,1)])>-.02);rgb[f]=hexc('dcece4')
    r=np.random.default_rng(3)
    for _ in range(420):
        x,y=r.integers(1,W-3),r.integers(150,H-1)
        if d[y,x]<-16: rgb[y,x:x+r.integers(1,3)]=hexc('c9ae7c' if r.random()<.6 else 'f6e6bc')
    im=Image.fromarray(rgb.astype('uint8')).convert('RGBA');return im,d
def ell(im,cx,cy,rx,ry,c=(70,52,40),a=95):
    yy,xx=np.mgrid[0:H,0:W];v=((xx-cx)/rx)**2+((yy-cy)/ry)**2;k=v<.72+bay()*.4
    o=np.zeros((H,W,4),'uint8');o[k]=(*c,a);im.alpha_composite(Image.fromarray(o))
def put(im,p,x,y,flip=False,base=None):
    s=p if isinstance(p,Image.Image) else op(p)
    if flip:s=s.transpose(0)
    im.alpha_composite(s,(x,y)) if x>=0 and y>=0 else im.paste(s,(x,y),s)
    return s
def scene(ph=0):
    im,d=shore(ph=ph)
    W_='art/wreck/A_island_hopper/'
    # tail and wing out in the shallows, body aground, nose up the beach
    def wade(p,x,y,cut):
        # sits on the bottom: a little of it shows under water, and foam goes right along the waterline
        s=op(p);a=np.array(s);h,w=a.shape[:2];yy,xx=np.mgrid[0:h,0:w]
        line=np.round(h-cut+np.sin(xx/5.));al=a[...,3]>0
        k=(yy>line)&al;a[k,:3]=(a[k,:3]*.4+np.array(hexc('3f93a2'))*.6).astype('uint8')
        a[yy>line+3]=0
        im.alpha_composite(Image.fromarray(a),(x,y))
        cols=np.where(al.any(0))[0]
        for q in range(cols.min()-4,cols.max()+5):
            ly=int(round(h-cut+np.sin(q/5.)));c=min(max(q,cols.min()),cols.max())
            if al[min(max(ly-1,0),h-1),c] and q==c or not cols.min()<=q<=cols.max():
                for dy,col in ((0,'f4f0dc'),(1,'dcece4' if q%3 else '96cec4')):
                    X,Y=x+q,y+ly+dy+(dy and 0)
                    if 0<=X<W: im.putpixel((X,Y),(*hexc(col),255))
    def rest(name,x,y,sprite=None):
        # a piece on the sand: its shadow lies right under its lowest pixels
        s=sprite or op(W_+name);al=np.array(s)[...,3]>0
        cols=np.where(al.any(0))[0];low=np.array([np.where(al[:,c])[0].max() for c in cols])
        sh=np.zeros((H,W,4),'uint8')
        for c,l in zip(cols,low):
            for d in range(-3,4):
                X,Y=x+c+4,y+l+d
                if 0<=X<W and 0<=Y<H and (d<2 or (X+Y)%2): sh[Y,X]=(70,52,40,95)
        im.alpha_composite(Image.fromarray(sh));im.alpha_composite(s,(x,y))
    wade(W_+'tail.png',548,62,16)
    wade(W_+'wing.png',404,112,8)
    rest('body.png',474,166)
    rest('cockpit.png',436,226)
    e=np.array(op(W_+'engine.png'));yy,xx=np.mgrid[0:e.shape[0],0:e.shape[1]]
    sandy=(e[...,0]>170)&(e[...,1]>140)&(e[...,2]<170)&(yy>e.shape[0]-22)&(xx<24)   # the loose sand at its foot
    e[sandy]=0
    rest('engine.png',570,228,Image.fromarray(e))
    
    # jungle edge along the bottom
    can=Image.open(ROOT/'tools/title_art/jungle.png').convert('RGBA').resize((480,270),0)
    c2=Image.new('RGBA',(W,H));c2.paste(can,(0,90));c2.paste(can,(480,90))
    yy,xx=np.mgrid[0:H,0:W].astype(float)
    side=np.minimum(xx,W-xx)
    edge=362-np.clip((190-side)/190,0,1)**1.5*(62+20*(xx>320))+noise(31,[(26,20),(10,8)])
    g=yy-edge
    gr=np.array(im);B=bay()
    k=g>-15+B*7;gr[k,:3]=hexc('8f9a5a');k=g>-8+B*5;gr[k,:3]=hexc('5f7a3c');im=Image.fromarray(gr)
    a=np.array(c2);a[...,3]=np.where(g>0,255,0);c2=Image.fromarray(a);
    sh=Image.new('RGBA',(W,H),(30,30,40,0));sh.putalpha(c2.getchannel('A').point(lambda v:v*90//255));im.alpha_composite(sh.crop((0,5,W,H)),(0,0)) 
    im.alpha_composite(c2)
    for x,y,rx in PALM_FEET: ell(im,x+rx//2+2,y-1,rx,max(3,rx//4))
    for p,x,y in (('art/debris/suitcase_open.png',424,292),('art/debris/suitcase_shut.png',204,186),('art/debris/seats.png',400,246),('art/debris/scraps.png',470,292),('art/shore/shells.png',188,232),('art/shore/seaweed_1.png',232,176),('art/shore/seaweed_2.png',398,190),('art/wood/driftwood_1.png',196,298),('art/plants/beach_vine_1.png',176,322),('art/plants/beach_shrub_1.png',440,322),('art/rocks/rock_group_2.png',126,176),('art/ground/sand_ripples.png',200,240),('art/ground/sand_ripples.png',400,320)): put(im,p,x,y)
    ell(im,178,216,9,3);return im

if __name__=='__main__':
    strip=Image.new('RGBA',(W,H*4))
    for p in range(4): strip.paste(scene(p),(0,H*p))
    strip.convert('RGB').save(ROOT/'art/title/beach_4_frames.png')
