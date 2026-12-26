dofile("D:/Monkey Island/art-lab/8-big-places/lib.lua")
local W,H=320,200
local FLOOR=R"171319 24202a 343038 46424a 58525a 6e6668"
local EARTH=R"171319 2e1f16 3a2c24 4a3a2c 5d4a36 756048"
local DIM=R"121f1f 1f4542 2a7a78 4aaf9c 8bc3b0 dbf0e6"
local pcol=app.pixelColor
local function mul(v,r,g,b) return pcol.rgba(math.min(255,pcol.rgbaR(v)*r),math.min(255,pcol.rgbaG(v)*g),math.min(255,pcol.rgbaB(v)*b),255) end
-- light pool on whatever is there, stepped, never a soft gradient
local function glow(img,cx,cy,rx,ry,r,g,b)
  for y=cy-ry,cy+ry do for x=cx-rx,cx+rx do
    local d=((x-cx)/rx)^2+((y-cy)/ry)^2+(noise(x,y,77,6)-0.5)*0.18
    local v=G(img,x,y)
    if solid(v) and d<1 then
      local k = d<0.25 and 1 or (d<0.55 and 0.66 or 0.33)
      if not (d>=0.85 and (x+y)%2==0) then img:drawPixel(x,y,mul(v,1+(r-1)*k,1+(g-1)*k,1+(b-1)*k)) end
    end
  end end
end
local OUTER={14,60, 34,22, 90,8, 160,14, 232,6, 292,26, 312,70, 306,130, 316,166, 280,192, 200,186, 120,196, 46,188, 8,160, 16,110}
local INNER={46,82, 70,58, 130,52, 190,58, 244,52, 272,82, 266,128, 278,160, 244,172, 190,166, 130,176, 72,168, 44,148, 52,110}
local function room(img,seed,wall,floor,inner,cw,ch)
  inner=inner or INNER
  poly(img,OUTER,DARK,3,seed)
  rock(img,OUTER,wall,{seed=seed,cw=cw or 26,ch=ch or 24,base=3,jag=3,shade=function(x,y) if y>150 then return -1 end return 0 end})
  outline(img,DARK,true)
  -- floor, darker close to the walls
  local f=new(W,H)
  poly(f,inner,function(x,y)
    local t=4+(noise(x,y,seed+2,22)-0.5)*1.6
    local n=noise(x,y,seed+3,4)
    if n>0.74 then t=t+1 elseif n<0.22 then t=t-1 end
    return pick(floor,t) end,4,seed+1)
  for y=0,H-1 do for x=0,W-1 do if solid(G(f,x,y)) then
    local up,side = not solid(G(f,x,y-14)), not solid(G(f,x-9,y)) or not solid(G(f,x+9,y))
    if not solid(G(f,x,y-6)) then f:drawPixel(x,y,floor[2]) elseif (up or side) and (x+y)%2==0 then f:drawPixel(x,y,floor[2]) end
  end end end
  outline(f,DARK,true) blit(img,f)
  for k=1,46 do local x,y=60+hash(k,1,seed)*200, 76+hash(k,2,seed)*88
    if G(img,x,y)~=0 then rect(img,math.floor(x),math.floor(y),3,2,floor[5]) P(img,x,y,floor[6]) rect(img,math.floor(x),math.floor(y)+2,3,1,floor[2]) end end
