dofile("D:/Monkey Island/art-lab/6-food-and-luggage/h.lua")
local I,R,L=I,R,L
local floor=math.floor
local function hex(t) local r={} for i,h in ipairs(t) do r[i]=L.hex(h) end return r end
R.flesh=hex{"3a2028","5e2a2a","873a30","a95238","d26f50"}
R.roast=hex{"2e1f16","453120","5c2f22","803f22","a2592a"}
R.jerky=hex{"171319","2e1f16","3a2028","5e2a2a","873a30"}
R.fatc=hex{"9a8d6c","ae9468","d9c48f","f4eeda","f4eeda"}
R.crabr=hex{"3a2028","5c2f22","803f22","a2592a","c08054"}
R.crabc=hex{"5e2a2a","873a30","c45a2a","e87828","eb9638"}
local MODE={raw={m=R.flesh,fat=R.fatc},cooked={m=R.roast,fat=R.pale},dried={m=R.jerky,fat=R.dead}}
local function marbling(c,m,fat,list) for _,p in ipairs(list) do c:path(p,fat,3) end end
local function grill(c,rm,step) c:each(function(x,y,p) if p.r==rm and (x+y)%(step or 5)==0 and c:get(x,y-1) and c:get(x,y+1) then p.t=1 end end) end
local function wrinkle(c,rm,seed) c:each(function(x,y,p) if p.r==rm then local n=L.noise(x*1.0,y*2.2,2.6,seed) if n<0.3 then p.t=math.max(1,p.t-1) elseif n>0.72 then p.t=math.min(#rm,p.t+1) end end end) end
local function bone(c,pts) I.t(c,pts,R.bone,{grain=99}) end
local function knob(c,x,y) I.body(c,I.egg(x,y,2.4,2,x,0,0.1),R.bone,{seed=x}) end
local D={}
-- 1 meat on the bone
D[1]=function(c,k,md)
 local m,fat=md.m,md.fat
 bone(c,{{2,21,1.4},{9,16,1.4}}) knob(c,3,19) knob(c,5,22)
 local poly= k=="dried" and {{7,15},{9,9},{13,8},{16,4},{21,5},{20,9},{22,12},{17,13},{14,18},{9,18}}
   or {{6,14},{8,8},{13,4},{19,4},{22,8},{21,14},{16,18},{10,19},{7,17}}
 I.body(c,poly,m,{seed=4,rough=(k=="raw") and 0.5 or 0.9,size=2.5})
 if k=="raw" then I.s(c,{{8,8},{13,4},{19,4},{21,6},{17,7},{13,7},{9,11}},fat,{base=4,grain=0.05}) marbling(c,m,fat,{{{11,12},{14,11},{17,12}},{{12,15},{15,15}}})
 elseif k=="cooked" then grill(c,m,5) I.on(c,m,5,{{10,8},{11,7},{12,6},{16,6}}) bone(c,{{19,6,1},{22,3,1}}) knob(c,21,4)
 else wrinkle(c,m,7) c:path({{10,14},{14,10},{18,8}},m,1) end
end
-- 2 flat steak with fat rim
D[2]=function(c,k,md)
 local m,fat=md.m,md.fat
 local top= k=="dried" and {{2,14},{6,9},{10,11},{14,7},{21,8},{19,11},{23,14},{16,18},{11,16},{5,18}}
  or {{2,13},{5,8},{11,6},{18,7},{22,11},{21,16},{15,18},{11,16},{6,18},{3,17}}
 local low={} for _,p in ipairs(top) do low[#low+1]={p[1],p[2]+((k=="dried") and 1.5 or 3)} end
 I.f(c,low,m,(k=="dried") and 2 or 2)
 I.f(c,top,fat,(k=="dried") and 3 or 4)
 local inner={} for _,p in ipairs(top) do inner[#inner+1]={12+(p[1]-12)*0.8+0.8,12+(p[2]-12)*0.72+1.2} end
 I.body(c,inner,m,{seed=9,rough=0.5,flat=1.4,bias=0})
 if k=="raw" then marbling(c,m,fat,{{{6,13},{10,12},{12,14},{17,12}},{{9,9},{13,10},{15,9}}}) I.on(c,R.bone,4,{{17,10},{18,10},{18,11}})
 elseif k=="cooked" then grill(c,m,4) I.on(c,m,5,{{7,10},{8,9},{9,9},{10,9}})
 else wrinkle(c,m,3) I.on(c,fat,2,{{7,11},{15,13},{16,13}}) c:del(12,12) c:del(13,12) end
end
-- 3 ribs
D[3]=function(c,k,md)
 local m=md.m
 local n=(k=="dried") and 3 or 4
 for i=0,n-1 do local x=4+i*((k=="dried") and 6 or 4.6)
  bone(c,{{x+2,5-i*0.2,1.2},{x,11,1.2}}) I.body(c,I.egg(x+2.5,4.5,1.6,1.4,i,0,0.1),R.bone,{seed=i}) end
 local poly= k=="dried" and {{1,11},{5,9},{10,11},{15,9},{21,10},{22,14},{17,13},{14,16},{9,15},{4,18},{2,15}}
   or {{1,10},{8,9},{16,9},{22,10},{22,15},{19,19},{15,18},{11,20},{7,19},{3,20},{1,16}}
 I.body(c,poly,m,{seed=13,rough=0.6,flat=1.3})
 for i=0,3 do local x=5+i*4.6
  c:path({{x+1,10},{x-1,19}},m,1) c:path({{x+2,10},{x,19}},(k=="raw") and md.fat or m,(k=="raw") and 3 or 4) end
 if k=="cooked" then I.on(c,m,5,{{3,11},{4,11},{8,11},{12,11},{17,11}}) elseif k=="dried" then wrinkle(c,m,11) end
end
-- 4 chunks on a stick
D[4]=function(c,k,md)
 local m=md.m
 I.t(c,{{1,23,0.9},{23,2,0.9}},R.wood,{grain=3})
 local sh=(k=="dried") and 0.72 or 1
 local ch={{7,17,11},{12.5,12.5,23},{18,7,37}}
 for i,p in ipairs(ch) do local x,y=p[1],p[2]
  local poly=I.egg(x,y,4.2*sh,3.8*sh,p[3],0.5,(k=="raw") and 0.12 or 0.25)
  I.body(c,poly,m,{seed=p[3],rough=0.7,flat=1.2,size=2})
  if k=="raw" then c:path({{x-2,y-1},{x,y-2},{x+1,y-2}},md.fat,3)
  elseif k=="cooked" then c:path({{x-2,y+1},{x+1,y-2}},m,1) c:path({{x,y+2},{x+3,y-1}},m,1) I.on(c,m,5,{{x-2,y-1},{x-1,y-2}})
  else wrinkle(c,m,i) end
 end
 c:path({{21,4},{23,2}},R.pale,4)
end
-- 5 hand sized strips on a leaf
D[5]=function(c,k,md)
 local m=md.m
 I.s(c,{{1,17},{5,11},{12,9},{19,8},{23,5},{22,14},{18,19},{10,22},{4,21}},R.green,{grain=0.12})
 c:path({{2,18},{10,16},{17,13},{22,7}},R.moss,5,true)
 local th=(k=="dried") and 1.3 or ((k=="cooked") and 1.9 or 2.2)
 local st={ {{4,15,th*0.8},{8,11,th},{13,11,th*0.8},{17,8,th*0.6}}, {{6,18,th*0.7},{11,15,th},{15,15,th},{19,11,th*0.6}}, {{10,19,th*0.7},{15,19,th*0.8},{19,15,th*0.6}} }
 if k=="dried" then st={ {{4,15,1.3},{7,11,1.5},{10,13,1},{15,8,1}}, {{6,19,1},{10,15,1.5},{14,17,1.2},{19,11,0.9}}, {{12,20,1},{16,18,1.3},{20,14,0.8}} } end
 for i,s in ipairs(st) do I.t(c,s,m,{grain=99})
  if k=="raw" then c:path({{s[1][1],s[1][2]-1},{s[2][1],s[2][2]-1},{s[3][1],s[3][2]-1}},md.fat,3)
  elseif k=="cooked" then grill(c,m,4) else wrinkle(c,m,i+20) end
 end
end
-- 6 thick joint tied with fibre
D[6]=function(c,k,md)
 local m,fat=md.m,md.fat
 local ry=(k=="dried") and 5.5 or 7.5
 local poly={{4,12-ry*0.6},{9,12-ry},{17,12-ry*1.05},{21,12-ry*0.5},{22,12+ry*0.6},{18,12+ry},{9,12+ry*1.05},{4,12+ry*0.6}}
 for _,p in ipairs(poly) do p[2]=p[2]+2 end
 I.body(c,poly,m,{seed=17,rough=0.6,flat=1.1,cx=13,ry=ry+1,rx=12})
 local face=I.egg(5.5,14,3.4,ry*0.72,5,0,0.08)
 I.f(c,face,fat,(k=="dried") and 2 or 3) I.f(c,I.egg(5.7,14.2,2,ry*0.45,8,0,0.1),m,(k=="raw") and 4 or 3) I.on(c,R.bone,4,{{5,14},{6,14}})
 if k=="cooked" then grill(c,m,5) I.on(c,m,5,{{9,14-ry+1},{10,14-ry+1},{14,14-ry+1},{15,14-ry+2}}) elseif k=="dried" then wrinkle(c,m,6) end
 for _,x in ipairs{11,17} do c:path({{x+1,14-ry-0.5},{x-1,12},{x-1,14+ry*0.5},{x,14+ry}},R.straw,4) c:path({{x+2,14-ry},{x,12},{x,14+ry*0.5},{x+1,14+ry}},R.straw,2) end
 c:path({{12,14-ry},{13,14-ry-2},{15,14-ry-3}},R.straw,3) c:put(11,floor(14-ry-2),R.straw,4,false,c.seq)
end
for name,k in pairs{meat="raw",cooked_meat="cooked",dried_meat="dried"} do
 I.item(name,24,24,function(c,v) D[v](c,k,MODE[k]) end)
end

-- crabs: raw keeps mud colours, cooked turns red-orange and lies legs tucked
local CB={ -- body rx, ry, claw left, claw right, leg reach, legs
 {5.5,3.6,3.0,2.8,4.5,3},{6.5,4.6,2.4,2.4,3.5,3},{5,3.2,4.4,2,4,3},{4,3.8,2.2,2.2,7,3},{7,4,2.6,2.6,3,3},{5,4.4,3.4,2.2,3.5,3}}
local function pincer(c,x,y,s,dir,rm)
 -- palm with two fingers and a clear V gap, opening upward and inward
 I.body(c,I.egg(x,y,s*0.95,s*0.85,3+floor(x),0,0.06),rm,{seed=floor(x)})
 I.s(c,{{x-dir*s*0.95,y},{x-dir*s*0.8,y-s*2},{x-dir*s*0.1,y-s*0.7}},rm,{base=4})
 I.s(c,{{x+dir*s*0.2,y-s*0.6},{x+dir*s*1.0,y-s*1.8},{x+dir*s*0.95,y}},rm,{base=3})
end
local function crab(c,v,ck)
 local b=CB[v] local rm=ck and R.crabc or ((v==6) and R.bleach or R.crabr)
 local cy=ck and 12 or 15
 if v==6 then I.s(c,{{2,20},{7,18},{17,18},{22,20},{18,23},{6,23}},R.green,{grain=0.15}) end
 local rx,ry,reach=b[1],b[2],b[5]
 for side=-1,1,2 do for i=0,2 do
  local sx,sy=12+side*(rx-1.5),cy-1+i*1.6
  local kx,ky=12+side*(rx+reach*(ck and 0.55 or 0.8)+((i==1) and 1 or 0)),cy-2+i*3+(ck and 1 or 0)
  local ex,ey=kx+side*(ck and -1 or 1),ky+(ck and 2 or ((v==4) and 4 or 3))
  c:path({{sx,sy},{kx,ky}},rm,(side<0) and 4 or 3,true) c:path({{kx,ky},{ex,ey}},rm,(side<0) and 3 or 2,true)
 end end
 local body=I.egg(12,cy,rx,ry,v*5,0,(v==5) and 0.14 or 0.04)
 if v==2 then body={{5,14},{7,11},{9,12},{12,9},{15,12},{17,11},{19,14},{17,18},{12,20},{7,18}} end
 if not ck then
  local ax=rx+1.5
  c:path({{12-rx+1,cy-1},{12-ax,cy-4},{12-ax,cy-6}},rm,4) c:path({{12+rx-1,cy-1},{12+ax,cy-4},{12+ax,cy-6}},rm,2)
  pincer(c,12-ax,cy-6,b[3],1,rm) pincer(c,12+ax,cy-6,b[4],-1,rm)
  for _,x in ipairs{10,14} do c:path({{x,cy-ry},{x,cy-ry-2}},rm,3) c:put(x,floor(cy-ry-3),R.black,1,false,c.seq) end
 end
 I.body(c,body,rm,{seed=v,rough=0.45})
 if ck then
  -- claws lie spread and low in front, pale scorched tips
  for _,q in ipairs{{-1,b[3]},{1,b[4]}} do local d,sz=q[1],q[2]*0.95
   local x,y=12+d*(rx+1.6),cy+ry+3.2
   c:path({{12+d*(rx-1),cy+1},{12+d*(rx+3),cy+2},{x+d,y-1}},rm,(d<0) and 4 or 3)
   pincer(c,x,y,sz,-d,rm)
   I.on(c,R.pale,5,{{floor(x+d*sz*0.8),floor(y-sz*1.5)},{floor(x-d*sz*0.6),floor(y-sz*1.6)}})
  end
  for _,x in ipairs{10,14} do I.on(c,R.black,1,{{x,floor(cy-ry+1)}}) I.on(c,R.cream,4,{{x,floor(cy-ry)}}) end
 end
 if v==1 or v==3 then c:path({{9,cy-1},{12,cy+1},{15,cy-1}},rm,2) end
 if v==5 then for _,p in ipairs{{8,cy-1},{11,cy-2},{15,cy},{13,cy+2},{16,cy-1}} do I.on(c,rm,5,{p}) I.on(c,rm,1,{{p[1]+1,p[2]+1}}) end end
 if v==4 then c:path({{12,cy-3},{12,cy+3}},rm,2) end
 I.on(c,rm,5,{{9,cy-2},{10,cy-2},{9,cy-1}})
end
I.item("crab",24,24,function(c,v) crab(c,v,false) end)
I.item("cooked_crab",24,24,function(c,v) crab(c,v,true) end)
