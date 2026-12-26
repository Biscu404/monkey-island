"""Second look for the grave: set into the ground, shaded like the game's other wood, plus the falling animation.
Example art for the build thread, not game code. 1 pixel here = 1 world unit."""
from PIL import Image, ImageDraw, ImageFont
import math, random
from mock import INK, RED, board as oldboard, up
import mock
OUT=mock.OUT
# wood from art/builds/sign.png and chest.png, one step darker so it sits with the earth
HI=(200,167,104);LT=(180,142,90);MD=(160,121,74);SH=(132,94,58);DK=(100,70,45);OL=(58,40,28)
E_OL=(58,40,28);E_D=(84,58,38);E_M=(112,80,52);E_L=(134,98,64);E_H=(150,112,74)
MOSS=((84,104,48),(108,128,58))
W,H=32,42                      # the board; the lowest 12 rows are under the earth
def ink(art):
    im=Image.new('RGBA',(32,30));d=ImageDraw.Draw(im)
    if art=='palm':
        d.line([15,25,17,12],fill=INK,width=2)
        for a in((8,12),(10,7),(17,5),(24,7),(26,12)): d.line([17,11,a[0],a[1]],fill=INK,width=2)
        d.arc([5,21,27,30],200,340,fill=INK);d.rectangle([19,12,20,13],fill=RED)
    if art=='name':
        F={'M':'10001 11011 10101 10001 10001','A':'01110 10001 11111 10001 10001','Y':'10001 01010 00100 00100 00100'}
        for i,c in enumerate('MAYA'):
            for y,row in enumerate(F[c].split()):
                for x,b in enumerate(row):
                    if b=='1': im.putpixel((3+i*7+x,10+y),INK+(255,))
        d.line([6,19,25,19],fill=RED);d.ellipse([13,21,18,26],outline=INK)
    return im
