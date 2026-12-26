"""Builds index.html (animated options and scenes) and set_check.png. Run: python -I sheets.py"""
import os,io,base64,json,random,glob
from PIL import Image,ImageDraw,ImageOps
H=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(H,'..','..','..'))
ART=os.path.join(ROOT,'.claude','worktrees','tree-families','art'); LAB=os.path.join(ROOT,'art-lab','4-plants-rivers-and-lake')
def load(f): return Image.open(f).convert('RGBA')
def p(n): return load(os.path.join(H,n+'.png'))
def ref(r): return load(os.path.join(ART,r+'.png'))
def lab(r): return load(os.path.join(LAB,r+'.png'))
def up(i,k): return i.resize((i.width*k,i.height*k),0)
def uri(i):
    b=io.BytesIO(); i.save(b,'PNG'); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
SP={os.path.basename(f)[:-4]:uri(load(f)) for f in glob.glob(os.path.join(H,'*.png')) if not f.endswith(('set_check.png','_scene.png'))}

sv=load(os.path.join(ROOT,'art','review','visual-foundation-01','sprites','survivors-26.png')).crop((0,0,48,48)); SV=sv.crop(sv.getbbox())
TR=ref('trees/trees'); al=TR.getchannel('A')
def tree(cx,cy):
    m=al.point(lambda a:255 if a>200 else 0)
    for r in range(0,60):
        for dx in range(-r,r+1):
            for dy in (-r,r):
                if m.getpixel((cx+dx,cy+dy)):
                    m2=m.copy(); ImageDraw.floodfill(m2,(cx+dx,cy+dy),128)
                    return TR.crop(m2.point(lambda a:255 if a==128 else 0).getbbox())
sc=TR.width/600.0
ROUND=tree(int(20*sc),int(28*sc)); DARK=tree(int(272*sc),int(130*sc))
def golden(i):
    """the game's tall grass tinted towards gold (only for the scene)"""
    g=ImageOps.colorize(i.convert('L'),black=(92,70,30),white=(240,214,128),mid=(178,148,66)).convert('RGBA'); g.putalpha(i.getchannel('A')); return g
crab=ref('animals/crab').crop((0,0,20,14))

class Scene:
    def __init__(s,g): s.S=Image.new('RGBA',(1920,1080),g); s.things=[]
    def add(s,im,x,y,k=3,order=None,flip=False):
        if isinstance(im,str): im=p(im)
        if flip: im=im.transpose(Image.FLIP_LEFT_RIGHT)
        s.things.append((y if order is None else order,len(s.things),im,x,y,k))
    def draw(s):
        for _,_,im,x,y,k in sorted(s.things,key=lambda t:t[:2]):
            b=up(im,k); s.S.paste(b,(int(x-b.width/2),int(y-b.height)),b)
        return s.S
def speckle(S,col,n,seed):
    """a few tiny blade ticks so the ground is not a flat card"""
    d=ImageDraw.Draw(S.S); r=random.Random(seed)
    for _ in range(n):
        x,y=r.randrange(0,1920,3),r.randrange(0,1080,3)
        for dx,dy in ((0,0),(3,-3),(-3,-3)): d.rectangle([x+dx,y+dy,x+dx+2,y+dy+2],fill=col)

