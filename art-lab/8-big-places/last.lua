-- cave mouths, mountain cave insides, and the place nobody expects
dofile("D:/Monkey Island/art-lab/8-big-places/lib.lua")
local BASALT=R"171319 221f26 302b32 413a40 554c4e 6e6462"
local GREY=R"292824 46453e 68665c 7c796c 8a8676 a4a090"
local BROWN=R"2e1f16 453120 5d3f29 7a5636 94703e b48854"
local EARTH=R"171319 2e1f16 3a2c24 4a3a2c 5d4a36 756048"
local FLOOR=R"171319 24202a 343038 46424a 58525a 6e6668"
local BONE=R"46453e 75736f a29c8c c9c0a6 cbd0c2 f4eeda"
local DEEP=R"0e3242 224860 2a7a88 4aaf9c 8bc3b0 dbf0e6"
local GOLDR=R"5c2f22 803f22 a2592a c45a2a e87828 ffd56c"
local pcol=app.pixelColor
local function mul(v,r,g,b) return pcol.rgba(math.min(255,pcol.rgbaR(v)*r),math.min(255,pcol.rgbaG(v)*g),math.min(255,pcol.rgbaB(v)*b),255) end
local function glow(img,cx,cy,rx,ry,r,g,b)
  for y=cy-ry,cy+ry do for x=cx-rx,cx+rx do
    local d=((x-cx)/rx)^2+((y-cy)/ry)^2+(noise(x,y,77,6)-0.5)*0.18
    local v=G(img,x,y)
    if solid(v) and d<1 and not (d>=0.85 and (x+y)%2==0) then local k=d<0.25 and 1 or (d<0.55 and 0.66 or 0.33)
      img:drawPixel(x,y,mul(v,1+(r-1)*k,1+(g-1)*k,1+(b-1)*k)) end
  end end
end
local function darken(img,k) for p in img:pixels() do if solid(p()) then p(mul(p(),k,k,k*1.08)) end end end
local function disc(img,cx,cy,rx,ry,fn,seed,rough)
  for y=cy-ry-4,cy+ry+4 do for x=cx-rx-4,cx+rx+4 do
    local d=((x-cx)/rx)^2+((y-cy)/ry)^2+(noise(x,y,seed,11)-0.5)*(rough or 0.4)
    if d<1 then local c=fn(x,y,d,(y-cy)/ry) if c then P(img,x,y,c) end end
  end end
end
local function stone(img,pts,ramp,seed,cw,ch,jag) part(img,function(l) rock(l,pts,ramp,{seed=seed,cw=cw or 18,ch=ch or 16,jag=jag or 2}) end) end
local function hole(img,pts,seed) poly(img,pts,DARK,2,seed) end
local function beam(img,x0,y0,x1,y1,w) part(img,function(l) line(l,x0,y0,x1,y1,WOOD[3],w) line(l,x0,y0,x1,y1,WOOD[5],2) if math.abs(x1-x0)>math.abs(y1-y0) then line(l,x0,y0+w-2,x1,y1+w-2,WOOD[2],2) else line(l,x0+w-2,y0,x1+w-2,y1,WOOD[2],2) end end) end
local function bones(img,x,y) part(img,function(l) line(l,x,y,x+12,y-3,CREAM[4],2) line(l,x+2,y-5,x+10,y+3,CREAM[3],2) rect(l,x+14,y-6,7,6,CREAM[4]) rect(l,x+15,y-4,2,2,DARK) rect(l,x+19,y-4,2,2,DARK) end) end
local function bat(img,x,y) line(img,x-5,y-2,x-1,y+1,INK,2) line(img,x+5,y-2,x+1,y+1,INK,2) rect(img,x-1,y,3,3,INK) P(img,x-1,y+1,FIRE[1]) P(img,x+1,y+1,FIRE[1]) end
local function cart(img,x,y) part(img,function(l) poly(l,{x,y-18, x+30,y-18, x+26,y-6, x+4,y-6},function(i,j) return WOOD[j<y-14 and 5 or 3] end) rect(l,x+2,y-19,26,3,STEEL[4]) rect(l,x+4,y-22,22,4,STEEL[2]) rect(l,x+6,y-6,7,6,STEEL[1]) rect(l,x+18,y-6,7,6,STEEL[1]) P(l,x+9,y-3,STEEL[5]) P(l,x+21,y-3,STEEL[5]) end) end
local function crystal(img,x,y,h,w,lean,ramp) part(img,function(l) poly(l,{x-w,y, x-w+lean*0.7,y-h*0.75, x+lean,y-h, x+w+lean*0.7,y-h*0.7, x+w,y, x,y+3},function(i,j) local mid=x+lean*(y-j)/h return ramp[i<mid-w*0.3 and 5 or (i<mid+w*0.3 and 4 or 2)] end) line(l,x,y,x+lean,y-h+2,ramp[6]) end) end
local function sand(img,cx,cy,rx,ry,seed,ramp) ramp=ramp or SAND disc(img,cx,cy,rx,ry,function(x,y,d) if d>0.75 and (x+y)%2==0 then return nil end local n=noise(x,y,seed,9) local m=noise(x,y,seed+1,3) return pick(ramp,4+(n>0.62 and 1 or (n<0.36 and -1 or 0))+(m>0.8 and 1 or 0)) end,seed,0.5) end

