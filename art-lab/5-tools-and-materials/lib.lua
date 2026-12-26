-- Shared drawing helpers for the beach / rocks / water options. Light from the upper left, ink outline #1e181e.
local pc = app.pixelColor
L = {}
L.DIR = "D:/Monkey Island/art-lab/2-beach-rocks-water/"
L.GAME = "D:/Monkey Island/.claude/worktrees/overnight/"
L.REF = "D:/Monkey Island/art-lab/_reference/"

local function hex(h) return pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end
local function ramp(t) local r = {} for i,h in ipairs(t) do r[i] = hex(h) end return r end
L.hex = hex
local INK = hex("1e181e")

-- every ramp runs dark -> light, shadows lean purple/red, lights lean yellow
R = {
 stone  = ramp{"292824","46453e","68665c","8a8676","a4a090"},
 warm   = ramp{"302628","4b4038","6f6452","928670","b0a48a"},
 volc   = ramp{"171319","302628","403a40","57525a","747078"},
 coral  = ramp{"5a5650","7c776c","a29c8c","bfb79e","d8d0b8"},
 sandst = ramp{"5c3a28","8a5a3a","ae8458","c7a472","dcc690"},
 ochre  = ramp{"5c2f22","803f22","a2592a","bc7a44","d29c62"},
 wood   = ramp{"2e1f16","453120","5d3f29","8a623c","b48854"},
 bleach = ramp{"5a5048","756a5e","988d7c","bab09a","d8d0ba"},
 pale   = ramp{"5d3f29","8a623c","b48854","d4ac70","e6cc90"},
 moss   = ramp{"1f4228","2f5f2c","4a7f32","709552","8aab60"},
 leaf   = ramp{"1a3424","24482c","3c6234","5a8040","7c9c50"},
 frond  = ramp{"1c3626","2a4a30","406838","62884a","8c9e54"},
 olive  = ramp{"203426","3c5634","526a3e","6c7e4a","8c9a58"},
 dead   = ramp{"3e2c1d","5d3f29","8a623c","ae8a52","cdb074"},
 sand   = ramp{"9a8d6c","ae9468","c7ae7c","cebd92","d9c48f"},
 wetsand= ramp{"4e3a2c","5e4830","735738","8a6e48","9a8058"},
 clay   = ramp{"3a2028","5e2a2a","873a30","a95238","d26f50"},
 pclay  = ramp{"803f22","a2592a","c08054","d2a076","e6c49a"},
 mud    = ramp{"2a201a","3c2e22","50402c","685438","826c48"},
 sea    = ramp{"0e3242","224860","3f8088","64a79f","8bc3b0","dbf0e6","edf7ed"},
 steel  = ramp{"343a48","45697a","6a7589","9ba7b6","a8ccc8"},
 cream  = ramp{"75736f","a29c8c","c9c0a6","cbd0c2","f4eeda"},
 rust   = ramp{"5c2f22","803f22","a2592a","c45a2a","e87828"},
 red    = ramp{"3a2028","5e2a2a","873a30","a95238","d26f50"},
 nut    = ramp{"2e1f16","453120","6c5a30","8c7a3a","b09a50"},
 rope   = ramp{"453120","5d3f29","8a623c","b48854","e6cc90"},
}

function L.hash(x,y,s)
 local n = (x*374761393 + y*668265263 + (s or 0)*1274126177) & 0x7fffffff
 n = ((n ~ (n >> 13)) * 1103515245) & 0x7fffffff
 n = n ~ (n >> 16)
 return (n % 10007) / 10007
end
local hash = L.hash
function L.noise(x,y,size,s)
 x,y = x/size, y/size
 local ix,iy = math.floor(x), math.floor(y)
 local fx,fy = x-ix, y-iy
 fx,fy = fx*fx*(3-2*fx), fy*fy*(3-2*fy)
 local a = hash(ix,iy,s)*(1-fx)+hash(ix+1,iy,s)*fx
 local b = hash(ix,iy+1,s)*(1-fx)+hash(ix+1,iy+1,s)*fx
 return a*(1-fy)+b*fy
end
local noise = L.noise
function L.rng(seed) local n=0 return function(a,b) n=n+1 local v=hash(n,seed*7+3,seed) if a then return a+v*(b-a) end return v end end

