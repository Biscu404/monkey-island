dofile("D:/Monkey Island/art-lab/6-food-and-luggage/h.lua")
local I,R,L=I,R,L
local floor,cos,sin=math.floor,math.cos,math.sin
local function hex(t) local r={} for i,h in ipairs(t) do r[i]=L.hex(h) end return r end
R.creamc=hex{"75736f","a29c8c","c9c0a6","cbd0c2","f4eeda"}
R.seatr=hex{"3a2028","5e2a2a","873a30","a95238","d26f50"}
R.tin=hex{"343a48","6a7589","9ba7b6","cbd0c2","f4eeda"}
R.char=hex{"171319","1e181e","302628","46453e","68665c"}
local function rust(c,seed,a) c:each(function(x,y,p) if p.r~=R.green and p.r~=R.sand and L.noise(x,y,3.2,seed)>1-a then p.r=R.rust p.t=math.max(2,math.min(4,p.t-1)) end end) end
local function grain(c,rm,seed,amt) c:each(function(x,y,p) if p.r==rm then local h=L.hash(x,y,seed) if h<amt then p.t=math.max(1,p.t-1) elseif h>1-amt*0.4 then p.t=math.min(5,p.t+1) end end end) end
-- one airline seat in a local frame: origin at the floor in front, a = lean angle
local function seat(c,ox,oy,a,o)
 o=o or {}
 local function P(pts) local q={} for _,p in ipairs(pts) do q[#q+1]={ox+p[1]*cos(a)-p[2]*sin(a), oy+p[1]*sin(a)+p[2]*cos(a)} end return q end
 local cush=o.cush or R.seatr
 -- legs and floor rail
 if not o.noleg then I.f(c,P{{-6,-7},{-4,-7},{-5,1},{-7,1}},R.tin,2) I.f(c,P{{5,-7},{7,-7},{8,1},{6,1}},R.tin,2) c:path(P{{-9,1},{9,1}},R.tin,3) end
 -- back rest
 I.s(c,P{{-7,-29},{-5,-32},{5,-32},{7,-29},{7,-12},{-7,-12}},R.creamc,{base=3,grain=0.03})
 I.f(c,P{{-5,-28},{5,-28},{5,-14},{-5,-14}},cush,3) c:path(P{{-5,-28},{5,-28}},cush,4) c:path(P{{0,-27},{0,-15}},cush,2)
 I.f(c,P{{-4,-32},{4,-32},{4,-27},{-4,-27}},o.head or R.creamc,4) c:path(P{{-4,-27},{4,-27}},R.creamc,2)
 -- cushion, top and front
 I.s(c,P{{-8,-13},{8,-13},{9,-8},{-9,-8}},cush,{base=4,grain=0.05}) I.f(c,P{{-9,-8},{9,-8},{8,-5},{-8,-5}},cush,2)
 -- armrests
 for _,s in ipairs{-1,1} do I.s(c,P{{s*8-1.5,-18},{s*8+1.5,-18},{s*8+1.5,-7},{s*8-1.5,-7}},R.creamc,{base=(s<0) and 4 or 2}) c:path(P{{s*8-1,-18},{s*8+1,-18}},R.tin,4) end
 return P
end
local function belt(c,pts) c:path(pts,R.char,3) local q={} for _,p in ipairs(pts) do q[#q+1]={p[1]+1,p[2]} end c:path(q,R.char,4) local e=pts[#pts] I.s(c,{{e[1]-1,e[2]},{e[1]+3,e[2]},{e[1]+3,e[2]+3},{e[1]-1,e[2]+3}},R.tin,{base=4}) end
local function floorplate(c,x1,x2,y) I.f(c,{{x1+4,y-5},{x2,y-6},{x2-3,y+1},{x2-9,y-1},{x2-14,y+2},{x1+8,y},{x1,y+2}},R.tin,2) c:path({{x1+6,y-3},{x2-3,y-4}},R.tin,3) for x=x1+7,x2-5,6 do c:put(x,y-2,R.tin,4,false,c.seq) end end
local function burnseat(c,seed) c:each(function(x,y,p) if p.r~=R.tin then local n=L.noise(x,y,5,seed)
  if n>0.62 then p.r=R.char p.t=(n>0.8) and 2 or 3 elseif n>0.5 then p.r=R.burnt p.t=3 end end end) end

I.item("seats",46,34,function(c,v)
 if v==1 then floorplate(c,2,44,31) seat(c,13,31,-0.04) seat(c,32,30,0.07) rust(c,3,0.18)
  I.f(c,{{20,33},{24,28},{26,33}},R.tin,4) belt(c,{{17,20},{22,23},{23,27}})
 elseif v==2 then seat(c,12,31,-0.32,{noleg=true}) seat(c,16,25,1.42)
  belt(c,{{32,15},{31,25},{33,29}}) belt(c,{{13,17},{17,24},{16,29}}) rust(c,9,0.2)
 elseif v==3 then floorplate(c,2,44,31) seat(c,13,31,-0.05) seat(c,32,30,0.12) burnseat(c,4)
  for _,x in ipairs{0} do c.px[1]=nil end
  c:each(function(x,y,p) if x>27 and y<20 and y>7 and x<38 and L.noise(x,y,4,8)>0.42 then c.px[y*c.w+x]=nil end end)
  for _,q in ipairs{{{28,19},{28,6},{31,3},{37,3},{38,20}},{{28,11},{38,13}}} do c:path(q,R.tin,3) local s={} for _,p in ipairs(q) do s[#s+1]={p[1]+1,p[2]} end c:path(s,R.tin,2) end
  I.on(c,R.amber,4,{{12,13},{13,14},{33,24},{8,23},{22,30},{23,30}})
 elseif v==4 then seat(c,13,31,-0.06) seat(c,32,31,0.04) rust(c,11,0.22)
  c:moss{amount=0.3,depth=6,seed=3,size=4,base=0} c:vine({{3,31},{6,20},{13,14},{14,4}},2) c:vine({{26,32},{31,22},{40,18},{38,6}},6) c:vine({{14,22},{23,27},{30,24}},9) c:tuft(4,33,2,R.moss,7) c:tuft(42,33,5,R.moss,6) c:tuft(23,33,8,R.moss,5)
 elseif v==5 then seat(c,13,35,-0.28,{noleg=true}) seat(c,32,37,0.22,{noleg=true}) rust(c,13,0.16)
  local top={{0,29},{6,24},{13,26},{19,22},{25,27},{33,21},{40,26},{46,24},{46,34},{0,34}}
  I.body(c,top,R.sand,{seed=6,rough=0.9,size=3,flat=1.6,bias=0}) c:path({{3,29},{12,28},{20,30}},R.sand,5) c:path({{26,31},{34,27},{43,29}},R.sand,2)
 else floorplate(c,2,44,31) seat(c,13,31,-0.03) seat(c,32,30,0.05) rust(c,17,0.12)
  -- blanket over the right seat, tally scratched on the left
  I.body(c,{{24,7},{30,4},{37,6},{40,11},{38,19},{43,27},{36,26},{33,30},{29,23},{24,24},{25,15}},R.olivec or R.olive,{seed=5,rough=1.1,size=3,flat=1.4})
  c:path({{27,9},{29,22}},R.olive,2) c:path({{34,8},{36,24}},R.olive,2) c:path({{25,19},{39,17}},R.straw,4)
  for i=0,3 do c:path({{9+i*2,9},{9+i*2,14}},R.creamc,5) end c:path({{8,13},{17,10}},R.creamc,5)
  I.s(c,{{19,29},{24,28},{24,33},{19,33}},R.tin,{base=3})
 end
end)

-- scraps, 38x24: loose pieces of fuselage and cabin
local function panel(c,pts,rm,seed) I.body(c,pts,rm,{seed=seed,rough=0.35,size=5,flat=1.7}) c:path({pts[1],pts[2]},rm,5) end
local function rivets(c,list,rm) for _,p in ipairs(list) do I.on(c,rm or R.creamc,2,{p}) I.on(c,rm or R.creamc,5,{{p[1]-1,p[2]-1}}) end end
local function S1(c) panel(c,{{2,13},{9,9},{15,12},{19,10},{17,19},{11,18},{7,22}},R.creamc,2) panel(c,{{17,17},{24,8},{33,6},{31,11},{36,16},{26,21},{23,17}},R.creamc,3) panel(c,{{12,20},{22,18},{27,22},{15,23}},R.tin,4) end
I.item("scraps",38,24,function(c,v)
 if v==1 then S1(c) c:path({{5,13},{14,15}},R.seatr,3) c:path({{5,14},{14,16}},R.seatr,2) c:path({{25,11},{33,14}},R.seatr,3) c:path({{25,12},{33,15}},R.seatr,2) rivets(c,{{8,12},{12,13},{27,10},{30,9},{25,18}})
  I.t(c,{{19,20,1.2},{21,6,1},{24,2,0.8}},R.tin,{grain=99}) rust(c,4,0.2) I.f(c,{{33,20},{37,19},{36,22}},R.creamc,3)
 elseif v==2 then -- a seat back, a door panel and belts
  panel(c,{{3,6},{15,3},{18,18},{6,21}},R.creamc,5) I.f(c,{{6,8},{13,6},{15,16},{8,18}},R.seatr,3) c:path({{6,8},{13,6}},R.seatr,4)
  panel(c,{{19,13},{34,10},{36,19},{22,23}},R.creamc,7) I.f(c,I.egg(27,16,3.4,3,2,-0.2,0),R.blue or R.sea,2) I.on(c,R.sea,5,{{25,15},{26,14}})
  c:path({{14,19},{20,23},{27,23},{31,22}},R.char,4) I.s(c,{{30,20},{34,20},{34,23},{30,23}},R.tin,{base=4}) rivets(c,{{22,14},{32,12},{24,21}}) rust(c,8,0.13)
 elseif v==3 then S1(c) burnseat(c,6) c:path({{4,20},{10,14},{9,8},{13,4}},R.char,4) c:path({{26,19},{30,13},{29,4}},R.char,3) I.on(c,R.amber,4,{{10,16},{24,13},{25,14},{19,22},{31,9}}) I.on(c,R.amber,5,{{24,14}})
  for _,p in ipairs{{2,22},{5,23},{34,21},{36,22},{30,23}} do c:put(p[1],p[2],R.char,3,false,c.seq) c:put(p[1]+1,p[2],R.char,2,false,c.seq) end
 elseif v==4 then S1(c) rust(c,12,0.25) c:moss{amount=0.4,depth=6,seed=5,size=4,base=0} c:vine({{2,21},{9,15},{18,16},{22,9},{31,7}},3) c:vine({{14,22},{26,20},{35,17}},7) c:tuft(4,23,2,R.moss,7) c:tuft(33,23,4,R.moss,8)
 elseif v==5 then panel(c,{{6,19},{9,5},{14,8},{19,4},{20,19}},R.creamc,2) panel(c,{{19,18},{29,9},{35,12},{33,20}},R.tin,4) c:path({{9,11},{19,10}},R.seatr,3) c:path({{9,12},{19,11}},R.seatr,2) rivets(c,{{11,8},{17,7},{11,15}}) rust(c,6,0.18)
  I.body(c,{{0,19},{6,16},{12,18},{19,15},{25,19},{31,16},{38,20},{38,24},{0,24}},R.sand,{seed=9,rough=0.9,flat=1.6}) c:path({{3,20},{14,19}},R.sand,5) c:path({{22,22},{34,20}},R.sand,2)
 else -- a lean-to someone has started: panel on two sticks, cloth
  panel(c,{{5,5},{27,2},{33,14},{11,17}},R.creamc,3) c:path({{8,8},{29,5}},R.seatr,3) c:path({{8,9},{29,6}},R.seatr,2) rivets(c,{{10,7},{18,6},{26,5},{15,14},{30,12}})
  I.t(c,{{11,15,1},{9,23,1}},R.wood) I.t(c,{{31,13,1},{34,23,1}},R.wood) I.body(c,{{13,19},{22,17},{29,20},{25,23},{14,23}},R.olive,{seed=3,rough=1.1,flat=1.4}) c:path({{15,21},{27,21}},R.straw,4)
  for i=0,3 do c:path({{15+i*2,9},{15+i*2,12}},R.char,3) end rust(c,3,0.12)
 end
end)

-- wing sheet, 72x33
local function wing(c,pts,seed,rm) I.body(c,pts,rm or R.creamc,{seed=seed,rough=0.25,size=7,flat=2.4,cx=30,cy=18,rx=55,ry=30}) end
local function seams(c,list) for _,l in ipairs(list) do c:crack(l,-1) end end
local function W1(c,dy) dy=dy or 0
 wing(c,{{3,14+dy},{18,7+dy},{44,5+dy},{70,9+dy},{66,13+dy},{71,17+dy},{52,20+dy},{34,27+dy},{9,29+dy},{13,23+dy},{6,22+dy},{9,18+dy}},3)
 c:path({{4,14+dy},{18,8+dy},{44,6+dy},{68,9+dy}},R.creamc,5) I.f(c,{{9,29+dy},{34,27+dy},{52,20+dy},{71,17+dy},{70,20+dy},{52,23+dy},{34,30+dy},{10,31+dy}},R.tin,2)
 seams(c,{{{20,9+dy},{16,27+dy}},{{36,7+dy},{34,26+dy}},{{52,7+dy},{52,19+dy}},{{9,19+dy},{62,12+dy}}})
 rivets(c,{{22,12+dy},{26,11+dy},{30,11+dy},{40,10+dy},{46,10+dy},{21,22+dy},{27,21+dy},{38,19+dy},{44,18+dy},{56,11+dy}}) end
local function red(c,pts) I.patch(c,pts,R.seatr,0) end
I.item("wing_sheet",72,33,function(c,v)
 if v==1 then -- torn off and propped on its own strut
  I.t(c,{{52,32,1.6},{46,15,1.6}},R.tin,{grain=99})
  wing(c,{{4,26},{12,13},{30,5},{62,2},{68,6},{60,9},{69,13},{46,19},{24,29},{9,31},{12,28}},5) c:path({{5,25},{12,14},{30,6},{61,3}},R.creamc,5)
  I.f(c,{{9,31},{24,29},{46,19},{69,13},{67,16},{46,22},{25,31},{11,32}},R.tin,2)
  red(c,{{42,0},{52,0},{40,33},{30,33}}) seams(c,{{{22,9},{26,27}},{{56,3},{50,17}},{{12,21},{62,6}}}) rivets(c,{{16,17},{20,14},{50,6},{56,5},{24,24},{32,21}}) rust(c,6,0.17)
 elseif v==2 then W1(c,0) red(c,{{54,0},{62,0},{58,33},{50,33}})
  I.t(c,{{24,20,1},{27,28,1},{24,32,1}},R.char,{grain=99}) I.t(c,{{44,16,1},{47,24,1},{52,27,1}},R.char,{grain=99}) I.s(c,{{50,26},{55,26},{55,30},{50,30}},R.tin,{base=4}) I.s(c,{{58,23},{70,20},{71,29},{62,31}},R.tin,{base=3}) rust(c,14,0.2)
 elseif v==3 then W1(c,0) burnseat(c,9)
  c:each(function(x,y,p) local n=L.noise(x,y,6,21) if ((x-44)/13)^2+((y-15)/8)^2 < 0.5+n*0.8 then p.r=R.char p.t=1 end end)
  for _,q in ipairs{{{33,8},{36,24}},{{44,6},{45,25}},{{55,8},{53,22}},{{31,16},{58,13}}} do c:path(q,R.tin,2) end
  c:each(function(x,y,p) if ((x-44)/13)^2+((y-15)/8)^2 < 0.75 and p.r==R.char and p.t==1 and (x+y)%9==0 then p.r=R.amber p.t=3 end end)
 elseif v==4 then W1(c,0) rust(c,8,0.22) c:moss{amount=0.42,depth=8,seed=11,size=6,base=0}
  c:vine({{8,30},{14,21},{27,18},{31,9},{40,7}},2) c:vine({{36,30},{48,19},{60,17},{66,10}},5) c:vine({{3,16},{12,17},{22,26}},8) for i,x in ipairs{6,31,57,66} do c:tuft(x,31-((i>2) and 6 or 0),i,R.moss,8) end
 elseif v==5 then W1(c,0) red(c,{{40,0},{50,0},{46,33},{36,33}}) rust(c,19,0.14)
  I.body(c,{{0,23},{9,19},{17,23},{27,21},{36,27},{47,22},{55,17},{63,19},{72,15},{72,33},{0,33}},R.sand,{seed=4,rough=1,size=4,flat=1.8})
  c:path({{4,23},{15,24},{26,24}},R.sand,5) c:path({{40,28},{54,22},{68,19}},R.sand,5) c:path({{8,29},{30,30}},R.sand,2)
 else W1(c,0) rust(c,23,0.13)
  -- a painted distress mark, stones to hold it, a sleeping mat
  for _,q in ipairs{{{20,16},{38,14}},{{32,9},{39,14},{33,20}},{{45,10},{45,18}},{{49,10},{49,18}},{{53,10},{53,18}},{{43,17},{56,11}}} do c:path(q,R.seatr,3) local s={} for _,p in ipairs(q) do s[#s+1]={p[1],p[2]+1} end c:path(s,R.seatr,2) end
  for _,s in ipairs{{8,16},{64,11},{55,20}} do I.body(c,I.egg(s[1],s[2],4,3,s[1],0,0.2),R.stone,{seed=s[2],rough=0.9}) end
  I.body(c,{{47,21},{60,18},{66,25},{52,30}},R.canvas or R.straw,{seed=5,rough=0.6,flat=1.6}) c:path({{50,23},{62,21}},R.seatr,3) c:path({{52,27},{64,24}},R.seatr,3)
 end
end)

-- burn mark, 84x48: scorched ground, flat on the floor, no outline
R.scorch=hex{"171319","302628","453120","5d3f29","735738"}
R.ash=hex{"46453e","68665c","8a8676","a4a090","c9c0a6"}
local function scorch(c,cx,cy,rx,ry,seed,ragged)
 local id=c:part()
 for y=0,c.h-1 do for x=0,c.w-1 do
  local n=(L.noise(x,y,9,seed)-0.5)*(ragged or 0.9)+(L.noise(x,y,3,seed+1)-0.5)*0.5
  local d=math.sqrt(((x-cx)/rx)^2+((y-cy)/ry)^2)+n
  if d<1 then
   local t= d<0.42 and 1 or (d<0.62 and 2 or (d<0.8 and 3 or 4))
   if d>0.82 and (x+y)%2==0 then t=nil end
   if t and L.hash(x,y,seed)<0.07 then t=math.min(5,t+1) end
   if t then c:put(x,y,R.scorch,t,true,id) end
  end
 end end
end
local function ash(c,seed,n,x1,x2,y1,y2) local r=L.rng(seed) for i=1,n do local x,y=floor(r(x1,x2)),floor(r(y1,y2)) if c:get(x,y) then c:put(x,y,R.ash,floor(r(1,4)),true,c.seq) if i%3==0 then c:put(x+1,y,R.ash,4,true,c.seq) c:put(x,y+1,R.ash,1,true,c.seq) end end end end
local function bit(c,x,y,w,rm,seed) I.body(c,{{x,y},{x+w,y-2},{x+w+2,y+2},{x+w*0.5,y+4},{x-1,y+3}},rm,{seed=seed,rough=0.5,flat=1.5}) end
local function burnmark(c,v)
 if v==1 then scorch(c,42,24,38,21,3) ash(c,4,40,14,70,10,38) bit(c,30,22,7,R.tin,2) bit(c,52,29,5,R.creamc,4) bit(c,20,30,4,R.char,6)
 elseif v==2 then -- a long skid with two furrows
  scorch(c,52,26,30,17,8) scorch(c,22,19,24,8,12,0.6) for _,y in ipairs{14,23} do c:path({{2,y},{24,y+2},{46,y+9},{66,y+10}},R.scorch,2,true) c:path({{2,y+1},{24,y+3},{46,y+10},{66,y+11}},R.scorch,1,true) c:path({{4,y-1},{24,y+1},{46,y+8}},R.scorch,5,true) end
  ash(c,7,22,30,72,14,38) bit(c,60,24,8,R.creamc,3)
 elseif v==3 then scorch(c,42,24,34,20,15,0.7)
  for i=0,10 do local a=i/11*6.283+0.2 local x,y=42+cos(a)*27,24+sin(a)*15 c:path({{x,y},{42+cos(a)*40,24+sin(a)*22},{42+cos(a+0.08)*43,24+sin(a+0.08)*23}},R.scorch,(i%2==0) and 2 or 3,true) end
  ash(c,9,70,28,56,16,33) for _,q in ipairs{{{32,20},{52,28}},{{50,17},{36,30}},{{40,15},{44,31}}} do c:path(q,R.char,3,true) c:path({{q[1][1],q[1][2]+1},{q[2][1],q[2][2]+1}},R.char,1,true) end
  I.on(c,R.amber,4,{{40,23},{41,23},{47,26},{36,28}}) I.on(c,R.amber,5,{{41,24}})
 elseif v==4 then scorch(c,40,25,36,20,21) scorch(c,66,12,12,7,5) scorch(c,12,36,11,7,9) ash(c,11,20,20,60,14,36)
  for i,p in ipairs{{6,34},{16,12},{34,7},{56,40},{74,30},{68,12},{26,40},{46,26}} do c:tuft(p[1],p[2],i,R.moss,7) end c:vine({{14,38},{30,30},{44,34}},4)
 elseif v==5 then scorch(c,42,23,37,20,27) ash(c,13,25,16,68,10,34)
  for i,q in ipairs{{8,8,18,6},{62,36,16,7},{70,14,11,5},{20,38,14,5},{44,6,12,4}} do local id=c:part() for y=q[2]-q[4]-2,q[2]+q[4]+2 do for x=q[1]-q[3]-2,q[1]+q[3]+2 do local d=math.sqrt(((x-q[1])/q[3])^2+((y-q[2])/q[4])^2)+(L.noise(x,y,4,i)-0.5)*0.8 if d<0.7 or (d<1.1 and (x+y)%2==0) then c:put(x,y,R.sand,(y<q[2]-1) and 5 or ((d<0.5) and 4 or 3),true,id) end end end end
 else scorch(c,42,24,35,20,33)
  -- someone has made a fire ring on it
  for i=0,8 do local a=i/9*6.283 I.body(c,I.egg(42+cos(a)*14,25+sin(a)*8,3.6,2.8,i,0,0.2),R.stone,{seed=i,rough=0.9}) end
  I.f(c,I.egg(42,25,9,5,3,0,0.15),R.ash,2,true) ash(c,17,30,34,50,21,29) I.t(c,{{36,27,1.5},{48,22,1.5}},R.burnt) I.t(c,{{37,22,1.3},{47,28,1.3}},R.char)
  for i=0,4 do c:path({{62+i*3,31+i},{63+i*3,35+i}},R.ash,5,true) end
 end
end
I.item("burn_mark",84,48,burnmark)