-- ===== mouths, 120x100 =====
local mouth={}
mouth[1]=function(img) sand(img,60,86,52,12,1,EARTH)
  stone(img,{6,90, 10,44, 30,16, 66,8, 96,22, 112,52, 114,90},GREY,301,22,18)
  hole(img,{36,88, 42,70, 56,60, 76,66, 88,74, 84,88},3)
  for i,x in ipairs{40,48,57,66,75,83} do vine(img,x,28+(i*7)%18,36+(i*11)%20,i,i%2==0 and VINE or BLEAF) end
  clump(img,30,20,20,9,VINE,4) clump(img,86,24,18,8,LEAF,6) survivor(img,22,97) end
mouth[2]=function(img) sand(img,60,84,56,13,2)
  stone(img,{2,88, 4,40, 24,12, 70,4, 108,20, 118,58, 118,88},BROWN,302,28,14)
  hole(img,{18,86, 22,56, 40,36, 70,30, 96,44, 104,66, 102,86},5)
  disc(img,60,80,36,8,function(x,y,d) if noise(x,y*4,3,6)>0.7 then return SEA[6] end return SEA[d>0.6 and 3 or 2] end,7,0.3)
  for x=18,104 do if noise(x,1,9,5)>0.4 then P(img,x,87,SEA[7]) end end
  vine(img,40,30,26,3) clump(img,86,16,20,8,LEAF,8) survivor(img,108,98) end
mouth[3]=function(img) sand(img,60,86,54,12,3,EARTH)
  stone(img,{4,90, 8,34, 36,8, 80,6, 110,30, 116,90},GREY,303,20,20)
  hole(img,{34,90, 36,46, 46,40, 78,40, 86,46, 88,90},7)
  beam(img,30,42,34,92,9) beam(img,82,42,86,92,9) beam(img,24,34,98,34,10) beam(img,38,54,52,44,5) beam(img,84,54,70,44,5)
  for y=76,96,5 do rect(img,42,y,36,2,WOOD[2]) end line(img,50,72,44,99,STEEL[5],2) line(img,70,72,76,99,STEEL[4],2)
  part(img,function(l) rect(l,96,58,7,10,STEEL[2]) rect(l,97,60,5,6,FIRE[3]) end) glow(img,99,63,22,18,1.7,1.35,0.9)
  survivor(img,18,98) end
mouth[4]=function(img) sand(img,60,86,54,12,4,GREY)
  stone(img,{8,90, 6,42, 22,14, 56,4, 90,10, 110,36, 112,68, 96,90},BONE,304,34,30)
  disc(img,40,40,13,12,function(x,y,d,v) return d>0.7 and INK2 or DARK end,11,0.4) disc(img,78,38,12,11,function(x,y,d) return d>0.7 and INK2 or DARK end,12,0.4)
  hole(img,{52,62, 59,50, 66,61, 60,66},9)
  hole(img,{30,92, 32,72, 88,70, 90,92},13)
  for x=34,84,9 do part(img,function(l) poly(l,{x,70, x+7,70, x+3,82+(x%3)*2},CREAM[4]) end) end
  for x=40,80,13 do part(img,function(l) poly(l,{x,92, x+6,92, x+3,83},CREAM[3]) end) end
  clump(img,24,18,14,7,VINE,14) vine(img,96,24,38,15) bones(img,88,96) survivor(img,14,97) end
