-- Batch 2, Palm Coast. Run: aseprite.exe -b --script draw.lua
local DIR = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
if DIR == "" then DIR = "." end
local L = dofile(app.fs.joinPath(DIR, "..", "flora_lib.lua"))
local R = L.ramp
local LEAF  = R"1f4230 2f5f2c 4a7f32 709552 8aab60"
local DEEP  = R"1a3830 24482c 2f5f2c 4a7f32 709552"
local WHITE = R"8fa39a cbd0c2 f4eeda"
local RED   = R"3e1e22 5e2a2a 873a30 a95238"
local YEL   = R"a8862c d9a62a ffd56c fff0b0"
local WOOD  = R"3a2a1e 5d4a36 7a6a54 9a8c74 b8ac94"
local BROWN = R"3a2416 5d3f29 8a623c b48854"
local VIOL  = R"4a3a6e 7a5aa8 a586cf c8b0e4"
local SHELL = R"5d3f29 8a623c b48854 d9c8a0 f0e6c8"
local PURP  = R"3c2450 6a3a7e 955aa8"
local TURT  = R"20302a 33483a 4c6648 6e8a5c"
local SAND  = R"8a744c a89064 c7ae7c d9c48f e8d8a8"
local function save(c,n,o) L.save(c, DIR, n, o) end
local set, line = L.set, L.line

local function curve(c, x0,y0, cx,cy, x1,y1, ramp, lv, thick)
  for i=0,30 do local t=i/30
    local x = (1-t)^2*x0 + 2*(1-t)*t*cx + t*t*x1
    local y = (1-t)^2*y0 + 2*(1-t)*t*cy + t*t*y1
    set(c,x,y,ramp,lv)
    if thick and t<thick then set(c,x,y+1,ramp,lv-1) end
  end
end
-- one round leaf: light upper left, its own dark lower rim so leaves stay apart
local function leaf(c, cx, cy, rx, ry, ramp, lv)
  for y=math.floor(cy-ry), math.ceil(cy+ry) do for x=math.floor(cx-rx), math.ceil(cx+rx) do
    local u, v = (x-cx)/(rx+0.3), (y-cy)/(ry+0.3)
    if u*u+v*v <= 1 then
      local t = lv
      if v > 0.45 or u > 0.7 then t = lv-1 elseif u+v < -0.6 then t = lv+1 end
      set(c,x,y,ramp,t)
    end
  end end
end
local function put(c, x0, y0, rows, map)
  for y,r in ipairs(rows) do for x=1,#r do
    local m = map[r:sub(x,x)]
    if m then set(c, x0+x-1, y0+y-1, m[1], m[2]) end
  end end
end

----------------------------------------------------------------- spider lily
local LILY = { w={WHITE,3}, s={WHITE,2}, y={YEL,3} }
local function star(c,x,y)   -- thin arms round a small cup
  put(c, x-2, y-2, {"w...w",".s.s.","swyws",".s.s.","w...s"}, LILY)
end
local function star_s(c,x,y) put(c, x-1, y-1, {"w.w",".y.","s.s"}, LILY) end
local function lilyA(w,h,size)
  local c = L.new(w,h); local m, b = w//2, h-2
  local reach = w//2 - 1
  local leaves = {{-1,0.55,4},{1,0.6,3},{-0.7,0.15,3},{0.75,0.2,2},{-0.35,0.0,4},{0.3,0.05,3}}
  for _,f in ipairs(leaves) do
    local ex = m + f[1]*reach
    local ey = math.floor(h*(0.3 + f[2]*0.6))
    curve(c, m,b, m+f[1]*reach*0.45, ey-h*0.35, ex, ey, LEAF, f[3], 0.6)
  end
  L.shade(c)
  if size==1 then
    line(c,m-4,b-3,m-5,4,LEAF,3); line(c,m,b-3,m+1,3,LEAF,3); line(c,m+4,b-3,m+6,6,LEAF,3)
    star(c,m-5,3); star(c,m+1,2); star(c,m+6,5)
  elseif size==2 then
    line(c,m-2,b-3,m-3,4,LEAF,3); line(c,m+2,b-3,m+3,3,LEAF,3)
    star(c,m-3,3); star(c,m+3,2)
  else
    line(c,m,b-2,m,3,LEAF,3); star(c,m,2)
  end
  return c
