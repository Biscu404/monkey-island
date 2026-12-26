"""Scene (colour, grey) and gallery page. Run: python -I sheets.py <ref dir>"""
import os,sys,io,base64,math,random
from PIL import Image,ImageDraw
H=os.path.dirname(os.path.abspath(__file__)); REF=sys.argv[1]
ART=os.path.abspath(os.path.join(H,'..','..'))
G=(0x8f,0x98,0x92,255)
def p(n): return Image.open(os.path.join(H,n+'.png')).convert('RGBA')
def ref(n): return Image.open(os.path.join(REF,n+'.png')).convert('RGBA')
def up(i,k): return i.resize((i.width*k,i.height*k),0)
# ---- scene in COARSE pixels, shown 3x ----
random.seed(3)
S=Image.new('RGBA',(640,360),G); d=ImageDraw.Draw(S)
def blob(cx,cy,rx,ry,col):
    pts=[]
    for i in range(18):
        a=i/18*6.283; r=random.uniform(.75,1.1); pts.append((int(cx+math.cos(a)*rx*r),int(cy+math.sin(a)*ry*r)))
    d.polygon(pts,fill=col)
# gravel flat: a few dozen clumps of small stones (3 to 6 px), never single specks
def stone(x,y,w,h):
    d.ellipse((x,y,x+w-1,y+h),fill=(0x71,0x78,0x74))
    d.ellipse((x,y,x+w-1,y+h-1),fill=random.choice([(0x85,0x86,0x7a),(0x93,0x93,0x84),(0x7c,0x79,0x6c)]))
    d.line((x+1,y,x+w-3,y),fill=(0xbc,0xc0,0xb4))
for _ in range(34):
    cx=random.gauss(468,48); cy=random.gauss(236,26)
    for k in range(random.randint(2,5)):
        stone(int(cx+random.uniform(-8,8)),int(cy+random.uniform(-4,4)),random.randint(3,6),random.randint(2,3))
