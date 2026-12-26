dofile("D:/Monkey Island/art-lab/6-food-and-luggage/h.lua")
local I,R,L=I,R,L
local floor=math.floor
local function leafpad(c) I.s(c,{{1,19},{5,14},{11,13},{18,13},{23,9},{22,17},{18,21},{11,23},{4,22}},R.green,{grain=0.12}) c:path({{2,19},{10,18},{17,17},{22,11}},R.moss,5,true) c:path({{9,18},{12,22}},R.green,2) c:path({{14,17},{13,14}},R.green,2) end
local function soil(c,seed,y0) c:each(function(x,y,p) if y>=y0 and L.noise(x,y,3,seed)>0.56 then p.r=R.soil p.t=(y<y0+3) and 4 or 3 end end)
 local r=L.rng(seed) for i=1,7 do local x,y=floor(r(4,20)),floor(r(20,23)) c:put(x,y,R.soil,floor(r(2,4.9)),true,c.seq) end end
local function knobs(c,rm,list) for _,p in ipairs(list) do I.body(c,I.egg(p[1],p[2],p[3],p[3]*0.85,p[1],0,0.1),rm,{seed=p[2]}) end end
local function hairs(c,rm,list) for _,p in ipairs(list) do c:path({{p[1],p[2]},{p[1]+p[3],p[2]+p[4]}},rm,p[5] or 4) end end
local function leaf(c,x,y,a,len,w) c:leaf(x,y,a,len,w,R.green,{droop=1.5}) end

-- berries
local function berry(c,x,y,r,seed) I.body(c,I.egg(x,y,r,r*1.05,seed,0,0.04),R.red,{seed=seed,rough=0.25}) I.on(c,R.red,5,{{floor(x-r*0.4),floor(y-r*0.5)}}) I.on(c,R.red,1,{{floor(x+r*0.1),floor(y+r*0.55)}}) end
I.item("berries",24,24,function(c,v)
 if v==1 then leaf(c,12,7,3.5,10,3.6) leaf(c,13,7,-0.3,10,3.4) c:path({{12,11},{12,6},{15,2}},R.wood,4)
  for i,p in ipairs{{8,13,3.6},{16,12,3.6},{12,18,3.9},{18,18,2.8}} do c:path({{12,7},{p[1],p[2]-2}},R.wood,3) berry(c,p[1],p[2],p[3],i) end
 elseif v==2 then for i,p in ipairs{{7,13,3.4},{15,11,3.6},{11,18,3.8},{18,17,3.4}} do berry(c,p[1],p[2],p[3],i) c:put(p[1],p[2]-p[3]-1,R.green,4,false,c.seq) end soil(c,4,15)
 elseif v==3 then berry(c,16,9,4,2) berry(c,18,17,3.6,3)
  I.f(c,I.egg(8.5,14,6.8,7,5,0,0.04),R.red,3) I.f(c,I.egg(8.5,14,5.2,5.4,6,0,0.05),R.red,5) I.f(c,I.egg(8.8,14.4,2.6,2.8,8,0,0.05),R.pale2,4)
  for _,p in ipairs{{7,13},{10,13},{8,16},{10,16}} do I.on(c,R.wood,1,{p}) end c:path({{8,7},{11,3},{14,4}},R.wood,3) leaf(c,11,4,-0.2,7,2.4)
 elseif v==4 then c:path({{3,3},{9,5},{15,4},{21,7}},R.wood,4) c:path({{9,5},{7,10}},R.wood,3) c:path({{15,4},{16,10}},R.wood,3) leaf(c,11,4,-1.2,6,2.2) leaf(c,20,7,0.5,4,1.8)
  for i,p in ipairs{{6,11},{10,12},{7,15},{10,17},{14,12},{18,11},{16,15},{14,18},{18,18},{16,21}} do berry(c,p[1],p[2],2.1,i) end
 elseif v==5 then c:path({{3,6},{8,10},{14,9},{21,4}},R.dead,3) c:path({{8,10},{9,13}},R.dead,3) c:path({{14,9},{15,12}},R.dead,3)
  for i,p in ipairs{{8,15,3.6},{15,15,3.9},{12,19,3},{19,19,2.2}} do berry(c,p[1],p[2],p[3],i) c:crack({{p[1]-2,p[2]},{p[1],p[2]+1},{p[1]+2,p[2]-1}},-1) end
  I.on(c,R.burnt,3,{{6,15},{17,14},{12,20}}) I.f(c,{{17,4},{22,2},{21,7}},R.dead,3)
 else leafpad(c) for i,p in ipairs{{7,16,3},{12,13,3.2},{17,15,3},{10,19,2.8},{15,19,2.9},{12,17,2.8}} do berry(c,p[1],p[2],p[3],i) end end
end)

