dofile("D:/Monkey Island/art-lab/5-tools-and-materials/items.lua")
local I=I
local WOOD={R.wood,R.wood,R.wood,R.wood,R.bleach,R.jungle}
local CUT={R.pale,R.pale,R.pale,R.pale,R.bleach,R.pale}
I.item("branch",24,24,function(c,v)
 local w=WOOD[v]
 local function leaf(x,y,a,l) c:leaf(x,y,a,l,2.2,R.green) end
 if v==1 then I.t(c,{{3,21,2},{9,16,1.7},{13,12,1.4},{20,6,0.9}},w,{grain=3}) I.t(c,{{11,14,1.3},{10,9,1},{8,4,0.8}},w) I.t(c,{{15,10,1},{20,12,0.7}},w)
 elseif v==2 then I.t(c,{{3,19,1.8},{10,19,1.7},{15,14,1.4},{17,7,1},{21,4,0.8}},w,{grain=3}) leaf(16,10,-2.6,8) leaf(17,11,-0.2,6)
 elseif v==3 then I.t(c,{{3,18,1.5},{21,10,1.2}},w) I.t(c,{{4,22,1.5},{21,13,1.2}},R.dead) I.t(c,{{3,14,1.2},{20,8,1}},R.dead) I.t(c,{{6,20,1.4},{20,16,1}},w)
  I.wrap(c,{11,9},{14,21},0,1,1.6,R.straw)
 elseif v==4 then I.t(c,{{3,21,2.3},{8,18,2},{11,13,2.6},{14,10,1.6},{20,8,1.3}},w,{grain=2}) I.t(c,{{11,13,1.3},{7,8,1}},w) I.t(c,{{16,9,1},{17,3,0.8}},w)
  I.px(c,R.pale,4,{{6,6}}) c:crack({{11,13},{12,12}},-2) c:cap(20.5,8,1.6,1.6)
 elseif v==5 then I.t(c,{{2,20,2.4},{8,17,1.6},{14,17,1.4},{19,11,1.3},{22,9,1}},w,{grain=4}) I.t(c,{{8,17,1.2},{9,10,1},{13,7,0.7}},w)
  c:crack({{4,20},{10,17}},-1) I.px(c,R.sand,4,{{14,19},{15,19},{16,19}},true)
 else I.t(c,{{4,22,2.4},{9,15,2},{15,11,1.6},{18,4,1}},w,{grain=3}) I.t(c,{{15,11,1.2},{21,13,0.9}},w) c:moss{seed=4,amount=0.5,depth=3,size=2}
  I.px(c,R.green,4,{{8,14},{9,13}}) I.px(c,R.jungle,5,{{11,13},{5,19}}) end
end)

I.item("log",24,24,function(c,v)
 local w=WOOD[v]
 local function log(a,b,r,o)
  I.t(c,{{a[1],a[2],r},{b[1],b[2],r}},w,{grain=(o and o.grain) or 4,square=false})
  c:cap(b[1],b[2],r*0.72,r*0.95,{ramp=CUT[v]})
 end
 if v==2 then -- split: half a log, pale flat face up
  I.f(c,{{2,16},{15,8},{23,11},{10,20}},CUT[v],4)
  I.f(c,{{2,16},{10,20},{10,23},{4,21}},w,3)
  I.f(c,{{10,20},{23,11},{21,16},{10,23}},w,2)
  c:path({{5,16},{16,10}},CUT[v],3) c:path({{9,18},{20,11}},CUT[v],3) c:path({{7,16},{12,13}},CUT[v],5) c:path({{10,22},{20,15}},w,1)
  I.px(c,CUT[v],3,{{2,15},{14,7},{15,7},{23,10}})
 elseif v==3 then log({5,19},{16,13},5.2) c:moss{seed=2,amount=0.75,depth=4,size=3} c:cap(16,13,3.6,4.8,{ramp=CUT[v]})
  for _,p in ipairs{{6,13},{11,9},{15,21}} do I.f(c,I.blob(p[1],p[2],3,1.8,p[1],7,0.05),R.cream,4) I.px(c,R.rust,3,{{p[1]-1,p[2]+1},{p[1],p[2]+1},{p[1]+1,p[2]+1}}) end
 elseif v==6 then log({6,17},{14,13},7) c:moss{seed=8,amount=0.5,depth=4,size=2} I.t(c,{{4,20,1.5},{1,23,0.8}},w) I.t(c,{{11,19,1.5},{14,23,0.8}},w) I.px(c,R.cream,4,{{7,14},{8,13}}) I.px(c,R.rust,4,{{8,14}})
 else
  log({5,18},{17,11},5.6)
  if v==1 then I.t(c,{{9,12,1.6},{8,7,1.2}},w) c:cap(8,7,1.4,1.2) c:crack({{5,17},{12,13}}) end
  if v==4 then I.s(c,{{7,18},{14,10},{16,12},{13,17},{8,21}},R.pale,{base=3,grain=0.2}) c:crack({{8,19},{13,13}},-1) c:crack({{5,15},{8,13}},-2) end
  if v==5 then c:crack({{4,19},{13,14}},-2) c:crack({{8,21},{15,16}},-1) c:crack({{6,15},{11,12}},-1) I.t(c,{{10,12,1.4},{6,8,0.8}},w) I.px(c,R.sand,4,{{3,21},{4,22},{5,22},{6,23},{7,23}}) end
  if v==6 then c:moss{seed=8,amount=0.4,depth=3,size=2} I.px(c,R.jungle,5,{{7,14},{8,14},{11,12}}) I.px(c,R.cream,4,{{13,19},{14,18}}) I.px(c,R.rust,4,{{12,19}}) end
 end
end)