mouth[5]=function(img) sand(img,60,62,56,34,5,EARTH)
  disc(img,62,62,36,22,function(x,y,d,v) if d>0.82 then return GREY[v<0 and 2 or 5] end if v<-0.45 then return GREY[(x//7)%2==0 and 2 or 3] end return DARK end,15,0.35)
  for k=0,12 do local a=k/13*6.283 local x,y=math.floor(62+math.cos(a)*42), math.floor(62+math.sin(a)*26) stone(img,{x-7,y, x-4,y-6, x+4,y-5, x+7,y+1, x,y+4},GREY,310+k,9,8,1) end
  beam(img,24,22,28,58,6) line(img,27,28,58,42,WOOD[5],2) line(img,58,42,60,76,WOOD[5],2) for y=46,74,7 do rect(img,58,y,6,2,WOOD[6]) end
  clump(img,102,34,14,8,LEAF,16) clump(img,14,84,12,7,VINE,17) survivor(img,100,96) end
mouth[6]=function(img) sand(img,60,86,56,12,6,BASALT)
  for k=0,4 do local r=52-k*8
    disc(img,60,62-k*1,r,math.floor(r*0.74),function(x,y,d,v) if y>88 then return nil end local t=(v<-0.3 and 5 or (v<0.3 and 4 or 3))-(k%2) if d>0.82 and v<0 then t=t+1 end return pick(BASALT,t) end,320+k,0.14) end
  disc(img,60,70,24,20,function(x,y,d) if y>88 then return nil end return DARK end,326,0.2)
  for i,p in ipairs{{38,66,46,84},{82,64,76,86},{52,52,60,48},{70,54,80,58}} do line(img,p[1],p[2],p[3],p[4],FIRE[1],2) line(img,p[1],p[2],p[3],p[4],FIRE[2]) end
  glow(img,60,78,30,18,1.5,1.05,0.9) survivor(img,16,97) end

-- ===== insides, 300x180 =====
local OUT={8,54, 28,18, 90,6, 150,14, 226,4, 284,22, 296,66, 290,126, 298,158, 262,176, 190,170, 112,178, 42,172, 6,146, 14,100}
local function room(img,seed,wall,floor,inner,cw,ch)
  hole(img,OUT,seed)
  rock(img,OUT,wall,{seed=seed,cw=cw or 26,ch=ch or 22,base=3,jag=3}) outline(img,DARK,true)
  local f=new(300,180)
  poly(f,inner,function(x,y) local t=4+(noise(x,y,seed+2,20)-0.5)*1.6 local n=noise(x,y,seed+3,4) return pick(floor,t+(n>0.74 and 1 or (n<0.22 and -1 or 0))) end,4,seed+1)
  for y=0,179 do for x=0,299 do if solid(G(f,x,y)) then
    if not solid(G(f,x,y-7)) then f:drawPixel(x,y,floor[1]) elseif (not solid(G(f,x,y-15)) or not solid(G(f,x-9,y)) or not solid(G(f,x+9,y))) and (x+y)%2==0 then f:drawPixel(x,y,floor[2]) end
  end end end
  outline(f,DARK,true) blit(img,f)
  for k=1,40 do local x,y=50+hash(k,1,seed)*200, 60+hash(k,2,seed)*90 if G(img,math.floor(x),math.floor(y))~=0 then rect(img,math.floor(x),math.floor(y),3,2,floor[5]) P(img,x,y,floor[6]) end end
end
local function entry(img,cx) hole(img,{cx-20,180, cx-16,150, cx,142, cx+16,150, cx+20,180},44) glow(img,cx,168,48,34,1.6,1.6,1.5) end
local function lamp(img,x,y) part(img,function(l) rect(l,x,y,6,9,STEEL[2]) rect(l,x+1,y+2,4,5,FIRE[3]) rect(l,x+1,y+2,2,2,FIRE[4]) end) glow(img,x+3,y+4,44,34,1.75,1.35,0.95) end
local inside={}
inside[1]=function(img) -- tight passage
  room(img,401,GREY,EARTH,{132,176, 120,138, 62,128, 44,96, 66,66, 92,88, 140,100, 186,74, 182,46, 226,34, 262,58, 250,84, 214,80, 222,112, 178,136, 170,176},18,30)
  darken(img,0.68) for i,p in ipairs{{70,80},{214,56},{140,116}} do vine(img,p[1],p[2]-44,42,i,BLEAF) end
  entry(img,151) lamp(img,230,48) bones(img,58,100) bat(img,120,60) bat(img,160,44) survivor(img,150,128) end
inside[2]=function(img) -- pool lit from below
  room(img,411,BROWN,SAND,{42,70, 90,40, 210,36, 260,68, 262,132, 220,160, 176,162, 124,162, 66,156, 36,124},32,14)
  darken(img,0.55) glow(img,150,96,124,80,1.3,1.8,1.9)
  disc(img,150,94,82,40,function(x,y,d) if d>0.86 then return DEEP[5] end local n=noise(x,y*3,5,9) local t=d<0.2 and 5 or (d<0.5 and 4 or 3) if n>0.68 then t=t+1 elseif n<0.3 then t=t-1 end return pick(DEEP,t) end,412,0.4)
  stone(img,{132,100, 140,80, 162,78, 172,96, 160,108, 140,108},BROWN,413,14,12)
  for i,p in ipairs{{70,62},{236,66},{214,146}} do part(img,function(l) line(l,p[1],p[2],p[1]+6,p[2]-14,CREAM[3],3) rect(l,p[1]+3,p[2]-17,7,5,CREAM[4]) end) end
  entry(img,150) survivor(img,78,142) end
inside[3]=function(img) -- tracks and a cart
  room(img,421,GREY,EARTH,{34,78, 80,56, 150,62, 232,44, 268,70, 260,128, 204,142, 170,178, 128,178, 112,140, 46,134},24,20)
  darken(img,0.66)
  for y=96,178,7 do rect(img,130,y,40,3,WOOD[2]) end line(img,138,96,134,179,STEEL[4],2) line(img,162,96,166,179,STEEL[4],2)
  for x=52,250,8 do rect(img,x,92,3,28,WOOD[2]) end line(img,50,98,252,98,STEEL[5],2) line(img,50,114,252,114,STEEL[4],2)
  cart(img,188,116) cart(img,62,116)
  for k,p in ipairs{{70,70},{120,62},{214,58},{250,100}} do for j=1,5 do local x,y=p[1]+hash(j,k,1)*18,p[2]+hash(j,k,2)*10 rect(img,math.floor(x),math.floor(y),3,2,FIRE[j%2+2]) P(img,x,y,FIRE[4]) end end
  beam(img,96,44,98,92,8) beam(img,200,40,202,90,8) beam(img,88,40,212,34,9)
  entry(img,150) lamp(img,106,62) lamp(img,190,56) survivor(img,152,142) end
inside[4]=function(img) -- bones and claw marks
  room(img,431,GREY,FLOOR,{44,82, 92,54, 208,52, 258,86, 250,146, 196,160, 170,178, 128,178, 104,158, 50,148},30,24)
  darken(img,0.62)
  for k,p in ipairs{{70,30},{150,26},{234,34}} do for j=0,3 do line(img,p[1]+j*7,p[2]+j,p[1]+j*7-10,p[2]+24+j,DARK,3) line(img,p[1]+j*7+1,p[2]+j,p[1]+j*7-9,p[2]+24+j,CREAM[2]) end end
  disc(img,150,96,54,26,function(x,y,d) if noise(x,y,6,3)>0.55 then return WOOD[d>0.6 and 2 or 3] end end,432,0.6)
  for a=0,9 do local x=114+a*8 part(img,function(l) line(l,x,100-(a%3)*3,x+4,82-(a%2)*5,CREAM[4],2) end) end
  part(img,function(l) rect(l,188,80,24,16,CREAM[4]) rect(l,206,86,16,8,CREAM[3]) rect(l,192,84,5,5,DARK) for i=208,220,4 do rect(l,i,94,2,5,CREAM[5]) end end)
  for k,p in ipairs{{66,112},{220,132},{92,142},{116,70},{180,144}} do bones(img,p[1],p[2]) end
  entry(img,150) lamp(img,58,80) survivor(img,152,144) end
inside[5]=function(img) -- round chamber, one ray of light
  room(img,441,GREY,EARTH,{150,24, 204,34, 244,70, 250,110, 222,148, 168,166, 112,162, 66,136, 50,96, 66,56, 106,32},20,20)
  darken(img,0.46)
  glow(img,150,100,62,38,3.0,2.8,2.3)
  for y=6,104 do local half=8+y*0.34 for x=math.floor(150-half),math.floor(150+half) do if (x+y)%4==0 and noise(x,y//6,3,7)>0.3 then local v=G(img,x,y) if solid(v) then img:drawPixel(x,y,mul(v,1.9,1.8,1.45)) end end end end
  disc(img,150,8,14,6,function() return CREAM[5] end,442,0.3)
  line(img,150,8,150,70,WOOD[5],2) for y=20,68,9 do rect(img,148,y,5,2,WOOD[6]) end
  clump(img,150,108,22,9,VINE,443)
  for k,p in ipairs{{78,78},{222,80},{82,128},{216,130}} do stone(img,{p[1]-13,p[2]+4, p[1]-8,p[2]-12, p[1]+9,p[2]-10, p[1]+13,p[2]+4},GREY,444+k,12,10,1) end
  survivor(img,150,134) end
inside[6]=function(img) -- smooth lava tube with red veins
  room(img,451,BASALT,FLOOR,{6,80, 60,62, 130,84, 200,58, 296,70, 296,120, 214,116, 140,142, 70,116, 6,132},70,11)
  darken(img,0.78)
  for k=1,9 do local x,y=20+hash(k,1,452)*260, (k%2==0) and 20+hash(k,2,452)*36 or 136+hash(k,3,452)*30
    for j=1,6 do local nx,ny=x+8+hash(j,k,1)*5, y+(hash(j,k,2)-0.5)*10 line(img,x,y,nx,ny,RUST[2],3) line(img,x,y,nx,ny,FIRE[j<4 and 2 or 1]) x,y=nx,ny end
    glow(img,math.floor(x-30),math.floor(y),34,16,1.6,1.05,0.9) end
  for y=66,136,14 do for x=20,280,3 do local yy=y+math.floor(math.sin(x/34)*16) if solid(G(img,x,yy)) and noise(x,y,8,9)>0.5 then P(img,x,yy,FLOOR[6]) end end end
  lamp(img,238,74) survivor(img,108,112) end

-- ===== the place nobody expects, 300x200 =====
local PALE=R"75736f a29c8c c9c0a6 cbd0c2 e8e0c8 f4eeda"
local TEMPLE=R"1f4542 3f5a50 68665c 8a8676 a4a090 c9c0a6"
local function sea(img,seed) disc(img,150,128,144,66,function(x,y,d) if d>0.82 and (x+y)%2==0 then return nil end if noise(x,y*6,seed+1,11)>0.78 and y%5==0 then return SEA[5] end return noise(x,y*3,seed,26)>0.56 and SEA[4] or SEA[3] end,seed,0.3) end
local sec={}
sec[1]=function(img) sea(img,501) -- lighthouse
  stone(img,{62,170, 84,138, 120,128, 190,130, 232,148, 246,174, 180,186, 100,184},GREY,502,24,18)
  part(img,function(l) poly(l,{120,140, 130,48, 170,48, 182,140},function(x,y) local u=(x-150)/(24+(y-48)*0.08) local t=u<-0.45 and 5 or (u<0.15 and 4 or (u<0.55 and 3 or 2))
      local red=((y+4)//22)%2==1 local n=noise(x,y,9,6) if red then return pick(RED,t+(n>0.7 and -1 or 0)) end if (y%7==0) then t=t-1 end return pick(CREAM,t+(n>0.74 and -1 or 0)) end,0)
    rect(l,142,116,16,24,WOOD[1]) rect(l,144,119,12,21,DARK) rect(l,146,68,8,11,STEEL[1]) rect(l,147,92,8,11,STEEL[1])
    rect(l,124,42,52,7,STEEL[3]) rect(l,124,42,52,2,STEEL[5]) rect(l,134,22,32,20,STEEL[2]) rect(l,137,25,26,15,FIRE[3]) rect(l,141,27,12,9,FIRE[4])
    for x=134,164,10 do rect(l,x,22,2,20,STEEL[1]) end poly(l,{128,23, 150,6, 172,23},function(x,y) return RED[x<150 and 4 or 2] end) end)
  for x=126,174,8 do rect(img,x,34,1,8,STEEL[5]) end line(img,124,34,176,34,STEEL[5])
  patch(img,168,120,10,26,RUST,3) vine(img,128,96,44,4) clump(img,92,146,20,9,VINE,5) clump(img,210,152,18,8,LEAF,6)
  glow(img,150,32,70,30,1.4,1.25,0.9) waves(img,56,180,70,1) waves(img,190,182,70,2) waves(img,110,188,90,3) survivor(img,196,170) end
sec[2]=function(img) -- rope village in giant trees
  local function trunk(x,w) part(img,function(l) poly(l,{x-w,40, x+w,40, x+w*0.8,150, x+w*1.9,190, x+w*0.5,182, x,194, x-w*0.6,182, x-w*1.9,192, x-w*0.85,150},function(i,j) local n=noise(i*4,j,x,9) local u=(i-x)/w return pick(WOOD,(u<-0.4 and 4 or (u<0.3 and 3 or 2))+(n>0.66 and 1 or (n<0.3 and -1 or 0))) end,2,x) end) end
  sand(img,150,184,140,14,510,LEAF)
  trunk(48,17) trunk(150,22) trunk(254,18)
  local function deck(x,y,w) part(img,function(l) for i=0,w-1,6 do rect(l,x+i,y,5,9,WOOD[4]) rect(l,x+i,y,5,2,WOOD[6]) end rect(l,x,y+9,w,4,WOOD[2]) end) for i=0,w-4,13 do rect(img,x+i,y-12,2,12,WOOD[3]) end line(img,x,y-12,x+w-2,y-12,WOOD[5]) end
  local function hut(x,y) part(img,function(l) rect(l,x,y-28,36,28,WOOD[3]) for i=0,35,6 do rect(l,x+i,y-28,1,28,WOOD[2]) end rect(l,x+13,y-20,11,20,DARK) rect(l,x+28,y-21,6,7,DARK) poly(l,{x-7,y-27, x+18,y-48, x+43,y-27},function(i,j) return pick(SAND,((i*2+j)%7<2) and 2 or (i<x+18 and 4 or 3)) end,1,x) end) end
  deck(12,108,76) deck(112,86,82) deck(214,120,74)
  hut(26,108) hut(134,86) hut(236,120)
  local function bridge(x0,y0,x1,y1) for k=0,20 do local t=k/20 local x,y=x0+(x1-x0)*t, y0+(y1-y0)*t+math.sin(t*3.14)*14 if k~=9 then rect(img,math.floor(x),math.floor(y),5,6,WOOD[4]) rect(img,math.floor(x),math.floor(y),5,1,WOOD[6]) end
      if k%3==0 then line(img,x+2,y-13,x+2,y,WOOD[2]) end P(img,x+2,y-13,WOOD[5]) P(img,x+3,y-13,WOOD[5]) end end
  bridge(86,108,112,86) bridge(192,86,214,120)
  line(img,100,130,100,182,WOOD[5]) line(img,110,130,110,182,WOOD[5]) for y=136,180,7 do rect(img,100,y,11,2,WOOD[4]) end
  for i,p in ipairs{{30,30,52,26},{80,44,34,20},{150,22,66,28},{112,40,34,18},{196,40,34,20},{262,30,44,26},{240,52,30,16}} do clump(img,p[1],p[2],p[3],p[4],i%3==0 and LEAF or BLEAF,520+i) end
  vine(img,82,56,44,2) vine(img,200,52,56,3) vine(img,128,50,28,4) survivor(img,66,190) end
sec[3]=function(img) sea(img,531) -- sunken temple
  part(img,function(l)
    for i=0,5 do local x=66+i*32 rect(l,x,92,14,72,TEMPLE[4]) rect(l,x,92,4,72,TEMPLE[6]) rect(l,x+10,92,4,72,TEMPLE[3]) rect(l,x-3,88,20,6,TEMPLE[5]) for y=104,160,17 do rect(l,x,y,14,1,TEMPLE[3]) end end
    rock(l,{54,90, 58,70, 248,68, 252,90},TEMPLE,{seed=532,cw=30,ch=12,jag=1,base=4})
    poly(l,{60,70, 150,30, 178,42, 170,52, 196,50, 244,70},function(x,y) local t=x<150 and 5 or 3 if y%9==0 then t=t-2 elseif (x+(y//9)*11)%23==0 then t=t-1 end return pick(TEMPLE,t) end,2,533)
    rect(l,144,50,12,12,TEMPLE[2]) rect(l,147,53,6,6,FIRE[4]) end)
  hole(img,{182,52, 204,56, 196,68, 186,66},534)
  patch(img,86,74,26,10,VINE,3) patch(img,220,82,22,8,VINE,4) vine(img,76,88,40,5) vine(img,232,84,52,6) clump(img,150,32,16,7,LEAF,7)
  sink(img,function(x) return (x>=50 and x<=256) and 134+math.sin(x/27)*3 or 999 end,535)
  waves(img,30,136,110,1) waves(img,160,138,110,2) waves(img,60,168,180,3) survivor(img,40,150) end
sec[4]=function(img) -- crater lake and statue
  disc(img,150,110,144,82,function(x,y,d) local n=noise(x,y,541,8) return pick(GREY,(y<110 and 4 or 3)+(n>0.62 and 1 or (n<0.34 and -1 or 0))) end,541,0.35)
  for k=0,23 do local a=k/24*6.283 local x,y=math.floor(150+math.cos(a)*128), math.floor(108+math.sin(a)*70) stone(img,{x-17,y+6, x-12,y-13, x+3,y-19, x+15,y-8, x+17,y+8, x,y+11},GREY,550+k,15,14) end
  disc(img,150,112,108,56,function(x,y,d,v) local n=noise(x,y*5,542,10) if d>0.88 then return SEA[4] end local c=SEA[d>0.6 and 3 or (d>0.3 and 2 or 1)] if n>0.76 and y%4==0 then c=SEA[4] end return c end,543,0.2)
  local s=new(300,200)
  disc(s,150,104,30,34,function(x,y,d) return SEA[x<144 and 4 or 3] end,544,0.1)
  rect(s,126,80,48,8,SEA[4]) disc(s,138,100,7,4,function() return SEA[1] end,1,0.1) disc(s,163,100,7,4,function() return SEA[1] end,2,0.1) rect(s,146,100,8,22,SEA[5]) rect(s,136,126,28,5,SEA[1]) rect(s,110,134,80,22,SEA[2]) rect(s,92,140,20,30,SEA[2]) rect(s,190,140,20,30,SEA[2])
  for y=60,170 do local dx=math.floor(math.sin(y/3.3)*2) for x=40,260 do local v=G(s,x,y) if solid(v) and not (y%6==0 and noise(x,y,3,8)>0.4) then P(img,x+dx,y,v) end end end
  -- only the crown and one hand break the surface
  part(img,function(l) poly(l,{128,80, 126,62, 137,70, 143,56, 150,68, 158,54, 164,70, 176,64, 172,80},function(x,y) return TEMPLE[x<142 and 6 or (x<160 and 5 or 3)] end)
    rect(l,200,108,12,22,TEMPLE[4]) rect(l,200,108,4,22,TEMPLE[6]) for i=0,3 do rect(l,199+i*4,98+(i%3)*2,3,12,TEMPLE[5]) end end)
  patch(img,162,72,9,6,VINE,8) waves(img,124,82,52,4) waves(img,190,131,32,5)
  clump(img,50,56,24,12,LEAF,9) clump(img,252,60,22,11,BLEAF,10) survivor(img,72,176) end
sec[5]=function(img) -- a much older plane in the cliffs
  sand(img,150,186,140,12,551,LEAF)
  stone(img,{6,190, 10,40, 50,14, 120,30, 190,10, 262,24, 294,70, 294,190},BROWN,552,30,16)
  stone(img,{30,140, 70,128, 240,130, 270,146, 240,160, 60,158},GREY,553,26,10)
  local CAN=R"453120 5d4c3c 75685a 8e8262 ae9468 c7ae7c"
  part(img,function(l) -- lower wing
    poly(l,{70,110, 150,104, 158,122, 76,132},function(x,y) return CAN[(x%9==0) and 2 or (y<112 and 5 or 4)] end,1,554) end)
  part(img,function(l) poly(l,{40,92, 80,84, 200,88, 240,96, 236,108, 190,122, 92,120, 48,108},function(x,y) local t=y<96 and 6 or (y<106 and 4 or 3) if x%17==0 then t=t-1 end return pick(CAN,t) end)
    poly(l,{34,62, 52,64, 66,92, 40,94},function(x,y) return RED[x<48 and 4 or 3] end)
    rect(l,228,92,16,24,STEEL[3]) rect(l,228,92,16,6,STEEL[5]) rect(l,244,100,6,8,RUST[3])
    line(l,250,104,264,76,WOOD[4],5) line(l,250,104,236,134,WOOD[3],5)
    disc(l,140,96,14,7,function(x,y,d) return d>0.55 and WOOD[4] or DARK end,555,0.2)
    rect(l,110,100,16,16,CREAM[3]) rect(l,115,103,6,10,RED[3]) rect(l,112,105,12,6,RED[3]) end)
  part(img,function(l) poly(l,{66,58, 178,50, 214,62, 206,74, 150,70, 140,76, 80,78},function(x,y) local t=y<62 and 6 or 4 if x%13==0 then t=t-2 end return pick(CAN,t) end,2,556) end)
  for i,x in ipairs{92,120,158,188} do line(img,x,72,x+(i%2)*6-3,104,WOOD[2],3) end line(img,92,74,120,102,STEEL[2]) line(img,158,104,188,72,STEEL[2])
  patch(img,96,66,18,7,RUST,3) patch(img,200,104,18,10,VINE,4) vine(img,70,76,66,5) vine(img,196,72,74,6) vine(img,44,94,50,7) clump(img,56,32,30,12,LEAF,8) clump(img,240,28,34,13,BLEAF,9) clump(img,252,146,22,10,VINE,10)
  bones(img,126,150) survivor(img,188,194) end
sec[6]=function(img) -- sealed metal door
  sand(img,150,180,130,18,561,EARTH)
  stone(img,{4,184, 8,66, 40,24, 104,6, 200,8, 262,32, 294,84, 296,184},GREY,562,34,26)
  part(img,function(l) rect(l,96,56,108,124,GREY[4]) rect(l,96,56,108,6,GREY[6]) rect(l,196,56,8,124,GREY[2]) rect(l,108,68,84,112,DARK) end)
  part(img,function(l) rect(l,112,72,76,108,STEEL[3]) rect(l,112,72,76,3,STEEL[5]) rect(l,112,72,4,108,STEEL[4]) rect(l,182,72,6,108,STEEL[2]) rect(l,148,72,3,108,STEEL[1]) rect(l,151,72,2,108,STEEL[4])
    for _,y in ipairs{86,128,166} do rect(l,116,y,66,5,STEEL[2]) rect(l,116,y,66,1,STEEL[5]) for x=119,178,10 do rect(l,x,y+1,3,3,STEEL[6]) end end
    disc(l,150,108,17,17,function(x,y,d,v) if d>0.62 then return RUST[v<0 and 4 or 2] end return (math.abs(x-150)<2 or math.abs(y-108)<2) and RUST[3] or STEEL[1] end,563,0.05) end)
  for x=114,186,8 do rect(img,x,76,4,4,((x//8)%2==0) and FIRE[3] or INK) end
  patch(img,128,150,20,26,RUST,4) patch(img,178,100,10,18,RUST,7) line(img,188,142,196,138,CREAM[4],2) rect(img,210,110,10,14,STEEL[1]) rect(img,213,113,4,3,FIRE[1]) glow(img,215,114,14,12,2,0.9,0.8)
  vine(img,104,30,80,2) vine(img,122,20,54,3) vine(img,190,22,96,4) clump(img,66,34,32,13,VINE,5) clump(img,236,44,30,12,LEAF,6) clump(img,104,178,16,8,LEAF,7)
  for k,p in ipairs{{56,182},{230,186},{80,190}} do stone(img,{p[1]-10,p[2], p[1]-4,p[2]-10, p[1]+8,p[2]-8, p[1]+12,p[2]+2},GREY,570+k,10,9) end survivor(img,218,184) end

local function run(list,name,w,h,cols,k)
  local names={} for i=1,6 do local img=new(w,h) list[i](img) save(img,name.."_"..i) names[i]=name.."_"..i end
  sheet(names,cols,k,"677c46",DIR.."_sheet_"..name..".png")
end
run(mouth,"mouth",120,100,3,2) run(inside,"inside",300,180,2,2) run(sec,"secret",300,200,2,2)
