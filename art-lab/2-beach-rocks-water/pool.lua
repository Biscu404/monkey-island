dofile("D:/Monkey Island/art-lab/2-beach-rocks-water/lib.lua")
local W,H=54,36
local function one(c) return {{"", {{"pool", c:image()}}}} end
local function ell(cx,cy,rx,ry,seed,n,wob)
 local rn=L.rng(seed) local p={}
 n=n or 12
 for i=0,n-1 do local a=i/n*math.pi*2 local k=rn(1-(wob or .18),1.08) p[#p+1]={cx+math.cos(a)*rx*k, cy+math.sin(a)*ry*k} end
 return p
end
local function water(c,poly,seed,o) o=o or {} o.seed=seed o.step=o.step or 1.8 o.ripples=o.ripples or 3 o.sparkle=o.sparkle or 1 o.tones=o.tones or {4,3,3,2} c:water(poly,o) end

L.run{asset="pool", scale=2, cell_w=220, cell_h=110, surv=true, noshadow=true,
 now=function() return {L.load("art/spots/water_pool.png")} end,
 options={
 function() -- hollow of one flat rock
  local c=L.canvas(W,H)
  c:flat(L.jag({{3,18},{12,26},{32,30},{49,22},{49,27},{34,35},{12,32},{3,24}},0.8,3,4),R.warm,2)
  c:poly(L.jag({{3,18},{9,8},{26,4},{42,8},{50,17},{49,22},{32,30},{12,26}},1,4,4),function(x,y) local n=L.noise(x,y,6,5) return R.warm,(n<0.3 and 3) or (n>0.7 and 5) or 4 end)
  c:flat(ell(27,17,15,8,6),R.warm,2)
  water(c,ell(27,18,13,6.5,7),3)
  c:crack({{6,19},{11,20},{14,24}}) c:crack({{42,12},{45,17},{41,20}})
  c:crack({{17,28},{19,32}},-1,false) c:crack({{37,28},{38,32}},-1,false)
  c:moss{seed=4,amount=0.4,depth=3,size=3}
  c:foot(2,50,35,R.sand,5,2)
  return one(c)
 end,
 function() -- puddle in packed, cracked earth
  local c=L.canvas(W,H)
  c:poly(L.jag(ell(27,20,25,14,11,16,.3),1.4,12,3),function(x,y) local n=L.noise(x,y,5,13) return R.wetsand,(n<0.3 and 3) or (n>0.7 and 5) or 4 end,true)
  c:flat(ell(27,21,17,8.5,14,13,.35),R.wetsand,2,true)
  water(c,ell(26,22,14,6.5,15,12,.35),5,{tones={4,3,3},sparkle=1,ripples=2})
  for _,k in ipairs{{{4,18},{9,17},{11,13},{16,12}},{{9,17},{9,24},{5,27}},{{40,12},{42,17},{49,19}},{{42,17},{40,21}},{{14,32},{19,29},{27,31}},{{38,30},{42,26},{48,27}},{{24,7},{27,11},{35,10}},{{27,11},{26,13}}} do c:crack(k,-2) end
  for _,p in ipairs{{7,12},{46,24},{33,32}} do c:put(p[1],p[2],R.stone,4) c:put(p[1]+1,p[2],R.stone,3) c:put(p[1],p[2]+1,R.stone,2) c:put(p[1]+1,p[2]+1,R.stone,1) end
  c:leaf(34,22,0.4,6,2,R.dead,{tone=4})
  return one(c)
 end,
 function() -- giant fallen leaf holding water
  local c=L.canvas(W,H)
  local rim={{2,24},{7,14},{17,8},{30,7},{40,10},{52,6},{47,17},{48,24},{38,31},{23,33},{10,30}}
  c:poly(L.jag(rim,0.8,21,4),function(x,y) return R.leaf,(y<17) and 3 or 4 end)
  c:flat(ell(26,20,18,9,22),R.leaf,2)
  water(c,ell(26,21,14,6.5,23),7,{tones={4,3,3,3}})
  local mid={{2,24},{12,23},{26,21},{40,14},{52,6}}
  c:path({{2,24},{10,23}},R.leaf,5,true) c:path({{41,14},{52,6}},R.leaf,5,true)
  for _,v in ipairs{{{9,23},{8,16}},{{14,23},{16,11}},{{42,13},{32,8}},{{45,11},{46,20}},{{40,15},{42,27}},{{10,24},{15,30}}} do c:path(v,R.leaf,5,true) end
  for _,v in ipairs{{{20,28},{24,32}},{{33,27},{37,30}}} do c:path(v,R.leaf,3,true) end
  -- torn edge and dry spots
  for _,p in ipairs{{8,28},{9,29},{44,23},{45,22},{46,23},{33,9},{34,9},{12,13}} do c:put(p[1],p[2],R.dead,4) end
  c:tube({{2,24,1.4},{0,29,1}},R.olive,{seed=2})
  return one(c)
 end,
 function() -- hollow stump full of water
  local c=L.canvas(W,H)
  c:tube({{27,15,15},{27,27,15}},R.wood,{seed=31,square=true})
  for x=13,41,4 do c:crack({{x,19},{x+1,26},{x,31}},-1,false) end
  for _,r in ipairs{{{15,26,3},{8,31,2},{3,34,0.7}},{{38,27,3},{45,30,2},{52,32,0.7}},{{24,30,3},{22,35,1}},{{33,30,2.6},{37,35,1}}} do c:tube(r,R.wood,{seed=33}) end
  c:flat(ell(27,13,15.5,8,32,16,.1),R.pale,4)
  c:flat(ell(27,13,12,6,34,14,.12),R.wood,1)
  water(c,ell(27,15,11,4.6,35),9,{tones={3,2,2,1}})
  c:flat({{39,11},{42,3},{43,12}},R.wood,3) c:flat({{13,12},{15,7},{18,9}},R.wood,4)
  c:moss{seed=6,amount=0.7,depth=5,size=4,x2=22,y1=14}
  c:leaf(40,24,0.7,7,2.4,R.moss,{tone=3}) c:tuft(9,34,3,R.moss,6)
  return one(c)
 end,
 function() -- bent aircraft metal holding rain
  local c=L.canvas(W,H)
  c:flat({{3,17},{10,25},{34,31},{51,22},{50,27},{35,35},{10,30},{3,22}},R.steel,2)
  c:poly({{3,17},{8,10},{21,8},{24,4},{45,6},{52,13},{51,22},{34,31},{10,25}},function(x,y) local n=L.noise(x,y,7,41) return R.cream,(n<0.3 and 3) or 4 end)
  c:flat(ell(28,17,17,8,42,12,.15),R.steel,2)
  water(c,ell(28,19,14,6,43),11,{tones={4,3,3,2},sparkle=2})
  c:line(4,16,8,10,R.cream,5) c:line(24,4,45,6,R.cream,5) c:line(10,25,34,31,R.cream,5)
  for i=0,6 do c:put(8+i*6,(i<3) and (11-i) or (6+i//2),R.steel,1) end
  c:flat({{39,7},{45,8},{49,13},{43,12}},R.red,4) c:flat({{7,19},{11,23},{9,24},{5,20}},R.red,3)
  for _,p in ipairs{{11,12},{12,12},{12,13},{44,19},{45,19},{45,20},{46,18},{36,29},{35,29},{18,33}} do c:put(p[1],p[2],R.rust,3) end
  c:put(13,13,R.rust,4) c:put(43,20,R.rust,4)
  c:vine({{47,9},{50,18},{46,28},{40,33}},4)
  c:foot(2,40,35,R.sand,15,2)
  return one(c)
 end,
 function() -- rock pool with a pale salt rim
  local c=L.canvas(W,H)
  local function r(x,y,rx,ry,s) c:rock(ell(x,y,rx,ry,s,7,.3),{seed=s,ramp=R.volc,facets=1,jag=1}) end
  r(11,13,9,7,51) r(24,8,10,6,52) r(39,10,11,8,53) r(47,19,7,7,54) r(8,23,7,7,55)
  c:flat(ell(27,21,19,10,56,14),R.coral,4,true)
  c:flat(ell(27,21,16,8,57,14),R.coral,5,true)
  water(c,ell(27,22,14,6.5,58),13,{tones={5,4,3,2},sparkle=2})
  r(15,30,8,5,59) r(29,32,9,4,60) r(43,29,8,6,61)
  local rn=L.rng(4)
  for i=1,26 do local x,y=math.floor(rn(5,50)),math.floor(rn(8,33)) local p=c:get(x,y) if p and p.r==R.volc then c:put(x,y,R.coral,3,false,p.id) if i%2==0 then c:put(x+1,y,R.coral,2,false,p.id) end end end
  c:foot(3,50,35,R.sand,25,2)
  return one(c)
 end,
}}
