dofile("D:/Monkey Island/art-lab/2-beach-rocks-water/lib.lua")
local W,H=90,60
local function one(c) return {{"", {{"spring", c:image()}}}} end
local function ell(cx,cy,rx,ry,seed,n,wob)
 local rn=L.rng(seed) local p={}
 n=n or 14
 for i=0,n-1 do local a=i/n*math.pi*2 local k=rn(1-(wob or .18),1.08) p[#p+1]={cx+math.cos(a)*rx*k, cy+math.sin(a)*ry*k} end
 return p
end
local function ground(c,poly,rm,seed,base)
 c:poly(L.jag(poly,1,seed,4),function(x,y) local n=L.noise(x,y,5,seed) local t=base or 3 if n<0.3 then t=t-1 elseif n>0.72 then t=t+1 end return rm,t end,true)
end
local function rock(c,x,y,rx,ry,seed,rm,f) c:rock(ell(x,y,rx,ry,seed,8,.25),{seed=seed,ramp=rm or R.warm,facets=f or 1,jag=0.8}) end
local function ferns(c,x,y,seed,len,n)
 local rn=L.rng(seed)
 for i=1,(n or 5) do
  local a=-math.pi+(i-0.5)/(n or 5)*math.pi+rn(-.2,.2)
  c:frond({x,y},{x+math.cos(a)*len*0.7,y+math.sin(a)*len},{x+math.cos(a)*len*1.2,y+math.sin(a)*len*0.6+len*0.35},{n=18,len=4,ramp=R.moss,seed=seed+i,spine=5,every=2})
 end
end

L.run{asset="spring", scale=2, cell_w=300, cell_h=160, surv=true, noshadow=true,
 now=function() return {L.load("art/spots/spring.png")} end,
 options={
 function() -- crack in a rock face
  local c=L.canvas(W,H)
  c:rock({{8,40},{7,20},{16,7},{29,2},{43,5},{45,42},{24,44}},{seed=11,ramp=R.warm,facets=3,jag=1.6})
  c:rock({{45,42},{44,6},{57,3},{72,10},{80,25},{78,42},{62,45}},{seed=13,ramp=R.warm,facets=3,jag=1.6})
  c:flat({{42,8},{46,7},{45,19},{48,30},{46,42},{41,42},{43,28},{41,18}},R.warm,1)
  ground(c,ell(45,46,29,10,4),R.stone,5,2)
  c:water(ell(45,46,25,8,6),{seed=3,ripples=8,step=2})
  -- the fall
  for y=15,43 do local w=(y<30) and 1 or 2 for x=-w,w do local t=4 if x==-w then t=6 elseif (y+x*3)%7<3 then t=5 end c:put(44+x+((y>27) and 1 or 0),y,R.sea,t,true) end end
  for _,p in ipairs{{40,43},{41,44},{43,45},{46,45},{49,44},{50,43},{38,44},{52,45},{44,42},{47,42}} do c:put(p[1],p[2],R.sea,(p[1]%2==0) and 7 or 6,true) end
  rock(c,17,48,8,6,21,R.stone,2) rock(c,73,49,9,6,22,R.stone,2) rock(c,30,55,6,3.5,23) rock(c,58,55,8,4,24)
  c:moss{seed=5,amount=0.55,depth=6,size=5,y2=30}
  c:vine({{18,8},{14,18},{17,30},{12,38}},3) c:vine({{63,6},{66,16},{62,24}},9)
  ferns(c,77,45,31,10,5) c:tuft(10,52,3,R.moss,7) c:tuft(65,57,4,R.moss,5)
  return one(c)
 end,
 function() -- clear pool among tree roots
  local c=L.canvas(W,H)
  ground(c,ell(45,37,42,21,7,18),R.mud,9,3)
  c:water(ell(46,39,30,15,8,16),{seed=9,ripples=10,step=2.6})
  c:rock({{4,24},{6,13},{15,6},{25,9},{27,20},{16,25}},{seed=15,ramp=R.stone,facets=2})
  -- trunk foot at the back
  c:tube({{56,0,9},{56,9,9},{55,16,11}},R.wood,{seed=4,grain=3,square=true})
  local function root(pts,s) c:tube(pts,R.wood,{seed=s,grain=4}) end
  root({{52,12,5},{38,16,4},{24,24,3.4},{14,35,3},{14,46,2},{20,53,1}},1)
  root({{62,12,5},{74,20,4},{80,32,3},{76,46,2.4},{66,52,1.2}},2)
  root({{50,15,4},{40,23,2.6},{40,29,1.4},{36,33,0.6}},3)
  root({{62,16,3.5},{62,25,2.4},{68,30,1.6},{68,37,0.8}},5)
  root({{74,20,2.4},{85,22,1.6},{87,30,0.7}},6)
  root({{24,24,2},{9,27,1.6},{4,36,0.7}},8)
  c:moss{seed=12,amount=0.5,depth=4,size=4}
  rock(c,33,54,6,3.5,25,R.stone) rock(c,56,55,4,3,26,R.stone)
  ferns(c,10,50,41,10,5) ferns(c,82,45,43,9,4)
  c:leaf(52,43,0.3,7,2.5,R.moss,{tone=3}) c:leaf(30,36,2.6,6,2,R.dead,{tone=3})
  return one(c)
 end,
 function() -- mossy hollow with ferns leaning over
  local c=L.canvas(W,H)
  c:poly(L.jag(ell(45,36,40,21,31,18),1.5,32,4),function(x,y) local n=L.noise(x,y,6,33) return R.moss, (n<0.35 and 1) or (n>0.68 and 3) or 2 end,true)
  rock(c,24,18,13,9,51,R.stone,3) rock(c,45,14,15,10,52,R.stone,3) rock(c,67,19,13,10,53,R.stone,3)
  c:moss{seed=17,amount=0.95,depth=10,size=6}
  c:water(ell(46,39,25,12,34),{seed=13,ripples=7,step=2.2,tones={4,3,2,2,1,1}})
  rock(c,17,44,8,6,54,R.stone,2) rock(c,74,45,9,7,55,R.stone,2) rock(c,31,53,8,4,56,R.stone) rock(c,49,55,9,4,57,R.stone) rock(c,64,53,7,4,58,R.stone)
  c:moss{seed=19,amount=0.6,depth=4,size=3,y1=36}
  ferns(c,15,22,61,19,6) ferns(c,74,21,63,19,6) ferns(c,43,10,65,9,4) ferns(c,8,47,67,10,4) ferns(c,82,50,69,9,4)
  return one(c)
 end,
 function() -- stepped: upper pool spills into the lower
  local c=L.canvas(W,H)
  c:rock({{14,30},{12,14},{22,5},{40,2},{56,6},{62,18},{60,30},{36,34}},{seed=71,ramp=R.sandst,facets=3,jag=1.4})
  c:water(ell(37,15,18,7,72),{seed=15,ripples=5,step=1.8})
  c:flat(L.jag({{17,19},{28,23},{44,23},{57,17},{58,30},{45,34},{28,33},{16,29}},0.8,73,4),R.sandst,2)
  c:crack({{20,26},{31,29},{42,28}},-1) c:crack({{46,30},{56,25}},-1)
  c:line(18,20,32,23,R.sandst,5) c:line(44,22,56,18,R.sandst,5)
  c:rock({{24,48},{27,34},{45,30},{70,29},{83,36},{82,50},{66,57},{40,57}},{seed=74,ramp=R.sandst,facets=3,jag=1.4})
  c:water(ell(55,43,23,10,75),{seed=17,ripples=7,step=2})
  for y=22,37 do for x=36,41 do local t=(x==36) and 6 or (((y+x*2)%6<2) and 6 or 4) if y<=23 then t=6 end c:put(x+((y>30) and 1 or 0),y,R.sea,t,true) end end
  for _,p in ipairs{{34,38},{36,37},{38,39},{40,38},{42,37},{44,38},{35,40},{43,40},{39,41}} do c:put(p[1],p[2],R.sea,(p[2]%2==0) and 7 or 6,true) end
  rock(c,9,40,8,6,76,R.sandst,2) rock(c,20,51,7,5,77,R.sandst) rock(c,83,52,6,4,78,R.sandst)
  c:moss{seed=21,amount=0.3,depth=4,size=4}
  ferns(c,70,20,81,11,5) c:tuft(10,35,5,R.moss,7) c:tuft(30,57,6,R.moss,6) c:tuft(77,57,7,R.moss,5)
  return one(c)
 end,
 function() -- deep blue hole, pale sandy rim
  local c=L.canvas(W,H)
  ground(c,ell(45,32,43,25,91,20),R.sand,92,4)
  ground(c,ell(45,31,35,20,93,16),R.coral,94,3)
  c:flat(ell(45,31,31,17,95,16),R.coral,2,true)
  c:water(ell(45,33,29,15,96,16),{seed=19,step=2.2,tones={5,4,3,2,2,1,1,1},ripples=6,sparkle=4})
  rock(c,13,24,8,6,97,R.coral,2) rock(c,22,13,7,5,98,R.coral,2) rock(c,73,17,10,7,99,R.coral,2) rock(c,80,40,6,5,100,R.coral) rock(c,29,51,7,4,101,R.coral) rock(c,62,52,5,3,102,R.coral)
  local rn=L.rng(8)
  for i=1,14 do local x,y=math.floor(rn(8,82)),math.floor(rn(46,56)) if c:get(x,y) then c:put(x,y,R.coral,5,true) c:put(x+1,y,R.coral,2,true) end end
  c:tuft(6,32,3,R.olive,9) c:tuft(84,30,5,R.olive,9) c:tuft(33,8,7,R.olive,6)
  c:leaf(68,50,0.5,9,2.6,R.olive,{tone=3}) c:leaf(68,50,-0.5,8,2,R.olive,{tone=4})
  return one(c)
 end,
 function() -- muddy forest spring with one stepping stone
  local c=L.canvas(W,H)
  ground(c,ell(45,35,42,22,111,20,.3),R.mud,112,3)
  c:water(ell(40,32,24,12,113,14,.35),{seed=23,ramp=R.sea,tones={3,3,2,2,2},ripples=5,sparkle=2,step=2})
  c:water(ell(64,43,13,7,114,12,.3),{seed=25,tones={3,2,2},ripples=3,sparkle=1})
  c:rock({{33,32},{37,27},{48,26},{55,30},{53,37},{42,39},{34,37}},{seed=115,ramp=R.stone,facets=2,jag=0.8})
  c:moss{seed=23,amount=0.45,depth=4,size=3}
  c:tube({{3,27,4},{14,18,4.5},{30,13,3}},R.wood,{seed=6,grain=4}) c:cap(4,27,2.5,4)
  local rn=L.rng(12)
  for i=1,16 do c:leaf(rn(8,80),rn(44,55),rn(-3,3),rn(3,5),1.6,(i%3==0) and R.ochre or R.dead,{tone=3}) end
  ferns(c,76,22,121,13,6) ferns(c,11,38,123,10,5)
  for _,x in ipairs{50,55,60} do c:tuft(x,19,x,R.olive,11) end
  for _,p in ipairs{{22,48},{25,51},{19,52}} do c:put(p[1],p[2],R.mud,1,true) c:put(p[1]+1,p[2],R.mud,1,true) c:put(p[1],p[2]+1,R.mud,4,true) c:put(p[1]+1,p[2]+1,R.mud,4,true) end
  return one(c)
 end,
}}
