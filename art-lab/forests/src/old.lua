-- Old Forest pieces (photos: Heliconia latispatha). aseprite.exe -b --script src/old.lua
local HERE = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE,"..","..","flora","flora_lib.lua"))
local DIR = app.fs.joinPath(HERE,"..","old")
local R = L.ramp
local LEAF = R"234a30 2f5f2c 4a7f32 709552 93b062"
local DEEP = R"24452e 335a34 47743b 5f8c49 7ea55c"
local STEM = R"3a5a2c 567a38 7a9a4a"
local FIRE = R"8a3a32 a95238 d26f50 eb9638 f4bd5a"
local MOULD = R"44573a 4d5838 585839 64593a 73633f"
local seed = 11
local function rnd() seed = (seed*1103515245+12345) % 2147483648; return seed/2147483648 end
-- one paddle leaf: a = direction in degrees, bends down with its length, light half above the rib
local function paddle(c, x0,y0, a, len, wide, ramp, base, droop)
  local t = math.rad(a); local ux,uy = math.cos(t), -math.sin(t)
  local pts = {}
  for i=0,len*2 do local k=i/(len*2)
    pts[#pts+1] = {x0+ux*len*k, y0+uy*len*k+(droop or 0)*k*k, k} end
  for pass=1,2 do for _,p in ipairs(pts) do
    local w = wide*math.sin(math.pi*math.min(1,p[3]^.8))
    for o=-w,w,.5 do
      local x,y = p[1]-uy*o*1.0, p[2]+ux*o*.9
      if pass==1 then L.set(c,x,y+1,ramp,1)
      else
        local up = (uy*-o - 0)*-.7 + ux*o     -- toward the light = upper left
        L.set(c,x,y,ramp, base + ((up<0) and 1 or 0)) end
    end end end
  for _,p in ipairs(pts) do if p[3]<.92 then L.set(c,p[1],p[2],ramp,math.min(#ramp,base+2)) end end
end
-- the flower: a zigzag stalk of pointed boats, red at the foot and yellow at the tip
local function flower(c, x, y, n)
  L.line(c,x,y,x,y-n*3-1,STEM,2)
  for i=0,n-1 do
    local s = i%2==0 and -1 or 1; local yy=y-3-i*3; local len = 4 - (i>=n-1 and 2 or i>=n-2 and 1 or 0)
    for j=0,len do L.set(c,x+s*j,yy-j*.6,FIRE, j==len and 5 or j==0 and 2 or 4-(s>0 and 1 or 0)) ; if j<len then L.set(c,x+s*j,yy+1-j*.6,FIRE,s<0 and 3 or 2) end end
  end
  L.set(c,x,y-n*3-1,FIRE,4); L.set(c,x,y-n*3-2,FIRE,5)
end
local function save(c,n,o) L.save(c,DIR,n,o) end
do local c=L.new(46,42) local g=39
  paddle(c,20,g,112,30,3.4,DEEP,2,3); paddle(c,26,g,62,31,3.6,DEEP,2,6)
  paddle(c,18,g,138,25,3.4,LEAF,2,8); paddle(c,28,g,38,22,3.2,LEAF,2,8)
  paddle(c,23,g,92,33,3.8,LEAF,2,1)
  flower(c,14,g-6,5); flower(c,32,g-3,6); flower(c,23,g-1,4)
  paddle(c,18,g,160,14,2.6,LEAF,3,5); paddle(c,28,g,22,14,2.6,LEAF,2,4)
  save(c,"heliconia_big_1") end
do local c=L.new(36,33) local g=30
  paddle(c,20,g,70,25,3.2,DEEP,2,3); paddle(c,14,g,128,22,3.2,LEAF,2,7); paddle(c,18,g,98,26,3.4,LEAF,2,1)
  flower(c,11,g-3,4); flower(c,26,g-2,5)
  paddle(c,21,g,30,14,2.6,LEAF,2,4); paddle(c,14,g,158,11,2.2,LEAF,3,4)
  save(c,"heliconia_big_2") end
do local c=L.new(26,22) local g=19
  paddle(c,14,g,64,15,2.6,DEEP,2,2); paddle(c,11,g,124,14,2.6,LEAF,2,3); paddle(c,13,g,94,16,2.6,LEAF,3,0)
  flower(c,18,g,3)
  save(c,"heliconia_big_3") end
-- low shade leaves: a rosette lying near the ground, 9 high at most
local function low(w,h,list,name) local c=L.new(w,h)
  for _,f in ipairs(list) do paddle(c,f[1],h-2,f[2],f[3],f[4],f[5] or DEEP,f[6] or 2,f[7] or 2) end save(c,name) end
low(26,11,{{12,95,7,2,DEEP,2,0},{12,135,10,2,DEEP,3,3},{14,48,10,2,DEEP,2,3},{11,165,10,1.8,DEEP,3,2},{15,15,10,1.8,DEEP,2,2}},"shade_leaf_1")
low(20,10,{{9,110,7,1.9,DEEP,2,0},{11,60,7,1.9,DEEP,2,1},{9,155,8,1.7,DEEP,3,2},{11,22,8,1.7,DEEP,2,2}},"shade_leaf_2")
low(14,8,{{7,95,5,1.5,DEEP,3,0},{6,150,5,1.4,DEEP,3,1},{8,30,5,1.4,DEEP,2,1}},"shade_leaf_3")
-- leaf mould: small fallen leaves, thick in the middle and loose at the rim, no shadow
local function mould(w,h,n,name) local c=L.new(w,h)
  for i=1,n do local a,q=rnd()*6.28,rnd()^.62
    local x,y=w/2+math.cos(a)*q*(w/2-3),h/2+math.sin(a)*q*(h/2-2)
    local lv=1+math.floor(rnd()*4*(1-q*.35)); L.set(c,x,y,MOULD,lv); L.set(c,x+1,y,MOULD,lv); if rnd()<.5 then L.set(c,x+(rnd()<.5 and 2 or 0),y+(rnd()<.5 and 1 or 0),MOULD,math.max(1,lv-1)) end end
  save(c,name,{noshadow=true}) end
mould(84,40,1100,"mould_1") mould(60,30,600,"mould_2") mould(40,20,260,"mould_3")
