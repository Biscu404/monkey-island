dofile("D:/Monkey Island/art-lab/5-tools-and-materials/items.lua")
local I=I
-- fire axe: 24x28
I.item("fire_axe",24,28,function(c,v)
 local a,b={5,25},{15,8}
 local top={16.5,6}
 local shaft = ({R.wood,R.wood,R.yellow,R.wood,R.wood,R.wood})[v]
 if v==5 then I.t(c,{{4,25,1.2},{9,21,1.4},{11,15,1.4},{14,10,1.4},{17,4,1.5}},shaft,{grain=4})
 else I.t(c,{{a[1],a[2],1.6},{17.5,4,1.5}},shaft,{grain=v==3 and 99 or 4}) end
 if v==1 then I.t(c,{{4,25.5,2},{6,23,1.8}},shaft) end
 if v==2 then I.wrap(c,a,b,0.05,0.45,1.8,R.cloth) I.px(c,R.cloth,3,{{4,22},{3,23},{3,24}}) I.px(c,R.char,2,{{11,15},{12,13},{13,14}}) end
 if v==3 then I.wrap(c,a,b,0,0.3,1.7,R.black,{step=1}) end
 if v==4 then I.wrap(c,a,b,0.04,0.3,1.8,R.rope) I.wrap(c,a,b,0.66,0.82,2,R.rope) end
 if v==6 then I.wrap(c,a,b,0.3,0.55,1.8,R.rope) c:crack({{9,20},{8,22}},-2) c:crack({{13,13},{14,10}},-2) end
 local P=I.frame(top,{21,-2})
 local hm=(v==4) and R.rust or R.head
 local s=(v==5) and 0.88 or 1
 -- pick at the back, eye, flaring blade
 I.s(c,P{{1.6,-1},{0.6*s,-7.5*s},{-0.6,-5},{-1.6,-2}},(v==4) and R.rust or R.iron)
 I.s(c,P{{2.2,-2.4},{2.6,2},{4*s,6.6*s},{-1,7.6*s},{-5.6*s,6.2*s},{-3,3},{-2.6,-2.4}},hm,{grain=0.04})
 local edge=P{{3.6*s,6.4*s},{-1,7.2*s},{-4.8*s,5.9*s}}
 local er=(v==4) and R.cream or R.iron
 c:path(edge,er,5) c:path(P{{3*s,5.6*s},{-1,6.2*s},{-4*s,5.2*s}},er,3)
 if v==1 then c:path(P{{-1,7.4},{-1.6,6.2}},R.iron,1) I.px(c,R.iron,3,{{17,9},{19,8}}) end
 if v==2 then I.px(c,R.char,2,{{16,6},{17,6},{17,7},{18,6},{15,5}}) I.px(c,R.char,3,{{19,10},{16,4}}) end
 if v==3 then c:path(P{{0,0},{-1,3}},R.iron,2) end
 if v==4 then I.px(c,R.rust,1,{{17,8},{18,9},{15,6}}) I.px(c,R.rust,5,{{16,5},{19,7}}) end
 if v==5 then I.px(c,R.iron,3,{{18,9},{16,6}}) end
 if v==6 then I.wrap(c,{14,10},{18,3},0.35,0.55,2,R.rope) I.px(c,R.iron,4,{{19,9}}) end
end)

