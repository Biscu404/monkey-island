"""Mock-ups for the flag and grave plan. Drawings are rasterised on the real grid sizes, then blown up."""
from PIL import Image, ImageDraw
import math, random, zlib
OUT='/mnt/project-files/flags-and-graves/'
PX=2.25                       # screen pixels per world unit at 1080p
INK=(34,30,26);RED=(163,41,41)
def monkey(d,s,ox=0,oy=0):    # design grid 64 x 44, s = scale to the real grid
    e=lambda x0,y0,x1,y1,c:d.ellipse([ox+x0*s,oy+y0*s,ox+x1*s,oy+y1*s],fill=c)
    w=max(1,round(3*s))
    for a,b in(((12,8),(42,37)),((42,8),(12,37))): d.line([ox+a[0]*s,oy+a[1]*s,ox+b[0]*s,oy+b[1]*s],fill=3,width=w)
    e(13,14,21,23,1);e(33,14,41,23,1);e(17,8,37,30,1);e(20,13,34,28,0)
    e(22,16,25,20,1);e(29,16,32,20,1);d.line([ox+23*s,oy+24*s,ox+31*s,oy+24*s],fill=1,width=max(1,round(s)))
def cut(kind,w,h):
    def keep(x,y):
        u,v=x/w,abs((y+.5)/h-.5)*2
        if kind=='swallow': return u<.72+.28*v
        if kind=='pennant': return v<1-u*.95
        if kind=='torn': return u<.86+.10*math.sin(y*44/h*.9)+.05*math.sin(y*44/h*2.3)
        return True
    return keep
