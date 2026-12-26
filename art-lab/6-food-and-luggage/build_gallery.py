import base64,glob,io,os
from PIL import Image,ImageDraw
H=os.path.dirname(os.path.abspath(__file__))+'/'
R=H+'../_reference/'
beach=Image.open(R+'game-beach.png').convert('RGB');meadow=Image.open(R+'game-meadow-top-half.png').convert('RGB')
def ground(kind,w,h):
    src,tx,ty,tw,th=(beach,676,306,92,104) if kind=='b' else (meadow,628,204,110,66)
    t=src.crop((tx,ty,tx+tw,ty+th)); bg=Image.new('RGB',(w,h))
    for j in range(h//th+1):
        for i in range(w//tw+1):
            c=t
            if i%2: c=c.transpose(0)
            if j%2: c=c.transpose(1)
            bg.paste(c,(i*tw,j*th))
    return bg,src
def survivor(bg,src,foot):
    s=src.crop((617,283,663,371)); m=Image.new('L',s.size); p=m.load()
    for j in range(88):
        for i in range(46):
            e=((i-23)/23)**2+((j-44)/44)**2
            p[i,j]=int(255*(1 if e<.6 else max(0,(1-e)/.4)))
    bg.paste(s,(4,foot-82),m)
def put(bg,spr,cx,foot,shadow=True):
    spr=spr.crop(spr.getbbox()); spr=spr.resize((spr.width*2,spr.height*2),0)
    if shadow:
        rx=spr.width*.52; ry=max(5,rx*.22); sx,sy=cx+rx*.12,foot-ry*.45
        m=Image.new('L',bg.size); ImageDraw.Draw(m).ellipse((sx-rx,sy-ry,sx+rx,sy+ry),fill=61)
        bg.paste((20,24,30),(0,0),m)
    bg.paste(spr,(cx-spr.width//2,foot-spr.height),spr)
def now(n):
    f=glob.glob('D:/Monkey Island/art/*/'+n+'.png') or glob.glob('D:/Monkey Island/.claude/worktrees/overnight/art/*/'+n+'.png')
    im=Image.open(f[0]).convert('RGBA')
    if n=='crab' and im.width>24:
        a=im.split()[3]; cols=[x for x in range(im.width) if a.crop((x,0,x+1,im.height)).getbbox()]
        end=cols[0]
        while end+1 in cols: end+=1
        im=im.crop((0,0,end+1,im.height)); rows=[y for y in range(im.height) if im.split()[3].crop((0,y,im.width,y+1)).getbbox()]
        e=rows[0]
        while e+1 in rows: e+=1
        im=im.crop((0,0,im.width,e+1))
        if im.width>im.height*1.7: im=im.crop((0,0,im.width//2,im.height))
    return im
def cell(spr,n,kind):
    bb=spr.getbbox(); sw,sh=(bb[2]-bb[0])*2,(bb[3]-bb[1])*2
    flat=n=='burn_mark'
    w=max(150,66+sw+14); h=max(96,sh+16)
    bg,src=ground(kind,w,h); foot=h-8
    survivor(bg,src,foot)
    cx=60+(w-60)//2
    put(bg,spr,cx,foot,not flat)
    return bg
def slot(spr):
    s=spr.crop(spr.getbbox()); s=s.resize((s.width*2,s.height*2),0)
    if s.width>54 or s.height>54: return None
    b=Image.new('RGB',(54,54),(206,189,146)); b.paste(s,((54-s.width)//2,(54-s.height)//2),s); return b
def tag(im,cls,z=1):
    b=io.BytesIO(); im.save(b,'PNG',optimize=True)
    return f'<img class="{cls}" width="{im.width*z}" src="data:image/png;base64,{base64.b64encode(b.getvalue()).decode()}">'
# asset: name | favourite | why | six lines
T='''coconut|Coconut|1|the shaggy husk reads as a real coconut at once.|Shaggy husk.|Green young nut.|Husk strip peeled and tied.|Dark, bare and hard.|Split with a pale crack.|Sun-bleached and sandy.
half_coconut|Half coconut|1|the husk fringe matches the whole coconut.|Husk fringe.|Green rind.|With a strip and binding.|Dark shell.|Cracked side.|Bleached and sandy.
shell|Shell cup|1|it keeps the same fringe as my coconut.|Husk fringe.|Green rind.|Tied with a strip.|Dark and smooth.|Cracked.|Bleached.
shell_water|Shell with water|1|the water shows clearly inside the rim.|Husk fringe.|Green rind.|Tied with a strip.|Dark and smooth.|Cracked.|Bleached.
coconut_hang|Hanging coconut|1|the brown nut shows best in a tree.|Brown.|Green.|Tan with a strip.|Dark.|Cracked.|Bleached.
fish|Fish|2|the tall body is the clearest small shape.|Sleek.|Deep-bodied with a high fin.|Striped.|Long needle snout.|Spotted.|Lying on a leaf.
big_fish|Big fish|5|the sail fin makes it obviously the big catch.|Orange fin marks.|Round and heavy.|Striped.|A ray.|Tall sail fin.|On a leaf.
cooked_fish|Cooked fish|6|the stick shows it was cooked on the fire.|Sleek, grill marks.|Deep-bodied.|Slim.|Long snout.|Small and dark.|On a stick.
cooked_big_fish|Cooked big fish|6|the stick and size read as a feast.|Grill marks.|Round.|Slim.|Ray.|Sail fin.|On a stick.
meat|Raw meat|1|one bone says meat instantly.|Joint on a bone.|Thick steak with fat.|Rack of ribs.|Skewer.|Strips on a leaf.|Tied roast.
cooked_meat|Cooked meat|1|same shape as raw, clearly browned.|Joint on a bone.|Steak.|Ribs.|Skewer.|Strips on a leaf.|Tied roast.
dried_meat|Dried meat|4|the small dark pieces look dried.|Joint on a bone.|Torn slabs.|Ribs.|Skewer.|Strips on a leaf.|Tied roast.
crab|Crab|3|one raised claw gives it character.|Claws wide.|Broad body.|One big claw up.|Small body, long legs.|Claws high.|Pale, on weed.
cooked_crab|Cooked crab|1|the claws are the clearest here.|Claws low.|Broad.|Uneven claws.|Small.|Wide.|On a leaf.
berries|Berries|1|the two leaves make it a fresh bunch.|Bunch with leaves.|Muddy, just picked.|One cut open.|Hanging cluster.|On a twig.|On a leaf.
carrot|Carrot|1|the classic shape and leafy top.|Long with leaves.|With soil and roots.|Two, one cut.|Tied bunch.|Forked and knobbly.|On a leaf.
sweet_potato|Sweet potato|3|the cut face shows what is inside.|With a sprout.|With soil.|Cut open.|A cluster.|Old and knobbly.|On a leaf.
cooked_sweet_potato|Cooked sweet potato|3|the two orange faces look hot and ready.|Split, sprout.|Split.|Two halves.|Cluster.|Knobbly.|On a leaf.
taro|Taro|3|the pale inside with purple flecks is unmistakable.|With leaves.|Hairy and bare.|Cut open.|Three small ones.|Squat, old.|On a leaf.
cooked_taro|Cooked taro|3|the pale cut face reads as cooked food.|With stalk.|Bare.|Cut open.|Three small ones.|Squat.|On a leaf.
pumpkin|Pumpkin|1|a plain big pumpkin is the clearest.|Big and round.|Flat and ribbed.|Gourd shape.|Green and orange.|White and old.|Cut in half.
cooked_pumpkin|Cooked pumpkin|6|the open half looks ready to eat.|Roasted, split top.|Flat.|Gourd.|Peeling skin.|Scorched.|Roasted half.
pumpkin_seed|Pumpkin seeds|1|a small pile is easiest to see (all six are small).|Pile.|Two large.|Seeds in a husk.|Green seeds.|Scattered.|One sprouting.
strange_seed|Strange seed|1|an eye in a seed is properly strange.|An eye.|Stone with blue veins.|Hooks.|Tooth.|Twisted.|Sprouting.
can|Can|2|the dent and rust tell the crash story.|Airline can.|Dented and rusty.|Torn label.|Burnt.|Sand-worn.|Flat tin.
empty_can|Empty can|3|the open lid reads as empty.|Airline can.|Dented and rusty.|Torn label.|Burnt.|Sand-worn.|Flat tin.
bottle|Bottle|3|the wide glass bottle has the best shine.|Green, airline label.|Brown.|Wide with a tied tag.|Burnt.|Frosted by sand.|Metal flask.
suitcase_shut|Suitcase, shut|1|the white hard case matches the plane.|White hard case.|Red soft bag.|Cargo trunk.|Burnt case.|Overgrown.|Leather with red stripe.
suitcase_open|Suitcase, open|1|it pairs with the white case and shows its contents.|White hard case.|Red soft bag.|Cargo trunk.|Burnt.|Overgrown.|Leather.
bag|Bag|6|the handles make it a bag, not another case.|Small white case.|Brown sack.|Pale cloth bag.|Burnt white bag.|Overgrown.|Leather tote.
bag_open|Bag, open|6|it matches the tote.|White case.|Brown sack.|Cloth bag.|Burnt.|Overgrown.|Leather tote.
crate|Crate|3|a real wooden crate, readable at this size.|Small white case.|Broken lid.|Wooden crate.|Dark box.|Overgrown.|Red tied bundle.
seats|Seats|6|the jacket left on a seat shows someone was here.|Torn from the floor.|Tipped over.|Burnt to the frame.|Overgrown.|Half buried.|Someone's jacket and tally.
scraps|Scraps|2|the panels with a window read as plane parts.|Panels and wire.|Panel with a window.|Burnt pieces.|Overgrown.|Half buried.|Made into a rack.
wing_sheet|Wing sheet|1|the red stripe and broken strut match the plane.|Red stripe and strut.|Torn end.|Burnt through.|Overgrown.|Half buried.|Painted distress arrow.
burn_mark|Burn mark|4|the weeds coming back show time has passed.|Debris flecks.|Burnt beam.|Embers and cracks.|Weeds returning.|Sand blown over.|Old fire stones.'''
T={l.split('|')[0]:l.split('|')[1:] for l in T.split('\n')}
S=[('Coconut family','coconut half_coconut shell shell_water coconut_hang'),('Fish','fish big_fish cooked_fish cooked_big_fish'),('Meat and crab','meat cooked_meat dried_meat crab cooked_crab'),('Berries and roots','berries carrot sweet_potato cooked_sweet_potato taro cooked_taro'),('Pumpkin and seeds','pumpkin cooked_pumpkin pumpkin_seed strange_seed'),('Cans and bottles','can empty_can bottle'),('Suitcase, bag and crate','suitcase_shut suitcase_open bag bag_open crate'),('Seats and scraps','seats scraps wing_sheet burn_mark')]
body=''
for i,(title,g) in enumerate(S):
    body+=f'<h2 id="s{i}">{title}</h2>'
    if title=='Meat and crab': body+='<p>Cooked crab is the weakest picture here: the shape is only moderately readable after three tries.</p>'
    for n in g.split():
        name,fav,why,*lines=T[n]; assert len(lines)==6,n
        body+=f'<h3>{name}</h3><p class="tag">My pick: {fav}, {why}</p><div class="row">'
        for v in range(7):
            spr=now(n) if v==0 else Image.open(H+f'{n}_{v}.png').convert('RGBA')
            a,b=cell(spr,n,'b'),cell(spr,n,'m')
            sl=slot(spr) if i<6 else None
            body+=f'<div class="card{" fav" if v==int(fav) else ""}"><div class="head"><span class="num{"" if v else " now"}">{v or "Now"}</span><span>{lines[v-1] if v else "What the game shows today."}<br><span class="nm">{name}</span></span></div>'
            body+=f'<div class="g">{tag(a,"b")}{tag(a,"b z",3)}{tag(b,"m")}{tag(b,"m z",3)}</div>'
            if sl: body+=f'<div class="nm">In an item slot</div>{tag(sl,"s")}'
            body+='</div>'
        body+='</div>'
nav=''.join(f'<a href="#s{i}">{t}</a>' for i,(t,_) in enumerate(S))
html=f'''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Beyond the Reef: food, finds and luggage</title>
<meta name="claude:search" content="A picking gallery of pixel art options for food, finds and luggage in an island survival game: current art and six numbered options per item on game ground.">
<style>
body{{margin:0;background:#121116;color:#e8e4da;font:16px/1.45 system-ui,sans-serif}}
main{{max-width:1100px;margin:0 auto;padding:16px 12px 80px}}
h1{{font-size:22px;margin:6px 0}}h2{{margin:40px 0 4px;border-top:2px solid #555;padding-top:18px;font-size:22px}}h3{{margin:28px 0 2px;font-size:19px}}
p{{margin:6px 0;color:#bdb8ad}}.tag{{color:#e8b755}}
nav{{display:flex;flex-wrap:wrap;gap:6px;margin:10px 0}}
nav a,button{{color:#e8e4da;background:#24222c;border:1px solid #3a3744;border-radius:6px;padding:5px 9px;font:inherit;font-size:14px;text-decoration:none;cursor:pointer}}
.row{{display:flex;flex-wrap:wrap;gap:10px;align-items:flex-start}}
.card{{background:#1b1a21;border:2px solid #2c2a35;border-radius:10px;padding:10px;max-width:100%;box-sizing:border-box;width:min-content;min-width:min(100%,340px)}}
.card.fav{{border-color:#d9a441}}
.head{{display:flex;gap:12px;align-items:center;margin-bottom:8px}}
.num{{font-size:40px;font-weight:800;min-width:34px;line-height:1}}.num.now{{font-size:20px}}
.nm{{font-size:13px;color:#8f8a80}}
img{{image-rendering:pixelated;display:block;max-width:100%;height:auto;margin-top:6px}}
.m,.meadow .b{{display:none}}.meadow .m{{display:block}}
</style></head><body><main>
<h1>Beyond the Reef: food, finds and luggage</h1>
<p>Six options for each item. "Now" is what the game shows today. Each card shows the picture on game ground next to the survivor, at game size and at 3x. Gold border marks my pick. Answer with a name and a number, like "coconut 2, fish 5". Mixes are fine, such as "body of 2, hat of 6".</p>
<button onclick="document.body.classList.toggle('meadow')">Switch beach / meadow</button>
<nav>{nav}</nav>
{body}
</main></body></html>'''
open(H+'index.html','w',encoding='utf-8').write(html)
print(len(html))
a=Image.new('RGB',(900,900),(18,17,22))
for k,(n,v) in enumerate([('coconut',1),('crab',0),('crab',3),('seats',6),('suitcase_shut',1),('burn_mark',4),('pumpkin_seed',1),('wing_sheet',0)]):
    spr=now(n) if v==0 else Image.open(H+f'{n}_{v}.png').convert('RGBA')
    a.paste(cell(spr,n,'bm'[k%2]),((k%2)*450,(k//2)*220))
a.save(H+'s_cells.png')
