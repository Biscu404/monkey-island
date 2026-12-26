dofile("D:/Monkey Island/art-lab/8-big-places/lib.lua")
local BASALT=R"171319 221f26 302b32 413a40 554c4e 6e6462"
local GREY=R"292824 46453e 68665c 7c796c 8a8676 a4a090"
local PALE=R"75736f 9a8d6c c7ae7c d9c48f e8dcb8 f4eeda"
local BROWN=R"2e1f16 453120 5d3f29 7a5636 94703e b48854"
local DEAD=R"46453e 68665c 8a8676 a29c8c c9c0a6 f4eeda"
local WHITE=SEA
local function stone(img,pts,ramp,seed,cw,ch) part(img,function(l) rock(l,pts,ramp,{seed=seed,cw=cw or 18,ch=ch or 16,jag=2}) end) end
local function dome(img,x,y,rx,ry,ramp,seed,cw,ch) stone(img,{x-rx,y, x-rx*0.75,y-ry*0.7, x-rx*0.2,y-ry, x+rx*0.5,y-ry*0.85, x+rx,y-ry*0.2, x+rx*0.8,y+ry*0.2, x-rx*0.7,y+ry*0.18},ramp,seed,cw,ch) end
local function disc(img,cx,cy,rx,ry,fn,seed,rough)
  for y=cy-ry-4,cy+ry+4 do for x=cx-rx-4,cx+rx+4 do
    local d=((x-cx)/rx)^2+((y-cy)/ry)^2+(noise(x,y,seed,11)-0.5)*(rough or 0.4)
    if d<1 then local c=fn(x,y,d,(y-cy)/ry) if c then P(img,x,y,c) end end
  end end
end
local function ring(img,cx,cy,rx,ry,seed)
  disc(img,cx,cy,rx+9,ry+5,function(x,y,d) if d>0.72 and noise(x,y,seed,4)>0.45 then return SEA[d>0.86 and 5 or 7] end if d>0.6 and (x+y)%2==0 then return SEA[4] end end,seed)
end
local function jet(img,x,y,h,w,seed)
  for j=0,h do local t=j/h
    local half=w*(0.45+t*t*1.5)+ (noise(j,1,seed,5)-0.5)*4
    for i=math.floor(-half),math.floor(half) do
      local v=noise((i+x)*4,j+x,seed,7)
      local edge=math.abs(i)/math.max(1,half)
      if not (edge>0.7 and (i+j)%2==0) and not (t>0.82 and v<0.45) then
        P(img,x+i,y-j, SEA[v>0.55 and 7 or (i<0 and 6 or (v>0.3 and 5 or 4))]) end
    end
  end
  for k=1,int_ or 26 do local i,j=x+(hash(k,1,seed)-0.5)*w*9, y-h-6+hash(k,2,seed)*h*0.35 rect(img,math.floor(i),math.floor(j),2,2,SEA[hash(k,3,seed)>0.5 and 7 or 6]) end
end
local function nest(img,x,y)
  part(img,function(l) for k=1,24 do local i=hash(k,1,x)*16-8 line(l,x+i,y+hash(k,2,x)*4,x+i+6,y+hash(k,3,x)*5-1,WOOD[3+k%3]) end rect(l,x-3,y-2,3,3,CREAM[5]) rect(l,x+2,y-1,3,3,CREAM[4]) end)
  part(img,function(l) rect(l,x+6,y-7,6,4,CREAM[5]) rect(l,x+11,y-9,3,3,CREAM[5]) P(l,x+14,y-8,FIRE[2]) rect(l,x+4,y-6,3,2,CREAM[1]) end)
end
local function shell(img,x,y,s,seed)
  part(img,function(l) for a=-6,6 do local an=a*0.2 local len=s*(1-math.abs(a)*0.03)
      line(l,x,y,x+math.sin(an)*len,y-math.cos(an)*len,(a%2==0) and CREAM[a<0 and 5 or 4] or RED[5],3) end
    rect(l,x-4,y-2,9,4,CREAM[2]) end)
end
local function fan(img,x,y,s,ramp,seed)
  for a=-7,7 do local an=a*0.17+(hash(a,1,seed)-0.5)*0.1 local len=s*(0.7+hash(a,2,seed)*0.35)
    line(img,x,y,x+math.sin(an)*len,y-math.cos(an)*len,ramp[3],1)
    for r=6,math.floor(len),5 do local i,j=x+math.sin(an)*r,y-math.cos(an)*r line(img,i-2,j,i+2,j,ramp[4]) P(img,i,j-1,ramp[5]) end end
  rect(img,x-1,y,3,4,ramp[2])