def plank(art=None,moss=False):
    """The board in the game's 2-unit art pixels, the drawing in 1-unit pixels, shade laid over both."""
    r=random.Random(4);w,h=W//2,H//2;top=[3,2,1,1,0,0,0,0,0,0,0,0,1,1,2,3]
    im=Image.new('RGBA',(w,h))
    for x in range(w):
        for y in range(top[x],h):
            c=LT
            if x in(5,10): c=DK                       # gaps between three planks
            elif x in(1,6,11): c=HI if y<h*.45 else LT # lit left edge of each plank
            elif x in(4,9): c=MD
            elif x>=13: c=SH                           # the side turned away from the sun
            if c in(LT,MD) and r.random()<.13: c=MD if c==LT else SH
            if y==top[x]+1 and x not in(0,w-1): c=HI if x<12 else MD
            if y>=10 and c==LT and (x+y)%2: c=MD       # darker towards the ground
            if y>=13: c={HI:MD,LT:MD,MD:SH,SH:DK}.get(c,c)
            if x in(0,w-1) or y==top[x] or (x and top[x-1]>y) or (x<w-1 and top[x+1]>y): c=OL
            im.putpixel((x,y),c+(255,))
    im=im.resize((W,H),Image.NEAREST)
    if art:
        k=ink(art);p=k.load();q=im.load()
        for y in range(30):
            for x in range(32):
                if p[x,y][3] and q[x,y][3] and q[x,y][:3]!=OL:
                    a=.88;q[x,y]=tuple(int(p[x,y][i]*a+q[x,y][i]*(1-a)) for i in range(3))+(255,)
    if moss:
        q=im.load();m=random.Random(9)
        for x in range(0,W,2):
            t=min((y for y in range(H) if q[x,y][3]),default=0);n=2*m.choice((0,1,2,3) if x<20 else (0,0,1))
            for y in range(t,t+n):
                for i in(0,1): q[x+i,y]=MOSS[(x//2+y//2)%2]+(255,)
        for x,y in((2,24),(4,26),(2,28),(26,24),(4,28)):
            for i in range(4): q[x+i%2,y+i//2]=MOSS[0]+(255,)
    return im
MW,MH=30,13
def mound():
    r=random.Random(2);im=Image.new('RGBA',(MW,MH))
    for y in range(MH):
        for x in range(MW):
            u=(x-MW/2+.5)/(MW/2);v=(y-MH/2+.5)/(MH/2);q=u*u+v*v+r.uniform(-.07,.07)
            if q>1: continue
            c=E_OL if q>.86 and v>-.2 else E_D if v>.35 or q>.86 else E_M if v>-.35 or u>.45 else E_L
            if r.random()<.08:c=E_D if c==E_M else E_H if c==E_L else c
            im.putpixel((x,y),c+(255,))
    return im
def lip():
    """The heap of earth in front of the board: this is what makes it stand IN the ground."""
    r=random.Random(6);im=Image.new('RGBA',(20,6))
    hgt=[1,2,3,3,4,4,3,4,5,4,4,5,4,3,4,4,3,3,2,1]
    for x,h in enumerate(hgt):
        for y in range(6-h,6):
            c=E_H if y==6-h and x<13 else E_L if y==6-h else E_M
            if y==5 or r.random()<.12:c=E_D if y==5 and r.random()<.4 else E_M
            im.putpixel((x,y),c+(255,))
    return im
def dark(bg,poly,a=70):
    s=Image.new('RGBA',bg.size);ImageDraw.Draw(s).polygon(poly,fill=(20,14,10,a));bg.alpha_composite(s)
def grave(bg,x,y,art=None,marker=True,moss=False,ang=0,fall=0.,gone=0):
    """x, y = middle of the mound. ang = tilt in degrees, fall 0..1 = tipping forward over the grave."""
    dark(bg,[(x-28,y+7),(x-20,y+14),(x+24,y+14),(x+33,y+6),(x+24,y)],45)
    m=mound().resize((MW*2,MH*2),Image.NEAREST);bg.alpha_composite(m,(x-MW,y-MH))
    if not marker:return
    base=y-1;b=plank(art,moss)
    if fall<=0:
        t=math.tan(math.radians(ang));dark(bg,[(x+14,base-9),(x+16,base+3),(x+29+int(t*20),base+1),(x+24+int(t*20),base-8)],85)
        c=Image.new('RGBA',(90,90));c.alpha_composite(b,(45-W//2,45-H+12))
        c=c.rotate(-ang,Image.NEAREST,center=(45,51));c=c.crop((0,0,90,51));bg.alpha_composite(c,(x-45,base-45-2))
    else:
        k=math.cos(math.radians(fall*158));vis=b.crop((0,0,W,H-12));n=max(3,int(abs(k)*(H-12)))
        f=vis.resize((W,n),Image.NEAREST)
        if k<0: f=f.transpose(Image.FLIP_TOP_BOTTOM);f=Image.blend(f,Image.merge('RGBA',[Image.new('L',f.size,v) for v in(70,48,32)]+[f.split()[3]]),.35)
        if k<0: dark(bg,[(x-14,base-10),(x+19,base-10),(x+19,base-10+n),(x+15,base-7+n),(x-14,base-7+n)],90)
        bg.alpha_composite(f,(x-W//2,base-n-2 if k>=0 else base-12))
    if fall>.4: return
    l=lip().resize((40,12),Image.NEAREST);bg.alpha_composite(l,(x-20,base-9))
PUFF=((206,186,150),(184,160,122),(158,132,98))
def dust(bg,x,y,t):
    """t 0..1. Round pixel puffs roll outwards, grow, then break up."""
    r=random.Random(8);lay=Image.new('RGBA',(80,60))
    for i in range(26):
        a=r.uniform(0,6.283);sp=r.uniform(.35,1);e=1-(1-min(1,t*1.5))**3
        cx=40+math.cos(a)*26*sp*e;cy=36+math.sin(a)*10*sp*e-9*t*sp;R=(2+3.6*r.random())*min(1,.45+t*3)*(1-max(0,t-.45)*1.7)
        if R<.8:continue
        for yy in range(int(cy-R),int(cy+R)+2):
            for xx in range(int(cx-R),int(cx+R)+2):
                q=((xx-cx)**2+(yy-cy)**2)/(R*R)
                if q<=1 and 0<=xx<80 and 0<=yy<60:
                    if t>.55 and (xx+yy)%2 and r.random()<(t-.5)*1.6:continue
                    lay.putpixel((xx,yy),PUFF[0 if (yy-cy)+(xx-cx)*.6<-R*.2 else 2 if q>.62 and yy>cy else 1]+(255,))
    lay=lay.resize((160,120),Image.NEAREST);bg.alpha_composite(lay,(x-80,y-72))
def grass(w,h):
    src=Image.open('/mnt/project-files/in-game.png').convert('RGB').crop((1060,150,1140,240)).resize((36,40),Image.NEAREST)
    im=Image.new('RGBA',(w,h))
    for y in range(0,h,40):
        for x in range(0,w,36): im.paste(src,(x,y))
    return im
def man(bg,x,y):
    m=Image.open('/mnt/project-files/in-game.png').convert('RGBA').crop((708,312,766,392));p=m.load()
    for j in range(m.height):
        for i in range(m.width):
            r,g,b,_=p[i,j]
            if g>r+4 and g>b+20:p[i,j]=(0,0,0,0)
    m=m.resize((26,35),Image.NEAREST);bg.alpha_composite(m,(x-13,y-33))
def text(im,xy,t):
    f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',22)
    ImageDraw.Draw(im).text(xy,t,font=f,fill=(255,250,230),stroke_width=3,stroke_fill=INK,anchor='mm')
if __name__=='__main__':
    K=3;a=grass(420,110)
    for x,ar,mo,an in((50,None,0,0),(130,'palm',0,0),(210,'name',0,0),(290,'palm',1,7)): grave(a,x,68,ar,moss=mo,ang=an)
    man(a,368,72);a=up(a,K)
    for x,t in((50,'blank'),(130,'drawn on'),(210,'with a name'),(290,'forgotten')): text(a,(x*K,310),t)
    a.convert('RGB').save(OUT+'5-grave-new-look.png')
    # wobble, wobble, fall, dust, gone
    seq=[(7,0,None)]*6
    for i in range(26): seq.append((7+(2+i*.42)*math.sin(i*.72),0,None))
    seq+=[(0,0,None)]+[(0,f,None) for f in(.06,.14,.27,.45,.7,1)]+[(0,.94,0.04),(0,1,.1)]
    seq+=[(0,1,.1+.05*i) for i in range(1,5)]+[(None,0,.3+.05*i) for i in range(1,14)]+[(None,0,None)]*10
    fr=[];bgd=grass(180,120)
    for ang,fall,t in seq:
        b=bgd.copy();man(b,150,84)
        if ang is not None:grave(b,80,78,'palm',moss=True,ang=ang,fall=fall)
        if t is not None:dust(b,80,88,t)
        fr.append(up(b,4).convert('RGB'))
    pal=fr[45].quantize(96,dither=0);g=[f.quantize(palette=pal,dither=0) for f in fr]
    g[0].save(OUT+'6-grave-falls.gif',save_all=True,append_images=g[1:],duration=70,loop=0)
    pick=[0,24,30,35,37,38,40,43,48,54,60];s=Image.new('RGB',(4*480,3*320))
    for n,i in enumerate(pick): s.paste(fr[min(i,len(fr)-1)].crop((80,120,720,480)).resize((480,270)),(n%4*480,n//4*320))
    s.save('/tmp/w/sheet.png');print(len(fr))
