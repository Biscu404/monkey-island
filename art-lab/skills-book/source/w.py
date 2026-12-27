exec(open('v.py').read().split('for f in (As,Af')[0])
from PIL import ImageChops
SEP=(110,78,58); CHAR=(46,38,36)
def htext(im,x,y,s,col=INK,k=1,j=1,slant=0):
    off=0;cx=x
    for c in s:
        if RN.random()<.35: off=RN.randrange(-j,j+1)
        if c!=' ':text(im,int(cx),int(y+off-(cx-x)*slant),c,col,k=k)
        cx+=(G.get(c,G['?'])[1]+1)*k
    return cx
def sketch(im,path,cx,cy,s,col=CHAR):
    g=load(path);g=g.crop(g.getbbox());w,h=g.width*s,g.height*s
    big=g.resize((w,h),0);a=big.getchannel('A').point(lambda v:255 if v>100 else 0);L=big.convert('L')
    x0,y0=cx-w//2,cy-h//2
    for y in range(h):
        for x in range(w):
            if not a.getpixel((x,y)):continue
            v=L.getpixel((x,y))
            edge=any(not(0<=x+dx<w and 0<=y+dy<h) or not a.getpixel((x+dx,y+dy)) for dx,dy in((1,0),(-1,0),(0,1),(0,-1)))
            # dark ink where the art is dark, pencil hatching for shade
            if edge: im.putpixel((x0+x+RN.choice((0,0,0,1)),y0+y),col+(255,))
            elif v<80: im.putpixel((x0+x,y0+y),col+(255,))
            elif v<150 and (x+y)%3==0: im.putpixel((x0+x,y0+y),SEP+(255,))
            elif v<200 and (x+y)%6==0: im.putpixel((x0+x,y0+y),PENCIL+(255,))
def ring(im,cx,cy,rx,ry,col=RUST,w=2,turns=1.15):
    p=None
    for i in range(int(26*turns)+1):
        a=i/26*6.283-2.2;q=(cx+math.cos(a)*(rx+RN.randrange(-1,2)+i*.08),cy+math.sin(a)*(ry+RN.randrange(-1,2)))
        if p:D(im).line((p,q),fill=col,width=w)
        p=q
def strike(im,x,y,w):scrawl(im,(x-2,y+RN.randrange(-2,3)),(x+w+2,y+RN.randrange(-2,3)),CHAR,1)
def blot(im,x,y,r,col=CHAR):
    d=D(im);d.polygon([(x+math.cos(a/9*6.283)*r*RN.uniform(.6,1.2),y+math.sin(a/9*6.283)*r*RN.uniform(.6,1.2)) for a in range(9)],fill=col)
    for i in range(int(r)):d.point((x+RN.randrange(-r*2,r*2+1),y+RN.randrange(-r*2,r*2+1)),fill=col)
def margin(im):   # doodles, stains
    d=D(im)
    for cx,cy,r in((280,300,16),(352,40,0)):
        if r:
            for i in range(70):
                a=RN.random()*6.283;d.point((cx+math.cos(a)*r+RN.randrange(-1,2),cy+math.sin(a)*r*.8),fill=(172,134,92))
    blot(im,590,318,3,(150,118,84))
def fishdraw(im,cx,cy,s):
    def P_(x,y): return (cx+x*s,cy+y*s)
    def line(pts,col=CHAR,w=2):
        for a,b in zip(pts,pts[1:]):scrawl(im,P_(*a),P_(*b),col,w)
    top=[(-50,0),(-40,-14),(-20,-23),(2,-22),(22,-12),(34,-4)];bot=[(-50,0),(-38,13),(-18,21),(4,20),(22,11),(34,4)]
    line(top);line(bot);line([(34,-4),(54,-20),(48,0),(54,20),(34,4)])
    line([(-16,-23),(-4,-34),(12,-30),(10,-18)],w=1);line([(-8,20),(2,31),(10,17)],w=1)
    line([(-28,-18),(-22,-6),(-22,8),(-29,17)],w=1);line([(-50,2),(-42,5)],w=1)
    ring(im,cx-37*s,cy-5*s,4*s,4*s,CHAR,1);blot(im,cx-37*s,cy-5*s,max(1,int(2*s)))
    for x,y in((-12,-9),(0,-12),(12,-6),(-6,2),(7,1),(19,1),(-13,11),(1,11),(13,9)):line([(x,y-4),(x+4,y),(x,y+4)],SEP,1)
    for i in range(7):line([(-34+i*9,19-abs(i-3)),(-28+i*9,12-abs(i-3))],PENCIL,1)
    for i in range(3):line([(40,-7+i*7),(50,-12+i*12)],PENCIL,1)

