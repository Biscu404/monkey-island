-- Batch 1, The Pines. Run: aseprite.exe -b --script draw.lua
local DIR = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
if DIR == "" then DIR = "." end
local L = dofile(app.fs.joinPath(DIR, "..", "flora_lib.lua"))
local R = L.ramp
local FOL = R"1f4542 2a574e 37685a 487a66 5c8c72"
local COP = R"5c2f22 803f22 a2592a b48854"
local TAN = R"5c2f22 7a5a3a 9a7a4c b48854 cda86c"
local PINK = R"6e3a66 a5588c cf86b0 e8b4d0"
local SILV = R"2a574e 487a66 6c9a86 8fb6a0"
local PALE = R"6c7f70 9aab9c c4cfc0 e4e8da"
local WOOD = R"2e1f16 453120 5d3f29 8a623c b48854"
local OLIV = R"2a3320 4a5a2c 6a7a34 8c9444"
local YEL = R"a5761c d9a62a ffd56c fff0b0"
local DARK = R"2a2430 3c3844"
local BLUE = R"1f3048 34506e 4c7090 7096b0"
local function save(c,n,o) L.save(c, DIR, n, o) end

----------------------------------------------------------------- bracken
-- one flat table of a frond, running from x0 outwards, serrated
local function frond(c, x0, y, len, dir, ramp, lv, thick, droop)
  for i=0,len-1 do
    local t = i/len
    local x = x0 + dir*i
    local yy = y + math.floor(droop*t*t + 0.5)
    local th = math.max(1, math.floor(thick*(1-t)+0.9))
    local top = yy - math.floor(th/2)
    for k=0,th-1 do L.set(c, x, top+k, ramp, k==0 and lv+1 or lv) end
    if i%2==1 and i<len-1 then L.set(c, x, top+th, ramp, lv-1) end
    if i%4==1 and th>2 then L.set(c, x, top-1, ramp, lv+1) end
    if i>1 and th>2 then L.set(c, x, yy, ramp, lv-1) end   -- midrib
  end
end
local function stem(c, x0, y0, x1, y1) L.line(c, x0, y0, x1, y1, COP, 1) end
local function ground(c, xs)
  for _,x in ipairs(xs) do L.set(c, x, c.h-1, FOL, 2) end
end

local function brackenA(w, h, size)
  local c = L.new(w, h); local m, b = w//2, h-2
  if size==1 then
    stem(c,m,b,m-3,4); stem(c,m,b,m+4,6); stem(c,m,b,m-6,8); stem(c,m,b,m+1,9)
    frond(c,m-3,3,10,-1,FOL,3,3,2); frond(c,m-3,3,8,1,FOL,3,3,1)
    frond(c,m+4,5,9,1,COP,3,3,2);  frond(c,m+4,5,5,-1,COP,2,2,0)
    frond(c,m-6,8,7,-1,FOL,2,3,2); frond(c,m-6,8,7,1,FOL,3,2,0)
    frond(c,m+1,10,11,1,FOL,2,3,1); frond(c,m+1,10,4,-1,FOL,2,2,1)
  elseif size==2 then
    stem(c,m,b,m-2,3); stem(c,m,b,m+3,6)
    frond(c,m-2,3,7,-1,FOL,3,3,2); frond(c,m-2,3,6,1,FOL,3,2,1)
    frond(c,m+3,6,6,1,COP,3,2,2); frond(c,m+2,6,6,-1,FOL,2,2,1)
  else
    stem(c,m,b,m-1,2); stem(c,m,b,m+2,4)
    frond(c,m-1,2,5,-1,FOL,3,2,1); frond(c,m-1,2,4,1,FOL,3,2,1); frond(c,m+1,5,4,1,COP,3,2,1)
  end
  L.shade(c); ground(c, {m-4, m+3}); return c
