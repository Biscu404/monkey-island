dofile("D:/Monkey Island/art-lab/6-food-and-luggage/h.lua")
R.cooked={L.hex("2e1f16"),L.hex("5c2f22"),L.hex("803f22"),L.hex("a2592a"),L.hex("b48854")}
local I,R,L=I,R,L
local floor=math.floor
-- body profile: list of {x, top, bottom} relative to the spine
local function lerp(p,x)
 for i=1,#p-1 do local a,b=p[i],p[i+1]
  if x>=a[1] and x<=b[1] then local t=(x-a[1])/(b[1]-a[1]) return a[2]+(b[2]-a[2])*t, a[3]+(b[3]-a[3])*t end end
end
-- s: prof, cy, slope, tail{h,len,fork}, fins list of polys {x, dy} (dy relative to spine), mark, eye, jaw
local function fish(c,s,cooked)
 local function sy(x) return s.cy+(x-12)*s.slope+(s.wave and math.sin(x/3.5)*s.wave or 0) end
 local function P(poly) local o={} for _,p in ipairs(poly) do o[#o+1]={p[1],sy(p[1])+p[2]} end return o end
 local finrm = cooked and R.burnt or R.raw
 for _,f in ipairs(s.fins or {}) do local id=I.f(c,P(f),finrm,cooked and 4 or 2) end
 local tx=s.prof[#s.prof][1]
 if s.tail then local h,len,fk=s.tail[1],s.tail[2],s.tail[3]
  I.s(c,P{{tx-1,-1},{tx+len,-h},{tx+len-fk,0},{tx+len,h},{tx-1,1}},finrm,{base=cooked and 3 or 3,grain=0.25}) end
 local id=c:part()
 local x0=s.prof[1][1]
 for x=floor(x0),floor(tx) do
  local t,b=lerp(s.prof,x+0.5)
  if not t then t,b=lerp(s.prof,x+0.01) end
  if t then
   local yy=sy(x+0.5)
   local y1,y2=floor(yy+t+0.5),floor(yy+b+0.5)-1
   for y=y1,y2 do
    local v=(y-y1+0.5)/math.max(1,y2-y1+1)
    local rm,tone
    if cooked then
     rm=R.cooked tone=(y==y1) and 5 or (v<0.55 and 4 or (v<0.85 and 3 or 2))
     if (x+y)%5==0 and x>x0+4 and v>0.15 and v<0.85 then tone=1 end
    else
     if v<0.36 then rm=R.raw tone=(y==y1) and 4 or 3
     elseif v<0.64 then rm=R.raw tone=4 if v<0.45 and (x+y)%2==0 then tone=3 end
     else rm=R.belly tone=(y==y2) and 3 or 4 end
     if L.hash(x,y,5)<0.07 and v>0.3 then tone=tone+1 end
    end
    c:put(x,y,rm,tone,false,id)
    if s.mark and x>x0+4 then local m,mt=s.mark(x,y,v,cooked) if m then c:put(x,y,m,mt,false,id) end end
   end
  end
 end
 for _,f in ipairs(s.front or {}) do I.f(c,P(f),finrm,cooked and 3 or 3) end
 local ex=x0+(s.eye or 3)
 local ey=floor(sy(ex)-1)
 -- gill and mouth
 local gx=floor(ex+2.5)
 I.on(c,cooked and R.burnt or R.raw,2,{{gx,ey},{gx+1,ey+1},{gx+1,ey+2},{gx,ey+3}})
 if cooked then I.on(c,R.cream,3,{{floor(ex),ey}}) I.on(c,R.burnt,1,{{floor(ex)+1,ey}})
 else I.on(c,R.black,1,{{floor(ex),ey},{floor(ex)+1,ey}}) I.on(c,R.cream,5,{{floor(ex),ey-1}}) end
 I.on(c,cooked and R.burnt or R.raw,1,{{floor(x0),floor(sy(x0)+1)},{floor(x0)+1,floor(sy(x0)+1)}})
 return sy
end
local function stripes(step,w) return function(x,y,v,ck) if (x%step)<w and v<0.66 and not ck then return R.raw,(v<0.36) and 1 or 2 end end end
local function spots(x,y,v,ck) if v<0.66 and ((x//2)*3+(y//2)*5)%5==0 and (x+y)%2==0 or (x%4==0 and (y+x//4)%3==0) then if ck then return R.burnt,4 end return R.raw,1 end end

local F={ -- [v] = {small, big}
{ {cy=13,slope=0.22,prof={{2,0,1},{5,-2.5,2.5},{9,-3.5,3.5},{13,-3,3},{19,-0.8,1}},tail={4.5,4,2.5},
    fins={{{9,-3},{13,-6},{13,-2}},{{11,2},{15,6},{14,2}}},eye=2},
  {cy=12,slope=0.14,prof={{1,0,1},{4,-4,3},{9,-6.5,6},{14,-5,4.5},{19,-1.2,1.4}},tail={7,4,4},
    fins={{{8,-5},{10,-10},{14,-4}},{{9,5},{13,10},{14,3}},{{15,-3},{17,-6},{18,-2}},{{15,3},{17,6},{18,2}}},front={{{9,0},{15,3},{10,2}}},eye=3} },
{ {cy=13,slope=0.15,prof={{3,0,1.5},{6,-4,3.5},{10,-6,5.5},{14,-5,4.5},{18,-1.5,1.5}},tail={4.5,4,1},
    fins={{{8,-5},{10,-9},{16,-6},{15,-3}},{{10,4},{14,8},{15,3}}},front={{{8,1},{12,3},{9,4}}},eye=3},
  {cy=13,slope=0.08,prof={{1,0,3},{3,-4,5},{8,-7.5,7},{13,-6.5,6},{19,-2.5,2.5}},tail={5.5,3.5,0},
    fins={{{6,-6},{9,-10},{11,-8},{13,-10},{17,-6},{17,-3}},{{11,5},{16,9},{18,3}}},front={{{9,0},{14,1},{13,4},{10,4}}},eye=3,
    mark=function(x,y,v,ck) if L.noise(x,y,3,8)>0.64 and v<0.66 then if ck then return R.burnt,4 end return R.raw,2 end end} },
{ {cy=12,slope=0.3,prof={{1,0,1},{5,-2,2.5},{10,-3.5,3.5},{15,-3,2.5},{19,-1,1}},tail={4,4,2},
    fins={{{11,-3},{14,-6},{15,-2}},{{12,3},{15,6},{16,2}}},mark=stripes(3,1),eye=3},
  {cy=12,slope=0.24,prof={{0,0.5,1.5},{3,-1.5,2.5},{7,-3.5,4},{14,-3.5,4},{20,-1.2,1.2}},tail={5,3.5,3},
    fins={{{9,-3},{10,-7},{13,-3}},{{15,-3},{17,-6},{18,-2}},{{14,3},{17,7},{18,2}}},mark=stripes(4,2),eye=4,
    front={{{0,1},{6,2},{5,3}}}} },
{ {cy=13,slope=0.25,prof={{1,0,0.6},{7,-0.8,0.8},{9,-2,2},{15,-2,2},{19,-0.8,1}},tail={3.5,4,2},
    fins={{{14,-1.5},{17,-4},{17,-1}},{{14,1.5},{17,4},{17,1}}},eye=9},
  {cy=12,slope=0.1,prof={{2,-0.5,1},{4,-3,3},{8,-4.5,4},{12,-3.5,3.5},{16,-1,1.5}},tail=nil,
    fins={{{6,-2},{11,-9},{13,-6},{15,-2},{15,0},{9,0}},{{6,2},{9,3},{14,8},{15,4},{14,2}},{{15,0},{19,0},{23,4},{23,5},{18,2},{15,1}}},eye=3,
    mark=function(x,y,v,ck) if v>0.55 and x<12 and not ck then return R.belly,4 end if L.hash(x,y,3)<0.08 and not ck then return R.belly,3 end end} },
{ {cy=13,slope=0.12,prof={{3,0,1.5},{6,-3,3},{10,-4.5,4},{14,-3.5,3.5},{18,-1.5,1.5}},tail={4,4,1},
    fins={{{7,-4},{9,-7},{15,-4}},{{10,3},{13,7},{15,2}}},mark=spots,eye=3},
  {cy=14,slope=0.1,prof={{2,0,2},{4,-4,3},{8,-5,4.5},{13,-4,4},{19,-1.2,1.5}},tail={6,4,3},
    fins={{{5,-3},{9,-13},{13,-11},{17,-4},{15,-2}},{{10,3},{13,8},{15,2}}},mark=spots,eye=3,
    front={{{7,1},{13,4},{8,3}}}} },
}
F[6]={F[1][1],F[2][2]}
local function leaf(c,v,big)
 I.s(c,{{1,18},{4,13},{10,11},{17,11},{23,7},{22,15},{18,20},{11,22},{5,21}},R.green,{grain=0.15})
 c:path({{2,18},{8,17},{15,15},{22,8}},R.moss,5,true)
 for _,p in ipairs{{{8,17},{10,21}},{{13,16},{17,19}},{{10,16},{9,12}},{{16,14},{15,11}}} do c:path(p,R.green,2) end
end
local function ray(c,cooked)
 local m=cooked and R.cooked or R.raw
 I.t(c,{{15,14,1.2},{19,17,0.9},{23,17,0.6}},m,{grain=99})
 I.s(c,{{2,12},{7,9},{11,5},{15,3},{14,9},{19,11},{17,14},{18,18},{12,17},{8,21},{7,16}},m,{base=cooked and 3 or 3,grain=0.05})
 c:path({{4,12},{10,11},{17,14}},m,cooked and 2 or 2)
 if cooked then for _,p in ipairs{{{9,8},{14,13}},{{7,12},{11,17}},{{12,6},{14,9}}} do c:path(p,m,1) end
 else for _,p in ipairs{{11,8},{13,11},{10,14},{9,17},{12,7}} do I.on(c,R.belly,3,{p}) end c:path({{8,20},{12,17},{17,17}},R.belly,3) end
 I.on(c,cooked and R.cream or R.black,cooked and 3 or 1,{{5,10},{5,13}}) I.on(c,R.black,1,{{6,10},{6,13}})
end
local function bigfix(c,v,cooked)
 if v==1 and not cooked then for _,p in ipairs{{15,8},{17,10},{16,17},{18,15}} do c:put(p[1],p[2]+0,R.yellow,3,false,c.seq) end end
end
local function make(name,which,cooked)
 I.item(name,24,24,function(c,v)
  local s=F[v][which]
  if v==6 and not cooked then leaf(c,v) end
  if v==6 and cooked then I.t(c,{{1,22,1},{8,17,1},{16,13,1},{23,8,0.7}},R.wood,{grain=3}) end
  if v==4 and which==2 then ray(c,cooked) return end
  local spine=fish(c,s,cooked)
  if which==2 then bigfix(c,v,cooked) end
  if v==6 and cooked then I.t(c,{{1,22,1},{4,19,1}},R.wood) c:path({{19,11},{23,8}},R.wood,4) I.on(c,R.wood,4,{{2,21},{3,20}}) end
 end)
end
make("fish",1,false) make("big_fish",2,false) make("cooked_fish",1,true) make("cooked_big_fish",2,true)
