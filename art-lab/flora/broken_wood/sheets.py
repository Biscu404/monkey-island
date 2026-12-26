"""Scenes (ash as drawn and a step lighter, colour and grey), set picture and page. Run: python -I sheets.py <art dir>"""
import os,sys,io,base64,random
from PIL import Image
H=os.path.dirname(os.path.abspath(__file__)); ART=sys.argv[1]
B=os.path.abspath(os.path.join(H,'..','..','burnt'))
G=(0x7a,0x7c,0x56,255)
def p(n): return Image.open(os.path.join(H,n+'.png')).convert('RGBA')
def bt(n): return Image.open(os.path.join(B,n+'.png')).convert('RGBA')
def ref(r): return Image.open(os.path.join(ART,r+'.png')).convert('RGBA')
def up(i,k): return i.resize((i.width*k,i.height*k),0)
surv=ref('review/visual-foundation-01/sprites/survivors-26') if os.path.exists(os.path.join(ART,'review/visual-foundation-01/sprites/survivors-26.png')) else None
surv=surv.crop((0,0,48,48)); surv=surv.crop(surv.getbbox())
def lighter(im,t=.24):
    a=im.getchannel('A'); r=Image.blend(im.convert('RGB'),Image.new('RGB',im.size,(0xc4,0xbe,0xae)),t).convert('RGBA'); r.putalpha(a); return r
def scene(light):
    S=Image.new('RGBA',(1920,1080),G)
    def put(im,x,y,k=3):
        b=up(im,k); S.paste(b,(int(x-b.width/2),int(y-b.height)),b)
    spots=[(1,520,610),(2,840,720),(3,330,740),(1,1090,640),(2,1360,460),(3,1180,900),(2,640,930),(3,1600,360)]
    for layer in ('_rim','_ash','_core'):
        for n,x,y in spots:
            im=bt(f'burnt_ground_{n}{layer}'); put(lighter(im) if light and layer!='_rim' else im,x,y)
    things=[]
    def add(im,x,y,k=3,order=None):
        if isinstance(im,str): im=p(im) if os.path.exists(os.path.join(H,im+'.png')) else bt(im)
        things.append((order or y,len(things),im,x,y,k))
    # trees and fallen wood (already drawn)
    add('charred_tree_big_1',230,520); add('charred_tree_medium_1',1420,420); add('charred_tree_medium_2',660,330)
    add('charred_tree_small_1',930,280); add('charred_tree_small_2',130,830); add('charred_tree_medium_1',1810,900)
    add('snapped_trunk_2',760,560); add('burnt_log_2',1210,800); add('burnt_stump_2',420,930); add('burnt_stump_1',1640,620)
    # wreck at the side (FINE)
    add(ref('wreck/A_island_hopper/tail'),1700,780,2); add(bt('wreck_wing_torn_1'),1500,1040,2); add(bt('wreck_cables_1'),1640,900,2)
    # fireweed: one big connected patch, thick by the fallen trunk and thinning out, gaps of ash inside
    r=random.Random(5); put_at=[]
    for cx,cy,n,names,rx,ry in [(1040,590,9,'1122',90,40),(940,650,8,'1223',80,34),(850,640,4,'123',60,30),(1120,540,4,'223',50,26),(880,700,3,'23',60,20),(1200,520,2,'3',30,16),(760,660,2,'3',24,20),(1010,720,2,'23',40,14)]:
        got=0
        for _ in range(400):
            if got==n: break
            x,y=cx+r.randint(-rx,rx),cy+r.randint(-ry,ry)
            if all(((x-a)/34)**2+((y-b)/20)**2>1 for a,b in put_at): put_at.append((x,y)); got+=1; add('fireweed_'+r.choice(names),x,y)
    # ash fern: low curls in the black ash
    for n,x,y in [(1,430,488),(2,462,506),(1,482,474),(2,405,478),(2,520,520),(1,640,842),(2,672,862),(2,612,860),(1,310,668),(2,345,684),(1,1345,372),(2,1372,392)]:
        add(f'ash_fern_{n}',x,y,3,max(y,640) if y>600 else y)
    # shoots on stumps and trunk feet
    add('stump_shoots_1',418,884,3,931); add('stump_shoots_2',762,520,3,561); add('stump_shoots_2',1645,590,3,621); add('stump_shoots_1',272,516,3,521)
    # shelf fungus on standing trunks and the log
    add('shelf_fungus_1',1446,357,3,421); add('shelf_fungus_2',1400,300,3,422); add('shelf_fungus_1',268,420,3,522); add('shelf_fungus_2',1835,830,3,901); add('shelf_fungus_2',1185,775,3,801)
    add('wild_seat',1320,990)
    add('burnt_grass_1',540,780); add('burnt_grass_2',600,800); add('burnt_grass_1',1050,860); add('burnt_bush_1',220,990)
    add(surv,1130,610,2); add(surv,520,700,2)
    for _,_,im,x,y,k in sorted(things,key=lambda t:t[:2]): put(im,x,y,k)
    n='broken_wood_light' if light else 'broken_wood_dark'
    S.convert('RGB').save(os.path.join(H,n+'_scene.png')); S.convert('L').save(os.path.join(H,n+'_scene_grey.png'))
    return S.convert('RGB')
