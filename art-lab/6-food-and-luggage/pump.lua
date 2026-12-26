dofile("D:/Monkey Island/art-lab/6-food-and-luggage/h.lua")
local I,R,L=I,R,L
local floor=math.floor
local function hex(t) local r={} for i,h in ipairs(t) do r[i]=L.hex(h) end return r end
R.pgreen=hex{"203426","2f5f2c","4a7f32","6c7e4a","8c9a58"}
R.ppale=hex{"5d3f29","9a8d6c","c7ae7c","d9c48f","f4eeda"}
R.seed=hex{"5d3f29","8a623c","c9c0a6","d9c48f","f4eeda"}
R.weird=hex{"171319","3a2028","453120","5d3f29","8a623c"}
local SK={R.orange,R.orange,R.orange,R.pgreen,R.ppale,R.orange}
local function ribs(c,cx,cy,rx,ry,list,m) for _,u in ipairs(list) do local id
  for i=0,20 do local t=i/20*3.1416 local x=floor(cx+u*rx*math.sin(t)) local y=floor(cy-ry*math.cos(t)+0.5) local q=c:get(x,y) if q then q.t=math.max(1,q.t-1) local n=c:get(x+1,y) if n then n.t=math.min(#n.r,n.t+1) end end end end end
local function lobes(c,cx,cy,rx,ry,m,seed)
 I.body(c,I.egg(cx-rx*0.5,cy,rx*0.55,ry*0.92,seed,0,0.04),m,{seed=seed,rough=0.4,bias=0})
 I.body(c,I.egg(cx+rx*0.5,cy,rx*0.55,ry*0.92,seed+1,0,0.04),m,{seed=seed+1,rough=0.4,bias=-1})
 I.body(c,I.egg(cx,cy+0.4,rx*0.55,ry,seed+2,0,0.04),m,{seed=seed+2,rough=0.4}) end
local function stem(c,x,y) I.t(c,{{x,y+1,1.5},{x,y-2,1.1},{x+3,y-4,0.8}},R.dead,{grain=2}) end
local function pumpkin(c,v,ck)
 local m=ck and R.cooked or SK[v]
 if v==1 then lobes(c,12,14,10,7.6,m,3) ribs(c,12,14,10,7,{-0.25,0.28},m) stem(c,12,7)
 elseif v==2 then lobes(c,12,16,11.5,5.6,m,9) ribs(c,12,16,11,5,{-0.7,-0.25,0.28,0.72},m) stem(c,11,11)
 elseif v==3 then I.body(c,I.egg(12,17,7.6,6,4,0,0.04),m,{seed=4,rough=0.35}) I.body(c,I.egg(11,8.5,4,5.6,5,0.15,0.05),m,{seed=5,rough=0.35}) stem(c,11,3)
  c:path({{9,6},{9,11},{7,15},{8,21}},m,2) c:path({{13,7},{14,12},{17,16},{16,21}},m,2)
 elseif v==4 then lobes(c,12,13.5,9,8.6,m,13)
  for _,u in ipairs{-0.62,0,0.64} do for i=1,19 do local t=i/20*3.1416 local x=floor(12+u*9*math.sin(t)) local y=floor(13.5-8*math.cos(t)) for d=0,1 do local q=c:get(x+d,y) if q then q.r=ck and R.pale2 or R.orange end end end end stem(c,12,6)
 elseif v==5 then lobes(c,12,14,10,7.4,m,21) stem(c,13,7)
  for _,p in ipairs{{5,12},{9,10},{7,17},{13,14},{16,10},{18,16},{12,19},{20,13}} do I.f(c,I.egg(p[1],p[2],1.4,1.2,p[1],0,0.1),m,4) I.on(c,m,5,{{p[1]-1,p[2]-1}}) I.on(c,m,2,{{p[1],p[2]+1},{p[1]+1,p[2]+1}}) end
 else -- cut half, lying with the inside facing up
  I.body(c,{{2,13},{22,13},{21,18},{17,21},{12,22},{6,21},{3,18}},m,{seed=6,rough=0.5,cy=12,ry=11})
  I.f(c,I.egg(12,12.5,10.5,6,7,0,0.03),m,4) I.f(c,I.egg(12,12.8,9,4.8,8,0,0.04),ck and R.amber or R.yellow,3)
  I.f(c,I.egg(12,13.4,5.6,2.8,9,0,0.08),ck and R.cooked or R.orange,3)
  for _,p in ipairs{{9,13},{11,14},{13,12},{14,14},{11,12},{15,13}} do c:put(p[1],p[2],R.seed,4,false,c.seq) end
  stem(c,20,10)
 end
 if ck then -- blistered skin, a split with soft golden flesh
  if v~=6 then local y=({9,13,13,9,9})[v]
   I.f(c,{{7,y+2},{10,y},{13,y+1},{16,y-1},{17,y+2},{14,y+4},{12,y+3},{9,y+4}},R.amber,4) I.f(c,{{9,y+2},{13,y+2},{15,y+1},{13,y+3}},R.amber,5) c:path({{8,y+4},{12,y+5},{16,y+3}},R.burnt,3) end
  I.on(c,R.burnt,2,{{5,17},{6,18},{18,18},{19,17},{15,20},{9,19}})
 else
  if v==1 then c:foot(5,19,22,R.moss,3,2) end
  if v==2 then c:leaf(14,11,-0.4,8,3,R.green,{droop=1.5}) end
  if v==4 then I.on(c,m,5,{{6,9},{7,8}}) end
  if v==5 then c:vine({{2,19},{7,16}},3) end
 end
end
I.item("pumpkin",24,24,function(c,v) pumpkin(c,v,false) end)
I.item("cooked_pumpkin",24,24,function(c,v) pumpkin(c,v,true) end)

-- pumpkin seeds: a small handful, the shape follows the parent
local function seed(c,x,y,a,l,w,v)
 local ux,uy=math.cos(a),math.sin(a)
 local p={{x-ux*l,y-uy*l},{x-uy*w,y+ux*w},{x+ux*l*0.6-uy*w*0.6,y+uy*l*0.6+ux*w*0.6},{x+ux*l*1.1,y+uy*l*1.1},{x+ux*l*0.6+uy*w*0.6,y+uy*l*0.6-ux*w*0.6},{x+uy*w,y-ux*w}}
 local m=({R.seed,R.seed,R.seed,R.olive,R.ppale,R.seed})[v]
 I.body(c,p,m,{seed=floor(x+y),rough=0.2,bias=1}) c:path({{x-ux*l*0.5,y-uy*l*0.5},{x+ux*l*0.4,y+uy*l*0.4}},m,(v==4) and 2 or 3) end
I.item("pumpkin_seed",24,24,function(c,v)
 local P={{{7,12,0.7,3.6,2.6},{15,11,2.2,3.6,2.6},{11,18,0.2,3.8,2.7},{18,18,1.2,3.4,2.4}},
  {{8,13,0.3,4.4,3.4},{16,17,-0.2,4.6,3.5}},
  {{7,11,1.2,5,1.7},{13,14,0.6,5,1.7},{18,12,1.9,4.6,1.6},{10,19,0.1,5,1.7}},
  {{8,11,1.6,4,2.2},{16,12,1.1,4,2.2},{12,18,2.0,4,2.2}},
  {{8,14,0.8,3,3},{15,11,2.6,3,3},{16,18,0.1,3,3},{9,20,1.5,2.6,2.6},{12,7,0.4,2.4,2.4}},
  {{9,14,0.9,4,2.8},{16,18,0.1,4,2.8}}}
 for _,s in ipairs(P[v]) do seed(c,s[1],s[2],s[3],s[4],s[5],v) end
 if v==3 then for _,s in ipairs(P[v]) do local x,y=floor(s[1]+math.cos(s[3])*s[4]+1),floor(s[2]+math.sin(s[3])*s[4]) c:path({{x,y},{x+1,y-1},{x,y-2}},R.dead,4) end end
 if v==6 then c:path({{6,11},{5,8},{6,5}},R.moss,4,true) c:leaf(6,5,-2.6,4,2,R.moss) c:leaf(6,5,-0.5,4,2,R.moss) end
 if v==2 then I.on(c,R.orange,3,{{11,9},{12,9},{19,13}}) end
end)

-- the strange seed: one big odd thing
I.item("strange_seed",24,24,function(c,v)
 local W=R.weird
 if v==1 then I.body(c,I.egg(12,13,8.4,8,3,-0.3,0.04),W,{seed=3,rough=0.3})
  I.f(c,{{5,14},{9,10},{14,9},{19,12},{15,16},{9,17}},R.pale2,3) I.f(c,{{7,14},{10,11},{14,11},{17,12},{14,15},{9,15}},R.amber,4) I.f(c,{{11,11},{13,11},{13,15},{11,15}},R.black,1) I.on(c,R.cream,5,{{10,12},{9,12}})
  c:path({{4,13},{8,9},{14,8},{20,11}},W,1) c:path({{4,9},{8,6},{13,5}},W,5)
 elseif v==2 then I.body(c,I.egg(12,13,9,6.6,7,-0.5,0.06),R.bleach,{seed=7,rough=0.4,bias=-1})
  c:path({{4,18},{8,14},{12,14},{15,10},{20,7}},R.blue,4) c:path({{8,14},{7,10},{9,8}},R.blue,3) c:path({{12,14},{15,16},{18,15}},R.blue,3) I.on(c,R.blue,5,{{12,14},{13,13},{15,10}})
 elseif v==3 then I.body(c,I.egg(12,13,6.8,7.6,9,0.2,0.05),R.dried,{seed=9,rough=0.6})
  for i=0,8 do local a=i/9*6.283-1.4 local x,y=12+math.cos(a)*7,13+math.sin(a)*7.8 local ex,ey=x+math.cos(a)*3,y+math.sin(a)*3
   c:path({{x,y},{ex,ey},{ex-math.sin(a)*2,ey+math.cos(a)*2}},R.pale,(math.sin(a)<0) and 5 or 3) end
  I.on(c,R.amber,4,{{10,10},{13,13},{11,16},{14,9}})
 elseif v==4 then I.body(c,{{5,6},{9,4},{12,7},{16,4},{19,6},{18,11},{15,16},{13,22},{11,20},{9,14},{5,11}},R.bone,{seed=4,rough=0.4})
  I.patch(c,{{4,3},{21,3},{21,9},{4,10}},R.pale2,0) c:path({{5,10},{10,9},{14,10},{18,9}},R.dead,2) c:path({{12,12},{12,18}},R.clay,3) c:path({{8,12},{10,14}},R.clay,2) I.on(c,R.cream,5,{{7,6},{8,5}})
 elseif v==5 then I.t(c,{{6,21,1},{10,18,3.6},{15,15,4},{16,10,3},{12,8,2.6},{10,4,1.4},{13,2,0.7}},W,{rings=2.6,bow=2})
  I.on(c,R.amber,5,{{13,14},{14,13},{9,18}}) I.on(c,R.amber,3,{{15,14},{10,19}}) c:path({{13,2},{16,2},{18,4}},R.dead,4)
 else I.body(c,I.egg(11,16,7.6,6,11,0.2,0.05),W,{seed=11,rough=0.3})
  I.f(c,{{7,11},{11,13},{14,10},{13,14},{16,13},{12,17},{9,14}},R.ppale,4) c:path({{8,11},{11,14},{14,11}},R.black,1)
  c:path({{11,13},{11,9},{13,6},{14,5}},R.moss,4) c:path({{12,13},{12,9}},R.moss,2) c:leaf(14,5,-0.7,7,3,R.moss) c:leaf(13,6,3.4,7,3,R.moss) c:path({{9,21},{7,23}},R.pale,4) c:path({{14,21},{17,23},{19,22}},R.pale,3)
  I.on(c,R.bright,5,{{6,14},{15,17}})
 end
end)
