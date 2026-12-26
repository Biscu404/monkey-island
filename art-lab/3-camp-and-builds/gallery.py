from PIL import Image, ImageDraw
import base64,io
mead=Image.open('now/_meadow.png').convert('RGBA'); beach=Image.open('../_reference/game-beach.png').convert('RGBA')
# clean ground patches, and the survivor cut out of the screenshot on the same ground
def ground(which,w,h):
    if which=='beach':
        im,x,y=beach,440,400
    else:
        im,x,y=mead,520,120
    W,H=max(w,1),max(h,1)
    tile=Image.new('RGBA',(W,H))
    patch=im.crop((440,540,640,660)) if which!='beach' else im.crop((470,420,670,540))
    for j in range(0,H,120):
        for i in range(0,W,200): tile.paste(patch,(i,j))
    return tile
man=mead.crop((622,306,660,367))  # survivor with its own ground
def spr(f): 
    im=Image.open(f).convert('RGBA'); return im.resize((im.width*2,im.height*2),0)
def shadow(tile,cx,by,w):
    s=Image.new('RGBA',tile.size,(0,0,0,0)); ImageDraw.Draw(s).ellipse((cx-w/2,by-w*0.13,cx+w/2,by+w*0.13),fill=(16,14,30,70)); tile.alpha_composite(s)
def scene(items,which='meadow',survivor=True):
    """items: list of sprites stood side by side on ground, survivor on the right"""
    ims=[spr(i) if isinstance(i,str) else i for i in items]
    W=sum(i.width+10 for i in ims)+ (48 if survivor else 0)+10
    H=max(max(i.height for i in ims),62)+18
    t=ground(which,W,H); x=8; by=H-8
    for i in ims:
        bb=i.getbbox(); low=i.crop((0,bb[3]-14,i.width,bb[3])).getbbox(); bw=low[2]-low[0]
        shadow(t,x+(low[0]+low[2])/2+3,by-(i.height-bb[3])-3,bw*0.95)
        t.alpha_composite(i,(x,by-i.height)); x+=i.width+10
    if survivor:
        m=man.copy()
        if which=='beach': m=beach.crop((622,306,660,367))
        t.paste(m,(x,by-56))
    return t.convert('RGB')
def wall(a,n):
    s=spr('%s_%d.png'%(a,n)); c=Image.new('RGBA',(s.width*6+10,s.height+100),(0,0,0,0))
    for k in (2,1): c.alpha_composite(s,(0,c.height-s.height-48*k))
    for k in range(5): c.alpha_composite(s,(48*k,c.height-s.height))
    return c
def uri(im,fmt='PNG',**kw):
    b=io.BytesIO(); im.save(b,fmt,**kw); return 'data:image/%s;base64,%s'%(fmt.lower(),base64.b64encode(b.getvalue()).decode())
def pics(im_or_frames):
    if isinstance(im_or_frames,list):
        f=im_or_frames; u=uri(f[0],'GIF',save_all=True,append_images=f[1:],duration=140,loop=0); w=f[0].width
    else: u=uri(im_or_frames); w=im_or_frames.width
    return '<div class="pics"><img src="%s" style="width:%dpx"><img src="%s" style="width:%dpx"></div>'%(u,w,u,w*3)
