import re, math, random
from PIL import Image, ImageDraw
import os
REPO=os.path.abspath(os.path.join(os.getcwd(),'..','..','..'))     # run from art-lab/skills-book/source
A=REPO+'/art'; OUT=os.getcwd()
src=open(REPO+'/scripts/pix_data.gd').read()
G={(c.replace('\\"','"').replace('\\\\','\\')):(int(x),int(w)) for c,x,w in re.findall(r'"((?:\\.|[^"\\])+)": Vector2i\((\d+), (\d+)\)',src)}
load=lambda p:Image.open(f'{A}/{p}').convert('RGBA')
FONT=load('ui/font.png'); EDGE=load('ui/font_edge.png')
INK=(59,47,47);SOFT=(122,100,80);LIGHT=(240,226,196);LSOFT=(196,173,134);GOLD=(255,216,132);DARK=(30,22,22)
COL=dict(foraging=(140,154,85),fishing=(111,151,171),building=(176,138,92),crafting=(168,138,98),fighting=(168,95,82),defence=(123,135,148),sneaking=(119,112,143),survival=(255,216,132))
# sample survivor
SK=['foraging','fishing','building','crafting','fighting','defence','sneaking']
NAME={k:k.title() for k in SK}; LV=dict(foraging=6,fishing=9,building=4,crafting=3,fighting=5,defence=2,sneaking=1)
XP=dict(foraging=(120,200),fishing=(190,275),building=(40,150),crafting=(100,125),fighting=(60,175),defence=(30,100),sneaking=(20,75))
SURV=7; SXP=(230,450)
STATS=[('Cast time','8.2 s','8.0 s'),('Catch chance','68%','70%'),('Fish stays fresh','+45%','+50%')]
W,H=640,360

def width(s): return max(sum(G.get(c,G['?'])[1]+1 for c in s)-1,0)
def text(im,x,y,s,col=INK,edge=False,k=1):
    for tex,grow,tint in ([(EDGE,1,None)] if edge else [])+[(FONT,0,col)]:
        cx=x
        for c in s:
            gx,gw=G.get(c,G['?'])
            if c!=' ':
                g=tex.crop((gx-grow,1-grow,gx+gw+grow,14+grow))
                if tint: s2=Image.new('RGBA',g.size,tint+(255,)); s2.putalpha(g.getchannel('A')); g=s2
                if k>1:g=g.resize((g.width*k,g.height*k),0)
                im.alpha_composite(g,(int(cx-grow*k),int(y-grow*k)))
            cx+=(gw+1)*k