end
local function crab(img,x,y) part(img,function(l) rect(l,x,y,7,4,RUST[4]) rect(l,x+1,y,4,1,RUST[5]) P(l,x-2,y-1,RUST[4]) P(l,x-1,y,RUST[3]) P(l,x+8,y-1,RUST[4]) P(l,x+7,y,RUST[3]) for i=0,6,3 do P(l,x+i,y+4,RUST[2]) end P(l,x+2,y+1,DARK) P(l,x+4,y+1,DARK) end) end

-- ===== Whistling Keys (480x270) =====
local keys={}
local function chimney(img,x,y,h,w,seed)
  ring(img,x,y,math.floor(w*1.5),10,seed)
  stone(img,{x-w,y, x-w*0.7,y-h*0.55, x-w*0.55,y-h, x+w*0.45,y-h-4, x+w*0.65,y-h*0.5, x+w,y, x,y+6},GREY,seed,14,18)
  disc(img,x,y-h,math.floor(w*0.45),4,function() return DARK end,seed,0.2)
  for k=1,4 do local hx,hy=math.floor(x-w*0.3+hash(k,1,seed)*w*0.6), math.floor(y-h*0.15-k*h*0.19)
    disc(img,hx,hy,3,4,function(i,j,d,v) return v<0.3 and DARK or INK2 end,seed+k,0.2) end
end
keys[1]=function(img)
  chimney(img,96,206,104,26,1) chimney(img,190,170,130,22,2) chimney(img,292,226,86,30,3) chimney(img,394,184,118,24,4) chimney(img,240,250,30,20,5)
  jet(img,190,40,30,7,6) jet(img,394,64,52,9,7) jet(img,96,102,16,5,8)
  survivor(img,292,139) end
local function shelf(img,x,y,rx,ry,seed)
  ring(img,x,y+6,rx,ry,seed)
  disc(img,x,y+8,rx,ry,function(i,j,d,v) return BASALT[v>0.5 and 2 or 3] end,seed)
  disc(img,x,y,rx,ry,function(i,j,d,v) local n=noise(i,j,seed+1,6) return BASALT[d>0.8 and (v<0 and 6 or 3) or (n>0.62 and 5 or (n<0.3 and 3 or 4))] end,seed)
  for k=1,math.floor(rx/13) do local i,j=math.floor(x+(hash(k,1,seed)-0.5)*rx*1.3), math.floor(y+(hash(k,2,seed)-0.5)*ry*1.1)
    disc(img,i,j,5,3,function(a,b,d,v) return d>0.55 and BASALT[6] or DARK end,seed+k,0.2) end
end
keys[2]=function(img)
  shelf(img,110,90,76,34,11) shelf(img,330,76,96,32,12) shelf(img,208,180,104,46,13) shelf(img,400,196,64,32,14) shelf(img,58,220,44,22,15)
  jet(img,86,84,70,6,16) jet(img,356,70,44,5,17) jet(img,246,176,128,10,18) jet(img,178,184,26,5,19)
  patch(img,180,196,22,10,VINE,3) crab(img,392,200) survivor(img,210,206) end
keys[3]=function(img)
  local function needle(x,y,h,w,seed) ring(img,x,y,w+12,9,seed)
    stone(img,{x-w,y, x-w*0.6,y-h*0.4, x-w*0.45,y-h*0.85, x-w*0.1,y-h, x+w*0.2,y-h*0.92, x+w*0.35,y-h*0.5, x+w,y, x,y+6},BROWN,seed,13,30)
    patch(img,x,math.floor(y-h*0.93),math.floor(w*0.4),5,DEAD,seed) end
  needle(70,210,128,24,21) needle(150,150,116,18,22) needle(248,238,176,28,23) needle(330,156,122,20,24) needle(420,226,146,24,25)
  nest(img,66,84) nest(img,246,66) nest(img,416,82) nest(img,148,38)
  jet(img,190,212,66,7,26) jet(img,372,196,44,6,27)
  stone(img,{272,252, 280,244, 306,246, 316,256, 292,262},GREY,29,9,8) survivor(img,294,250) end
