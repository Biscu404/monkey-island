from PIL import Image,ImageDraw,ImageFont
O=lambda n:Image.open('out/'+n+'.png').convert('RGBA')
R=lambda n,d='builds':Image.open(f'ref/art/{d}/{n}.png').convert('RGBA')
F=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',19);Z=5;W=1500
b=Image.new('RGBA',(W,1500),(76,102,64,255));d=ImageDraw.Draw(b);x,y,h=20,12,0
def g(label,cells,gap=14):
  global x,y,h
  ws=[max(i.width+dx for i,dx,dy in c)*Z for c in cells];w=max(sum(ws)+gap*(len(ws)-1),int(d.textlength(label,F)))
  H=max(i.height+dy for c in cells for i,dx,dy in c)*Z
  if x+w>W-10:x=20;y+=h+44;h=0
  d.text((x,y),label,font=F,fill=(244,238,214));cx=x
  for c,cw in zip(cells,ws):
    top=H-max(i.height+dy for i,dx,dy in c)*Z
    for i,dx,dy in c:b.alpha_composite(i.resize((i.width*Z,i.height*Z),0),(cx+dx*Z,y+30+top+dy*Z))
    cx+=cw+gap
  x+=w+38;h=max(h,H)
L=lambda *n:[(O(k) if isinstance(k,str) else k,0,0) for k in n]
g('Stone foot',[L('log_wall','stone_foot'),L('log_wall_side','stone_foot_side')])
g('Spikes',[L('leaf_wall','spikes'),L('leaf_wall_side','spikes_side')])
g('Dried clay',[L(k,'daub_'+k) for k in ('leaf_wall','log_wall','gate')])
g('Shelf',[L('stone_wall','shelf'),L('log_wall_side','shelf_side')])
g('Lamp: empty, filled, burning',[L('log_wall',k) for k in ('lamp','lamp_full','lamp_burning_1','lamp_burning_2','lamp_burning_3')])
g('Bells: shells, cans, muffled',[L('gate','bell_shell'),L('gate','bell_empty_can'),L('gate','bell_shell','bell_moss')])
g('Damage: a little, a lot',[L(k,f'{k}_damage_{l}') for k in ('leaf_wall','log_wall','stone_wall','gate') for l in (1,2)])
r='leaf_roof_single'
g('Roof: clay, a little damage, a lot',[L(r,'daub_'+r),L(r,r+'_damage_1'),L(r,r+'_damage_2')])
c=(R('campfire_lit'),6,5)
g('Hearth, spit, both',[[(O('hearth'),0,0),c],[c,(O('spit'),0,0)],[(O('hearth'),0,0),c,(O('spit'),0,0)]])
t=R('crafting_table')
g('Table: whetstone, saw edge',[L(t,'whetstone'),L(t,'saw_edge')])
g('Stockpile',[L('stockpile')]);g('Seat',[L('seat')]);g('Mat',[L('mat')])
g('Bed: dry grass, moss, husk',[L('bed_'+k) for k in ('dry_grass','moss','husk')])
hs='cosy_house_part_'
g('Cosy icon: level 0, 2, 4',[L(hs+'house'),L(hs+'house',hs+'window_1',hs+'window_2'),L('cosy_house')])
g('Mended tools',[L(R(k,'items'),'mended_'+k) for k in 'flint_axe stone_axe flint_pickaxe stone_pickaxe digging_stick flint_spear flint_knife fishing_rod hook_rod fire_bow'.split()],20)
b.crop((0,0,W,y+h+50)).convert('RGB').save('steps_home.png')
