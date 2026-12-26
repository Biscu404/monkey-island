exec(open('gen.py').read().split('# 1 night sky')[0])
OUT='/mnt/project-files/skills-screen-mockups'
RUST=(166,64,40); GREEN=(46,112,52); PALE=(214,197,158); EMPTY=(150,128,100)
def book(sel):
    im=base();wood(im,(8,2,630,358))
    for o,c in((6,(150,128,92)),(4,(214,197,158)),(2,(176,154,114))):   # stacked page edges
        rect(im,(22-o//2,18+o,313,342+o),c+(255,),(96,74,52,255));rect(im,(315,18+o,606+o//2,342+o),c+(255,),(96,74,52,255))
    paper(im,(22,18,313,342));paper(im,(315,18,606,342))
    rnd=random.Random(11);d=ImageDraw.Draw(im)
    for x0,x1 in((22,313),(315,606)):   # torn, hand-cut edges
        for x in range(x0,x1-4,5):
            if rnd.random()<.45:d.rectangle((x,341,x+rnd.randrange(2,6),342),fill=(96,74,52))
            if rnd.random()<.45:d.rectangle((x,18,x+rnd.randrange(2,6),19),fill=(96,74,52))
    for i,a_ in enumerate((10,22,34,22,10)):rect(im,(314-(5-abs(2-i))*0-10+i*2,18,314+10-i*2,342),(60,40,24,14))
    rect(im,(313,18,315,342),(70,48,30,255))
    y=22
    for k in ['survival']+SK:
        h=44 if k=='survival' else 34;on=k==sel
        rect(im,(600,y,638 if on else 630,y+h),((255,216,132) if k=='survival' else COL[k])+(255,),INK+(255,))
        if on:rect(im,(600,y,638,y+h),None,INK+(255,),2)
        icon(im,k,618 if on else 614,y+h/2,2 if k=='survival' else 1);y+=h+(8 if k=='survival' else 3)
    return im
def rope(im):
    big=Image.new('RGBA',(W,H));d=ImageDraw.Draw(big);OUTL=(62,42,24);MID=(176,134,80);HI=(226,192,132)
    def cord(p,q):
        d.line((p,q),fill=OUTL,width=6);d.line((p,q),fill=MID,width=4)
        n=int(math.dist(p,q))
        for t in range(2,n-1,4):   # twist of the strands
            x=p[0]+(q[0]-p[0])*t/n;y=p[1]+(q[1]-p[1])*t/n;d.line((x-1,y+1,x+1,y-1),fill=HI,width=1)
    ys=[34,88,142,218,272,326]
    for y in ys:
        for x in(305,323):
            d.ellipse((x-5,y-5,x+5,y+5),fill=(150,124,88),outline=(96,74,52));d.ellipse((x-3,y-3,x+3,y+3),fill=(36,24,16))
    cord((314,2),(314,34))
    for a,b in zip(ys,ys[1:]):cord((314,a),(314,b))      # the spine cord
    for y in ys:cord((305,y),(323,y))                     # the ties through each pair of holes
    for y in ys:d.ellipse((310,y-4,318,y+4),fill=MID,outline=OUTL);d.point((313,y-2),fill=HI)
    cord((314,326),(314,344));cord((314,342),(305,358));cord((314,342),(324,356))
    d.ellipse((308,337,320,348),fill=MID,outline=OUTL);d.line((311,340,317,345),fill=HI)
    im.alpha_composite(big)

def rule(im,x0,x1,y):
    rect(im,(x0,y,x1,y+1),INK+(255,));m=(x0+x1)//2
    d=ImageDraw.Draw(im);d.polygon([(m,y-3),(m+4,y+1),(m,y+5),(m-4,y+1)],fill=RUST,outline=INK)
def title(im,name,sub,ic):
    text(im,36,24,name,INK,k=3);text(im,38,68,sub,INK);rule(im,36,298,84)
    rect(im,(246,28,296,76),(232,214,172,255),INK+(255,));icon(im,ic,271,52,3 if ic in('fishing',) else 2)
def notches(im,y,have,need):
    text(im,38,y,'To the next level',INK)
    text(im,38,y+14,str(have),RUST,k=2);text(im,38+width(str(have))*2+6,y+20,f'of {need} XP',INK)
    d=ImageDraw.Draw(im);share_=have/need;n=int(share_*10);part=share_*10-n
    for i in range(10):
        x=40+i*25+(10 if i>=5 else 0)
        d.line((x+6,y+36,x+10,y+64),fill=(176,156,122),width=5)
        if i<n:d.line((x+6,y+36,x+10,y+64),fill=INK,width=5)
        elif i==n: d.line((x+6,y+36,x+6+int(4*part),y+36+int(28*part)),fill=RUST,width=5)
def arrow(im,x,y,col=GREEN):
    d=ImageDraw.Draw(im);d.rectangle((x,y-2,x+12,y+2),fill=col);d.polygon([(x+12,y-7),(x+21,y),(x+12,y+7)],fill=col)
def track(im,x,y,w,now,nxt,h=8):
    rect(im,(x,y,x+w,y+h),PALE+(255,));a=int(w*now);b=max(a+4,int(w*nxt))
    rect(im,(x,y,x+a,y+h),INK+(255,));rect(im,(x+a+1,y,x+b,y+h),(94,160,80,255))
    d=ImageDraw.Draw(im)
    for i in range(x+a+2,x+b-1,4):d.line((i,y+h,i+3,y+1),fill=GREEN)
    rect(im,(x,y,x+w,y+h),None,INK+(255,))
def legend(im,y):
    for x,c,s in((332,INK,'You have'),(408,(94,160,80),'Next level adds'),(516,PALE,'Still to come')):
        rect(im,(x,y+4,x+9,y+11),c+(255,),INK+(255,));text(im,x+13,y,s,INK if c!=PALE else EMPTY)

def fishing():
    im=book('fishing');title(im,'Fishing','Level 9 of 20','fishing')
    for i,l in enumerate(wrap('"Cast where the water darkens. My hands know the rod better than they did."',250)):text(im,38,92+i*13,l,INK)
    notches(im,126,190,275)
    text(im,38,208,'Levels',INK);d=ImageDraw.Draw(im)
    for i in range(20):
        x=38+(i%10)*26;y=226+(i//10)*30
        if i<9:d.ellipse((x,y,x+22,y+22),fill=COL['fishing'],outline=INK,width=2);centre(im,x+11,y+5,str(i+1),LIGHT,True)
        elif i==9:d.ellipse((x-2,y-2,x+24,y+24),fill=(255,216,132),outline=RUST,width=3);centre(im,x+11,y+5,'10',INK)
        else:d.ellipse((x,y,x+22,y+22),outline=EMPTY);centre(im,x+11,y+5,str(i+1),EMPTY)
        d=ImageDraw.Draw(im)
    text(im,38,292,'Grown since your first cast',INK);text(im,38,308,'Cast 1.8 s faster.  Catch 18% more often.',INK);text(im,38,322,'Fish stays fresh 45% longer.',INK)
    text(im,332,26,'Level 9',INK,k=2);arrow(im,332+width('Level 9')*2+10,39);text(im,332+width('Level 9')*2+40,26,'Level 10',GREEN,k=2);rule(im,332,590,54)
    rows=[('Cast time','8.2 s','8.0 s','10.0 s','6.0 s',9/20,10/20),('Catch chance','68%','70%','50%','90%',9/20,10/20),('Fish stays fresh','+45%','+50%','+0%','+100%',9/20,10/20)]
    for i,(n,a,b,s,m,p,q) in enumerate(rows):
        y=64+i*80;text(im,332,y,n,INK)
        text(im,332,y+14,a,INK,k=2);x=332+width(a)*2+12;arrow(im,x,y+27);text(im,x+32,y+14,b,GREEN,k=2)
        track(im,332,y+44,256,p,q,9)
        text(im,332,y+57,f'Start {s}',INK);right(im,588,y+57,f'Level 20: {m}',EMPTY)
    legend(im,316)
    rope(im);save(im,'3b-journal-fishing')

def survival():
    im=book('survival');title(im,'Survival','Level 7 of 40  ·  grows with every skill'.replace('·','-'),'survival')
    notches(im,90,230,450)
    rect(im,(36,164,298,196),(255,216,132,150),INK+(255,))
    text(im,44,167,'Action points each refill:',INK);text(im,44,181,'8 now',INK);arrow(im,82,188);text(im,110,181,'9 at level 9',GREEN)
    text(im,38,202,'All my skills',INK);rule(im,36,298,216)
    for i,k in enumerate(SK):
        y=224+i*16;icon(im,k,44,y+7);text(im,58,y,NAME[k],INK)
        for j in range(20):
            x=130+j*7+(j//5)*3;rect(im,(x,y+3,x+5,y+11),(COL[k] if j<LV[k] else PALE)+(255,),(INK if j<LV[k] else (184,166,132))+(255,))
        right(im,298,y,str(LV[k]),INK)
    text(im,332,26,'What I have become',INK,k=2);rule(im,332,590,54)
    # start, now, next, level 40
    R=[('Hunger and thirst','-5%','-6%','0%','-30%'),('Health comes back','+13%','+15%','+0%','+75%'),('Fuel you add lasts','+13%','+15%','+0%','+75%'),
       ('Stamina bar','109','110','100','150'),('Walking speed','+1.8%','+2.0%','+0%','+10%'),('Work by hand','-1.8%','-2.0%','0%','-10%')]
    for i,(n,a,b,s,m) in enumerate(R):
        y=60+i*42;text(im,332,y,n,INK)
        xb=502;text(im,xb,y,a,INK);arrow(im,xb+32,y+7);text(im,xb+58,y,b,GREEN)
        track(im,332,y+16,256,7/40,8/40,7)
        text(im,332,y+26,f'Start {s}',INK);right(im,588,y+26,f'Level 40: {m}',EMPTY)
    legend(im,320)
    rope(im);save(im,'3a-journal-survival')
survival();fishing()