keys[4]=function(img)
  local function terr(x,y,rx,n,seed) ring(img,x,y+8,rx+4,math.floor(rx*0.34),seed)
    for k=0,n-1 do local r=rx*(1-k*0.22) local yy=y-k*17
      disc(img,x,yy+9,math.floor(r),math.floor(r*0.34),function(i,j,d,v) local s=noise(i*5,j,seed,7) return PALE[s>0.6 and 3 or (s<0.3 and 1 or 2)] end,seed+k,0.25)
      disc(img,x,yy,math.floor(r),math.floor(r*0.34),function(i,j,d,v) if d>0.72 then return PALE[v<0 and 6 or 4] end local s=noise(i,j,seed+2,7) return PALE[s>0.6 and 5 or 4] end,seed+k,0.25)
      disc(img,math.floor(x-r*0.15),yy,math.floor(r*0.5),math.floor(r*0.15),function(i,j,d,v) return SEA[v<-0.3 and 3 or (d>0.7 and 6 or 4)] end,seed+k+40,0.3)
    end
    disc(img,math.floor(x),y-(n-1)*17,7,3,function() return DARK end,seed,0.2) return y-(n-1)*17 end
  local a=terr(112,190,82,4,31) local b=terr(344,120,70,3,32) local c=terr(350,224,88,3,33) terr(212,88,44,2,34)
  jet(img,112,a,80,7,35) jet(img,344,b,54,6,36) jet(img,350,c,30,9,37) survivor(img,196,206) end
