dofile("D:/Monkey Island/art-lab/6-food-and-luggage/h.lua")
local I,R,L=I,R,L
local floor,sin=math.floor,math.sin
local function hex(t) local r={} for i,h in ipairs(t) do r[i]=L.hex(h) end return r end
R.tin=hex{"343a48","6a7589","9ba7b6","cbd0c2","f4eeda"}
R.rtin=hex{"2e1f16","5c2f22","803f22","a2592a","c45a2a"}
-- an upright cylinder, lit from the upper left. dent = {y,depth,side}
local function cyl(c,cx,top,bot,half,rm,o)
 o=o or {}
 local id=c:part()
 for y=top,bot do for x=0,c.w-1 do
  local h=half
  local d=o.dent
  local lo,hi=cx-h,cx+h
  if d then local k=math.max(0,d[2]-math.abs(y-d[1])) if d[3]<0 then lo=lo+k else hi=hi-k end end
  local u=(x+0.5-cx)/h
  local yb=bot-u*u*1.6
  if x+0.5>=lo and x+0.5<=hi and y<=yb+0.6 then
   local t= u<-0.75 and 3 or (u<-0.35 and 5 or (u<0.15 and 4 or (u<0.55 and 3 or (u<0.82 and 2 or 1))))
   if o.matte and t==5 then t=4 end
   if y>=yb-0.5 then t=math.max(1,t-1) end
   c:put(x,y,rm,t,false,id) end
 end end
end
local function lid(c,cx,y,rx,ry,rm,open)
 I.f(c,I.egg(cx,y,rx+0.4,ry+0.4,2,0,0),rm,4) I.f(c,I.egg(cx,y,rx-1,ry-0.8,3,0,0),rm,open and 1 or 3)
 I.on(c,rm,5,{{floor(cx-rx+1),floor(y-1)},{floor(cx-rx+2),floor(y-ry+0.5)}})
