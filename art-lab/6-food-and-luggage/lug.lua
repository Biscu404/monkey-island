dofile("D:/Monkey Island/art-lab/6-food-and-luggage/h.lua")
local I,R,L=I,R,L
local floor=math.floor
local function hex(t) local r={} for i,h in ipairs(t) do r[i]=L.hex(h) end return r end
R.creamc=hex{"75736f","a29c8c","c9c0a6","cbd0c2","f4eeda"}
R.canvas=hex{"453120","5d3f29","8a623c","ae9468","cebd92"}
R.olivec=hex{"203426","3c5634","526a3e","6c7e4a","8c9a58"}
local function grain(c,rm,seed,amt) c:each(function(x,y,p) if p.r==rm then local h=L.hash(x,y,seed) if h<amt then p.t=math.max(1,p.t-1) elseif h>1-amt*0.5 then p.t=math.min(5,p.t+1) end end end) end
-- box seen from above and in front: back edge y0, front edge y1, ground y2
local function box(c,x1,x2,y0,y1,y2,rm,o)
 o=o or {}
 local s=o.skew or 2
 I.f(c,{{x1+s,y0},{x2-s+1,y0},{x2+1,y1},{x1,y1}},rm,4)
 I.f(c,{{x1,y1},{x2+1,y1},{x2+1,y2-1},{x2-1,y2+1},{x1+2,y2+1},{x1,y2-1}},rm,3)
 c:path({{x1+1,y1},{x2-1,y1}},rm,5) c:path({{x1+s,y0},{x1,y1}},rm,5)
 for y=y1+1,y2 do c:add(x2,y,-1) c:add(x2-1,y,-1) end
 for x=x1+1,x2 do c:add(x,y2,-1) end
 grain(c,rm,o.seed or 5,o.grain or 0.05)
end
local function corner(c,x,y,dx,dy,rm) I.s(c,{{x,y},{x+dx*4,y},{x+dx*4,y+dy*1.5},{x+dx*1.5,y+dy*2},{x+dx*1.5,y+dy*4},{x,y+dy*4}},rm,{base=3}) end
local function latch(c,x,y) I.s(c,{{x,y},{x+3,y},{x+3,y+3},{x,y+3}},R.tin or R.steel,{base=3}) c:put(x+1,y+1,R.steel,5,false,c.seq) end
R.tin=hex{"343a48","6a7589","9ba7b6","cbd0c2","f4eeda"}
local function handle(c,x1,x2,y,rm) I.t(c,{{x1,y,1},{x1+1,y-3,1},{x2-1,y-3,1},{x2,y,1}},rm,{grain=99}) end
local function stripe(c,x1,x2,y0,y2,rm) c:each(function(x,y,p) if x>=x1 and x<x2 and y>=y0 and y<=y2 then p.r=rm p.t=math.max(2,math.min(5,p.t)) end end) end
local function rust(c,seed,a) c:each(function(x,y,p) if L.noise(x,y,3,seed)>1-a then p.r=R.rust p.t=math.max(2,math.min(4,p.t-1)) end end) end
local function burn(c,x1,seed) c:each(function(x,y,p) local n=L.noise(x,y,4,seed)+(x-x1)/22 if n>0.95 then p.r=R.burnt p.t=math.max(1,p.t-1) elseif n>0.82 then p.r=R.roast or R.ochre p.t=2 end end) end
local function tear(c,poly) c:each(function(x,y,p) if L.inpoly(x+0.5,y+0.5,poly) then c.px[y*c.w+x]=nil end end) end
local function overgrow(c,seed,pts,y) c:moss{amount=0.35,depth=5,seed=seed,size=4,base=0} for i,p in ipairs(pts) do c:vine(p,seed+i) end c:foot(1,c.w-2,y,R.sand,seed+2,4) end
local function cloth(c,poly,rm,seed) I.body(c,poly,rm,{seed=seed,rough=1.1,size=3,flat=1.3}) end
-- what is inside an open case: folded clothes and odds
local function contents(c,x1,x2,y0,y1,v)
 local m={ {R.red,R.blue,R.creamc},{R.olivec,R.red,R.canvas},{R.straw,R.tin,R.canvas},{R.burnt,R.dried,R.pale2},{R.green,R.teal,R.sand},{R.creamc,R.red,R.blue} }
 local w=(x2-x1)/3
 for i=1,3 do local a=x1+(i-1)*w cloth(c,{{a,y0+1},{a+w*0.6,y0},{a+w+1,y0+2},{a+w,y1},{a+1,y1}},m[v][i],i*7+v)
  c:path({{a+2,y0+3},{a+w-2,y0+4}},m[v][i],2) end
