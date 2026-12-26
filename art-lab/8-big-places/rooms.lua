dofile("D:/Monkey Island/art-lab/8-big-places/lib.lua")
local W,H=300,180
local function planks(img,pts,ramp,t0,seed,ph,vert)
  poly(img,pts,function(x,y)
    local u,v=x,y if vert then u,v=y,x end
    local row=math.floor(v/ph) local f=v%ph
    local joint=(u+math.floor(hash(row,1,seed)*50))%(38+math.floor(hash(row,2,seed)*24))
    local t=t0+(hash(row,3,seed)-0.5)*1.1
    if f==0 or joint==0 then t=t0-2 elseif f==1 or joint==1 then t=t+0.8 end
    if joint==3 and f==3 then t=t0-2 end
    if noise(u/3,v,seed+2,2)>0.72 then t=t-1 end
    if noise(x,y,seed+4,28)>0.64 then t=t+0.8 end
    return pick(ramp,t)
  end)
end
local function shell(img,seed,wallramp,floorramp)
  planks(img,{14,8, 286,8, 286,62, 14,62},wallramp,3,seed,8)
  planks(img,{14,62, 286,62, 290,168, 10,168},floorramp,4,seed+1,9)
  rect(img,14,62,272,3,WOOD[1]) rect(img,14,65,272,2,WOOD[2])
  for x=16,282,66 do rect(img,x,8,7,57,WOOD[2]) rect(img,x,8,2,57,WOOD[4]) rect(img,x+6,8,1,57,WOOD[1]) P(img,x+3,16,STEEL[4]) P(img,x+3,54,RUST[3]) end
  rect(img,8,2,284,7,WOOD[3]) rect(img,8,2,284,2,WOOD[6])
  planks(img,{4,4, 15,8, 13,168, 2,174},WOOD,3,seed+3,6,true) planks(img,{285,8, 296,4, 298,174, 287,168},WOOD,2,seed+4,6,true)
  rect(img,4,168,292,7,WOOD[3]) rect(img,4,168,292,2,WOOD[5]) rect(img,4,174,292,3,WOOD[1])
  outline(img)
end
local function shade(img,x,y,rx,ry) -- soft-edged checker shadow on the floor
  for j=y-ry,y+ry do for i=x-rx,x+rx do local d=((i-x)/rx)^2+((j-y)/ry)^2
    if d<1 and solid(G(img,i,j)) and (d<0.55 or (i+j)%2==0) then local v=G(img,i,j)
      local pc=app.pixelColor img:drawPixel(i,j,pc.rgba(pc.rgbaR(v)*0.62,pc.rgbaG(v)*0.58,pc.rgbaB(v)*0.66,255)) end end end
end
local function barrel(img,x,y,open)
  shade(img,x+12,y+1,14,5)
  part(img,function(l)
    for j=0,23 do local b=math.floor(math.sin(j/23*3.14)*3)
      for i=-b,15+b do local t=(i+b)/(15+2*b) local k = t<0.2 and 4 or (t<0.45 and 5 or (t<0.7 and 4 or 2))
        if (i+b)%5==0 then k=k-1 end P(l,x+i+3,y-23+j,WOOD[k]) end end
    for _,j in ipairs{3,18} do local b=math.floor(math.sin(j/23*3.14)*3) rect(l,x+3-b,y-23+j,16+2*b,2,STEEL[2]) rect(l,x+3-b,y-23+j,7,1,STEEL[4]) P(l,x+14,y-23+j,RUST[3]) end
    rect(l,x+4,y-27,14,4,WOOD[5]) rect(l,x+5,y-26,12,2,open and DARK or WOOD[3])
  end)