def centre(im,x,y,s,col=INK,edge=False,k=1): text(im,x-width(s)*k//2,y,s,col,edge,k)
def right(im,x,y,s,col=INK,edge=False): text(im,x-width(s),y,s,col,edge)
def wrap(s,w):
    out=['']
    for word in s.split():
        t=(out[-1]+' '+word).strip()
        if width(t)>w and out[-1]: out.append(word)
        else: out[-1]=t
    return out

def nine(im,path,m,box):
    t=load(path);x0,y0,x1,y1=box;w,h=x1-x0,y1-y0;tw,th=t.size;r=Image.new('RGBA',(w,h))
    def fill(sx0,sy0,sx1,sy1,dx0,dy0,dx1,dy1):
        p=t.crop((sx0,sy0,sx1,sy1))
        if dx1<=dx0 or dy1<=dy0:return
        c=Image.new('RGBA',(dx1-dx0,dy1-dy0))
        for i in range(0,c.width,p.width):
            for j in range(0,c.height,p.height):c.paste(p,(i,j))
        r.paste(c,(dx0,dy0))
    xs=[(0,m,0,m),(m,tw-m,m,w-m),(tw-m,tw,w-m,w)];ys=[(0,m,0,m),(m,th-m,m,h-m),(th-m,th,h-m,h)]
    for a,b,c_,d in xs:
        for e,f,g,i in ys:fill(a,e,b,f,c_,g,d,i)
    im.alpha_composite(r,(x0,y0))
def paper(im,b): nine(im,'ui/paper.png',8,b)
def wood(im,b): nine(im,'ui/wood_frame.png',20,b)
def table(im,b): nine(im,'ui/tabletop.png',12,b)
def rect(im,b,fill=None,line=None,lw=1):
    l=Image.new('RGBA',im.size);d=ImageDraw.Draw(l);d.rectangle(b,fill=fill,outline=line,width=lw);im.alpha_composite(l)
def bar(im,x,y,w,h,share,col):
    rect(im,(x,y,x+w-1,y+h-1),(0,0,0,70)); 
    if share>0: rect(im,(x,y,x+max(1,int(w*share))-1,y+h-1),col+(255,))
def icon(im,k,cx,cy,s=1,tint=None):
    f=dict(foraging='items/berries.png',fishing='items/fish.png',building='items/stone_axe.png',crafting='items/flint_knife.png',fighting='items/flint_spear.png',survival='items/torch_lit.png').get(k)
    if f: g=load(f)
    else:
        g=Image.new('RGBA',(16,16));d=ImageDraw.Draw(g)
        if k=='defence':
            d.ellipse((1,1,14,14),fill=(150,112,70),outline=(45,32,28));d.ellipse((5,5,10,10),fill=(160,170,180),outline=(45,32,28))
        else:
            d.polygon([(1,8),(5,4),(10,4),(14,8),(10,11),(5,11)],fill=(225,215,195),outline=(45,32,28));d.ellipse((6,5,10,10),fill=(90,80,120),outline=(45,32,28))
    bb=g.getbbox();g=g.crop(bb)
    if tint: t=Image.new('RGBA',g.size,tint+(255,));t.putalpha(g.getchannel('A'));g=t
    g=g.resize((g.width*s,g.height*s),0); im.alpha_composite(g,(int(cx-g.width/2),int(cy-g.height/2)))
def base():
    random.seed(4);im=Image.new('RGBA',(W,H),(74,92,58,255));d=ImageDraw.Draw(im)
    for i in range(2600):
        x,y=random.randrange(W),random.randrange(H);d.rectangle((x,y,x+1,y+2),fill=random.choice([(66,83,52,255),(84,102,63,255)]))
    rect(im,(0,0,W,H),(0,0,0,110));return im
def share(k): return XP[k][0]/XP[k][1]
def save(im,n): im.convert('RGB').resize((W*2,H*2),0).save(f'{OUT}/{n}.png')
def stats(im,x,y,w,col=INK,soft=SOFT):
    text(im,x,y,'Now',soft);right(im,x+w-60,y,'',soft);right(im,x+w,y,'Next level',soft)
    for i,(a,b,c) in enumerate(STATS):
        yy=y+14+i*13;text(im,x,yy,a,col);right(im,x+w-70,yy,b,col);right(im,x+w,yy,c,col)

# 1 night sky
def m1():
    im=Image.new('RGBA',(W,H),(17,24,44,255));d=ImageDraw.Draw(im);random.seed(1)
    for i in range(420): d.point((random.randrange(W),random.randrange(270)),fill=random.choice([(90,104,140),(150,160,190),(60,72,108)]))
    d.ellipse((565,22,595,52),fill=(232,226,200));d.ellipse((556,17,586,47),fill=(17,24,44))
    d.rectangle((0,268,W,H),fill=(22,44,62))
    for i in range(160):
        x,y=random.randrange(W),random.randrange(272,H);d.line((x,y,x+random.randrange(3,10),y),fill=(38,68,88))
    d.polygon([(0,268),(80,240),(150,268)],fill=(10,16,24));d.polygon([(520,268),(590,232),(640,250),(640,268)],fill=(10,16,24))
    shapes=dict(foraging=[(0,40),(12,20),(30,26),(22,4),(44,0),(52,20),(40,40)],fishing=[(0,20),(16,6),(36,4),(52,18),(36,34),(16,32),(64,6),(62,34)],
      building=[(4,44),(16,30),(28,18),(38,6),(52,2),(54,18),(40,26)],crafting=[(0,30),(14,26),(26,14),(40,20),(52,8),(34,36),(18,42)],
      fighting=[(2,46),(14,34),(26,26),(36,16),(46,6),(54,0),(40,32)],defence=[(8,4),(28,0),(48,4),(46,26),(28,44),(10,26),(28,20)],sneaking=[(0,22),(18,8),(38,8),(56,22),(38,34),(18,34),(28,21)])
    pos=dict(foraging=(30,62),fishing=(150,26),building=(300,60),crafting=(420,24),fighting=(500,110),defence=(70,150),sneaking=(410,160))
    for k in SK:
        ox,oy=pos[k];sel=k=='fishing';s=1.35 if sel else 1
        pts=[(ox+x*s*1.2,oy+y*s*1.2) for x,y in shapes[k]];n=max(1,round(LV[k]/20*len(pts)*1.6))
        for i in range(len(pts)-1): d.line((pts[i],pts[i+1]),fill=COL[k] if i<n-1 else (48,60,96))
        for i,(x,y) in enumerate(pts):
            if i<n:
                d.line((x-3,y,x+3,y),fill=COL[k]);d.line((x,y-3,x,y+3),fill=COL[k]);d.rectangle((x-1,y-1,x+1,y+1),fill=(255,250,230))
            else:d.rectangle((x-1,y-1,x,y),fill=(96,108,140))
        cx=ox+int(32*s*1.2);centre(im,cx,oy+int(48*s*1.2)+3,f'{NAME[k]} {LV[k]}',GOLD if sel else LIGHT,True)
    # north star survival
    x,y=320,172
    for r,c in((16,(120,100,60)),(10,GOLD)): d.polygon([(x,y-r),(x+3,y-3),(x+r,y),(x+3,y+3),(x,y+r),(x-3,y+3),(x-r,y),(x-3,y-3)],fill=c)
    centre(im,320,190,f'Survival level {SURV}',GOLD,True);bar(im,270,206,100,3,SXP[0]/SXP[1],GOLD)
    rect(im,(14,270,625,348),(10,14,26,215),(120,130,170,255))
    text(im,26,276,'Fishing 9',GOLD);bar(im,26,292,150,4,share('fishing'),COL['fishing']);text(im,26,300,'190 / 275 XP',LSOFT)
    for i,l in enumerate(wrap('Casting at the fishing spots. Each lit star is a step you have earned.',170)):text(im,26,314+i*12,l,LSOFT)
    stats(im,250,276,350,LIGHT,LSOFT)
    centre(im,320,8,'Your skies',LIGHT,True)
    save(im,'1-night-sky')

# 2 living tree
def m2():
    im=base();d=ImageDraw.Draw(im)
    wood(im,(8,6,632,354));rect(im,(20,18,619,341),(150,190,196,255));d=ImageDraw.Draw(im)
    d.rectangle((20,308,619,341),fill=(214,190,132));
    for i in range(0,600,37): d.line((30+i,316+i%13,38+i,316+i%13),fill=(188,162,108))
    T=(104,74,50);TD=(60,42,32)
    def limb(p,w):
        for i in range(len(p)-1):
            d.line((p[i],p[i+1]),fill=TD,width=w+3);
        for i in range(len(p)-1):
            d.line((p[i],p[i+1]),fill=T,width=w);d.ellipse((p[i+1][0]-w//2,p[i+1][1]-w//2,p[i+1][0]+w//2,p[i+1][1]+w//2),fill=T)
    fx=lambda x:int(230+(x-300)*.82)
    limb([(fx(290),320),(fx(300),240),(fx(296),180),(fx(300),110)],26);
    limb([(224,320),(170,330)],7);limb([(230,320),(290,328)],7)
    br=dict(sneaking=[(298,270),(220,268),(120,286)],defence=[(298,235),(200,210),(90,224)],fighting=[(298,195),(210,156),(80,150)],
     crafting=[(300,270),(380,262),(480,282)],building=[(298,228),(390,206),(500,218)],fishing=[(298,185),(380,140),(510,126)],foraging=[(298,140),(240,86),(140,62)])
    random.seed(9)
    for k,p in br.items():
        p=[(fx(x),y) for x,y in p];limb(p,9)
        pts=[]
        for i in range(10):
            t=(i+1)/10*2; s=min(int(t),1); f=t-s
            pts.append((p[s][0]+(p[s+1][0]-p[s][0])*f, p[s][1]+(p[s+1][1]-p[s][1])*f))
        for i,(x,y) in enumerate(pts):
            on=(i+1)*2<=LV[k]; half=not on and i*2+1<=LV[k]
            y2=y+(-11 if i%2 else 11)
            d.line((x,y,x,y2),fill=TD)
            c=(94,132,66) if on else ((150,160,90) if half else (176,160,130))
            d.ellipse((x-7,y2-5,x+7,y2+5),fill=c,outline=(48,66,40) if on or half else (120,108,88));
            if on:d.line((x-4,y2,x+4,y2),fill=(140,176,90))
        ex,ey=p[-1];left=ex<230;bx=ex-70 if left else ex-4
        bx=max(26,min(bx,350));by=ey-38 if k!='sneaking' and k!='crafting' else ey+2
        if k=='crafting': by=ey+8
        if k=='sneaking': by=ey+6
        paper(im,(bx,by,bx+82,by+22));icon(im,k,bx+10,by+11);text(im,bx+20,by+4,f'{NAME[k]} {LV[k]}' if k!='foraging' else 'Foraging 6');d=ImageDraw.Draw(im)
        if k=='fishing':rect(im,(bx-2,by-2,bx+84,by+24),None,GOLD+(255,),2);d=ImageDraw.Draw(im)
    for x,y in [(282,104),(318,100),(300,82)]+[(264,96),(338,108),(300,58),(276,66),(324,70),(340,80)][:SURV-3]:
        x=fx(x);d.ellipse((x-11,y-11,x+11,y+11),fill=(122,82,48),outline=TD);d.ellipse((x-6,y-6,x-2,y-2),fill=(176,128,80))
    paper(im,(172,24,288,50));centre(im,230,29,f'Survival level {SURV}');bar(im,182,44,96,3,SXP[0]/SXP[1],(200,150,50))
    paper(im,(442,24,612,300));icon(im,'fishing',460,40,2);text(im,480,32,'Fishing 9',k=1)
    bar(im,454,62,146,5,share('fishing'),COL['fishing']);text(im,454,70,'190 / 275 XP',SOFT)
    text(im,454,92,'Now',SOFT);right(im,600,92,'Next level',SOFT)
    for i,(a,b,c) in enumerate(STATS): text(im,454,110+i*30,a,SOFT);text(im,454,122+i*30,b);right(im,600,122+i*30,c)
    for i,l in enumerate(wrap('Each leaf is one level. Green leaves are grown, dry ones are still to come.',146)):text(im,454,214+i*13,l,SOFT)
    save(im,'2-living-tree')

# 3 field journal
def m3():
    im=base();wood(im,(14,8,626,352));paper(im,(30,22,318,338));paper(im,(322,22,610,338));d=ImageDraw.Draw(im)
    rect(im,(314,22,326,338),(0,0,0,45));d=ImageDraw.Draw(im)
    for i,k in enumerate(SK+['survival']):
        y=26+i*38;c=(214,196,160) 
        d.rectangle((608,y,628 if k!='fishing' else 636,y+32),fill=COL[k],outline=INK);icon(im,k,620 if k!='fishing' else 626,y+16)
        d=ImageDraw.Draw(im)
    text(im,44,32,'Fishing',k=3);text(im,46,74,'Level 9 of 20',SOFT)
    # sketch
    paper(im,(206,40,300,120));rect(im,(208,42,298,118),None,SOFT+(255,));icon(im,'fishing',253,80,4);rect(im,(236,36,270,46),(200,180,120,190));d=ImageDraw.Draw(im)
    for i,l in enumerate(wrap('"Cast where the water darkens. My hands know the rod better than they did."',150)):text(im,46,92+i*13,l,SOFT)
    text(im,46,170,'Notches to the next level');
    for i in range(11):
        x=46+i*13+(i//5)*8
        if i<7:d.line((x,188,x+2,206),fill=INK,width=2)
        else:d.line((x,188,x+2,206),fill=(190,170,132),width=1)
    d.line((42,202,108,190),fill=INK,width=2);text(im,218,192,'190 / 275',SOFT)
    text(im,46,224,'Levels')
    for i in range(20):
        x=46+(i%10)*25;y=244+(i//10)*28
        d.ellipse((x,y,x+18,y+18),outline=SOFT,fill=COL['fishing'] if i<9 else None);centre(im,x+9,y+3,str(i+1),LIGHT if i<9 else SOFT,i<9);d=ImageDraw.Draw(im)
    text(im,340,34,'What it has made me');d.line((340,50,590,50),fill=SOFT)
    stats(im,340,58,250)
    text(im,340,134,'The rest of me');d.line((340,150,590,150),fill=SOFT)
    for i,k in enumerate(SK):
        y=156+i*18;icon(im,k,348,y+7);text(im,362,y,NAME[k]);bar(im,450,y+5,110,4,share(k),COL[k]);right(im,590,y,str(LV[k]));d=ImageDraw.Draw(im)
    rect(im,(340,286,590,328),(0,0,0,25),INK+(255,));text(im,348,290,f'Survival level {SURV}');right(im,582,290,'230 / 450',SOFT)
    bar(im,348,307,234,4,SXP[0]/SXP[1],(196,142,48));text(im,348,313,'Level 9 refills give 9 points.',SOFT)
    save(im,'3-field-journal')

# 4 cards
def m4():
    im=base();table(im,(6,6,634,354))
    centre(im,320,14,'Your hand',LIGHT,True)
    for i,k in enumerate(SK):
        sel=k=='fishing';x=18+i*87;y=40 if not sel else 30
        wood_c=tuple(int(c*.55) for c in COL[k])
        rect(im,(x+3,y+4,x+83,y+194),(0,0,0,90));paper(im,(x,y,x+80,y+190))
        rect(im,(x,y,x+80,y+190),None,(GOLD if sel else wood_c)+(255,),3 if sel else 2)
        rect(im,(x+6,y+24,x+74,y+104),COL[k]+(255,),wood_c+(255,),2)
        d=ImageDraw.Draw(im)
        for r in range(30,4,-9): d.ellipse((x+40-r,y+64-r,x+40+r,y+64+r),outline=tuple(min(255,c+35) for c in COL[k]))
        icon(im,k,x+40,y+64,4 if k not in('building','crafting','fighting') else 3)
        centre(im,x+40,y+6,NAME[k]);centre(im,x+40,y+110,str(LV[k]),INK,False,3)
        bar(im,x+10,y+148,60,4,share(k),wood_c)
        short=dict(foraging='Picks faster',fishing='Better casts',building='Fells faster',crafting='Tools last',fighting='Hits harder',defence='Wider block',sneaking='Harder to see')[k]
        for j,l in enumerate(wrap(short,72)):centre(im,x+40,y+160+j*12,l,SOFT)
    paper(im,(18,240,398,342));text(im,30,246,'Fishing 9    190 / 275 XP');stats(im,30,264,356)
    wood(im,(406,236,624,346));paper(im,(416,246,614,336));icon(im,'survival',436,276,2)
    text(im,456,252,'Survival level');text(im,456,266,str(SURV),k=3);bar(im,428,312,174,5,SXP[0]/SXP[1],(196,142,48));text(im,428,320,'Refill: 8 points',SOFT)
    save(im,'4-skill-cards')

# 5 trail map
def m5():
    im=base();wood(im,(8,6,632,354));nine(im,'ui/map_paper.png',24,(20,18,620,342));d=ImageDraw.Draw(im)
    def blob(cx,cy,rx,ry,c,seed):
        random.seed(seed);pts=[(cx+math.cos(a/28*6.283)*rx*random.uniform(.9,1.08),cy+math.sin(a/28*6.283)*ry*random.uniform(.9,1.08)) for a in range(28)];d.polygon(pts,fill=c,outline=SOFT)
    blob(320,182,262,148,(214,196,140),2);blob(320,182,238,130,(150,166,100),3);blob(320,176,120,70,(122,142,82),5)
    d.polygon([(284,190),(320,128),(356,190)],fill=(150,130,108),outline=INK);d.polygon([(308,148),(320,128),(332,148),(322,142)],fill=LIGHT)
    ends=dict(foraging=(120,96),fishing=(128,262),building=(320,52),crafting=(520,100),fighting=(538,246),defence=(420,304),sneaking=(226,308))
    for k,(ex,ey) in ends.items():
        sx,sy=320,184;mx,my=(sx+ex)/2+(ey-sy)*.18,(sy+ey)/2-(ex-sx)*.12
        q=lambda t:((1-t)**2*sx+2*t*(1-t)*mx+t*t*ex,(1-t)**2*sy+2*t*(1-t)*my+t*t*ey)
        for i in range(1,21):
            x,y=q(.12+i/20*.8);on=i<=LV[k];r=4 if i%5==0 else 2
            d.ellipse((x-r,y-r,x+r,y+r),fill=COL[k] if on else (226,212,170),outline=INK if on or i%5==0 else SOFT)
        x,y=q(.12+LV[k]/20*.8);d.line((x,y,x,y-13),fill=INK);d.polygon([(x,y-13),(x+9,y-10),(x,y-7)],fill=(190,70,60))
        lx=max(30,min(ex-42,520));ly=ey-22 if ey<170 else ey+4
        ly=min(ly,314)
        paper(im,(lx,ly,lx+92,ly+22));icon(im,k,lx+10,ly+11);text(im,lx+21,ly+4,f'{NAME[k]} {LV[k]}');d=ImageDraw.Draw(im)
        if k=='fishing':rect(im,(lx-2,ly-2,lx+94,ly+24),None,(200,140,40,255),2);d=ImageDraw.Draw(im)
    d.ellipse((298,188,342,232),fill=(90,66,48),outline=INK);icon(im,'survival',320,207,2);centre(im,320,234,f'Survival {SURV}',LIGHT,True)
    paper(im,(26,24,214,66));text(im,34,28,'Trails up the island');text(im,34,44,'Big dots: levels 5, 10, 15, 20',SOFT)
    paper(im,(446,24,614,80));text(im,454,28,'Fishing 9');bar(im,454,44,150,4,share('fishing'),COL['fishing']);text(im,454,52,'Catch 68%, next 70%');text(im,454,64,'Cast 8.2 s, next 8.0 s')
    save(im,'5-trail-map')

# 6 tattoo
def m6():
    im=base();table(im,(6,6,634,354));d=ImageDraw.Draw(im)
    skin=(196,146,108);dk=(120,82,62)
    arm=[(0,128),(150,112),(300,124),(430,140),(470,128),(500,120),(545,122),(548,138),(512,142),(590,146),(592,162),(530,164),(596,172),(594,188),(528,186),(580,196),(574,210),(504,206),(470,214),(430,200),(300,222),(150,244),(0,238)]
    d.polygon(arm,fill=skin,outline=dk);d.line(arm+[arm[0]],fill=dk,width=2);d.line((430,148,434,194),fill=dk)
    ink=(48,58,62)
    xs=dict(zip(SK,[30,86,142,198,254,310,366]))
    for k,x in xs.items():
        top=126+int((x/366)*14);h=232-int(x/366*34)-top; n=10
        lit=(LV[k]+1)//2
        for i in range(n):
            y=top+4+i*(h-8)/n; on=i<lit
            c=ink if on else (178,130,98)
            z=[(x+j*7,y+(0 if j%2==0 else 5)) for j in range(7)]
            if i%3==0:d.line(z,fill=c,width=3)
            elif i%3==1:
                for j in range(6):d.polygon([(x+j*7,y+5),(x+j*7+3,y),(x+j*7+6,y+5)],fill=c if on else None,outline=c)
            else:
                for j in range(6):d.rectangle((x+j*7+1,y+1,x+j*7+4,y+4),fill=c)
        if k=='fishing':d.rectangle((x-5,top-1,x+47,top+h+1),outline=GOLD,width=2)
        ly=56 if SK.index(k)%2==0 else 82
        d.line((x+21,ly+20,x+21,top-3),fill=LSOFT)
        paper(im,(x-14,ly,x+60,ly+24));centre(im,x+23,ly+5,f'{NAME[k]} {LV[k]}',(150,100,20) if k=='fishing' else INK);d=ImageDraw.Draw(im)
    d.ellipse((440,146,498,204),outline=ink,width=3)
    for i in range(SURV*2):
        a=i/14*6.283;d.line((469+math.cos(a)*31,175+math.sin(a)*31,469+math.cos(a)*40,175+math.sin(a)*40),fill=ink,width=3)
    centre(im,469,167,str(SURV),INK,False,2)
    text(im,20,18,'Your marks',LIGHT,True,2);centre(im,469,100,'Survival level',GOLD,True);bar(im,420,116,98,4,SXP[0]/SXP[1],GOLD)
    paper(im,(20,286,620,346));text(im,32,292,'Fishing 9');text(im,32,306,'190 / 275 XP',SOFT);bar(im,32,324,100,5,share('fishing'),COL['fishing']);stats(im,180,292,420)
    save(im,'6-tattoo-arm')

# 7 ledger rows
def m7():
    im=base();wood(im,(50,8,590,352));paper(im,(64,22,576,338));d=ImageDraw.Draw(im)
    centre(im,320,28,'Skills',k=2)
    for i,k in enumerate(SK):
        y=62+i*27
        if k=='fishing':rect(im,(70,y-4,570,y+20),(255,216,132,110),INK+(255,));
        icon(im,k,86,y+8);text(im,102,y+1,NAME[k]);d=ImageDraw.Draw(im)
        for j in range(20):
            x=178+j*17+(j//5)*6;on=j<LV[k];big=(j%5==4)
            d.rectangle((x,y+(0 if big else 2),x+13,y+(16 if big else 14)),fill=COL[k] if on else (206,188,148),outline=INK if on else SOFT)
            if on:d.line((x+2,y+(2 if big else 4),x+11,y+(2 if big else 4)),fill=tuple(min(255,c+50) for c in COL[k]))
        right(im,564,y+1,str(LV[k]));d=ImageDraw.Draw(im)
    d.line((76,252,564,252),fill=SOFT)
    icon(im,'survival',90,272,2);text(im,110,258,f'Survival level {SURV}',k=2);bar(im,110,288,150,6,SXP[0]/SXP[1],(196,142,48));text(im,110,298,'230 / 450 XP',SOFT);text(im,110,312,'Refill: 8 points',SOFT)
    stats(im,290,260,274);text(im,290,318,'Fishing: 190 / 275 XP',SOFT)
    save(im,'7-ledger')

# 8 wheel
def m8():
    im=base();cx,cy=206,180
    big=Image.new('RGBA',(W*3,H*3));d=ImageDraw.Draw(big)
    def S(b):return [v*3 for v in b]
    d.ellipse(S((cx-170,cy-170,cx+170,cy+170)),fill=(92,62,40),outline=(40,26,18),width=12)
    step=360/7
    for i,k in enumerate(SK):
        a0=-90-step/2+i*step
        for l in range(20):
            r=56+(l+1)*5.4
            col=COL[k] if l<LV[k] else (120,90,62)
            d.arc(S((cx-r,cy-r,cx+r,cy+r)),a0+1.5,a0+step-1.5,fill=col,width=13)
        if k=='fishing':d.arc(S((cx-168,cy-168,cx+168,cy+168)),a0+1,a0+step-1,fill=GOLD,width=15)
    d.ellipse(S((cx-52,cy-52,cx+52,cy+52)),fill=(230,212,170),outline=(40,26,18),width=9)
    d.arc(S((cx-50,cy-50,cx+50,cy+50)),-90,-90+360*SXP[0]/SXP[1],fill=(196,142,48),width=15)
    im.alpha_composite(big.resize((W,H),0))
    for i,k in enumerate(SK):
        a=math.radians(-90+i*step);x,y=cx+math.cos(a)*148,cy+math.sin(a)*148
        rect(im,(int(x)-12,int(y)-12,int(x)+12,int(y)+12),(240,226,196,255),INK+(255,));icon(im,k,x,y)
    centre(im,cx,cy-30,'Survival',SOFT);centre(im,cx,cy-14,str(SURV),INK,False,3)
    wood(im,(388,8,632,352));paper(im,(400,20,620,340))
    icon(im,'fishing',424,44,2);text(im,448,28,'Fishing',k=2);text(im,448,54,'Level 9 of 20',SOFT)
    bar(im,412,76,196,6,share('fishing'),COL['fishing']);text(im,412,86,'190 / 275 XP',SOFT)
    text(im,412,106,'Now');right(im,608,106,'Next level',SOFT)
    for i,(a,b,c) in enumerate(STATS):text(im,412,124+i*28,a,SOFT);text(im,412,136+i*28,b);right(im,608,136+i*28,c)
    d=ImageDraw.Draw(im);d.line((412,216,608,216),fill=SOFT)
    for i,k in enumerate(SK):text(im,412,222+i*16,NAME[k],GOLD if False else INK);right(im,608,222+i*16,str(LV[k]))
    save(im,'8-wheel')
for f in (m1,m2,m3,m4,m5,m6,m7,m8):f()
