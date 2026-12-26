dofile("D:/Monkey Island/art-lab/2-beach-rocks-water/lib.lua")
local r
local function cv(w,h) return L.canvas(w,h) end
local function out(a,b,c) return {{"_flat", {{"rock", a:image()}}},{"_pile", {{"rock", b:image()}}},{"_pebbles", {{"rock", c:image()}}}} end

-- an irregular stone from an ellipse
local function blob(cx,cy,rx,ry,seed,n,wob)
 local rn=L.rng(seed) local p={}
 n=n or 8
 for i=0,n-1 do local a=i/n*math.pi*2+0.3 local k=rn(1-(wob or .22),1.08) p[#p+1]={cx+math.cos(a)*rx*k, cy+math.sin(a)*ry*k} end
 return p
end
local function stone(c,cx,cy,rx,ry,seed,rm,o)
 o=o or {}
 c:rock(blob(cx,cy,rx,ry,seed,o.n,o.wob),{seed=seed,ramp=rm,facets=o.facets or 1,jag=o.jag or 0.6,speck=o.speck})
end
local W1,H1,W2,H2,W3,H3 = 54,27,42,34,24,14

L.run{asset="lowrocks", scale=2, cell_w=330, cell_h=130, surv=true,
 now=function() return {L.load("art/rocks/flat_rock.png"),L.load("art/rocks/rock_pile.png"),L.load("art/rocks/pebbles.png")} end,
 options={
 function() -- broken slabs
  local a,b,c=cv(W1,H1),cv(W2,H2),cv(W3,H3)
  local function slab(cn,x,y,w,d,h,sk,seed)
   local top={{x,y},{x+w*0.7,y-sk},{x+w,y+d*0.4},{x+w*0.45,y+d},{x+2,y+d*0.8}}
   cn:flat(L.jag({{x+2,y+d*0.8},{x+w*0.45,y+d},{x+w,y+d*0.4},{x+w,y+d*0.4+h},{x+w*0.45,y+d+h},{x+2,y+d*0.8+h}},0.6,seed,4),R.warm,2)
   cn:flat({{x+w*0.45,y+d},{x+w,y+d*0.4},{x+w,y+d*0.4+h},{x+w*0.45,y+d+h}},R.warm,1)
   cn:poly(L.jag(top,0.8,seed+1,4),function(px,py) local n=L.noise(px,py,5,seed) return R.warm, (n>0.66 and 5) or (n<0.25 and 3) or 4 end)
  end
  slab(a,2,9,27,9,6,4,3) slab(a,25,12,24,8,5,2,9)
  a:crack({{10,10},{15,13},{14,17}}) a:foot(1,52,25,R.sand,2,2)
  slab(b,5,20,30,7,5,2,21) slab(b,8,13,27,7,4,-2,27) slab(b,10,6,21,7,4,3,33)
  b:foot(2,39,32,R.sand,8,2)
  slab(c,1,5,11,4,3,1,41) slab(c,12,7,10,3,2,0,47)
  return out(a,b,c)
 end,
 function() -- river stones
  local a,b,c=cv(W1,H1),cv(W2,H2),cv(W3,H3)
  stone(a,18,15,15,8,52,R.stone,{facets=2,n=11,wob=.1,speck=0.02})
  stone(a,39,17,11,7,53,R.warm,{facets=2,n=11,wob=.1,speck=0.02})
  stone(a,29,21,6,4,54,R.stone,{n=9,wob=.1})
  a:foot(2,50,25,R.sand,3,2)
  stone(b,12,25,9,7,61,R.warm,{n=10,wob=.1}) stone(b,29,24,11,8,62,R.stone,{facets=2,n=11,wob=.1})
  stone(b,20,16,11,7,63,R.stone,{facets=2,n=11,wob=.1}) stone(b,23,8,7,5,64,R.warm,{n=9,wob=.1})
  stone(b,35,29,5,3,65,R.warm,{n=8}) b:foot(2,39,32,R.sand,9,2)
  stone(c,6,8,5,3.5,71,R.stone,{n=8}) stone(c,16,9,4,3,72,R.warm,{n=8}) stone(c,12,5,3,2.5,73,R.stone,{n=7})
  return out(a,b,c)
 end,
 function() -- volcanic shards
  local a,b,c=cv(W1,H1),cv(W2,H2),cv(W3,H3)
  local function shard(cn,x,base,w,h,lean,seed)
   local rn=L.rng(seed)
   local tip={x+w*0.45+lean,base-h}
   cn:poly({{x,base-1},{x+rn(0,2),base-h*0.5},tip,{x+w*0.55,base}},function(px,py) return R.volc, (L.noise(px,py,3,seed)<0.3) and 3 or 4 end)
   cn:flat({tip,{x+w-rn(0,2),base-h*0.45},{x+w,base-1},{x+w*0.55,base}},R.volc,2)
   cn:line(x+rn(0,2),base-h*0.5,tip[1],tip[2],R.volc,5)
   cn:line(tip[1],tip[2]+2,x+w*0.55,base-1,R.volc,1)
  end
  shard(a,3,23,10,14,-2,1) shard(a,11,24,13,21,2,2) shard(a,22,23,11,12,5,3) shard(a,31,25,12,17,-1,4) shard(a,41,23,10,9,3,5) shard(a,17,25,9,8,0,6)
  a:foot(1,52,25,R.sand,4,2)
  shard(b,4,28,13,18,-3,11) shard(b,13,29,14,28,0,12) shard(b,25,29,13,21,4,13) shard(b,2,32,11,9,-1,14) shard(b,18,32,12,12,2,15) shard(b,30,32,9,8,3,16)
  b:foot(2,39,32,R.sand,10,2)
  shard(c,1,11,7,8,-1,21) shard(c,8,12,7,10,2,22) shard(c,15,11,7,6,1,23)
  return out(a,b,c)
 end,
 function() -- pale coral rock
  local a,b,c=cv(W1,H1),cv(W2,H2),cv(W3,H3)
  local function holes(cn,n,seed,x1,x2,y1,y2)
   local rn=L.rng(seed)
   for i=1,n do
    local x,y=math.floor(rn(x1,x2)),math.floor(rn(y1,y2))
    if cn:get(x,y) and cn:get(x+1,y+1) then
     cn:add(x,y,-3) cn:add(x+1,y,-2) cn:add(x,y+1,-1) cn:add(x+1,y+1,1) cn:add(x,y+2,1)
     if rn()<0.35 then cn:add(x-1,y,-3) cn:add(x,y-1,-2) end
    end
   end
  end
  stone(a,17,14,15,9,82,R.coral,{facets=2,jag=1.6,n=13,wob=.3})
  stone(a,37,17,13,7,83,R.coral,{facets=2,jag=1.6,n=12,wob=.3})
  holes(a,26,1,6,48,9,21) a:foot(1,52,25,R.sand,5,2)
  stone(b,13,23,11,9,91,R.coral,{jag=1.5,n=12,wob=.3}) stone(b,29,24,11,8,92,R.coral,{jag=1.5,n=11,wob=.3})
  stone(b,21,11,9,9,93,R.coral,{facets=2,jag=1.6,n=12,wob=.35})
  holes(b,30,2,5,37,5,29) b:foot(2,39,32,R.sand,11,2)
  stone(c,6,7,5,4,94,R.coral,{jag=1,n=9}) stone(c,16,9,5,3,95,R.coral,{jag=1,n=9})
  holes(c,5,3,3,19,4,10)
  return out(a,b,c)
 end,
 function() -- mossy forest stones
  local a,b,c=cv(W1,H1),cv(W2,H2),cv(W3,H3)
  stone(a,16,15,14,9,111,R.stone,{facets=2,jag=1}) stone(a,37,17,12,8,112,R.stone,{facets=2,jag=1})
  a:moss{seed=4,amount=0.8,depth=8,size=4}
  for i,p in ipairs{{4,23},{27,23},{49,23}} do a:tuft(p[1],p[2]+1,i,R.moss,6) end
  stone(b,13,25,10,8,121,R.stone) stone(b,29,24,11,9,122,R.stone,{facets=2}) stone(b,19,13,10,9,123,R.stone,{facets=2})
  b:moss{seed=8,amount=0.75,depth=6,size=4}
  b:leaf(31,31,-0.7,10,3,R.leaf,{tone=3}) b:leaf(30,31,-2.0,7,2,R.leaf,{tone=4}) b:leaf(7,31,-2.4,8,2.5,R.leaf,{tone=3})
  stone(c,7,8,5,4,131,R.stone) stone(c,16,9,5,3,132,R.stone)
  c:moss{seed=6,amount=0.7,depth=4,size=3} c:tuft(12,12,4,R.moss,5)
  return out(a,b,c)
 end,
 function() -- layered sandstone
  local a,b,c=cv(W1,H1),cv(W2,H2),cv(W3,H3)
  local function layer(cn,x1,x2,y,h,seed,rm)
   local rn=L.rng(seed)
   local m=(x2-x1)
   cn:poly(L.jag({{x1,y+2},{x1+m*0.3,y-1},{x2-3,y},{x2,y+3},{x2-1,y+3+h},{x1+m*0.6,y+5+h},{x1+1,y+3+h}},0.7,seed,4),function(px,py)
    if py<y+3+(L.noise(px,0,5,seed)*2) then return rm, (L.noise(px,py,4,seed)<0.3) and 4 or 5 end
    local t=3
    if px>x1+m*0.72 then t=2 end
    if py>y+2+h then t=t-1 end
    return rm,t
   end)
  end
  layer(a,2,34,11,8,141,R.sandst) layer(a,26,52,14,6,142,R.ochre) layer(a,8,24,8,3,143,R.ochre)
  a:crack({{4,18},{18,19},{32,17}},-1,false) a:crack({{13,14},{15,19},{14,22}}) a:foot(1,52,25,R.sand,6,2)
  layer(b,3,39,21,6,151,R.sandst) layer(b,6,35,14,5,152,R.ochre) layer(b,9,33,8,4,153,R.sandst) layer(b,14,29,2,4,154,R.ochre)
  b:foot(2,39,32,R.sand,12,2)
  layer(c,1,13,4,4,161,R.sandst) layer(c,11,22,6,3,162,R.ochre)
  return out(a,b,c)
 end,
}}