local function clamp(v,a,b) if v<a then return a elseif v>b then return b end return v end
L.clamp = clamp
local function round(v) return math.floor(v+0.5) end

-- ---------------------------------------------------------------- canvas
local C = {} C.__index = C
function L.canvas(w,h) return setmetatable({w=w,h=h,px={},seq=0}, C) end
function C:get(x,y) if x<0 or y<0 or x>=self.w or y>=self.h then return nil end return self.px[y*self.w+x] end
function C:put(x,y,r,t,soft,id)
 x,y = math.floor(x), math.floor(y)
 if x<0 or y<0 or x>=self.w or y>=self.h then return end
 self.px[y*self.w+x] = {r=r, t=clamp(round(t),1,#r), soft=soft, id=id or self.seq}
end
function C:del(x,y) if x>=0 and y>=0 and x<self.w and y<self.h then self.px[y*self.w+x]=nil end end
function C:add(x,y,d) local p=self:get(x,y) if p then p.t=clamp(p.t+d,1,#p.r) end end
function C:part() self.seq=self.seq+1 return self.seq end
function C:each(f) for y=0,self.h-1 do for x=0,self.w-1 do local p=self.px[y*self.w+x] if p then f(x,y,p) end end end end

local function inpoly(x,y,poly)
 local inside=false
 local j=#poly
 for i=1,#poly do
  local a,b=poly[i],poly[j]
  if (a[2]>y)~=(b[2]>y) and x < (b[1]-a[1])*(y-a[2])/(b[2]-a[2])+a[1] then inside=not inside end
  j=i
 end
 return inside
end
L.inpoly=inpoly
-- break the edges of a polygon
function L.jag(poly,amp,seed,step)
 local out={}
 local r=L.rng(seed)
 for i=1,#poly do
  local a,b=poly[i],poly[i%#poly+1]
  out[#out+1]=a
  local len=math.sqrt((b[1]-a[1])^2+(b[2]-a[2])^2)
  local n=math.floor(len/(step or 5))
  for k=1,n-1 do
   local t=k/n
   local nx,ny=-(b[2]-a[2])/len,(b[1]-a[1])/len
   local o=r(-amp,amp)
   out[#out+1]={a[1]+(b[1]-a[1])*t+nx*o, a[2]+(b[2]-a[2])*t+ny*o}
  end
 end
 return out
end
function C:poly(poly,f,soft)
 local id=self:part()
 for y=0,self.h-1 do for x=0,self.w-1 do
  if inpoly(x+0.5,y+0.5,poly) then
   local r,t=f(x,y)
   if r then self:put(x,y,r,t,soft,id) end
  end
 end end
 return id
end
function C:flat(poly,r,t,soft) return self:poly(poly,function() return r,t end,soft) end
function C:line(x1,y1,x2,y2,r,t,soft,id)
 id=id or self:part()
 local n=math.max(1,math.floor(math.max(math.abs(x2-x1),math.abs(y2-y1))+0.5))
 for i=0,n do self:put(round(x1+(x2-x1)*i/n), round(y1+(y2-y1)*i/n), r,t,soft,id) end
end
function C:path(pts,r,t,soft) local id=self:part() for i=1,#pts-1 do self:line(pts[i][1],pts[i][2],pts[i+1][1],pts[i+1][2],r,t,soft,id) end end
-- darken along a polyline (cracks, grooves)
function C:crack(pts,d,hl)
 for i=1,#pts-1 do
  local a,b=pts[i],pts[i+1]
  local n=math.max(1,math.floor(math.max(math.abs(b[1]-a[1]),math.abs(b[2]-a[2]))))
  for k=0,n-1 do
   local x,y=round(a[1]+(b[1]-a[1])*k/n), round(a[2]+(b[2]-a[2])*k/n)
   self:add(x,y,d or -2)
   if hl~=false then self:add(x+1,y+1,1) end
  end
 end
end

local LX,LY,LZ = -0.50,-0.66,0.56
local function toneOf(nx,ny,nz)
 local l=math.sqrt(nx*nx+ny*ny+nz*nz)
 local d=(nx*LX+ny*LY+nz*LZ)/l
 if d>0.82 then return 5 elseif d>0.56 then return 4 elseif d>0.22 then return 3 elseif d>-0.12 then return 2 end
 return 1
end
L.toneOf=toneOf

-- A rock: broken flat faces. o = {cx,cy,rx,ry,top,seed,ramp,jag,facets,flat_base}
function C:rock(poly,o)
 local minx,miny,maxx,maxy=999,999,-999,-999
 for _,p in ipairs(poly) do minx=math.min(minx,p[1]) maxx=math.max(maxx,p[1]) miny=math.min(miny,p[2]) maxy=math.max(maxy,p[2]) end
 local r=L.rng(o.seed)
 local cx,cy=(minx+maxx)/2,(miny+maxy)/2
 local rx,ry=(maxx-minx)/2,(maxy-miny)/2
 local jp=L.jag(poly,o.jag or 1,o.seed+5,4)
 local f={}
 if o.faces then f=o.faces
 else
  -- top faces, then front faces, then the shaded right side
  local n=o.facets or 4
  for i=1,n do
   local u=(i-0.5)/n*2-1
   f[#f+1]={cx+u*rx*0.75+r(-2,2), miny+ry*0.35+r(-1.5,1.5), u*0.45+r(-.2,.2), -0.95, 0.45}
   f[#f+1]={cx+u*rx*0.85+r(-3,3), cy+ry*0.35+r(-2,2), u*0.95+r(-.25,.25), r(-.15,.2), 0.75}
  end
  f[#f+1]={maxx-2, maxy-3, 0.9, 0.35, 0.25}
  f[#f+1]={minx+2, cy, -0.9, -0.2, 0.5}
 end
 local own={}
 local id=self:part()
 for y=math.floor(miny)-2,math.ceil(maxy)+2 do for x=math.floor(minx)-2,math.ceil(maxx)+2 do
  if inpoly(x+0.5,y+0.5,jp) then
   local wx=x+(noise(x,y,5,o.seed)-0.5)*4
   local wy=y+(noise(x,y,5,o.seed+1)-0.5)*4
   local best,bd=1,1e9
   for i,s in ipairs(f) do local d=(wx-s[1])^2+((wy-s[2])*1.5)^2 if d<bd then best,bd=i,d end end
   local s=f[best]
   local t=toneOf(s[3],s[4],s[5])
   if y>maxy-3 then t=t-1 end
   self:put(x,y,o.ramp,t,false,id)
   own[y*self.w+x]=best
  end
 end end
 -- ridges catch light, creases darken
 local edits={}
 for k,b in pairs(own) do
  local x,y=k%self.w, k//self.w
  local up,left=own[k-self.w], x>0 and own[k-1] or nil
  local p=self.px[k]
  for _,nb in ipairs{{up,k-self.w},{left,k-1}} do
   if nb[1] and nb[1]~=b and p then
    local q=self.px[nb[2]]
    if q then
     if q.t>p.t then edits[k]=1 elseif q.t==p.t then edits[k]=-1 end
    end
   end
  end
 end
 for k,d in pairs(edits) do local p=self.px[k] if hash(k,d,o.seed)<0.8 then p.t=clamp(p.t+d,1,#p.r) end end
 -- grain
 for k in pairs(own) do
  local x,y=k%self.w, k//self.w
  local h=hash(x,y,o.seed+9)
  if h<(o.speck or 0.05) then self:add(x,y,-1) elseif h>0.975 then self:add(x,y,1) end
 end
 return id
end

-- A round stem, root, log or branch along points {x,y,radius}
function C:tube(pts,rm,o)
 o=o or {}
 local seg={}
 local total=0
 for i=1,#pts-1 do
  local a,b=pts[i],pts[i+1]
  local dx,dy=b[1]-a[1],b[2]-a[2]
  local len=math.sqrt(dx*dx+dy*dy)
  seg[i]={a=a,b=b,dx=dx,dy=dy,len=len,u=total}
  total=total+len
 end
 local id=self:part()
 local seed=o.seed or 3
 for y=0,self.h-1 do for x=0,self.w-1 do
  local px,py=x+0.5,y+0.5
  local best
  for i,s in ipairs(seg) do
   local t=((px-s.a[1])*s.dx+(py-s.a[2])*s.dy)/math.max(0.01,s.len*s.len)
   local tc=clamp(t,0,1)
   if not (o.square and ((i==1 and t<0) or (i==#seg and t>1))) then
    local qx,qy=s.a[1]+s.dx*tc, s.a[2]+s.dy*tc
    local rad=s.a[3]+(s.b[3]-s.a[3])*tc
    local d=math.sqrt((px-qx)^2+(py-qy)^2)
    if d<=rad and (not best or d/rad<best.k) then
     local side=((px-qx)*-s.dy+(py-qy)*s.dx)/math.max(0.01,s.len)
     best={k=d/math.max(rad,0.5), nx=(px-qx)/math.max(rad,0.5), ny=(py-qy)/math.max(rad,0.5), u=s.u+tc*s.len, v=side/math.max(rad,0.5), rad=rad}
    end
   end
  end
  if best then
   local nz=math.sqrt(math.max(0,1-best.k*best.k))
   local t=toneOf(best.nx,best.ny,nz*0.9+0.1)
   if o.grain then
    local g=hash(math.floor((best.u+hash(math.floor(best.v*3+9),0,seed)*9)/(o.grain)), math.floor(best.v*3+9), seed)
    if g<0.22 then t=t-1 elseif g>0.88 then t=t+1 end
   end
   if o.rings then
    local m=(best.u + best.v*best.v*(o.bow or 1.5))%o.rings
    if m<1 then t=t-1 elseif m<2 then t=t+1 end
   end
   if t<(o.min or 1) then t=o.min or 1 end
   self:put(x,y,rm,t,o.soft,id)
  end
 end end
 return id
end

-- a sawn or snapped end: pale face with rings
function C:cap(cx,cy,rx,ry,o)
 o=o or {}
 local id=self:part()
 local rm=o.ramp or R.pale
 for y=math.floor(cy-ry)-1,math.ceil(cy+ry)+1 do for x=math.floor(cx-rx)-1,math.ceil(cx+rx)+1 do
  local u,v=(x+0.5-cx)/rx,(y+0.5-cy)/ry
  local d=math.sqrt(u*u+v*v)
  if d<=1 then
   local t=4
   if d>0.74 then t=2 elseif (d*3.2)%1<0.35 then t=3 end
   if d<0.2 then t=2 end
   if o.hollow and d<0.62 then self:put(x,y,R.wood,(v<-0.1) and 1 or 2,false,id) else self:put(x,y,rm,t,false,id) end
  end
 end end
end

-- a pointed leaf from (x,y) toward angle
function C:leaf(x,y,ang,len,wid,rm,o)
 o=o or {}
 local ux,uy=math.cos(ang),math.sin(ang)
 local poly={}
 local a,b={},{}
 for i=0,6 do
  local t=i/6
  local w=math.sin(math.pi*math.min(1,t*0.9+0.08))*wid
  local bend=(o.droop or 0)*t*t
  local mx,my=x+ux*len*t, y+uy*len*t+bend
  a[#a+1]={mx-uy*w, my+ux*w}
  table.insert(b,1,{mx+uy*w, my-ux*w})
 end
 for _,p in ipairs(a) do poly[#poly+1]=p end
 for _,p in ipairs(b) do poly[#poly+1]=p end
 local base=o.tone or 3
 local id=self:part()
 for yy=math.floor(y-len-wid),math.ceil(y+len+wid+(o.droop or 0)) do for xx=math.floor(x-len-wid),math.ceil(x+len+wid) do
  if inpoly(xx+0.5,yy+0.5,poly) then
   local side=(xx+0.5-x)*-uy+(yy+0.5-y)*ux
   local t=base
   local upper=(side*ux)<0
   if upper then t=base+1 else t=base-1 end
   self:put(xx,yy,rm,t,o.soft~=false,id)
  end
 end end
 for i=1,math.floor(len*0.75) do
  local t=i/len
  self:put(x+ux*i, y+uy*i+(o.droop or 0)*t*t, rm, base+(o.rib or 1), o.soft~=false, id)
 end
end

-- a palm frond: one solid blade on a curved spine, slit into leaflets, lit above and dark below
function C:frond(p0,p1,p2,o)
 local rm=o.ramp or R.frond
 local len=o.len or 11
 local id=self:part()
 local seed=o.seed or 1
 local shift=o.shift or 0
 local sm={}
 local along=0
 for i=0,90 do
  local t=i/90 local u=1-t
  local x=u*u*p0[1]+2*u*t*p1[1]+t*t*p2[1]
  local y=u*u*p0[2]+2*u*t*p1[2]+t*t*p2[2]
  if i>0 then along=along+math.sqrt((x-sm[i].x)^2+(y-sm[i].y)^2) end
  sm[#sm+1]={x=x,y=y,t=t,s=along}
 end
 local x1,y1,x2,y2=999,999,-999,-999
 for _,q in ipairs(sm) do x1=math.min(x1,q.x) x2=math.max(x2,q.x) y1=math.min(y1,q.y) y2=math.max(y2,q.y) end
 local todo={}
 for y=math.floor(y1-len),math.ceil(y2+len+3) do for x=math.floor(x1-len),math.ceil(x2+len) do
  local best,bd
  for i,q in ipairs(sm) do local d=(x+0.5-q.x)^2+(y+0.5-q.y)^2 if not bd or d<bd then best,bd=i,d end end
  local q=sm[best]
  local d=math.sqrt(bd)
  local below=(y+0.5)>q.y
  local hw=len*0.52*math.sin(math.pi*math.min(0.97,0.14+q.t*0.84))*(below and 1.25 or 0.85)
  if best==#sm then hw=0 end
  local slot=q.s - d*0.9
  local k=math.floor(slot/3.2)
  local frac=slot/3.2-k
  local reach=hw*(0.78+L.hash(k,below and 1 or 2,seed)*0.34)
  local gap = (d>reach*0.42 and frac<0.27) or (d>reach*0.74 and frac>0.74)
  if d<=reach and not gap then
   local nx,ny=x+0.5-q.x,y+0.5-q.y
   local lit=(ny<0) or (math.abs(ny)<0.6 and nx<0)
   local t = lit and 4 or 2
   if lit and d>reach*0.66 then t=3 end
   local h=L.hash(k,lit and 3 or 4,seed)
   if h<0.22 then t=t-1 elseif h>0.86 then t=t+1 end
   todo[#todo+1]={x,y,t+shift}
  end
 end end
 for _,v in ipairs(todo) do self:put(v[1],v[2],rm,v[3],true,id) end
 for i=1,#sm-12 do
  local q=sm[i]
  self:put(math.floor(q.x),math.floor(q.y),rm,(q.t<0.6 and 5 or 4)+shift,true,id)
 end
end

-- moss or lichen lying on whatever faces up
function C:moss(o)
 local rm=o.ramp or R.moss
 local todo={}
 self:each(function(x,y,p)
  local top=true
  local depth=0
  while depth<(o.depth or 7) and self:get(x,y-depth-1) do depth=depth+1 end
  local lim=(o.amount or 0.5)*(1-depth/(o.depth or 7))
  if (o.x1 and x<o.x1) or (o.x2 and x>o.x2) or (o.y1 and y<o.y1) or (o.y2 and y>o.y2) then return end
  if noise(x,y,o.size or 4,o.seed or 7) < lim+(o.base or 0.12) then todo[#todo+1]={x,y,p.t,depth} end
 end)
 for _,m in ipairs(todo) do
  local t=m[3]
  if m[4]==0 then t=t+1 end
  local h=hash(m[1],m[2],o.seed or 7)
  if h<0.15 then t=t-1 elseif h>0.9 then t=t+1 end
  self:put(m[1],m[2],rm,t,false,self:get(m[1],m[2]).id)
  if h>0.7 and self:get(m[1],m[2]+1) then self:put(m[1],m[2]+1,rm,t-1,false,self:get(m[1],m[2]+1).id) end
 end
end

-- a small clinging vine with leaf pairs
function C:vine(pts,seed)
 local r=L.rng(seed)
 local id=self:part()
 for i=1,#pts-1 do
  local a,b=pts[i],pts[i+1]
  self:line(a[1],a[2],b[1],b[2],R.moss,2,true,id)
  local n=math.floor(math.sqrt((b[1]-a[1])^2+(b[2]-a[2])^2)/3)
  for k=0,n do
   local x,y=round(a[1]+(b[1]-a[1])*k/math.max(1,n)), round(a[2]+(b[2]-a[2])*k/math.max(1,n))
   local s=r()<0.5 and -1 or 1
   self:put(x+s,y,R.moss,4,true,id) self:put(x+s*2,y,R.moss,3,true,id)
   self:put(x+s,y-1,R.moss,5,true,id) self:put(x+s,y+1,R.moss,2,true,id)
  end
 end
end

-- loose sand, earth or grass heaped against the foot
function C:foot(x1,x2,y,rm,seed,h)
 local id=self:part()
 for x=x1,x2 do
  local edge=math.min(x-x1,x2-x)
  local top=math.floor(noise(x,1,5,seed)*(h or 3)+0.3)
  if edge<3 then top=top-2+edge//2 end
  for d=0,top do
   if not (edge<4 and hash(x,d,seed)<0.4) then
    local t=(d==top) and 4 or 3
    if hash(x,d,seed+1)<0.2 then t=t-1 end
    self:put(x,y-d,rm,t,true,id)
   end
  end
  if hash(x,7,seed)<0.18 then self:put(x,y+1,rm,2,true,id) end
 end
end

function C:tuft(x,y,seed,rm,h)
 rm=rm or R.moss
 local r=L.rng(seed)
 local id=self:part()
 for i=-3,3 do
  local len=r(2,(h or 6))-math.abs(i)*0.5
  local lean=i*0.45+r(-.5,.5)
  self:line(x+i*0.6,y,x+i*0.6+lean*len*0.4,y-len,rm,(i<0) and 4 or ((i>1) and 2 or 3),true,id)
 end
end

-- water inside a polygon: paler at the edge, deep in the middle, ripples and a few sparkles
function C:water(poly,o)
 o=o or {}
 local id=self:part()
 local inside={}
 for y=0,self.h-1 do for x=0,self.w-1 do if inpoly(x+0.5,y+0.5,poly) then inside[y*self.w+x]=true end end end
 local dist={}
 local frontier={}
 for k in pairs(inside) do
  local x,y=k%self.w,k//self.w
  if not (inside[k-self.w] and inside[k+self.w] and x>0 and inside[k-1] and inside[k+1]) then dist[k]=0 frontier[#frontier+1]=k end
 end
 local d=0
 while #frontier>0 do
  d=d+1
  local nxt={}
  for _,k in ipairs(frontier) do
   for _,m in ipairs{k-1,k+1,k-self.w,k+self.w} do
    if inside[m] and not dist[m] then dist[m]=d nxt[#nxt+1]=m end
   end
  end
  frontier=nxt
 end
 local tones=o.tones or {4,3,3,2,2,1}
 local step=o.step or 2.4
 for k in pairs(inside) do
  local x,y=k%self.w,k//self.w
  local v=(dist[k] or 0)/step + (noise(x,y,6,o.seed or 4)-0.5)*1.4
  local i=math.floor(v)
  if v-i>0.65 and (x+y)%2==0 then i=i+1 end
  local rm=o.ramp or R.sea
  self:put(x,y,rm,tones[clamp(i+1,1,#tones)],true,id)
 end
 -- the bank above throws a shadow along the far rim
 for k in pairs(inside) do
  if not inside[k-self.w*2] then local p=self.px[k] p.t=clamp(p.t-1,1,#p.r) end
 end
 local r=L.rng((o.seed or 4)+11)
 local keys={}
 for k in pairs(inside) do if (dist[k] or 0)>1 then keys[#keys+1]=k end end
 table.sort(keys)
 if #keys==0 then return id end
 for i=1,(o.ripples or 6) do
  local k=keys[math.floor(r(1,#keys+0.99))]
  local x,y=k%self.w,k//self.w
  local len=math.floor(r(2,6))
  for j=0,len do if inside[k+j] then local p=self.px[k+j] if p then p.t=clamp(p.t+((j==0 or j==len) and 1 or 2),1,#p.r==7 and 5 or #p.r) end end end
 end
 for i=1,(o.sparkle or 3) do
  local k=keys[math.floor(r(1,#keys+0.99))]
  local x,y=k%self.w,k//self.w
  self:put(x,y,R.sea,7,true,id)
  if i==1 then self:put(x-1,y,R.sea,6,true,id) self:put(x+1,y,R.sea,6,true,id) self:put(x,y-1,R.sea,6,true,id) end
 end
 return id
end

-- ---------------------------------------------------------------- finishing
-- parts drawn later cast a thin shade on the parts under them
function C:separate()
 local todo={}
 self:each(function(x,y,p)
  local u,l=self:get(x,y-1),self:get(x-1,y)
  if (u and u.id>p.id) or (l and l.id>p.id) then todo[#todo+1]=p end
 end)
 for _,p in ipairs(todo) do p.t=clamp(p.t-1,1,#p.r) end
end

function C:image(o)
 o=o or {}
 local im=Image(self.w,self.h,ColorMode.RGB) im:clear()
 if not o.nosep then self:separate() end
 self:each(function(x,y,p) im:drawPixel(x,y,p.r[p.t]) end)
 if not o.nooutline then
  for y=0,self.h-1 do for x=0,self.w-1 do
   if not self:get(x,y) then
    local below,above,lf,rt=self:get(x,y+1),self:get(x,y-1),self:get(x-1,y),self:get(x+1,y)
    local function solid(p) return p and not p.soft end
    if solid(below) or solid(above) or solid(lf) or solid(rt) then
     local lit = solid(below) and below.t>=4 and not solid(above)
     if not (lit and noise(x,y,3,5)<0.75) then im:drawPixel(x,y,INK) end
    end
   end
  end end
 end
 return im
end

-- ---------------------------------------------------------------- files and test pictures
function L.save(name, layers)   -- layers = {{name,image},...}
 local w,h=layers[1][2].width, layers[1][2].height
 local s=Sprite(w,h,ColorMode.RGB)
 for i,l in ipairs(layers) do
  local lay = (i==1) and s.layers[1] or s:newLayer()
  lay.name=l[1]
  s:newCel(lay,1,l[2],Point(0,0))
 end
 s:saveAs(L.DIR..name..".aseprite")
 local flat=Image(w,h,ColorMode.RGB) flat:clear()
 for _,l in ipairs(layers) do flat:drawImage(l[2],Point(0,0)) end
 flat:saveAs(L.DIR..name..".png")
 s:close()
 return flat
end

local function blend(c,d,a)
 return pc.rgba(math.floor(pc.rgbaR(c)*(1-a)+pc.rgbaR(d)*a), math.floor(pc.rgbaG(c)*(1-a)+pc.rgbaG(d)*a), math.floor(pc.rgbaB(c)*(1-a)+pc.rgbaB(d)*a), 255)
end
local beach, meadow
local function crop(im,x,y,w,h)
 local out=Image(w,h,ColorMode.RGB)
 for j=0,h-1 do for i=0,w-1 do out:drawPixel(i,j,im:getPixel(x+i,y+j)) end end
 return out
end
-- a clean piece of ground, w x h screen pixels, with the survivor standing at the left
function L.ground(kind,w,h,footy)
 beach = beach or Image{fromFile=L.REF.."game-beach.png"}
 meadow = meadow or Image{fromFile=L.REF.."game-meadow-top-half.png"}
 local src,tx,ty,tw,th,sx,sy
 if kind=="beach" then src,tx,ty,tw,th,sx,sy = beach,676,306,92,104,617,283
 else src,tx,ty,tw,th,sx,sy = meadow,628,204,110,66,617,283 end
 local bg=Image(w,h,ColorMode.RGB)
 for j=0,h-1 do for i=0,w-1 do
  local mi=(i//tw)%2==1 and tw-1-(i%tw) or i%tw
  local mj=(j//th)%2==1 and th-1-(j%th) or j%th
  bg:drawPixel(i,j,src:getPixel(tx+mi,ty+mj))
 end end
 if footy then
  local surv=crop(src,sx,sy,46,88)
  local ox,oy=4,footy-82
  for j=0,87 do for i=0,45 do
   if ox+i<w and oy+j>=0 and oy+j<h then
    local c=surv:getPixel(i,j)
    local ex,ey=(i-23)/23,(j-44)/44
    local e=ex*ex+ey*ey
    local a = e<0.6 and 1 or math.max(0,(1-e)/0.4)
    bg:drawPixel(ox+i,oy+j,blend(bg:getPixel(ox+i,oy+j),c,a))
   end
  end end
 end
 return bg
end
-- paste a sprite, scaled by whole pixels, feet at (cx,footy), with a soft ellipse shadow
function L.paste(bg,spr,scale,cx,footy,noshadow)
 local minx,maxx,miny,maxy=spr.width,0,spr.height,0
 for y=0,spr.height-1 do for x=0,spr.width-1 do if pc.rgbaA(spr:getPixel(x,y))>0 then minx=math.min(minx,x) maxx=math.max(maxx,x) miny=math.min(miny,y) maxy=math.max(maxy,y) end end end
 if not noshadow then
  local rx=(maxx-minx)*scale*0.52
  local ry=math.max(5,rx*0.22)
  local scx,scy=cx+rx*0.12, footy-ry*0.45
  for j=math.floor(scy-ry),math.ceil(scy+ry) do for i=math.floor(scx-rx),math.ceil(scx+rx) do
   if i>=0 and j>=0 and i<bg.width and j<bg.height and ((i-scx)/rx)^2+((j-scy)/ry)^2<=1 then
    bg:drawPixel(i,j,blend(bg:getPixel(i,j),pc.rgba(20,24,30,255),0.24))
   end
  end end
 end
 local ox=cx-math.floor((minx+maxx+1)/2)*scale
 local oy=footy-(maxy+1)*scale
 for y=0,spr.height-1 do for x=0,spr.width-1 do
  local c=spr:getPixel(x,y)
  if pc.rgbaA(c)>0 then
   for j=0,scale-1 do for i=0,scale-1 do
    local px,py=ox+x*scale+i, oy+y*scale+j
    if px>=0 and py>=0 and px<bg.width and py<bg.height then bg:drawPixel(px,py,c) end
   end end
  end
 end end
end

-- run one asset: options = list of functions returning list of layers; a "piece" may hold several pictures
-- spec = {asset, scale, cell_w, cell_h, now = {paths or image}, options = {function ... }}
function L.run(spec)
 local all={}
 for i,fn in ipairs(spec.options) do
  local pieces=fn()   -- { {suffix, layers}, ... }
  all[i]={}
  for _,pc_ in ipairs(pieces) do
   all[i][#all[i]+1]=L.save(spec.asset..pc_[1].."_"..i, pc_[2])
  end
 end
 local nowims=spec.now and spec.now() or {}
 local cw,ch=spec.cell_w, spec.cell_h
 local footy=ch-18
 local function draw_cell(bg,ims,scale)
  local total=0
  for _,im in ipairs(ims) do total=total+im.width*scale end
  local x=spec.surv and 56 or 8
  local gap=math.max(4,(cw-x-total)//(#ims+1))
  if total>cw-x then gap=0 end
  x=x+gap
  for _,im in ipairs(ims) do L.paste(bg,im,scale,x+im.width*scale//2,footy,spec.noshadow) x=x+im.width*scale+gap end
 end
 for _,kind in ipairs{"beach","meadow"} do
  local sheet=Image(cw*4,ch*2,ColorMode.RGB) sheet:clear(L.hex("101014"))
  for n=0,6 do
   local bg=L.ground(kind,cw-4,ch-4,spec.surv and footy or nil)
   if n==0 then draw_cell(bg,nowims,spec.now_scale or 3) else draw_cell(bg,all[n],spec.scale) end
   sheet:drawImage(bg,Point((n%4)*cw,(n//4)*ch))
   bg:saveAs(L.DIR.."cells/"..spec.asset.."_"..n.."_"..kind..".png")
  end
  sheet:saveAs(L.DIR.."sheets/"..spec.asset.."_"..kind..".png")
 end
 -- flat silhouettes side by side
 local mw,mh=0,0
 for i=1,6 do local w=0 for _,im in ipairs(all[i]) do w=w+im.width+3 mh=math.max(mh,im.height) end mw=math.max(mw,w) end
 local sil=Image(mw*3*2,mh*2*2,ColorMode.RGB) sil:clear(L.hex("d9c48f"))
 for i=1,6 do
  local x=((i-1)%3)*mw
  local y=((i-1)//3)*mh
  for _,im in ipairs(all[i]) do
   for j=0,im.height-1 do for k=0,im.width-1 do
    if pc.rgbaA(im:getPixel(k,j))>0 then
     for b=0,1 do for a=0,1 do sil:drawPixel((x+k)*2+a,(y+j)*2+b,L.hex("1e181e")) end end
    end
   end end
   x=x+im.width+3
  end
 end
 sil:saveAs(L.DIR.."sheets/"..spec.asset.."_sil.png")
end

function L.load(p) return Image{fromFile=L.GAME..p} end
