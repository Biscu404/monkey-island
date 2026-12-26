-- Small painting kit for the camp and builds options. Run scripts from this folder.
local pc = app.pixelColor
local function col(h) return pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end
local function ramp(s) local r={} for h in s:gmatch("%x+") do r[#r+1]=col(h) end return r end
R = {
 wood=ramp"2e1f16 453120 5d3f29 8a623c b48854 e6cc90",
 bark=ramp"2e1f16 453120 5d3f29 735738 8a623c b48854",
 drift=ramp"46453e 68665c 75736f a29c8c c9c0a6 cbd0c2",
 cream=ramp"75736f a29c8c c9c0a6 cbd0c2 f4eeda",
 rust=ramp"3a2028 5c2f22 803f22 a2592a c45a2a e87828",
 red=ramp"3a2028 5e2a2a 873a30 a95238 d26f50",
 sand=ramp"735738 9a8d6c ae9468 c7ae7c cebd92 d9c48f",
 olive=ramp"203426 2a4232 3c5634 526a3e 6c7e4a 8c9a58",
 teal=ramp"121f1f 1f4542 2a574e 37685a 487a66 5c8c72",
 plant=ramp"1f4228 2f5f2c 4a7f32 709552 8aab60",
 dry=ramp"453120 735738 8a623c 9a8d6c ae9468 cebd92",
 stone=ramp"292824 46453e 68665c 7c796c 8a8676 a4a090",
 steel=ramp"343a48 2b4452 45697a 6a7589 9ba7b6 a8ccc8",
 char=ramp"171319 1e181e 302628 46453e",
 flame=ramp"873a30 ac473c e87828 eb9638 ffd56c f4eeda",
}
local INK = col"1e181e"
local function lum(c) return pc.rgbaR(c)*0.3+pc.rgbaG(c)*0.59+pc.rgbaB(c)*0.11 end

function hash(x,y,s) local n=(math.floor(x)*374761393+math.floor(y)*668265263+(s or 0)*1274126177)&0x7fffffff
 n=((n~(n>>13))*1103515245)&0x7fffffff return (n%10007)/10007 end

C = nil
function canvas(w,h,o) o=o or {} C={w=w,h=h,parts={},top={},wrap=o.wrap} end

-- a part is one object; later parts cover earlier ones and throw a contact shadow on them
local function begin(mat,R_,o) o=o or {} local p={mat=mat,r=R_,px={},leafy=o.leafy,noshade=o.noshade,noink=o.noink} C.parts[#C.parts+1]=p return p end
local function set(p,x,y,t)
 x,y=math.floor(x),math.floor(y)
 if C.wrap then x=x%C.w end
 if x<0 or y<0 or x>=C.w or y>=C.h then return end
 t=math.max(1,math.min(#p.r,math.floor(t+0.5)))
 p.px[y*C.w+x]=t
end

local function inpoly(pts,x,y)
 local c=false local j=#pts
 for i=1,#pts do local a,b=pts[i],pts[j]
  if (a[2]>y)~=(b[2]>y) and x<(b[1]-a[1])*(y-a[2])/(b[2]-a[2])+a[1] then c=not c end
  j=i end
 return c
end
local function each(pts,f)
 local x0,x1,y0,y1=1e9,-1e9,1e9,-1e9
 for _,p in ipairs(pts) do x0=math.min(x0,p[1]) x1=math.max(x1,p[1]) y0=math.min(y0,p[2]) y1=math.max(y1,p[2]) end
 for y=math.floor(y0),math.ceil(y1) do for x=math.floor(x0),math.ceil(x1) do
  if inpoly(pts,x+0.5,y+0.5) then f(x,y) end end end
end

-- flat face: polygon with a base tone; grain "h"/"v" lines, speckle, lit top edge
function poly(mat,rn,pts,tone,o)
 o=o or {} local p=begin(mat,R[rn],o) local s=o.seed or (#C.parts*7)
 each(pts,function(x,y)
  local t=tone
  if o.grain=="h" then if hash(x//4+y*3,y,s)<0.22 then t=t-1 elseif hash(x//5,y,s+1)<0.08 then t=t+1 end
  elseif o.grain=="v" then if hash(x,y//4+x*3,s)<0.22 then t=t-1 elseif hash(x,y//5,s+1)<0.08 then t=t+1 end
  elseif o.grain=="n" then local n=hash(x//2,y//2,s) if n<0.13 then t=t-1 elseif n>0.9 then t=t+1 end end
  if o.lit and not inpoly(pts,x+0.5,y-0.5) then t=t+1 end
  if o.under and not inpoly(pts,x+0.5,y+1.5) then t=t-1 end
  set(p,x,y,t)
 end)
 return p
end

-- a round stick or log from a to b, radius r0..r1, lit from the upper left, bark streaks, broken sides
function log(mat,rn,x0,y0,x1,y1,r0,o)
 o=o or {} local r1=o.r1 or r0 local p=begin(mat,R[rn],o) local s=o.seed or (#C.parts*13)
 local dx,dy=x1-x0,y1-y0 local L=math.sqrt(dx*dx+dy*dy) if L<0.1 then L=0.1 end
 local ux,uy=dx/L,dy/L local nx,ny=-uy,ux
 if nx*-0.55+ny*-0.83<0 then nx,ny=-nx,-ny end      -- n points to the lit side
 local base=o.tone or math.max(2,math.ceil(#p.r*0.55))
 local R0=math.max(r0,r1)+1
 for y=math.floor(math.min(y0,y1)-R0),math.ceil(math.max(y0,y1)+R0) do
  for x=math.floor(math.min(x0,x1)-R0),math.ceil(math.max(x0,x1)+R0) do
   local ax,ay=x+0.5-x0,y+0.5-y0 local t=ax*ux+ay*uy
   if t>=-0.25 and t<=L+0.25 then
    local r=r0+(r1-r0)*t/L if not o.smooth and r>1.2 then r=r+(hash(t//3,0,s)-0.5)*0.7 end
    local q=ax*nx+ay*ny
    if math.abs(q)<=r then
     local k=q/r local tn=base+(k>0.45 and 1 or k>-0.2 and 0 or k>-0.62 and -1 or -2)
     if o.hi and k>0.55 and hash(t//4,1,s)<0.6 then tn=tn+1 end
     if not o.smooth then local n=hash(t//3,math.floor(q+20),s) if n<0.17 then tn=tn-1 elseif n>0.91 then tn=tn+1 end end
     set(p,x,y,tn)
    end
   end
  end
 end
 return p
end

-- the sawn end of a log: a slightly squashed ring of pale wood
function cut(mat,cx,cy,rx,ry,o)
 o=o or {} local p=begin(mat,R[o.ramp or "wood"],o)
 for y=math.floor(cy-ry-1),math.ceil(cy+ry) do for x=math.floor(cx-rx-1),math.ceil(cx+rx) do
  local u,v=(x+0.5-cx)/rx,(y+0.5-cy)/ry local d=u*u+v*v
  if d<=1.08 then local t=5
   if d>0.62 then t=(u+v<0) and 4 or 3 elseif d>0.16 and d<0.38 then t=4 elseif d<=0.1 then t=3 end
   if (u+v<-0.5) and d<0.62 then t=6 end
   set(p,x,y,t+(o.shift or 0)) end
 end end
 return p
end

-- a sharpened tip on an upright log
function tip(mat,cx,y,w,h,o)
 o=o or {}
 local lean=o.lean or 0
 poly(mat,"wood",{{cx-w/2,y},{cx+lean,y-h},{cx,y+1.5}},5,o)
 poly(mat,"wood",{{cx,y+1.5},{cx+lean,y-h},{cx+w/2,y}},4,o)
end

-- an irregular faceted stone: lit top, front, shaded right side
function stone(mat,cx,cy,rx,ry,seed,o)
 o=o or {} local rn=o.ramp or "stone" local p=begin(mat,R[rn],o) local pts={} local n=o.n or 8
 for i=0,n-1 do local a=i/n*math.pi*2+hash(i,seed,1)*0.5 local m=0.82+hash(i,seed,2)*0.34
  pts[#pts+1]={cx+math.cos(a)*rx*m, cy+math.sin(a)*ry*m} end
 local b=o.tone or 4
 each(pts,function(x,y)
  local u,v=(x+0.5-cx)/rx,(y+0.5-cy)/ry
  local t=b
  if v<-0.15+u*0.25+(hash(x//3,seed,3)-0.5)*0.35 then t=b+1 if u<-0.1 and v<-0.5 then t=b+2 end
  elseif u>0.35+(hash(y//3,seed,4)-0.5)*0.4 then t=b-2
  elseif v>0.45 then t=b-1 end
  local h=hash(x,y,seed+9) if h<0.09 then t=t-1 elseif h>0.95 then t=t+1 end
  set(p,x,y,t)
 end)
 return p
end

local function bez(a,b,c,t) local m=1-t return m*m*a[1]+2*m*t*b[1]+t*t*c[1], m*m*a[2]+2*m*t*b[2]+t*t*c[2] end

-- one leaf along a curve: light half, dark half, a midrib; serrate tears the edge
function leaf(mat,rn,a,b,c,w,o)
 o=o or {} if o.leafy==nil then o.leafy=true end
 local p=begin(mat,R[rn],o) local s=o.seed or (#C.parts*5)
 local base=o.tone or (#p.r-2)
 local left,right={},{} local mid={}
 for i=0,12 do local t=i/12 local x,y=bez(a,b,c,t)
  local x2,y2=bez(a,b,c,math.min(1,t+0.03)) local x1,y1=bez(a,b,c,math.max(0,t-0.03))
  local dx,dy=x2-x1,y2-y1 local L=math.sqrt(dx*dx+dy*dy) local nx,ny=-dy/L,dx/L
  if nx*-0.55+ny*-0.83<0 then nx,ny=-nx,-ny end
  local hw=w/2*math.sin(math.pi*(t*0.86+0.08))
  if o.serrate and i%2==1 then hw=hw*0.55 end
  mid[#mid+1]={x,y,nx,ny,hw}
  left[#left+1]={x+nx*hw,y+ny*hw} right[#right+1]={x-nx*hw,y-ny*hw}
 end
 local function half(side,tn)
  local q={} for _,v in ipairs(side) do q[#q+1]=v end
  for i=#mid,1,-1 do q[#q+1]={mid[i][1],mid[i][2]} end
  each(q,function(x,y) local t=tn local h=hash(x,y,s) if h<0.08 then t=t-1 elseif h>0.93 then t=t+1 end set(p,x,y,t) end)
 end
 half(left,base+1) half(right,base-1)
 for i=0,24 do local x,y=bez(a,b,c,i/24) set(p,x,y,(i<18) and base-2+(o.rib or 0) or base) end
 return p
end

-- palm frond: a spine with many narrow leaflets
function frond(mat,rn,a,b,c,len,o)
 o=o or {} local base=o.tone or (#R[rn]-2)
 local n=o.n or 7
 for i=1,n do local t=i/(n+1) local x,y=bez(a,b,c,t)
  local x2,y2=bez(a,b,c,math.min(1,t+0.08)) local dx,dy=x2-x,y2-y local L=math.sqrt(dx*dx+dy*dy)
  if L>0 then dx,dy=dx/L,dy/L
   for _,sd in ipairs({-1,1}) do
    local nx,ny=-dy*sd,dx*sd
    local l=len*(1-t*0.45)*(0.85+hash(i,sd,o.seed or 3)*0.3)
    local ex,ey=x+(nx*0.75+dx*0.75)*l, y+(ny*0.75+dy*0.75)*l+(o.droop or 1.5)
    local lit=(nx*-0.55+ny*-0.83)>0
    leaf(mat,rn,{x,y},{(x+ex)/2+dx,(y+ey)/2-0.5},{ex,ey},o.w or 3,{tone=base+(lit and 0 or -1),leafy=o.leafy,noink=o.noink})
   end
  end
 end
 line(mat,o.spine or rn,a[1],a[2],b[1],b[2],o.spinetone or 3,{leafy=true})
 line(mat,o.spine or rn,b[1],b[2],c[1],c[2],o.spinetone or 3,{leafy=true})
end

function line(mat,rn,x0,y0,x1,y1,t,o)
 local p=begin(mat,R[rn],o or {noink=true,noshade=true})
 local n=math.ceil(math.max(math.abs(x1-x0),math.abs(y1-y0)))
 for i=0,n do local k=n==0 and 0 or i/n set(p,x0+(x1-x0)*k+0.5,y0+(y1-y0)*k+0.5,t) end
 return p
end
function dots(mat,rn,list,t,o)
 local p=begin(mat,R[rn],o or {noink=true,noshade=true})
 for _,d in ipairs(list) do set(p,d[1],d[2],d[3] or t) end
 return p
end
-- twisted rope or vine: alternating tones along the run
function rope(mat,x0,y0,x1,y1,thick,o)
 o=o or {} local p=begin(mat,R[o.ramp or "dry"],o)
 local n=math.ceil(math.max(math.abs(x1-x0),math.abs(y1-y0))*1.0)
 for i=0,n do local k=n==0 and 0 or i/n local x,y=x0+(x1-x0)*k, y0+(y1-y0)*k+(o.sag or 0)*4*k*(1-k)
  local t=((i//1)%3==0) and 4 or 6
  set(p,x+0.5,y+0.5,t)
  if thick and thick>1 then if math.abs(x1-x0)>=math.abs(y1-y0) then set(p,x+0.5,y+1.5,t-2) else set(p,x+1.5,y+0.5,t-2) end end
 end
 return p
end
-- a lashing: a few short turns across a joint
function lash(cx,cy,w,h) for i=0,h-1,2 do rope("rope",cx-w/2,cy+i,cx+w/2,cy+i-1,1) end end

-- flame tongue: nested tapering shapes, leaning by "lean"
function tongue(cx,by,w,h,lean,seed)
 local layers={{1,1,2},{0.72,0.8,3},{0.48,0.6,4},{0.26,0.4,5}}
 for li,l in ipairs(layers) do
  local ww,hh=w*l[1],h*l[2]
  local a=(hash(seed,li,1)-0.5)*1.5
  poly("flame","flame",{{cx-ww/2,by-1},{cx-ww*0.55,by-hh*0.3},{cx-ww*0.18+a,by-hh*0.55},{cx-ww*0.24+lean*0.6,by-hh*0.75},
   {cx+lean+a,by-hh},{cx+ww*0.08+lean*0.4,by-hh*0.66},{cx+ww*0.46,by-hh*0.45},{cx+ww*0.55,by-hh*0.22},{cx+ww/2,by-1},{cx,by+1}},l[3],{noink=true,noshade=true})
 end
 if w>6 then poly("flame","flame",{{cx-w*0.1,by-1},{cx,by-h*0.24},{cx+w*0.12,by-1}},6,{noink=true,noshade=true}) end
end

-- compose: contact shadows, ink outline broken on lit top edges
local function compose()
 local w,h=C.w,C.h
 local own={} -- index -> part number
 for i,p in ipairs(C.parts) do for k,_ in pairs(p.px) do own[k]=i end end
 for i,p in ipairs(C.parts) do
  if not p.noshade then
   for k,_ in pairs(p.px) do if own[k]==i then
    local x,y=k%w,k//w
    for _,d in ipairs({{1,0},{0,1},{1,1}}) do
     local X,Y=x+d[1],y+d[2]
     if C.wrap then X=X%w end
     if X<w and Y<h then local m=Y*w+X local j=own[m]
      if j and j<i and not C.parts[j].noshade then local q=C.parts[j] if not q.done then q.done={} end
       if not q.done[m] then q.done[m]=true q.px[m]=math.max(1,q.px[m]-(p.leafy and 1 or 2)) end end
     end
    end
   end end
  end
 end
 local ink={}
 for y=0,h-1 do for x=0,w-1 do local k=y*w+x
  if not own[k] then
   local function at(X,Y) if C.wrap then X=X%w end if X<0 or Y<0 or X>=w or Y>=h then return nil end
    local j=own[Y*w+X] if not j then return nil end return C.parts[j], Y*w+X end
   local below,bk=at(x,y+1) local above=at(x,y-1) local l=at(x-1,y) local r=at(x+1,y)
   local function solid(p) return p and not p.noink and not p.leafy end
   if solid(above) or solid(l) or solid(r) then ink[k]=true
   elseif solid(below) then
    if lum(below.r[below.px[bk]])<130 then ink[k]=true end
   end
  end
 end end
 -- leafy edges: dark underside instead of ink
 for k,i in pairs(own) do local p=C.parts[i]
  if p.leafy and (k//w)+1<h and not own[k+w] then p.px[k]=math.max(1,p.px[k]-2) end
 end
 return ink
end

-- save layers (one per run of the same material) to .aseprite, and a flat PNG
function save(name)
 local ink=compose()
 local spr=Sprite(C.w,C.h,ColorMode.RGB)
 local first=spr.layers[1]
 local layer,img,last,n=nil,nil,nil,0
 local function flush() if layer then spr:newCel(layer,1,img,Point(0,0)) end end
 local function open(mat) flush() n=n+1 layer=spr:newLayer() layer.name=mat.."_"..n img=Image(C.w,C.h,ColorMode.RGB) last=mat end
 for _,p in ipairs(C.parts) do
  if p.mat~=last then open(p.mat) end
  for k,t in pairs(p.px) do img:drawPixel(k%C.w,k//C.w,p.r[t]) end
 end
 open("outline") for k,_ in pairs(ink) do img:drawPixel(k%C.w,k//C.w,INK) end
 flush()
 spr:deleteLayer(first)
 spr:saveAs(name..".aseprite")
 local flat=Image(C.w,C.h,ColorMode.RGB) flat:drawSprite(spr,1)
 flat:saveAs(name..".png")
 spr:close()
end