-- carrot
local function root(c,pts,rm,rings) I.t(c,pts,rm,{rings=rings or 3.2,bow=1.6}) end
local function tops(c,x,y,n,len) for i=1,n do local a=-2.5+(i-1)*(1.8/math.max(1,n-1)) c:path({{x,y},{x+math.cos(a)*len*0.6,y+math.sin(a)*len*0.7},{x+math.cos(a)*len+1,y+math.sin(a)*len+1}},R.green,3,true)
  for k=2,len,2 do local px,py=floor(x+math.cos(a)*k*0.8),floor(y+math.sin(a)*k*0.8) c:put(px-1,py,R.green,5,true,c.seq) c:put(px+1,py,R.green,4,true,c.seq) c:put(px,py-1,R.green,4,true,c.seq) end end end
I.item("carrot",24,24,function(c,v)
 local o=R.orange
 if v==1 then tops(c,15,9,4,9) root(c,{{14,10,3.8},{10,15,2.6},{6,19,1.4},{2,22,0.6}},o)
 elseif v==2 then tops(c,16,8,3,6) root(c,{{15,9,4.4},{11,14,3.3},{8,18,2},{6,22,0.6}},o) soil(c,9,13) hairs(c,R.dead,{{7,19,-3,1},{11,17,2,3},{9,14,-3,0}})
 elseif v==3 then tops(c,18,6,2,5) root(c,{{17,7,3},{13,11,2.4},{9,14,1.2}},o)
  root(c,{{3,17,0.9},{8,19,2.2},{14,19,3.4}},o) I.f(c,I.egg(16.5,18.5,3.8,4.2,2,0,0.03),o,3) I.f(c,I.egg(16.5,18.5,2.6,3,3,0,0.03),o,5) I.f(c,I.egg(16.6,18.6,1.2,1.5,4,0,0.02),R.yellow,3)
 elseif v==4 then for i,p in ipairs{{{10,9,2.3},{6,21,0.6}},{{13,9,2.6},{13,22,0.6}},{{16,9,2.3},{20,20,0.6}}} do root(c,p,o) end
  tops(c,9,7,2,7) tops(c,13,7,3,6) tops(c,17,7,2,6) I.wrap(c,{9,9.5},{17,9.5},0,1,1.3,R.straw)
 elseif v==5 then tops(c,15,8,2,5) root(c,{{14,9,4.2},{12,13,4.6},{9,16,3},{10,20,1.4},{13,22,0.6}},o,2.4) root(c,{{10,16,1.8},{5,19,1.1},{3,22,0.5}},o) knobs(c,o,{{16,13,2},{8,12,1.8}})
  hairs(c,R.pale,{{17,14,3,1},{7,11,-3,-1},{5,20,-2,2},{12,19,3,1}})
 else leafpad(c) tops(c,18,11,3,7) root(c,{{17,12,3.4},{12,16,2.6},{7,18,1.6},{2,19,0.6}},o) end
end)

-- sweet potato: long, red violet
local function tuber(c,cx,cy,rx,ry,tilt,seed,rm) I.body(c,I.egg(cx,cy,rx,ry,seed,tilt,0.07,0.1),rm or R.violet,{seed=seed,rough=0.6,size=2.5})
 local r=L.rng(seed) for i=1,floor(rx*0.8) do local x,y=floor(cx+r(-rx*0.6,rx*0.6)),floor(cy-(x and 0 or 0)+r(-ry*0.5,ry*0.6)) local q=c:get(x,y) if q then q.t=1 local n=c:get(x+1,y) if n then n.t=2 end end end end
local function sp(c,v,ck)
 local m=R.violet
 local function done(cx,cy,rx,ry,t) if ck then -- split along the top, golden inside
   local ca,sa=math.cos(t),math.sin(t)
   local function p(u,w) return {cx+u*ca-w*sa, cy+u*sa+w*ca} end
   I.f(c,{p(-rx*0.75,-0.5),p(-rx*0.2,-ry*0.75),p(rx*0.35,-ry*0.55),p(rx*0.78,-0.8),p(rx*0.3,ry*0.3),p(-rx*0.25,ry*0.2)},R.amber,4)
   I.f(c,{p(-rx*0.45,-0.6),p(0,-ry*0.45),p(rx*0.45,-0.7),p(0,0)},R.amber,5)
   c:path({p(-rx*0.6,0),p(0,ry*0.35),p(rx*0.6,0)},R.burnt,3) end end
 local function T(cx,cy,rx,ry,t,s) tuber(c,cx,cy,rx,ry,t,s,ck and R.dried or m) done(cx,cy,rx,ry,t) end
 if v==1 then c:path({{18,8},{20,4},{17,2}},R.wood,4) leaf(c,20,4,-0.3,6,3) leaf(c,18,3,-2.7,7,3) T(11,15,10,5,-0.55,3)
 elseif v==2 then T(12,14,10,5.6,-0.35,8) if not ck then soil(c,5,14) hairs(c,R.dead,{{3,17,-2,3},{20,9,3,-2},{13,19,1,3}}) else soil(c,5,19) end
 elseif v==3 then T(13,9,9,4.5,-0.45,5)
  if not ck then I.f(c,I.egg(10,17.5,6,4.6,9,-0.1,0.04),m,3) I.f(c,I.egg(10,17.5,4.6,3.4,10,-0.1,0.03),R.pale2,4) I.f(c,I.egg(10,17.6,2,1.4,11,0,0.03),R.amber,4)
  else I.f(c,I.egg(10,17.5,6,4.6,9,-0.1,0.04),R.dried,2) I.f(c,I.egg(10,17.5,4.6,3.4,10,-0.1,0.03),R.amber,4) I.f(c,I.egg(9.5,17,2.2,1.6,11,0,0.03),R.amber,5) end
 elseif v==4 then c:path({{14,2},{12,6}},R.wood,4) c:path({{12,6},{6,9}},R.wood,3) c:path({{12,6},{18,9}},R.wood,3) c:path({{12,6},{12,11}},R.wood,3)
  T(6,15,6.5,2.8,1.9,3) T(18,15,6.5,2.8,1.15,6) T(12,17,6.5,3,1.55,9) leaf(c,13,4,-0.4,7,2.6)
 elseif v==5 then T(11,14,9.5,5,-0.3,12) knobs(c,ck and R.dried or m,{{18,9,3.2},{6,18,3},{16,18,2.4}}) hairs(c,R.dead,{{2,19,-1,3},{21,8,2,-3},{19,17,3,1}})
 else leafpad(c) T(12,14,9.5,4.8,-0.3,14) end
