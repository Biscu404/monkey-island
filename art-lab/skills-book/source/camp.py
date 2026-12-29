# The camp on the Survival page: one visible change every 2 Survival levels.
# Every piece is its own layer with its own fixed random seed, so between two stages ONLY the new piece differs.
exec(open('x.py').read().split('survival()\nskill(')[0])
import functools
CW,CH,OX,OY=290,160,14,14            # size of a stage picture; the approved camp's corner sits at OX,OY
THATCH=(176,148,80);DARKW=(104,70,44);PALEW=(188,146,94);STONE=(140,132,120);DOOR=(70,46,30);CLOTH=(232,218,188);FISH=(130,160,170);DLEAF=(56,84,44);EARTH=(104,72,48)
x,y=OX,OY
P=lambda *q:[(x+a,y+b) for a,b in q]
def poly(im,col,*q,al=240): shape(im,P(*q),col,al)
def ln(im,a,b,c,d,col=WOODC,w=3): ink(im,P((a,b),(c,d)),col,w)
def post(im,a,b,c,d,w=4,col=WOODC): ln(im,a,b,c,d,CHAR,w+2);ln(im,a,b,c,d,col,w)   # inked on both sides: reads without colour
def blob(im,cx,cy,rx,ry,col,n=12,j=.1,al=255): shape(im,oval(x+cx,y+cy,rx,ry,n,j),col,al)

def beach(im,lv):
    wash(im,P((4,4),(130,0),(258,6),(256,70),(8,68)),SKY,120)
    wash(im,oval(x+212,y+28,14,14),(232,190,90),230);ink(im,oval(x+212,y+28,15,15,14,.05),SEP,1,True)
    wash(im,P((2,58),(262,56),(260,84),(2,86)),SEA,210)
    for i in range(14):
        xx=x+10+RN.randrange(236);yy=y+61+RN.randrange(16);ink(im,[(xx,yy),(xx+4,yy-2),(xx+9,yy)],(58,98,118))
    b=P((0,82),(60,76),(150,84),(262,78),(258,130),(180,136),(70,132),(6,134))
    wash(im,b,SAND,235);ink(im,b[:4],SEP,1)
def prints(im,lv):
    for i in range(7):
        xx=x+108+i*9;yy=y+128-(i%2)*4;D(im).ellipse((xx,yy,xx+3,yy+2),fill=(150,116,72))
def crate(im,lv):
    poly(im,WOODC,(70,116),(70,96),(96,94),(98,113));ln(im,72,97,96,112,CHAR,1)
def leanto(im,lv):
    poly(im,LEAF,(44,112),(88,62),(116,80),(80,120))
    for i in range(5):ln(im,88+i*6,64+i*4,48+i*8,112+i*2,DLEAF,1)
    ln(im,88,62,86,110,CHAR);ln(im,116,80,114,118,CHAR)
def ringstones(im,lv):
    for i in range(9):
        a=i/9*6.283;shape(im,oval(x+150+math.cos(a)*15,y+112+math.sin(a)*6,4,3,7),STONE)
def fire(im,lv):
    fx,fy=x+150,y+112
    ink(im,[(fx-11,fy+2),(fx+10,fy-4)],WOODC,4);ink(im,[(fx-10,fy-4),(fx+11,fy+2)],WOODC,4)
    shape(im,[(fx-9,fy-1),(fx-6,fy-14),(fx-2,fy-9),(fx+1,fy-24),(fx+5,fy-11),(fx+9,fy-15),(fx+9,fy-1)],FLAME)
    wash(im,[(fx-4,fy-2),(fx,fy-13),(fx+4,fy-2)],(244,204,96),255)
    for i,r in enumerate((4,5,7)):ink(im,oval(fx+2+i*6,fy-33-i*11,r,r-1,10,.2),PENCIL,1,True)
def logseat(im,lv):
    poly(im,WOODC,(133,121),(170,120),(171,131),(134,132));ln(im,138,125,160,124,CHAR,1);ln(im,146,128,165,127,CHAR,1)
    blob(im,171,125.5,4,5.5,(222,186,130),10,.05);ink(im,oval(x+171,y+125.5,1.6,2.4,6),SEP,1,True)