end
local function crate(img,x,y,w,h)
  shade(img,x+w//2+3,y+1,w//2+5,5)
  part(img,function(l)
    rect(l,x,y-h,w,h,WOOD[3]) rect(l,x,y-h-5,w,5,WOOD[5]) for i=4,w-2,6 do rect(l,x+i,y-h,1,h,WOOD[2]) rect(l,x+i,y-h-5,1,5,WOOD[3]) end
    rect(l,x,y-h,w,3,WOOD[4]) rect(l,x,y-3,w,3,WOOD[2]) line(l,x+2,y-4,x+w-4,y-h+3,WOOD[4],2) rect(l,x,y-h,2,h,WOOD[5]) rect(l,x+w-2,y-h,2,h,WOOD[1])
  end)
end
local function chest(img,x,y,open)
  shade(img,x+20,y+1,24,6)
  part(img,function(l)
    rect(l,x,y-18,36,18,WOOD[3]) for i=0,35,9 do rect(l,x+i,y-18,1,18,WOOD[1]) end rect(l,x,y-18,36,2,WOOD[5])
    for _,i in ipairs{3,30} do rect(l,x+i,y-18,3,18,STEEL[1]) rect(l,x+i,y-18,1,18,STEEL[4]) end
    if open then rect(l,x,y-38,36,14,WOOD[2]) rect(l,x+2,y-36,32,10,RED[2]) rect(l,x,y-38,36,2,WOOD[5]) rect(l,x+1,y-25,34,7,DARK)
      for k=0,46 do local gx=x+3+hash(k,1,4)*29 local gy=y-22+hash(k,2,4)*4-math.sin((gx-x)/36*3.14)*3 rect(l,math.floor(gx),math.floor(gy),2,2,FIRE[hash(k,3,4)>0.7 and 4 or 3]) P(l,gx+1,gy+1,RUST[3]) end
    else rect(l,x,y-28,36,10,WOOD[4]) rect(l,x+2,y-30,32,3,WOOD[5]) rect(l,x,y-21,36,3,WOOD[2])
      for _,i in ipairs{3,30} do rect(l,x+i,y-30,3,12,STEEL[2]) rect(l,x+i,y-30,1,12,STEEL[5]) end end
    rect(l,x+15,y-19,7,8,FIRE[2]) rect(l,x+16,y-18,3,2,FIRE[4]) rect(l,x+18,y-15,2,3,INK)
  end)
end
local function table_(img,x,y,w)
  shade(img,x+w//2+4,y+1,w//2+6,6)
  part(img,function(l)
    rect(l,x+3,y-13,5,13,WOOD[3]) rect(l,x+w-8,y-13,5,13,WOOD[2])
    rect(l,x,y-28,w,15,WOOD[5]) rect(l,x,y-13,w,4,WOOD[3]) for j=y-23,y-15,5 do rect(l,x,j,w,1,WOOD[4]) end rect(l,x,y-28,w,1,WOOD[6])
  end)
end
local function map(img,x,y)
  part(img,function(l)
    poly(l,{x,y, x+30,y-2, x+33,y+13, x+2,y+16},function(i,j) return CREAM[noise(i,j,3,6)>0.6 and 3 or 4] end,1,4)
    poly(l,{x+8,y+4, x+18,y+2, x+24,y+8, x+14,y+12},SAND[3],2,6)
    line(l,x+4,y+12,x+13,y+8,RED[3]) line(l,x+19,y+5,x+23,y+9,RED[3]) line(l,x+23,y+5,x+19,y+9,RED[3])
  end,WOOD[1])
end
local function bottle(img,x,y,c)
  part(img,function(l) rect(l,x,y-8,5,8,c or BLEAF[4]) rect(l,x+1,y-12,3,4,c or BLEAF[3]) rect(l,x+1,y-7,1,5,SEA[6]) P(l,x+2,y-12,WOOD[5]) end)
end
local function candle(img,x,y)
  part(img,function(l) rect(l,x,y-7,3,7,CREAM[4]) rect(l,x-1,y-1,6,2,FIRE[2]) end)
  P(img,x+1,y-8,FIRE[3]) P(img,x+1,y-9,FIRE[4]) P(img,x+1,y-10,FIRE[3])
end
local function coins(img,x,y,n,seed)
  for k=1,n do local i,j=x+(hash(k,1,seed)-0.5)*n*1.4, y+(hash(k,2,seed)-0.5)*n*0.5
    rect(img,math.floor(i),math.floor(j),3,2,FIRE[3]) P(img,i,j,FIRE[4]) P(img,i+2,j+2,RUST[2]) end
end
local function cannon(img,x,y)
  shade(img,x+18,y+1,24,6)
  part(img,function(l)
    rect(l,x+4,y-10,28,8,WOOD[3]) rect(l,x+4,y-10,28,2,WOOD[5])
    for j=0,11 do local k = j<2 and 4 or (j<5 and 5 or (j<8 and 3 or 2)) rect(l,x,y-22+j,40-(j<1 and 4 or 0),1,STEEL[k-1>0 and k-1 or 1]) end
    rect(l,x+36,y-24,6,16,STEEL[2]) rect(l,x+36,y-24,6,3,STEEL[4]) rect(l,x+12,y-22,3,12,STEEL[1]) rect(l,x+26,y-22,3,12,STEEL[1])
    for _,i in ipairs{5,23} do rect(l,x+i,y-7,9,8,WOOD[2]) rect(l,x+i+2,y-9,5,12,WOOD[2]) rect(l,x+i+3,y-5,3,3,STEEL[3]) rect(l,x+i+2,y-9,5,2,WOOD[4]) end
    patch(l,x+20,y-18,9,4,RUST,3)
  end)
end
local function balls(img,x,y)
  part(img,function(l) for _,p in ipairs{{0,0},{8,0},{16,0},{4,-6},{12,-6},{8,-12}} do
    for j=0,6 do for i=0,6 do if (i-3)^2+(j-3)^2<11 then P(l,x+p[1]+i,y+p[2]+j-6,STEEL[(i<3 and j<3) and 4 or ((i+j>8) and 1 or 2)]) end end end end end)
end
local function hammock(img,x0,x1,y)
  part(img,function(l)
    line(l,x0,y-14,x0+8,y,WOOD[5]) line(l,x1,y-14,x1-8,y,WOOD[5])
    for x=x0+8,x1-8 do local t=(x-x0-8)/(x1-x0-16) local s=math.sin(t*3.14)
      for j=0,4+s*8 do P(l,x,y+s*6+j-2,pick(CREAM, j<2 and 4 or ((x//7)%2==0 and 3 or 2))) end end
    rect(l,x0+14,y-1,14,7,RED[3]) rect(l,x0+14,y-1,14,2,RED[4])
  end)
end
local function bed(img,x,y)
  shade(img,x+32,y+1,36,7)
  part(img,function(l)
    rect(l,x,y-40,6,40,WOOD[3]) rect(l,x,y-40,2,40,WOOD[5]) rect(l,x+60,y-26,6,26,WOOD[2])
    rect(l,x+6,y-24,54,14,CREAM[3]) rect(l,x+8,y-26,16,8,CREAM[5])
    poly(l,{x+24,y-24, x+62,y-22, x+60,y-8, x+30,y-6, x+22,y-14},function(i,j) return pick(RED,3+math.sin(i/5+j/7)) end,2,5)
    rect(l,x+6,y-10,54,6,WOOD[4]) rect(l,x+6,y-10,54,2,WOOD[5])
  end)
end
local function skull(img,x,y)
  part(img,function(l) rect(l,x+1,y-9,8,6,CREAM[4]) rect(l,x,y-7,10,3,CREAM[4]) rect(l,x+2,y-9,4,2,CREAM[5]) rect(l,x+2,y-3,6,3,CREAM[2]) rect(l,x+2,y-6,2,2,DARK) rect(l,x+6,y-6,2,2,DARK)
    line(l,x+13,y,x+26,y-5,CREAM[3],2) line(l,x+15,y-6,x+24,y+1,CREAM[2],2) end)
end
local function lamp(img,x,y)
  line(img,x+3,8,x+3,y,STEEL[1])
  part(img,function(l) rect(l,x,y,7,10,STEEL[2]) rect(l,x+1,y+2,5,6,FIRE[3]) rect(l,x+1,y+2,3,3,FIRE[4]) rect(l,x-1,y,9,2,STEEL[4]) end)
end
local function sternwindows(img,x,y,n)
  for k=0,n-1 do local i=x+k*26
    rect(img,i-3,y-3,24,32,WOOD[1]) rect(img,i-2,y-2,22,30,WOOD[5]) rect(img,i,y,18,26,STEEL[2])
    poly(img,{i,y+14, i+18,y+8, i+18,y+26, i,y+26},SEA[3]) line(img,i+2,y+12,i+12,y+2,STEEL[5],2)
    rect(img,i+8,y,2,26,WOOD[3]) rect(img,i,y+12,18,2,WOOD[3])
    if k==1 then poly(img,{i+10,y+1, i+17,y+1, i+17,y+12, i+13,y+8},DARK) end
  end
end
local function hole(img,x,y,w,h,seed)
  poly(img,{x,y+h/3, x+w/3,y, x+w,y+h/5, x+w*0.8,y+h, x+w/5,y+h*0.85},DARK,3,seed)
  line(img,x+2,y+h/3,x+w*0.55,y+h*0.45,WOOD[3],3) line(img,x+w*0.4,y+h*0.7,x+w-3,y+h*0.55,WOOD[2],3)
end
local function flood(img,x0,fy,seed)
  -- water lying on the floor, low side first
  for y=65,166 do for x=16,283 do
    local edge=fy(x)+(noise(x,y,seed,12)-0.5)*14
    if y>edge then local v=G(img,x,y) local d=y-edge
      local rip=noise(x,y*4,seed+2,8)
      local pc=app.pixelColor
      local lum=(pc.rgbaR(v)*3+pc.rgbaG(v)*6+pc.rgbaB(v))/10
      local c = lum>120 and SEA[3] or (lum>60 and SEA[2] or SEA[1])
      if d<2 then c=SEA[noise(x,1,seed,5)>0.5 and 6 or 4] elseif rip>0.76 and y%3==0 then c=SEA[4] end
      img:drawPixel(x,y,c)
    end end end
end

local rooms={}
rooms[1]=function(img) -- captain's cabin, deck tilted, hole in the floor
  shell(img,3,WOOD,WOOD) sternwindows(img,70,18,5)
  part(img,function(l) poly(l,{80,96, 200,88, 226,140, 96,152},function(x,y) return (x<86 or y<102 or y>140 or x>206) and FIRE[1] or RED[((x//6+y//6)%2==0) and 3 or 2] end,1,4) end,WOOD[1])
  bed(img,20,108) table_(img,110,128,74) map(img,128,100) bottle(img,170,108) candle(img,116,108) chest(img,232,104,false) barrel(img,250,152) crate(img,28,160,24,16)
  lamp(img,104,22) coins(img,214,148,18,3) skull(img,62,142) hole(img,212,150,30,16,8) survivor(img,100,156)
  flood(img,0,function(x) return 172-math.max(0,x-170)*0.34 end,5)
end
rooms[2]=function(img) -- flooded hold full of cargo
  shell(img,11,OLDW,WOOD) hole(img,190,16,40,34,6)
  for x=40,240,66 do rect(img,x,10,8,92,WOOD[2]) rect(img,x,10,2,92,WOOD[4]) rect(img,x+7,10,1,92,WOOD[1]) line(img,x+8,30,x+28,12,WOOD[3],4) end
  crate(img,20,92,30,24) crate(img,50,96,24,18) crate(img,24,64,24,20) barrel(img,228,90) barrel(img,252,94) barrel(img,240,70,true) barrel(img,76,120) crate(img,124,110,34,24) crate(img,134,84,22,18)
  part(img,function(l) line(l,160,128,204,118,WOOD[4],12) line(l,160,128,204,118,STEEL[2],3) end)
  chest(img,206,146,false) lamp(img,142,20) coins(img,200,154,12,7)
  survivor(img,100,142)
  flood(img,0,function(x) return 118+math.sin(x/40)*6 end,9)
  crate(img,44,160,22,12) barrel(img,252,166) bottle(img,180,150)
end
rooms[3]=function(img) -- crew quarters: hammocks, the table still laid
  shell(img,21,WOOD,OLDW) for x=36,250,54 do rect(img,x,24,14,11,WOOD[1]) rect(img,x+2,26,10,7,SEA[3]) rect(img,x+2,26,10,2,SEA[6]) end
  hammock(img,22,100,44) hammock(img,110,190,50) hammock(img,204,280,42)
  table_(img,86,128,112) candle(img,96,110) candle(img,182,106) bottle(img,120,112) bottle(img,130,108,RED[3]) bottle(img,160,114)
  part(img,function(l) for _,x in ipairs{106,146,170} do rect(l,x,104,9,6,CREAM[3]) rect(l,x+1,104,7,2,CREAM[5]) end end)
  crate(img,92,154,16,9) crate(img,150,152,16,9) crate(img,178,100,14,8) chest(img,24,148,false) barrel(img,254,126) barrel(img,238,150,true)
  skull(img,206,158) coins(img,132,106,8,11) lamp(img,142,20) survivor(img,66,116)
  flood(img,0,function(x) return 172-math.max(0,110-x)*0.3 end,15)
end
rooms[4]=function(img) -- gun deck
  shell(img,31,OLDW,WOOD)
  for x=42,240,64 do rect(img,x-3,22,28,24,WOOD[1]) rect(img,x,25,22,18,DARK) rect(img,x+2,30,18,13,SEA[2]) rect(img,x+2,30,18,2,SEA[5]) rect(img,x-1,12,24,10,WOOD[4]) rect(img,x-1,12,24,2,WOOD[6]) end
  cannon(img,36,92) cannon(img,104,94) cannon(img,168,90)
  part(img,function(l) line(l,226,110,270,128,STEEL[3],10) line(l,226,110,270,128,STEEL[5],2) end)
  balls(img,40,140) balls(img,206,160) barrel(img,252,92) barrel(img,22,166,true) crate(img,236,160,28,18) hole(img,112,122,46,30,12)
  lamp(img,88,20) lamp(img,216,20) skull(img,70,160) chest(img,164,142,true) survivor(img,180,166)
  flood(img,0,function(x) return 176-math.max(0,x-200)*0.3 end,19)
end
rooms[5]=function(img) -- the one whole room between the ribs: treasure room
  shell(img,41,WOOD,OLDW)
  part(img,function(l) rect(l,118,14,64,49,WOOD[2]) for x=122,178,9 do rect(l,x,14,3,49,STEEL[2]) rect(l,x,14,1,49,STEEL[4]) end rect(l,118,34,64,3,STEEL[1]) end)
  chest(img,132,96,true) chest(img,78,88,false) chest(img,196,90,false) chest(img,226,120,false) chest(img,38,124,true)
  coins(img,150,112,44,13) coins(img,70,136,24,17) coins(img,190,108,18,19) coins(img,120,136,12,23)
  barrel(img,20,86) barrel(img,258,92) skull(img,176,132) candle(img,108,100) candle(img,190,128) crate(img,240,162,26,18)
  lamp(img,60,20) lamp(img,232,20) survivor(img,108,156)
  hole(img,4,140,28,26,3) flood(img,0,function(x) return 176-math.max(0,80-x)*0.5 end,25)
end
rooms[6]=function(img) -- overgrown cabin, roots and coral inside
  shell(img,51,WOOD,WOOD) hole(img,26,12,54,40,9) hole(img,226,14,34,44,14) sternwindows(img,108,18,3)
  table_(img,104,116,60) map(img,116,88) candle(img,154,92) bed(img,208,108) chest(img,30,104,true) barrel(img,190,156) crate(img,246,162,28,18)
  local function root(x,y,x2,y2) local px,py=x,y for k=1,14 do local t=k/14 local i=x+(x2-x)*t+math.sin(t*9+x)*7 local j=y+(y2-y)*t line(img,px,py,i,j,WOOD[2],6) line(img,px,py,i,j,WOOD[4],2) px,py=i,j end end
  root(40,8,18,150) root(56,8,100,62) root(250,8,284,130) root(240,8,200,54)
  for i,p in ipairs{{50,14,26,9},{244,16,20,9},{24,140,16,10},{92,62,14,6},{280,120,10,14},{200,52,14,6}} do clump(img,p[1],p[2],p[3],p[4],i<3 and BLEAF or VINE,i*9) end
  vine(img,64,20,60,3) vine(img,252,30,70,8) vine(img,120,8,30,5)
  patch(img,140,150,36,12,VINE,5) coins(img,70,118,14,29) lamp(img,88,22) survivor(img,92,152)
  flood(img,0,function(x) return 166-math.max(0,x-120)*0.22 end,29)
  for i,p in ipairs{{226,164,RED},{262,150,RUST},{150,166,RED}} do line(img,p[1],p[2],p[1],p[2]-12,p[3][3],3) line(img,p[1],p[2]-6,p[1]-7,p[2]-15,p[3][4],2) line(img,p[1],p[2]-4,p[1]+7,p[2]-13,p[3][4],2) rect(img,p[1]-8,p[2]-17,2,2,p[3][5]) rect(img,p[1]+7,p[2]-15,2,2,p[3][5]) rect(img,p[1],p[2]-14,3,2,p[3][5]) end
end
local names={}
for i=1,6 do local img=new(W,H) rooms[i](img) save(img,"shiproom_"..i) names[i]="shiproom_"..i end
sheet(names,2,2,"0e3242",DIR.."_sheet_rooms.png")
