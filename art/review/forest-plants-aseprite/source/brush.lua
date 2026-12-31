-- Aseprite pencil helpers. Every shape below is placed by hand in plants.lua;
-- each plant is saved as a layered .aseprite plus a .png.
local B={}
local OUT=app.params.out or "out"
local function col(h) return app.pixelColor.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5,6),16),255) end
function B.new(w,h) B.s=Sprite(w,h,ColorMode.RGB); B.w=w;B.h=h; B.first=true end
function B.layer(n)
  if B.first then B.l=B.s.layers[1]; B.first=false else B.l=B.s:newLayer() end
  B.l.name=n; if B.l:cel(1) then B.s:deleteCel(B.l:cel(1)) end
  B.c=B.s:newCel(B.l,1,Image(B.w,B.h,ColorMode.RGB),Point(0,0)); B.img=B.c.image
end
function B.p(x,y,c,only)
  x=math.floor(x+.5);y=math.floor(y+.5)
  if x<0 or y<0 or x>=B.w or y>=B.h then return end
  if only and app.pixelColor.rgbaA(B.img:getPixel(x,y))==0 then return end
  B.img:drawPixel(x,y,type(c)=="string" and col(c) or c)
end
-- px(colour, x,y, x,y, ...)
function B.px(c,t) for i=1,#t,2 do B.p(t[i],t[i+1],c) end end
function B.on(c,t) for i=1,#t,2 do B.p(t[i],t[i+1],c,true) end end
local function seg(x0,y0,x1,y1,f) local n=math.max(math.abs(x1-x0),math.abs(y1-y0),1); n=math.ceil(n); for i=0,n do f(x0+(x1-x0)*i/n,y0+(y1-y0)*i/n,i/n) end end
function B.line(c,t,only) for i=1,#t-3,2 do seg(t[i],t[i+1],t[i+2],t[i+3],function(x,y) B.p(x,y,c,only) end) end end
function B.poly(c,t)
  local n=#t//2; for y=0,B.h-1 do local xs={}
    for i=0,n-1 do local x0,y0=t[i*2+1],t[i*2+2]; local j=(i+1)%n; local x1,y1=t[j*2+1],t[j*2+2]
      if (y0<=y and y1>y) or (y1<=y and y0>y) then xs[#xs+1]=x0+(y-y0)*(x1-x0)/(y1-y0) end end
    table.sort(xs); for i=1,#xs-1,2 do for x=math.floor(xs[i]+.5),math.floor(xs[i+1]+.5) do B.p(x,y,c) end end end
  local u={table.unpack(t)}; u[#u+1]=t[1];u[#u+1]=t[2]; B.line(c,u)
end
-- a bent stroke through a control point; colours run from root to tip
function B.bend(x0,y0,cx,cy,x1,y1,cs)
  local n=math.ceil((math.abs(x1-x0)+math.abs(y1-y0)+math.abs(cx-x0)+math.abs(cy-y0)))+2
  for i=0,n do local t=i/n; local a,b,c=(1-t)^2,2*t*(1-t),t*t
    B.p(a*x0+b*cx+c*x1,a*y0+b*cy+c*y1,cs[math.min(#cs,1+math.floor(t*#cs))]) end
end
function B.at(x0,y0,cx,cy,x1,y1,t) local a,b,c=(1-t)^2,2*t*(1-t),t*t; return a*x0+b*cx+c*x1,a*y0+b*cy+c*y1 end
-- letter picture
function B.grid(x,y,map,rows) for j,r in ipairs(rows) do for i=1,#r do local c=map[r:sub(i,i)]; if c then B.p(x+i-1,y+j-1,c) end end end end
-- checkered rim like the shadows under the game's trees
function B.shadow(cx,cy,rx,ry)
  local c=app.pixelColor.rgba(10,20,12,76)
  for y=-ry,ry do for x=-rx,rx do local d=(x/(rx+.5))^2+(y/(ry+.5))^2
    if d<=.5 or (d<=1 and (x+y)%2==0) then B.p(cx+x,cy+y,c) end end end
end
function B.flip(rows) local o={} for i,r in ipairs(rows) do o[i]=r:reverse() end return o end
function B.save(n) B.s:saveCopyAs(OUT.."/"..n..".aseprite"); B.s:saveCopyAs(OUT.."/"..n..".png"); B.s:close() end
return B
