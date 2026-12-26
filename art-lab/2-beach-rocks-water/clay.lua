dofile("D:/Monkey Island/art-lab/2-beach-rocks-water/lib.lua")
local W1,H1,W2,H2=64,42,70,42
local function out(a,b) return {{"_bank", {{"clay",a:image()}}},{"_wallow", {{"wallow",b:image()}}}} end
local function ell(cx,cy,rx,ry,seed,n,wob)
 local rn=L.rng(seed) local p={}
 n=n or 14
 for i=0,n-1 do local a=i/n*math.pi*2 local k=rn(1-(wob or .18),1.08) p[#p+1]={cx+math.cos(a)*rx*k, cy+math.sin(a)*ry*k} end
 return p
end
local function ground(c,poly,rm,seed,base,soft)
 return c:poly(L.jag(poly,1,seed,3),function(x,y) local n=L.noise(x,y,4,seed) local t=base or 3 if n<0.3 then t=t-1 elseif n>0.72 then t=t+1 end return rm,t end,soft~=false)
end
-- a dug bank: turf hanging over an eroded cut face, gullies, both ends sloping down into the ground
local function bank(c,top,face,rm,seed,o)
 o=o or {}
 local minx,maxx,miny,maxy=999,-999,999,-999
 for _,p in ipairs(face) do minx=math.min(minx,p[1]) maxx=math.max(maxx,p[1]) miny=math.min(miny,p[2]) maxy=math.max(maxy,p[2]) end
 local rn=L.rng(seed+9)
 local faceid=c:poly(L.jag(face,1,seed,3),function(x,y)
  local t=3
  local u=(x-minx)/(maxx-minx)
  if u<0.28 then t=4 elseif u>0.76 then t=2 end
  local groove=L.noise(x*2.2,y*0.35,5,seed+2)
  if groove<0.3 then t=t-1 elseif groove>0.75 then t=t+1 end
  if y>maxy-6 then t=t-1 end
  local m=rm
  if o.bands then
   local v=(y+L.noise(x,0,9,seed)*4)
   for _,b in ipairs(o.bands) do if v>=b[1] and v<b[2] then m=b[3] end end
  end
  return m,t
 end)
 local topid=ground(c,top,o.top or R.olive,seed+4,o.top and 4 or 3,false)
 local function isface(x,y) local p=c:get(x,y) return p and p.id==faceid and p end
 local function istop(x,y) local p=c:get(x,y) return p and p.id==topid and p end
 local lips={}
 for x=0,c.w-1 do for y=1,c.h-1 do if isface(x,y) and istop(x,y-1) then lips[#lips+1]={x,y} break end end end
 -- rain gullies: a dark crease, lit on its right wall, opening out lower down
 local x=minx+rn(5,8)
 while x<maxx-5 do
  local y0=miny
  for _,l in ipairs(lips) do if l[1]==math.floor(x) then y0=l[2] end end
  local len=rn(9,22) local gx=x
  for i=0,len do
   local y=math.floor(y0+i)
   if rn()<0.22 then gx=gx+(rn()<0.5 and -1 or 1) end
   local w=(i>len*0.55) and 1 or 0
   for k=0,w do local p=isface(math.floor(gx)+k,y) if p then p.t=1 end end
   local q=isface(math.floor(gx)+w+1,y) if q then q.t=math.min(#q.r,q.t+1) end
   local q2=isface(math.floor(gx)-1,y) if q2 then q2.t=math.max(1,q2.t-1) end
  end
  x=x+rn(8,12)
 end
 -- the lip: shadow under it, then a ragged fringe hanging over
 local tm=o.top or R.olive
 for _,l in ipairs(lips) do
  local x,y=l[1],l[2]
  local hang=math.floor(L.noise(x,0,3,seed+6)*4+rn(-0.6,0.6))
  for i=0,hang-1 do c:put(x,y+i,tm,(i==hang-1) and 2 or 3,true,topid) end
  for i=0,1 do local p=isface(x,y+math.max(0,hang)+i) if p then p.t=1 end end
 end
 -- slope both ends away
 for y=0,c.h-1 do for x=0,c.w-1 do
  local d=math.min(x-minx,maxx-x)
  if y<maxy-7-d*2.3-L.noise(x,y,3,seed+8)*3 then c:del(x,y) end
 end end
 if not o.top then for i=1,6 do local p=lips[rn(3,#lips-3)//1] if p then c:tuft(p[1],p[2]-rn(1,4),seed+i,R.olive,rn(4,6)//1) end end end
end
local function chunks(c,list,rm) for i,p in ipairs(list) do c:rock(ell(p[1],p[2],p[3],p[3]*0.75,90+i,7,.3),{seed=90+i,ramp=rm,facets=1,jag=0.5}) end end
local function hoof(c,x,y) c:put(x,y,R.mud,1,true) c:put(x+2,y,R.mud,1,true) c:put(x,y+1,R.mud,2,true) c:put(x+2,y+1,R.mud,2,true) c:put(x,y+2,R.mud,5,true) c:put(x+2,y+2,R.mud,5,true) end
local function mudwater(c,poly,seed) c:water(poly,{seed=seed,ramp=R.mud,tones={5,4,3,3},ripples=3,sparkle=0,step=2}) local n=0 end
local function glint(c,list) for _,p in ipairs(list) do c:put(p[1],p[2],R.sea,5,true) c:put(p[1]+1,p[2],R.sea,5,true) c:put(p[1]+2,p[2],R.sea,4,true) end end

L.run{asset="clay", scale=2, cell_w=380, cell_h=130, noshadow=true, surv=true,
 now=function() return {L.load("art/spots/clay_bank.png"),L.load("art/spots/mud_wallow.png")} end,
 options={
 function() -- clean cut with layers / round wallow with hoof prints
  local a,b=L.canvas(W1,H1),L.canvas(W2,H2)
  bank(a,{{5,14},{14,5},{31,3},{48,5},{58,13},{45,17},{32,15},{17,17}},{{5,14},{17,17},{32,15},{45,17},{58,13},{59,35},{4,35}},R.clay,11,{top=R.sand,bands={{21,23,R.pclay},{29,30,R.pclay}}})
  chunks(a,{{8,37,5},{15,39,3},{23,38,3},{40,39,2},{49,37,5},{56,39,3}},R.clay)
  a:tuft(10,9,1,R.olive,6) a:tuft(50,8,3,R.olive,7)
  ground(b,ell(35,22,32,18,12,18,.14),R.mud,13,4)
  ground(b,ell(35,23,25,13,14,16,.14),R.mud,15,2)
  mudwater(b,ell(40,27,10,4.5,16),3)
  for _,p in ipairs{{10,22},{15,17},{21,13},{17,28},{24,24},{30,19},{52,16},{58,23},{47,35},{27,34},{33,31}} do hoof(b,p[1],p[2]) end
  glint(b,{{37,25},{42,28}})
  return out(a,b)
 end,
 function() -- slumped red bank / long body-shaped hollow
  local a,b=L.canvas(W1,H1),L.canvas(W2,H2)
  bank(a,{{9,13},{18,4},{36,6},{52,10},{46,17},{36,12},{30,22},{20,14}},{{9,13},{20,14},{30,22},{36,12},{46,17},{52,10},{57,30},{8,30}},R.clay,21)
  ground(a,{{2,40},{8,29},{20,26},{27,19},{36,22},{40,30},{53,28},{62,40},{34,41}},R.clay,23,4,false)
  chunks(a,{{14,35,5},{31,29,6},{45,36,4},{55,39,3},{25,38,3}},R.clay)
  a:crack({{22,30},{27,35},{25,39}}) a:crack({{40,31},{38,37}}) a:tuft(16,8,2,R.olive,6) a:tuft(46,11,4,R.olive,5)
  ground(b,{{3,26},{10,13},{26,9},{40,13},{55,8},{66,15},{67,28},{52,36},{36,33},{18,39},{6,35}},R.mud,25,4)
  ground(b,{{9,26},{15,18},{28,16},{40,20},{52,15},{60,19},{60,26},{50,31},{36,27},{20,33},{11,31}},R.mud,27,2)
  ground(b,{{16,25},{26,20},{38,24},{34,27},{22,28}},R.mud,29,1)
  for i=0,5 do b:path({{14+i*7,31-i*2},{18+i*7,27-i*2},{20+i*7,21-i}},R.mud,(i%2==0) and 1 or 5,true) end
  glint(b,{{47,23},{23,26}})
  b:tuft(6,15,5,R.olive,7) b:tuft(62,35,6,R.olive,7)
  return out(a,b)
 end,
 function() -- finger marks and dug holes / standing water
  local a,b=L.canvas(W1,H1),L.canvas(W2,H2)
  bank(a,{{4,15},{12,7},{27,3},{45,6},{60,16},{44,18},{24,16}},{{4,15},{24,16},{44,18},{60,16},{58,36},{6,37}},R.ochre,31)
  local function hole(x,y,rx,ry) a:poly(ell(x,y,rx,ry,x,10),function(px,py) return R.clay,(py<y) and 1 or 2 end) for i=-2,2 do a:put(x+i*2,math.floor(y+ry+1),R.ochre,5) end end
  hole(17,27,6,5) hole(41,25,7,5.5) hole(30,33,3.5,2.5)
  -- claw of four fingers dragged down the face, twice
  for _,g in ipairs{{26,19},{49,23}} do for i=0,3 do
   local x,y=g[1]+i*3,g[2]+((i==0 or i==3) and 2 or 0)
   a:path({{x,y},{x+1,y+4},{x+3,y+8+(i%2)}},R.clay,3,false) a:add(x+1,y,1) a:put(x+3,y+10+(i%2),R.ochre,5)
  end end
  chunks(a,{{9,38,4},{17,39,2},{46,38,6},{55,37,3}},R.ochre)
  -- a digging stick left behind
  a:tube({{33,40,1.3},{48,30,1.1}},R.bleach,{seed=2})
  ground(b,ell(35,22,33,19,33,18,.2),R.mud,35,3)
  b:water(ell(34,22,23,12,36,16,.22),{seed=5,ramp=R.wetsand,tones={5,4,3,3,2,2},ripples=9,sparkle=0,step=2.2})
  glint(b,{{22,17},{40,20},{30,27},{46,25}})
  b:rock(ell(50,27,5,3.5,37,7,.3),{seed=37,ramp=R.mud,facets=1})
  b:rock(ell(19,25,4,2.5,38,7,.3),{seed=38,ramp=R.mud,facets=1})
  hoof(b,9,30) hoof(b,61,14) hoof(b,57,33)
  b:tuft(8,10,7,R.olive,8) b:tuft(14,8,8,R.olive,6) b:tuft(62,37,9,R.olive,7)
  return out(a,b)
 end,
 function() -- under hanging roots / broken reeds
  local a,b=L.canvas(W1,H1),L.canvas(W2,H2)
  bank(a,{{3,15},{11,6},{30,3},{52,6},{61,15},{46,13},{20,14}},{{3,15},{20,14},{46,13},{61,15},{58,37},{46,36},{38,30},{24,31},{16,37},{5,36}},R.clay,41,{top=R.moss})
  local function root(pts,s) a:tube(pts,R.wood,{seed=s,grain=3}) end
  root({{9,8,2.4},{8,18,1.6},{12,28,1},{10,38,0.6}},1) root({{22,7,2},{24,16,1.4},{20,22,0.7}},2)
  root({{36,6,2.6},{33,15,1.8},{37,24,1},{35,29,0.5}},3) root({{50,8,2.4},{54,20,1.6},{51,30,0.9},{56,39,0.5}},4) root({{36,12,1.2},{44,18,0.8},{45,27,0.4}},5)
  a:tuft(14,8,3,R.moss,8) a:tuft(30,6,5,R.moss,6) a:tuft(45,8,7,R.moss,8)
  chunks(a,{{26,38,4},{40,39,3}},R.clay)
  ground(b,ell(35,24,31,16,43,18,.2),R.mud,45,3)
  ground(b,ell(36,26,22,10,46,14,.2),R.mud,47,2)
  mudwater(b,ell(31,28,12,4.5,48),7) glint(b,{{27,27},{34,30}})
  local rn=L.rng(6)
  local function reed(x,y,dx,dy) b:line(x,y,x+dx,y+dy,R.dead,4) b:line(x,y+1,x+dx,y+dy+1,R.dead,2) end
  for _,p in ipairs{{6,18},{9,16},{12,19},{15,14},{54,12},{58,14},{62,17},{65,22},{51,15}} do
   local h=rn(7,14) b:line(p[1],p[2],p[1]+rn(-2,2),p[2]-h,R.olive,(rn()<0.5) and 4 or 3) b:line(p[1]+1,p[2],p[1]+1,p[2]-h*0.6,R.olive,2)
  end
  reed(12,13,16,6) reed(16,20,19,9) reed(58,16,-18,11) reed(63,25,-14,9) reed(20,38,17,-4) reed(44,37,15,-7) reed(30,14,13,3)
  return out(a,b)
 end,
 function() -- wet shining bank at water / dry cracked wallow
  local a,b=L.canvas(W1,H1),L.canvas(W2,H2)
  a:water(ell(32,34,31,8,52,16,.12),{seed=9,ripples=6,sparkle=2,step=2})
  bank(a,{{6,16},{14,7},{30,4},{50,7},{58,17},{40,19},{22,18}},{{6,16},{22,18},{40,19},{58,17},{55,31},{44,34},{30,30},{17,34},{9,31}},R.pclay,53,{top=R.wetsand})
  for _,p in ipairs{{12,21},{13,22},{13,23},{26,22},{26,23},{27,24},{27,25},{43,23},{43,24},{50,21},{34,26},{34,27}} do a:put(p[1],p[2],R.cream,5) end
  a:line(9,31,17,34,R.pclay,5) a:line(30,30,44,34,R.pclay,5)
  a:leaf(48,37,0.3,8,2.4,R.moss,{tone=3}) a:tuft(12,9,4,R.olive,6)
  ground(b,ell(35,22,32,18,55,18,.16),R.wetsand,56,4)
  ground(b,ell(35,23,24,12,57,16,.16),R.wetsand,58,3,false)
  for _,k in ipairs{{{14,22},{22,20},{26,14},{34,12}},{{22,20},{25,27},{19,32}},{{25,27},{35,26},{39,34}},{{35,26},{37,18},{34,12}},{{37,18},{47,19},{53,14}},{{47,19},{46,27},{56,29}},{{46,27},{39,34}},{{12,28},{19,32}},{{26,14},{19,11}},{{47,19},{58,22}}} do
   b:crack(k,-3)
  end
  for _,p in ipairs{{8,18},{61,26}} do hoof(b,p[1],p[2]) end
  b:path({{44,8},{52,5},{58,9}},R.bleach,5,true) b:path({{45,10},{52,7}},R.bleach,3,true)
  b:tuft(6,30,3,R.dead,8) b:tuft(60,37,5,R.dead,7)
  return out(a,b)
 end,
 function() -- pale and red bands / against a rubbed tree root
  local a,b=L.canvas(W1,H1),L.canvas(W2,H2)
  bank(a,{{10,9},{20,3},{38,4},{50,9},{38,11},{22,11}},{{10,9},{22,11},{38,11},{50,9},{52,19},{60,21},{62,37},{2,38},{4,23},{11,20}},R.clay,61,{top=R.sand,bands={{15,19,R.pclay},{19,23,R.ochre},{27,31,R.pclay},{33,36,R.ochre}}})
  a:crack({{30,12},{33,22},{29,30},{32,37}},-2) a:line(4,23,11,20,R.pclay,5) a:line(52,19,60,21,R.pclay,5)
  chunks(a,{{9,39,4},{22,39,3},{51,39,5}},R.pclay)
  a:tuft(16,6,4,R.olive,6)
  ground(b,ell(36,27,32,14,63,18,.18),R.mud,64,3)
  ground(b,ell(34,29,23,9,65,14,.18),R.mud,66,2)
  mudwater(b,ell(30,31,10,4,67),11) glint(b,{{27,30}})
  b:tube({{56,0,8},{55,10,8},{53,19,10}},R.wood,{seed=8,grain=3,square=true})
  b:tube({{52,17,5},{38,18,4},{24,16,2.6},{10,21,1.4},{4,28,0.8}},R.wood,{seed=9,grain=4})
  b:tube({{56,19,4},{63,25,2.6},{66,34,1}},R.wood,{seed=10,grain=4})
  -- rubbed bare and smeared with mud
  for y=4,18 do for x=47,54 do if L.noise(x,y,3,4)<0.6 then b:put(x,y,R.pale,(x<50) and 4 or 3) end end end
  for y=13,21 do for x=47,62 do if L.noise(x,y,3,6)<0.45 then b:put(x,y,R.mud,4) end end end
  hoof(b,14,30) hoof(b,44,33) hoof(b,20,36)
  b:moss{seed=9,amount=0.35,depth=3,y2=14}
  return out(a,b)
 end,
}}