dark=scene(False); light=scene(True)
# ---- set picture: next to the game's pieces ----
T=Image.new('RGBA',(520,84),G); x=4
crab=ref('animals/crab'); al=crab.getchannel('A')
def band(n,used):
    i=0
    while not used(i): i+=1
    j=i
    while j<n and used(j): j+=1
    return i,j
y0,y1=band(crab.height,lambda y:al.crop((0,y,crab.width,y+1)).getbbox() is not None)
x0,x1=band(crab.width,lambda x:al.crop((x,y0,x+1,y1)).getbbox() is not None)
crab=crab.crop((x0,y0,x1,y1))
for im,k in [(ref('rocks/rock_group_1'),1),(bt('charred_tree_small_1'),1),(ref('spots/berry_bush'),1),(ref('plants/tall_grass_1'),1),(crab,1),(p('fireweed_1'),1),(p('ash_fern_1'),1),(p('stump_shoots_1'),1),(p('shelf_fungus_1'),1),(p('wild_seat'),1)]:
    T.alpha_composite(im,(x,78-im.height)); x+=im.width+6
T=up(T.crop((0,0,x,84)),3).convert('RGB')
T.save(os.path.join(H,'set.png')); T.convert('L').save(os.path.join(H,'set_grey.png'))
# ---- page ----
def uri(i):
    b=io.BytesIO(); i.save(b,'PNG'); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
