dofile("D:/Monkey Island/art-lab/6-food-and-luggage/items.lua")
local I,R,L=I,R,L
local H=L.hex
local function ramp(t) local r={} for i,h in ipairs(t) do r[i]=H(h) end return r end
R.husk=ramp{"171319","2e1f16","453120","5d3f29","8a623c"}
R.shellin=ramp{"2e1f16","453120","5d3f29","8a623c","b48854"}
R.raw=ramp{"0e3242","224860","3a6070","6896a6","a8ccc8"}
R.belly=ramp{"45697a","9ba7b6","c9c0a6","e2eee8","edf7ed"}
R.soil=ramp{"171319","2e1f16","3e2c1d","5d3f29","735738"}
R.violet=ramp{"3a2028","5e2a2a","6e3448","8c4a5c","b06a70"}
R.taro=ramp{"302628","453120","5d4a3c","7c6450","9a8d6c"}
R.tarof=ramp{"75736f","a29c8c","c9c0a6","d9c48f","f4eeda"}
R.orange=ramp{"5c2f22","a2592a","c45a2a","e87828","eb9638"}
R.pale2=ramp{"75736f","9a8d6c","c7ae7c","d9c48f","f4eeda"}
R.cooked=ramp{"2e1f16","453120","803f22","a2592a","c45a2a"}
R.dried=ramp{"171319","3a2028","5e2a2a","803f22","a2592a"}
R.burnt=ramp{"171319","1e181e","302628","453120","5d3f29"}
R.glass=ramp{"1f4542","37685a","5c8c72","8bc3b0","dbf0e6"}
R.frost=ramp{"45697a","64a79f","8bc3b0","a8ccc8","dbf0e6"}
R.brownglass=ramp{"2e1f16","5c2f22","803f22","a2592a","e6cc90"}

-- an irregular solid shaded by form. o: cx,cy,rx,ry,seed,rough,bias,flat(front plane strength)
function I.body(c,poly,rm,o)
 o=o or {}
 local minx,miny,maxx,maxy=99,99,-9,-9
 for _,p in ipairs(poly) do minx=math.min(minx,p[1]) maxx=math.max(maxx,p[1]) miny=math.min(miny,p[2]) maxy=math.max(maxy,p[2]) end
 local cx,cy=o.cx or (minx+maxx)/2, o.cy or (miny+maxy)/2
 local rx,ry=o.rx or (maxx-minx)/2+0.3, o.ry or (maxy-miny)/2+0.3
 local seed=o.seed or 3
 local id=c:part()
 for y=0,c.h-1 do for x=0,c.w-1 do if L.inpoly(x+0.5,y+0.5,poly) then
  local nx,ny=(x+0.5-cx)/rx,(y+0.5-cy)/ry
  local j=(L.noise(x,y,o.size or 3,seed)-0.5)*(o.rough or 0.7)
  local nz=math.sqrt(math.max(0.04,1-math.min(1,nx*nx+ny*ny)))
  local t=L.toneOf(nx+j,ny+j*0.6,nz*(o.flat or 0.85))+(o.bias or 0)
  c:put(x,y,rm,t,o.soft,id)
 end end end
 return id
end
-- ellipse outline as polygon with wobble
function I.egg(cx,cy,rx,ry,seed,tilt,j,taper)
 local r=L.rng(seed) local out={}
 local ca,sa=math.cos(tilt or 0),math.sin(tilt or 0)
 for i=0,15 do
  local a=i/16*math.pi*2
  local k=1+r(-(j or 0.07),j or 0.07)
  local u,v=math.cos(a)*rx*k, math.sin(a)*ry*k
  v=v*(1-(taper or 0)*math.cos(a))
  out[#out+1]={cx+u*ca-v*sa, cy+u*sa+v*ca}
 end
 return out
end
-- recolour pixels already drawn, inside a polygon, keeping their tone
function I.patch(c,poly,rm,d)
 c:each(function(x,y,p) if L.inpoly(x+0.5,y+0.5,poly) then p.r=rm p.t=math.max(1,math.min(#rm,p.t+(d or 0))) end end)
end
-- set pixels only where something is already drawn
function I.on(c,rm,t,list) for _,p in ipairs(list) do local q=c:get(p[1],p[2]) if q then q.r=rm q.t=t end end end
function I.strokes(c,n,seed,len,dx,dy,d)
 local r=L.rng(seed) local keys={}
 c:each(function(x,y,p) keys[#keys+1]={x,y} end)
 for i=1,n do local k=keys[math.floor(r(1,#keys+0.99))]
  for j=0,len-1 do c:add(math.floor(k[1]+dx*j+0.5),math.floor(k[2]+dy*j+0.5),(i%3==0) and 1 or d) end end
end