end

-- suitcases, 38x22 shut and 38x32 open
local function case_shut(c,v)
 if v==1 then box(c,2,35,3,11,19,R.creamc) stripe(c,0,38,13,15,R.red) for _,q in ipairs{{2,11,1,1},{36,11,-1,1},{2,20,1,-1},{36,20,-1,-1}} do corner(c,q[1],q[2],q[3],q[4],R.steel) end
  latch(c,9,11) latch(c,26,11) handle(c,15,23,12,R.leather) c:crack({{27,5},{31,7},{33,6}},-1) I.on(c,R.rust,3,{{6,17},{7,17},{7,18},{31,9}})
 elseif v==2 then -- soft duffel
  I.body(c,{{3,8},{8,4},{19,3},{30,4},{35,8},{36,17},{32,20},{6,20},{2,16}},R.red,{seed=3,rough=0.8,size=4,flat=1.2})
  for _,x in ipairs{10,27} do I.t(c,{{x,4,1.2},{x-1,11,1.2},{x,20,1.2}},R.canvas,{grain=99}) end
  c:path({{5,9},{19,7},{33,9}},R.burnt,3) c:path({{19,7},{20,10}},R.tin,4) handle(c,13,24,7,R.canvas)
  c:path({{4,15},{9,13}},R.red,2) c:path({{14,19},{22,16},{31,17}},R.red,2) I.f(c,{{15,12},{22,12},{22,16},{15,16}},R.creamc,3) I.on(c,R.blue,3,{{17,14},{18,13},{19,14},{20,13}})
 elseif v==3 then box(c,4,33,2,9,20,R.wood,{skew=1,grain=0.12}) for _,y in ipairs{13,17} do c:path({{5,y},{32,y}},R.wood,1) end for _,x in ipairs{8,28} do box(c,x,x+2,2,9,20,R.canvas,{skew=0}) end
  for _,q in ipairs{{{13,12},{13,18}},{{13,12},{16,15},{19,12}},{{19,12},{19,18}},{{22,18},{24,12},{26,18}}} do c:path(q,R.black,2) end c:path({{14,5},{24,5}},R.wood,2) I.on(c,R.tin,4,{{6,11},{31,11},{6,18},{31,18}})
 elseif v==4 then box(c,2,35,3,11,19,R.creamc) stripe(c,0,38,13,15,R.red) burn(c,23,6) tear(c,{{27,0},{37,0},{37,9},{33,7},{31,10},{29,5}}) latch(c,9,11) handle(c,13,21,12,R.burnt)
  I.f(c,{{28,8},{32,11},{35,9},{35,13},{30,14}},R.black,1) cloth(c,{{29,10},{33,9},{37,13},{33,15}},R.dried,3) I.on(c,R.amber,4,{{28,9},{31,15},{34,14}})
 elseif v==5 then box(c,3,34,3,11,19,R.olivec) latch(c,9,11) latch(c,26,11) handle(c,15,22,12,R.leather) c:crack({{5,13},{11,17}},-1)
  overgrow(c,9,{{{4,4},{12,8},{13,16}},{{34,6},{29,10},{30,18}}},20)
 else box(c,3,34,4,11,19,R.leather,{grain=0.09}) stripe(c,0,38,13,16,R.red) c:path({{4,13},{33,13}},R.pale,4) c:path({{4,16},{33,16}},R.pale,2)
  for _,x in ipairs{10,27} do box(c,x,x+2,4,11,19,R.canvas,{skew=0}) I.on(c,R.yellow,4,{{x+1,12},{x+1,13}}) end handle(c,15,23,11,R.leather)
  for _,q in ipairs{{3,11,1,1},{35,11,-1,1},{3,20,1,-1},{35,20,-1,-1}} do corner(c,q[1],q[2],q[3],q[4],R.hide) end c:path({{13,7},{20,7}},R.leather,5) end