I.item("plank",24,24,function(c,v)
 local w=WOOD[v] local top=(v==5 and R.bleach) or (v==6 and R.jungle) or R.pale
 local function board(x,y,len,rise,wid,th,o)
  o=o or {}
  rise=math.floor(rise*0.7) len=len+1 th=math.max(th,3)
  local front={{x,y},{x+len,y-rise},{x+len,y-rise+th},{x,y+th}}
  local face={{x,y},{x+wid*0.5,y-wid},{x+len+wid*0.5,y-rise-wid},{x+len,y-rise}}
  I.f(c,front,w,3)
  I.f(c,face,top,o.base or 4)
  c:line(x+wid*0.5,y-wid,x+len+wid*0.5-1,y-rise-wid,top,5)
  c:line(x+3,y-wid*0.45,x+len-2,y-rise-wid*0.45,top,3)
  I.f(c,{{x+len,y-rise},{x+len+wid*0.5,y-rise-wid},{x+len+wid*0.5,y-rise-wid+th},{x+len,y-rise+th}},R.pale,2)
  c:line(x,y,x+len-1,y-rise,w,(top==R.jungle) and 4 or 2)
  if o.bark then c:line(x,y+th-0.5,x+len,y-rise+th-0.5,R.wood,2) c:line(x+wid*0.6,y-wid,x+len+wid*0.6,y-rise-wid,R.wood,2) I.px(c,R.moss,3,{{math.floor(x+6),math.floor(y+th-3)},{math.floor(x+7),math.floor(y+th-3)}}) end
  I.px(c,R.iron,1,{{math.floor(x+3),math.floor(y-1)}})
 end
 if v==1 then board(2,14,15,6,5,3) board(4,20,15,6,5,3)
 elseif v==2 then board(2,18,15,8,7,5) c:crack({{8,12},{13,9}},-2)
 elseif v==3 then board(3,21,15,5,5,2) board(2,16,15,5,5,2) board(4,11,14,4,5,2)
 elseif v==4 then board(2,15,16,7,5,3,{bark=true}) board(4,21,15,6,4,3,{bark=true})
 elseif v==5 then board(2,19,16,9,4,3) board(5,21,14,3,4,3) c:crack({{8,14},{13,11}},-2) c:crack({{15,16},{19,15}},-1) I.px(c,R.iron,4,{{17,8},{17,7}}) I.px(c,R.rust,3,{{17,9}})
 else board(2,17,16,7,6,4,{base=3}) board(3,21,11,1,3,2,{base=3}) I.px(c,R.green,4,{{9,11},{10,11},{10,12},{16,9}}) I.px(c,R.jungle,5,{{7,14},{12,10}}) end
end)

I.item("resin",24,24,function(c,v)
 local rm=R.amber
 local function drop(p,seed) I.s(c,p,rm,{grain=0.06,seed=seed}) end
 local glint
 if v==1 then drop({{7,21},{5,17},{9,13},{11,7},{14,12},{18,16},{17,20},{13,22}}) glint={10,13}
 elseif v==2 then drop({{4,20},{6,15},{10,14},{13,17},{12,21},{7,22}}) drop({{11,21},{13,16},{18,15},{20,19},{17,22}},3) drop({{9,14},{11,11},{14,13},{13,17}},6) glint={7,16}
 elseif v==3 then I.t(c,{{3,21,2.4},{21,13,2}},R.wood,{grain=3}) drop({{7,18},{6,13},{10,10},{15,11},{16,14},{13,16},{13,21},{11,21},{11,17}}) glint={9,12}
 elseif v==4 then rm=R.ochre drop({{3,20},{6,15},{11,12},{17,14},{21,18},{18,22},{9,22}}) c:crack({{11,13},{13,17},{11,21}},-1) I.px(c,R.wood,2,{{16,19},{17,19},{8,19}}) glint={8,16}
 elseif v==5 then rm=R.yellow drop({{6,18},{8,10},{13,6},{17,11},{16,18},{12,22},{8,21}}) c:crack({{13,8},{11,14},{13,20}},1,false) glint={9,11}
 else rm=R.clay drop({{5,19},{7,13},{12,11},{18,13},{19,19},{14,22},{8,22}}) drop({{10,12},{12,6},{14,12}},4) I.px(c,R.char,2,{{14,17},{15,17},{15,18}}) glint={8,15} end
 local gx,gy=glint[1],glint[2]
 I.f(c,I.blob(gx+1,gy+1.5,2.6,3,v,8),rm,4)
 c:path({{gx+7,gy+2},{gx+6,gy+5},{gx+3,gy+7},{gx,gy+7}},rm,2)
 I.px(c,R.fire,5,{{glint[1],glint[2]},{glint[1],glint[2]+1}}) I.px(c,rm,5,{{glint[1]+1,glint[2]}})
end)