P={'foraging':'items/berries.png','fishing':'items/fish.png','building':'items/stone_axe.png','crafting':'items/flint_knife.png','fighting':'items/flint_spear.png','survival':'items/torch_lit.png'}
BON=[('Hunger, thirst','-5%','-6%'),('Health comes back','+13%','+15%'),('Fuel lasts','+13%','+15%'),('Stamina','109','110'),('Walking','+1.8%','+2%'),('Work by hand','-1.8%','-2%')]

# D: scribbled sketchbook, old levels crossed out
def past(im,x,y,n,maxw=130,k=1):
    cx=x
    for i in range(max(1,n-3),n):
        htext(im,cx,y,str(i),SEP,k=k);strike(im,cx,y+7*k,width(str(i))*k);cx+=width(str(i))*k+9*k
    htext(im,cx+2,y,str(n),CHAR,k=k);ring(im,cx+2+width(str(n))*k//2,y+7*k,6*k+width(str(n))*k//2,8*k,RUST,2)
def Ds():
    im=book2('survival');margin(im)
    htext(im,40,26,'Survival',CHAR,3);underline(im,38,200,66);torch_sketch(im,264,50)
    htext(im,40,78,'I am level');past(im,110,78,7)
    htext(im,40,102,'230',RUST,2);htext(im,84,109,'of 450 XP before the next one');hatch(im,42,122,100,101,10)
    htext(im,40,142,'8 things per refill. 9 at level 9!',CHAR)
    htext(im,40,170,'what I can do',CHAR);underline(im,40,140,184)
    for i,k in enumerate(SK):
        y=194+i*20;htext(im,44+i%2*3,y,NAME[k]);past(im,128+i%3*5,y,LV[k])
    htext(im,334,28,'what changed in me',CHAR,2);underline(im,334,580,56)
    for i,(n,a,b) in enumerate(BON):
        y=72+i*38+i%2*2;htext(im,336,y,n);htext(im,462,y,a);strike(im,462,y+7,width(a))
        inkarrow(im,498,y+7,RUST);htext(im,524,y,b,CHAR);ring(im,524+width(b)//2,y+8,width(b)//2+8,10,GREEN,1)
        scrawl(im,(336,y+22),(470,y+24),PENCIL,1)
    htext(im,350,312,'(don\'t know the rest yet)',SOFT,slant=.02)
    rope(im);save(im,'r4-D-survival')
def Df():
    im=book2('fishing');margin(im)
    htext(im,40,26,'Fishing',CHAR,3);underline(im,38,170,66)
    fishdraw(im,166,146,2.1)
    htext(im,196,208,'the usual catch',SEP,slant=.08);scrawl(im,(196,210),(176,176),SEP,1)
    htext(im,40,232,'level',CHAR,2);past(im,110,232,9,k=2)
    htext(im,40,276,'190',RUST,2);htext(im,86,283,'of 275 XP to make it ten');hatch(im,42,300,170,171,12)
    htext(im,334,28,'at nine...',CHAR,2);htext(im,470,28,'at ten',GREEN,2);underline(im,334,580,56)
    for i,(n,a,b,s) in enumerate(FST):
        y=72+i*72;htext(im,336,y,n)
        htext(im,340,y+20,a,CHAR,2);inkarrow(im,420,y+32,RUST);htext(im,456,y+20,b,GREEN,2);ring(im,456+width(b),y+33,width(b)+14,17,GREEN,1)
        htext(im,480 if False else 340,y+50,f'first day: {s}',SEP)
    htext(im,350,308,'ten and after: no idea yet',SOFT,slant=.02)
    rope(im);save(im,'r4-D-fishing')

# E: whittled notch sticks tied to the page
def stick(im,x,y,n,L,th=9,nxt=True,step=9):
    d=D(im);top=[];bot=[]
    for i in range(0,L+1,8):
        top.append((x+i,y+RN.randrange(-1,2)));bot.append((x+i,y+th+RN.randrange(-1,2)-(i*2//max(L,1))))
    d.polygon([(p[0]+2,p[1]+3) for p in top+bot[::-1]],fill=(150,126,90))
    d.polygon(top+bot[::-1],fill=(150,106,64),outline=(62,42,24))
    d.ellipse((x+L-3,y,x+L+4,y+th-2),fill=(214,178,124),outline=(62,42,24))
    for i in range(3):scrawl(im,(x+8+i*L//3,y+th-3),(x+L//4+i*L//3,y+th-3),(112,76,46),1)
    for i in range(n+(1 if nxt else 0)):
        xx=x+10+i*step+(i//5)*5;h=th//2+1
        c=(236,206,150) if i<n else GREEN
        if i<n:d.polygon([(xx-3,y),(xx+3,y),(xx,y+h)],fill=c,outline=(62,42,24))
        else:scrawl(im,(xx-3,y-3),(xx,y+h),GREEN,1);scrawl(im,(xx+3,y-3),(xx,y+h),GREEN,1)
def tie(im,x,y,h):
    for dx in(0,3):scrawl(im,(x+dx,y-3),(x+dx+2,y+h+3),(196,156,100),2)
def Es():
    im=book2('survival');margin(im)
    htext(im,40,26,'Survival',INK,3,j=0);underline(im,38,230,66);torch_sketch(im,264,50)
    htext(im,40,76,'Level 7')
    htext(im,40,96,'230',RUST,2);htext(im,84,103,'of 450 XP to the next cut')
    stick(im,44,122,5,230,18,False,19);tie(im,60,122,18);tie(im,250,122,16)
    htext(im,40,152,'Eight things each refill. Nine at level 9.')
    htext(im,40,176,'My sticks');underline(im,40,120,190)
    for i,k in enumerate(SK):
        y=198+i*20;htext(im,40,y,NAME[k]);stick(im,110,y+1,LV[k],LV[k]*10+34,9,False);tie(im,112,y+1,9);right(im,292,y,str(LV[k]),INK)
    htext(im,334,28,'What I have become',INK,2,j=0);underline(im,334,580,56)
    for i,(n,a,b) in enumerate(BON):
        y=70+i*39;htext(im,336,y,n,j=0);htext(im,336,y+16,a,INK);inkarrow(im,380,y+23);htext(im,408,y+16,b,GREEN)
        scrawl(im,(336,y+32),(470,y+31),PENCIL,1)
    htext(im,344,314,'The next cut will tell.',SOFT)
    rope(im);save(im,'r4-E-survival')
def Ef():
    im=book2('fishing');margin(im)
    htext(im,40,26,'Fishing',INK,3,j=0);underline(im,38,230,66);fishdraw(im,246,50,.85)
    htext(im,40,80,'"One cut for every thing the sea taught me."')
    htext(im,40,112,'Level 9');stick(im,40,134,9,250,30,True,22);tie(im,52,134,30);tie(im,270,134,28)
    htext(im,40,190,'190',RUST,2);htext(im,86,197,'of 275 XP to the tenth cut')
    d=D(im)
    for i in range(34):   # wood shavings, one heap growing toward the next cut
        x=RN.randrange(50,190);y=RN.randrange(226,250)
        d.arc((x,y,x+9,y+7),RN.randrange(360),RN.randrange(360)+200,fill=(150,106,64),width=2)
    htext(im,40,268,'First day: ten seconds a cast,');htext(im,40,284,'and half came back empty.')
    htext(im,334,28,'Level 9',INK,2);inkarrow(im,424,41);htext(im,452,28,'10',GREEN,2);underline(im,334,580,56)
    for i,(n,a,b,s) in enumerate(FST):
        y=72+i*72;htext(im,336,y,n);htext(im,340,y+18,a,INK,2);inkarrow(im,418,y+31);htext(im,452,y+18,b,GREEN,2)
        scrawl(im,(336,y+52),(540,y+50),PENCIL,1)
    htext(im,344,308,'No cut there yet.',SOFT)
    rope(im);save(im,'r4-E-fishing')

# F: charcoal thumbprints
def thumb(im,x,y,r,col=CHAR,full=True):
    d=D(im)
    for ry in range(-r,r+1):
        half=int(r*.8*math.sqrt(max(0,1-(ry/r)**2)))
        for rx in range(-half,half+1):
            ringv=int(math.hypot(rx*1.3,ry+r*.2))
            if ringv%2==0 and RN.random()<(.95 if full else .35):d.point((x+rx,y+ry),fill=col)
            elif full and RN.random()<.25:d.point((x+rx,y+ry),fill=SEP)
def prints(im,x,y,n,r,dx,perrow,nxt=True):
    for i in range(n+(1 if nxt else 0)):
        cx=x+(i%perrow)*dx+RN.randrange(-2,3);cy=y+(i//perrow)*(r*2+3)+RN.randrange(-3,4)
        thumb(im,cx,cy,r,CHAR if i<n else GREEN,True if i<n else False)
        if i==n:ring(im,cx,cy,r,r+2,GREEN,1)
def Fs():
    im=book2('survival');margin(im)
    htext(im,40,26,'Survival',CHAR,3);underline(im,38,200,66);torch_sketch(im,264,50)
    htext(im,40,76,'Level 7');prints(im,52,104,7,11,24,12,True)
    htext(im,40,126,'230',RUST,2);htext(im,84,133,'of 450 XP to the next print')
    htext(im,40,156,'8 things a refill, 9 at level 9.')
    htext(im,40,180,'My hands');underline(im,40,120,194)
    for i,k in enumerate(SK):
        y=200+i*19;htext(im,40,y,NAME[k]);prints(im,116,y+7,LV[k],6,13,20,False);right(im,292,y,str(LV[k]),INK)
    htext(im,334,28,'What I have become',CHAR,2);underline(im,334,580,56)
    for i,(n,a,b) in enumerate(BON):
        y=70+i*39;htext(im,336,y,n);htext(im,480,y,a);htext(im,516,y+14,'soon '+b,GREEN);scrawl(im,(336,y+17),(470,y+20),PENCIL,1)
    htext(im,344,314,'The rest is clean paper.',SOFT)
    rope(im);save(im,'r4-F-survival')
def Ff():
    im=book2('fishing');margin(im)
    htext(im,40,26,'Fishing',CHAR,3);underline(im,38,170,66);fishdraw(im,240,56,.95)
    htext(im,40,80,'Level 9. One print for each.')
    prints(im,62,120,9,19,50,5,True)
    htext(im,40,200,'190',RUST,2);htext(im,86,207,'of 275 XP to the tenth print');hatch(im,42,224,170,171,12)
    htext(im,40,250,'When I began:');htext(im,40,266,'10.0 s a cast. Half came back empty.')
    htext(im,334,28,'Now, and at ten',CHAR,2);underline(im,334,580,56)
    for i,(n,a,b,s) in enumerate(FST):
        y=72+i*72;htext(im,336,y,n);htext(im,340,y+18,a,INK,2);inkarrow(im,418,y+31);htext(im,452,y+18,b,GREEN,2)
        scrawl(im,(336,y+52),(540,y+50),PENCIL,1)
    htext(im,344,308,'Past ten, clean paper.',SOFT)
    rope(im);save(im,'r4-F-fishing')
for f in (Ds,Df,Es,Ef,Fs,Ff):f()