peb=ref('pebbles')
for x,y in [(352,262),(372,214),(566,206),(590,262),(410,292)]: S.alpha_composite(peb,(x,y))
items=[]
def add(im,x,y,flat=False):
    if isinstance(im,str): im=p(im)
    items.append((0 if flat else 1,y,len(items),im,x-im.width//2,y-im.height))
def rock(n,x,y,*lich):
    add(ref(n),x,y)
    im=ref(n)
    for ln,dx,dy in lich:
        o=p(ln); base=items[-1][3].copy(); m=Image.new('RGBA',base.size); m.alpha_composite(o,(dx,dy))
        a=base.getchannel('A').point(lambda v:255 if v==255 else 0)
        m.putalpha(Image.composite(m.getchannel('A'),Image.new('L',base.size,0),a)); base.alpha_composite(m)
        items[-1]=items[-1][:3]+(base,)+items[-1][4:]
# stone row
rock('rock_group_1',96,104,('lichen_1',9,6),('lichen_3',27,13))
rock('rock_group_2',138,112,('lichen_2',20,5))
rock('flat_rock',186,108,('lichen_1',12,4),('lichen_2',4,7))
rock('rock_group_1',226,100,('lichen_2',12,9))
rock('rock_group_2',288,88)
rock('rock_group_1',500,150,('lichen_1',12,8))
rock('flat_rock',120,250,('lichen_3',9,5),('lichen_2',19,8))
# red moss: one big connected patch in the stone beside the row
for n,x,y in [(3,104,170),(2,120,166),(1,146,164),(2,170,152),(1,188,148),(2,166,166),(3,208,140),(3,218,146),(2,138,154),(3,190,164)]:
    add(f'red_moss_{n}',x,y,True)
# daisies at the foot of rocks, one side only
for n,x,y in [(1,240,106),(2,252,110),(1,256,102),(2,268,106),(1,142,254),(2,154,251)]: add(f'rock_daisy_{n}',x,y)
# cushions on stones and between gravel
for n,x,y in [(1,82,110),(2,92,116),(3,101,113),(1,300,94),(3,311,97),(2,438,232),(3,447,236)]: add(f'cushion_moss_{n}',x,y)
# prickly pear on gravel in the sun
for n,x,y in [('b',484,238),('2',501,244),('b',516,231),('2',470,247)]: add(f'prickly_pear_{n}',x,y)
add('wild_footprint',330,225,True)
for _,_,_,im,x,y in sorted(items,key=lambda t:t[:3]): S.alpha_composite(im,(x,y))
S=up(S,3)
def fine(im,x,y,flip=False):
    if flip: im=im.transpose(0)
    S.alpha_composite(up(im,2),(x-im.width,y-im.height*2))
surv=ref('survivors-26').crop((0,0,48,48)); surv=surv.crop(surv.getbbox())
liz=Image.open(os.path.join(ART,'animals','lizard-turtle','looks','lizard_a.png')).convert('RGBA'); liz=liz.crop(liz.getbbox())
fine(surv,860,600); fine(liz,560,318); fine(liz,1470,748,True); fine(liz,400,748)
S.convert('RGB').save(os.path.join(H,'boulder_fields_scene.png'))
S.convert('L').save(os.path.join(H,'boulder_fields_scene_grey.png'))
# ---- page ----
def uri(i):
    b=io.BytesIO(); i.save(b,'PNG'); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
def img(i,k,c=''): return f'<img class="{c}" src="{uri(i)}" width="{i.width*k}" height="{i.height*k}" alt="">'
def card(letter,n,note,star=False):
    i=p(n); k=max(3,min(9,270//i.width))
    return f'<figure><figcaption><b>{letter}</b>{" ★ favourite" if star else ""}</figcaption><div class="g">{img(i,k)}{img(i,3)}</div><p>{note}</p></figure>'
ROWS=[('1. Red rock moss','red_moss','A',('A thick mat lying in a shallow dip, pale stone lip, white flowers in the middle.','The moss runs through forked cracks, like a red river.','Houseleek: flat red star rosettes with grey-green hearts.'),
   'it is the biggest and calmest mark of the area, and even in grey it is a dark shape on pale stone.',['red_moss_1','red_moss_2','red_moss_3']),
 ('2. Rock daisy','rock_daisy','A',('Yellow daisies on thin stems.','Bent hard by the wind, all heads one way.','Edelweiss: woolly white stars.'),'the gold heads are the clearest at game size.',['rock_daisy_1','rock_daisy_2']),
 ('3. Cushion moss','cushion_moss','A',('Low grey-green domes with a frosted top.','An old cushion grown into a ring, bare stone inside.','Reindeer lichen: a pale antler tangle.'),'solid and dull, so nobody takes it for the green moss you can pick up.',['cushion_moss_1','cushion_moss_2','cushion_moss_3']),
 ('4. Prickly pear','prickly_pear','B',('A clump of round blue-green pads with one yellow flower.','A sprawling chain of long pads like raised ears.','Barrel cactus: ribbed domes with a yellow crown.'),'its open V shape reads as cactus even as a silhouette.',['prickly_pear_b','prickly_pear_2'])]
sc=Image.open(os.path.join(H,'boulder_fields_scene.png')); gr=Image.open(os.path.join(H,'boulder_fields_scene_grey.png'))
crab=Image.open(os.path.join(ART,'flora','crab_rocks','crab_rocks_scene.png')).convert('RGB')
o=['<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Beyond the Reef: plants of Boulder Fields</title><meta name="claude:search" content="Pixel art drafts of plants for the Boulder Fields rocky area of a game, options A, B and C with a test scene in colour and grey."><style>'
'body{margin:0;background:#18181b;color:#eee;font:15px/1.45 system-ui,sans-serif;padding:16px;max-width:1000px;margin-inline:auto}h1{font-size:28px;line-height:1.2}h2{color:#ffd56c;font-size:19px;margin:28px 0 8px}img{image-rendering:pixelated;max-width:100%;height:auto}'
'.row{display:flex;flex-wrap:wrap;gap:8px}figure{margin:0;flex:1 1 290px;background:#242428;border-radius:8px;padding:8px}figcaption b{font-size:28px;margin-right:8px}.g{background:#8f9892;border-radius:6px;padding:12px;display:flex;justify-content:space-between;align-items:flex-end;gap:12px;min-height:90px}p{margin:6px 2px}.sc{width:100%}.sm{background:#8f9892;border-radius:6px;padding:12px;display:flex;flex-wrap:wrap;gap:20px;align-items:flex-end}</style></head><body>'
'<h1>Beyond the Reef: plants of Boulder Fields</h1><p>Drafts, nothing is in the game. In each card the big picture is enlarged and the small one is real game size. Answer with a name and a letter, such as "moss A, cactus C". Mixes are welcome.</p>'
f'<h2>The test scene at real game size (1920×1080)</h2>{img(sc,1,"sc")}<p>Uses my favourites. Rocks are the game\'s own, the lizard is look A from the lizard drafts.</p>'
f'<h2>The same scene in grey (colorblind check)</h2>{img(gr,1,"sc")}']
for title,n,fav,notes,why,fs in ROWS:
    o.append(f'<h2>{title}</h2><div class="row">'+''.join(card(l,f'{n}_{l.lower()}',notes[i],l==fav) for i,l in enumerate('ABC'))+'</div>')
    o.append(f'<p>★ {fav}: {why}</p><p>Favourite in its sizes:</p><div class="sm">'+''.join(img(p(q),6) for q in fs)+'</div>')
o.append('<h2>5. Lichen on rocks (two options)</h2><div class="row">'+card('A','lichen_a','Pale yellow-grey patches with rust spots, ragged edges.',True)+card('B','lichen_b','Old ring lichen: broken circles.')+'</div><p>★ A: rings look too neat when repeated. Sizes of A:</p><div class="sm">'+''.join(img(p(q),8) for q in ['lichen_1','lichen_2','lichen_3'])+'</div>')
o.append('<h2>Wild card: the giant footprint</h2><div class="row">'+card('','wild_footprint','A huge bare footprint pressed into the stone, rain water in the heel and red moss creeping into it. Why: you stop and wonder who was here.')+'</div>')
o.append(f'<h2>Next to Crab Rocks (batch 3)</h2><p>Top: Boulder Fields. Bottom: Crab Rocks.</p>{img(sc.convert("RGB").crop((0,0,1200,620)),1,"sc")}{img(crab.crop((0,100,1200,720)),1,"sc")}</body></html>')
open(os.path.join(H,'index.html'),'w',encoding='utf-8').write(''.join(o))
