-- helpers for 24x24 tool and material pictures
local D="D:/Monkey Island/art-lab/5-tools-and-materials/"
dofile(D.."lib.lua") L.DIR=D
I={}
local H=L.hex
local function ramp(t) local r={} for i,h in ipairs(t) do r[i]=H(h) end return r end
R.flint=ramp{"171319","1e181e","343a48","45697a","a8ccc8"}
R.head=ramp{"3a2028","5e2a2a","873a30","a95238","d26f50"}
R.iron=ramp{"343a48","45697a","6a7589","9ba7b6","cbd0c2"}
R.stonec=ramp{"292824","46453e","68665c","8a8676","a4a090"}
R.yellow=ramp{"803f22","a2592a","eb9638","ffd56c","f4eeda"}
R.black=ramp{"171319","1e181e","302628","46453e","68665c"}
R.cloth=R.cream
R.bright=ramp{"5e2a2a","873a30","c45a2a","e87828","ffd56c"}
R.teal=ramp{"121f1f","1f4542","37685a","5c8c72","8bc3b0"}
R.blue=ramp{"0e3242","224860","3f8088","64a79f","a8ccc8"}
R.hide=ramp{"453120","5d3f29","8a623c","ae8458","cebd92"}
R.leather=ramp{"2e1f16","453120","5c2f22","803f22","a2592a"}
R.bone=ramp{"75736f","a29c8c","c9c0a6","e0dcc4","f4eeda"}
R.fat=ramp{"9a8d6c","c9c0a6","d9c48f","f4eeda","f4eeda"}
R.meat=ramp{"3a2028","873a30","a95238","d26f50","d9c48f"}
R.straw=ramp{"5d3f29","8a623c","b48854","d9c48f","f4eeda"}
R.green=ramp{"1f4228","2f5f2c","4a7f32","709552","8aab60"}
R.amber=ramp{"5c2f22","a2592a","e87828","eb9638","ffd56c"}
R.fire=ramp{"ac473c","e87828","eb9638","ffd56c","f4eeda"}
R.char=ramp{"171319","1e181e","302628","46453e","7c796c"}
R.driftw=R.bleach
R.jungle=ramp{"171319","2e1f16","3e2c1d","5d3f29","8c664e"}

local function mask(c,poly)
 local m={}
 for y=0,c.h-1 do for x=0,c.w-1 do if L.inpoly(x+0.5,y+0.5,poly) then m[y*c.w+x]={x,y} end end end
 return m
end
-- shaded solid: lit on top/left edges, dark on bottom/right, grain inside
function I.s(c,poly,rm,o)
 o=o or {}
 local id=c:part()
 local m=mask(c,poly)
 local function at(x,y) return x>=0 and x<c.w and y>=0 and y<c.h and m[y*c.w+x] end
 for _,p in pairs(m) do
  local x,y=p[1],p[2]
  local t=o.base or 3
  local u,l,d,r=at(x,y-1),at(x-1,y),at(x,y+1),at(x+1,y)
  if not u then t=4 elseif not d then t=2 elseif not l then t=4 elseif not r then t=2 end
  if not d and not r then t=1 end
  if t==(o.base or 3) then
   if not at(x,y+2) or not at(x+2,y) then t=t-(((x+y)%2==0) and 1 or 0) end
   local h=L.hash(x,y,o.seed or 5)
   if h<(o.grain or 0.1) then t=t-1 elseif h>1-(o.grain or 0.1)*0.5 then t=t+1 end
  end
  if o.flat then t=o.base or 3 end
  c:put(x,y,rm,t,o.soft,id)
 end
 return id
end
function I.f(c,poly,rm,t,soft) return I.s(c,poly,rm,{flat=true,base=t,soft=soft}) end
function I.d(c,x,y,rm,t,soft) c:put(x,y,rm,t,soft,c.seq) end
function I.px(c,rm,t,list,soft) for _,p in ipairs(list) do c:put(p[1],p[2],rm,t,soft,c.seq) end end
function I.l(c,a,b,rm,t,soft) c:line(a[1],a[2],b[1],b[2],rm,t,soft) end
function I.path(c,pts,rm,t,soft) c:path(pts,rm,t,soft) end
-- round stick through points {x,y,r}
function I.t(c,pts,rm,o) o=o or {grain=4} return c:tube(pts,rm,o) end
-- bands tied across a stick running a->b, between fractions f1..f2
function I.wrap(c,a,b,f1,f2,half,rm,o)
 o=o or {}
 local dx,dy=b[1]-a[1],b[2]-a[2]
 local len=math.sqrt(dx*dx+dy*dy)
 local ux,uy=dx/len,dy/len
 local id=c:part()
 local s=f1*len
 local k=0
 while s<=f2*len do
  for w=-half,half,0.5 do
   local x=a[1]+ux*s-uy*w
   local y=a[2]+uy*s+ux*w
   local lit=(x+y) < (a[1]+ux*s)+(a[2]+uy*s)
   local t=(k%2==0) and (lit and 4 or 3) or 2
   if o.solid then t=lit and 4 or 2 end
   c:put(math.floor(x),math.floor(y),rm,t,false,id)
  end
  s=s+(o.step or 1.2) k=k+1
 end
end
-- local frame at point o looking along dir: u forward, w to the right hand side
function I.frame(o,to)
 local dx,dy=to[1]-o[1],to[2]-o[2]
 local n=math.sqrt(dx*dx+dy*dy) dx,dy=dx/n,dy/n
 return function(pts)
  local out={}
  for _,p in ipairs(pts) do out[#out+1]={o[1]+dx*p[1]-dy*p[2], o[2]+dy*p[1]+dx*p[2]} end
  return out
 end
end
-- random lumpy outline
function I.blob(cx,cy,rx,ry,seed,n,j)
 local r=L.rng(seed) local out={}
 n=n or 9
 for i=0,n-1 do
  local a=i/n*math.pi*2
  local k=1+r(-(j or 0.18),j or 0.18)
  out[#out+1]={cx+math.cos(a)*rx*k, cy+math.sin(a)*ry*k}
 end
 return out
end

-- finish and save one item: fn(c,v) for v=1..6
function I.item(name,w,h,fn)
 for v=1,6 do
  local c=L.canvas(w,h)
  fn(c,v)
  local todo={}
  c:each(function(x,y,p) if p.soft and not c:get(x,y+1) then todo[#todo+1]=p end end)
  for _,p in ipairs(todo) do p.t=math.max(1,p.t-2) end
  L.save(name.."_"..v, {{name, c:image()}})
 end
end