def gold():
    S=Scene((0xc2,0xb4,0x68,255)); r=random.Random(4); speckle(S,(174,160,90,255),260,1)
    for x,y,t in [(90,260,DARK),(1850,240,ROUND),(1800,1080,DARK)]: S.add(t,x,y)
    tg=[golden(ref('plants/tall_grass_%d'%i)) for i in (1,2,3)]
    cx,cy,rx,ry=600,470,330,200
    for row in range(cy-ry,cy+ry,34):
        for col in range(cx-rx,cx+rx,54):
            x,y=col+r.randint(-12,12)+(row//34%2)*26,row+r.randint(-7,7)
            if ((x-cx)/rx)**2+((y-cy)/ry)**2<=1: S.add(r.choice(tg),x,y,flip=r.random()<.5)
    import math
    # red belt, about a third of the field's width
    for ring,n in ((1.16,34),(1.34,36),(1.5,26)):
        for i in range(n):
            a=i/n*6.283+r.uniform(-.06,.06)
            x=cx+math.cos(a)*(rx*ring+r.randint(-14,14)); y=cy+math.sin(a)*(ry*ring+r.randint(-10,10))
            if ring>1.4 and math.sin(a*3+1)<0: continue
            S.add(r.choice(['red_grass_1','red_grass_1','red_grass_2','red_grass_3']),x,y,flip=r.random()<.5)
    for bx,by,n in [(1180,840,9),(300,930,6),(1180,170,5)]:
        got=[]
        for _ in range(200):
            if len(got)>=n: break
            x,y=bx+r.randint(-130,130),by+r.randint(-55,55)
            if all(((x-a)/48)**2+((y-b)/28)**2>1 for a,b in got): got.append((x,y)); S.add(r.choice(['beard_grass_1','beard_grass_1','beard_grass_2']),x,y,flip=r.random()<.5)
    S.add(ref('rocks/flat_rock'),1500,440)
    for x,y,n in [(1390,500,'termite_mound_1'),(1455,540,'termite_mound_3'),(1640,520,'termite_mound_2')]: S.add(n,x,y,2)
    for x,y in [(1560,600),(1320,560)]: S.add(ref('rocks/pebbles'),x,y)
    S.add(SV,1120,600,2); S.add(SV,640,470,2)
    return S.draw()
def meadow():
    S=Scene((0x74,0x92,0x4a,255)); r=random.Random(9); speckle(S,(96,122,62,255),340,2)
    for x,y,t in [(150,300,ROUND),(1780,290,DARK),(420,200,DARK),(1820,1060,ROUND)]: S.add(t,x,y)
    bush=load(os.path.join(ROOT,'art','spots','berry_bush.png'))
    for x,y in [(560,520),(660,480),(1330,720),(1440,690)]: S.add(bush,x,y)
    for bx,by,n,f in [(820,620,9,'flowers_white'),(1150,420,8,'flowers_violet'),(520,850,8,'flowers_yellow'),(1560,560,6,'flowers_white')]:
        for i in range(n): S.add(ref('plants/'+f),bx+r.randint(-110,110),by+r.randint(-60,60))
    for _ in range(26): S.add(ref('plants/grass_low_%d'%r.randint(1,3)),r.randint(100,1820),r.randint(250,1060))
    S.add(SV,960,760,2)
    return S.draw()
def lake():
    a=up(lab('lake_1'),3); m=a.transpose(Image.FLIP_LEFT_RIGHT)
    row=Image.new('RGBA',(1920,540)); row.paste(m,(0,0)); row.paste(a,(960,0))
    S=Scene((0,0,0,255)); S.S.paste(row,(0,0)); S.S.paste(row.transpose(Image.FLIP_TOP_BOTTOM),(0,540))
    r=random.Random(5)
    for bx,by,n in [(520,330,4),(1420,800,5),(1430,200,3),(470,960,3)]:
        for i in range(n): S.add(lab('reed_%d'%r.randint(1,3)),bx+r.randint(-60,60),by+r.randint(-60,60),flip=bx>960)
    for x,y,n in [(700,760,'lily_1'),(790,820,'lily_2'),(1180,360,'lily_3'),(1090,300,'lily_1')]: S.add(lab(n),x,y)
    S.add(SV,1620,560,2)
    return S.draw()
g,me,lk=gold(),meadow(),lake()
for n,i in (('gold',g),('meadow',me),('lake',lk)): i.convert('RGB').save(os.path.join(H,n+'_scene.png'))

# movers: [frames, kind, x, y, scale, params]
M={}
def mv(lst,n,kind,x,y,k=3,**o): lst.append(dict(o,f=[n,n+'_f2'] if n+'_f2' in SP else [n],kind=kind,x=x,y=y,k=k))
G=[]
for x,y,n in [(330,720,'a'),(470,790,'a'),(900,280,'b'),(1080,700,'c'),(1250,800,'b'),(720,850,'c'),(1520,760,'a')]: mv(G,'butterfly_gold_'+n,'fly',x,y)
for x,y,n in [(1060,640,'a'),(1200,590,'a'),(930,830,'b'),(1330,900,'c'),(420,860,'a')]: mv(G,'grasshopper_'+n,'hop',x,y)
mv(G,'wild_beetle','roll',1330,620)
W=[]
for x,y,n in [(780,570,'butterfly_blue_a'),(870,640,'butterfly_blue_a'),(1110,380,'butterfly_blue_b'),(1210,470,'butterfly_blue_c'),(470,800,'butterfly_white_a'),(560,880,'butterfly_white_b'),(1520,520,'butterfly_white_c'),(1000,540,'butterfly_blue_a')]: mv(W,n,'fly',x,y)
mv(W,'hummingbird_a','hover',615,480,2); mv(W,'hummingbird_b','hover',1385,660,2); mv(W,'hummingbird_c','hover',1100,430,2)
mv(W,'wild_moonmoth','fly',300,520)
K=[]
for x,y,n in [(760,300,'dragonfly_blue_a'),(1000,620,'dragonfly_blue_a'),(1190,780,'dragonfly_blue_b'),(850,900,'dragonfly_blue_c'),(640,560,'dragonfly_brown_a'),(1270,520,'dragonfly_brown_b'),(690,180,'dragonfly_brown_c'),(930,430,'extra_emerald'),(1100,160,'extra_scarlet'),(1240,960,'extra_amber'),(720,720,'extra_violet')]: mv(K,n,'dart',x,y)
for x,y,n in [(560,400,'damselfly_a'),(1360,700,'damselfly_b'),(590,640,'damselfly_c')]: mv(K,n,'fly',x,y,slow=1)
for x,y,n in [(520,215,'dragonfly_sit_a'),(1420,690,'dragonfly_sit_b'),(1445,95,'dragonfly_sit_c'),(470,850,'damselfly_a_sit'),(1385,735,'damselfly_b_sit')]: mv(K,n,'sit',x,y)
for x,y,n in [(720,460,'water_strider_a'),(780,500,'water_strider_a'),(1160,620,'water_strider_b'),(880,240,'water_strider_c'),(900,260,'water_strider_c'),(1220,680,'water_strider_a')]: mv(K,n,'skate',x,y)
mv(K,'wild_mayfly','swarm',960,900)
N=[]
rr=random.Random(3)
for i in range(34):
    left=rr.random()<.5
    mv(N,'firefly_'+rr.choice('aaabc'),'blink',rr.randint(380,640) if left else rr.randint(1300,1560),rr.randint(80,1020))

def card(n,letter,note,bg,star=False,k=3,kind='flap'):
    return dict(n=n,l=letter,note=note,bg=bg,star=star,k=k,kind=kind,f=[x for x in (n,n+'_f2') if x in SP],ex=[x for x in (n+'_sit',n+'_dart') if x in SP])
GOLD,MEAD,WAT='#c2b468','#74924a','#3f7a80'
def group(title,stem,bg,notes,why,k=3,kind='flap',letters='abc',sizes=()):
    return dict(title=title,why=why,star=letters.index(why[0].lower()),cards=[card(f'{stem}_{l}',l.upper(),notes[i],bg,l==why[0].lower(),k,kind) for i,l in enumerate(letters)],sizes=list(sizes),bg=bg,k=k)
SECTIONS=[
 ('Gold Plains',[
  group('Red grass','red_grass',GOLD,['Low tufts with seeds hanging off the tips.','Wind combed: every blade swept one way.','Curly red sedge in looping mops.'],'A: the thinnest and lowest, so nobody can think it hides them.',kind='still',sizes=['red_grass_1','red_grass_2','red_grass_3']),
  group('Beard grass','beard_grass',GOLD,['Thin stems with small fluffy heads.','Long white flags blown sideways.','Hollow seed clocks, like dandelions gone over.'],'B: the white flags are the clearest shape at game size.',kind='still',sizes=['beard_grass_1','beard_grass_2']),
  group('Termite mound','termite_mound',GOLD,['Three uneven towers with soft ridges.','One tall cathedral spire with buttresses.','Compass mound: a thin flat wall with a jagged top.'],'A: reads as earth and as a thing you walk around.',k=2,kind='still',sizes=['termite_mound_1','termite_mound_2','termite_mound_3']),
  group('Grasshopper (sits, then jumps)','grasshopper',GOLD,['Green with straw legs.','Big locust: red and pale wings open in the jump.','A stick-like mantis, standing up.'],'B: the only one you really notice when it jumps.',kind='hop'),
  group('Gold Plains butterflies','butterfly_gold',GOLD,['The game butterfly in orange and brown.','Pale swallowtail with brown rim and tails.','Dark copper with a pale edge.'],'C: the darkest, so it stands out on gold, also in grey.'),
 ]),
 ('Berry Meadow',[
  group('Blue butterflies','butterfly_blue',MEAD,['Small pale blue, game shape.','Blue swallowtail.','Round-winged blue.'],'A: pale and light, shows best on green.'),
  group('White butterflies','butterfly_white',MEAD,['Cream, game shape.','Cream swallowtail with orange marks.','Green-marked white.'],'A: the simplest and cleanest.'),
  group('Hummingbird (hovers, darts)','hummingbird',MEAD,['Green back, violet throat, solid wing blur.','Racket tail: two long streamers with violet tips.','Hummingbird hawk moth: an insect that hovers the same way.'],'A: reads as a bird with a long bill. I would take C as well.',k=2,kind='hover'),
 ]),
 ('Lakeside',[
  group('Blue dragonfly','dragonfly_blue',WAT,['Slim powder-blue body, clear wings.','Broad flat pale-blue body.','Dark blue patches on the wings.'],'A: most like a dragonfly. C is the nicest for a second kind.'),
  group('Dragonfly sitting on a reed tip','dragonfly_sit',WAT,['Matches dragonfly A.','Matches dragonfly B.','Matches dragonfly C.'],'A: goes with whichever flying one you pick.',kind='still'),
  group('Brown female dragonfly','dragonfly_brown',WAT,['Slim, grey-clear wings.','Broad orange-brown body.','Cream wing patches.'],'C: the pale patches keep it visible on dark water.'),
  group('Damselfly','damselfly',WAT,['Needle-thin, blue-green.','Jewel demoiselle with broad metallic wings.','A mating pair flying as one little heart.'],'A: needle-thin, clearly not a dragonfly. C is a lovely rare one.'),
  group('Water strider and friends','water_strider',WAT,['Four long legs and two bright dents.','Giant strider with wider legs.','Whirligig beetles circling each other.'],'B: the legs are long enough to read.',kind='skate'),
  group('Fireflies (night)','firefly','#1c2a34',['A hard blinking point.','A small cross of light with a body.','A blue-green one trailing sparks.'],'B: the biggest glow, easy to see at night.',kind='blink'),
 ]),
]
EXTRA=[card('extra_emerald','Emerald','Green body, clear wings.',WAT),card('extra_scarlet','Scarlet','Broad red skimmer.',WAT),card('extra_amber','Amber','Orange patched wings.',WAT),card('extra_violet','Violet','Purple and slim.',WAT)]
WILD=[card('wild_beetle','Gold Plains','A dung beetle pushing its ball across the plain. Why: you stop to see where it is going.',GOLD,kind='flap'),
      card('wild_moonmoth','Berry Meadow','A big pale moon moth with long tails. Why: it is the one you would follow.',MEAD),
      card('wild_mayfly','Lakeside','A mayfly column dancing over the water (see the lake scene). Why: it moves like smoke.',WAT)]

# set check against the game's own things
items=[('rock',ref('rocks/rock_group_1'),3),('tree',ROUND,3),('berry bush',load(os.path.join(ROOT,'art','spots','berry_bush.png')),3),('tall grass',ref('plants/tall_grass_1'),3),('game crab',crab,2),
 ('red grass',p('red_grass_1'),3),('beard grass',p('beard_grass_b'),3),('mound',p('termite_mound_1'),2),('grasshopper',p('grasshopper_b'),3),('butterfly',p('butterfly_gold_c'),3),('dragonfly',p('dragonfly_blue_a'),3),('damselfly',p('damselfly_a'),3),('strider',p('water_strider_b'),3),('beetle',p('wild_beetle'),3),('hummingbird',p('hummingbird_a'),2)]
def setrow(part):
    w=sum(max(up(i,k).width,70)+24 for _,i,k in part); h=max(up(i,k).height for _,i,k in part)+30
    S=Image.new('RGBA',(w,h),(0xc2,0xb4,0x68,255)); d=ImageDraw.Draw(S); x=12
    for n,i,k in part:
        b=up(i,k); S.paste(b,(x,h-20-b.height),b); d.text((x,h-14),n,fill=(40,30,10)); x+=max(b.width,70)+24
    return S
rows=[setrow(items[:5]),setrow(items[5:10]),setrow(items[10:])]
W0=max(r.width for r in rows); col=Image.new('RGBA',(W0,sum(r.height for r in rows)),(0xc2,0xb4,0x68,255)); y=0
for r in rows: col.paste(r,(0,y)); y+=r.height
col.convert('RGB').save(os.path.join(H,'set_check.png'))
for n in ('wild_beetle',): pass

DATA=dict(sp=SP,sv=uri(SV),sections=SECTIONS,extra=EXTRA,wild=WILD,scenes=[
 dict(id='gold',title='Gold Plains: gold field, red belt, mounds',bg=uri(g),m=G),
 dict(id='meadow',title='Berry Meadow with its butterflies, hummingbirds and moon moth',bg=uri(me),m=W),
 dict(id='lake',title='Lakeside by day',bg=uri(lk),m=K),
 dict(id='night',title='Lakeside by night',bg=uri(lk),m=N,night=1)])
T=open(os.path.join(H,'page.html'),encoding='utf-8').read()
T=T.replace('__DATA__',json.dumps(DATA,separators=(',',':'))).replace('__SET__',uri(col))
open(os.path.join(H,'index.html'),'w',encoding='utf-8').write(T)
print(len(T)//1024,'KB')
