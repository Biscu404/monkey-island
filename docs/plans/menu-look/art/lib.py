import re,numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
R='/home/user/monkey-island/';U='/mnt/user-data/uploads/Monkey Island/art-lab/';W,H=640,360
def op(p): return Image.open(p if p[0]=='/' else R+p).convert('RGBA')
def half(im): return im.resize((im.width//2,im.height//2),0)
BAY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
def bay(h=H,w=W): return np.tile(BAY,(h//4+1,w//4+1))[:h,:w]
def hexc(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))
_g={}
for m in re.finditer(r'"(\\?.)": Vector2i\((\d+), (\d+)\)',open(R+'scripts/pix_data.gd').read()): _g[m[1][-1]]=(int(m[2]),int(m[3]))
INK=op('art/ui/font.png');EDGE=op('art/ui/font_edge.png')
def tw(s,k=1): return (sum(_g.get(c,_g['?'])[1]+1 for c in s)-1)*k
def tint(im,c):
    a=np.array(im).astype(int);a[...,:3]=a[...,:3]*np.array(c)//255;return Image.fromarray(a.astype('uint8'))
def text(im,x,y,s,c='f0e2c4',edge=True,k=1):
    """x,y = top left; capital sits 2..10 rows below"""
    c=hexc(c)
    for grow,src in ((1,EDGE),(0,INK)):
        if grow and not edge: continue
        cx=x
        for ch in s:
            gx,gw=_g.get(ch,_g['?'])
            if ch!=' ':
                g=src.crop((gx-grow,1-grow,gx+gw+grow,14+grow))
                if not grow:g=tint(g,c)
                if k>1:g=g.resize((g.width*k,g.height*k),0)
                im.alpha_composite(g,(int(cx-grow*k),int(y-grow*k)))
            cx+=(gw+1)*k
def ctext(im,cx,cy,s,c='f0e2c4',edge=True,k=1): text(im,round(cx-tw(s,k)/2),cy-6*k,s,c,edge,k)
def nine(tex,m,w,h):
    o=Image.new('RGBA',(w,h));t=tex;tw_,th=t.size
    xs=[(0,m,0,m),(m,tw_-m,m,w-m),(tw_-m,tw_,w-m,w)];ys=[(0,m,0,m),(m,th-m,m,h-m),(th-m,th,h-m,h)]
    for a,b,c,d in xs:
        for e,f,g,j in ys:
            p=t.crop((a,e,b,f))
            for X in range(c,d,p.width):
                for Y in range(g,j,p.height): o.paste(p.crop((0,0,min(p.width,d-X),min(p.height,j-Y))),(X,Y))
    return o
PAPER=half(op('art/ui/paper.png'));FRAME=half(op('art/ui/wood_frame.png'));TAB=half(op('art/ui/tab.png'));TABON=half(op('art/ui/tab_on.png'))
DR=half(op('art/ui/drift.png'));DH=half(op('art/ui/drift_hot.png'));ROPE=half(op('art/ui/rope.png'))
def plank(w,hot=False,h=24):
    d=DH if hot else DR;o=Image.new('RGBA',(w,24));m=24
    o.paste(d.crop((0,0,w-m,24)),(0,0));o.paste(d.crop((200-m,0,200,24)),(w-m,0));return o
def shadow(im,spr,x,y,dx=2,dy=3,a=90):
    s=Image.new('RGBA',spr.size,(20,14,24,0));s.putalpha(spr.getchannel('A').point(lambda v:a if v>100 else 0));im.alpha_composite(s,(x+dx,y+dy))
def button(im,x,y,w,label,hot=False,sh=True,k=1):
    p=plank(w,hot) if w>100 else nine(TABON if hot else TAB,4,w,24)
    if sh: shadow(im,p,x,y)
    im.alpha_composite(p,(x,y));ctext(im,x+w/2,y+11,label,'3b2f2f' if hot else 'f0e2c4',not hot,k)
F='/tmp/w/YoungSerif-Regular.ttf'
def logo(sz1=30,sz2=42,ramp=('fff0c4','f7cb8b','f0a653'),edge='1b1030',drop=(14,48,76,255)):
    o=Image.new('RGBA',(320,110));y=4
    for s,sz in (('BEYOND',sz1),('THE REEF',sz2)):
        f=ImageFont.truetype(F,sz);l=Image.new('L',(320,110));d=ImageDraw.Draw(l);d.fontmode='1'
        b=d.textbbox((0,0),s,font=f,stroke_width=0);d.text((160-(b[0]+b[2])//2,y-b[1]),s,font=f,fill=255)
        m=np.array(l)>127;h=b[3]-b[1]
        e=np.zeros_like(m)
        for dx in range(-2,3):
            for dy in range(-2,3):
                if abs(dx)+abs(dy)<4:e|=np.roll(m,(dy,dx),(0,1))
        a=np.array(o);
        for q in (1,2,3):
            sh=np.roll(e,(q,q),(0,1));k=sh&(a[...,3]==0);a[k]=drop
        a[e]=(*hexc(edge),255)
        yy=(np.arange(110)-y)/h;lv=np.clip(yy*2.6-.55,0,1.99)
        B=bay(110,320);idx=(np.floor(lv[:,None]+B*.7)).astype(int).clip(0,2)
        cols=np.array([hexc(c) for c in ramp]);col=cols[idx];a[m,:3]=col[m];a[m,3]=255
        o=Image.fromarray(a);y+=h+9
    return o.crop(o.getbbox())
def noise(seed,scales,h=H,w=W):
    r=np.random.default_rng(seed);t=np.zeros((h,w))
    for s,a in scales:
        g=Image.fromarray(r.random((h//s+3,w//s+3)).astype('float32')).resize(((w//s+3)*s,(h//s+3)*s),3);t+=(np.array(g)[:h,:w]-.5)*a
    return t
def save(im,n,q=3): im.convert('RGB').resize((im.width*q,im.height*q),0).save(f'/tmp/w/{n}.png')
