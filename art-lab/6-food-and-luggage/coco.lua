dofile("D:/Monkey Island/art-lab/6-food-and-luggage/h.lua")
local I,R,L=I,R,L
local pi=math.pi
-- v: 1 hairy, 2 green, 3 torn long, 4 dark round eyes, 5 cracked, 6 sea-worn
local SKIN={R.wood,R.green,R.wood,R.husk,R.wood,R.bleach}
local function hairs(c,cx,cy,n,seed,len,rm,t)
 local r=L.rng(seed)
 for i=1,n do local a=r(0,2*pi) local x,y=cx+math.cos(a)*len[1],cy+math.sin(a)*len[2]
  c:path({{x,y},{x+math.cos(a)*1.6,y+math.sin(a)*1.6}},rm,t or ((math.sin(a)<0) and 4 or 2)) end
end
I.item("coconut",24,24,function(c,v)
 if v==1 then
  I.body(c,I.egg(12,13,8,8.5,11,0.3,0.06),R.wood,{seed=2,bias=0})
  I.strokes(c,26,4,3,0.4,1,-1) hairs(c,12,13,16,8,{7.5,8},R.wood)
  c:path({{11,5},{10,2},{12,4},{14,2},{13,6}},R.dead,4) I.on(c,R.husk,2,{{10,9},{13,9},{11,12}})
 elseif v==2 then
  I.body(c,{{12,3},{17,5},{20,10},{20,15},{17,20},{12,22},{7,21},{4,16},{4,10},{7,5}},R.green,{seed=5,rough=0.35})
  I.patch(c,{{14,9},{21,8},{21,23},{9,23},{13,18},{15,14}},R.dead,0)
  c:crack({{9,6},{7,12},{8,18}},-1) c:crack({{13,5},{13,12},{12,21}},-1)
  I.f(c,{{9,3},{12,1},{13,3},{16,2},{15,5},{10,5}},R.dead,3) I.on(c,R.dead,2,{{15,13},{16,15},{14,18},{6,9}})
 elseif v==3 then
  I.body(c,I.egg(12,12,10.5,6.5,3,-0.95,0.05,0.12),R.bleach,{seed=7,bias=-1})
  I.strokes(c,18,9,4,0.6,-0.8,1)
  I.body(c,I.egg(14,9,5.4,5.2,9,0,0.05),R.shellin,{seed=4})
  I.on(c,R.husk,2,{{13,7},{16,8},{14,10}})
  I.s(c,{{5,17},{8,11},{9,14},{12,12},{11,16},{14,15},{12,19},{7,21}},R.dead,{grain=0.2})
  c:path({{9,14},{4,10},{2,5}},R.dead,4) c:path({{12,13},{9,8}},R.dead,3) c:path({{6,20},{2,22}},R.dead,2)
 elseif v==4 then
  I.body(c,I.egg(12,13,9.3,9,21,0,0.035),R.husk,{seed=6,rough=0.45,bias=0})
  c:crack({{4,11},{8,15},{12,16},{17,14},{20,10}},-1)
  for _,e in ipairs{{9,8},{14,7},{12,11}} do I.f(c,{{e[1]-1,e[2]-1},{e[1]+2,e[2]-1},{e[1]+2,e[2]+1},{e[1]-1,e[2]+2}},R.husk,1) I.on(c,R.shellin,4,{{e[1],e[2]+2},{e[1]+1,e[2]+1}}) end
  I.on(c,R.shellin,5,{{8,5},{9,5},{7,6}})
 elseif v==5 then
  I.body(c,I.egg(12,13,8.8,8.6,31,-0.2,0.08),R.wood,{seed=8})
  I.strokes(c,14,14,3,0.3,1,-1)
  I.f(c,{{15,4},{17,6},{13,10},{15,11},{10,16},{11,18},{7,21},{9,17},{8,15},{12,11},{11,9}},R.husk,1)
  c:path({{15,5},{12,9},{13,11},{9,16},{9,18},{8,20}},R.cream,5) c:path({{14,8},{12,10},{12,12},{10,15}},R.cream,3)
  I.on(c,R.wood,5,{{14,5},{11,8},{8,15}}) c:path({{6,6},{4,3},{8,5}},R.dead,3)
 else
  I.body(c,{{9,5},{15,4},{19,7},{21,13},{19,19},{13,21},{7,20},{3,15},{4,9}},R.bleach,{seed=12,rough=0.9})
  I.strokes(c,22,17,4,1,0.25,-1)
  c:crack({{6,9},{10,11},{15,10},{20,13}},-2) c:crack({{8,17},{13,16}},-1)
  I.on(c,R.cream,5,{{9,6},{10,6},{8,8}}) I.on(c,R.green,2,{{16,17},{17,17},{17,18},{16,19}})
  c:foot(4,20,22,R.sand,4,3)
 end
end)

