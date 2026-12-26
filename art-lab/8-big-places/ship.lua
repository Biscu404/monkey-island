dofile("D:/Monkey Island/art-lab/8-big-places/lib.lua")
local W,H=460,300

-- planks that follow a sheer curve; t0 = base tone
local function planks(img,pts,curve,ramp,t0,seed,ph,jag)
  ph=ph or 6
  poly(img,pts,function(x,y)
    local v=y-curve(x)
    local row=math.floor(v/ph)
    local f=v-row*ph
    local joint=(x+math.floor(hash(row,1,seed)*60))%(44+math.floor(hash(row,2,seed)*20))
    local t=t0+(hash(row,3,seed)-0.5)*1.1
    if f<1 then t=t0-2 elseif f<2 then t=t+1 elseif f>ph-1.6 then t=t-0.6 end
    if joint==0 and f>=1 then t=t0-2 elseif joint==1 then t=t+1 end
    if joint==3 and math.floor(f)==3 then t=t0-2 end
    if noise(x/3,y,seed+2,2)>0.72 then t=t-1 end
    if noise(x,y,seed+4,23)>0.66 then t=t+0.9 end  -- salt bleaching
    return pick(ramp,t)
  end,jag or 0,seed)
end
local function beam(img,x0,y0,x1,y1,w,ramp)
  local dx,dy=x1-x0,y1-y0
  local n=math.max(math.abs(dx),math.abs(dy),1)
  for k=0,n do
    local x,y=x0+dx*k/n,y0+dy*k/n
    for a=0,w-1 do
      local t = a<2 and 5 or (a<w*0.45 and 4 or (a<w*0.75 and 3 or 2))
      if (k+a*3)%23==0 then t=t-1 end
      if math.abs(dx)>=math.abs(dy) then P(img,x,y+a,ramp[t]) else P(img,x+a,y,ramp[t]) end
    end
    if k%37==18 then for a=0,w-1 do if math.abs(dx)>=math.abs(dy) then P(img,x,y+a,RUST[a<2 and 3 or 1]) else P(img,x+a,y,RUST[a<2 and 3 or 1]) end end end
  end
end
-- torn sail hanging under a yard
local function sail(img,x0,y0,x1,y1,drop,seed)
  local n=math.max(math.abs(x1-x0),1)
  for k=0,n do
    local x=x0+(x1-x0)*k/n
    local y=y0+(y1-y0)*k/n
    local d=drop*(0.45+0.55*noise(k,1,seed,11))
    if noise(k,2,seed,4)>0.72 then d=d*0.4 end
    local fold=math.sin(k/6+noise(k,0,seed,14)*4)
    for j=0,d do
      local t=3+fold*1.1-(j/drop)*0.8
      if j<2 then t=2 end
      local hole=noise(k,j,seed+3,7)>0.73 and j>5
      if not hole then
        local c=pick(CREAM,t)
        if noise(k,j,seed+5,13)>0.74 then c=pick(SAND,t+1) end
        P(img,x,y+j,c) end
    end
  end
end
local function mast(img,x0,y0,x1,y1,w) beam(img,x0,y0,x1,y1,w or 8,WOOD) end
local function port(img,x,y,open)
  rect(img,x-1,y-1,13,11,WOOD[1]) rect(img,x,y,11,9,open and DARK or WOOD[3])
  if open then rect(img,x,y,11,2,INK2) P(img,x+2,y+6,RUST[2]) rect(img,x+3,y+4,5,3,STEEL[1]) rect(img,x+3,y+4,5,1,STEEL[3])
  else rect(img,x,y,11,1,WOOD[5]) rect(img,x,y+8,11,1,WOOD[1]) P(img,x+2,y+2,RUST[3]) P(img,x+8,y+2,RUST[3]) end