end
local function darken(img,k) for p in img:pixels() do if solid(p()) then p(mul(p(),k,k,k*1.08)) end end end
-- the way out: bright water falling across a gap in the front wall
local function curtain(img,x0,x1,seed)
  poly(img,{x0-8,152, x0,144, x1,144, x1+8,152, x1+4,199, x0-4,199},DARK,2,seed)
  for x=x0,x1 do local s=hash(x,seed,2)
    for y=150,197 do
      local v=noise(x*9,y+s*91,seed,7)
      local c = v>0.66 and SEA[7] or (v>0.5 and SEA[6] or (v>0.32 and SEA[5] or SEA[4]))
      if noise(x,y*0.15,seed+1,3)>0.7 then c=SEA[3] end
      if not (y<155 and hash(x,y,seed)>0.5) then P(img,x,y,c) end
    end end
  for k=1,60 do local x=x0-10+hash(k,1,seed)*(x1-x0+20) local y=140+hash(k,2,seed)*14 P(img,x,y,SEA[6]) if k%3==0 then P(img,x+1,y,SEA[7]) end end
  glow(img,(x0+x1)//2,150,(x1-x0),34,1.35,1.55,1.6)
end
local function stone(img,x,y,rx,ry,ramp,seed) part(img,function(l) rock(l,{x-rx,y, x-rx*0.6,y-ry, x+rx*0.4,y-ry*1.1, x+rx,y-ry*0.3, x+rx*0.8,y+3, x-rx*0.7,y+4},ramp or STONE,{seed=seed,cw=rx*1.3,ch=ry*1.4,jag=1}) end,DARK) end
local function spike(img,x,y,h,w,ramp,down)
  part(img,function(l) for j=0,h do local t=j/h local half=math.floor(w*(1-t)+0.5) local yy= down and y+j or y-j
    for i=-half,half do P(l,x+i,yy,ramp[i<-half*0.2 and 5 or (i<half*0.5 and 4 or 2)]) end end end,DARK)
end
local function water(img,cx,cy,rx,ry,ramp,seed)
  for y=cy-ry-2,cy+ry+2 do for x=cx-rx-2,cx+rx+2 do
    local d=((x-cx)/rx)^2+((y-cy)/ry)^2+(noise(x,y,seed,10)-0.5)*0.4
    if d<1 then local c=d>0.86 and ramp[4] or (d>0.7 and ramp[2] or ramp[1]) if y<cy-ry*0.55 and d>0.5 then c=DARK end
      if noise(x,y*5,seed+1,8)>0.78 and y%4==0 and d<0.7 then c=ramp[3] end P(img,x,y,c) end end end
end
local function mushroom(img,x,y,s,seed)
  part(img,function(l)
    local h=math.floor(6*s) rect(l,x-1,y-h,3,h,CREAM[3]) rect(l,x-1,y-h,1,h,CREAM[4])
    local r=math.floor(6*s)
    for j=0,math.floor(3*s)+1 do local half=math.floor(r*math.sqrt(math.max(0,1-((math.floor(3*s)+1-j)/(3*s+2))^2)))
      for i=-half,half do P(l,x+i+(j==0 and 1 or 0),y-h-math.floor(3*s)+j,DIM[i<-half*0.3 and 5 or (i<half*0.5 and 4 or 3)]) end end
    P(l,x-2,y-h-1,DIM[6]) P(l,x-1,y-h-2,DIM[6])
  end,DIM[1])
end
local function crystal(img,x,y,h,w,lean,ramp)
  part(img,function(l) poly(l,{x-w,y, x-w+lean*0.7,y-h*0.75, x+lean,y-h, x+w+lean*0.7,y-h*0.7, x+w,y, x,y+3},function(i,j)
      local mid=x+lean*(y-j)/h
      if i<mid-w*0.35 then return ramp[5] elseif i<mid+w*0.3 then return ramp[4] end return ramp[2] end)
    line(l,x,y,x+lean,y-h+2,ramp[6]) end,ramp[1])
end
local function boat(img,x,y,w,flag)
  part(img,function(l)
    poly(l,{x,y-9, x+w,y-11, x+w-7,y, x+6,y+1},function(i,j) return WOOD[j<y-6 and 5 or (j<y-3 and 3 or 2)] end)
    poly(l,{x+4,y-8, x+w-5,y-9, x+w-8,y-6, x+6,y-5},WOOD[1])
    rect(l,x+9,y-12,math.floor(w*0.5),5,CREAM[3]) rect(l,x+9,y-12,math.floor(w*0.5),2,CREAM[4]) rect(l,x+9+math.floor(w*0.5),y-13,5,5,CREAM[4]) P(l,x+11+math.floor(w*0.5),y-11,DARK)
    if flag then line(l,x+w-4,y-10,x+w-4,y-26,WOOD[4]) rect(l,x+w-12,y-26,8,6,RED[3]) end
  end,DARK)
end
local function stick(img,x0,y0,x1,y1,w) part(img,function(l) line(l,x0,y0,x1,y1,WOOD[3],w or 3) line(l,x0,y0,x1,y1,WOOD[5],1) end,DARK) end
local function torch(img,x,y) stick(img,x,y,x,y-12,2)
  part(img,function(l) poly(l,{x-3,y-12, x-1,y-22, x+2,y-18, x+5,y-21, x+5,y-12},function(i,j) return FIRE[j<y-18 and 2 or (i<x+2 and 4 or 3)] end) end,FIRE[1])
  glow(img,x,y-8,42,30,1.75,1.35,0.95) end
local function skull(img,x,y) part(img,function(l) rect(l,x+1,y-8,8,6,CREAM[3]) rect(l,x,y-6,10,3,CREAM[3]) rect(l,x+2,y-8,4,2,CREAM[4]) rect(l,x+2,y-2,6,2,CREAM[2]) rect(l,x+2,y-5,2,2,DARK) rect(l,x+6,y-5,2,2,DARK) end,DARK) end

local caves={}
caves[1]=function(img) -- glowing mushrooms round a black pool
  room(img,201,STONE,FLOOR) darken(img,0.72)
  water(img,162,114,54,28,DIM,3)
  for k,p in ipairs{{88,90,1.7},{100,96,1.1},{78,100,0.9},{226,84,1.5},{238,94,1},{214,78,0.8},{96,150,1.4},{110,156,0.8},{236,146,1.8},{250,156,1},{222,156,0.8},{150,72,1},{162,76,0.7},{62,126,0.9},{258,112,1},{40,70,0.7},{282,64,0.8}} do
    glow(img,p[1],p[2]-4,math.floor(17*p[3]),math.floor(13*p[3]),0.9,1.55,1.5) mushroom(img,p[1],p[2],p[3],k) end
  for k=1,50 do local x,y=60+hash(k,1,4)*200,40+hash(k,2,4)*110 P(img,x,y,DIM[5]) end
  stone(img,196,92,12,9,STONE,5) spike(img,70,76,26,7,STONE) spike(img,256,74,18,5,STONE)
  curtain(img,132,188,211) survivor(img,128,152)
end
caves[2]=function(img) -- somebody's old hideout
  room(img,221,STONE,EARTH) darken(img,0.78)
  part(img,function(l) poly(l,{150,104, 214,100, 224,140, 156,146},function(x,y) return RED[((x//5+y//7)%2==0) and 2 or 3] end,2,4) end,DARK)
  part(img,function(l) rect(l,62,78,5,28,WOOD[3]) rect(l,126,86,5,20,WOOD[2]) rect(l,66,88,62,14,CREAM[2]) rect(l,68,86,18,9,CREAM[4]) poly(l,{88,88, 126,90, 130,106, 100,110, 86,100},function(x,y) return pick(SAND,3+math.sin(x/4+y/6)) end,1,3) rect(l,66,101,62,5,WOOD[3]) rect(l,66,101,62,2,WOOD[4]) end,DARK)
  part(img,function(l) rect(l,168,94,4,16,WOOD[2]) rect(l,214,92,4,16,WOOD[2]) rect(l,162,82,62,12,WOOD[4]) rect(l,162,82,62,2,WOOD[5]) rect(l,162,94,62,4,WOOD[2]) rect(l,180,74,6,8,STEEL[3]) rect(l,194,78,14,5,CREAM[3]) end,DARK)
  part(img,function(l) rect(l,232,118,30,16,WOOD[3]) rect(l,232,106,30,8,WOOD[2]) rect(l,234,108,26,5,RED[1]) rect(l,234,116,26,4,DARK) rect(l,236,118,3,16,STEEL[2]) rect(l,255,118,3,16,STEEL[2]) end,DARK)
  part(img,function(l) for i=0,4 do local x=150+i*7 rect(l,x,58,3,14,WOOD[3]) end rect(l,146,62,40,3,WOOD[4]) end,DARK)
  line(img,96,62,140,60,WOOD[5]) for x=100,134,11 do rect(img,x,62,7,12,CREAM[2]) rect(img,x,62,7,2,CREAM[3]) end
  for i=0,8 do line(img,214+i*4,62,214+i*4,62+(i<7 and 9 or 0),CREAM[2]) end line(img,213,70,242,64,CREAM[2])
  for i,p in ipairs{{92,140},{100,136},{108,140},{96,146},{106,146}} do stone(img,p[1],p[2],5,4,STONE,i) end stick(img,93,138,106,144) stick(img,106,137,95,145)
  torch(img,142,100) curtain(img,196,236,231) survivor(img,128,142)
end
caves[3]=function(img) -- paintings of the island, one place scratched away
  room(img,241,STONE,EARTH) darken(img,0.74)
  part(img,function(l) poly(l,{76,20, 150,12, 240,18, 262,44, 252,84, 180,92, 100,88, 66,60},function(x,y) local n=noise(x,y,9,12) return n>0.62 and SAND[4] or (n<0.3 and SAND[2] or SAND[3]) end,4,6) end,DARK)
  local O,D,K=RED[3],RED[1],INK
  -- the island outline
  local pts={100,52, 112,34, 136,30, 158,22, 186,30, 214,28, 232,42, 224,58, 236,72, 208,78, 182,70, 156,82, 128,72, 108,74, 100,52}
  for i=1,#pts-3,2 do line(img,pts[i],pts[i+1],pts[i+2],pts[i+3],O,2) end
  for _,m in ipairs{{150,48},{162,42},{174,50}} do line(img,m[1]-7,m[2]+8,m[1],m[2]-5,D,2) line(img,m[1],m[2]-5,m[1]+7,m[2]+8,D,2) end
  for y=58,72,4 do line(img,118,y,122,y-3,K) line(img,122,y-3,126,y,K) end
  line(img,200,48,212,48,K,2) line(img,200,48,204,56,K) line(img,212,48,208,56,K) line(img,206,48,206,36,K) line(img,206,36,214,44,K)
  for x=110,146,9 do line(img,x,46,x,38,D) line(img,x-3,40,x+3,40,D) end
  for k=1,90 do local x,y=186+hash(k,1,8)*30, 56+hash(k,2,8)*18 line(img,x,y,x+4,y-3,SAND[hash(k,3,8)>0.5 and 5 or 2]) end
  line(img,184,54,218,76,INK2,2) line(img,218,54,186,76,INK2,2)
  for i,h in ipairs{{86,40},{90,62},{244,58}} do rect(img,h[1],h[2],6,6,O) for f=0,3 do line(img,h[1]+f*2,h[2],h[1]+f*2-1+f//2,h[2]-5,O) end end
  for i,p in ipairs{{92,108,RED},{104,110,SAND},{240,112,CREAM}} do part(img,function(l) rect(l,p[1],p[2]-7,8,8,WOOD[3]) rect(l,p[1]+1,p[2]-7,6,3,p[3][3]) end,DARK) end
  stick(img,210,130,234,124) stone(img,78,150,14,10,STONE,4) stone(img,258,150,12,12,STONE,7)
  torch(img,72,104) torch(img,254,104) curtain(img,140,184,251) survivor(img,164,122)
end
caves[4]=function(img) -- crystals in a cracked wall
  room(img,261,WETST,FLOOR,nil,18,40) darken(img,0.8)
  for _,s in ipairs{{96,14,120,44,108,70},{200,12,188,40,204,72},{282,60,262,86,268,118},{30,80,48,100,40,130}} do
    line(img,s[1],s[2],s[3],s[4],DARK,5) line(img,s[3],s[4],s[5],s[6],DARK,4) line(img,s[1]+2,s[2],s[3]+2,s[4],STEEL[5],2) line(img,s[3]+2,s[4],s[5]+2,s[6],STEEL[6]) end
  local BL=R"0e3242 224860 3f8088 64a79f 8bc3b0 edf7ed"
  local VI=R"25203a 3a3458 56507a 7a74a0 a8a4c8 f4eeda"
  local function cluster(x,y,s,r) glow(img,x,y-12,math.floor(38*s),math.floor(30*s),0.95,1.45,1.6)
    crystal(img,x-12*s,y-2,20*s,5*s,-9*s,r) crystal(img,x+11*s,y-1,24*s,5*s,9*s,r) crystal(img,x,y+2,38*s,7*s,2*s,r) crystal(img,x+4*s,y+6,14*s,4*s,4*s,r) end
  cluster(112,80,1.2,BL) cluster(216,84,1,VI) cluster(70,140,0.8,VI) cluster(250,150,1.25,BL) cluster(162,64,0.6,BL)
  for k=1,40 do local x,y=60+hash(k,1,6)*200,80+hash(k,2,6)*80 rect(img,math.floor(x),math.floor(y),2,1,BL[4+k%3]) end
  curtain(img,120,170,271) survivor(img,158,134)
end
caves[5]=function(img) -- burial place with small boats
  room(img,281,STONE,FLOOR) darken(img,0.7)
  part(img,function(l) rock(l,{62,96, 90,80, 236,78, 262,94, 250,104, 80,106},STONE,{seed=3,cw=40,ch=10,jag=2}) end,DARK)
  water(img,160,136,92,24,R"0e3242 224860 3f8088 64a79f",8)
  boat(img,72,96,44,true) boat(img,138,92,50,false) boat(img,206,96,40,true)
  boat(img,104,138,46,false) boat(img,190,148,42,true)
  for i,p in ipairs{{62,110},{124,106},{196,108},{256,116},{70,160},{248,162}} do glow(img,p[1],p[2]-8,22,17,1.7,1.35,0.95)
    part(img,function(l) rect(l,p[1],p[2]-7,3,7,CREAM[3]) end,DARK) rect(img,p[1],p[2]-11,3,3,FIRE[3]) P(img,p[1]+1,p[2]-12,FIRE[4]) end
  skull(img,82,76) skull(img,160,72) skull(img,230,74)
  for x=100,220,30 do line(img,x,24,x+6,40,CREAM[2]) line(img,x+12,24,x+6,40,CREAM[2]) rect(img,x+3,40,7,9,RED[2]) rect(img,x+3,40,7,2,RED[4]) end
  curtain(img,140,186,291) survivor(img,56,146)
end
caves[6]=function(img) -- long passage with daylight at its end
  local PATH={120,196, 104,160, 66,142, 58,112, 92,86, 160,94, 196,74, 232,40, 272,28, 292,46, 262,66, 236,100, 196,126, 130,124, 108,132, 152,164, 176,196}
  room(img,301,STONE,EARTH,PATH,22,20) darken(img,0.66)
  poly(img,{234,42, 242,14, 264,6, 286,14, 296,44, 270,32, 250,36},SAND[6],3,5)
  poly(img,{244,32, 250,18, 264,13, 280,19, 286,34, 268,27},CREAM[5],2,9)
  glow(img,262,44,70,56,1.9,1.75,1.35) glow(img,232,70,56,44,1.35,1.3,1.1)
  clump(img,240,14,15,8,LEAF,3) clump(img,288,20,13,9,LEAF,5) vine(img,252,6,26,2) vine(img,278,8,34,7)
  for i,p in ipairs{{100,106,9},{150,100,6},{120,140,5},{90,128,7},{206,104,8}} do spike(img,p[1],p[2],p[3]*3,p[3]//2+2,STONE) end
  for i=0,4 do local x,y=146-i*12,166-i*11 rect(img,x,y,3,2,EARTH[2]) rect(img,x+6,y+3,3,2,EARTH[2]) end
  stick(img,176,112,196,100) skull(img,76,118)
  curtain(img,122,172,311) survivor(img,206,100)
end
local names={}
for i=1,6 do local img=new(W,H) caves[i](img) save(img,"cave_"..i) names[i]="cave_"..i end
sheet(names,2,2,"222228",DIR.."_sheet_cave.png")
