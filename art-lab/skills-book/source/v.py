exec(open('j.py').read().split('def fishing():')[0])
PENCIL=(168,146,112); RN=random.Random(5)
def D(im): return ImageDraw.Draw(im)
def scrawl(im,p,q,col=INK,w=2,j=1):
    d=D(im);n=max(1,int(math.dist(p,q)//7));off=0;prev=p
    for i in range(1,n+1):
        t=i/n;off=max(-j,min(j,off+RN.choice((-1,0,0,1))))
        dx,dy=q[0]-p[0],q[1]-p[1];L=math.hypot(dx,dy) or 1
        c=(round(p[0]+dx*t-dy/L*off),round(p[1]+dy*t+dx/L*off))
        d.line((prev,c),fill=col,width=w if RN.random()<.8 else max(1,w-1));prev=c
def underline(im,x0,x1,y):
    scrawl(im,(x0,y),(x1,y+RN.choice((-1,1))),INK,2);scrawl(im,(x0+14,y+4),(x0+(x1-x0)*.45,y+3),INK,1)
def rag(x0,y0,x1,y1,j=2,step=6):
    pts=[]
    for x in range(x0,x1,step):pts.append((x,y0+RN.randrange(-j,j+1)))
    for y in range(y0,y1,step):pts.append((x1+RN.randrange(-j,j+1),y))
    for x in range(x1,x0,-step):pts.append((x,y1+RN.randrange(-j,j+1)))
    for y in range(y1,y0,-step):pts.append((x0+RN.randrange(-j,j+1),y))
    return pts
def scrap(im,box,fill=(232,212,166),tape=True):
    x0,y0,x1,y1=box;d=D(im)
    d.polygon(rag(x0+2,y0+3,x1+2,y1+3),fill=(150,126,90));d.polygon(rag(*box),fill=fill,outline=(122,96,66))
    if tape:
        for cx,cy,s in((x0+2,y0+2,1),(x1-2,y0+2,-1)):
            d.polygon([(cx-9,cy+5*s),(cx-4,cy+9*s),(cx+9,cy-5*s),(cx+4,cy-9*s)],fill=(180,150,104),outline=(140,112,76))
def book2(sel):
    global RN
    RN=random.Random(5)
    im=book(sel);d=D(im)
    im.paste(im.crop((590,19,597,353)),(600,19))
    im2=base();wood(im2,(8,2,630,358));im.paste(im2.crop((607,0,640,360)),(607,0))
    d=D(im);y=24
    for k in ['survival']+SK:
        h=42 if k=='survival' else 33;on=k==sel
        col=(232,190,100) if k=='survival' else COL[k]
        d.polygon(rag(600,y,636 if on else 628,y+h,1,5),fill=col,outline=(62,42,24))
        for yy in range(y+4,y+h-3,6):d.line((603,yy,603,yy+2),fill=(62,42,24))   # stitches
        icon(im,k,618 if on else 615,y+h/2,2 if k=='survival' else 1);d=D(im);y+=h+(8 if k=='survival' else 4)
    return im
def torch_sketch(im,cx,cy):
    d=D(im)
    for i in range(9):scrawl(im,(cx-22+i*5,cy+28),(cx-14+i*5,cy+21),PENCIL,1)
    icon(im,'survival',cx,cy,3)
def tally(im,x,y,have,total,h=24,col=INK,nxt=0,gap=7,group=12,sw=2):
    for i in range(total):
        g=i//5;xx=x+g*(5*gap+group)+(i%5)*gap
        c=col if i<have else (GREEN if i<have+nxt else PENCIL)
        if i>=have+nxt and total<=0: continue
        if i%5<4:
            scrawl(im,(xx+RN.randrange(0,2),y+RN.randrange(0,3)),(xx+2+RN.randrange(-1,2),y+h-RN.randrange(0,3)),c,sw if i<have+nxt else 1)
        else:
            scrawl(im,(xx-4*gap-4,y+h-5),(xx-2,y+4),c,sw if i<have+nxt else 1)
def inkarrow(im,x,y,col=GREEN):
    scrawl(im,(x,y),(x+17,y),col,3);scrawl(im,(x+18,y),(x+10,y-6),col,2);scrawl(im,(x+18,y),(x+10,y+6),col,2)
def hatch(im,x,y,a,b,h=8):
    scrawl(im,(x+b+2,y+h//2),(x+b+26,y+h//2),PENCIL,1)
    scrawl(im,(x,y+h//2),(x+a,y+h//2),INK,5);scrawl(im,(x+a+2,y+h//2),(x+max(b,a+9),y+h//2),GREEN,5)
def knot(im,x,y,col):
    d=D(im);d.ellipse((x-4,y-4,x+4,y+4),fill=col,outline=(62,42,24));d.point((x-1,y-2),fill=(240,220,170))
def cord(im,x,y,n,step,nxt=1,col=(176,134,80),tail=16):
    end=x+n*step+(step if nxt else 0)
    scrawl(im,(x-6,y),(end+tail,y),(96,68,40),3);scrawl(im,(x-6,y-1),(end+tail,y-1),(196,156,100),1)
    for k in range(3):scrawl(im,(end+tail,y),(end+tail+6,y-4+k*4),(120,88,54),1)   # frayed end
    for i in range(n):knot(im,x+4+i*step+(4 if i>=5 else 0),y,col)
    if nxt:
        xx=x+4+n*step+(4 if n>=5 else 0);D(im).ellipse((xx-5,y-6,xx+5,y+6),outline=GREEN,width=2)
STAT=[('Hunger and thirst','-5%','-6%',5,6,30),('Health comes back','+13%','+15%',13,15,75),('Fuel you add lasts','+13%','+15%',13,15,75),
  ('Stamina bar','109','110',9,10,50),('Walking speed','+1.8%','+2.0%',1.8,2,10),('Work by hand','-1.8%','-2.0%',1.8,2,10)]
FST=[('Cast time','8.2 s','8.0 s','10.0 s'),('Catch chance','68%','70%','50%'),('Fish stays fresh','+45%','+50%','+0%')]
def head(im,name,level,ic):
    text(im,38,26,name,INK,k=3);text(im,40,70,f'Level {level}',INK);underline(im,38,230,84)
def rtitle(im,a,b=None):
    text(im,334,28,a,INK,k=2)
    if b:
        x=334+width(a)*2+10;inkarrow(im,x,41);text(im,x+28,28,b,GREEN,k=2)
    underline(im,334,588,56)
def xp(im,y,have,need):
    text(im,40,y,str(have),RUST,k=2);text(im,40+width(str(have))*2+6,y+7,f'of {need} XP to the next level',INK)
def blank(im,s,y=318):
    text(im,334,y,s,SOFT);scrawl(im,(334,y+17),(334+width(s),y+16),PENCIL,1)

# A: tally marks
def As():
    im=book2('survival');head(im,'Survival',7,'survival');torch_sketch(im,265,50)
    xp(im,92,230,450);tally(im,44,116,5,10,28,nxt=0,gap=11,group=20,sw=3)
    text(im,40,154,'Each refill I can do 8 things.',INK);text(im,40,168,'At level 9: 9.',GREEN)
    text(im,40,190,'What I am good at',INK,k=1);underline(im,40,180,204)
    for i,k in enumerate(SK):
        y=212+i*18;text(im,40,y,NAME[k],INK);tally(im,118,y,LV[k],LV[k],13,gap=6,group=10)
        right(im,292,y,str(LV[k]),INK)
    rtitle(im,'What I have become')
    for i,(n,a,b,p,q,m) in enumerate(STAT):
        y=64+i*42;text(im,334,y,n,INK);text(im,492,y,a,INK);inkarrow(im,530,y+7);text(im,556,y,b,GREEN)
        hatch(im,336,y+18,int(p/m*400),int(q/m*400))
    blank(im,'The rest of this page is not written yet.')
    rope(im);save(im,'r3-A-survival')
def Af():
    im=book2('fishing');head(im,'Fishing',9,'fishing');scrap(im,(234,28,296,80));icon(im,'fishing',265,54,3)
    for i,l in enumerate(wrap('"Cast where the water darkens. My hands know the rod better than they did."',250)):text(im,40,94+i*13,l,INK)
    xp(im,128,190,275);tally(im,44,152,7,10,28,gap=11,group=20,sw=3)
    text(im,40,198,'Levels I have cut',INK);underline(im,40,160,212)
    tally(im,44,224,9,10,34,nxt=1,gap=14,group=26,sw=3)
    text(im,40,272,'When I started, a cast took 10.0 s and',INK);text(im,40,286,'half of them came back empty.',INK)
    rtitle(im,'Level 9','Level 10')
    for i,(n,a,b,s) in enumerate(FST):
        y=68+i*76;text(im,334,y,n,INK);text(im,334,y+14,a,INK,k=2);x=334+width(a)*2+10;inkarrow(im,x,y+27);text(im,x+28,y+14,b,GREEN,k=2)
        hatch(im,336,y+46,[90,110,80][i],[104,126,94][i],10)
    blank(im,'What comes after 10, I do not know yet.',308)
    rope(im);save(im,'r3-A-fishing')

# B: knotted cords
def Bs():
    im=book2('survival');head(im,'Survival',7,'survival')
    scrap(im,(234,26,296,82));icon(im,'survival',265,54,3)
    xp(im,92,230,450);cord(im,46,124,5,22,1)
    scrap(im,(40,142,292,178),tape=False);text(im,50,146,'Things I can do each refill: 8',INK);text(im,50,161,'At level 9: 9',GREEN)
    text(im,40,190,'One knot for every level learned',INK);underline(im,40,240,204)
    for i,k in enumerate(SK):
        y=218+i*18;text(im,40,y-7,NAME[k],INK);cord(im,112,y,LV[k],14 if LV[k]<8 else 15,0,COL[k],tail=10)
    rtitle(im,'What I have become')
    for i,(n,a,b,p,q,m) in enumerate(STAT):
        y=66+i*41;text(im,334,y,n,INK);right(im,582,y,a,INK)
        text(im,334,y+15,'next',GREEN);inkarrow(im,362,y+22);text(im,390,y+15,b,GREEN)
        scrawl(im,(334,y+33),(582,y+32),PENCIL,1)
    blank(im,'No more knots tied here yet.')
    rope(im);save(im,'r3-B-survival')
def Bf():
    im=book2('fishing');head(im,'Fishing',9,'fishing');scrap(im,(234,28,296,80));icon(im,'fishing',265,54,3)
    for i,l in enumerate(wrap('"Cast where the water darkens. My hands know the rod better than they did."',250)):text(im,40,94+i*13,l,INK)
    xp(im,132,190,275);cord(im,46,166,7,22,0,tail=60)
    text(im,40,190,'My line: one knot a level',INK);underline(im,40,200,204)
    cord(im,48,232,9,23,1,COL['fishing'])
    for i in (1,5,9):
        xx=52+(i-1)*23+(4 if i>5 else 0);centre(im,xx,240,str(i),INK)
    scrap(im,(40,268,296,322));text(im,50,276,'When I started:',INK);text(im,50,290,'a cast took 10.0 s, half came back',INK);text(im,50,304,'empty, and fish spoiled fast.',INK)
    rtitle(im,'Level 9','Level 10')
    for i,(n,a,b,s) in enumerate(FST):
        y=68+i*76;text(im,334,y,n,INK);text(im,334,y+16,a,INK,k=2);x=334+width(a)*2+10;inkarrow(im,x,y+29);text(im,x+28,y+16,b,GREEN,k=2)
        scrawl(im,(334,y+54),(582,y+53),PENCIL,1)
    blank(im,'Past 10, the line is still smooth.',308)
    rope(im);save(im,'r3-B-fishing')

# C: written account
def para(im,x,y,parts,w=252):
    cx=x
    for s,col in parts:
        for word in s.split():
            if cx+width(word)>x+w:cx=x;y+=14
            text(im,cx,y,word,col);cx+=width(word)+4
    return y+14
def Cs():
    im=book2('survival');head(im,'Survival',7,'survival');torch_sketch(im,265,50)
    xp(im,92,230,450);hatch(im,42,116,128,129,12);scrawl(im,(170,130),(290,129),PENCIL,1)
    para(im,40,146,[('I can do 8 things each refill.',INK),('At level 9, nine.',GREEN)])
    text(im,40,190,'What my hands know',INK);underline(im,40,180,204)
    words=['I know what to pick.','I can feed myself.','Trees come down.','Simple things hold.','I can hit back.','I flinch less.','Still heavy-footed.']
    for i,k in enumerate(SK):
        y=214+i*17;text(im,40,y,f'{NAME[k]} {LV[k]}',INK);text(im,120,y,words[i],INK)
    rtitle(im,'What I have become')
    y=68
    for a,b,c in [('I get hungry and thirsty 5% slower.','Soon','6%.'),('My wounds close 13% faster.','Soon','15%.'),('The fuel I add burns 13% longer.','Soon','15%.'),
        ('I have the breath for 109 of work.','Soon','110.'),('I walk 1.8% quicker.','Soon','2%.'),('Work by hand takes 1.8% less time.','Soon','2%.')]:
        y=para(im,334,y,[(a,INK),(b+' '+c,GREEN)])+8
        scrawl(im,(334,y-5),(380,y-5),PENCIL,1)
    blank(im,'The rest I will write when I live it.')
    rope(im);save(im,'r3-C-survival')
def Cf():
    im=book2('fishing');head(im,'Fishing',9,'fishing');scrap(im,(216,26,296,84));icon(im,'fishing',256,55,4)
    xp(im,94,190,275);hatch(im,42,118,172,173,12);scrawl(im,(214,132),(290,131),PENCIL,1)
    text(im,40,146,'How it went',INK);underline(im,40,140,160)
    y=170
    for a,b in [('Level 0.','Ten seconds a cast. Half came back empty.'),('Level 3.','I stopped tangling the line.'),('Level 6.','I learned where they hide at dusk.'),('Level 9.','8.2 seconds a cast. Two in three bite.')]:
        text(im,40,y,a,RUST);y=para(im,92,y,[(b,INK)],204)+10
    rtitle(im,'Level 9','Level 10')
    y=72
    for a,b in [('A cast takes me 8.2 seconds.','At 10: 8.0 seconds.'),('68 casts in 100 bring up a fish.','At 10: 70.'),('My fish stay fresh 45% longer.','At 10: 50%.')]:
        y=para(im,334,y,[(a,INK)])+4;inkarrow(im,336,y+7);text(im,362,y,b,GREEN);y+=34;scrawl(im,(334,y-14),(582,y-15),PENCIL,1)
    blank(im,'The next lines are empty.',308)
    rope(im);save(im,'r3-C-fishing')
for f in (As,Af,Bs,Bf,Cs,Cf):f()