def chest(im,lv):
    poly(im,DARKW,(101,118),(124,117),(124,131),(102,132));poly(im,WOODC,(99,118),(102,109),(122,108),(126,117))
    ln(im,102,124,123,123,CHAR,1);ln(im,107,109,106,131,CHAR,1);ln(im,119,109,119,131,CHAR,1);poly(im,(232,190,90),(110,116),(115,116),(115,121),(110,121))
def rack(im,lv):
    ln(im,180,114,184,82);ln(im,232,114,228,82);ln(im,179,84,234,83)
    for i in range(3):
        a=193+i*13;ln(im,a,85,a,90,CHAR,1);poly(im,FISH,(a,90),(a+4,98),(a,104),(a+3,109),(a-3,109),(a,104),(a-4,98),al=255)
def table(im,lv):
    for a in(61,89):post(im,a,120,a,131,3)
    poly(im,WOODC,(54,116),(94,115),(97,121),(55,122));ln(im,58,119,92,118,SEP,1)
    post(im,60,113,83,111,1);poly(im,(172,166,152),(79,103),(87,102),(88,115),(80,114),al=255)     # stone axe
def bed(im,lv):     # the garden: seedlings, then big plants
    poly(im,EARTH,(5,121),(46,120),(49,133),(2,134))
    for i in range(3):ln(im,7+i*2,124+i*4,45,123+i*4,DOOR,1)
def seedlings(im,lv):
    for a in(11,21,31,41):
        ln(im,a,127,a,121,DLEAF,2);ln(im,a,122,a-3,119,LEAF,2);ln(im,a,122,a+3,119,LEAF,2)
def bigplants(im,lv):
    for a,h in((8,22),(20,27),(32,24),(43,20)):
        ln(im,a,130,a,130-h,DLEAF,2)
        for k in range(3):
            t=130-h+k*7;poly(im,LEAF,(a,t+3),(a-4,t-2),(a-8,t+3),(a-4,t+5),al=255);poly(im,LEAF,(a,t+1),(a+4,t-4),(a+8,t+1),(a+4,t+3),al=255)
    for a in(14,36):blob(im,a,130,6,4.5,(214,130,50),10,.06);ln(im,a,126,a,133,SEP,1);ln(im,a,125,a+1,122,DLEAF,2)
def woodpile(im,lv):
    for a,b in((237,102),(247,102),(257,102),(242,94),(252,94),(247,86)):
        blob(im,a,b,5,4.2,(134,92,56),9,.06);ink(im,oval(x+a,y+b,2,1.6,6,.05),(226,190,134),1,True)
def torches(im,lv):
    for a in(123,178):
        post(im,a,108,a,90,3);poly(im,DARKW,(a-4,84),(a+4,84),(a+3,91),(a-3,91),al=255)
        poly(im,FLAME,(a-5,85),(a-4,78),(a-1,81),(a+1,71),(a+4,79),(a+5,85),al=255);wash(im,P((a-2,84),(a,77),(a+2,84)),(250,216,120),255)
def hut(im,lv):
    poly(im,WOODC,(52,108),(52,72),(104,72),(104,108))
    for i in range(60,104,9):ln(im,i,74,i,107,CHAR,1)
    if lv<36:
        poly(im,THATCH,(42,76),(78,46),(116,76))
        for i in range(54,108,8):ln(im,78,50,i,74,SEP,1)
    poly(im,DOOR,(70,108),(70,86),(86,86),(86,108))
def upper(im,lv):   # a lookout room on top of the hut
    poly(im,PALEW,(56,72),(56,42),(100,42),(100,72))
    for i in(64,92):ln(im,i,44,i,60,CHAR,1)
    poly(im,DOOR,(71,62),(71,47),(86,47),(86,62));ln(im,78,47,78,62,PALEW,2)
    poly(im,THATCH,(44,46),(78,14),(112,46))
    for i in range(54,106,8):ln(im,78,18,i,44,SEP,1)
    poly(im,DARKW,(44,70),(112,70),(114,76),(42,76))
    for a in range(46,113,11):ln(im,a,71,a,61,CHAR,2)
    ln(im,45,61,112,61,CHAR,2)
