dofile("D:/Monkey Island/art-lab/5-tools-and-materials/items.lua")
local I=I
local function torch(name,state)
 I.item(name,24,24,function(c,v)
  local lit,burnt=state=="lit",state=="burnt"
  if v==5 then I.t(c,{{4,22,1.3},{9,16,1.4},{14,11,1.2}},R.wood,{grain=2}) I.t(c,{{13,12,1},{14,5,1}},R.wood) I.t(c,{{13,12,1},{20,9,1}},R.wood)
  elseif v==6 then I.t(c,{{4,22,1.4},{13,12,1.4}},R.iron,{grain=99}) I.wrap(c,{4,22},{8,18},0,1,1.7,R.leather)
  else I.t(c,{{4,22,1.5},{13,12,1.5}},R.wood,{grain=3}) end
  local head=({R.straw,R.cream,R.dead,R.wood,R.straw,R.cream})[v]
  if burnt then head=R.char end
  local k=burnt and 0.75 or 1
  local function P(p) local q={} for _,a in ipairs(p) do q[#q+1]={12+(a[1]-12)*k, 13+(a[2]-13)*k} end return q end
  if v==1 then I.s(c,P{{10,13},{10,8},{13,6},{14,3},{17,5},{21,4},{20,9},{21,12},{17,14},{14,15}},head,{grain=0.3}) if not burnt then c:path({{12,9},{18,13}},R.green,4) c:path({{14,6},{20,10}},R.green,3) end
  elseif v==2 then I.s(c,P(I.blob(15.5,9,4.6,5,3,10,0.14)),head,{}) c:path(P{{11,9},{18,13}},head,2) c:path(P{{12,6},{20,10}},head,2) c:path(P{{12,7},{19,11}},head,5) c:path({{11,13},{9,16},{10,19}},head,3)
  elseif v==3 then for i=-1,1 do I.t(c,{{12+i*1.8,13+i*1.8,1.3},{17+i*3,6+i*2.2,1.2}},head,{grain=2}) end I.wrap(c,{13,12},{15,10},0,1,3.4,burnt and R.char or R.straw)
  elseif v==4 then I.s(c,P{{10,11},{12,6},{17,3},{21,7},{19,12},{14,15}},burnt and R.char or R.mud,{grain=0.2}) if not burnt then I.px(c,R.amber,4,{{14,7},{15,6},{17,8}}) I.px(c,R.amber,5,{{15,7}}) for _,q in ipairs{{18,13},{18,14},{18,15},{12,15},{12,16}} do I.px(c,R.amber,3,{q}) end end
  elseif v==5 then I.s(c,P{{11,10},{13,7},{19,8},{17,13},{13,13}},head,{grain=0.35}) c:path({{13,6},{15,3}},head,3) c:path({{19,9},{22,6}},head,3)
  else I.s(c,P{{11,8},{15,4},{21,8},{17,14}},burnt and R.char or R.iron,{}) if not burnt then I.f(c,{{13,8},{15,7},{18,10},{16,12}},R.cloth,3) end c:path(P{{12,7},{19,12}},R.char,4) c:path(P{{14,5},{21,10}},R.char,4) c:path(P{{13,12},{19,5}},R.char,3) end
  if burnt then I.px(c,R.rust,4,{{15,10},{17,7}}) I.px(c,R.char,5,{{14,8},{16,6},{18,9}}) if v~=6 then I.px(c,R.char,2,{{11,14},{12,13}}) end end
  if lit then
   -- flame only, no glow
   I.f(c,{{11,10},{10,6},{13,7},{13,3},{15,5},{17,0},{18,4},{21,2},{20,6},{22,8},{20,12},{16,12}},R.fire,2,true)
   I.f(c,{{13,10},{13,7},{15,8},{17,3},{18,7},{20,6},{19,10},{16,11}},R.fire,3,true)
   I.f(c,{{15,10},{15,8},{17,6},{18,9},{17,11}},R.fire,4,true)
   I.px(c,R.fire,5,{{16,9},{16,10}},true) I.px(c,R.fire,1,{{10,5},{19,1}},true)
  end
 end)
end
torch("torch","new") torch("torch_lit","lit") torch("torch_burnt","burnt")

local function bow(name,worn)
 I.item(name,24,24,function(c,v)
  local wood=({R.wood,R.wood,R.dead,R.jungle,R.wood,R.iron})[v]
  local cord=({R.straw,R.cream,R.nut,R.leather,R.straw,R.steel})[v]
  local boards={R.dead,R.pale,R.dead,R.mud,R.wood,R.pale}
  local bc=(v==6) and R.iron or R.wood
  -- hearth board lying in front, spindle standing in it, the bow leaning clear on the left
  local by=19
  local bm=boards[v]
  I.f(c,{{8,by},{20,by-3},{23,by-1},{11,by+2}},bm,4) I.f(c,{{8,by},{11,by+2},{11,by+4},{8,by+2}},bm,3) I.f(c,{{11,by+2},{23,by-1},{23,by+1},{11,by+4}},bm,2)
  I.px(c,R.char,worn and 1 or 2,{{14,19},{15,19}})
  if worn then I.px(c,R.char,2,{{13,19},{14,20},{16,19},{18,18},{19,18},{18,19}}) c:crack({{10,20},{15,22}},-2) end
  -- spindle
  local tip=worn and 10 or 5
  I.t(c,{{17,18,1.4},{18,tip+1,1.4}},(v==6) and R.iron or R.dead,{grain=3})
  I.f(c,I.blob(18,tip,3,1.8,v,7),(v==4) and R.bone or R.stonec,4)
  -- bow: a bent stick and its cord
  local pts={{{3,21},{2,13},{5,6},{12,2}},{{2,22},{4,14},{3,8},{13,3}},{{3,21},{1,16},{6,10},{5,5},{13,2}},{{3,21},{2,9},{12,2}},{{5,22},{2,18},{2,10},{6,4},{11,2},{13,5}},{{3,21},{3,7},{13,3}}}
  local q={} for _,a in ipairs(pts[v]) do q[#q+1]={a[1],a[2],(v==6) and 0.9 or 1.3} end
  local e1,e2=pts[v][1],pts[v][#pts[v]]
  if worn then
   c:path({e1,{6,19},{8,16},{8,13}},cord,3) c:path({e2,{13,6},{11,8}},cord,4)
   I.px(c,cord,4,{{9,12},{7,12},{10,9}},true)
  else c:path({e1,e2},cord,4) end
  I.t(c,q,wood,{grain=worn and 2 or 5})
  if worn then c:crack({{2,12},{4,9}},-2) I.wrap(c,{3,7},{6,4},0,1,1.6,R.cloth)
  else I.wrap(c,{e1[1],e1[2]},{e1[1],e1[2]-4},0,1,1.7,cord) end
  if v==2 then I.wrap(c,{e2[1]-3,e2[2]},{e2[1],e2[2]},0,1,1.6,R.red) end
  if v==4 then I.px(c,R.amber,4,{{2,11},{10,3}}) end
  if v==6 then I.px(c,R.rust,3,{{3,13},{9,5}}) end
 end)
end
bow("fire_bow",false) bow("fire_bow_worn",true)

I.item("tinder",24,24,function(c,v)
 local m=({R.straw,R.cream,R.dead,R.mud,R.straw,R.straw})[v]
 local r=L.rng(v*13)
 local function wisps(cx,cy,rx,ry,n,rm)
  for i=1,n do local a=r(0,6.28) local x,y=cx+math.cos(a)*rx*r(.4,1),cy+math.sin(a)*ry*r(.4,1)
   c:path({{x,y},{x+math.cos(a)*r(1,3.5)+r(-1,1),y+math.sin(a)*r(1,2.5)}},rm,(y<cy) and ((x<cx) and 5 or 4) or 2) end
 end
 local function nest(cx,cy,rx,ry) I.s(c,I.blob(cx,cy,rx,ry,v*7,12,0.2),m,{grain=0.35,seed=v}) wisps(cx,cy,rx+2,ry+1.5,24,m) end
 if v==1 then nest(12,16,7.5,5) I.f(c,I.blob(12,14,3.5,1.8,4,8),m,2)
 elseif v==2 then nest(12,16,6.5,5) c:path({{7,15},{17,18}},R.cream,5) c:path({{8,19},{15,12}},R.red,3) wisps(12,13,6,3,8,R.straw)
 elseif v==3 then for i=0,2 do I.t(c,{{4+i*2,19-i*3,1.8},{19+i,18-i*3,1.6}},R.dead,{grain=2}) end wisps(12,13,9,6,22,R.straw) I.wrap(c,{11,9},{13,22},0,1,1.3,R.straw)
 elseif v==4 then nest(11,17,8,4.5) I.f(c,I.blob(13,14,3,2.5,6,8),R.amber,3) I.px(c,R.amber,5,{{12,13}}) wisps(10,15,7,4,8,R.dead)
 elseif v==5 then I.t(c,{{3,21,1.3},{14,12,1}},R.wood) I.t(c,{{21,21,1.3},{9,11,1}},R.wood) nest(12,16,6,4.5) c:path({{14,12},{19,6},{19,9}},R.wood,4) c:path({{9,11},{6,6}},R.wood,3)
 else nest(12,16,6,4) I.t(c,{{3,18,1},{7,15,1}},R.iron) for i=0,2 do local pts={} for k=0,16 do local a=k/16*5.5+i pts[#pts+1]={12+math.cos(a)*(8-i*2),15+math.sin(a)*(5-i)+i} end c:path(pts,R.iron,4-(i%2)*2) end end
end)

I.item("charcoal",24,24,function(c,v)
 local m=R.char
 local function lump(p,s) I.s(c,p,m,{grain=0.2,seed=s or v}) end
 local function hi(l) I.px(c,m,5,l) end
 if v==1 then lump({{4,19},{6,13},{11,12},{13,17},{10,22}}) lump({{12,20},{13,14},{18,13},{21,17},{19,22}},5) lump({{9,12},{11,8},{15,9},{14,13}},9) hi{{7,14},{14,15},{11,9}} I.px(c,R.cream,2,{{16,21},{8,21}})
 elseif v==2 then I.t(c,{{4,20,2.6},{19,11,2.4}},m,{grain=2,rings=4}) c:cap(19,11,1.8,2.4,{ramp=m}) I.wrap(c,{9,13},{14,21},0,1,1,R.cloth) hi{{7,16},{15,12}}
 elseif v==3 then I.t(c,{{3,18,2},{20,15,1.8}},m,{grain=2,rings=3}) I.t(c,{{5,21,2},{19,11,1.8}},m,{grain=2,rings=3}) c:cap(20,15,1.4,1.8,{ramp=m}) c:cap(19,11,1.4,1.8,{ramp=m}) hi{{8,16},{14,13}}
 elseif v==4 then lump({{4,19},{5,13},{9,10},{12,13},{17,8},{20,13},{18,21},{8,22}}) c:crack({{9,12},{12,17},{11,21}},1,false) c:crack({{17,10},{14,16}},1,false) I.px(c,R.amber,3,{{15,18},{16,18}}) I.px(c,R.amber,4,{{15,17}}) hi{{7,13},{17,11}}
 elseif v==5 then I.t(c,{{3,21,2},{10,16,1.8},{12,9,1.3},{11,5,0.9}},m,{grain=2}) I.t(c,{{10,16,1.6},{20,12,1.2}},m,{grain=2}) hi{{11,7},{6,18},{17,12}}
 else I.f(c,{{3,17},{8,13},{19,13},{22,18},{17,22},{7,22}},R.iron,2) I.f(c,{{4,17},{8,14},{18,14},{21,17},{16,20},{7,20}},R.iron,3) lump({{7,16},{9,11},{13,12},{12,17}}) lump({{12,17},{14,10},{18,12},{18,17}},3) hi{{9,12},{15,12}} I.px(c,R.rust,3,{{5,19},{19,19}}) end
end)