I.item("moss",24,24,function(c,v)
 local rm=({R.moss,R.moss,R.leaf,R.green,R.frond,R.olive})[v]
 local function clump(cx,cy,rx,ry,seed)
  local r=L.rng(seed)
  I.f(c,I.blob(cx,cy,rx,ry,seed,11,0.22),rm,3,true)
  for i=1,math.floor(rx*ry*0.5) do
   local x,y=cx+r(-rx,rx)*0.8, cy+r(-ry,ry)*0.8
   local up=(y-cy)/ry+(x-cx)/rx*0.5
   local t=up<-0.35 and 4 or (up<0.3 and 3 or 2)
   if up<0 and i%3==0 then t=5 end
   I.px(c,rm,t,{{math.floor(x),math.floor(y)},{math.floor(x)+1,math.floor(y)}},true)
   I.px(c,rm,t+1,{{math.floor(x),math.floor(y)-1}},true)
  end
 end
 if v==1 then clump(12,16,9,6,3) clump(9,14,5,4,8)
 elseif v==2 then clump(8,17,6,5,5) clump(16,18,6,4,9) clump(13,13,5,4,2)
 elseif v==3 then I.s(c,{{3,19},{7,15},{17,14},{21,18},{18,22},{6,22}},R.stonec,{grain=0.2}) clump(11,14,8,5,12) I.px(c,rm,3,{{7,19},{7,20},{15,19}},true)
 elseif v==4 then clump(12,13,9,6,21) for i,x in ipairs{5,9,13,18} do for d=0,({5,3,7,4})[i] do I.px(c,rm,d<2 and 3 or 2,{{x+(d//3),17+d}},true) end end
 elseif v==5 then I.t(c,{{2,20,2},{22,15,1.7}},R.bleach) clump(9,15,6,4,31) clump(17,13,4,3,7) I.px(c,R.cream,4,{{9,11},{10,11}},true)
 else clump(12,16,10,6,41) I.px(c,R.cream,4,{{7,13},{15,12}},true) I.px(c,R.rust,4,{{7,14},{15,13}},true) end
end)

I.item("husk",24,24,function(c,v)
 local rm=({R.dead,R.dead,R.wood,R.dead,R.bleach,R.jungle})[v]
 local function hairs(pts,seed)
  local r=L.rng(seed)
  for _,p in ipairs(pts) do c:line(p[1],p[2],p[1]+r(-2,2),p[2]+r(-3,1),rm,r()<0.5 and 4 or 2) end
 end
 local function piece(p,seed,inner)
  I.s(c,p,rm,{grain=0.3,seed=seed})
  if inner then I.f(c,inner,R.pale,3) end
 end
 if v==1 then piece({{3,18},{6,11},{13,8},{20,12},{21,18},{15,22},{7,22}},3,{{7,13},{13,10},{18,13},{12,15}}) hairs({{4,17},{6,12},{20,14},{18,11},{13,8}},1)
 elseif v==2 then piece({{2,20},{5,13},{10,16},{11,21},{6,22}},4,{{4,19},{6,15},{8,18}}) piece({{12,21},{13,12},{19,9},{22,15},{19,22}},9,{{15,19},{15,13},{19,12},{18,18}}) hairs({{5,13},{19,9},{13,12}},2)
 elseif v==3 then I.s(c,I.blob(12,16,9,6,5,12,0.28),rm,{grain=0.35}) hairs({{5,14},{8,11},{12,10},{16,11},{19,14},{6,19},{18,19},{11,13},{15,16}},3)
 elseif v==4 then for i=0,4 do c:leaf(12,21,-math.pi/2+(i-2)*0.55,13-math.abs(i-2),2,rm,{soft=false}) end I.wrap(c,{8,18},{16,18},0,1,1.5,R.straw)
 elseif v==5 then piece({{2,17},{10,12},{20,13},{22,17},{14,21},{5,21}},7,{{5,17},{11,14},{18,15},{13,18}}) hairs({{3,17},{21,15},{20,13},{6,20}},4)
 else piece({{4,21},{3,13},{9,6},{17,8},{14,12},{20,19},{14,22}},11,{{6,14},{10,9},{13,10},{9,16}}) hairs({{4,13},{9,7},{17,8},{19,18}},5) I.px(c,R.green,4,{{15,20},{16,20}}) end
end)