end
local function window(img,x,y,lit)
  rect(img,x-2,y-2,14,16,WOOD[5]) rect(img,x-2,y+13,14,1,WOOD[2])
  rect(img,x,y,10,12,lit and FIRE[3] or STEEL[2])
  if lit then rect(img,x,y,10,4,FIRE[4]) else line(img,x+1,y+8,x+6,y+2,STEEL[4]) end
  rect(img,x+4,y,1,12,WOOD[2]) rect(img,x,y+6,10,1,WOOD[2])
end
local function rail(img,x0,y0,x1,y1,seed)
  local n=math.abs(x1-x0)
  for k=0,n,9 do
    local x,y=x0+(x1-x0)*k/n,y0+(y1-y0)*k/n
    if hash(k,0,seed)>0.18 then rect(img,math.floor(x),math.floor(y),3,9,WOOD[3]) rect(img,math.floor(x),math.floor(y),1,9,WOOD[5])
      if hash(k,1,seed)>0.22 then line(img,x,y,x+(x1-x0)*9/n,y+(y1-y0)*9/n,WOOD[5],2) line(img,x,y+2,x+(x1-x0)*9/n,y+2+(y1-y0)*9/n,WOOD[2]) end end
  end
end
local function lantern(img,x,y)
  line(img,x+3,y-5,x+3,y,STEEL[1]) rect(img,x,y,7,9,STEEL[1]) rect(img,x+1,y+1,5,7,FIRE[3]) rect(img,x+1,y+1,3,3,FIRE[4]) rect(img,x+3,y+1,1,7,RUST[1]) rect(img,x-1,y-1,9,2,STEEL[3])
end
local function rope(img,x0,y0,x1,y1,sag,c)
  local n=math.floor(math.max(math.abs(x1-x0),math.abs(y1-y0)))
  for k=0,n do local t=k/n P(img,x0+(x1-x0)*t,y0+(y1-y0)*t+math.sin(t*math.pi)*sag,c or WOOD[2]) end
end
local function cliff(img,pts,seed,ramp)
  part(img,function(l)
    rock(l,pts,ramp or STONE,{cw=30,ch=24,seed=seed,base=3})
  end)
end
local function growth(img,list,seed)
  for i,p in ipairs(list) do clump(img,p[1],p[2],p[3],p[4],p[5] or VINE,seed+i*7) end
end
local function coral(img,x,y,h,ramp,seed)
  local function br(x,y,ang,len,w,d)
    local ex,ey=x+math.sin(ang)*len, y-math.cos(ang)*len
    line(img,x,y,ex,ey,ramp[3],w) line(img,x,y,ex,ey,ramp[4],1)
    if d>0 then br(ex,ey,ang-0.6-hash(d,1,seed)*0.4,len*0.75,math.max(1,w-1),d-1) br(ex,ey,ang+0.5+hash(d,2,seed)*0.4,len*0.7,math.max(1,w-1),d-1)
    else rect(img,math.floor(ex),math.floor(ey),2,2,ramp[5]) end
  end
  br(x,y,0,h,3,3)
end