end
local function case_open(c,v)
 local body=({R.creamc,R.red,R.wood,R.creamc,R.olivec,R.leather})[v]
 local lining=({R.red,R.canvas,R.straw,R.burnt,R.teal,R.canvas})[v]
 -- lid standing behind, leaning back
 if v==2 then I.body(c,{{5,4},{10,1},{28,1},{33,4},{35,15},{3,15}},body,{seed=8,rough=0.7,flat=1.3}) I.f(c,{{8,6},{30,6},{32,13},{6,13}},lining,2)
 else I.f(c,{{4,2},{34,1},{35,16},{3,16}},body,4) I.f(c,{{6,4},{32,3},{33,14},{5,14}},lining,(v==3) and 3 or 3) c:path({{6,4},{32,3}},lining,2) c:path({{6,4},{5,14}},lining,2)
  c:path({{8,11},{30,10}},lining,4) grain(c,lining,4,0.08) end
 -- base
 if v==2 then I.body(c,{{2,17},{7,14},{31,14},{36,18},{35,28},{31,30},{7,30},{3,27}},body,{seed=3,rough=0.8,flat=1.2})
 else box(c,2,35,14,24,29,body,{skew=1}) end
 I.f(c,{{5,16},{33,16},{34,23},{4,23}},R.black,2) contents(c,5,33,16,23,v)
 if v==1 then stripe(c,0,38,26,27,R.red) for _,q in ipairs{{2,24,1,1},{36,24,-1,1},{2,30,1,-1},{36,30,-1,-1}} do corner(c,q[1],q[2],q[3],q[4],R.steel) end latch(c,9,24) latch(c,26,24)
 elseif v==2 then for _,x in ipairs{10,27} do I.t(c,{{x,24,1.2},{x+1,30,1.2}},R.canvas,{grain=99}) end c:path({{3,18},{8,24},{30,24},{35,18}},R.tin,3) cloth(c,{{27,20},{33,21},{35,27},{31,29},{29,24}},R.creamc,5)
 elseif v==3 then for _,x in ipairs{7,29} do c:path({{x,24},{x,29}},R.canvas,4) c:path({{x+1,24},{x+1,29}},R.canvas,2) end c:path({{4,26},{33,26}},R.wood,1) for _,q in ipairs{{{13,7},{18,11},{23,7}},{{13,7},{23,7}},{{18,6},{18,12}}} do c:path(q,R.black,2) end
  I.t(c,{{24,21,0.8},{34,15,0.8}},R.straw) I.t(c,{{8,22,0.8},{3,27,0.8}},R.straw)
 elseif v==4 then burn(c,24,6) tear(c,{{24,0},{38,0},{38,12},{33,9},{31,13},{28,6},{26,8}}) I.on(c,R.amber,4,{{27,9},{31,14},{34,25},{29,27}}) latch(c,9,24)
 elseif v==5 then latch(c,9,24) overgrow(c,4,{{{5,3},{9,9},{7,14}},{{34,5},{30,12},{35,20},{31,28}}},30)
 else stripe(c,0,38,26,27,R.red) for _,x in ipairs{10,27} do c:path({{x,4},{x,14}},R.canvas,4) c:path({{x+1,4},{x+1,14}},R.canvas,2) c:path({{x,24},{x,30}},R.canvas,3) c:put(x,25,R.yellow,4,false,c.seq) end
  for _,q in ipairs{{2,24,1,1},{36,24,-1,1},{2,30,1,-1},{36,30,-1,-1}} do corner(c,q[1],q[2],q[3],q[4],R.hide) end end