def cloth(w,h,kind,art=True,seed=3):
    s=w/64;p=Image.new('L',(w,h),0)
    if art: monkey(ImageDraw.Draw(p),s)
    r=random.Random(seed);im=Image.new('RGBA',(w,h));k=cut(kind,w,h);cols={1:INK,3:RED}
    for y in range(h):
        for x in range(w):
            if not k(x,y): continue
            b=(206,186,128) if (x//max(1,round(3*s))+y//max(1,round(3*s)))%2 else (194,172,114)
            if r.random()<.06:b=(180,158,102)
            edge=not(k(x+1,y) and x+1<w and k(x,y+1) and y+1<h and k(x,y-1) and y>0)
            c=cols.get(p.getpixel((x,y)),b)
            if edge:c=tuple(int(q*.6) for q in c)
            im.putpixel((x,y),c+(255,))
    return im
def wave(im,t):
    w,h=im.size;s=w/64;o=Image.new('RGBA',(w,h+round(8*s)))
    for x in range(w):
        u=x/w;dy=round((math.sin(u*7-t)*2.4*u+2.6)*s);col=im.crop((x,0,x+1,h))
        sh=math.cos(u*7-t)*u
        col=col.point(lambda v:v) if abs(sh)<.35 else Image.merge('RGBA',[c.point(lambda v,f=1+.13*sh:min(255,int(v*f))) for c in col.split()[:3]]+[col.split()[3]])
        o.paste(col,(x,dy))
    return o
def up(im,k): return im.resize((round(im.width*k),round(im.height*k)),Image.NEAREST)
def pole():
    im=Image.new('RGBA',(5,54));d=ImageDraw.Draw(im);d.rectangle([1,0,3,53],fill=(104,68,42));d.line([1,1,1,53],fill=(146,98,60));d.line([0,1,0,53],fill=INK);d.line([4,1,4,53],fill=INK);d.line([1,0,3,0],fill=INK);return im
def shadow(bg,x,y,w,h):
    s=Image.new('RGBA',bg.size);ImageDraw.Draw(s).ellipse([x-w,y-h,x+w,y+h],fill=(0,0,0,60));bg.alpha_composite(s)
def flag(bg,x,y,w,h,kind='swallow',t=1.,art=True):
    shadow(bg,x,y,20,6);p=up(pole(),2*PX);bg.alpha_composite(p,(int(x-p.width/2),int(y-p.height)))
    f=up(wave(cloth(w,h,kind,art),t),64/w*PX);bg.alpha_composite(f,(int(x+8),int(y-p.height+6)))
def board(w=32,h=30,art='palm'):
    im=Image.new('RGBA',(w,h));d=ImageDraw.Draw(im);r=random.Random(5)
    for x in range(w):
        top=round(((x-w/2+.5)/(w/2))**2*5)
        for y in range(top,h):
            c=(184,146,92) if (x//11)%2 else (172,134,82)
            if x%11==0:c=(120,86,52)
            if r.random()<.05:c=(150,112,68)
            if x in(0,w-1) or y in(top,h-1) or (y<8 and y<=round(((x-w/2+.5)/(w/2))**2*5)+0):c=(62,42,28)
            im.putpixel((x,y),c+(255,))
    if art=='palm':
        d.line([15,24,17,12],fill=INK,width=2)
        for a in((8,11),(10,6),(17,4),(25,7),(26,12)): d.line([17,11,a[0],a[1]],fill=INK,width=2)
        d.arc([4,20,28,30],200,340,fill=INK);d.rectangle([19,12,20,13],fill=RED)
    if art=='name':
        F={'M':'10001 11011 10101 10001 10001','A':'01110 10001 11111 10001 10001','Y':'10001 01010 00100 00100 00100'}
        for i,c in enumerate('MAYA'):
            for y,row in enumerate(F[c].split()):
                for x,b in enumerate(row):
                    if b=='1': im.putpixel((3+i*7+x,9+y),INK+(255,))
        d.line([6,19,26,19],fill=RED);d.ellipse([13,21,18,26],outline=INK)
    return im
def grave(bg,x,y,art,marker=True):
    m=Image.new('RGBA',(30,12));d=ImageDraw.Draw(m);d.ellipse([0,1,29,11],fill=(62,44,30));d.ellipse([1,1,28,9],fill=(112,80,52));d.ellipse([4,2,22,6],fill=(134,98,64))
    for a,b in((6,7),(14,5),(21,7),(11,8)):m.putpixel((a,b),(84,58,38))
    if marker:
        b=up(board(art=art),PX);p=ImageDraw.Draw(bg);p.rectangle([x-9,y-26,x+9,y-6],fill=(62,42,28));p.rectangle([x-5,y-26,x+5,y-6],fill=(120,86,52))
        bg.alpha_composite(b,(int(x-b.width/2),int(y-20-b.height)))
    g=up(m,2*PX);bg.alpha_composite(g,(int(x-g.width/2),int(y-g.height/2)+4))
def label(im,xy,t):
    from PIL import ImageFont
    f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',20)
    ImageDraw.Draw(im).text(xy,t,font=f,fill=(255,250,230),stroke_width=3,stroke_fill=INK,anchor='mm')
if __name__=='__main__':
    src=Image.open('/mnt/project-files/in-game.png').convert('RGBA')
    grass=src.crop((1055,60,1500,262));person=src.crop((695,300,780,405))
    def field(w,h):
        im=Image.new('RGBA',(w,h),(124,142,62,255));t=src.crop((1060,150,1140,240))
        for y in range(0,h,90):
            for x in range(0,w,80): im.paste(t if (x//80+y//90)%2 else t.transpose(0),(x,y))
        return im
    pw=person.load();key=pw[2,60]
    def man(bg,x,y):
        m=src.crop((708,312,766,392));px=m.load()
        for j in range(m.height):
            for i in range(m.width):
                r,g,b,_=px[i,j]
                if g>r+4 and g>b+20: px[i,j]=(0,0,0,0)
        shadow(bg,x,y,24,8);bg.alpha_composite(m,(int(x-m.width/2),int(y-m.height+2)))
    a=field(1200,400)
    for i,(w,h,t) in enumerate(((32,22,'A. 32 x 22'),(48,33,'B. 48 x 33'),(64,44,'C. 64 x 44'))):
        x=90+i*390;flag(a,x,330,w,h);man(a,x+200,330);label(a,(x+110,372),t)
    a.convert('RGB').save(OUT+'1-detail.png')
    b=field(1200,400)
    for i,(k,t,ar) in enumerate((('rect','uncut',False),('swallow','swallowtail',True),('pennant','pennant',True),('torn','torn edge',True))):
        x=70+i*290;flag(b,x,330,64,44,k,1+i,ar);label(b,(x+80,372),t)
    b.convert('RGB').save(OUT+'2-shapes.png')
    c=field(1200,300)
    grave(c,170,220,None,False);label(c,(170,272),'buried, no marker')
    grave(c,480,220,'none');label(c,(480,272),'marker, blank');grave(c,760,220,'palm');grave(c,960,220,'name');label(c,(860,272),'drawn on');man(c,1100,220)
    c.convert('RGB').save(OUT+'3-graves.png')
    im=Image.new('L',(64,44));monkey(ImageDraw.Draw(im),1);raw=im.tobytes()
    r=random.Random(1);noisy=bytes(r.choice((0,1,2)) for _ in raw)
    print('flag bytes raw',len(raw),'typical',len(zlib.compress(raw)),'worst scribble',len(zlib.compress(noisy)))
    # how cutting works
    o=field(1200,330);K=5
    for i,t in enumerate(('1. Drag a line with the snips','2. The loose side turns dark','3. Let go: it falls off')):
        x=25+i*395;full=cloth(64,44,'rect');f=full if i<2 else cloth(64,44,'swallow')
        d=ImageDraw.Draw(o);d.rectangle([x-9,38,x,268],fill=(104,68,42),outline=INK)
        f=up(f,K)
        if i==1:
            k=cut('swallow',64,44);q=f.load()
            for yy in range(f.height):
                for xx in range(f.width):
                    if not k(xx//K,yy//K): q[xx,yy]=tuple(v//3 for v in q[xx,yy][:3])+(255,)
        o.alpha_composite(f,(x,43))
        if i<2:
            pts=[(x+320,43),(x+230,153),(x+320,263)]
            if i==0: pts=pts[:2]+[(x+270,204)]
            for (x0,y0),(x1,y1) in zip(pts,pts[1:]):
                n=int(math.hypot(x1-x0,y1-y0)//12)
                for j in range(n): 
                    u=j/n;v=(j+.55)/n;d.line([x0+(x1-x0)*u,y0+(y1-y0)*u,x0+(x1-x0)*v,y0+(y1-y0)*v],fill=(255,250,230),width=4)
        label(o,(x+165,302),t)
    o.convert('RGB').save(OUT+'4-cutting.png')