local ships={}
-- 1 on its side, deck facing the player, masts in the water
ships[1]=function(img)
  local function sheer(x) return 0.00075*(x-235)^2*-1+120+(x-230)*-0.06 end
  part(img,function(l)
    -- the turned-up side of the hull, seen along the top
    planks(l,{32,128, 62,92, 120,68, 210,54, 300,56, 360,62, 420,50, 438,96, 410,120, 300,108, 200,108, 90,128},function(x) return sheer(x)-60 end,OLDW,4,3,7)
    -- the deck, facing us
    planks(l,{30,130, 92,118, 200,100, 300,100, 410,112, 432,100, 420,190, 380,222, 280,236, 160,232, 70,196},function(x) return sheer(x) end,WOOD,4,5,6)
    line(l,30,129,95,117,WOOD[6],4) line(l,95,117,200,100,WOOD[6],4) line(l,200,100,300,100,WOOD[5],4) line(l,300,100,430,108,WOOD[5],4)
    -- hatch with a ladder into the dark
    rect(l,190,135,62,40,WOOD[1]) rect(l,194,139,54,33,DARK) for i=0,3 do rect(l,205,146+i*7,22,2,WOOD[3]) end rect(l,203,142,3,30,WOOD[2]) rect(l,227,142,3,30,WOOD[2])
    rect(l,188,132,66,4,WOOD[5]) rect(l,188,175,66,3,WOOD[4])
    rect(l,110,150,30,22,DARK) for i=0,28,7 do rect(l,110+i,150,2,22,STEEL[2]) end for i=0,20,7 do rect(l,110,150+i,30,2,STEEL[1]) end
    -- stern castle wall with windows
    planks(l,{334,104, 420,96, 414,178, 340,184},function(x) return 100+(x-334)*-0.1 end,WOOD,3,11,9)
    line(l,334,104,420,96,WOOD[6],4) line(l,334,104,340,184,WOOD[5],3)
    window(l,350,118,false) window(l,372,115,false) window(l,394,112,false)
    rect(l,360,146,22,34,WOOD[1]) rect(l,363,149,16,31,DARK)
    -- broken planking
    poly(l,{268,196, 292,184, 318,192, 308,214, 290,206, 276,218},DARK,3,5)
    line(l,270,198,300,200,WOOD[3],3) line(l,290,184,286,196,WOOD[4],2)
  end)
  part(img,function(l) rail(l,70,187,170,224,2) rail(l,170,224,300,228,3) rail(l,300,228,392,206,4) end)
  part(img,function(l) mast(l,150,150,70,268,9) mast(l,268,156,252,292,10)
    beam(l,56,232,124,268,4,WOOD) beam(l,212,244,300,250,5,WOOD) sail(l,214,250,298,256,34,4) sail(l,58,236,120,268,26,9)
    rope(l,150,150,212,244,10) rope(l,268,156,124,268,16) rope(l,270,170,380,226,8) end)
  patch(img,86,134,34,16,VINE,3) patch(img,300,74,44,14,VINE,4) patch(img,398,184,18,14,RUST,8)
  vine(img,60,120,44,3) vine(img,408,104,56,8) vine(img,322,68,30,5)
  survivor(img,232,126)
  sink(img,function(x) return 214+math.sin(x/47)*4 - (x>340 and (x-340)*0.18 or 0) end,21)
  waves(img,30,212,110,3) waves(img,300,216,120,8) waves(img,110,286,120,5) waves(img,280,270,100,6)