end
local function lilyB()  -- two tall firework blooms over a few broad blades
  local c = L.new(22,13); local m, b = 11, 11
  curve(c,m,b, 3,3, 0,9, LEAF,4,0.8); curve(c,m,b, 19,3, 21,9, LEAF,3,0.8)
  curve(c,m,b, 6,6, 3,12, LEAF,3,0.8); curve(c,m,b, 16,6, 18,12, LEAF,2,0.8)
  L.shade(c)
  line(c,m,b,8,4,LEAF,3); line(c,m+1,b,15,6,LEAF,2)
  local big = {"w..w..w",".w.s.w.","..sws..","wsw.wsw","..sys..",".s...s."}
  put(c,4,0,big,LILY); put(c,12,3,{"w..w..w",".s.w.s.","..wyw..","sw...ws"},LILY)
  return c
end
local function lilyC()  -- curl lily: corkscrew leaves lying on the sand, one big bloom
  local c = L.new(22,13); local m = 11
  local function curl(dx, len, rad, ramp, lv, y)
    local x = m
    for i=1,len do x = m + dx*i; set(c,x,y,ramp,lv); set(c,x,y+1,ramp,lv-1) end
    for a=0,300,20 do local r = math.rad(a)
      set(c, x + dx*(math.sin(r)*rad), y-rad+math.cos(r)*rad, ramp, lv + (a>180 and 1 or 0)) end
  end
  curl(-1,6,2.5,LEAF,3,10); curl(1,6,2.5,LEAF,2,10); curl(-1,3,2,LEAF,4,8); curl(1,3,2,LEAF,3,7)
  curve(c,m,11, m-4,5, m-6,3, LEAF,4); curve(c,m,11, m+4,5, m+7,4, LEAF,3)
  L.shade(c)
  line(c,m,10,m,4,LEAF,3)
  put(c,m-4,0,{"..w...w..","...s.s...","w..wyw..w",".sswywss.","...s.s...","..s...s.."},LILY)
  return c
end