end
I.item("suitcase_shut",38,22,case_shut)
I.item("suitcase_open",38,32,case_open)

-- bags, 28x21
local function bag(c,v,open)
 local m=({R.creamc,R.canvas,R.sand,R.creamc,R.olivec,R.leather})[v]
 local body=({ -- outline of the bag
  {{3,8},{6,6},{22,6},{25,8},{25,18},{22,19},{6,19},{3,18}},
  {{4,10},{8,5},{14,4},{21,6},{25,11},{24,18},{19,20},{8,20},{3,17}},
  {{5,8},{9,6},{19,6},{23,8},{21,11},{25,17},{22,20},{6,20},{3,17},{7,11}},
  {{3,9},{7,6},{17,7},{21,5},{25,10},{23,13},{26,17},{20,19},{5,19},{2,15}},
  {{3,11},{8,7},{19,7},{25,12},{24,19},{5,19},{2,17}},
  {{2,8},{26,8},{24,19},{21,20},{7,20},{4,19}} })[v]
 if v==1 then box(c,3,24,6,10,18,m,{skew=1}) for _,q in ipairs{{3,10,1,1},{25,10,-1,1},{3,19,1,-1},{25,19,-1,-1}} do corner(c,q[1],q[2],q[3],q[4],R.steel) end
 else I.body(c,body,m,{seed=v*3,rough=(v==3) and 1.3 or 0.8,size=3,flat=1.2}) grain(c,m,v,0.05) end
 if v==3 then c:path({{7,11},{21,11}},R.canvas,2) end
 if v==2 or v==4 then local s=(v==2) and R.leather or R.burnt I.t(c,{{5,11,1},{0.8,7,1},{1.5,2,1},{6,3,1},{10,7,1}},s,{grain=99}) end
 if v~=1 and v~=6 then c:path({{6,13},{9,17},{8,19}},m,2) c:path({{19,9},{22,13},{20,17}},m,2) c:path({{7,12},{10,16}},m,4) end
 if open then
  -- mouth: dark opening with contents showing
  local mouth=(v==1) and {{5,6},{23,6},{24,11},{4,11}} or {{6,9},{10,6},{18,6},{22,9},{18,12},{10,12}}
  I.f(c,mouth,R.black,2)
  local a,b=({R.red,R.olivec,R.straw,R.burnt,R.teal,R.red})[v],({R.blue,R.red,R.tin,R.dried,R.pale2,R.creamc})[v]
  cloth(c,{{7,7},{11,4},{15,8},{13,11},{8,10}},a,v) cloth(c,{{14,8},{17,3},{21,6},{21,10},{16,11}},b,v+1)
  -- flap thrown back
  if v==1 then I.f(c,{{4,6},{6,0},{22,0},{24,6}},m,3) I.f(c,{{6,5},{8,2},{20,2},{22,5}},R.red,2)
  else I.s(c,{{7,8},{9,2},{12,0},{19,1},{21,8},{18,5},{11,5}},m,{base=4}) end
  c:path({mouth[#mouth],mouth[3],mouth[2]},m,5)
 else
  if v==1 then stripe(c,0,28,13,15,R.red) latch(c,7,10) latch(c,18,10) handle(c,10,18,7,R.leather)
  elseif v==3 then handle(c,11,17,6,R.rope) c:path({{9,7},{19,7}},R.rope,4) c:path({{14,7},{16,11}},R.rope,3)
  else I.s(c,{body[1],body[2],body[3],body[4],{20,12},{14,14},{8,12}},m,{base=4}) grain(c,m,v+4,0.06) handle(c,10,19,6,({nil,R.leather,nil,R.burnt,R.leather,R.leather})[v] or R.leather) end
 end
 if v==2 then for _,x in ipairs{9,18} do c:path({{x,12},{x,19}},R.leather,3) c:path({{x+1,12},{x+1,19}},R.leather,2) c:put(x,15,R.tin,4,false,c.seq) c:put(x+1,15,R.tin,3,false,c.seq) end I.on(c,R.red,3,{{13,17},{14,17},{15,17},{14,16},{14,18}})
 elseif v==3 then for _,q in ipairs{{{11,14},{16,14}},{{13,14},{13,18}},{{11,18},{16,18}}} do c:path(q,R.clay,3) end
 elseif v==4 then burn(c,11,3) tear(c,{{18,11},{23,14},{28,10},{28,18},{21,17}}) I.f(c,{{18,12},{23,15},{21,17}},R.black,1) I.on(c,R.amber,4,{{20,13},{21,17},{17,18}})
 elseif v==5 then overgrow(c,7,{{{4,9},{10,13},{9,18}},{{23,10},{18,14},{21,18}}},19)
 elseif v==6 then stripe(c,0,28,15,17,R.red) c:path({{5,15},{23,15}},R.pale,4) c:path({{6,19},{22,19}},R.leather,5) I.on(c,R.yellow,4,{{13,12},{14,12},{13,13},{14,13}}) end
end
I.item("bag",28,21,function(c,v) bag(c,v,false) end)
I.item("bag_open",28,21,function(c,v) bag(c,v,true) end)

-- crate, 18x18
I.item("crate",18,18,function(c,v)
 if v==1 then box(c,2,15,2,7,16,R.tin,{skew=1}) for _,q in ipairs{{2,7,1,1},{16,7,-1,1},{2,17,1,-1},{16,17,-1,-1}} do corner(c,q[1],q[2],q[3],q[4],R.steel) end stripe(c,0,18,11,13,R.red)
 elseif v==2 then -- roped bundle
  I.body(c,{{2,6},{6,3},{13,4},{16,7},{15,15},{11,17},{4,16},{1,12}},R.canvas,{seed=4,rough=1,size=3,flat=1.2})
  c:path({{8,3},{9,10},{8,17}},R.rope,5) c:path({{9,4},{10,10},{9,16}},R.rope,2) c:path({{2,10},{9,11},{16,9}},R.rope,5) c:path({{2,11},{9,12},{16,10}},R.rope,2) I.on(c,R.rope,4,{{9,10},{10,9},{11,9},{8,9}})
 elseif v==3 then box(c,1,16,2,7,16,R.wood,{skew=1,grain=0.12}) c:path({{2,8},{15,16}},R.pale,3) c:path({{2,9},{14,16}},R.wood,1) for _,y in ipairs{8,16} do c:path({{2,y},{15,y}},R.pale,4) end c:path({{6,4},{11,4},{9,3},{9,6}},R.black,2)
 elseif v==4 then box(c,1,16,2,7,16,R.wood,{skew=1}) c:path({{2,11},{15,11}},R.wood,1) burn(c,8,4) tear(c,{{10,0},{18,0},{18,8},{15,6},{14,9},{12,4}}) I.f(c,{{11,5},{15,9},{12,10}},R.black,1) I.on(c,R.amber,4,{{10,7},{15,11},{12,13}})
 elseif v==5 then box(c,2,15,3,8,15,R.wood,{skew=1,grain=0.1}) c:path({{3,11},{14,11}},R.wood,1) overgrow(c,5,{{{3,4},{8,7},{6,14}},{{14,5},{11,10},{14,14}}},16)
 else box(c,2,15,4,8,16,R.leather,{skew=2,grain=0.08}) I.body(c,{{3,5},{6,2},{11,2},{14,5},{13,7},{4,7}},R.leather,{seed=2,rough=0.3}) stripe(c,0,18,10,12,R.red) c:path({{8,2},{8,16}},R.canvas,4) c:path({{9,2},{9,16}},R.canvas,2) I.on(c,R.yellow,4,{{8,9},{9,9}}) end
end)