end
-- 2 broken in two, stern high on the rocks, bow sunk
ships[2]=function(img)
  cliff(img,{268,196, 300,168, 352,176, 396,150, 452,178, 456,262, 380,276, 276,256},31)
  part(img,function(l)
    local function s(x) return 96+(x-250)*-0.34 end
    planks(l,{248,106, 282,112, 312,82, 424,42, 446,62, 434,152, 372,182, 312,196, 268,188, 284,170, 252,158, 272,140, 246,128},s,WOOD,3,7,7)
    poly(l,{248,106, 282,112, 298,130, 290,168, 284,170, 252,158, 272,140, 246,128},DARK,2,3)
    for i=0,3 do line(l,252+i*9,114+i*5,262+i*10,166+i*3,WOOD[2],3) line(l,252+i*9,114+i*5,262+i*10,166+i*3,WOOD[4],1) end
    planks(l,{334,46, 426,14, 448,66, 356,100},s,WOOD,4,9,8)
    line(l,334,46,426,14,WOOD[6],4) line(l,356,100,446,64,WOOD[5],4) line(l,282,112,446,54,WOOD[6],3)
    window(l,362,54,false) window(l,386,45,false) window(l,410,36,false)
    port(l,318,128,true) port(l,348,116,false) port(l,378,104,true) port(l,408,92,false)
    rail(l,336,36,424,6,6)
  end)
  part(img,function(l) lantern(l,440,24) mast(l,344,84,300,6,8) beam(l,282,32,348,14,4,WOOD) sail(l,286,34,346,18,38,5) rope(l,300,6,252,108,6) rope(l,300,6,424,14,14) end)
  -- the bow, low in the water
  part(img,function(l)
    local function s(x) return 190+(x-100)*0.26 end
    planks(l,{20,150, 58,170, 130,176, 176,190, 158,206, 190,218, 166,232, 186,256, 110,262, 52,224},s,WOOD,3,15,7)
    planks(l,{20,150, 76,134, 160,160, 176,190, 130,176, 58,170},function(x) return 150+(x-60)*0.2 end,OLDW,4,17,6)
    line(l,20,150,76,134,WOOD[6],3) line(l,76,134,160,160,WOOD[6],3) line(l,20,150,58,170,WOOD[5],4) line(l,58,170,174,190,WOOD[5],4)
    poly(l,{150,170, 176,190, 158,206, 190,218, 166,232, 186,256, 150,254, 140,200},DARK,2,8)
    port(l,82,190,true) port(l,112,198,false)
    beam(l,6,132,52,162,6,WOOD)
  end)
  part(img,function(l) mast(l,104,160,88,70,8) beam(l,58,96,128,110,4,WOOD) sail(l,60,98,124,110,32,12) rope(l,88,70,10,134,4) rope(l,88,70,168,190,8) end)
  part(img,function(l) beam(l,196,216,262,238,7,WOOD) beam(l,200,250,236,236,5,WOOD) end)
  growth(img,{{300,192,22,9},{420,178,26,10},{398,246,20,10},{56,168,14,7}},41)
  patch(img,310,170,26,12,RUST,6) patch(img,128,224,30,14,VINE,9) vine(img,436,148,60,4) vine(img,324,88,36,9)
  survivor(img,330,246)
  sink(img,function(x) return x<215 and 224+(x-20)*0.06 or 258+math.sin(x/30)*3 end,33)
  waves(img,14,226,190,4) waves(img,190,256,90,9) waves(img,272,260,170,2) waves(img,192,236,60,7)
end
-- 3 upright and sunk to the deck, only castle and masts out
ships[3]=function(img)
  local function s(x) return 196+((x-220)/60)^2 end
  part(img,function(l)
    planks(l,{40,206, 120,186, 320,184, 424,200, 396,262, 260,278, 120,262},function() return 196 end,WOOD,3,19,7)
    planks(l,{46,206, 120,190, 320,188, 418,200, 320,224, 130,226},function() return 190 end,OLDW,4,23,7)
    line(l,40,206,120,186,WOOD[6],4) line(l,120,186,320,184,WOOD[6],4) line(l,320,184,424,200,WOOD[5],4)
    rect(l,184,200,56,18,WOOD[1]) rect(l,188,203,48,13,DARK)
  end)
  part(img,function(l)
    planks(l,{300,120, 414,112, 426,200, 306,208},function() return 112 end,WOOD,3,25,9)
    planks(l,{292,96, 408,88, 416,116, 298,124},function() return 90 end,OLDW,5,27,6)
    line(l,298,124,416,116,WOOD[6],5) line(l,298,129,416,121,WOOD[2],2)
    window(l,318,140,false) window(l,388,135,false)
    rect(l,346,146,28,56,WOOD[1]) rect(l,350,150,20,52,DARK) rect(l,350,150,8,52,WOOD[2]) rect(l,351,151,1,50,WOOD[4])
    rail(l,294,86,406,78,9) line(l,418,120,426,196,WOOD[2],3)
    lantern(l,296,132) lantern(l,416,124)
  end)
  part(img,function(l) mast(l,216,212,216,10,10) beam(l,140,54,300,44,6,WOOD) sail(l,146,58,294,49,70,7)
    beam(l,164,24,272,22,4,WOOD)
    rect(l,200,4,38,4,WOOD[3]) rect(l,202,8,34,8,WOOD[2]) for i=202,234,6 do rect(l,i,8,2,8,WOOD[4]) end end)
  part(img,function(l) mast(l,100,206,82,64,8) beam(l,48,104,128,88,5,WOOD) sail(l,52,108,124,93,30,13) end)
  part(img,function(l) rope(l,220,8,48,204,6) rope(l,220,12,310,100,10) rope(l,226,12,96,190,8) rope(l,82,64,46,204,3) rope(l,82,64,216,30,14)
    for i=1,9 do local t=i/10 line(l,220-172*t,8+196*t,221-150*t,30+180*t,WOOD[2]) end end,false)
  growth(img,{{150,224,20,8},{300,206,18,9},{62,214,16,7}},51)
  patch(img,390,190,30,16,VINE,13) patch(img,110,240,40,14,RUST,3) vine(img,408,90,70,6) vine(img,262,48,44,2) vine(img,160,56,60,12)
  -- a gull on the yard
  rect(img,286,36,8,5,CREAM[5]) rect(img,292,33,4,4,CREAM[5]) rect(img,296,35,3,1,FIRE[2]) rect(img,284,39,6,2,CREAM[2])
  survivor(img,160,214)
  sink(img,function(x) return 222+math.sin(x/38)*3 end,45)
  waves(img,34,220,396,7) waves(img,70,240,90,2) waves(img,300,246,110,9) waves(img,140,282,190,4)