local function handmade(name,stone)
 I.item(name,24,24,function(c,v)
  local a,top={5,22},{15,7}
  local pipe=(v==6)
  local hm=pipe and R.iron or R.wood
  if v==3 then I.t(c,{{4,22,1.3},{8,20,1.6},{9,15,1.3},{13,11,1.4},{14,8,1.8},{17,4,1.3}},R.dead,{grain=3}) I.t(c,{{9,15,1},{6,13,0.8}},R.dead)
  elseif v==5 then I.t(c,{{3,23,1},{8,19,1},{12,13,1},{15,7,1.1},{16,3,1}},R.wood,{grain=5})
  else I.t(c,{{a[1],a[2],pipe and 1.4 or 1.5},{17,4,pipe and 1.4 or 1.6}},hm,{grain=pipe and 99 or 4}) end
  if v==1 then I.t(c,{{15,7,1},{15,2,0.9}},R.wood) I.t(c,{{16,7,1},{20,3,0.9}},R.wood) end
  if pipe then I.px(c,R.iron,1,{{5,22},{4,21}}) I.wrap(c,a,top,0.05,0.35,1.6,R.leather) I.px(c,R.rust,3,{{10,15},{11,13}}) end
  if v==2 then I.wrap(c,a,top,0.04,0.3,1.6,R.cloth) end
  local P=I.frame(top,{21,-2})
  local s=(v==5) and 1.0 or 1.32
  if stone then
   local polys={
    {{3,-3.5},{3.8,2},{2,5.5},{-2.5,5.8},{-3.8,2.5},{-3,-3.8},{0,-4.8}},
    {{2.6,-6},{3.5,0},{2.4,5.5},{-1.8,6},{-3,1},{-2.2,-5.5}},
    {{4,-2.5},{3,4},{0,7},{-3.5,5},{-3,-2},{-1,-4.5},{2.5,-4.8}},
    {{2,-4.5},{3.8,-1},{3.2,4},{-1,6.5},{-4,4},{-2.6,0},{-3.6,-3.5}},
    {{2.4,-3},{3,3},{0,6.5},{-3,4},{-2.6,-3}},
    {{3.4,-3},{2.6,5},{-1,6.4},{-3.6,4.5},{-3,-4},{1,-5}}}
   local q={} for _,p in ipairs(polys[v]) do q[#q+1]={p[1]*s,p[2]*s} end
   I.s(c,P(q),R.stonec,{grain=0.2,seed=v*7})
   -- upper face of the stone catches the light
   local f={} for _,p in ipairs(q) do f[#f+1]={p[1]*0.55+0.8*s,p[2]*0.6+0.6*s} end
   I.s(c,P(f),R.stonec,{base=4,grain=0.15,seed=v})
   c:crack(P{{1,2*s},{0,3.5*s},{-1.5,3.8*s}},-1)
   I.px(c,R.stonec,5,P{{1.5*s,-1},{2*s,2*s}})
   if v==4 then I.px(c,R.moss,3,P{{2,-3},{2,-2}}) I.px(c,R.moss,4,P{{3,-2}}) end
  else
   local polys={
    {{1.5,-2.5},{2.8,1},{3.8,5},{1,4.5},{-1,7.5},{-4.5,5},{-2.5,1},{-2,-3},{-.5,-5}},
    {{2,-6.5},{2.8,-1},{2,3},{3,7},{-.5,5.5},{-3.5,6},{-2,1},{-2.2,-2}},
    {{2,-3},{2,2},{4.5,7.5},{0,5},{-2,8},{-3,3},{-2.4,-2},{0,-4}},
    {{1,-2},{3,3},{1.5,4},{2,7},{-3,6.8},{-5,3},{-2,1},{-1.5,-4}},
    {{2,-2},{2.6,3},{0,7},{-3,4},{-2,-2},{0,-3.5}},
    {{2.5,-2},{3.5,2},{4,6.5},{-1,7},{-4,4},{-3,-1},{-1,-3}}}
   local q={} for _,p in ipairs(polys[v]) do q[#q+1]={p[1]*s,p[2]*s} end
   I.s(c,P(q),R.flint,{grain=0.05,seed=v*3})
   -- flake scars, pale crust on the back, one white glint
   c:crack(P{{1*s,0},{-.5,2.5*s},{-2*s,3.5*s}},1,false)
   c:crack(P{{2*s,3*s},{.5,4.5*s}},1,false)
   I.px(c,R.cream,2,P{{.5,-2.6*s},{-.8,-2.4*s}}) I.px(c,R.cream,3,P{{1.2,-2.2*s}})
   I.px(c,R.cream,5,P{{-1*s,4.5*s}}) I.px(c,R.flint,5,P{{-2*s,5*s},{.3,3.6*s}})
  end
  -- binding: crossed lashing over the eye
  local rm=pipe and R.iron or R.straw
  if v~=2 then
   c:path(P{{-2.4,-2.6},{2.2,2.2}},rm,4) c:path(P{{2.2,-2.6},{-2.4,2.2}},rm,3)
   c:path(P{{-3.2,-2},{-3.2,1.2}},rm,2)
   if v==4 then c:path(P{{-.2,-4},{-.2,3.4}},rm,5) c:path(P{{-1.4,-3.6},{-1.4,3}},rm,3) end
  else I.t(c,{{16.5,5,1.6},{19,1.5,1.4}},R.wood) I.px(c,R.straw,4,{{14,8},{15,9}}) I.px(c,R.straw,2,{{16,9}}) end
  if v==1 then I.px(c,R.moss,4,{{12,11},{13,11}}) end
  if v==4 then I.px(c,R.rope,3,{{11,12},{10,13},{10,14}}) end
 end)
end
handmade("flint_axe",false)
handmade("stone_axe",true)
