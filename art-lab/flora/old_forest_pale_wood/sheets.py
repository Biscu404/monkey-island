"""Scenes (colour and grey), set picture and page. Run: python -I sheets.py <newest art dir>"""
import os,sys,io,base64,random
from PIL import Image,ImageDraw,ImageChops
H=os.path.dirname(os.path.abspath(__file__)); ART=sys.argv[1]
OLD=(0x4c,0x66,0x40,255); PALE=(0xa3,0xb2,0x72,255)
def p(n): return Image.open(os.path.join(H,n+'.png')).convert('RGBA')
def ref(r): return Image.open(os.path.join(ART,r+'.png')).convert('RGBA')
def up(i,k): return i.resize((i.width*k,i.height*k),0)
TR=ref('trees/trees')
al=TR.getchannel('A')
def tree(x,y):
    """the whole tree around point (x,y) of the sheet, by flood fill on its opaque pixels"""
    m=al.point(lambda a:255 if a>200 else 0); assert m.getpixel((x,y)),(x,y)
    m2=m.copy(); ImageDraw.floodfill(m2,(x,y),128)
    bb=m2.point(lambda a:255 if a==128 else 0).getbbox(); return TR.crop(bb)
def sheet_first(row_y):
    """first tree of the row that crosses row_y"""
    for x in range(0,400):
        if al.getpixel((x,row_y))>200: return tree(x,row_y)
    raise SystemExit('no tree at %d'%row_y)
surv=ref('survivor/survivors') if os.path.exists(os.path.join(ART,'survivor/survivors.png')) else None
def survivor():
    f=os.path.join(os.path.dirname(ART),'art','review','visual-foundation-01','sprites','survivors-26.png')
    f=f if os.path.exists(f) else 'D:/Monkey Island/art/review/visual-foundation-01/sprites/survivors-26.png'
    s=Image.open(f).convert('RGBA').crop((0,0,48,48)); return s.crop(s.getbbox())
SV=survivor()
# trees of the game: round broadleaf, dark broadleaf, pale trunk
def crop_at(cx,cy):
    for r in range(0,40):
        for dx in range(-r,r+1):
            for dy in (-r,r):
                if al.getpixel((cx+dx,cy+dy))>200: return tree(cx+dx,cy+dy)
sc=TR.width/600.0
ROUND=crop_at(int(20*sc),int(28*sc)); DARK=crop_at(int(272*sc),int(130*sc)); PALE_T=crop_at(int(13*sc),int(283*sc))
BROWN_S=crop_at(int(363*sc),int(28*sc)); PALE_S=crop_at(int(65*sc),int(283*sc))
class Scene:
    def __init__(s,g): s.S=Image.new('RGBA',(1920,1080),g); s.things=[]; s.g=g
    def add(s,im,x,y,k=3,order=None,flip=False):
        if isinstance(im,str): im=p(im)
        if flip: im=im.transpose(Image.FLIP_LEFT_RIGHT)
        s.things.append((y if order is None else order,len(s.things),im,x,y,k))
    def draw(s):
        for _,_,im,x,y,k in sorted(s.things,key=lambda t:t[:2]):
            b=up(im,k); s.S.paste(b,(int(x-b.width/2),int(y-b.height)),b)
        return s.S
def patch(S,r,cx,cy,rx,ry,names,n,dx=40,dy=24):
    got=[]
    for _ in range(600):
        if len(got)==n: break
        x,y=cx+r.randint(-rx,rx),cy+r.randint(-ry,ry)
        if all(((x-a)/dx)**2+((y-b)/dy)**2>1 for a,b in got):
            got.append((x,y)); S.add(r.choice(names),x,y,flip=r.random()<.5)