end
-- label band follows the curve of the can
local function band(c,cx,y1,y2,half,rm,torn,seed)
 c:each(function(x,y,p)
  local u=(x+0.5-cx)/half local yy=y-(1-u*u)*1.5
  if yy>=y1 and yy<y2 and math.abs(u)<=1.02 then
   if torn and L.noise(x,y,3,seed or 4)<torn then return end
   p.r=rm p.t=math.max(2,math.min(#rm,p.t)) end end)
end
local function emblem(c,x,y,rm,t) I.on(c,rm,t,{{x,y},{x+1,y},{x+2,y-1},{x-1,y-1},{x,y+1},{x+1,y+1},{x-2,y-2},{x+3,y-2}}) end
local function rust(c,seed,amt) c:each(function(x,y,p) if L.noise(x,y,2.6,seed)>1-amt then p.r=R.rtin p.t=math.max(2,p.t) end end) end
local function sand(c,seed) c:foot(4,19,22,R.sand,seed,3) end
local function can(c,v,empty)
 if v==6 then -- flat oval tin
  I.body(c,{{3,13},{21,13},{21,18},{18,21},{6,21},{3,18}},R.tin,{seed=2,rough=0.2,flat=1.3})
  I.f(c,I.egg(12,13,9.6,4.6,2,0,0),R.tin,4)
  if empty then I.f(c,I.egg(12,13.4,8,3.4,3,0,0),R.tin,2) I.patch(c,{{3,13},{21,13},{21,19},{3,19}},R.tin,0)
   I.f(c,I.egg(12,14,6,2.2,4,0,0.1),R.black,2) I.s(c,{{16,9},{23,4},{24,7},{20,11}},R.tin,{base=4}) c:path({{19,10},{21,8}},R.steel,2)
  else I.f(c,I.egg(12,13,7.6,3.2,3,0,0),R.red,3) I.on(c,R.red,4,{{6,12},{7,11},{8,11},{9,11}}) c:path({{13,13},{16,12},{17,13},{15,14},{13,13}},R.tin,5) c:path({{9,13},{13,13}},R.tin,3) end
  band(c,12,17,20,9.5,R.blue) I.on(c,R.blue,5,{{5,17},{6,18}})
  return
 end
 local tin=(v==4) and R.burnt or ((v==5) and R.bleach or R.tin)
 local half,top=6.5,6
 if v==3 then half,top=7.2,7 elseif v==1 then half,top=5.6,5 end
 local dent=(v==2) and {14,3,1} or ((v==4) and {10,2,-1} or nil)
 if empty and v==2 then top=9 dent={15,4,1} end
 if empty and v==4 then top=8 end
 cyl(c,12,top,21,half,tin,{dent=dent,matte=v==4 or v==5})
 -- rims
 c:each(function(x,y,p) if y==top+1 or y==19 then p.t=math.max(1,p.t-1) end end)
 if v==1 then band(c,12,9,17,half,R.cream) band(c,12,14,16,half,R.red) emblem(c,11,12,R.blue,3)
 elseif v==2 then band(c,12,10,16,half,R.red,0.28,9) rust(c,5,0.33) c:crack({{15,11},{16,14},{14,17}},-1)
 elseif v==3 then band(c,12,9,18,half,R.cream,0.42,6) c:each(function(x,y,p) if p.r==R.cream and y>13 then p.r=R.teal end end) I.s(c,{{4,13},{2,17},{3,20},{5,17},{6,14}},R.cream,{base=4})
 elseif v==4 then band(c,12,10,15,half,R.dried,0.45,3) I.on(c,R.amber,3,{{9,16},{10,17},{14,12}}) I.on(c,R.rtin,4,{{7,9},{8,8}})
 else band(c,12,10,17,half,R.teal,0.3,8) c:crack({{9,8},{9,20}},1) c:path({{7,8},{17,8}},tin,2) c:path({{7,18},{17,18}},tin,2) end
 if v==5 then I.strokes(c,7,5,2,1,0,1) end
 lid(c,12,top,half-0.4,2.4,tin,empty)
 if empty then
  local jag={{7,top},{8,top-3},{10,top-1},{11,top-3},{12,top-1}}
  if v==1 then I.s(c,{{13,top-1},{15,top-7},{20,top-6},{18,top-1}},tin,{base=4}) c:path({{15,top-5},{18,top-4}},tin,2)
  elseif v==2 then c:path(jag,R.rtin,4) c:path({{15,top},{18,top-4},{20,top-3}},tin,3)
  elseif v==3 then I.s(c,{{12,top},{13,top-5},{18,top-7},{19,top-3},{16,top}},tin,{base=4}) I.on(c,R.black,2,{{15,top-4},{16,top-4}})
  elseif v==4 then c:path(jag,R.burnt,4) c:path({{13,top-1},{16,top-3},{17,top}},R.burnt,5)
  else I.f(c,I.egg(12,top,4,1.4,4,0,0.1),R.sand,3) end
 else
  if v==1 then c:path({{11,top},{13,top-1},{14,top}},R.steel,2)
  else I.on(c,tin,2,{{11,top},{12,top},{13,top-1}}) end
 end
 if v==4 then c:path({{9,top-1},{8,top-3}},R.black,4,true) end
 if v==5 then sand(c,7) end
 if v==2 then c:foot(5,18,22,R.moss,4,2) end
end
getmetatable(L.canvas(1,1)).__index.strokes_dummy=function() end
I.item("can",24,24,function(c,v) can(c,v,false) end)
I.item("empty_can",24,24,function(c,v) can(c,v,true) end)
I.item("bottle",24,24,function(c,v)
 local g=({R.glass,R.brownglass,R.teal,R.burnt,R.frost,R.tin})[v]
 if v==6 then -- hip flask
  I.body(c,{{5,9},{8,8},{16,8},{19,9},{20,13},{19,21},{15,22},{8,22},{5,20},{4,14}},R.tin,{seed=6,rough=0.2,flat=1.4})
  I.s(c,{{9,4},{15,4},{15,8},{9,8}},R.steel,{base=3}) I.s(c,{{10,2},{14,2},{14,4},{10,4}},R.tin,{base=4})
  I.f(c,{{5,13},{20,13},{19,19},{5,19}},R.leather,4) I.on(c,R.leather,5,{{6,14},{7,14},{6,15}}) c:path({{6,14},{19,14}},R.pale,3) c:path({{6,18},{18,18}},R.pale,2) c:path({{15,3},{19,5},{19,9}},R.leather,3)
  return end
 local P={{{10,2},{14,2},{14,7},{17,11},{17,21},{15,22},{9,22},{7,21},{7,11},{10,7}},
  {{10,2},{14,2},{14,8},{16,10},{16,21},{14,22},{10,22},{8,21},{8,10},{10,8}},
  {{10,3},{14,3},{14,9},{19,13},{19,19},{16,22},{8,22},{5,19},{5,13},{10,9}},
  {{10,6},{11,8},{12,5},{14,7},{14,9},{18,13},{17,21},{14,22},{9,22},{6,20},{7,12},{10,9}},
  {{9,3},{14,3},{14,7},{18,9},{18,20},{16,22},{8,22},{6,20},{6,9},{9,7}}}
 I.s(c,P[v],g,{base=3,grain=0})
 local half=({5,4,7,5.6,6})[v]
 c:each(function(x,y,p) local u=(x+0.5-12)/half if y>8 then p.t=u<-0.7 and 3 or (u<-0.4 and 5 or (u<0.2 and 3 or (u<0.65 and 2 or 1))) end end)
 c:path({{9,12},{9,19}},g,5) c:path({{11,3},{11,6}},g,5)
 local cap=({R.blue,R.rtin,R.wood,nil,R.pale})[v]
 if cap then I.s(c,{{10,1},{14,1},{14,3},{10,3}},cap,{base=4}) end
 if v==1 then band(c,12,12,17,half,R.cream) band(c,12,15,16,half,R.red) emblem(c,11,13,R.blue,3)
 elseif v==2 then band(c,12,13,18,half,R.pale2,0.35,4) I.on(c,R.rtin,3,{{14,14},{14,15}})
 elseif v==3 then band(c,12,13,19,half,R.cream,0.45,12) I.s(c,{{18,15},{22,18},{21,21},{19,18}},R.cream,{base=4}) c:path({{8,11},{16,11}},R.rope,4) c:path({{14,11},{17,14}},R.rope,3)
 elseif v==4 then I.on(c,R.amber,3,{{13,16},{14,17},{8,19}}) c:path({{13,9},{11,13},{13,15},{12,19}},R.black,1) band(c,12,13,15,half,R.dried,0.4,5) c:path({{9,11},{9,14}},g,5)
 else I.strokes(c,9,3,1,1,0,1) c:path({{10,3},{13,3}},R.rope,3) c:foot(3,20,22,R.sand,2,4) c:path({{8,14},{10,12}},R.frost,5) end
end)