end
-- 4 wedged between two cliffs, hanging above the water
ships[4]=function(img)
  part(img,function(l) planks(l,{64,126, 140,112, 320,116, 394,82, 388,180, 320,206, 220,218, 130,200, 70,172},function(x) return 124+((x-230)/34)^2 end,WOOD,3,29,7)
    planks(l,{64,126, 92,102, 160,90, 320,96, 394,82, 320,116, 140,112},function() return 90 end,OLDW,4,31,6)
    line(l,64,126,140,112,WOOD[6],5) line(l,140,112,320,116,WOOD[6],5) line(l,320,116,394,82,WOOD[5],5)
    line(l,92,102,160,90,WOOD[4],4) line(l,160,90,320,96,WOOD[4],4)
    for x=124,292,38 do port(l,x,140+math.floor(((x-230)/34)^2*0.6),(x//38)%2==0) end
    line(l,100,176,330,196,WOOD[2],4) line(l,100,175,330,195,WOOD[5],1)
    poly(l,{236,180, 262,170, 270,190, 290,196, 272,214, 244,210},DARK,3,6)
    for i=0,2 do line(l,244+i*14,176,250+i*12,212,WOOD[4],2) end
    rail(l,140,100,330,104,11)
  end)
  part(img,function(l) mast(l,190,106,168,6,9) beam(l,116,34,228,20,5,WOOD) sail(l,120,38,222,25,42,15) mast(l,276,106,326,30,7) rope(l,168,6,66,124,8) rope(l,168,6,330,30,10) rope(l,326,30,390,84,4)
    lantern(l,372,66) end)
  -- broken boards and cargo falling out
  part(img,function(l) rope(l,258,206,258,262,0,WOOD[4]) rect(l,246,246,26,20,WOOD[3]) rect(l,246,246,26,4,WOOD[5]) line(l,247,250,270,264,WOOD[2],2) end)
  cliff(img,{0,64, 34,48, 66,70, 92,112, 74,150, 104,196, 92,250, 118,282, 0,292},61)
  cliff(img,{460,26, 412,40, 376,84, 392,128, 362,170, 388,210, 370,270, 396,288, 460,284},67)
  part(img,function(l) beam(l,56,166,96,158,5,WOOD) beam(l,368,152,414,158,5,WOOD) end)
  growth(img,{{28,56,28,12,LEAF},{60,72,18,9,VINE},{436,34,30,14,LEAF},{398,50,18,10,VINE},{80,200,12,8},{384,214,14,8}},71)
  vine(img,54,80,120,14) vine(img,82,118,70,5) vine(img,398,74,140,21) vine(img,424,56,90,3) vine(img,148,206,44,8) vine(img,318,206,54,18)
  patch(img,110,180,26,14,VINE,7) patch(img,330,160,24,18,RUST,5)
  survivor(img,30,52)
  -- wet rock at the water line and the shadowed water under the hull
  sink(img,function(x) return (x<130 or x>345) and 266 or 999 end,57)
  waves(img,0,268,126,3) waves(img,350,266,108,5) waves(img,150,276,160,8) waves(img,226,268,64,1) waves(img,120,290,220,11)
end
-- 5 skeleton: ribs and keel, one room still whole in the middle
ships[5]=function(img)
  local function ribs(l,front)
    for i=0,11 do
      local x=44+i*33
      if not (x>160 and x<290 and not front) then
      local hgt=front and (44+hash(i,1,5)*40) or (84+hash(i,2,5)*56)
      if x>150 and x<300 and front then hgt=hgt*0.45 end
      local by=front and 232 or 208
      local lean=(x-230)*0.22
      local px,py=x,by
      for k=1,14 do
        local t=k/14
        local nx=x+lean*math.sin(t*1.57)+ (front and 0 or 0)
        local ny=by-hgt*t + (front and 10*(1-t)^3 or 0)
        line(l,px,py,nx,ny,OLDW[3],t>0.75 and 5 or 7) line(l,px,py,nx,ny,OLDW[5],2) line(l,px+1,py,nx+1,ny,OLDW[4],1)
        px,py=nx,ny
      end
      rect(l,math.floor(px)-1,math.floor(py)-2,5,3,OLDW[6])
      end
    end
  end
  part(img,function(l) planks(l,{36,210, 110,192, 350,192, 432,206, 380,236, 100,238},function() return 196 end,OLDW,3,35,7,2) end)
  part(img,function(l) ribs(l,false) end)
  part(img,function(l) beam(l,30,214,436,212,9,OLDW) beam(l,426,214,452,128,8,OLDW) beam(l,36,214,8,146,8,OLDW) end)
  -- the whole room
  part(img,function(l)
    planks(l,{164,122, 298,118, 302,212, 166,216},function() return 120 end,WOOD,3,37,8)
    planks(l,{154,86, 172,76, 290,72, 310,92, 302,122, 164,126},function() return 74 end,OLDW,4,39,6,1)
    line(l,164,126,302,122,WOOD[6],5) line(l,164,131,302,127,WOOD[1],2)
    rect(l,214,152,34,62,WOOD[1]) rect(l,218,156,26,58,DARK) rect(l,218,156,9,58,WOOD[2]) rect(l,219,157,1,56,WOOD[4]) P(l,224,186,FIRE[4])
    window(l,180,150,true) window(l,266,147,false)
    line(l,166,130,168,214,WOOD[5],4) line(l,298,126,302,210,WOOD[2],4)
    lantern(l,254,152)
  end)
  part(img,function(l) mast(l,112,214,90,44,9) beam(l,62,74,122,68,5,WOOD) sail(l,64,78,118,73,24,16) end)
  part(img,function(l) ribs(l,true) end)
  part(img,function(l) beam(l,296,230,430,276,8,OLDW) beam(l,60,262,120,248,6,OLDW) end)
  growth(img,{{60,206,18,9},{330,226,22,9},{170,82,18,8,VINE},{402,218,16,8}},81)
  patch(img,200,200,22,14,VINE,17) patch(img,290,96,20,12,VINE,19) patch(img,130,224,30,10,RUST,4) vine(img,304,94,70,9) vine(img,158,90,50,4) vine(img,108,60,40,6)
  survivor(img,330,212)
  sink(img,function(x) return 236+math.sin(x/33)*3 end,66)
  waves(img,20,236,120,2) waves(img,150,232,160,6) waves(img,330,240,110,9) waves(img,50,272,90,4) waves(img,280,284,160,12)
end
-- 6 overgrown by coral and mangrove, lanterns still on the stern
ships[6]=function(img)
  part(img,function(l)
    local function s(x) return 160-((x-200)/22)^2*-0.35 end
    planks(l,{28,148, 90,160, 300,156, 318,112, 424,100, 436,190, 392,238, 250,250, 120,232, 60,196},s,WOOD,3,43,7,1)
    planks(l,{28,148, 96,126, 300,128, 318,156, 90,160},function() return 128 end,OLDW,4,45,6)
    planks(l,{318,112, 334,88, 420,78, 424,100},function() return 82 end,OLDW,5,47,6)
    line(l,28,148,90,160,WOOD[6],5) line(l,90,160,300,156,WOOD[6],5) line(l,318,112,424,100,WOOD[6],5) line(l,318,117,424,105,WOOD[2],2)
    window(l,334,132,true) window(l,362,129,true) window(l,390,126,false)
    for x=104,272,42 do port(l,x,180,x%84==20) end
    rail(l,330,80,416,70,13) rail(l,100,120,290,122,15)
    rect(l,180,132,48,20,WOOD[1]) rect(l,184,135,40,15,DARK)
  end)
  part(img,function(l) lantern(l,312,86) lantern(l,428,74) lantern(l,368,152) mast(l,206,140,224,24,9) beam(l,166,56,276,66,5,WOOD) sail(l,170,60,270,69,30,19) rope(l,224,24,34,146,10) rope(l,224,24,420,80,12) end)
  -- mangrove roots gripping the hull
  part(img,function(l)
    local function root(x0,y0,x1,y1,w) local px,py=x0,y0 for k=1,12 do local t=k/12
      local x=x0+(x1-x0)*t local y=y0+(y1-y0)*t*t - math.sin(t*3.14)*18
      line(l,px,py,x,y,WOOD[2],w) line(l,px,py,x,y,WOOD[4],math.max(1,w-4)) px,py=x,y end end
    root(70,120,18,256,7) root(72,120,52,262,6) root(74,122,116,258,7) root(70,130,150,224,5)
    root(408,96,452,258,8) root(404,100,378,264,6) root(410,98,316,246,6)
    line(l,66,124,58,70,WOOD[3],9) line(l,66,124,58,70,WOOD[5],2)
  end)
  local function crown(cx,cy,s) for i,p in ipairs({{-26,10,26,16},{24,12,26,15},{0,-8,34,20},{-12,6,26,18},{18,-2,24,16}}) do
      clump(img,cx+p[1]*s,cy+p[2]*s,p[3]*s,p[4]*s,BLEAF,s*100+i*13+cx) end
    clump(img,cx-8,cy-12*s,20*s,12*s,LEAF,cx+3) end
  crown(56,62,1.15) crown(426,56,0.8)
  growth(img,{{130,166,30,10},{276,238,24,9,LEAF},{316,108,16,8},{96,206,20,12,LEAF},{404,208,22,14}},91)
  vine(img,160,160,60,7) vine(img,240,158,44,11) vine(img,338,104,30,13) vine(img,270,66,56,3) vine(img,40,90,90,5) vine(img,436,70,120,9)
  patch(img,200,214,44,16,VINE,23) patch(img,388,172,22,26,RUST,9)
  for i,c in ipairs({{150,234,13,RED},{174,240,10,RUST},{332,236,14,RED},{352,246,9,CREAM},{218,242,10,RUST},{40,238,9,RED}}) do
    part(img,function(l) coral(l,c[1],c[2],c[3],c[4],i*3) end) end
  survivor(img,252,152)
  sink(img,function(x) return 232+math.sin(x/29)*3 end,77)
  waves(img,6,232,140,5) waves(img,180,230,120,8) waves(img,330,234,126,3) waves(img,90,266,110,6) waves(img,260,272,150,10)
end

local names={}
for i=1,6 do local img=new(W,H) ships[i](img) save(img,"ship_"..i) names[i]="ship_"..i end
sheet(names,2,1,"3f8088",DIR.."_sheet_ship.png")