----------------------------------------------------------------- sea grape
local BEACH = app.fs.joinPath(DIR, "..", "..", "4-plants-rivers-and-lake", "beach_5.png")
-- A: the gallery picture, pasted side by side and on top of itself. No pixel is rescaled.
local function grapeA(w,h,size)
  local src = Image{fromFile=BEACH}
  local function clump(x0,x1)
    local pts = {}
    for y=0,src.height-1 do for x=x0,x1-1 do
      local v = src:getPixel(x,y); if app.pixelColor.rgbaA(v) == 255 then pts[#pts+1] = {x-x0,y,v} end
    end end
    local mx, my = 999, 999
    for _,p in ipairs(pts) do mx=math.min(mx,p[1]); my=math.min(my,p[2]) end
    local cw, ch = 0, 0
    for _,p in ipairs(pts) do p[1]=p[1]-mx; p[2]=p[2]-my; cw=math.max(cw,p[1]+1); ch=math.max(ch,p[2]+1) end
    return {p=pts,w=cw,h=ch}
  end
  local runs, x0 = {}, nil
  for x=0,src.width do
    local full = false
    if x<src.width then for y=0,src.height-1 do if app.pixelColor.rgbaA(src:getPixel(x,y))==255 then full=true end end end
    if full and not x0 then x0=x elseif not full and x0 then if x-x0>4 then runs[#runs+1]={x0,x} end; x0=nil end
  end
  local a, b, s = clump(table.unpack(runs[1])), clump(table.unpack(runs[2])), clump(table.unpack(runs[3]))
  local places
  if size==1 then places = {{b,w//2-b.w//2,0},{a,0,h-a.h},{b,w-b.w,h-b.h}}
  elseif size==2 then places = {{a,0,h-a.h}}
  else places = {{s,0,h-s.h}} end
  print("clumps", a.w, a.h, b.w, b.h, s.w, s.h)
  local img = Image(w,h,ColorMode.RGB)
  local lo, hi = w, 0
  for _,pl in ipairs(places) do for _,p in ipairs(pl[1].p) do
    local x = pl[2]+p[1]; if x<w and pl[3]+p[2]<h then lo=math.min(lo,x); hi=math.max(hi,x) end
  end end
  for x=lo,hi do img:drawPixel(x,h-1,L.SHADOW); if x>lo+1 and x<hi-1 then img:drawPixel(x,h-2,L.SHADOW) end end
  for _,pl in ipairs(places) do for _,p in ipairs(pl[1].p) do
    local x,y = pl[2]+p[1], pl[3]+p[2]; if x<w and y<h then img:drawPixel(x,y,p[3]) end
  end end
  local sp = Sprite(w,h,ColorMode.RGB); sp.cels[1].image = img
  local n = "sea_grape_" .. (size==1 and "a" or tostring(size))
  sp:saveCopyAs(DIR.."\\"..n..".aseprite"); sp:saveCopyAs(DIR.."\\"..n..".png")
  sp:close()
end
local function plate(c,x,y,ramp,lv,vein)
  leaf(c,x,y,3,2,ramp,lv)
  if vein then set(c,x-1,y,RED,3); set(c,x,y,RED,3); set(c,x+1,y,RED,2) end
end
local function grapeB()  -- big flat plates stacked high, red veins, two whole red leaves
  local c = L.new(30,13)
  line(c,14,11,9,5,WOOD,2); line(c,15,11,21,5,WOOD,2)
  plate(c,9,3,LEAF,3,true); plate(c,20,2,LEAF,3); plate(c,15,4,LEAF,2,true)
  plate(c,4,6,LEAF,3); plate(c,25,6,LEAF,2,true); plate(c,11,7,LEAF,4,true); plate(c,19,7,LEAF,4,true)
  leaf(c,3,11,3,1,RED,2); plate(c,15,9,LEAF,3,true); plate(c,8,10,LEAF,3); plate(c,23,10,LEAF,3,true)
  return c
end
local function grapeB_small(size)
  local c = L.new(size==2 and 21 or 13, size==2 and 10 or 7)
  if size==2 then
    plate(c,7,2,LEAF,3,true); plate(c,14,2,LEAF,3); plate(c,3,5,LEAF,4); plate(c,11,4,LEAF,4,true)
    plate(c,17,5,LEAF,2,true); plate(c,6,7,LEAF,3,true); plate(c,13,7,LEAF,3,true)
  else
    plate(c,6,2,LEAF,3,true); plate(c,3,4,LEAF,4); plate(c,9,4,LEAF,2,true)
  end
  return c
end
local function grapeC()  -- leaning parasol: one bent trunk, leaves all blown to one side
  local c = L.new(30,13)
  curve(c,5,11, 4,4, 17,4, WOOD,3); curve(c,6,11, 6,6, 17,5, WOOD,2); curve(c,11,5, 14,1, 20,2, WOOD,3)
  set(c,3,11,WOOD,2); set(c,4,11,WOOD,3); set(c,7,11,WOOD,2); set(c,8,11,WOOD,1)
  plate(c,13,2,LEAF,3,true); plate(c,19,1,LEAF,4); plate(c,24,3,LEAF,3,true); plate(c,17,4,LEAF,4,true)
  plate(c,22,6,LEAF,3); plate(c,27,5,RED,3); plate(c,26,8,LEAF,3,true)
  plate(c,21,11,RED,2)
  return c
end

----------------------------------------------------------------- beach sunflower
local function daisy(c,x,y) set(c,x,y-1,YEL,3); set(c,x-1,y,YEL,3); set(c,x+1,y,YEL,2); set(c,x,y+1,YEL,2); set(c,x,y,BROWN,2) end
local function sunA(w,h,size)
  local c = L.new(w,h)
  local lv = {3,2,3,2}
  local pos = size==1 and {{3,5},{8,4},{13,3},{18,4},{22,5},{6,6},{11,6},{16,6},{20,6},{10,4},{16,4}}
           or size==2 and {{3,4},{7,3},{11,3},{14,4},{5,5},{10,5},{13,5}} or {{3,3},{5,4},{3,4}}
  for i,p in ipairs(pos) do leaf(c,p[1],p[2],2,1,DEEP,lv[i%4+1]+1) end
  local fl = size==1 and {{4,3},{10,2},{16,2},{22,4},{13,5},{19,5}} or size==2 and {{3,3},{9,2},{14,3}} or {{4,2}}
  for _,p in ipairs(fl) do daisy(c,p[1],p[2]) end
  return c
end
local function sunB()  -- sun followers: bigger heads on stalks, all facing one way
  local c = L.new(26,8)
  for _,x in ipairs({2,7,12,17,22}) do leaf(c,x,6,2,1,DEEP,3); leaf(c,x+2,5,1,1,DEEP,4) end
  for _,p in ipairs({{4,2},{13,1},{21,2}}) do
    line(c,p[1]+1,6,p[1],p[2]+1,DEEP,4)
    put(c,p[1]-2,p[2]-1,{".yyy.","yybby",".yby.","..z.."},{y={YEL,3},z={YEL,2},b={BROWN,2}})
  end
  return c
end
local function sunC()  -- sun wheel: runners from one middle, coin leaves, a flower at each tip
  local c = L.new(26,8); local m = 13
  for _,e in ipairs({{2,2},{1,6},{8,1},{19,1},{24,3},{23,6}}) do
    curve(c,m,4, (m+e[1])/2,4, e[1],e[2], DEEP,4)
    for _,t in ipairs({0.35,0.65}) do
      leaf(c, math.floor(m+(e[1]-m)*t), math.floor(4+(e[2]-4)*t)+1, 1,0.6, LEAF,3) end
  end
  leaf(c,m,4,3,2,DEEP,3)
  for _,e in ipairs({{2,2},{8,1},{19,1},{24,3},{1,6},{23,6}}) do daisy(c,e[1],e[2]) end
  return c
end

----------------------------------------------------------------- beach vine (runs left to right, to the sea; joins at y = h-4)
local PLANTS = app.fs.joinPath(DIR, "..", "..", "..", ".claude", "worktrees", "palm-fix", "art", "plants")
local function trumpet(c,x,y) set(c,x-1,y-1,VIOL,3); set(c,x,y-1,VIOL,4); set(c,x+1,y-1,VIOL,3); set(c,x,y,VIOL,2) end
local function twolobe(c,x,y,ramp,lv)  -- round leaf with a notch at the tip
  put(c,x-2,y-2,{"aa.aa","aaaab",".abb."},{a={ramp,lv},b={ramp,lv-1}})
  set(c,x,y-1,ramp,lv-1); set(c,x-2,y-2,ramp,lv+1)
end
local function vine(c, w, h)
  local y0 = h-4
  local prev = y0
  for x=0,w-1 do
    local y = y0 + math.floor(math.sin(x/(w-1)*math.pi*2)*1.6 + 0.5)
    set(c,x,y,DEEP,3); if y~=prev then set(c,x,prev,DEEP,3) end
    prev = y
  end
end
local function vineA(w,h)  -- gallery / game runners, joined end to end without rescaling
  local img = Image(w,h,ColorMode.RGB)
  local a, b = Image{fromFile=app.fs.joinPath(PLANTS,"beach_vine_1.png")}, Image{fromFile=app.fs.joinPath(PLANTS,"beach_vine_2.png")}
  img:drawImage(a, Point(0, h-a.height))
  img:drawImage(b, Point(w-b.width, h-b.height))
  local sp = Sprite(w,h,ColorMode.RGB); sp.cels[1].image = img
  local n = w==40 and "beach_vine_a" or "beach_vine_a30"
  sp:saveCopyAs(DIR.."\\"..n..".aseprite"); sp:saveCopyAs(DIR.."\\"..n..".png"); sp:close()
end
local function vineB(w,h)
  local c = L.new(w,h); local y0 = h-4
  vine(c,w,h)
  local step = 4
  local i = 0
  for x=3,w-3,step do i=i+1
    local up = i%2==1
    local y = y0 + math.floor(math.sin(x/(w-1)*math.pi*2)*1.6+0.5) + (up and -2 or 3)
    twolobe(c,x,y,LEAF, up and 4 or 3)
  end
  trumpet(c,9,y0+2); trumpet(c,w-10,y0-3); if w>35 then trumpet(c,21,y0-3) end
  return c
end
local function vineC()  -- sea bean: tendrils curling up and long brown pods
  local c = L.new(40,10)
  vine(c,40,10)
  for _,x in ipairs({5,17,29}) do
    put(c,x,1,{".aa.","a..a","a.a.","a...",".a.."},{a={DEEP,4}})
    leaf(c,x+5,4,2,1,LEAF,3); leaf(c,x+2,8,2,1,LEAF,4)
  end
  for _,x in ipairs({11,24,35}) do put(c,x,6,{"bb...","cbbb.","..ccb"},{b={BROWN,3},c={BROWN,2}}) end
  return c
end

----------------------------------------------------------------- hermit crab (FINE)
local CRAB = { a={SHELL,5}, c={SHELL,4}, b={SHELL,3}, d={SHELL,2}, p={PURP,2}, P={PURP,3}, l={RED,2}, e={DEEP,1}, g={LEAF,4}, h={LEAF,3}, f={WHITE,3} }
local function crab(name, rows) local c = L.new(10,8); put(c,0,0,rows,CRAB); save(c,name,{noshadow=true}) end
crab("hermit_crab_a", {"...aac....",".aacbbcc..",".acbddbcc.","dccbcabdc.","dcbcbbdce.",".dbbddcPPP","..dddddpp.","..l.l.l.l."})
crab("hermit_crab_b", {"a.........",".ac.......",".dbac.....","..dbaac...","..dcbbbae.",".acdbbbcPP","..ddcccpp.","..l.l.l.l."})
crab("hermit_crab_c", {"....g.g...","....hgh...","...aahcc..",".acbddbcc.","acbcabbde.",".dbbddcPPP","..dddddpp.","..l.l.l.l."})
crab("hermit_crab_sit", {"...aac....",".aacbbcc..",".acbddbcc.","dccbcabdc.","dcbcbbdce.",".dbbddcPPP","..dddddpp.","..l.l.l.l."})
crab("hermit_crab_hide", {"..........","...aac....",".aacbbcc..",".acbddbcc.","dccbcabdc.","dcbcbbdcc.",".dbbddcpP.","..ddccd..."})
local body = {"...aac....",".aacbbcc..",".acbddbcc.","dccbcabdc.","dcbcbbdce.",".dbbddcPPP","..dddddpp."}
for i,legs in ipairs({"..l.l.l.l.",".l.l..l..l",".l...l.l..","..ll...ll."}) do
  local rows = {table.unpack(body)}
  rows[8] = legs
  crab("hermit_crab_walk_"..i, rows)
end

----------------------------------------------------------------- wild card: turtle hatchlings
local function hatch(c,x,y)  -- head to the right, toward the sea
  put(c,x,y,{"f.f..",".sSh.",".sshh","f.f.."},{f={TURT,3},s={TURT,2},S={TURT,4},h={TURT,3}})
end
local function nest(c,x,y)
  leaf(c,x,y,7,3,SAND,3); leaf(c,x,y,4,2,SAND,2)
  put(c,x-2,y-1,{".ww..","wwssw"},{w={WHITE,3},s={WHITE,2}})
end
do
  local c = L.new(48,16)
  nest(c,8,9)
  for _,p in ipairs({{17,6},{24,9},{32,5},{41,8}}) do
    for x=p[1]-5,p[1]-1,2 do set(c,x,p[2],SAND,2); set(c,x+1,p[2]+3,SAND,2) end
    hatch(c,p[1],p[2])
  end
  hatch(c,6,5)
  save(c,"wild_turtles",{noshadow=true})
end

-- save everything else
for size,d in ipairs({{22,13},{15,11},{9,9}}) do save(lilyA(d[1],d[2],size), "spider_lily_"..size) end
save(lilyA(22,13,1),"spider_lily_a"); save(lilyB(),"spider_lily_b"); save(lilyC(),"spider_lily_c")
grapeA(34,15,1)
save(grapeB(),"sea_grape_b"); save(grapeB(),"sea_grape_1"); save(grapeB_small(2),"sea_grape_2"); save(grapeB_small(3),"sea_grape_3"); save(grapeC(),"sea_grape_c")
for size,d in ipairs({{26,8},{18,7},{9,6}}) do save(sunA(d[1],d[2],size), "beach_sunflower_"..size) end
save(sunA(26,8,1),"beach_sunflower_a"); save(sunB(),"beach_sunflower_b"); save(sunC(),"beach_sunflower_c")
vineA(40,10); save(vineB(40,10),"beach_vine_b",{noshadow=true}); save(vineC(),"beach_vine_c",{noshadow=true})
save(vineB(40,10),"beach_vine_3",{noshadow=true}); save(vineB(30,9),"beach_vine_4",{noshadow=true})