keys[5]=function(img)
  local function bar(x0,y0,x1,y1) for k=0,40 do local t=k/40 disc(img,math.floor(x0+(x1-x0)*t),math.floor(y0+(y1-y0)*t+math.sin(t*3.14)*10),15,7,function(i,j,d) if d>0.75 then return (i+j)%2==0 and SEA[5] or nil end local n=noise(i,j,4,5) return SAND[d>0.45 and 2 or (n>0.6 and 5 or 4)] end,5) end end
  bar(94,110,246,196) bar(246,196,400,116) bar(94,110,400,116)
  local function arch(x,y,w,h,seed) ring(img,x-w//2,y,w//4,8,seed) ring(img,x+w//2,y,w//4,8,seed+1)
    stone(img,{x-w*0.7,y, x-w*0.62,y-h*0.7, x-w*0.3,y-h, x+w*0.25,y-h*1.04, x+w*0.62,y-h*0.66, x+w*0.72,y, x+w*0.34,y+3, x+w*0.3,y-h*0.42, x,y-h*0.66, x-w*0.28,y-h*0.45, x-w*0.34,y+3},GREY,seed,18,16)
    patch(img,x,y-h+4,w//3,6,VINE,seed) vine(img,math.floor(x-6),math.floor(y-h*0.62),22,seed) end
  arch(96,112,86,88,41) arch(398,118,96,96,43) arch(246,202,120,104,45)
  jet(img,170,148,60,6,46) jet(img,330,152,92,8,47) jet(img,246,86,36,4,48)
  shell(img,150,152,9,1) crab(img,330,168) survivor(img,240,204) end
keys[6]=function(img)
  local function key(x,y,rx,ry,h,seed) ring(img,x,y,math.floor(rx*0.75),12,seed)
    stone(img,{x-rx*0.45,y, x-rx*0.55,y-h*0.35, x-rx,y-h*0.8, x-rx*0.95,y-h, x+rx*0.95,y-h, x+rx,y-h*0.76, x+rx*0.5,y-h*0.35, x+rx*0.55,y, x,y+7},GREY,seed,17,13)
    disc(img,x,y-h,rx,ry,function(i,j,d,v) if d>0.8 then return LEAF[v>0 and 3 or 6] end local n=noise(i,j,seed,8) return LEAF[n>0.6 and 6 or (n<0.35 and 4 or 5)] end,seed,0.3)
    clump(img,x-rx*0.4,y-h-ry*0.4,rx*0.35,ry*0.6,LEAF,seed) clump(img,x+rx*0.35,y-h-ry*0.2,rx*0.3,ry*0.55,BLEAF,seed+3) clump(img,x,y-h-ry*0.7,rx*0.3,ry*0.6,VINE,seed+5)
    for k=-2,2 do vine(img,math.floor(x+k*rx*0.36),math.floor(y-h+ry*0.6),math.floor(14+hash(k,1,seed)*30),seed+k) end end
  key(110,140,72,24,62,51) key(352,116,88,28,58,52) key(228,234,96,26,76,53) key(424,234,40,14,40,54)
  disc(img,224,150,10,5,function(i,j,d) return d>0.5 and GREY[6] or DARK end,55,0.2)
  jet(img,224,150,104,8,56) jet(img,120,226,40,5,57) jet(img,430,148,54,5,58) survivor(img,270,166) end

-- ===== Hot springs (200x130) =====
local DEEP=R"0e3242 224860 2a6a88 3f8088 64a79f 8bc3b0 dbf0e6"
local ORNG=R"5c2f22 803f22 a2592a c45a2a e87828 ffd56c"
local MUD=R"2e1f16 453120 5a4a38 75684e 8e8262 a89c7c"
local TOXIC=R"23301c 3f5a24 647a24 8c9a2c b8bc48 dcd88a"
local function ground(img,ramp,seed,rx,ry)
  disc(img,100,72,rx or 92,ry or 50,function(x,y,d) local n=noise(x,y,seed,13) local m=noise(x,y,seed+1,3)
    if d>0.78 and (x+y)%2==0 then return nil end
    return pick(ramp,4+(n>0.62 and 1 or (n<0.36 and -1 or 0))+(m>0.8 and 1 or (m<0.18 and -1 or 0))) end,seed,0.5)
end
local function pool(img,cx,cy,rx,ry,water,rim,seed)
  disc(img,cx,cy,rx+7,ry+6,function(x,y,d,v) return pick(rim,(v<-0.2 and 5 or (v>0.45 and 2 or 4))+(noise(x,y,seed,4)>0.66 and 1 or 0)) end,seed,0.45)
  disc(img,cx,cy,rx+1,ry+1,function() return rim[1] end,seed,0.3)
  disc(img,cx,cy+1,rx,ry,function(x,y,d,v)
    local t= d>0.72 and 5 or (d>0.42 and 4 or (d>0.18 and 3 or 2))
    if v<-0.6 then t=t-2 end
    if noise(x,y*5,seed+2,7)>0.8 and y%4==0 then t=t+2 end
    return pick(water,t) end,seed,0.3)
end
local function steam(img,x,y,h,seed)
  for k=0,3 do for j=0,h-k*5 do local xx=math.floor(x+k*9-13+math.sin(j/6+k+seed)*4)
      local yy=y-j-k*2 local n=noise(xx,yy,seed+k,6)
      if n>0.36 then local w=1+math.floor((j/h)*4) for i=-w,w do if (xx+i+yy)%2==0 then P(img,xx+i,yy,(j>h*0.6) and CREAM[4] or CREAM[5]) end end end end end
end
local function bones(img,x,y) part(img,function(l) line(l,x,y,x+12,y-3,CREAM[4],2) line(l,x+2,y-5,x+10,y+3,CREAM[3],2) rect(l,x+14,y-6,7,6,CREAM[4]) rect(l,x+15,y-4,2,2,DARK) rect(l,x+19,y-4,2,2,DARK) end) end
local function twig(img,x,y,h) part(img,function(l) line(l,x,y,x+2,y-h,DEAD[3],3) line(l,x+1,y-h*0.6,x-7,y-h*0.9,DEAD[4],2) line(l,x+2,y-h*0.75,x+10,y-h*1.05,DEAD[3],2) end) end
local springs={}
springs[1]=function(img) ground(img,SAND,61)
  pool(img,70,42,26,11,DEEP,PALE,62) pool(img,116,66,34,15,DEEP,PALE,63) pool(img,76,98,42,17,DEEP,PALE,64)
  for i,p in ipairs{{86,52},{100,82},{116,84}} do for j=0,12 do rect(img,p[1]+i,p[2]+j,3,1,SEA[(j+i)%3+5]) end end
  steam(img,72,40,34,1) steam(img,116,62,30,2) survivor(img,162,104) end
springs[2]=function(img) ground(img,SAND,71)
  disc(img,100,68,78,42,function(x,y,d,v) local n=noise(x*2,y*3,72,7) return pick(ORNG,d>0.82 and (n>0.5 and 3 or 2) or (d>0.66 and (n>0.5 and 5 or 4) or 6)) end,73,0.5)
  for k=1,44 do local a=k/44*6.28 line(img,100+math.cos(a)*56,68+math.sin(a)*30,100+math.cos(a)*(64+hash(k,1,7)*20),68+math.sin(a)*(35+hash(k,2,7)*10),ORNG[3+k%2]) end
  pool(img,100,68,50,27,DEEP,PALE,74) disc(img,100,70,20,11,function(x,y,d) return DEEP[d>0.5 and 2 or 1] end,75,0.3)
  steam(img,108,62,44,3) stone(img,{20,104, 30,92, 46,94, 50,108, 34,112},GREY,76,10,9) survivor(img,166,112) end
springs[3]=function(img) ground(img,MUD,81)
  local function mud(cx,cy,rx,ry,seed) pool(img,cx,cy,rx,ry,R"2e1f16 453120 5a4a38 75684e 8e8262 a89c7c c9c0a6",MUD,seed)
    for k=1,7 do local i,j=math.floor(cx+(hash(k,1,seed)-0.5)*rx*1.4), math.floor(cy+(hash(k,2,seed)-0.5)*ry*1.2) local r=2+math.floor(hash(k,3,seed)*5)
      if k%3==0 then disc(img,i,j,r+1,r//2+1,function(a,b,d) return d>0.45 and MUD[6] or MUD[2] end,seed+k,0.3)
      else part(img,function(l) disc(l,i,j,r,math.floor(r*0.75),function(a,b,d,v) return MUD[v<-0.2 and 6 or (v<0.4 and 4 or 3)] end,seed+k,0.2) P(l,i-1,j-2,CREAM[5]) end,MUD[2]) end end end
  mud(64,58,36,18,82) mud(132,82,40,20,83) mud(62,100,20,10,84) mud(146,40,18,9,85)
  for k=1,22 do rect(img,math.floor(20+hash(k,1,86)*160),math.floor(30+hash(k,2,86)*84),3,2,MUD[2]) end
  steam(img,132,70,28,4) steam(img,60,48,20,6) twig(img,176,96,30) survivor(img,104,128) end
springs[4]=function(img) ground(img,GREEN or LEAF,91)
  for k=0,54 do local t=k/54 local x,y=26+t*150, 22+t*86+math.sin(t*9)*13
    disc(img,math.floor(x),math.floor(y),13,8,function(i,j,d) return d>0.62 and GREY[noise(i,j,3,3)>0.5 and 5 or 2] or nil end,92,0.3) end
  for k=0,54 do local t=k/54 local x,y=26+t*150, 22+t*86+math.sin(t*9)*13
    disc(img,math.floor(x),math.floor(y),8,5,function(i,j,d) local n=noise(i-j,(i+j)*3,93,8) return DEEP[n>0.68 and 6 or (n<0.3 and 3 or 4)] end,92,0.2) end
  pool(img,162,106,22,12,DEEP,GREY,94)
  local function fern(x,y,s,seed) for a=-4,4 do local an=a*0.36 local px,py=x,y for r=1,s do local i=x+math.sin(an)*r local j=y-math.cos(an)*r*0.8+(r/s)^2*math.abs(a)*4
        line(img,px,py,i,j,VINE[2]) if r%3==0 then line(img,i-3,j+1,i,j,VINE[a<0 and 5 or 3]) line(img,i,j,i+3,j+1,VINE[a<0 and 4 or 3]) end px,py=i,j end end end
  for i,p in ipairs{{40,58,18},{74,26,16},{112,40,20},{60,90,22},{150,70,18},{112,108,17},{24,100,15},{180,56,14}} do fern(p[1],p[2],p[3],i) end
  steam(img,70,40,30,7) steam(img,160,100,34,8) survivor(img,86,120) end
springs[5]=function(img) ground(img,BASALT,101,94,52)
  local function cr(x,y,dx,dy,seed) local px,py=x,y for k=1,7 do local i,j=px+dx+(hash(k,seed,1)-0.5)*8, py+dy+(hash(k,seed,2)-0.5)*7 line(img,px,py,i,j,RUST[2],3) line(img,px,py,i,j,FIRE[k<4 and 3 or 2]) px,py=i,j end end
  cr(96,68,9,6,1) cr(92,62,-9,7,2) cr(100,62,10,-4,3) cr(84,70,-10,-2,4) cr(100,78,2,7,5)
  pool(img,62,52,28,14,DEEP,BASALT,102) pool(img,134,76,34,17,DEEP,BASALT,103) pool(img,70,100,20,10,DEEP,BASALT,104)
  stone(img,{152,44, 160,26, 174,30, 180,48, 166,54},BASALT,105,10,12) stone(img,{14,82, 20,66, 34,70, 36,88},BASALT,106,9,10)
  steam(img,62,48,32,9) steam(img,134,70,38,10) survivor(img,108,122) end
springs[6]=function(img) ground(img,SAND,111)
  part(img,function(l) rock(l,{36,40, 164,36, 176,104, 26,108},PALE,{seed=112,cw=22,ch=13,jag=1,base=3}) end)
  part(img,function(l) rect(l,48,48,104,48,PALE[2]) rect(l,48,48,104,8,PALE[1]) end)
  disc(img,100,76,50,19,function(x,y,d) local n=noise(x,y*4,113,8) return DEEP[n>0.72 and 6 or (d>0.7 and 5 or 4)] end,114,0.15)
  for i=0,3 do rect(img,54+i*4,88-i*5,20,3,PALE[6]) rect(img,54+i*4,91-i*5,20,2,PALE[2]) end
  for i,p in ipairs{{34,42},{164,38},{28,108},{174,106}} do part(img,function(l) local h=(i==2) and 16 or 34 rect(l,p[1]-6,p[2]-h,12,h,PALE[4]) rect(l,p[1]-6,p[2]-h,4,h,PALE[6]) rect(l,p[1]+3,p[2]-h,3,h,PALE[2]) rect(l,p[1]-8,p[2]-h-3,16,4,PALE[5]) rect(l,p[1]-8,p[2]-3,16,4,PALE[3]) end) end
  part(img,function(l) rect(l,92,28,18,18,PALE[3]) rect(l,92,28,18,3,PALE[6]) rect(l,95,33,3,3,DARK) rect(l,104,33,3,3,DARK) rect(l,97,39,8,4,DARK) end)
  for j=42,66 do rect(img,99,j,4,1,SEA[j%3+5]) end
  clump(img,44,100,16,8,VINE,5) vine(img,164,8,40,3) vine(img,40,14,30,7) patch(img,150,96,16,8,VINE,9) steam(img,116,70,36,11) survivor(img,186,126) end

-- ===== Mangrove and reef edge (480x270) =====
local mang={}
local function sea(img,seed,c1,c2)
  disc(img,240,150,232,112,function(x,y,d)
    if d>0.82 and (x+y)%2==0 then return nil end
    local n=noise(x,y*3,seed,26)
    if noise(x,y*6,seed+1,11)>0.78 and y%5==0 then return SEA[5] end
    return n>0.56 and c2 or c1 end,seed,0.3)
end
local function roots(img,x,y,s,ramp,seed)
  part(img,function(l)
    for k=-3,3 do if k~=0 then
      local px,py=x+k*2*s,y-30*s
      local ex,ey=x+k*(13+hash(k,1,seed)*6)*s, y+(math.abs(k)%2)*7*s+4
      for t=1,10 do local u=t/10 local i=px+(ex-px)*u local j=py+(ey-py)*u*u-math.sin(u*3.14)*14*s
        local qx,qy=px+(ex-px)*(u-0.1), py+(ey-py)*(u-0.1)^2-math.sin((u-0.1)*3.14)*14*s
        line(l,qx,qy,i,j,ramp[3],math.max(2,math.floor(5*s))) line(l,qx,qy,i,j,ramp[5],1) end
    end end
    line(l,x-3*s,y-28*s,x-2*s,y-52*s,ramp[3],math.floor(8*s)) line(l,x-3*s,y-28*s,x-2*s,y-52*s,ramp[5],2)
  end)
  waves(img,math.floor(x-48*s),math.floor(y+7),math.floor(96*s),seed)
end
local function canopy(img,x,y,s,seed)
  for i,p in ipairs{{-24,8,25,16},{22,10,26,15},{0,-10,32,19},{-10,6,26,17},{16,-4,22,15}} do clump(img,x+p[1]*s,y+p[2]*s,p[3]*s,p[4]*s,i%3==0 and LEAF or BLEAF,seed*10+i) end
end
local function mangrove(img,x,y,s,seed) roots(img,x,y,s,WOOD,seed) canopy(img,x-2*s,y-60*s,s,seed) end
local function fish(img,x,y,c,d) for i=-4,4 do local h=math.floor(2.4-math.abs(i)*0.5) for j=-h,h do P(img,x+i*d,y+j,c) end end P(img,x-6*d,y-2,c) P(img,x-6*d,y+2,c) P(img,x-5*d,y,c) end
local function under(img,x,y,rx,ry,ramp,seed) -- a coral head seen through the water
  disc(img,x,y,rx,ry,function(i,j,d,v)
    if noise(i,j*3,seed+9,7)>0.74 then return SEA[4] end
    local n=noise(i,j,seed,5) local t=(v<-0.15 and 4 or (v<0.4 and 3 or 2))+(n>0.66 and 1 or (n<0.3 and -1 or 0))
    if d>0.82 then return SEA[2] end return pick(ramp,t) end,seed,0.7)
end
mang[1]=function(img) sea(img,121,SEA[3],SEA[4])
  mangrove(img,96,128,1.15,1) mangrove(img,210,96,0.95,2) mangrove(img,360,110,1.2,3) mangrove(img,440,186,0.85,4)
  mangrove(img,70,226,0.9,5) mangrove(img,300,222,1.25,6)
  fish(img,186,190,SEA[1],1) fish(img,206,200,SEA[1],1) survivor(img,186,160) end
mang[2]=function(img) sea(img,131,SEA[4],SEA[5])
  for i,p in ipairs{{90,130,1.2},{178,200,0.9},{262,110,1.3},{376,170,1.1},{438,112,0.7},{56,222,0.6}} do
    local x,y,s=p[1],p[2],p[3]
    roots(img,x,y,s,DEAD,i) part(img,function(l) local function br(x,y,a,len,w,d) local ex,ey=x+math.sin(a)*len,y-math.cos(a)*len line(l,x,y,ex,ey,DEAD[4],w) line(l,x,y,ex,ey,DEAD[6],1) if d>0 then br(ex,ey,a-0.7,len*0.7,math.max(1,w-2),d-1) br(ex,ey,a+0.55+hash(d,i,3)*0.4,len*0.65,math.max(1,w-2),d-1) end end
      br(x-2*s,y-50*s,-0.25+hash(i,1,4)*0.5,24*s,math.floor(6*s),3) end) end
  for k=1,9 do fish(img,math.floor(150+hash(k,1,9)*200),math.floor(180+hash(k,2,9)*60),SEA[2],k%3==0 and -1 or 1) end
  nest(img,262,44) survivor(img,310,200) end
mang[3]=function(img) sea(img,141,SEA[3],SEA[4])
  local ramps={RED,RUST,R"25203a 3a3458 56507a 7a74a0 a8a4c8",R"203426 3c5634 6c7e4a 8c9a58 b8bc78",SAND}
  for k=1,44 do local x,y=math.floor(52+hash(k,1,142)*376), math.floor(72+hash(k,2,142)*160)
    under(img,x,y,math.floor(9+hash(k,3,142)*22),math.floor(5+hash(k,4,142)*10),ramps[1+k%5],k) end
  for i,p in ipairs{{120,150},{260,100},{338,196},{196,214},{404,128}} do fan(img,p[1],p[2],24,i%2==0 and RED or RUST,i) end
  for k=1,22 do fish(img,math.floor(70+hash(k,1,143)*340),math.floor(80+hash(k,2,143)*150),k%3==0 and FIRE[4] or (k%3==1 and CREAM[5] or SEA[1]),k%2==0 and 1 or -1) end
  mangrove(img,48,104,0.85,7) mangrove(img,446,232,0.8,8) survivor(img,232,160) waves(img,214,160,36,3) end
mang[4]=function(img) sea(img,151,SEA[3],SEA[4])
  disc(img,240,152,196,88,function(x,y,d) local n=noise(x,y,152,22) local r=math.sin((y+noise(x,y,153,30)*40)/4)
    if d>0.88 then return (x+y)%2==0 and SAND[1] or SEA[4] end
    local t= n>0.62 and 3 or 2 if r>0.75 and noise(x,y,154,12)>0.4 then t=t+1 elseif r<-0.85 then t=t-1 end
    return pick(R"453120 5a4a38 735738 8e8262 a89c7c",t) end,155,0.45)
  for i,p in ipairs{{150,120,40,12},{300,190,52,14},{340,110,28,9},{180,206,24,8}} do
    disc(img,p[1],p[2],p[3],p[4],function(x,y,d) if d>0.7 then return SEA[5] end return noise(x,y*4,156,9)>0.7 and SEA[6] or SEA[3] end,157+i,0.6) end
  mangrove(img,76,120,1.05,9) mangrove(img,408,108,1.1,10) mangrove(img,430,224,0.75,11) mangrove(img,60,232,0.7,12)
  for k=1,16 do crab(img,math.floor(110+hash(k,1,158)*250),math.floor(100+hash(k,2,158)*120)) end
  for k=1,60 do local x,y=math.floor(90+hash(k,1,159)*300),math.floor(90+hash(k,2,159)*140) line(img,x,y,x,y-4,WOOD[2],2) end
  for i,p in ipairs{{220,150},{262,130},{282,222},{124,180}} do shell(img,p[1],p[2],9,i) end survivor(img,232,184) end
mang[5]=function(img) sea(img,161,SEA[3],SEA[4])
  mangrove(img,108,118,1.2,13) mangrove(img,372,104,1.15,14) mangrove(img,250,82,0.8,15)
  part(img,function(l) poly(l,{150,164, 196,146, 320,150, 352,162, 326,194, 196,200},function(x,y) local row=(y-math.floor((x-240)^2/900))//6 local t=(y<176) and 4 or 3 if (y-math.floor((x-240)^2/900))%6==0 then t=2 elseif (x+row*29)%47==0 then t=2 end return WOOD[t] end)
    poly(l,{168,164, 204,154, 312,157, 334,164, 312,178, 204,180},WOOD[1])
    for x=200,300,30 do rect(l,x,156,8,24,WOOD[3]) rect(l,x,156,8,3,WOOD[5]) end
    line(l,150,164,196,146,WOOD[6],3) line(l,196,146,320,150,WOOD[6],3) line(l,320,150,352,162,WOOD[5],3)
    line(l,214,172,300,112,WOOD[4],4) poly(l,{296,104, 316,100, 312,118, 298,118},WOOD[3])
    rect(l,262,162,24,16,WOOD[3]) rect(l,262,160,24,5,WOOD[5]) rect(l,272,167,5,6,FIRE[2]) end)
  sink(img,function(x) return (x>=148 and x<=354) and 186+(x-150)*-0.06+6 or 999 end,162)
  vine(img,306,116,34,3) clump(img,170,176,18,8,VINE,9)
  mangrove(img,96,238,1.0,16) mangrove(img,396,226,1.2,17) waves(img,150,192,200,6) crab(img,318,152) survivor(img,226,170) end
mang[6]=function(img) sea(img,171,SEA[3],SEA[4])
  for k=1,16 do under(img,math.floor(70+hash(k,1,172)*340),math.floor(90+hash(k,2,172)*140),math.floor(10+hash(k,3,172)*18),math.floor(6+hash(k,4,172)*8),k%2==0 and RED or SAND,k+200) end
  local function clam(x,y,s,seed) ring(img,x,y,math.floor(30*s),math.floor(10*s),seed)
    part(img,function(l) for a=-7,7 do local an=a*0.19 local len=40*s*(1-math.abs(a)*0.025+((a%2==0) and 0.08 or 0))
        line(l,x,y-6*s,x+math.sin(an)*len,y-6*s-math.cos(an)*len,CREAM[a%2==0 and (a<0 and 5 or 4) or (a<0 and 3 or 2)],math.floor(7*s)) end
      poly(l,{x-34*s,y-9*s, x,y-2*s, x+34*s,y-9*s, x+24*s,y+5*s, x-24*s,y+5*s},function(i,j) return CREAM[(i//math.floor(6*s))%2==0 and 4 or 2] end)
      disc(l,x,math.floor(y-6*s),math.floor(20*s),math.floor(5*s),function(i,j,d) return d>0.6 and RED[4] or RED[1] end,seed,0.2) end)
    part(img,function(l) rect(l,x-2,math.floor(y-9*s),5,5,CREAM[5]) rect(l,x-2,math.floor(y-9*s),2,2,SEA[6]) end) end
  clam(150,150,1.5,1) clam(330,196,1.1,2) clam(318,104,0.8,3)
  for i,p in ipairs{{74,120,42},{100,206,34},{404,140,50},{424,214,30},{238,88,36},{230,226,40}} do fan(img,p[1],p[2],p[3],i%3==0 and R"25203a 3a3458 56507a 7a74a0 a8a4c8" or (i%3==1 and RED or RUST),i) end
  for i,p in ipairs{{200,190},{268,156},{366,126}} do shell(img,p[1],p[2],14,i) end
  mangrove(img,52,88,0.75,18) mangrove(img,436,86,0.8,19) fish(img,250,190,SEA[1],1) fish(img,268,202,SEA[1],1) survivor(img,236,170) waves(img,218,170,36,4) end

local function run(list,name,w,h,cols,k)
  local names={} for i=1,6 do local img=new(w,h) list[i](img) save(img,name.."_"..i) names[i]=name.."_"..i end
  sheet(names,cols,k,"677c46",DIR.."_sheet_"..name..".png")
end
run(keys,"keys",480,270,2,1) run(springs,"springs",200,130,2,2) run(mang,"mangrove",480,270,2,1)