end
I.item("sweet_potato",24,24,function(c,v) sp(c,v,false) end)
I.item("cooked_sweet_potato",24,24,function(c,v) sp(c,v,true) end)

-- taro: round, ringed, hairy
local function corm(c,cx,cy,rx,ry,seed,rm)
 I.body(c,I.egg(cx,cy,rx,ry,seed,0,0.06),rm,{seed=seed,rough=0.5})
 for k=-1,2 do local yy=cy+k*ry*0.42-1
  for x=floor(cx-rx),floor(cx+rx) do local u=(x-cx)/rx local y=floor(yy+(1-u*u)*2) c:add(x,y,-1) if (x+k)%3~=0 then c:add(x,y+1,1) end end end
 local r=L.rng(seed+2) for i=1,floor(rx*2.4) do local a=r(0,6.283) local x,y=cx+math.cos(a)*rx*0.95,cy+math.sin(a)*ry*0.95
  c:path({{x,y},{x+math.cos(a)*1.8,y+math.sin(a)*1.8+0.6}},R.dead,(math.sin(a)<0) and 4 or 2,true) end
end
local function stalk(c,x,y) c:path({{x,y},{x+1,y-4},{x+3,y-6}},R.violet,4) c:path({{x+1,y},{x+2,y-4}},R.violet,3) end
local function taro(c,v,ck)
 local m=ck and R.cooked or R.taro
 local function half(cx,cy,rx,ry) I.f(c,I.egg(cx,cy,rx,ry,9,0,0.05),m,3) I.f(c,I.egg(cx,cy,rx-1.6,ry-1.4,10,0,0.04),ck and R.pale2 or R.tarof,4)
  local r=L.rng(31) for i=1,10 do local x,y=floor(cx+r(-rx+2.5,rx-2.5)),floor(cy+r(-ry+2,ry-2)) I.on(c,ck and R.taro or R.violet,ck and 4 or 4,{{x,y}}) end
  I.on(c,R.tarof,5,{{floor(cx-rx+3),floor(cy-1)},{floor(cx-rx+4),floor(cy-2)}}) end
 local function K(x,y,rx,ry,s) corm(c,x,y,rx,ry,s,m) if ck then I.f(c,I.egg(x-0.5,y-ry*0.55,rx*0.55,ry*0.3,s,0,0.2),R.pale2,4) I.on(c,R.pale2,5,{{floor(x-2),floor(y-ry*0.6)}}) end end
 if v==1 then if not ck then stalk(c,12,8) leaf(c,15,3,0.1,8,4.4) leaf(c,13,4,3.0,8,4) else stalk(c,12,8) end K(11,15,7.6,7.2,3)
 elseif v==2 then K(12,13,8.2,7.8,7) soil(c,11,ck and 18 or 14)
 elseif v==3 then K(14,9,7,6,5) half(9.5,16.5,7.8,5.8)
 elseif v==4 then K(7,9,4.8,4.6,2) K(17,10,4.6,4.4,4) K(12,17,5.8,5.2,6) c:path({{9,11},{12,13},{15,12}},R.wood,3)
 elseif v==5 then K(12,14,8,7,11) knobs(c,m,{{4,12,3},{19,11,3.4},{18,19,2.6},{6,19,2.4}}) stalk(c,12,8)
 else leafpad(c) K(12,13,7,6.4,13) end
end
I.item("taro",24,24,function(c,v) taro(c,v,false) end)
I.item("cooked_taro",24,24,function(c,v) taro(c,v,true) end)