end
local function brackenB()  -- two storeys, long hanging finger tips, one dead frond arching over
  local c = L.new(26,14); local m = 13
  stem(c,m,12,m-1,2); stem(c,m,12,m,7)
  frond(c,m-1,2,9,-1,FOL,3,3,5); frond(c,m-1,2,9,1,FOL,3,3,5)
  frond(c,m,8,12,-1,FOL,2,3,3); frond(c,m,8,12,1,FOL,2,3,3)
  -- dead copper frond bent across the top
  L.line(c,m,11,m+3,1,COP,2); frond(c,m+3,1,9,1,COP,3,2,8)
  L.shade(c); ground(c, {m-5, m+4}); return c
end
local function brackenC()  -- horsetail: jointed stems with whorls, copper heads
  local c = L.new(26,14)
  local stems = {{3,7},{7,3},{11,6},{14,1},{19,5},{23,8}}
  for i,s in ipairs(stems) do
    local x, top = s[1], s[2]
    for y=top,12 do L.set(c,x,y,FOL,(y%3==0) and 1 or 4) end
    local n = 0
    for y=top+2,10,3 do n=n+1
      local r = math.min(3, n+0)
      for d=1,r do
        local yy = y - (d>1 and 1 or 0)
        L.set(c,x-d,yy,FOL,d==r and 4 or 3); L.set(c,x+d,yy,FOL,d==r and 3 or 2)
      end
    end
    L.set(c,x,top-1,COP,3); L.set(c,x,top,COP,2)
    if i%2==0 then L.set(c,x,top-1,COP,4) end
  end
  ground(c,{5,9,17,21}); return c
end

----------------------------------------------------------------- fan palmetto
-- a fan: separate blunt fingers round a hub, sand showing between them
local function fan(c, hx, hy, r, a0, a1, n, ramp, lv)
  for i=0,n-1 do
    local a = math.rad(a0 + (a1-a0)*i/(n-1))
    local ex, ey = hx + math.cos(a)*r, hy - math.sin(a)*r*0.9
    local t = lv + (math.cos(a) < -0.2 and 1 or 0) - (math.cos(a) > 0.45 and 1 or 0) - i%2
    L.line(c, hx, hy, ex, ey, ramp, t)
    local sx, sy = 1, 0
    if math.abs(math.cos(a)) > 0.7 then sx, sy = 0, 1 end
    L.line(c, hx+(ex-hx)*0.65+sx, hy+(ey-hy)*0.65+sy, ex+sx, ey+sy, ramp, t)
  end
  local core = math.max(2, math.floor(r*0.4))
  for dy=-core,0 do for dx=-core,core do
    if dx*dx+dy*dy <= core*core then L.set(c, hx+dx, hy+dy, ramp, dx<0 and lv or lv-1) end
  end end
end
local function dead(c, bx, by, len)
  L.line(c,bx,by,bx-len,by+1,TAN,4); L.line(c,bx-1,by-1,bx-len+3,by-2,TAN,3)
  L.line(c,bx,by,bx+len-3,by+1,TAN,2)
end
local function palmA(w,h,size)
  local c = L.new(w,h); local m, b = w//2, h-2
  if size==1 then
    L.line(c,m,b,m,6,FOL,1); fan(c,m,6,6,0,180,8,SILV,2)
    L.line(c,m,b,m-6,9,FOL,1); fan(c,m-6,9,6,40,215,8,FOL,4)
    L.line(c,m,b,m+6,10,FOL,1); fan(c,m+6,10,6,-35,140,8,FOL,3)
    dead(c,m,b,9)
  elseif size==2 then
    L.line(c,m,b,m-3,6,FOL,1); fan(c,m-3,6,5,15,195,7,FOL,4)
    L.line(c,m,b,m+4,8,FOL,1); fan(c,m+4,8,5,-25,150,7,SILV,2); dead(c,m,b,6)
  else
    L.line(c,m,b,m,5,FOL,1); fan(c,m,5,5,0,180,7,FOL,4); dead(c,m,b,4)
  end
  L.shade(c,0); return c