-- cup geometry shared by half, shell and water
local CUP={ -- cx, rim y, rx, ry, depth, rim kind, bottom
 {12,11,9,5,10,"hair","round"},{12,10,9,5,11,"thick","point"},{12,11,11,4.5,8,"torn","long"},
 {12,10,9,5.5,10,"clean","round"},{12,11,10,5,9,"crack","round"},{12,12,10,4.5,8,"worn","flat"}}
local function rimpoly(g,grow,seed,jit)
 local cx,cy,rx,ry=g[1],g[2],g[3]+grow,g[4]+grow*0.7
 local r=L.rng(seed) local o={}
 for i=0,19 do local a=i/20*2*pi local k=1+r(-jit,jit) o[#o+1]={cx+math.cos(a)*rx*k, cy+math.sin(a)*ry*k} end
 return o
end
local function cup(c,v,kind)
 local g=CUP[v] local cx,cy,rx,ry,dp=g[1],g[2],g[3],g[4],g[5]
 local jit=({hair=0.05,thick=0.03,torn=0.16,clean=0.015,crack=0.07,worn=0.09})[g[6]]
 local bowl={{cx-rx,cy}}
 local bot=g[7]
 if bot=="point" then for _,p in ipairs{{-0.85,0.55},{-0.4,0.9},{0.05,1.12},{0.45,0.85},{0.9,0.5}} do bowl[#bowl+1]={cx+p[1]*rx,cy+p[2]*dp} end
 elseif bot=="long" then for _,p in ipairs{{-0.9,0.6},{-0.55,1},{0.35,1.02},{0.8,0.75},{1.1,0.35}} do bowl[#bowl+1]={cx+p[1]*rx,cy+p[2]*dp} end
 elseif bot=="flat" then for _,p in ipairs{{-0.9,0.65},{-0.6,1},{0.6,1},{0.92,0.62}} do bowl[#bowl+1]={cx+p[1]*rx,cy+p[2]*dp} end
 else for _,p in ipairs{{-0.93,0.5},{-0.62,0.86},{-0.1,1.02},{0.45,0.92},{0.86,0.6}} do bowl[#bowl+1]={cx+p[1]*rx,cy+p[2]*dp} end end
 bowl[#bowl+1]={cx+rx,cy}
 local skin=SKIN[v]
 I.body(c,bowl,v==3 and R.bleach or skin,{cy=cy,ry=dp+1,seed=v*3,rough=(v==4) and 0.3 or 0.7,bias=(v==6 or v==3) and -1 or 0})
 if v==1 or v==5 then I.strokes(c,16,v,3,0.35,1,-1) end
 if v==2 then I.patch(c,{{cx+3,cy},{cx+rx+2,cy},{cx+rx,cy+dp+2},{cx,cy+dp+2}},R.dead) c:crack({{cx-4,cy+5},{cx-3,cy+10}},-1) end
 if v==6 then I.strokes(c,10,5,4,1,0.2,1) end
 -- rim: skin, then inner shell
 local half=kind=="half"
 local outer=rimpoly(g,0,v+40,jit)
 I.s(c,outer,v==2 and R.green or skin,{base=4,grain=0.12})
 local lip=(v==6) and R.bleach or R.pale
 if not half then I.f(c,rimpoly(g,-0.7,v+45,jit*0.6),lip,(v==4) and 3 or 4) end
  local shellrm=(v==4) and R.husk or ((v==6) and R.bleach or R.shellin)
 local mid=rimpoly(g,-1.2,v+50,jit*0.6)
 if half then
  I.f(c,mid,R.cream,4) I.patch(c,{{cx-rx,cy-ry-1},{cx+2,cy-ry-1},{cx-rx+4,cy+1},{cx-rx,cy+3}},R.cream,1)
  local hole=rimpoly({cx,cy+0.3,rx,ry},-3.4,v+60,jit)
  I.f(c,hole,shellrm,2) I.patch(c,{{cx-rx,cy+0.6},{cx+rx,cy+0.6},{cx+rx,cy+ry},{cx-rx,cy+ry}},R.cream,0)
  I.f(c,rimpoly({cx,cy+0.6,rx,ry},-4.2,3,0.05),R.cream,2)
  I.on(c,R.cream,5,{{cx-rx+3,cy-1},{cx-rx+4,cy-2},{cx-rx+2,cy},{cx-2,cy-ry+1}})
 else
  I.f(c,rimpoly(g,-1.9,v+50,jit*0.6),shellrm,2)
  I.patch(c,{{cx-rx,cy},{cx-3,cy+1},{cx+2,cy+1},{cx+rx,cy},{cx+rx,cy+ry+1},{cx-rx,cy+ry+1}},shellrm,1)
  I.on(c,shellrm,4,{{cx+rx-3,cy+1},{cx+rx-4,cy+2},{cx+rx-2,cy},{cx+rx-5,cy+2}})
  if kind=="water" then
   local w=rimpoly({cx,cy+0.7,rx,ry},-3.3,7,0.04)
   I.f(c,w,R.sea,3)
   c:each(function(x,y,p) if p.r==R.sea then if y<cy-1 then p.t=2 elseif y>cy+1.6 then p.t=4 end end end)
   I.on(c,R.sea,5,{{cx+1,cy+2},{cx+2,cy+2},{cx+3,cy+1},{cx-3,cy+3}}) I.on(c,R.sea,6,{{cx-3,cy},{cx-2,cy}}) I.on(c,R.sea,7,{{cx-4,cy}})
  end
 end
 if v==1 then hairs(c,cx,cy+2,9,3,{rx,dp-3},R.wood,2) c:path({{cx-rx,cy},{cx-rx-2,cy-3}},R.dead,4) end
 if v==2 then I.on(c,R.green,5,{{cx-rx+1,cy-1},{cx-rx+2,cy-2},{cx-4,cy-ry}}) end
 if v==3 then c:path({{cx-rx+1,cy+1},{cx-rx-1,cy+6},{cx-rx-1,cy+9}},R.dead,3) c:path({{cx-rx+3,cy+3},{cx-rx+1,cy+9}},R.dead,4)
  c:path({{cx+rx-1,cy-1},{cx+rx+1,cy-5},{cx+rx,cy-7}},R.dead,4) c:path({{cx+rx-2,cy-2},{cx+rx-3,cy-5}},R.dead,3) end
 if v==4 then I.on(c,R.shellin,5,{{cx-rx+2,cy+3},{cx-rx+3,cy+4},{cx-rx+2,cy+4}}) end
 if v==5 then c:path({{cx+3,cy+ry-1},{cx+1,cy+6},{cx+3,cy+8},{cx+2,cy+dp}},R.cream,4) c:path({{cx+4,cy+ry},{cx+2,cy+6},{cx+4,cy+8}},R.husk,1)
  c:del(cx+4,math.floor(cy-ry)) c:del(cx+4,math.floor(cy-ry)+1) c:del(cx+3,math.floor(cy-ry)) end
 if v==6 then c:crack({{cx-6,cy+4},{cx-2,cy+7},{cx+4,cy+6}},-2) c:foot(3,21,cy+dp+1,R.sand,2,3) end
end
I.item("half_coconut",24,24,function(c,v) cup(c,v,"half") end)
I.item("shell",24,24,function(c,v) cup(c,v,"shell") end)
I.item("shell_water",24,24,function(c,v) cup(c,v,"water") end)
I.item("coconut_hang",6,8,function(c,v)
 local m=SKIN[v]
 local p={ {{1,2},{2,1},{4,1},{5,3},{5,6},{4,7},{2,7},{1,5}}, {{2,1},{4,1},{5,3},{5,5},{3,8},{1,5},{1,3}}, {{3,1},{5,3},{4,7},{2,8},{1,6},{1,4}},
  {{2,2},{4,2},{6,4},{5,7},{3,8},{1,7},{0,5},{1,3}}, {{1,2},{5,1},{6,4},{4,7},{2,7},{0,4}}, {{1,3},{3,2},{5,3},{6,5},{4,7},{2,7},{0,5}} }
 I.body(c,p[v],m,{seed=v,rough=0.3})
 c:path({{3,0},{3,1}},R.dead,3)
 if v==2 then I.on(c,R.dead,3,{{4,4},{4,5},{3,6}}) end
 if v==3 then I.on(c,R.dead,4,{{1,5},{2,6},{2,5}}) c:put(0,7,R.dead,3) end
 if v==4 then I.on(c,R.husk,1,{{2,4},{4,4},{3,5}}) end
 if v==5 then I.on(c,R.cream,4,{{4,3},{3,4},{3,5}}) end
 if v==6 then I.on(c,R.bleach,2,{{2,4},{3,4},{4,5}}) end
end)
