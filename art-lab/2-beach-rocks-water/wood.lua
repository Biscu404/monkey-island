dofile("D:/Monkey Island/art-lab/2-beach-rocks-water/lib.lua")
local DW,DH,LW,LH=46,28,66,30
local B,W=R.bleach,R.wood
local function out(d,l) return {{"_drift", {{"driftwood",d:image()}}},{"_log", {{"log",l:image()}}}} end
local function T(c,pts,rm,seed,o) o=o or {} o.seed=seed o.grain=o.grain or 5 return c:tube(pts,rm,o) end

L.run{asset="wood", scale=2, cell_w=330, cell_h=130, surv=true,
 now=function() return {L.load("art/wood/driftwood_1.png"),L.load("art/wood/fallen_log_1.png")} end,
 options={
 function() -- antler branch / broken jagged end
  local d,l=L.canvas(DW,DH),L.canvas(LW,LH)
  T(d,{{5,24,3.4},{17,21,4},{29,20,3},{43,23,1}},B,1)
  T(d,{{14,21,2.8},{13,13,2},{7,7,1.4},{5,2,0.6}},B,2) T(d,{{12,12,1.4},{17,7,1},{18,3,0.5}},B,3)
  T(d,{{27,19,2.6},{32,11,1.8},{39,8,1},{44,3,0.5}},B,4) T(d,{{32,11,1.2},{30,5,0.6}},B,5)
  d:crack({{9,23},{18,21},{25,20}},-1,false)
  T(l,{{8,19,8},{30,18,7.5},{52,20,7}},W,7,{rings=13,square=true})
  l:flat({{51,13},{62,11},{55,16},{65,18},{56,20},{61,27},{52,27}},R.pale,3)
  l:line(52,14,59,13,R.pale,5) l:line(52,18,62,18,R.pale,5) l:line(52,23,58,25,R.pale,2)
  l:cap(8,19,4,8)
  T(l,{{24,13,3},{21,5,2},{22,2,1.4}},W,9)
  l:moss{seed=3,amount=0.45,depth=4,x2=46,y2=18}
  l:foot(3,56,28,R.sand,2,2)
  return out(d,l)
 end,
 function() -- silver plank / split log
  local d,l=L.canvas(DW,DH),L.canvas(LW,LH)
  d:tube({{3,23,2},{10,20,4.5},{22,17,5.5},{34,17,4.5},{43,13,2}},B,{seed=5,square=true})
  d:flat({{38,13},{45,7},{42,13},{45,14},{40,18}},B,3) d:line(39,13,44,9,B,5)
  d:crack({{6,22},{13,19},{23,17},{31,18}},-1) d:crack({{12,23},{22,20},{33,20},{40,16}},-1,false)
  d:crack({{17,14},{25,13},{29,14}},-2,false)
  d:put(20,16,W,2) d:put(21,16,W,1) d:put(22,16,W,2) d:put(21,15,B,5) d:put(21,17,B,5)
  d:foot(3,30,27,R.sand,15,3)
  -- log split along its length: two halves opening
  T(l,{{6,13,6},{34,12,6},{60,17,5}},W,11,{square=true,rings=15})
  l:flat(L.jag({{9,8},{34,8},{59,13},{58,17},{34,13},{9,13}},0.6,5,4),R.pale,4)
  l:line(10,11,33,11,R.pale,3) l:line(33,11,56,15,R.pale,3) l:line(14,9,30,9,R.pale,5)
  T(l,{{13,23,4.6},{34,22,4.6},{56,25,3.5}},W,12,{square=true})
  l:flat({{14,19},{34,18},{55,22},{54,24},{34,21},{14,22}},R.pale,3)
  l:cap(7,13,3.5,6) l:cap(13,23,3,4.6)
  l:foot(3,62,28,R.sand,3,2)
  return out(d,l)
 end,
 function() -- root ball / mossy log with shelf mushrooms
  local d,l=L.canvas(DW,DH),L.canvas(LW,LH)
  T(d,{{40,23,2.5},{27,20,4},{16,17,6}},B,21)
  local rs={{{16,17,3},{9,8,2},{3,6,0.7}},{{16,17,3},{6,16,2},{1,21,0.7}},{{15,16,3},{15,6,1.8},{20,2,0.6}},{{15,19,3},{10,24,2},{4,27,0.8}},{{18,16,2.6},{26,8,1.6},{33,8,0.6}},{{17,20,2.6},{22,26,1.5},{30,27,0.6}},{{12,14,2},{5,11,1},{2,13,0.5}}}
  for i,p in ipairs(rs) do T(d,p,B,30+i) end
  d:add(15,17,-2) d:add(16,17,-3) d:add(16,18,-3) d:add(17,18,-2)
  T(l,{{8,18,8},{36,17,8.5},{58,19,7.5}},R.wood,41,{square=true})
  l:cap(58,19,4.5,7.5)
  l:moss{seed=12,amount=0.9,depth=8,size=5,x2=53}
  for i,m in ipairs{{20,21,5},{24,25,4},{38,19,5},{46,23,3}} do
   local x,y,w=m[1],m[2],m[3]
   l:flat({{x-w,y},{x-w+2,y-3},{x+w-2,y-3},{x+w,y}},R.ochre,4) l:line(x-w+1,y,x+w-2,y,R.cream,4) l:line(x-w+2,y+1,x+w-3,y+1,R.wood,1) l:line(x-2,y-3,x+1,y-3,R.ochre,5)
  end
  l:foot(2,62,28,R.earth or R.mud,4,2)
  return out(d,l)
 end,
 function() -- half buried / half sunk with ferns
  local d,l=L.canvas(DW,DH),L.canvas(LW,LH)
  T(d,{{8,28,5},{19,15,4},{33,13,3},{41,19,2},{45,27,1.4}},B,51)
  T(d,{{23,14,2},{27,5,1.3},{26,2,0.6}},B,52) T(d,{{35,13,1.4},{41,8,0.6}},B,53)
  d:poly(L.jag({{0,27},{4,21},{12,18},{21,22},{28,21},{36,23},{45,25},{45,28},{0,28}},0.8,7,4),function(x,y) local n=L.noise(x,y,4,8) return R.sand,(y<=21 and 5) or (n<0.3 and 3) or 4 end,true)
  for x=1,44,3 do d:put(x+(x%2),25+(x%3),R.sand,2,true) end
  T(l,{{4,27,5},{20,19,7},{42,17,7.5},{58,15,6.5}},W,61,{rings=14})
  l:cap(58,15,4,6.5)
  l:foot(1,34,28,R.mud,11,8) l:foot(30,64,28,R.mud,12,3)
  local rn=L.rng(4)
  for _,f in ipairs{{8,24},{14,27},{46,27},{60,27}} do
   for i=1,6 do local a=-math.pi+ (i-0.5)/6*math.pi + rn(-.2,.2)
    l:frond({f[1],f[2]},{f[1]+math.cos(a)*7,f[2]+math.sin(a)*11},{f[1]+math.cos(a)*11,f[2]+math.sin(a)*7+4},{n=14,len=3.5,ramp=R.moss,seed=i,spine=4,shift=0,every=2})
   end
  end
  return out(d,l)
 end,
 function() -- rope and net / cut by axe, stump end
  local d,l=L.canvas(DW,DH),L.canvas(LW,LH)
  T(d,{{4,19,4.5},{22,16,5},{42,19,4}},B,71,{square=true}) d:cap(4,19,2.5,4.5,{ramp=R.bleach}) d:cap(42,19,2.5,4,{ramp=R.bleach})
  -- torn net: diamonds, ragged lower edge
  for y=11,26 do for x=22,37 do
   if ((x+y)%5==0 or (x-y)%5==0) and y < 20+L.noise(x,0,3,4)*7 and x>23+L.noise(0,y,3,5)*3 then d:put(x,y,R.olive,(y<15) and 4 or 2,true) end
  end end
  d:line(23,12,37,13,R.rope,3,true)
  -- rope coil
  for _,x in ipairs{10,13,16} do d:line(x+2,11,x,23,R.rope,4) d:line(x+3,12,x+1,23,R.rope,2) end
  d:path({{11,23},{8,26},{13,27},{20,26}},R.rope,4,true)
  d:put(38,26,R.wood,4) d:put(39,26,R.wood,2) d:put(38,25,R.wood,5)
  T(l,{{10,17,7.5},{52,18,7.5}},W,81,{square=true})
  l:cap(52,18,5,8)
  l:flat({{4,12},{10,9},{13,17},{10,25},{4,22},{8,17}},R.pale,4)
  l:line(5,13,10,11,R.pale,5) l:line(8,17,12,17,R.pale,2) l:line(5,22,10,24,R.pale,3)
  l:crack({{26,11},{29,15},{27,19}},-2)
  -- axe bite
  l:flat({{34,10},{42,10},{38,16}},R.pale,4) l:line(34,10,38,16,R.pale,2)
  for _,p in ipairs{{56,27},{59,26},{61,28},{3,28},{47,28},{6,27}} do l:put(p[1],p[2],R.pale,4) l:put(p[1]+1,p[2],R.pale,3) end
  l:moss{seed=31,amount=0.35,depth=3,x1=14,x2=30}
  return out(d,l)
 end,
 function() -- worm eaten / hollow
  local d,l=L.canvas(DW,DH),L.canvas(LW,LH)
  T(d,{{5,20,6},{18,17,5},{30,19,6},{42,17,3.5}},R.dead,91,{rings=9})
  T(d,{{30,17,2.5},{35,8,1.8},{34,4,1}},R.dead,92)
  d:cap(5,20,3,6)
  local rn=L.rng(9)
  for i=1,24 do local x,y=math.floor(rn(7,40)),math.floor(rn(13,23))
   if d:get(x,y) and d:get(x,y+1) then d:put(x,y,W,1) d:add(x,y+1,1) if rn()<0.45 and d:get(x+1,y) then d:put(x+1,y,W,1) d:add(x+1,y+1,1) end end
  end
  d:line(12,18,19,16,W,2) d:line(24,21,31,22,W,2)
  T(l,{{12,17,11},{54,19,10}},W,95,{square=true,rings=17})
  -- the dark inside, with daylight coming through the far end
  l:cap(12,17,7,11,{hollow=true})
  for y=12,22 do for x=8,17 do if ((x-13.5)/2.6)^2+((y-16)/3.5)^2<1 then l:put(x,y,R.sand,3,true) end end end
  l:flat({{34,9},{44,9},{46,13},{40,15},{35,13}},W,1) l:line(35,13,40,15,R.pale,4) l:line(40,15,46,13,R.pale,3)
  l:cap(54,19,3,10,{ramp=R.wood})
  l:moss{seed=41,amount=0.55,depth=4,x1=18}
  l:foot(3,62,29,R.sand,6,2)
  return out(d,l)
 end,
}}