def spit(im,lv):    # meat turning over the fire
    for a in(131,169):post(im,a,113,a,90,2);ln(im,a,91,a-4,85,CHAR,2);ln(im,a,91,a+4,85,CHAR,2)
    post(im,126,89,175,88,1)
    poly(im,(150,78,50),(139,88),(143,82),(154,81),(160,85),(161,91),(154,95),(143,94),al=255);ln(im,145,85,154,84,(214,150,110),2);poly(im,CLOTH,(161,86),(167,83),(168,88),(162,90),al=255)
def fence(im,lv):
    for a in range(186,262,14):post(im,a,133,a,120,2)
    post(im,184,124,261,123,1);post(im,184,130,261,129,1)
def chickens(im,lv):
    for a,s,c in((202,1,(240,232,214)),(224,-1,(150,92,54)),(246,1,(240,232,214))):
        b=119
        poly(im,c,(a-9*s,b-6),(a-5*s,b),(a-3*s,b+5),(a+4*s,b+5),(a+7*s,b),(a+8*s,b-7),(a+5*s,b-10),(a+3*s,b-4),(a-3*s,b-2),al=255)
        poly(im,RED,(a+4*s,b-9),(a+5*s,b-14),(a+7*s,b-11),(a+9*s,b-12),(a+8*s,b-8),al=255)
        ln(im,a+9*s,b-6,a+12*s,b-5,(232,170,60),2);D(im).point((x+a+7*s,y+b-7),fill=CHAR)
def jetty(im,lv):
    poly(im,PALEW,(201,91),(228,90),(222,60),(209,60),al=255)
    for i in range(7):
        t=i/7;ln(im,202+t*7,88-t*26,227-t*5,87-t*26,CHAR,1)
    for a,b in((208,64),(223,64),(203,76),(227,76)):post(im,a,b+6,a,b-6,2)
def palm2(im,lv): palm(im,x+250,y+106,58,-20)
def flag(im,lv):
    post(im,129,92,129,24,2);poly(im,RED,(131,25),(159,29),(153,36),(161,43),(131,43),al=255)
    blob(im,142,34.5,5,5,CLOTH,10,.05)                                                            # a pale sun, so it isn't only red
def palisade(im,lv):    # left of the hut, so the sea stays open
    for i,a in enumerate(range(-1,48,8)):
        h=(0,4,1,5,2,4,1)[i];poly(im,(158,112,70),(a,104),(a,74-h),(a+4,67-h),(a+8,74-h),(a+8,104),al=255)
    ln(im,-1,86,54,85,CHAR,4);ln(im,-1,86,54,85,(222,188,134),2)
def parrot(im,cx,cy,s,c,c2):
    poly(im,c,(cx,cy),(cx-4*s,cy-12),(cx-15*s,cy-15),(cx-11*s,cy-7),(cx-6*s,cy+3),al=255)          # far wing
    poly(im,c2,(cx-6*s,cy+2),(cx-24*s,cy+9),(cx-20*s,cy+3),(cx-9*s,cy-2),al=255)                   # tail
    poly(im,c,(cx-8*s,cy+1),(cx+2*s,cy-5),(cx+9*s,cy-5),(cx+9*s,cy+1),(cx-1*s,cy+5),al=255)        # body
    poly(im,c2,(cx-1*s,cy),(cx+6*s,cy-15),(cx+15*s,cy-20),(cx+12*s,cy-8),(cx+5*s,cy+1),al=255)     # near wing
    poly(im,(238,226,196),(cx+8*s,cy-4),(cx+14*s,cy-2),(cx+10*s,cy+2),al=255);D(im).point((x+cx+7*s,y+cy-3),fill=CHAR)
def parrots(im,lv):
    parrot(im,132,16,1,(198,62,48),(232,180,70));parrot(im,184,20,1,(60,110,160),(232,190,90))
def boat(im,lv):
    ln(im,172,61,172,30,CHAR,3)
    poly(im,CLOTH,(174,31),(197,57),(174,58),al=255);poly(im,CLOTH,(170,35),(170,58),(154,58),al=255);ln(im,176,46,186,46,SEP,1);ln(im,176,52,191,52,SEP,1)
    poly(im,WOODC,(147,61),(203,60),(193,74),(156,74),al=255);ln(im,151,66,198,65,PALEW,2)
