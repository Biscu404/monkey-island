dofile("D:/Monkey Island/art-lab/2-beach-rocks-water/lib.lua")
local W,H=62,48
local function one(c) return {{"", {{"boulder", c:image()}}}} end

L.run{asset="boulder", scale=2, cell_w=220, cell_h=130, surv=true,
 now=function() return {L.load("art/rocks/rock_group_1.png")} end,
 options={
 function() -- split block
  local c=L.canvas(W,H)
  c:rock({{5,44},{4,27},{9,13},{19,6},{29,8},{27,19},{31,28},{27,45}},{seed=11,ramp=R.warm,facets=2,jag=1})
  c:rock({{33,45},{36,30},{33,20},{37,9},{47,10},{55,19},{57,34},{53,44}},{seed=23,ramp=R.warm,facets=2,jag=1})
  c:crack({{12,17},{15,24},{13,30}}) c:crack({{45,22},{49,27},{48,34}})
  c:rock({{27,45},{29,38},{33,37},{36,44}},{seed=31,ramp=R.warm,facets=1})
  c:moss{seed=3,amount=0.55,depth=5,x2=29}
  c:foot(2,58,46,R.sand,4,3)
  c:tuft(8,45,2,R.olive,7) c:tuft(54,45,6,R.olive,5)
  return one(c)
 end,
 function() -- slabs leaning on each other
  local c=L.canvas(W,H)
  local function slab(top,front,seed)
   c:flat(L.jag(front,0.8,seed+1,4),R.warm,2)
   c:poly(L.jag(top,0.8,seed,4),function(x,y) local n=L.noise(x,y,6,seed) return R.warm, (n>0.66 and 5) or (n<0.28 and 3) or 4 end)
  end
  slab({{27,5},{51,13},{58,30},{36,22}},{{36,22},{58,30},{57,40},{37,44},{30,30}},41)
  slab({{9,18},{34,5},{39,11},{15,29}},{{15,29},{39,11},{45,30},{30,45},{17,44}},51)
  slab({{3,35},{22,28},{34,35},{13,41}},{{3,35},{13,41},{34,35},{33,43},{13,46},{4,43}},61)
  c:crack({{20,34},{37,19}},-1) c:crack({{19,39},{41,24}},-1) c:crack({{6,40},{13,43},{30,39}},-1)
  c:crack({{40,30},{55,34}},-1) c:crack({{40,36},{55,39}},-1) c:crack({{24,16},{27,20},{24,23}})
  c:moss{seed=9,amount=0.45,depth=4,size=3}
  c:foot(2,58,46,R.sand,14,3)
  c:tuft(47,45,8,R.olive,7)
  return one(c)
 end,
 function() -- sea worn
  local c=L.canvas(W,H)
  c:rock({{6,42},{4,33},{8,22},{16,13},{27,9},{40,11},{50,18},{56,29},{55,40},{47,45},{20,46}},{seed=71,ramp=R.stone,facets=4,jag=1.4})
  c:rock({{42,46},{44,36},{52,34},{58,41},{55,46}},{seed=73,ramp=R.stone,facets=1})
  -- pits
  local r=L.rng(5)
  for i=1,15 do
   local x,y=math.floor(r(10,48)),math.floor(r(16,33))
   local big=r()<0.4
   c:add(x,y,-2) c:add(x+1,y,-2) c:add(x+1,y+1,1) c:add(x,y+1,1)
   if big then c:add(x-1,y,-2) c:add(x,y-1,-2) c:add(x+1,y-1,-1) end
  end
  -- salt line and barnacles
  for x=4,58 do
   local y=34+math.floor(L.noise(x,0,6,2)*3)
   if c:get(x,y) then c:put(x,y,R.coral,math.max(1,c:get(x,y).t-1),false,c:get(x,y).id) if L.hash(x,1,3)<0.45 then c:del(x,-1) c:add(x,y,-1) end end
   for d=1,12 do local p=c:get(x,y+d) if p then p.t=math.max(1,p.t-1) end if d>1 then break end end
  end
  for _,b in ipairs{{12,39},{15,41},{19,38},{34,42},{37,40},{46,39}} do
   c:put(b[1],b[2],R.coral,4) c:put(b[1]+1,b[2],R.coral,3) c:put(b[1],b[2]+1,R.coral,2) c:put(b[1]+1,b[2]+1,R.coral,1) c:put(b[1],b[2]-1,R.coral,5)
  end
  c:foot(2,59,46,R.sand,24,3)
  return one(c)
 end,
 function() -- volcanic columns
  local c=L.canvas(W,H)
  local function col(x,w,top,seed,tilt)
   local r=L.rng(seed)
   local tl,tr=top+r(0,3), top+r(1,5)
   c:poly({{x+tilt,tl},{x+w*0.55+tilt,tl+2},{x+w*0.55,46},{x,46}},function(px,py) return R.volc, (L.noise(px,py,3,seed)<0.3) and 3 or 4 end)
   c:poly({{x+w*0.55+tilt,tl+2},{x+w+tilt,tr},{x+w,46},{x+w*0.55,46}},function(px,py) return R.volc, (L.noise(px,py,3,seed+1)<0.3) and 1 or 2 end)
   c:flat({{x+tilt,tl},{x+w*0.25+tilt,tl-r(3,7)},{x+w*0.45+tilt,tl-1},{x+w*0.7+tilt,tr-r(2,6)},{x+w+tilt,tr},{x+w*0.55+tilt,tl+2}},R.volc,5)
   for k=1,2 do local y=math.floor(r(top+7,40)) c:crack({{x+1,y},{x+w*0.55,y+2},{x+w-1,y}},-1) end
  end
  col(16,11,6,3,1) col(29,10,11,4,2) col(5,10,21,5,-2) col(41,11,19,6,3)
  col(12,9,31,7,-1) col(23,10,27,8,0) col(36,9,33,9,1) col(49,8,36,10,2)
  c:moss{seed=21,amount=0.3,depth=3,size=3,ramp=R.olive}
  c:foot(2,59,46,R.sand,34,3)
  return one(c)
 end,
 function() -- overgrown
  local c=L.canvas(W,H)
  c:rock({{6,44},{5,31},{11,18},{22,10},{36,9},{47,16},{53,27},{55,44}},{seed=91,ramp=R.stone,facets=3,jag=2.4})
  c:rock({{44,46},{46,33},{53,30},{59,37},{58,46}},{seed=97,ramp=R.stone,facets=1})
  c:moss{seed=2,amount=0.9,depth=16,size=7,base=0.15}
  c:vine({{36,10},{33,20},{26,26},{24,36},{18,44}},4)
  c:vine({{40,13},{44,24},{42,33},{46,41}},8)
  c:vine({{12,20},{9,30},{11,38}},12)
  local r=L.rng(6)
  for i=1,7 do c:leaf(r(6,20),r(40,45),r(-2.8,-0.4),r(5,9),2.2,R.leaf,{tone=3,soft=true}) end
  for i=1,4 do c:leaf(r(48,54),r(42,46),r(-2.6,-0.5),r(5,8),2,R.leaf,{tone=3,soft=true}) end
  c:foot(2,59,46,R.moss,44,3)
  return one(c)
 end,
 function() -- balanced
  local c=L.canvas(W,H)
  c:rock({{8,45},{9,35},{16,31},{23,34},{25,45}},{seed=101,ramp=R.warm,facets=1,jag=1})
  c:rock({{36,45},{37,33},{44,29},{52,34},{54,45}},{seed=107,ramp=R.warm,facets=2,jag=1})
  c:rock({{6,25},{10,13},{22,5},{37,4},{50,10},{56,21},{47,30},{30,33},{15,31}},{seed=113,ramp=R.warm,facets=3,jag=1.3})
  c:crack({{28,8},{31,14},{29,19},{33,26}})
  c:moss{seed=15,amount=0.6,depth=5,y2=14}
  c:vine({{14,14},{11,24},{13,33},{10,42}},3)
  c:foot(3,58,46,R.sand,54,3)
  c:tuft(28,45,3,R.olive,6) c:tuft(33,45,9,R.olive,5)
  return one(c)
 end,
}}