def blobs(img,colour,alpha,spots):
    """soft-stepped patches of shade or light on the ground, two hard steps (no blur)"""
    m=Image.new('L',(640,360),0); d=ImageDraw.Draw(m)
    for x,y,rx,ry in spots:
        for k,a in ((1.0,alpha//2),(0.72,alpha)):
            d.ellipse([(x-rx*k)//3,(y-ry*k)//3,(x+rx*k)//3,(y+ry*k)//3],fill=a)
    m=m.resize((1920,1080),0)
    return Image.composite(Image.new('RGBA',img.size,colour),img,m)
def roof(img):
    """the dark leaf roof: everything a step darker and bluer, with a few light gaps"""
    dark=ImageChops.multiply(img.convert('RGB'),Image.new('RGB',img.size,(196,214,208))).convert('RGBA')
    m=Image.new('L',(640,360),0); d=ImageDraw.Draw(m)
    for x,y,rx,ry in [(620,560,190,120),(1330,700,230,140),(1010,230,150,90)]:
        d.ellipse([(x-rx)//3,(y-ry)//3,(x+rx)//3,(y+ry)//3],fill=255)
        d.ellipse([(x+rx*.6)//3,(y-ry*.2)//3,(x+rx*1.3)//3,(y+ry*.5)//3],fill=255)
    return Image.composite(img,dark,m.resize((1920,1080),0))
def old(night):
    S=Scene(OLD); r=random.Random(7)
    for x,y,t in [(180,330,DARK),(520,260,ROUND),(860,190,DARK),(1420,280,DARK),(1780,420,ROUND),(100,800,ROUND),(1840,900,DARK),(1130,420,DARK)]: S.add(t,x,y)
    logs=[(820,600,'wood/fallen_log_1'),(1500,520,'wood/hollow_log'),(360,930,'wood/fallen_log_2')]
    for x,y,n in logs: S.add(ref(n),x,y)
    for x,y in [(450,700),(1260,900),(1600,1000),(700,380),(1000,800)]: S.add(ref('wood/leaf_litter_1'),x,y,order=y-200)
    S.add(ref('wood/root_tangle'),960,460)
    g='_night' if night else ''
    for x,y,n in [(790,612,'glow_shroom_1'),(862,618,'glow_shroom_2'),(1470,532,'glow_shroom_1'),(330,942,'glow_shroom_1'),(398,946,'glow_shroom_2'),(1548,528,'glow_shroom_2'),(925,466,'glow_shroom_2'),(1180,424,'glow_shroom_2')]:
        S.add(n+g,x,y)
    # heliconia in two light gaps
    for x,y,n in [(560,560,'heliconia_1'),(640,585,'heliconia_2'),(505,600,'heliconia_3'),(1330,690,'heliconia_1'),(1415,672,'heliconia_1'),(1375,730,'heliconia_2'),(1470,720,'heliconia_3')]: S.add(n,x,y)
    # bromeliads on logs and trunks
    for x,y in [(330,520),(980,330),(1700,700)]: S.add(BROWN_S,x,y)
    for x,y,n,o in [(838,574,'bromeliad_top_1',601),(788,578,'bromeliad_top_3',601),(1512,494,'bromeliad_top_2',521),(380,904,'bromeliad_top_1',931),(321,452,'bromeliad_1',521),(990,276,'bromeliad_2',331),(1691,646,'bromeliad_3',701),(1710,612,'bromeliad_2',701)]:
        S.add(n,x,y,order=o)
    for x,y in [(245,500),(268,540),(1650,640),(1690,680),(1620,690),(720,960),(770,985)]: S.add(ref('plants/fern_1'),x,y)
    # ant trail: 22 ants in a line to a hole
    hole=Image.new('RGBA',(7,4),(0,0,0,0)); d=ImageDraw.Draw(hole); d.ellipse([0,0,6,3],fill=(0x8a,0x62,0x3c,255)); d.ellipse([2,1,4,2],fill=(0x2e,0x1f,0x16,255))
    S.add(hole,1112,872,order=600)
    for i in range(22):
        x=700+i*18.5; y=800+int(70*(i/21)**1.6)+(3 if i%3==0 else 0)
        S.add('leaf_ant_a' if i%2 else 'leaf_ant_a2',x,y,order=600)
    S.add('wild_stone_head',1120,610)
    S.add('morpho_a',680,470); S.add('morpho_2',1010,330); S.add('morpho_3',1550,780)
    S.add(SV,760,700,2); S.add(SV,1240,780,2)
    img=roof(S.draw())
    if night:
        img=ImageChops.multiply(img.convert('RGB'),Image.new('RGB',img.size,(126,142,184))).convert('RGBA')
        for x,y,n in [(790,612,'glow_shroom_1'),(862,618,'glow_shroom_2'),(1470,532,'glow_shroom_1'),(330,942,'glow_shroom_1'),(398,946,'glow_shroom_2'),(1548,528,'glow_shroom_2'),(925,466,'glow_shroom_2'),(1180,424,'glow_shroom_2')]:
            b=up(p(n+'_night'),3); base=up(p(n),3)
            diff=ImageChops.difference(b.convert('RGB'),base.convert('RGB')).convert('L').point(lambda v:255 if v>8 else 0)
            img.paste(b,(int(x-b.width/2),int(y-b.height)),diff)
    return img.convert('RGB')
def pale():
    S=Scene(PALE); r=random.Random(11)
    for x,y in [(110,300),(360,190),(640,230),(1240,180),(1560,240),(1820,330),(90,820),(1830,800),(110,1200),(1760,1210),(930,1260)]: S.add(PALE_T,x,y)
    for x,y in [(520,420),(905,330),(1250,470),(1500,720),(300,860),(820,860),(1330,930),(1120,300)]: S.add(PALE_S,x,y)
    patch(S,r,700,460,80,36,['swamp_orchid_1','swamp_orchid_1','swamp_orchid_2'],4,44,26)
    patch(S,r,1390,420,70,30,['swamp_orchid_1','swamp_orchid_2'],3,44,26)
    patch(S,r,420,620,110,70,['water_fern_1','water_fern_1','water_fern_2','water_fern_3'],11,52,28)
    patch(S,r,1600,600,80,60,['water_fern_1','water_fern_2','water_fern_3'],6,52,28)
    for x,y,n in [(540,428,'bark_curls_1'),(490,436,'bark_curls_3'),(925,338,'bark_curls_2'),(1270,478,'bark_curls_1'),(1225,486,'bark_curls_3'),(322,868,'bark_curls_2'),(842,868,'bark_curls_1'),(800,872,'bark_curls_3'),(1352,938,'bark_curls_2')]:
        S.add(n,x,y)
        S.add(ref('plants/grass_low_1'),x+r.randint(-16,16),y+6)
    for x,y in [(1220,600),(600,860),(1520,860),(860,620)]: S.add(ref('plants/grass_low_2'),x,y)
    S.add('wild_ghost',1120,660)
    S.add('woodpecker_a',905-12,300,2,order=331); S.add('woodpecker_knock2',1500-12,688,2,order=721)
    S.add('woodpecker_fly1',900,300,2,order=2000)
    for x,y,n in [(1085,585,'white_moth_a'),(1145,560,'white_moth_a2'),(1180,610,'white_moth_a'),(620,760,'white_moth_a2'),(660,735,'white_moth_a')]: S.add(n,x,y,order=1500)
    S.add(SV,980,640,2); S.add(SV,470,720,2)
    img=S.draw()
    base=Image.new('RGBA',img.size,PALE)
    # shade and sun spots only tint the ground
    ground=blobs(blobs(base,(0x5a,0x70,0x58,255),90,[(420,640,380,190),(720,440,240,120),(1640,540,260,150),(1400,420,220,110)]),(0xe6,0xe8,0xa8,255),110,[(1120,640,230,120),(640,770,150,80),(1500,200,170,80)])
    bare=ImageChops.difference(img.convert('RGB'),base.convert('RGB')).convert('L').point(lambda v:255 if v==0 else 0)
    return Image.composite(ground,img,bare).convert('RGB')
day=old(False); night=old(True); heart=pale()
for n,i in [('old_day',day),('old_night',night),('pale_heart',heart)]:
    i.save(os.path.join(H,n+'_scene.png')); i.convert('L').save(os.path.join(H,n+'_scene_grey.png'))
def uri(i):
    b=io.BytesIO(); i.save(b,'PNG'); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
def img(i,k=1,c=''): return f'<img class="{c}" src="{uri(i)}" width="{i.width*k}" height="{i.height*k}" alt="">'
def card(letter,n,note,g,star,fine):
    i=p(n); k=max(5,min(9,230//i.width)); r=2 if fine else 3
    return f'<figure><figcaption><b>{letter}</b>{" ★ my pick" if star else ""}</figcaption><div class="g {g}">{img(i,k)}{img(i,r)}</div><p>{note}</p></figure>'
def sizes(fs,g,fine):
    return f'<div class="sm {g}">'+''.join(img(p(q),6) for q in fs)+'</div>'
def row(title,n,notes,why,fs,g,label,fine=False):
    h=f'<h3>{title}</h3><div class="row">'+''.join(card(l,f'{n}_{l.lower()}',notes[i],g,l=='A',fine) for i,l in enumerate('ABC'))+'</div>'
    return h+f'<p>★ A: {why}</p><p class="q">{label}</p>'+sizes(fs,g,fine)
OLDR=[('Heliconia','heliconia',('Paddle leaves with two hanging zigzag flowers.','One long flower chain off an arching stalk, big leaves.','Torch ginger: flame heads on bare canes.'),
   'the best plant shape, clearly a heliconia. B is very close to it.',['heliconia_1','heliconia_2','heliconia_3'],'My pick, large, medium and single:'),
 ('Bromeliad (sits on trunks and logs)','bromeliad',('Stiff rosette with a red heart.','A tall red flower sword.','A hanging beard with long trails.'),
   'reads as one leafy rosette even on a log.',['bromeliad_1','bromeliad_2','bromeliad_3','bromeliad_top_1','bromeliad_top_2','bromeliad_top_3'],'My pick: three from the side for trunks, three from above for logs:'),
 ('Glow mushrooms','glow_shroom',('A row of round caps on a rotten stick.','Tall pointed bonnets.','Flat ears stepping up a broken stub.'),
   'the clearest "mushrooms" shape, and it sits well on a log.',['glow_shroom_1','glow_shroom_2','glow_shroom_1_night','glow_shroom_2_night'],'My pick, two sizes, by day and by night:'),
 ('Morpho butterfly','morpho',('The classic bright blue.','Swallow tails with a pale stripe.','Glasswing: clear windows in a pale frame.'),
   'the blue flash is what you notice, and it stands out in grey.',['morpho_a','morpho_2','morpho_3'],'My pick: open, half, shut:'),
 ('Leaf-cutter ant','leaf_ant',('A green leaf bit carried flat.','The leaf held upright like a sail.','Carrying white petals.'),
   'a trail of green bits reads as leaf-cutters at once.',['leaf_ant_a','leaf_ant_a2'],'My pick, two steps (the trail is in the scene):')]
PALER=[('Swamp orchid','swamp_orchid',('A tall spike of white flowers, broad folded leaves.','A big arching spray.','Lantern orchid: white closed bells on a bent cane.'),
   'upright and calm, the easiest to tell from everything else.',['swamp_orchid_1','swamp_orchid_2'],'My pick, group and single:'),
 ('Water fern','water_fern',('Upright fronds with new pink-bronze ones in the middle.','A stiff fan on a stubby trunk.','Curled pink fiddleheads standing over low fronds.'),
   'feathery and upright, so it does not look like bracken.',['water_fern_1','water_fern_2','water_fern_3'],'My pick, large, medium and single:'),
 ('Paper bark curls','bark_curls',('Loose strips with rolled ends.','Two big scrolls standing on end.','A long ribbon looped over a stick.'),
   'several strips in grass, so it is less like something to pick up.',['bark_curls_1','bark_curls_2','bark_curls_3'],'My pick, three sizes:'),
 ('Woodpecker','woodpecker',('Barred back, tan face, dull red cap.','Tall swept crest and white cheek stripe.','A nuthatch that walks head down, blue back.'),
   'the striped back reads on a pale trunk.',['woodpecker_cling','woodpecker_knock2','woodpecker_fly1','woodpecker_fly2'],'My pick: cling, knock, two flying:'),
 ('White moth','white_moth',('Soft round wings, two grey marks.','Long tails, like a moon moth.','Plume moth: thin crossed wings.'),
   'the biggest white shape, so it shows best.',['white_moth_a','white_moth_a2'],'My pick, wings up and down:')]
o=['<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Beyond the Reef: Old Forest and Pale Wood</title><meta name="claude:search" content="Pixel art drafts of new plants and small animals for the Old Forest and Pale Wood areas of a game, options A, B and C with day, night and colorblind grey test scenes."><style>'
'body{margin:0 auto;background:#18181b;color:#eee;font:15px/1.45 system-ui,sans-serif;padding:16px;max-width:1000px}h1{font-size:28px;line-height:1.2}h2{color:#ffd56c;font-size:23px;margin:34px 0 6px}h3{color:#ffd56c;font-size:18px;margin:26px 0 8px}img{image-rendering:pixelated;max-width:100%;height:auto}'
'.row{display:flex;flex-wrap:wrap;gap:8px}figure{margin:0;flex:1 1 290px;background:#242428;border-radius:8px;padding:8px}figcaption b{font-size:28px;margin-right:8px}.g{border-radius:6px;padding:12px;display:flex;justify-content:space-between;align-items:flex-end;gap:12px;min-height:90px}.old{background:#4c6640}.pale{background:#a3b272}p{margin:6px 2px}.q{color:#bbb}.sc{width:100%}.sm{border-radius:6px;padding:12px;display:flex;flex-wrap:wrap;gap:22px;align-items:flex-end}</style></head><body>'
'<h1>Beyond the Reef: Old Forest and Pale Wood</h1><p>Drafts, nothing is in the game. In each card the big picture is enlarged and the small one is real game size. Answer with a name and a letter, such as "heliconia B, moth A". Mixes are welcome.</p>'
'<h2>The scenes, at real game size</h2><p>1920×1080. Click or zoom if your screen shrinks them. The trees, logs, ferns and grass are the game\'s own; the dark roof, night and light spots are only my imitation.</p>'
'<h3>Old Forest by day</h3>'+img(day,1,'sc')+'<h3>Old Forest by night</h3>'+img(night,1,'sc')+'<h3>Pale Wood heart</h3>'+img(heart,1,'sc')+
'<h3>The same in grey (colorblind check)</h3>'+img(day.convert('L'),1,'sc')+img(night.convert('L'),1,'sc')+img(heart.convert('L'),1,'sc')+'<h2>Old Forest</h2>']
for r_ in OLDR: o.append(row(*r_[:3],r_[3],r_[4],'old',r_[5]))
o.append('<h3>Wild card: the stone face</h3><div class="row">'+card('','wild_stone_head','An old carved head held by roots, a bromeliad on its crown. Why: somebody was on this island before you.','old',False,False)+'</div><h2>Pale Wood</h2>')
for r_ in PALER: o.append(row(*r_[:3],r_[3],r_[4],'pale',r_[5],r_[1]=='woodpecker'))
o.append('<h3>Wild card: the ghost sapling</h3><div class="row">'+card('','wild_ghost','A young tree with all-white leaves, moths around it. Why: it looks like a patch of light that stayed.','pale',False,False)+'</div>')
o.append('<h2>Weak points</h2><p>At night the whole Old Forest goes very dark: only the mushrooms stand out, and the game may need a little more light there. By day the ants and small mushrooms are just specks. The bromeliad is small on a big trunk, and its red heart reads orange. Heliconia claws look more orange than red at game size. In grey, the water fern is the weakest plant on the pale ground, and its pink new fronds nearly disappear; the dark green has to carry it. The woodpecker is tiny against the wide pale trunks.</p><p>For the photos I only glanced at a heliconia, a swamp orchid and a water fern; the rest is from memory.</p></body></html>')
open(os.path.join(H,'index.html'),'w',encoding='utf-8').write(''.join(o))
