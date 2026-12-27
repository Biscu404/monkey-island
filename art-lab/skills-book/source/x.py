exec(open('w.py').read().split('for f in (Ds,Df')[0])
def wash(im,pts,col,a=150):
    l=Image.new('RGBA',im.size);d=ImageDraw.Draw(l);d.polygon([(x+RN.randrange(-2,3),y+RN.randrange(-2,3)) for x,y in pts],fill=col+(a,))
    d.polygon([(x+RN.randrange(-4,5),y+RN.randrange(-4,5)) for x,y in pts],outline=col+(a//2,))
    px=l.load();xs=[p[0] for p in pts];ys=[p[1] for p in pts]
    for _ in range(int((max(xs)-min(xs))*(max(ys)-min(ys))/14)):   # grain
        x=int(RN.uniform(min(xs),max(xs)));y=int(RN.uniform(min(ys),max(ys)))
        if 0<=x<W and 0<=y<H and px[x,y][3]:px[x,y]=tuple(max(0,c-30) for c in col)+(a,)
    im.alpha_composite(l)
def oval(cx,cy,rx,ry,n=18,j=.12): return [(cx+math.cos(i/n*6.283)*rx*RN.uniform(1-j,1+j),cy+math.sin(i/n*6.283)*ry*RN.uniform(1-j,1+j)) for i in range(n)]
def ink(im,pts,col=CHAR,w=1,close=False):
    q=pts+[pts[0]] if close else pts
    for a,b in zip(q,q[1:]):scrawl(im,(int(a[0]),int(a[1])),(int(b[0]),int(b[1])),col,w)
def shape(im,pts,col,a=220,w=1): wash(im,pts,col,a);ink(im,pts,CHAR,w,True)
SEA=(86,140,160);SKY=(150,182,186);SAND=(214,176,112);LEAF=(96,134,70);WOODC=(140,98,60);FLAME=(214,112,48);RED=(178,70,50)

def palm(im,x,y,h,lean=10):
    top=(x+lean,y-h)
    trunk=[(x-4,y),(x+lean*.3-3,y-h*.5),(top[0]-2,top[1]),(top[0]+2,top[1]),(x+lean*.3+3,y-h*.5),(x+4,y)]
    shape(im,trunk,WOODC)
    for i in range(1,8):
        t=i/8;xx=x+lean*t*t;scrawl(im,(int(xx-3),int(y-h*t)),(int(xx+3),int(y-h*t-1)),CHAR,1)
    for dx,dy in((-34,6),(-24,-16),(2,-24),(26,-15),(35,8)):
        tip=(top[0]+dx,top[1]+dy);mid=(top[0]+dx*.5,top[1]+dy*.5-9)
        shape(im,[top,(mid[0],mid[1]-4),tip,(mid[0]+2,mid[1]+7)],LEAF)
        ink(im,[top,mid,tip])
    for dx in(-4,4):shape(im,oval(top[0]+dx,top[1]+4,4,4,8),(110,74,44))

def camp(im,x,y,lv):   # 262 x 132, grows with the Survival level
    wash(im,[(x+4,y+4),(x+130,y),(x+258,y+6),(x+256,y+70),(x+8,y+68)],SKY,120)
    wash(im,oval(x+212,y+28,14,14),(232,190,90),230);ink(im,oval(x+212,y+28,15,15,14,.05),SEP,1,True)
    wash(im,[(x+2,y+58),(x+262,y+56),(x+260,y+84),(x+2,y+86)],SEA,210)
    for i in range(14):
        xx=x+10+RN.randrange(236);yy=y+61+RN.randrange(16);ink(im,[(xx,yy),(xx+4,yy-2),(xx+9,yy)],(58,98,118))
    beach=[(x,y+82),(x+60,y+76),(x+150,y+84),(x+262,y+78),(x+258,y+128),(x+180,y+134),(x+70,y+130),(x+6,y+132)]
    wash(im,beach,SAND,235);ink(im,beach[:4],SEP,1)
    if lv>=20:  # hut
        shape(im,[(x+52,y+108),(x+52,y+72),(x+104,y+72),(x+104,y+108)],WOODC)
        for i in range(60,104,9):ink(im,[(x+i,y+74),(x+i,y+107)])
        shape(im,[(x+42,y+76),(x+78,y+46),(x+116,y+76)],(176,148,80))
        for i in range(54,108,8):ink(im,[(x+78,y+50),(x+i,y+74)],SEP)
        shape(im,[(x+70,y+108),(x+70,y+86),(x+86,y+86),(x+86,y+108)],(70,46,30))
    elif lv>=5: # lean-to
        shape(im,[(x+44,y+112),(x+88,y+62),(x+116,y+80),(x+80,y+120)],LEAF)
        for i in range(5):ink(im,[(x+88+i*6,y+64+i*4),(x+48+i*8,y+112+i*2)],(56,84,44))
        ink(im,[(x+88,y+62),(x+86,y+110)],CHAR,3);ink(im,[(x+116,y+80),(x+114,y+118)],CHAR,3)
    else:       # a washed-up crate and footprints
        shape(im,[(x+70,y+116),(x+70,y+96),(x+96,y+94),(x+98,y+113)],WOODC);ink(im,[(x+72,y+97),(x+96,y+112)])
    palm(im,x+30,y+112,70,14)
    if lv>=40:palm(im,x+238,y+106,58,-16)
    fx,fy=x+150,y+112
    for i in range(9):
        a=i/9*6.283;shape(im,oval(fx+math.cos(a)*15,fy+math.sin(a)*6,4,3,7),(140,132,120))
    if lv>=3:
        ink(im,[(fx-11,fy+2),(fx+10,fy-4)],WOODC,4);ink(im,[(fx-10,fy-4),(fx+11,fy+2)],WOODC,4)
        shape(im,[(fx-9,fy-1),(fx-6,fy-14),(fx-2,fy-9),(fx+1,fy-24),(fx+5,fy-11),(fx+9,fy-15),(fx+9,fy-1)],FLAME)
        wash(im,[(fx-4,fy-2),(fx,fy-13),(fx+4,fy-2)],(244,204,96),255)
        for i,r in enumerate((4,5,7)):ink(im,oval(fx+2+i*6,fy-33-i*11,r,r-1,10,.2),PENCIL,1,True)
    if lv>=10:  # drying rack with fish
        ink(im,[(x+178,y+122),(x+182,y+90)],WOODC,3);ink(im,[(x+228,y+122),(x+224,y+90)],WOODC,3);ink(im,[(x+178,y+92),(x+230,y+92)],WOODC,3)
        for i in range(3):
            fxx=x+190+i*14;ink(im,[(fxx,y+93),(fxx,y+98)]);shape(im,[(fxx,y+98),(fxx+4,y+106),(fxx,y+112),(fxx+3,y+117),(fxx-3,y+117),(fxx,y+112),(fxx-4,y+106)],(130,160,170))
    if lv>=30:
        ink(im,[(x+134,y+86),(x+134,y+28)],WOODC,3);shape(im,[(x+135,y+28),(x+164,y+33),(x+158,y+40),(x+166,y+47),(x+135,y+46)],RED)
    if lv>=40:  # boat
        shape(im,[(x+160,y+66),(x+204,y+66),(x+194,y+76),(x+170,y+76)],WOODC);ink(im,[(x+182,y+66),(x+182,y+36)],CHAR,2);shape(im,[(x+183,y+37),(x+200,y+62),(x+183,y+62)],(232,218,188))
    for i in range(7):
        xx=x+108+i*9;yy=y+128-(i%2)*4;D(im).ellipse((xx,yy,xx+3,yy+2),fill=(150,116,72))

def bignum(im,cx,y,n,k=4):
    text(im,cx-width(str(n))*k//2,y,str(n),CHAR,k=k)
    ring(im,cx,y+7*k,width(str(n))*k//2+13,7*k+4,RUST,3,1.12)
def xpline(im,x,y,have,need,w=150):
    text(im,x,y,str(have),RUST,k=2);text(im,x+width(str(have))*2+6,y+7,f'of {need} XP',INK)
    hatch(im,x+2,y+22,int(w*have/need),int(w*have/need)+5)

def survival():
    im=book2('survival');margin(im)
    text(im,38,24,'Survival',CHAR,k=3);underline(im,38,190,64)
    text(im,200,48,'my camp so far',SEP)
    camp(im,36,70,7)
    bignum(im,66,218,7);centre(im,66,288,'level',INK)
    xpline(im,108,218,230,450,160)
    text(im,108,254,'8 things each refill',INK);text(im,108,268,'9 at level 9',GREEN)
    text(im,40,310,'The camp changes as I do.',SOFT)
    text(im,334,26,'What changed in me',CHAR,k=2);underline(im,334,580,54)
    S_=[('Hunger, thirst','-5%','-6%'),('Health returns','+13%','+15%'),('Fuel lasts','+13%','+15%'),('Stamina','109','110'),('Walking','+1.8%','+2%'),('Hand work','-1.8%','-2%')]
    for i,(n,a,b) in enumerate(S_):
        x=336+(i%2)*134;y=66+(i//2)*40;text(im,x,y,n,SEP);text(im,x,y+15,a,CHAR)
        inkarrow(im,x+width(a)+6,y+22);text(im,x+width(a)+30,y+15,b,GREEN)
    text(im,334,192,'What my hands know',CHAR,k=2);underline(im,334,580,220)
    for i,k in enumerate(SK):
        x=336+(i%2)*134;y=230+(i//2)*27
        icon(im,k,x+9,y+8);text(im,x+22,y+1,NAME[k],INK);text(im,x+96,y-6,str(LV[k]),CHAR,k=2)
    rope(im);save(im,'r5-survival')

def skill(tag,name,lv,have,need,rows,art,note):
    im=book2(tag);margin(im)
    text(im,38,24,name,CHAR,k=3);underline(im,38,190,64)
    art(im)
    bignum(im,66,232,lv);centre(im,66,302,'level',INK)
    xpline(im,108,234,have,need,160);text(im,108,272,note[0],INK);text(im,108,286,note[1],INK)
    text(im,334,26,f'Level {lv}',CHAR,k=2);x=334+width(f'Level {lv}')*2+10;inkarrow(im,x,40);text(im,x+28,26,str(lv+1),GREEN,k=2);underline(im,334,580,54)
    step={3:84,4:66}[len(rows)]
    for i,(n,a,b,first) in enumerate(rows):
        y=70+i*step
        text(im,336,y,n,CHAR);right(im,586,y,f'first day {first}',SEP)
        text(im,340,y+19,a,CHAR,k=2);inkarrow(im,430,y+32,RUST);text(im,470,y+19,b,GREEN,k=2)
        ring(im,470+width(b),y+32,width(b)+12,15,GREEN,1)
        if i<len(rows)-1:scrawl(im,(336,y+step-10),(584,y+step-11),PENCIL,1)
    rope(im);save(im,f'r5-{tag}')

def fishart(im):
    wash(im,[(40,76),(170,70),(298,80),(294,176),(46,180)],SKY,110)
    wash(im,oval(70,100,13,13),(232,190,90),230)
    sea=[(36,160),(70,150),(108,164),(150,154),(196,168),(240,152),(298,160),(292,222),(170,230),(44,222)]
    wash(im,sea,SEA,220);ink(im,sea[:7],(46,84,104),2)
    for i in range(22):
        x=48+RN.randrange(230);y=172+RN.randrange(46);ink(im,[(x,y),(x+5,y-3),(x+11,y)],(52,92,112))
    body=[(96,128),(112,108),(140,96),(176,96),(204,110),(222,124),(248,104),(240,130),(252,158),(222,138),(200,152),(166,162),(130,158),(108,146)]
    shape(im,body,(130,164,176),255,2)
    wash(im,[(100,132),(140,146),(190,142),(214,130),(196,152),(160,162),(120,154)],(220,214,188),255)
    wash(im,[(116,108),(150,98),(186,100),(208,114),(160,114)],(62,100,124),230)
    shape(im,[(148,97),(160,78),(186,86),(182,98)],(196,120,70));shape(im,[(150,160),(160,178),(176,160)],(196,120,70))
    ink(im,[(130,104),(140,120),(140,140),(130,156)],CHAR,1)
    shape(im,oval(114,122,6,6,10,.05),(238,226,196),255);blot(im,113,122,2)
    for x in range(150,206,13):
        for y in(116,130,144):ink(im,[(x,y-5),(x+5,y),(x,y+5)],(70,104,120))
    ink(im,[(97,130),(108,133)],CHAR,2)
    ink(im,[(288,72),(236,66),(170,70),(120,84),(96,112),(92,128),(96,136),(102,130)],CHAR,1)   # line and hook
    ink(im,[(298,66),(280,110),(272,168)],WOODC,4)
    for x,y in((92,160),(120,176),(200,180),(236,164),(70,154),(262,148),(150,178)):
        for _ in range(3):
            a=x+RN.randrange(-10,11);b=y-RN.randrange(4,20);shape(im,[(a,b-4),(a+2,b),(a,b+2),(a-2,b)],(206,226,228),240)
def shieldart(im):
    wash(im,oval(166,150,110,74),(196,150,96),90)
    for i in range(3):ink(im,[(48+i*12,100+i*30),(84+i*8,116+i*22)],CHAR,3-i%2)
    shape(im,oval(172,148,68,68,24,.03),WOODC,255,2)
    for x in(132,152,172,192,212):ink(im,[(x,86+abs(x-172)//3),(x+1,210-abs(x-172)//3)],(92,62,38))
    ink(im,oval(172,148,58,58,24,.03),(70,46,30),2,True)
    shape(im,oval(172,148,20,20,14,.04),(148,158,168),255,2);wash(im,oval(166,142,6,6),(220,226,230),255)
    for i in range(8):
        a=i/8*6.283+.3;blot(im,int(172+math.cos(a)*44),int(148+math.sin(a)*44),2)
    ink(im,[(250,78),(206,130)],WOODC,4);shape(im,[(206,130),(212,112),(222,122)],(150,140,128))
    for a,b in(((206,112),(192,100)),((216,136),(236,142)),((200,124),(182,120))):ink(im,[a,b],RUST,2)

survival()
skill('fishing','Fishing',9,190,275,[(n,a,b,s) for n,a,b,s in FST],fishart,('When I began, half my','casts came back empty.'))
skill('defence','Defence',2,30,100,[('Guard covers','94 deg','96 deg','90 deg'),('Raise it again','0.38 s','0.37 s','0.40 s'),('Turn while guarding','159 deg','164 deg','150 deg'),('Stamina per block','14.6','14.3','15')],shieldart,('When I began I flinched','at everything.'))
# for Biscu only: how the camp grows
s=Image.new('RGBA',(580,330),(214,196,158,255));RN=random.Random(5)
for i,lv in enumerate((1,7,20,40)):
    x=16+(i%2)*284;y=26+(i//2)*164;camp(s,x,y,lv);text(s,x+4,y-16,f'Survival level {lv}',CHAR)
s.convert('RGB').resize((1160,660),0).save(OUT+'/r5-camp-grows.png')