def img(i,k=1,c=''): return f'<img class="{c}" src="{uri(i)}" width="{i.width*k}" height="{i.height*k}" alt="">'
def card(letter,n,note,star=False):
    i=p(n); k=max(3,min(9,240//i.width))
    return f'<figure><figcaption><b>{letter}</b>{" ★ my pick" if star else ""}</figcaption><div class="g">{img(i,k)}{img(i,3)}</div><p>{note}</p></figure>'
def sizes(fs): return '<p>My pick in its sizes:</p><div class="sm">'+''.join(img(p(q),6) for q in fs)+'</div>'
ROWS=[('1. Fireweed','fireweed','A',('A loose stand of pink spikes on dark stems.','One big spike with a nodding crown and small ones at the foot.','Gone to seed: the same stems with white silk.'),
  'ash shows through it, and the dark stems with pale tips still read in grey.',['fireweed_1','fireweed_2','fireweed_3']),
 ('2. Ash fern','ash_fern','A',('Two thick curled heads and a few open fronds.','One giant coil with two small ones.','Horsetails: banded green rods, the first thing up after a fire.'),
  'it reads as a young fern and sits low. B is bolder but looks odd when repeated.',['ash_fern_1','ash_fern_2']),
 ('3. Stump shoots','stump_shoots','A',('A tight bunch of fresh shoots.','Long whips arching out of the old wood.','A moss crown that drapes over the stump, with spore stalks.'),
  'it has the most leaf, so it shows against the dark wood.',['stump_shoots_1','stump_shoots_2']),
 ('4. Shelf fungus','shelf_fungus','A',('Three cream shelves stacked.','One wide banded fan (turkey tail).','Burn morels at the foot of a trunk: honeycomb caps.'),
  'three clear steps, and the palest thing on a black trunk.',['shelf_fungus_1','shelf_fungus_2'])]
o=['<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Beyond the Reef: plants of Broken Wood</title><meta name="claude:search" content="Pixel art drafts of new plants for the burnt Broken Wood area of a game, options A, B and C with test scenes on dark and lighter ash."><style>'
'body{margin:0 auto;background:#18181b;color:#eee;font:15px/1.45 system-ui,sans-serif;padding:16px;max-width:1000px}h1{font-size:28px;line-height:1.2}h2{color:#ffd56c;font-size:19px;margin:28px 0 8px}img{image-rendering:pixelated;max-width:100%;height:auto}'
'.row{display:flex;flex-wrap:wrap;gap:8px}figure{margin:0;flex:1 1 290px;background:#242428;border-radius:8px;padding:8px}figcaption b{font-size:28px;margin-right:8px}.g{background:#7a7c56;border-radius:6px;padding:12px;display:flex;justify-content:space-between;align-items:flex-end;gap:12px;min-height:90px}p{margin:6px 2px}.sc{width:100%}.sm{background:#4a3a32;border-radius:6px;padding:12px;display:flex;flex-wrap:wrap;gap:20px;align-items:flex-end}</style></head><body>'
'<h1>Beyond the Reef: plants of Broken Wood</h1><p>Drafts, nothing is in the game. In each card the big picture is enlarged and the small one is real game size. No animals here. Answer with a name and a letter, such as "fireweed A, fungus B". Also say which ash: dark or lighter. Mixes are welcome.</p>'
'<h2>Scene 1: ash as drawn</h2><p>Real game size is 1920×1080; click and zoom if your screen shrinks it.</p>'+img(dark,1,'sc')+'<h2>Scene 2: ash one step lighter (easier to see a survivor)</h2>'+img(light,1,'sc')+
'<h2>Both in grey (colorblind check)</h2>'+img(dark.convert('L'),1,'sc')+img(light.convert('L'),1,'sc')]
for title,n,fav,notes,why,fs in ROWS:
    o.append(f'<h2>{title}</h2><div class="row">'+''.join(card(l,f'{n}_{l.lower()}',notes[i],l==fav) for i,l in enumerate('ABC'))+'</div>')
    o.append(f'<p>★ {fav}: {why}</p>'+sizes(fs))
o.append('<h2>Wild card: the seat</h2><div class="row">'+card('','wild_seat','A passenger seat thrown from the plane, with fireweed grown up through it. Why: the crash and the new life in one look.')+'</div>')
o.append('<h2>Weak points</h2><p>Pink in the middle of a fireweed spike is as light as the ground in grey; only the pale tips and dark stems carry it. Fireweed leaves are thin and fade on dark ash, and a big patch can look a bit like rows. The lighter ash helps the survivor but makes the pink fireweed fainter. The small fern and small fungus are only a few pixels and read as dots of colour. Shelf fungus B can look like bread, and morels C are a bit busy at game size.</p>')
o.append('<h2>Next to the game: rock, burnt tree, berry bush, tall grass, crab, then the new ones</h2>'+img(T,1,'sc')+img(T.convert('L'),1,'sc')+'</body></html>')
open(os.path.join(H,'index.html'),'w',encoding='utf-8').write(''.join(o))