end
local function palmB()  -- one great standing wheel, deep splits, a dead skirt
  local c = L.new(24,15); local m = 12
  L.line(c,m,13,m,11,TAN,2); L.line(c,m+1,13,m+1,11,TAN,1)
  fan(c,m,11,11,0,180,11,SILV,3)
  for i=-1,1,2 do L.line(c,m,12,m+i*8,13,TAN,i<0 and 4 or 2); L.line(c,m,12,m+i*5,13,TAN,i<0 and 3 or 2) end
  L.shade(c,0); return c
end
local function palmC()  -- island cycad: feather fronds round a tall brown cone
  local c = L.new(24,15); local m = 12
  local function arch(ex, ey, cy, ramp, lv)
    for i=0,24 do local t=i/24
      local x = (1-t)^2*m + 2*(1-t)*t*((m+ex)/2) + t*t*ex
      local y = (1-t)^2*12 + 2*(1-t)*t*cy + t*t*ey
      local ix = math.floor(x+0.5)
      L.set(c,x,y,ramp,lv+1)
      if ix%2==0 and i>4 and i<23 then L.set(c,x,y+1,ramp,lv); L.set(c,x,y+2,ramp,lv-1) end
    end
  end
  arch(1,9,-3,FOL,4); arch(22,9,-3,FOL,3); arch(5,3,-2,FOL,2); arch(19,3,-2,FOL,2)
  arch(3,13,6,FOL,3); arch(20,13,6,FOL,2)
  local cone = L.ascii({"..d..",".dc..",".dcb.","dcdcb",".dcb.","dcdcb",".cbb."}, {d={COP,4}, c={COP,3}, b={COP,1}})
  for k,p in pairs(cone.px) do L.set(c, m-2 + k%cone.w, 7 + k//cone.w, p.r, p.l) end
  return c
end

----------------------------------------------------------------- needle bed (flat)
local function bed(w,h,blobs,hole,seed,cones)
  local c = L.new(w,h); local rnd = seed
  local function r() rnd = (rnd*1103515245+12345) % 2147483648; return rnd/2147483648 end
  local function depth(x,y)
    local best = -9
    for _,b in ipairs(blobs) do
      local d = 1 - ((x-b[1])/b[3])^2 - ((y-b[2])/b[4])^2
      best = math.max(best,d)
    end
    if hole then local d = ((x-hole[1])/hole[3])^2 + ((y-hole[2])/hole[4])^2 - 1; best = math.min(best,d) end
    return best
  end
  for y=0,h-1 do for x=0,w-1 do
    local d = depth(x,y) + math.sin(x*0.9+seed)*0.06 + math.sin(y*1.7+x*0.3)*0.05
    if d > 0.22 then local n = math.sin(x*0.45+y*0.2+seed)+math.sin(y*0.6-x*0.15) L.set(c,x,y,COP, n>0.5 and 2 or 1)
    elseif d > 0.08 then if (x+y)%2==0 or r()<0.3 then L.set(c,x,y,COP,1) end
    elseif d > -0.06 then if (x+2*y)%5==0 then L.set(c,x,y,COP,1) end end
  end end
  -- needles: short crossed strokes, not single specks
  for i=1,math.floor(w*h/22) do
    local x,y = math.floor(r()*w), math.floor(r()*h)
    if depth(x,y) > 0.2 then
      local lv = ({1,2,3,3})[1+math.floor(r()*4)]
      local dx = r()<0.5 and 1 or -1
      L.line(c,x,y,x+2*dx,y+(r()<0.6 and 1 or 0),COP,lv)
    end
  end
  for _,k in ipairs(cones or {}) do
    local x,y = k[1],k[2]
    L.set(c,x,y,TAN,4); L.set(c,x+1,y,TAN,3); L.set(c,x,y+1,TAN,2); L.set(c,x+1,y+1,TAN,1)
    L.set(c,x+2,y+1,TAN,2); L.set(c,x+1,y+2,COP,1); L.set(c,x+2,y+2,COP,1)
  end
  return c
end

----------------------------------------------------------------- small things, hand placed
local CM = {a={TAN,5}, b={TAN,4}, c={TAN,2}, d={WOOD,2}, e={WOOD,3}, x={COP,2}}
local conesA = {
  "..ab.....",
  ".bcbc....",
  ".cbcd.ab.",
  "bcbcd.bcb",
  ".cdd.cbcbd",
  "......ddd." }
local conesB = {
  ".......ab....",
  "....ab.bcbd..",
  "...abcbcbcd..",
  "..bcbcbcbd...",
  ".e.dbdbdd..x.",
  "edc....a..xx.",
  ".d..b.....x.." }

local PM = {P={PINK,3}, p={PINK,2}, q={PINK,4}, v={PINK,1}, g={FOL,4}, h={FOL,3}, i={FOL,5}, y={YEL,3},
  W={PALE,4}, w={PALE,3}, s={PALE,2}, t={PALE,1}}
local pinkA = {
  "..qP....",
  ".PPyp...",
  "..ph.qP.",
  "...h.Pyp",
  "qP.h..h.",
  "pp.hhh..",
  "..ghh..i",
  "...gh.i.",
  "....ghg." }
local pinkA2 = {
  ".qP..",
  "PPyp.",
  ".ph..",
  "..hqP",
  "..hpp",
  "i.h..",
  ".ggh.",
  "..gg." }
local pinkA3 = { ".qP..", ".Pyp.", "..h..", "..h..", "i.h..", ".ggi." }
local pinkB = {
  "..ggg...",
  ".h...g..",
  ".h...qg.",
  ".h..PP.g",
  "qPh.p...",
  "PPh..qP.",
  ".ph..Pp.",
  "i.h.i...",
  ".ghgg..." }
local pinkC = {   -- ghost pipe: stems hooked over, heads hanging
  "...ss...",
  ".WW.s...",
  ".Ww.s.ss",
  "....sWWs",
  ".ss.sWws",
  "WWs.s..s",
  "Wws.s..s",
  "..s.s..s",
  ".tstsst." }

-- yellowthroat, FINE 9x8, faces left
local BM = {o={OLIV,3}, O={OLIV,4}, n={OLIV,2}, m={OLIV,1}, y={YEL,3}, Y={YEL,2}, k={DARK,1},
  w={PALE,3}, l={COP,4}, r={COP,3}, R={COP,2}, q={COP,1}, b={BLUE,3}, B={BLUE,4}, d={BLUE,2}}
local birds = {
  yellowthroat_a = { ".OOO.....", "OkkOo...n", "kyykoo.nm", ".yyyooonm", ".yyYoonm.", "..YYnnm..", "...l.l...", "..ll.ll.." },
  yellowthroat_b = { ".OO....mn", "OOOO...nm", "wwwOo.nm.", "kkkkoonm.", ".yyyoonm.", ".yyYYon..", "...l.l...", "..ll.ll.." },
  yellowthroat_c = { "..lr.....", ".rrrR....", "mkrrRR...", ".mrrrRRq.", "..rrqqRqq", "...rRRqqq", "...m.m...", "..mm.mm.." },
  -- the favourite's frames
  yellowthroat_stand2 = { ".........", ".OOO....n", "OkkOo..nm", "kyykoo.nm", ".yyyooonm", "..YYnnm..", "...l.l...", "..ll.ll.." },
  yellowthroat_hop1 = { ".........", ".........", ".OOO.....", "OkkOo...n", "kyykooonm", ".yyyoonm.", "..YYnnm..", "..ll.ll.." },
  yellowthroat_hop2 = { ".OOO....n", "OkkOo..nm", "kyykoonm.", ".yyyoonm.", "..YYnnm..", "...l.l...", ".........", "........." },
  yellowthroat_fly1 = { "....nO...", "...nOO...", ".OOOon...", "OkkOooon.", "kyyyoonmm", ".yYYnnm..", "........m", "........." },
  yellowthroat_fly2 = { ".........", ".OOO.....", "OkkOoo.nm", "kyyooooom", ".yYYnonm.", "...nOOm..", "....nO...", "........." } }

-- wild card: an old owl asleep in a broken pine stump
local OM = {a={WOOD,5}, b={WOOD,4}, c={WOOD,3}, d={WOOD,2}, e={WOOD,1}, F={PALE,3}, f={TAN,4}, g={TAN,3}, h={TAN,2},
  y={YEL,3}, k={DARK,1}, m={FOL,4}, n={FOL,3}, o={FOL,2}, z={COP,2}}
local function owl(open)
  local rows = {
    ".a............",
    ".ab........a..",
    ".abc.f..f.ac..",
    ".abcffggffbcd.",
    ".abcfFFgFFhcd.",
    open and ".abcFykFykFcd." or ".abcFFFFFFFcd.",
    open and ".abcFyyFyyFcd." or ".abcFkkFkkFcd.",
    ".abchFFzFFhcd.",
    ".abcghfzfhhcd.",
    ".abchgfhfghcd.",
    ".abchfhghfhcd.",
    ".abdeeeeeeedd.",
    ".abbcbdccdbcd.",
    "mabbcbdccdccdm",
    "nnbbccbccddmnn",
    ".abbcc.cbcd.dd" }
  return L.ascii(rows, OM)
end

save(brackenA(26,14,1),"bracken_a"); save(brackenB(),"bracken_b"); save(brackenC(),"bracken_c")
save(brackenA(18,11,2),"bracken_2"); save(brackenA(11,8,3),"bracken_3")
save(palmA(24,15,1),"fan_palmetto_a"); save(palmB(),"fan_palmetto_b"); save(palmC(),"fan_palmetto_c")
save(palmA(18,12,2),"fan_palmetto_2"); save(palmA(12,9,3),"fan_palmetto_3")

local flat = {noshadow=true}
-- A: a drifted, odd connected carpet. B: a horseshoe round a bare patch
local bA = {{20,16,17,12},{36,12,14,10},{45,19,13,9},{27,22,13,7}}
save(bed(60,30,bA,nil,7,{{16,14},{40,10},{47,18}}),"needle_bed_a",flat)
save(bed(60,30,{{30,15,28,14}},{33,18,14,8},11,{{12,12},{44,8},{20,23}}),"needle_bed_b",flat)
save(bed(44,24,{{15,12,13,9},{27,10,11,8},{32,16,10,7}},nil,5,{{13,11},{30,14}}),"needle_bed_2",flat)
save(bed(30,16,{{11,8,10,7},{20,9,9,6}},nil,3,{{13,7}}),"needle_bed_3",flat)

save(L.ascii(conesA,CM),"pine_cones_a"); save(L.ascii(conesB,CM),"pine_cones_b")
save(L.ascii({".ab...","bcbc..",".cbdab","..ddcd"},CM),"pine_cones_2")

save(L.ascii(pinkA,PM),"pinepink_a"); save(L.ascii(pinkB,PM),"pinepink_b"); save(L.ascii(pinkC,PM),"pinepink_c")
save(L.ascii(pinkA2,PM),"pinepink_2"); save(L.ascii(pinkA3,PM),"pinepink_3")
for n,rows in pairs(birds) do save(L.ascii(rows,BM), n, {noshadow = n:find("fly")~=nil}) end
save(owl(false),"wild_owl_1"); save(owl(true),"wild_owl_2")

-- favourites under their numbered names (palmetto's favourite is the single wheel, B)
local function wheel(w,h,r)
  local c = L.new(w,h); local m = w//2
  L.line(c,m,h-2,m,h-4,TAN,2); fan(c,m,h-4,r,0,180,(r>6) and 9 or 7,SILV,3)
  L.line(c,m,h-3,m-r+1,h-2,TAN,4); L.line(c,m,h-3,m+r-2,h-2,TAN,2)
  L.shade(c,0); return c
end
save(brackenA(26,14,1),"bracken_1"); save(palmB(),"fan_palmetto_1")
save(wheel(18,12,8),"fan_palmetto_2"); save(wheel(12,9,5),"fan_palmetto_3")
save(bed(60,30,bA,nil,7,{{16,14},{40,10},{47,18}}),"needle_bed_1",flat)
save(L.ascii(conesA,CM),"pine_cones_1"); save(L.ascii(pinkA,PM),"pinepink_1")
