-- shared helpers for the big places (art-lab only)
DIR = "D:/Monkey Island/art-lab/8-big-places/"
local pc = app.pixelColor
function C(h) return pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end
function R(s) local t={} for h in s:gmatch("%x+") do t[#t+1]=C(h) end return t end
INK = C"1e181e"; INK2 = C"302628"; DARK = C"171319"
CREAM = R"75736f a29c8c c9c0a6 cbd0c2 f4eeda"
RUST  = R"5c2f22 803f22 a2592a c45a2a e87828"
RED   = R"3a2028 5e2a2a 873a30 a95238 d26f50"
WOOD  = R"2e1f16 453120 5d3f29 8a623c b48854 e6cc90"
OLDW  = R"292824 453120 5d4c3c 75685a a29c8c c9c0a6"
SAND  = R"735738 9a8d6c ae9468 c7ae7c cebd92 d9c48f"
LEAF  = R"203426 2a4232 3c5634 526a3e 6c7e4a 8c9a58"
BLEAF = R"121f1f 1f4542 2a574e 37685a 487a66 5c8c72"
VINE  = R"1f4228 2f5f2c 4a7f32 709552 8aab60"
STONE = R"292824 46453e 68665c 7c796c 8a8676 a4a090"
WETST = R"171319 292824 343a48 46453e 68665c 7c796c"
STEEL = R"343a48 2b4452 45697a 6a7589 9ba7b6 a8ccc8"
SEA   = R"0e3242 224860 3f8088 64a79f 8bc3b0 dbf0e6 edf7ed"
FIRE  = R"ac473c e87828 eb9638 ffd56c"

function hash(x,y,s)
  local h = (math.floor(x)*374761393 + math.floor(y)*668265263 + (s or 0)*982451653) % 2147483647
  h = ((h ~ (h >> 13)) * 1274126177) % 2147483647
  return (h ~ (h >> 16)) % 1000 / 1000
end
function noise(x,y,s,sc)
  x,y = x/sc, y/sc
  local xi,yi = math.floor(x), math.floor(y)
  local fx,fy = x-xi, y-yi
  fx,fy = fx*fx*(3-2*fx), fy*fy*(3-2*fy)
  local a,b,c,d = hash(xi,yi,s),hash(xi+1,yi,s),hash(xi,yi+1,s),hash(xi+1,yi+1,s)
  return a+(b-a)*fx + (c-a)*fy + (a-b-c+d)*fx*fy
end
function pick(ramp,i) i=math.floor(i+0.5) if i<1 then i=1 elseif i>#ramp then i=#ramp end return ramp[i] end

function new(w,h) return Image(w,h,ColorMode.RGB) end
function P(img,x,y,c) x,y=math.floor(x),math.floor(y) if x>=0 and y>=0 and x<img.width and y<img.height then img:drawPixel(x,y,c) end end
function G(img,x,y) if x<0 or y<0 or x>=img.width or y>=img.height then return 0 end return img:getPixel(x,y) end
function solid(v) return pc.rgbaA(v)>0 end
function rect(img,x,y,w,h,c) for j=y,y+h-1 do for i=x,x+w-1 do P(img,i,j,c) end end end
function line(img,x0,y0,x1,y1,c,w)
  local n=math.max(math.abs(x1-x0),math.abs(y1-y0),1)
  for k=0,n do local x,y=x0+(x1-x0)*k/n, y0+(y1-y0)*k/n
    for a=0,(w or 1)-1 do for b=0,(w or 1)-1 do P(img,x+a+0.5,y+b+0.5,c) end end end
end
-- scanline polygon; fn(x,y) returns a colour or nil. jag roughens the edge
function poly(img,pts,fn,jag,seed)
  local y0,y1=1e9,-1e9
  for i=1,#pts,2 do y0=math.min(y0,pts[i+1]) y1=math.max(y1,pts[i+1]) end
  jag=jag or 0
  for y=math.floor(y0)-jag,math.ceil(y1)+jag do
    for x=0,img.width-1 do
      local tx,ty=x+0.5,y+0.5
      if jag>0 then tx=tx+(noise(x,y,seed or 7,5)-0.5)*jag*2 ty=ty+(noise(x,y,(seed or 7)+3,5)-0.5)*jag*2 end
      local inside=false
      local n=#pts
      local jx,jy=pts[n-1],pts[n]
      for i=1,n,2 do
        local ix,iy=pts[i],pts[i+1]
        if (iy>ty)~=(jy>ty) and tx < (jx-ix)*(ty-iy)/(jy-iy)+ix then inside=not inside end
        jx,jy=ix,iy
      end
      if inside then local c = type(fn)=="function" and fn(x,y) or fn
        if c and c~=fn or type(fn)~="function" then P(img,x,y,c) end end
    end
  end
end
-- ink outline, broken where the light hits the top edge
function outline(img,col,keep)
  local add={}
  for y=0,img.height-1 do for x=0,img.width-1 do
    if not solid(G(img,x,y)) then
      local below=solid(G(img,x,y+1))
      local any = below or solid(G(img,x,y-1)) or solid(G(img,x-1,y)) or solid(G(img,x+1,y))
      if any and not (below and not keep and noise(x,y,91,6)>0.52) then add[#add+1]={x,y} end
    end end end
  for _,p in ipairs(add) do P(img,p[1],p[2],col or INK) end
end
function blit(dst,src,dx,dy)
  for y=0,src.height-1 do for x=0,src.width-1 do local v=src:getPixel(x,y) if solid(v) then P(dst,x+(dx or 0),y+(dy or 0),v) end end end
end
-- draw a part on its own layer, outline it, lay it on the picture
function part(dst,fn,ink) local l=new(dst.width,dst.height) fn(l) if ink~=false then outline(l,ink or INK) end blit(dst,l) end

-- faceted rock: jittered cells, each a little boulder face lit from the upper left
function rock(img,pts,ramp,opt)
  opt=opt or {}
  local cw,ch,seed=opt.cw or 22, opt.ch or 18, opt.seed or 1
  local base=opt.base or 3
  local function near(x,y)
    local gx,gy=math.floor(x/cw),math.floor(y/ch)
    local d1,d2,bx,by,id=1e9,1e9,0,0,0
    for j=gy-1,gy+1 do for i=gx-1,gx+1 do
      local sx=(i+0.15+0.7*hash(i,j,seed))*cw
      local sy=(j+0.15+0.7*hash(i,j,seed+1))*ch
      local d=((x-sx)/cw)^2+((y-sy)/ch)^2
      if d<d1 then d2=d1 d1=d bx=sx by=sy id=i*131+j elseif d<d2 then d2=d end
    end end
    return math.sqrt(d2)-math.sqrt(d1), (x-bx)/cw, (y-by)/ch, id
  end
  poly(img,pts,function(x,y)
    local wx=x+(noise(x,y,seed+9,7)-0.5)*7
    local wy=y+(noise(x,y,seed+11,7)-0.5)*7
    local edge,dx,dy,id=near(wx,wy)
    if edge<0.09 then return pick(ramp, dy>0.05 and base-2 or base-1) end
    local t=base + (hash(id,3,seed)-0.5)*1.2
    local lit = -dy*1.6 - dx*0.9
    if lit>0.55 then t=t+2 elseif lit>0.12 then t=t+1 elseif lit<-0.5 then t=t-1 end
    if noise(x,y,seed+5,3)>0.74 and (x+y)%2==0 then t=t-1 end
    if opt.shade then t=t+opt.shade(x,y) end
    return pick(ramp,t)
  end, opt.jag or 3, seed)
end
-- a clump of leaves or moss: overlapping small leaves, dark underneath, no ink
function clump(img,cx,cy,rx,ry,ramp,seed)
  local n=math.floor(rx*ry/5)+4
  local list={}
  for k=1,n do
    local a=hash(k,1,seed)*6.283
    local r=math.sqrt(hash(k,2,seed))
    list[#list+1]={cx+math.cos(a)*r*rx, cy+math.sin(a)*r*ry, k}
  end
  table.sort(list,function(a,b) return a[2]>b[2] end)
  table.sort(list,function(a,b) return (a[2]-cy)/ry+(a[1]-cx)/rx*0.5 > (b[2]-cy)/ry+(b[1]-cx)/rx*0.5 end)
  for _,l in ipairs(list) do
    local x,y,k=l[1],l[2],l[3]
    local lit=-(y-cy)/ry*1.6-(x-cx)/rx*0.8
    local t=3+lit*1.4+(hash(k,3,seed)-0.5)
    local dir=hash(k,4,seed)<0.5 and 1 or -1
    for i=-2,2 do P(img,x+i,y+math.floor(i*dir/2),pick(ramp,t)) end
    for i=-1,1 do P(img,x+i,y+1+math.floor(i*dir/2),pick(ramp,t-1)) end
    P(img,x-dir,y-1-0,pick(ramp,t+1))
  end
end
-- a hanging or creeping vine
function vine(img,x,y,len,seed,ramp,dx)
  ramp=ramp or VINE
  for i=0,len do
    local vx=x+math.floor((noise(i,seed,3,9)-0.5)*9 + (dx or 0)*i)
    P(img,vx,y+i,ramp[2]) P(img,vx+1,y+i,ramp[1])
    if i%4==0 then local s=(i%8==0) and -1 or 1
      P(img,vx+s*2,y+i,ramp[4]) P(img,vx+s*3,y+i,ramp[3]) P(img,vx+s*2,y+i+1,ramp[2]) P(img,vx+s,y+i,ramp[3]) end
  end
end
-- blotches of moss, rust or lichen, only on already painted pixels
function patch(img,cx,cy,rx,ry,ramp,seed)
  for y=cy-ry,cy+ry do for x=cx-rx,cx+rx do
    local d=((x-cx)/rx)^2+((y-cy)/ry)^2 + (noise(x,y,seed,4)-0.5)*1.4
    if d<0.8 and solid(G(img,x,y)) and G(img,x,y)~=INK then
      local t=3 if d<0.25 then t=4 end
      if noise(x,y,seed+2,2)>0.62 then t=t-1 end
      if y>cy+ry*0.3 then t=t-1 end
      P(img,x,y,pick(ramp,t)) end
  end end
end
-- everything under yfn(x) is seen through water: sea tones, broken by ripples
function sink(img,yfn,seed,foam)
  for x=0,img.width-1 do
    local wl=math.floor(yfn(x)+(noise(x,0,seed,6)-0.5)*3)
    for y=wl,img.height-1 do
      local v=G(img,x,y)
      if solid(v) then
        local lum=(pc.rgbaR(v)*3+pc.rgbaG(v)*6+pc.rgbaB(v))/10
        local d=y-wl
        local sx=x+math.floor(math.sin(y*0.55+noise(x,y,seed,9)*3)*2)
        local rip=noise(sx,y*4,seed+4,9)
        local c
        if d>34 then c = lum>130 and SEA[2] or SEA[1]
        elseif d>13 then c = lum>160 and SEA[3] or (lum>75 and SEA[2] or SEA[1])
        else c = lum>160 and SEA[4] or (lum>95 and SEA[3] or SEA[2]) end
        if rip>0.72 and d%3==0 then c = d>20 and SEA[2] or SEA[4] end
        if d>26 and noise(x,y,seed+6,5)>0.8 and (x+y)%2==0 then c=0 end
        img:drawPixel(x,y,c)
      end
    end
    if foam~=false then
      for k=-1,2 do
        if solid(G(img,x,wl+k)) then
          local n=noise(x,k*7,seed+8,5)
          if k==0 and n>0.3 then P(img,x,wl,SEA[n>0.62 and 7 or 6])
          elseif k==1 and n>0.55 then P(img,x,wl+1,SEA[5])
          elseif k==-1 and n>0.7 then P(img,x,wl-1,SEA[6]) end
        end
      end
    end
  end
end
-- short wave dashes and foam round things standing in water
function waves(img,x,y,w,seed)
  for i=0,w do if noise(i,y,seed,5)>0.35 then
    local yy=y+math.floor(math.sin(i/9+seed)*1.5)
    P(img,x+i,yy,SEA[noise(i,1,seed,7)>0.6 and 7 or 6])
    if noise(i,2,seed,4)>0.55 then P(img,x+i,yy+1,SEA[4]) end end end
end
-- the survivor, 26 pixels tall, standing with feet at (x,y)
function survivor(img,x,y)
  local l=new(img.width,img.height)
  local hair,skin,sk2,shirt,sh2,leg,lg2,boot=C"3e2c1d",C"aa8062",C"8c664e",C"a0788c",C"7a5a6c",C"55586a",C"3f4150",C"2e1f16"
  local ox,oy=x-8,y-25
  local function r(a,b,w,h,c) rect(l,ox+a,oy+b,w,h,c) end
  r(5,1,7,3,hair) r(4,3,9,3,hair) r(5,4,7,6,skin) r(4,4,2,3,hair) r(10,5,2,5,sk2)
  r(6,6,1,1,INK) r(9,6,1,1,INK)
  r(4,10,9,7,shirt) r(10,10,3,7,sh2) r(2,11,2,6,shirt) r(13,11,2,6,sh2) r(2,17,2,2,skin) r(13,17,2,2,sk2)
  r(5,17,7,2,leg) r(5,19,3,5,leg) r(9,19,3,5,lg2) r(4,24,4,2,boot) r(9,24,4,2,boot)
  outline(l,INK,true) blit(img,l)
end
function save(img,name)
  local s=Sprite(img.width,img.height,ColorMode.RGB)
  s.cels[1].image=img s.cels[1].position=Point(0,0)
  s:saveAs(DIR..name..".aseprite")
  s:saveCopyAs(DIR..name..".png")
  s:close()
end
-- contact sheet: cols wide, each picture at scale k on a flat ground
function sheet(names,cols,k,bg,out)
  local imgs={} for i,n in ipairs(names) do imgs[i]=Image{fromFile=DIR..n..".png"} end
  local w,h=imgs[1].width,imgs[1].height
  local rows=math.ceil(#imgs/cols)
  local W,H=cols*(w*k+8)+8, rows*(h*k+8)+8
  local o=new(W,H)
  for p in o:pixels() do p(C(bg)) end
  for i,im in ipairs(imgs) do
    local ox,oy=8+((i-1)%cols)*(w*k+8), 8+math.floor((i-1)/cols)*(h*k+8)
    for y=0,h*k-1 do for x=0,w*k-1 do local v=im:getPixel(math.floor(x/k),math.floor(y/k)) if solid(v) then o:drawPixel(ox+x,oy+y,v) end end end
    for n=1,i do rect(o,ox+4+(n-1)*7,oy+4,4,10,C"f4eeda") end
  end
  o:saveAs(out)
end