INF=99
# (drawn from back to front)  name, from level, up to level
LAYERS=[(beach,0,INF),(jetty,24,INF),(boat,40,INF),(palm2,28,INF),(flag,30,INF),(prints,0,6),(crate,0,4),(leanto,4,20),(palisade,34,INF),
 (hut,20,INF),(upper,36,INF),(lambda im,lv:palm(im,x+30,y+112,70,14),0,INF),(torches,18,INF),(woodpile,16,INF),(rack,10,INF),
 (ringstones,0,INF),(fire,2,INF),(spit,32,INF),(chest,8,INF),(table,12,INF),(bed,14,INF),(seedlings,14,26),(bigplants,26,INF),(logseat,6,INF),(chickens,22,INF),(fence,22,INF),(parrots,38,INF)]
STAGES=[(0,'The empty beach you wash up on'),(2,'A fire'),(4,'A leaf shelter'),(6,'A log to sit on'),(8,'A chest'),(10,'A rack for drying fish'),(12,'A crafting table'),
 (14,'A garden with seedlings'),(16,'A pile of firewood'),(18,'Two torches'),(20,'A wooden hut instead of the shelter'),(22,'A pen with chickens'),(24,'A jetty into the sea'),
 (26,'The garden is full grown'),(28,'A second palm'),(30,'Your flag'),(32,'Meat roasting over the fire'),(34,'A log wall behind the garden'),(36,'A second floor on the hut'),(38,'Parrots come to visit'),(40,'Your own sailing boat')]
@functools.lru_cache(None)
def layer(i,hut2):
    global RN
    old=RN;RN=random.Random(100+i);im=Image.new('RGBA',(W,H));LAYERS[i][0](im,36 if hut2 else 0);RN=old
    return im.crop((0,0,CW,CH))
def stage(lv):
    im=Image.new('RGBA',(CW,CH))
    for i,(f,a,b) in enumerate(LAYERS):
        if a<=lv<b: im.alpha_composite(layer(i,f is hut and lv>=36))
    return im

# ---- the whole Survival page at any level
CAPS=[('Hunger, thirst',-30),('Health returns',75),('Fuel lasts',75),('Stamina',50),('Walking',10),('Hand work',-10)]
REFILL=[1,3,7,9,12,16,20,21,23,25,27,28,29,31,32,34,35,37,39,40]          # SURVIVOR_REFILL_AT in tune.gd
def val(cap,n,lv):
    v=cap*lv/40
    if n=='Stamina':return str(int(100+v+.5))
    t=f'{v:.1f}'.rstrip('0').rstrip('.') if abs(cap)==10 else str(int(abs(v)+.5)*(1 if v>=0 else -1))
    return (('+' if v>0 else '')+t if float(t) else '0')+'%'
def page(lv):
    im=book2('survival');margin(im)
    text(im,38,24,'Survival',CHAR,k=3);underline(im,38,190,64);text(im,200,48,'my camp so far',SEP)
    im.alpha_composite(stage(lv),(36-OX,70-OY))
    bignum(im,66,218,lv);centre(im,66,288,'level',INK)
    need=100+50*lv;have=round(need*.511)
    if lv<40:xpline(im,108,218,have,need,160)
    got=5+sum(a<=lv for a in REFILL);nxt=[a for a in REFILL if a>lv]
    text(im,108,254,f'{got} things each refill',INK)
    if nxt:text(im,108,268,f'{got+1} at level {nxt[0]}',GREEN)
    text(im,40,310,'The camp changes as I do.',SOFT)
    text(im,334,26,'What changed in me',CHAR,k=2);underline(im,334,580,54)
    for i,(n,cap) in enumerate(CAPS):
        x_=336+(i%2)*134;y_=66+(i//2)*40;a=val(cap,n,lv);text(im,x_,y_,n,SEP);text(im,x_,y_+15,a,CHAR)
        if lv<40:inkarrow(im,x_+width(a)+6,y_+22);text(im,x_+width(a)+30,y_+15,val(cap,n,lv+1),GREEN)
    text(im,334,192,'What my hands know',CHAR,k=2);underline(im,334,580,220)
    for i,k in enumerate(SK):
        x_=336+(i%2)*134;y_=230+(i//2)*27
        icon(im,k,x_+9,y_+8);text(im,x_+22,y_+1,NAME[k],INK);text(im,x_+96,y_-6,str(min(20,int(LV[k]*lv/7+.5))),CHAR,k=2)
    rope(im);return im