def cf(n): return [scene(['campfire_%d.png'%n,'campfire_%d_fire%d.png'%(n,f)]) for f in (1,2,3)]
ASSETS=[
('Campfire','campfire',lambda:scene(['now/campfire_out.png','now/campfire_lit.png']),cf,1,'It reads as a fire at once, lit or not, and the crossed sticks show what burns.',
 ['Uneven beach stones with crossed sticks','Dug pit with a sand rim, a digging stick left in the spoil','Three long logs meeting in the middle','Set in a curved piece of the plane','Tall teepee of branches','Flat slabs with a fish on a cooking stick']),
('Leaf wall','leafwall',lambda:scene([(lambda:wall_now('leaf_wall'))()]),lambda n:scene([wall('leafwall',n)]),1,'Calm when repeated, and you can see how it was made.',
 ['Woven palm mats on posts','Broad leaf shingles (the most regular one)','Upright leaf bundles tied with vine','Brushwood stuffed with leaves and moss','Cane frame with leaf panels','Fronds with a scrap of plane cloth']),
('Log wall','logwall',lambda:scene([wall_now('log_wall')]),lambda n:scene([wall('logwall',n)]),2,'It says "keep out" from the silhouette alone.',
 ['Upright logs with cut pale tops','Sharpened palisade','Stacked logs with notched ends','Upright logs with a diagonal brace','Split half-logs, bark out','Mixed logs patched with aircraft metal (repeats visibly in a long wall)']),
('Crafting table','table',lambda:scene(['now/crafting_table.png']),lambda n:scene(['table_%d.png'%n]),5,'The tool rail makes it the workbench from across the camp.',
 ['Split log on two stumps','A plane door laid on logs','Driftwood planks lashed with rope','Stump bench with an axe stuck in it','Heavy plank table with a tool rail (the rail leaves the top free)','Stone slab on crossed branches']),
('Chest','chest',lambda:scene(['now/chest.png']),lambda n:scene(['chest_%d.png'%n,'chest_%d_open.png'%n]),3,'It ties the camp to the wreck and still reads as a strong box.',
 ['Plank box with rope handles','Hollowed log with a lid','Plane locker with a new wooden lid','Woven basket with a leather strap (weakest: reads less like a basket)','Suitcase reinforced with wood','Low crate with stones on the lid']),
('Leaf stash','stash',lambda:scene(['now/leaf_stash.png']),lambda n:scene(['stash_%d.png'%n],'beach' if n==4 else 'meadow'),2,'It passes for a bush until you notice the cut stems and twine.',
 ['Fallen palm fronds over a hole (thin, the weakest)','A bush that is slightly wrong','Leaf litter against a root','Driftwood and seaweed, shown on the beach','Flat rock with leaves around it','Rotten log with a dark opening (the easiest to spot)']),
('Leaf shade','shade',lambda:scene(['now/leaf_shade.png']),lambda n:scene(['shade_%d.png'%n]),1,'The front is wide open and the roof has the most leaf in it.',
 ['Lean-to of palm leaves','Four posts and a flat leaf roof','A-frame of branches (hides the sleeper most)','Plane cloth between poles','Half-round of bent branches','A piece of wing on posts']),
('Sign and flag','sign',lambda:scene(['now/sign.png','now/flag.png']),lambda n:scene(['sign_%d.png'%n,'flag_%d.png'%n]),6,'Both have the strongest shape, and the sign face is large and plain.',
 ['Two planks on a post, straight branch pole','Plane panel on a stick, pole from a wing strut','Driftwood board on ropes, bent driftwood pole','Bark sheet on a frame, bamboo pole','Paddle-shaped board, pole in a stone heap','Split log face, crossed top and braced pole']),
('Alarms and snare','alarm',lambda:scene(['now/can_alarm.png','now/shell_alarm.png','now/snare.png']),lambda n:scene(['canalarm_%d.png'%n,'shellalarm_%d.png'%n,'snare_%d.png'%n]),2,'The bent branch is readable and still looks like part of the bush.',
 ['Taut line between two pegs','Hung from a bent branch','Low along the ground between stones','Dangling from a root','Clumsy, with too many knots','Neat, with carved pegs']),
]
def wall_now(n):
    s=spr('now/%s.png'%n); c=Image.new('RGBA',(s.width*5,s.height+2),(0,0,0,0))
    for k in range(5): c.alpha_composite(s,(s.width*k,2))
    return c
h=['<!DOCTYPE html><title>Beyond the Reef: camp and builds</title><meta name="claude:search" content="A dark gallery of pixel art options for camp builds in a tropical survival game: campfires, walls, tables, chests, stashes, shelters, signs, flags and alarms. Six numbered designs for each."><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><style>body{background:#14171a;color:#e8e4d8;font:15px/1.5 system-ui,sans-serif;margin:0;padding:16px}h1{font-size:22px}h2{margin:36px 0 8px;border-top:1px solid #333;padding-top:18px}img{image-rendering:pixelated;display:block;max-width:100%;height:auto}.pics{display:flex;flex-wrap:wrap;gap:12px;align-items:flex-start}.o{margin:18px 0}.n{font-size:30px;font-weight:800;color:#ffd56c;margin-right:10px}.now{color:#9aa}.fav{color:#8fd08a}a{color:#ffd56c}</style>',
'<h1>Beyond the Reef: camp and builds</h1><p>Six options for each thing. The small picture is game size, the large one is three times that. Answer with name and number, such as <b>campfire 3, chest 5</b>. Mixes are welcome. Nothing is in the game yet.</p><p>',' · '.join('<a href="#%s">%s</a>'%(a[1],a[0]) for a in ASSETS),'</p>']
ref=Image.open('../_reference/liked-plane-body.png'); h.append('<p class="now">The plane, for comparison:</p><img src="%s" style="width:420px">'%uri(ref.convert('RGB')))
for name,key,now,opt,fav,why,desc in ASSETS:
    h.append('<h2 id="%s">%s</h2><p class="fav">My pick: %d. %s</p><div class="o"><b class="now">Now</b>%s</div>'%(key,name,fav,why,pics(now())))
    for n in range(1,7):
        h.append('<div class="o"><span class="n">%d</span>%s%s</div>'%(n,desc[n-1],pics(opt(n))))
open('gallery.html','w',encoding='utf-8').write(''.join(h))
# one overview of the picks, for my own check
ov=[ASSETS[i][3](ASSETS[i][4]) for i in range(9)]; ov=[o[0] if isinstance(o,list) else o for o in ov]
W=1000; x=y=0; rh=0; c=Image.new('RGB',(W,900),(103,125,70)); p=ref.convert('RGB'); c.paste(p,(0,0)); y=p.height+6
for o in ov:
    if x+o.width>W: x=0; y+=rh+4; rh=0
    c.paste(o,(x,y)); x+=o.width+4; rh=max(rh,o.height)
c.crop((0,0,W,y+rh)).save('sheet_overview.png')
