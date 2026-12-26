-- Burnt and crash pieces (drafts). Run from this folder:
--   D:\aseprite\build\bin\aseprite.exe -b --script draw.lua
-- Trees, ground, grass, scar: COARSE pixels (shown 3x). Wreck parts: FINE (shown 2x), like art/wreck.
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1,"S").source:sub(2)), "..", "flora", "flora_lib.lua"))
local DIR = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
if DIR == "" then DIR = "." end
local R = L.ramp
local CHAR  = R"251b1a 382824 4d372e 66493a 80614c"   -- warm dark brown
local BLUE  = R"30343e 434b58 5a6573 76828d 98a2a8"   -- blue-grey char sheen
local WOOD  = R"5a3d2a 80593a a87c4e c9a06a"          -- splintered inside
local LEAF  = R"5a3a22 7c5228 9e6e32 bd9048"          -- dead leaves
local ASH   = R"505256 626468 75767a 87878a 9e9c98"
local SOIL  = R"332420 46322a 5e4434 785a42 93744f"
local DRY   = R"5c4a2c 7a6036 977a44 b39658"
local SKIN  = R"6e6a66 8c877c aaa494 c9c0a6 e0d9c2"   -- plane paint, as art/wreck
local RED   = R"4a2226 6c2e30 8a3a32 a95238"
local METAL = R"2e3038 454a55 666b6c 8a9294 b0b8b6"
local RUST  = R"5c2f22 803f22 a2592a"
local YEL   = R"8a6a22 bd9439 dcba5a"

-- repeatable noise
local function hash(x, y, s)
  local n = (x*374761393 + y*668265263 + s*1442695041) & 0x7fffffff
  n = ((n ~ (n >> 13)) * 1274126177) & 0x7fffffff
  return ((n ~ (n >> 16)) % 10000) / 10000
end
local function noise(x, y, s, sc, per)
  local fx, fy = x/sc, y/sc
  local ix, iy = math.floor(fx), math.floor(fy)
  local tx, ty = fx-ix, fy-iy
  tx, ty = tx*tx*(3-2*tx), ty*ty*(3-2*ty)
  local function h(a, b) if per then a = a % per end return hash(a, b, s) end
  local a = h(ix,iy) + (h(ix+1,iy)-h(ix,iy))*tx
  local b = h(ix,iy+1) + (h(ix+1,iy+1)-h(ix,iy+1))*tx
  return a + (b-a)*ty
end

local function new(w, h) local c = L.new(w, h); c.sh = {}; return c end
local function put(c, x, y, r, l) L.set(c, x, y, r, l) end
local function has(c, x, y) return L.get(c, x, y) ~= nil end

-- soft ground shade under something (drawn behind everything)
local function shade_oval(c, cx, cy, rx, ry)
  for y = math.floor(cy-ry), math.ceil(cy+ry) do for x = math.floor(cx-rx), math.ceil(cx+rx) do
    if x>=0 and y>=0 and x<c.w and y<c.h and ((x-cx)/rx)^2 + ((y-cy)/ry)^2 <= 1 then c.sh[y*c.w+x] = true end
  end end
end

local function poly(c, pts, fn)
  local lo, hi = 1e9, -1e9
  for _,p in ipairs(pts) do lo = math.min(lo, p[2]); hi = math.max(hi, p[2]) end
  for y = math.floor(lo), math.ceil(hi) do
    local xs = {}
    for i = 1,#pts do
      local a, b = pts[i], pts[i % #pts + 1]
      if (a[2] <= y+0.01) ~= (b[2] <= y+0.01) then xs[#xs+1] = a[1] + (y+0.01-a[2])/(b[2]-a[2])*(b[1]-a[1]) end
    end
    table.sort(xs)
    for i = 1,#xs-1,2 do for x = math.ceil(xs[i]-0.3), math.floor(xs[i+1]+0.3) do
      local r, l = fn(x, y); if r then put(c, x, y, r, l) end
    end end
  end
end

-- a round piece of charred wood between two points, lit from the upper left
local function limb(c, x0, y0, x1, y1, r0, r1, seed, opt)
  opt = opt or {}
  local dx, dy = x1-x0, y1-y0
  local len = math.sqrt(dx*dx+dy*dy); if len == 0 then return end
  local ux, uy = dx/len, dy/len
  local nx, ny = -uy, ux
  if nx*-0.5 + ny*-0.85 < 0 then nx, ny = -nx, -ny end   -- n points to the light
  local m = math.ceil(math.max(r0, r1))
  for y = math.floor(math.min(y0,y1))-m, math.ceil(math.max(y0,y1))+m do
    for x = math.floor(math.min(x0,x1))-m, math.ceil(math.max(x0,x1))+m do
      local t = (x-x0)*ux + (y-y0)*uy
      local k = math.max(0, math.min(len, t))
      local r = r0 + (r1-r0)*k/len
      local d = (x-x0-ux*k)*nx + (y-y0-uy*k)*ny
      local dist = math.sqrt((x-x0-ux*k)^2 + (y-y0-uy*k)^2)
      if dist <= r then
        local v = r > 0 and d/r or 0
        local l = v > 0.55 and 4 or v > 0.05 and 3 or v > -0.55 and 2 or 1
        local ramp = CHAR
        if r >= 2.5 then
          -- cracked char: plates with dark gaps, blue-grey sheen on the lit side
          local a, b = math.floor(k), math.floor(d + 40)
          local row = (b + math.floor(noise(a, b, seed, 3)*3)) // 3
          if (a + row*5 + math.floor(hash(row, seed, 3)*4)) % 8 == 0 then l = math.max(1, l-1)
          elseif noise(a*0.5, b, seed+7, 3.2) > 0.60 and v > -0.3 then ramp = BLUE; l = math.min(4, l+0)
          elseif hash(a//4, b, seed+2) < 0.10 then l = math.max(1, l-1) end
        elseif v > 0.3 then ramp = BLUE; l = 3 end
        put(c, x, y, ramp, l)
      end
    end
  end
end

local function branch(c, pts, r0, r1, seed)
  local n = #pts-1
  for i = 1,n do
    local a = r0 + (r1-r0)*(i-1)/n
    local b = r0 + (r1-r0)*i/n
    limb(c, pts[i][1], pts[i][2], pts[i+1][1], pts[i+1][2], a, b, seed+i)
  end
end

local function leaves(c, x, y, n, rx, ry, seed)
  for i = 1,n do
    local px = x + math.floor((hash(i,1,seed)-0.5)*2*rx)
    local py = y + math.floor((hash(i,2,seed)-0.5)*2*ry)
    local l = 2 + math.floor(hash(i,3,seed)*2)
    put(c, px, py, LEAF, l); put(c, px+1, py, LEAF, l); put(c, px, py+1, LEAF, l-1)
    if hash(i,4,seed) > 0.6 then put(c, px-1, py, LEAF, l+1) end
  end
end

-- jagged splinters standing on a break: pale wood inside, charred outside
local function splinters(c, cx, y, half, high, seed)
  local x = cx - half
  local i = 0
  while x <= cx + half do
    i = i + 1
    local w = math.max(1, math.floor(1 + hash(i,seed,1)*math.max(1, half/3)))
    local h = math.floor(2 + hash(i,seed,2)*high)
    local side = (x - cx) / math.max(1, half)
    if side < -0.3 then h = math.floor(h*1.3) end
    poly(c, {{x, y+1}, {x+w*0.4, y-h}, {x+w, y+1}}, function(px, py)
      if px == x then return CHAR, 3 end
      return CHAR, (side < 0 and 2 or 1)
    end)
    if h > 4 and hash(i,seed,3) > 0.35 then
      for k = 0, math.floor(h*0.6) do put(c, x + math.floor(w*0.4+0.5), y-k, WOOD, k > h*0.35 and 3 or 2) end
    end
    x = x + w
  end
end

-- standing trunk with the "soft fold" foot of the new living trees
local function trunk(c, cx, base, top, half, lean, seed)
  local flare = half/3
  local fh = math.max(3, math.floor(half*1.3))
  shade_oval(c, cx+2, base-1, half+flare+3, math.max(2, half*0.35))
  for y = top, base do
    local up = base - y
    local f = up < fh and flare * ((fh-up)/fh)^2 or 0
    local mid = cx + lean * (up / (base-top))
    local w = half + f
    for x = math.floor(mid-w), math.ceil(mid+w) do
      local u = (x - mid) / w
      -- rounded bottom
      if math.abs(u) <= 1.02 and up >= math.floor(u*u*math.max(1, half*0.22)) then
        local l = u < -0.6 and 4 or u < -0.05 and 3 or u < 0.7 and 2 or 1
        local ramp = CHAR
        if half >= 6 then
          local cell = (x + math.floor(noise(x,y,seed,5)*3)) // 4
          local crack = (y + cell*5 + math.floor(hash(cell, seed, 9)*7)) % 9 == 0
          local groove = (x + math.floor(noise(x*2,y,seed+1,9)*5)) % 6 == 0
          if noise(x*2.2, y*0.5, seed+4, 7) > 0.60 and u < 0.45 then ramp = BLUE; l = math.max(2, l) end
          if crack or groove then l = math.max(1, l-1); if u < 0 then ramp = CHAR end end
        else
          if (y + x*3) % 7 == 0 then l = math.max(1, l-1) end
          if u < -0.2 and noise(x, y, seed, 4) > 0.55 then ramp = BLUE; l = 3 end
        end
        -- folds at the foot
        if up < fh*1.2 and half >= 6 then
          for _,f0 in ipairs({-0.5, 0.12, 0.62}) do
            local bend = f0 * (1 + 0.25*math.max(0, 1-up/fh)^2)
            local d = (u - bend) * w
            if math.abs(d) < 0.8 then l = 1; ramp = CHAR elseif d <= -0.8 and d > -2.4 then l = math.min(4, l+1) end
          end
        end
        put(c, x, y, ramp, l)
      end
    end
  end
  -- a little ash and dry grass lapping over the foot
  for i = 1, math.floor(half*0.9)+2 do
    local x = math.floor(cx - half - flare + hash(i,seed,5)*(2*(half+flare)))
    local y = base - math.floor(hash(i,seed,6)*2)
    local r = hash(i,seed,8) > 0.5 and DRY or ASH
    put(c, x, y, r, 3); put(c, x, y-1, r, 3); if r == DRY then put(c, x+1, y-2, r, 4) end
  end
end

local function image_of(c)
  local img = Image(c.w, c.h, ColorMode.RGB)
  for k,_ in pairs(c.sh) do if not c.px[k] then img:drawPixel(k % c.w, k // c.w, L.SHADOW) end end
  for k,p in pairs(c.px) do img:drawPixel(k % c.w, k // c.w, L.hex(p.r[p.l])) end
  return img
end
local function save(c, name)
  local s = Sprite(c.w, c.h, ColorMode.RGB)
  s.cels[1].image = image_of(c)
  s:saveCopyAs(app.fs.joinPath(DIR, name .. ".aseprite"))
  s:saveCopyAs(app.fs.joinPath(DIR, name .. ".png"))
  s:close()
end
-- darker lower and right edge, never a black line
local function edge(c)
  local down = {}
  for k,_ in pairs(c.px) do
    local x, y = k % c.w, k // c.w
    if not has(c,x,y+1) or (not has(c,x+1,y) and (x+y)%2==0) then down[#down+1] = k end
  end
  for _,k in ipairs(down) do local p = c.px[k]; c.px[k] = {r=p.r, l=math.max(1,p.l-1)} end
end
local function merge(into, from, ox, oy)
  for k,_ in pairs(from.sh) do
    local x, y = k % from.w + ox, k // from.w + oy
    if x>=0 and y>=0 and x<into.w and y<into.h then into.sh[y*into.w+x] = true end
  end
  for k,p in pairs(from.px) do put(into, k % from.w + ox, k // from.w + oy, p.r, p.l) end
end

---------------------------------------------------------------- 1. charred standing trees
do -- small 1: thin and tall, one side of dead leaves
  local c = new(34, 62)
  branch(c, {{17,30},{11,23},{9,15}}, 1.8, 0.6, 11)
  branch(c, {{17,20},{23,14},{24,8}}, 1.5, 0.5, 12)
  branch(c, {{17,40},{22,36},{27,35}}, 1.4, 0.6, 13)
  trunk(c, 16, 59, 9, 3, 1, 14)
  splinters(c, 17, 9, 2, 6, 15)
  leaves(c, 9, 16, 7, 4, 4, 16)
  save(c, "charred_tree_small_1")
end
do -- small 2: low fork
  local c = new(36, 52)
  branch(c, {{17,30},{10,21},{9,9}}, 3, 0.8, 21)
  branch(c, {{19,30},{25,23},{26,17}}, 3, 1.6, 22)
  branch(c, {{10,19},{4,16}}, 1.2, 0.5, 23)
  trunk(c, 18, 49, 29, 3, 0, 24)
  splinters(c, 26, 17, 1, 4, 25)
  leaves(c, 26, 26, 6, 4, 3, 26)
  save(c, "charred_tree_small_2")
end
do -- medium 1: straight, broken top, two limbs
  local c = new(76, 108)
  branch(c, {{36,48},{24,38},{17,37},{11,28}}, 4, 1, 31)
  branch(c, {{24,38},{22,27}}, 2, 0.7, 32)
  branch(c, {{40,34},{52,26},{56,15}}, 4, 1.2, 33)
  branch(c, {{52,26},{63,24}}, 1.8, 0.7, 34)
  branch(c, {{42,66},{50,61}}, 3, 2.2, 35)
  trunk(c, 37, 103, 24, 8, 2, 36)
  splinters(c, 39, 24, 8, 13, 37)
  leaves(c, 13, 31, 9, 7, 5, 38); leaves(c, 22, 28, 4, 4, 3, 39)
  save(c, "charred_tree_medium_1")
end
do -- medium 2: leaning, shorter, a long low limb
  local c = new(80, 90)
  branch(c, {{34,52},{52,42},{62,44},{73,36}}, 4.5, 1, 41)
  branch(c, {{58,43},{60,30}}, 2.2, 0.7, 42)
  branch(c, {{32,44},{21,34},{20,24}}, 3, 0.8, 43)
  trunk(c, 33, 85, 30, 8, -5, 44)
  splinters(c, 28, 30, 8, 17, 45)
  leaves(c, 68, 41, 8, 6, 4, 46)
  save(c, "charred_tree_medium_2")
end
do -- big A: the broken giant
  local c = new(128, 148)
  branch(c, {{52,66},{34,52},{26,53},{12,40}}, 8, 1.5, 51)
  branch(c, {{34,52},{32,34},{25,24}}, 4, 0.8, 52)
  branch(c, {{74,52},{92,44},{100,28},{112,22}}, 8, 1, 53)
  branch(c, {{100,28},{97,14}}, 2.5, 0.8, 54)
  branch(c, {{74,92},{87,84},{90,82}}, 6, 4.5, 55)
  trunk(c, 62, 142, 38, 17, 2, 56)
  splinters(c, 64, 38, 17, 24, 57)
  leaves(c, 14, 45, 14, 10, 7, 58); leaves(c, 28, 29, 7, 6, 4, 59)
  save(c, "charred_tree_big_a"); save(c, "charred_tree_big_1")
end
do -- big B: split open by the fire, hollow to the ground
  local c = new(120, 148)
  branch(c, {{46,60},{28,46},{22,28},{12,22}}, 6, 1, 61)
  branch(c, {{74,84},{94,72},{108,74}}, 5, 1.2, 62)
  trunk(c, 58, 142, 46, 17, 0, 63)
  splinters(c, 47, 46, 6, 36, 64); splinters(c, 70, 52, 5, 22, 65)
  -- the split: red-brown dead wood around a warm dark hollow (not black)
  poly(c, {{52,40},{60,62},{66,48},{67,78},{64,104},{68,132},{59,139},{50,133},{54,102},{50,74}},
    function(x,y)
      local j = math.floor(noise(0,y,67,4)*5)
      if x < 53+j then return WOOD, 2 elseif x > 62+j then return WOOD, 1 end
      return CHAR, (y > 120 and 2 or 1)
    end)
  
  leaves(c, 104, 78, 12, 8, 6, 66)
  save(c, "charred_tree_big_b")
end
do -- big C: two raised arms
  local c = new(132, 150)
  branch(c, {{56,88},{40,66},{34,42},{36,20}}, 11, 3, 71)
  branch(c, {{72,88},{88,70},{94,50},{108,38}}, 11, 3, 72)
  branch(c, {{37,48},{20,38},{16,24}}, 4, 0.8, 73)
  branch(c, {{93,52},{92,30},{98,18}}, 4, 0.8, 74)
  trunk(c, 64, 144, 80, 17, 0, 75)
  splinters(c, 36, 21, 3, 9, 76); splinters(c, 108, 38, 3, 7, 77); splinters(c, 64, 82, 7, 8, 78)
  leaves(c, 18, 29, 12, 8, 6, 79); leaves(c, 33, 25, 6, 5, 4, 80)
  save(c, "charred_tree_big_c")
end

---------------------------------------------------------------- 2. snapped trunks
do -- 1: medium
  local st = new(32, 36)
  trunk(st, 15, 32, 16, 8, 0, 81)
  splinters(st, 15, 16, 8, 9, 82)
  save(st, "snapped_trunk_1_stump")
  local cr = new(92, 46)
  shade_oval(cr, 40, 37, 40, 5)
  branch(cr, {{52,31},{66,20},{76,18},{84,8}}, 3.5, 0.8, 83)
  branch(cr, {{58,31},{74,33},{88,30}}, 3.5, 0.8, 84)
  branch(cr, {{66,20},{66,9}}, 1.6, 0.6, 85)
  branch(cr, {{38,30},{42,20},{40,15}}, 2.5, 1, 86)
  limb(cr, 12, 33, 62, 31, 7.2, 5.5, 87)
  for i,s in ipairs({{3,27},{8,30},{2,33},{9,36},{4,38}}) do poly(cr, {{14,s[2]-2},{s[1],s[2]},{14,s[2]+2}}, function(x,y) return (x < 13 and WOOD or CHAR), (x < 13 and (i < 4 and 3 or 2) or 3) end) end
  leaves(cr, 80, 36, 12, 8, 4, 88); leaves(cr, 80, 14, 6, 6, 4, 89)
  edge(cr); save(cr, "snapped_trunk_1_crown")
  local all = new(122, 52)
  merge(all, cr, 30, 3); merge(all, st, 0, 16)
  save(all, "snapped_trunk_1")
end
do -- 2: big
  local st = new(56, 48)
  trunk(st, 27, 44, 22, 17, 0, 91)
  poly(st, {{11,23},{27,18},{43,23},{27,27}}, function(x,y) return WOOD, ((x+y*2)%5==0 and 1 or 2) end)
  splinters(st, 27, 22, 17, 12, 92)
  save(st, "snapped_trunk_2_stump")
  local cr = new(136, 76)
  shade_oval(cr, 56, 60, 58, 9)
  branch(cr, {{82,50},{96,34},{112,32},{124,16}}, 7, 1, 93)
  branch(cr, {{96,34},{94,18},{100,8}}, 3, 0.8, 94)
  branch(cr, {{88,54},{108,56},{132,50}}, 6, 1, 95)
  branch(cr, {{108,56},{120,68}}, 2.5, 0.8, 96)
  branch(cr, {{52,44},{58,30},{52,22}}, 4.5, 1, 97)
  limb(cr, 18, 50, 92, 52, 14, 10, 98)
  for i,s in ipairs({{3,38},{12,42},{1,46},{14,50},{5,54},{11,58},{4,62}}) do poly(cr, {{22,s[2]-3},{s[1],s[2]},{22,s[2]+3}}, function(x,y) if x < 17 + (y%3) then return WOOD, (i < 3 and 3 or i < 6 and 2 or 1) end return CHAR, (y%5 == 0 and 1 or 3) end) end
  leaves(cr, 118, 60, 20, 11, 6, 99); leaves(cr, 116, 24, 10, 9, 6, 100)
  edge(cr); save(cr, "snapped_trunk_2_crown")
  local all = new(188, 84)
  merge(all, cr, 50, 4); merge(all, st, 0, 34)
  save(all, "snapped_trunk_2")
end

---------------------------------------------------------------- 3. fallen logs and stumps
local function endcap(c, x, y, rx, ry)
  for j = -ry, ry do for i = -rx, rx do
    local d = (i/(rx+0.3))^2 + (j/(ry+0.3))^2
    if d <= 1 then
      if d > 0.62 then put(c, x+i, y+j, CHAR, 2)
      elseif d > 0.3 then put(c, x+i, y+j, WOOD, 1)
      elseif d > 0.1 then put(c, x+i, y+j, WOOD, 2)
      else put(c, x+i, y+j, CHAR, 1) end
    end
  end end
end
do
  local c = new(46, 18)
  shade_oval(c, 24, 14, 22, 3)
  branch(c, {{14,8},{11,2}}, 2, 1, 101)
  limb(c, 7, 9, 37, 9, 5.6, 5.2, 102)
  endcap(c, 39, 9, 3, 5)
  splinters(c, 4, 9, 1, 3, 103)
  leaves(c, 9, 14, 3, 3, 1, 104)
  edge(c); save(c, "burnt_log_1")
end
do
  local c = new(80, 46)
  shade_oval(c, 40, 34, 30, 6)
  branch(c, {{34,26},{30,14},{22,9}}, 3, 0.8, 111)
  branch(c, {{52,19},{62,24},{74,23}}, 2.8, 0.8, 112)
  branch(c, {{44,21},{46,8}}, 2, 1, 113)
  limb(c, 10, 37, 66, 13, 7, 5, 114)
  endcap(c, 10, 37, 5, 6)
  splinters(c, 67, 12, 3, 7, 115)
  leaves(c, 74, 27, 5, 3, 3, 116)
  edge(c); save(c, "burnt_log_2")
end
do
  local c = new(28, 24)
  trunk(c, 13, 20, 9, 8, 0, 121)
  endcap(c, 13, 9, 8, 4)
  splinters(c, 9, 8, 4, 6, 122)
  edge(c); save(c, "burnt_stump_1")
end
do
  local c = new(56, 40)
  trunk(c, 27, 36, 17, 17, 0, 131)
  endcap(c, 27, 17, 17, 7)
  splinters(c, 16, 14, 6, 11, 132); splinters(c, 40, 19, 3, 5, 133)
  edge(c); save(c, "burnt_stump_2")
end

---------------------------------------------------------------- 4. burnt ground: rim, ash and middle as layers
local function ground(name, w, h, blobs, seed)
  local rim, ash, core = new(w,h), new(w,h), new(w,h)
  for y = 0,h-1 do for x = 0,w-1 do
    local v = 9
    for _,b in ipairs(blobs) do
      v = math.min(v, math.sqrt(((x-b[1])/b[3])^2 + ((y-b[2])/b[4])^2))
    end
    v = v + (noise(x,y,seed,11)-0.5)*0.55 + (noise(x,y,seed+1,4)-0.5)*0.22
    local n = noise(x*1.0, y*1.6, seed+2, 6)
    if v < 1.0 then
      if v < 0.78 or hash(x,y,seed) > (v-0.78)/0.22 then
        -- dry grass ring, lying in short slanted strokes
        local s = hash((x + y//2)//2, y//2, seed+3)
        put(rim, x, y, DRY, s < 0.22 and 1 or s < 0.62 and 2 or s < 0.9 and 3 or 4)
      elseif hash((x+y)//2, y//2, seed+4) < 0.35 then put(rim, x, y, DRY, 2) end
    end
    local a = v + (noise(x,y,seed+5,5)-0.5)*0.2
    if a < 0.72 or (a < 0.86 and hash(x,y,seed+11) > (a-0.72)/0.14) then
      put(ash, x, y, ASH, n > 0.74 and 4 or n < 0.34 and 2 or 3)
      if noise(x,y,seed+12,3) > 0.74 then put(ash, x, y, SOIL, 3) end
      if hash(x,y,seed+6) < 0.025 then put(ash, x, y, ASH, 5); put(ash, x+1, y, ASH, 4) end
      if hash(x,y,seed+7) < 0.02 then put(ash, x, y, CHAR, 3); put(ash, x+1, y, CHAR, 2) end
    end
    local k = v + (noise(x,y,seed+8,9)-0.5)*0.22 + 0.13
    if k < 0.50 or (k < 0.66 and hash(x,y,seed+13) > (k-0.50)/0.16) then
      put(core, x, y, SOIL, n > 0.66 and 3 or n < 0.36 and 1 or 2)
      if hash(x,y,seed+9) < 0.02 then put(core, x, y, ASH, 2) end
      if hash(x,y,seed+10) < 0.012 then put(core, x, y, CHAR, 4); put(core, x+1, y, CHAR, 3); put(core, x+2, y+1, CHAR, 1) end
    end
  end end
  save(rim, name.."_rim"); save(ash, name.."_ash"); save(core, name.."_core")
  local all = new(w,h); merge(all, rim, 0, 0); merge(all, ash, 0, 0); merge(all, core, 0, 0)
  save(all, name)
end
ground("burnt_ground_1", 150, 92, {{52,46,38,30},{92,40,36,28},{112,58,26,22}}, 201)
ground("burnt_ground_2", 112, 72, {{36,32,26,22},{62,44,32,20},{86,30,18,18}}, 211)
ground("burnt_ground_3", 80, 58, {{30,30,24,20},{50,24,20,16},{52,38,18,14}}, 221)

---------------------------------------------------------------- 5. burnt grass and bush
local function tuft(name, w, h, n, seed)
  local c = new(w,h)
  shade_oval(c, w/2, h-1.5, w*0.4, 1.3)
  for i = 1,n do
    local bx = w/2 + (hash(i,1,seed)-0.5)*w*0.55
    local top = 1 + math.floor(hash(i,2,seed)*(h*0.55))
    local tx = bx + (bx - w/2)*0.8 + (hash(i,3,seed)-0.5)*3
    local tone = 1 + math.floor(hash(i,4,seed)*3)
    L.line(c, bx, h-2, tx, top, CHAR, tone)
    if i % 3 == 0 then put(c, tx, top, DRY, 3); put(c, tx, top+1, DRY, 2)
    elseif i % 3 == 1 then put(c, tx, top, BLUE, 4) end
  end
  for x = math.floor(w*0.25), math.floor(w*0.75) do if hash(x,9,seed) > 0.35 then put(c, x, h-2, CHAR, 2) end end
  save(c, name)
end
tuft("burnt_grass_1", 24, 11, 30, 301)
tuft("burnt_grass_2", 18, 10, 20, 302)
tuft("burnt_grass_3", 11, 8, 10, 303)
do
  local c = new(28, 15)
  shade_oval(c, 14, 13, 11, 2)
  for _,b in ipairs({ {{13,13},{8,8},{3,7},{1,4}}, {{8,8},{7,3}}, {{13,13},{13,6},{10,2}}, {{13,6},{16,2}},
      {{15,13},{19,7},{23,6},{26,2}}, {{19,7},{19,3}}, {{15,13},{22,11},{26,9}}, {{12,13},{5,11},{2,11}} }) do
    for i = 1,#b-1 do L.line(c, b[i][1], b[i][2], b[i+1][1], b[i+1][2], CHAR, i == 1 and 3 or 2)
      if i == 1 then L.line(c, b[i][1]+1, b[i][2], b[i+1][1]+1, b[i+1][2], CHAR, 1) end end
  end
  for _,p in ipairs({{1,4},{7,3},{10,2},{16,2},{26,2},{19,3},{26,9}}) do put(c, p[1], p[2], BLUE, 4) end
  leaves(c, 4, 7, 3, 2, 2, 311)
  save(c, "burnt_bush_1")
end

---------------------------------------------------------------- 7. the crash scar
-- x0 is the position along the scar, so start, middle and end share one edge
local P = 96
local function scar(name, w, x0, width_at, extra)
  local H = 52
  local c = new(w, H)
  for x = 0,w-1 do
    local gx = x0 + x
    local k = width_at(x)
    if k > 0 then
      local function wob(s, amp) return (noise(gx % P, 0, s, 16, P//16)-0.5)*amp + (noise(gx % P, 7, s, 6, P//6)-0.5)*amp*0.5 end
      local mid = H/2 + wob(401, 4)*k
      local tr = 11*k + wob(402, 4)*k            -- half width of the trench
      local t_top, t_bot = mid - tr, mid + tr
      local r_top = t_top - (6*k + wob(403, 6)*k)
      local r_bot = t_bot + (7*k + wob(404, 6)*k)
      for y = math.floor(r_top)-2, math.ceil(r_bot)+2 do
        local n = noise(gx % P, y, 405, 4, P//4)
        local speck = hash(gx % P, y, 406)
        if y >= r_top and y <= r_bot then
          if y < t_top then            -- upper ridge: lit back, dark inner face
            local f = (y - r_top)/math.max(1, t_top - r_top)
            put(c, x, y, SOIL, f < 0.3 and 4 or f < 0.62 and (n > 0.5 and 5 or 4) or 2)
          elseif y <= t_bot then       -- the trench with drag grooves
            local f = (y - t_top)/math.max(1, t_bot - t_top)
            local g = (math.floor(y - mid) + math.floor(noise(gx % P, y, 407, 16, P//16)*3)) % 6
            local broken = noise(gx % P, y*2, 408, 8, P//8)
            put(c, x, y, SOIL, f < 0.22 and 1 or (g == 0 and broken > 0.42) and 1 or (g == 3 and broken > 0.5) and 3 or 2)
            local cl = noise(gx % P, y, 409, 3, P//3)
            if f > 0.2 and cl > 0.74 then put(c, x, y, SOIL, cl > 0.82 and 4 or 3); put(c, x, y+1, SOIL, 1) end
          else                         -- lower ridge: lit face, then its shadow side
            local f = (y - t_bot)/math.max(1, r_bot - t_bot)
            put(c, x, y, SOIL, f < 0.35 and (n > 0.55 and 5 or 4) or f < 0.7 and 3 or 2)
          end
          if speck < 0.035 then put(c, x, y, SOIL, 5); put(c, x, y+1, SOIL, 1) end
        elseif speck < 0.10*k then put(c, x, y, SOIL, speck < 0.04 and 4 or 3) end   -- thrown clods
      end
    end
  end
  if extra then extra(c) end
  save(c, name)
end
scar("crash_scar_start", 96, -96, function(x) return math.min(1, (x/92)^0.8) end)
scar("crash_scar_mid", P, 0, function() return 1 end)
scar("crash_scar_end", 72, 0, function(x) return x < 48 and 1 or 0 end, function(c)
  -- the heap pushed up where it stopped
  for y = 0, c.h-1 do for x = 24, c.w-1 do
    local v = math.sqrt(((x-40)/24)^2 + ((y-26)/24)^2) + (noise(x,y,411,5)-0.5)*0.4
    local inner = math.sqrt(((x-31)/17)^2 + ((y-26)/14)^2)
    if v < 1 and inner > 1 and x > 30 then
      local n = noise(x,y,412,4)
      local l = (y < 20 and 4 or y < 34 and 3 or 2) + (n > 0.62 and 1 or n < 0.35 and -1 or 0)
      if inner < 1.18 then l = 1 end
      put(c, x, y, SOIL, l)
    elseif v < 1.25 and x > 56 and hash(x,y,413) < 0.09 then put(c, x, y, SOIL, 4); put(c, x, y+1, SOIL, 2) end
  end end
end)

---------------------------------------------------------------- 8. wreck parts (FINE pixels)
local function soot(c, seed, amount)
  for k,p in pairs(c.px) do
    local x, y = k % c.w, k // c.w
    local n = noise(x, y*1.4, seed, 9)
    if (p.r == SKIN or p.r == RED) and n > 1-amount then
      c.px[k] = {r=BLUE, l=math.max(1, math.min(3, p.l - (n > 1-amount*0.6 and 3 or 1)))}
    elseif (p.r == SKIN) and noise(x,y,seed+1,4) > 0.84 then c.px[k] = {r=RUST, l=2 + ((x+y)%3==0 and 1 or 0)}
    end
  end
end
local function scraps(c, list)
  for _,s in ipairs(list) do
    poly(c, {{s[1],s[2]},{s[1]+s[3],s[2]-2},{s[1]+s[3]-2,s[2]+s[4]},{s[1]+1,s[2]+s[4]-1}},
      function(x,y) return SKIN, (y <= s[2] and 4 or 3) end)
  end
end
-- a wing panel: corners far-left, far-right, near-right, near-left; thickness below the near edge
local function panel(c, q, opt)
  local a, b, cc, d = q[1], q[2], q[3], q[4]
  local pts = {a}
  for _,p in ipairs(opt.far or {}) do pts[#pts+1] = p end
  pts[#pts+1] = b
  for _,p in ipairs(opt.right or {}) do pts[#pts+1] = p end
  pts[#pts+1] = cc
  for _,p in ipairs(opt.near or {}) do pts[#pts+1] = p end
  pts[#pts+1] = d
  for _,p in ipairs(opt.left or {}) do pts[#pts+1] = p end
  local t = opt.thick or 5
  for off = t,1,-1 do
    local low = {} for i,p in ipairs(pts) do low[i] = {p[1], p[2]+off} end
    poly(c, low, function(x,y) return SKIN, (off >= t-1 and 1 or 2) end)
  end
  -- paint, lighter at the far edge, with panel lines that follow the chord
  local ax, ay = b[1]-a[1], b[2]-a[2]
  local len = math.sqrt(ax*ax+ay*ay); ax, ay = ax/len, ay/len
  local chx, chy = d[1]-a[1], d[2]-a[2]
  poly(c, pts, function(x,y)
    local px, py = x-a[1], y-a[2]
    local det = ax*chy - ay*chx
    local s = (px*chy - py*chx)/det           -- along the span
    local v = (ax*py - ay*px)/det             -- across the chord, 0..1
    local l = v < 0.16 and 5 or v < 0.72 and 4 or 3
    local ramp = SKIN
    if opt.tip and s/len > opt.tip[1] and s/len < opt.tip[2] then ramp = RED; l = l-1 end
    if math.floor(s) % 15 == 0 or math.floor(v*100) == 34 or (v > 0.33 and v < 0.37) or (v > 0.74 and v < 0.77) then l = l-1 end
    if math.floor(s) % 15 == 1 then l = l+1 end
    if (math.floor(s) % 15 == 3) and math.floor(v*24) % 4 == 0 then l = l-1 end
    return ramp, l
  end)
  if opt.ring then
    local rx, ry = opt.ring[1], opt.ring[2]
    for j = -9,9 do for i = -12,12 do
      local d2 = (i/11)^2 + (j/7.5)^2
      if d2 <= 1 and d2 > 0.35 and has(c, rx+i, ry+j) then put(c, rx+i, ry+j, RED, j < 0 and 4 or 3) end
    end end
  end
end
local function cable(c, pts, lv)
  -- a smooth curve through the points
  local n = #pts
  for i = 1,n-1 do
    local p0, p1, p2, p3 = pts[math.max(1,i-1)], pts[i], pts[i+1], pts[math.min(n,i+2)]
    local lx, ly
    for s = 0,14 do
      local t = s/14
      local function cr(k) return 0.5*(2*p1[k] + (-p0[k]+p2[k])*t + (2*p0[k]-5*p1[k]+4*p2[k]-p3[k])*t*t + (-p0[k]+3*p1[k]-3*p2[k]+p3[k])*t*t*t) end
      local x, y = cr(1), cr(2)
      if lx then L.line(c, lx, ly, x, y, METAL, lv) end
      lx, ly = x, y
    end
  end
end
-- bare spar and ribs at a torn end, going out in direction dir
local function ribs(c, x0, y0, x1, y1, dir, n, seed)
  for i = 0,n-1 do
    local t = (i+0.5)/n
    local x, y = x0+(x1-x0)*t, y0+(y1-y0)*t
    local len = 5 + hash(i,seed,1)*12
    L.line(c, x, y, x+dir*len, y + (hash(i,seed,2)-0.5)*6, METAL, 4)
    L.line(c, x, y+1, x+dir*len, y+1 + (hash(i,seed,2)-0.5)*6, METAL, 2)
  end
  L.line(c, x0, y0, x1, y1, METAL, 1); L.line(c, x0+dir, y0, x1+dir, y1, METAL, 2)
end

do -- wing A: torn off and lying flat, about 6 survivors long
  local c = new(180, 72)
  shade_oval(c, 90, 55, 84, 13)
  panel(c, {{26,28},{150,5},{166,27},{34,62}}, {thick=6, tip={0.80,0.91}, ring={118,22},
    right={{162,6},{172,12},{173,20}},
    left={{40,56},{27,53},{36,47},{20,42},{33,38},{23,33}}})
  ribs(c, 30, 31, 36, 58, -1, 5, 501)
  cable(c, {{34,40},{20,46},{14,58},{4,60}}, 2); cable(c, {{32,50},{26,62},{14,66}}, 1)
  soot(c, 502, 0.25)
  scraps(c, {{8,30,7,4},{150,52,9,5},{60,66,5,3}})
  edge(c); save(c, "wreck_wing_torn_a"); save(c, "wreck_wing_torn_1")
end
do -- wing B: stuck tip first into the ground, the torn end in the air
  local c = new(112, 124)
  shade_oval(c, 58, 112, 46, 8)
  panel(c, {{62,20},{92,108},{54,114},{26,40}}, {thick=6, tip={0.66,0.82},
    left={{36,30},{40,38},{47,16},{54,30}}})
  ribs(c, 30, 34, 58, 22, -1, 2, 511)
  for i = 0,5 do
    local x, y = 30 + i*6, 38 - i*3.4
    L.line(c, x, y, x-6-hash(i,512,1)*5, y-10-hash(i,512,2)*9, METAL, 4)
    L.line(c, x+1, y, x-5-hash(i,512,1)*5, y-10-hash(i,512,2)*9, METAL, 2)
  end
  cable(c, {{34,36},{14,48},{10,72},{18,84}}, 2)
  soot(c, 513, 0.25)
  -- the earth thrown up where it hit
  for y = 96,123 do for x = 30,111 do
    local v = math.sqrt(((x-74)/34)^2 + ((y-110)/11)^2) + (noise(x,y,514,5)-0.5)*0.5
    if v < 1 and y > 103 - (noise(x,0,515,6)*5) then
      local n = noise(x,y,516,3)
      put(c, x, y, SOIL, (y < 108 and 4 or y < 114 and 3 or 2) + (n > 0.62 and 1 or 0))
    end
  end end
  edge(c); save(c, "wreck_wing_torn_b")
end
do -- wing C: snapped in the middle, ribs bare between the halves
  local c = new(184, 80)
  shade_oval(c, 94, 60, 86, 14)
  panel(c, {{8,40},{70,22},{82,50},{14,70}}, {thick=6,
    right={{74,30},{64,34},{80,39},{70,44}}, left={{3,46},{2,62},{7,69}}})
  panel(c, {{108,18},{166,18},{170,44},{114,52}}, {thick=6, tip={0.62,0.82}, ring={130,31},
    left={{118,45},{104,40},{115,34},{101,29},{112,25}},
    right={{175,23},{177,32},{176,40}}})
  ribs(c, 73, 25, 80, 47, 1, 4, 521); ribs(c, 110, 22, 114, 50, -1, 4, 522)
  L.line(c, 74, 31, 112, 27, METAL, 3); L.line(c, 74, 32, 112, 28, METAL, 1)
  cable(c, {{78,40},{92,52},{98,42},{112,44}}, 2); cable(c, {{80,45},{88,64},{104,68},{112,62}}, 1)
  soot(c, 523, 0.27)
  scraps(c, {{88,30,9,5},{94,58,6,4},{150,62,8,4}})
  edge(c); save(c, "wreck_wing_torn_c")
end
do -- engine, nose down, half in the ground
  local c = new(76, 58)
  shade_oval(c, 38, 45, 34, 9)
  -- the back of the nacelle sticks up to the upper right
  local x0, y0, x1, y1 = 30, 38, 56, 13
  local ux, uy = 0.72, -0.69
  for y = 0,57 do for x = 0,75 do
    local t = (x-x0)*ux + (y-y0)*uy
    local d = (x-x0)*(-uy) + (y-y0)*ux       -- positive: lower right side
    local r = 16 - math.max(0, t-18)*0.28
    if t >= -4 and t <= 36 and math.abs(d) <= r then
      local v = -d/r
      local l = v > 0.55 and 5 or v > 0.05 and 4 or v > -0.55 and 3 or 2
      local ramp = SKIN
      if t >= 6 and t < 13 then ramp = RED; l = l-1 end
      if math.floor(t) == 22 or math.floor(t) == 30 then l = l-1 end
      put(c, x, y, ramp, l)
    end
  end end
  -- torn back end: hollow with pipes
  for j = -8,8 do for i = -8,8 do
    local a, b = i*ux + j*uy, -i*uy + j*ux
    if (a/4.5)^2 + (b/9.5)^2 <= 1 then put(c, x1+i, y1+j, METAL, (b > 3 and 3 or 1)) end
  end end
  cable(c, {{56,13},{64,6},{68,12},{74,10}}, 3); cable(c, {{57,16},{66,17},{67,27},{73,30}}, 2)
  cable(c, {{53,9},{55,2},{62,1}}, 2)
  soot(c, 532, 0.28)
  -- earth piled round the buried nose, with cylinder fins showing
  for y = 26,57 do for x = 2,64 do
    local v = math.sqrt(((x-29)/27)^2 + ((y-45)/10.5)^2) + (noise(x,y,533,5)-0.5)*0.45
    if v < 1 then
      local n = noise(x,y,534,3)
      put(c, x, y, SOIL, (y < 41 and 4 or y < 49 and 3 or 2) + (n > 0.62 and 1 or n < 0.3 and -1 or 0))
    end
  end end
  for i = 0,3 do local x = 17 + i*6
    L.line(c, x, 36-i, x+4, 41-i, METAL, 4); L.line(c, x, 37-i, x+4, 42-i, METAL, 1) end
  scraps(c, {{60,48,8,4},{4,34,5,3}})
  edge(c); save(c, "wreck_engine_buried_1")
end
do -- bent propeller
  local c = new(72, 54)
  shade_oval(c, 36, 44, 30, 6)
  local function blade(pts)
    poly(c, pts, function(x,y) return METAL, 3 end)
    for i = 1,#pts do local a, b = pts[i], pts[i % #pts + 1]
      if b[1] > a[1] then L.line(c, a[1], a[2], b[1], b[2], METAL, 5) else L.line(c, a[1], a[2], b[1], b[2], METAL, 2) end
    end
  end
  blade({{32,30},{20,26},{8,28},{3,35},{2,42},{8,45},{9,38},{18,34},{31,36}})   -- curled back to the ground
  blade({{32,28},{34,16},{40,4},{46,2},{47,8},{42,16},{40,30}})                  -- standing
  blade({{40,32},{52,33},{64,40},{66,44},{58,45},{48,40},{38,37}})               -- into the earth
  poly(c, {{41,3},{46,2},{47,8},{43,13},{38,10}}, function(x,y) return YEL, (x < 43 and 3 or 2) end)
  poly(c, {{2,37},{9,36},{9,44},{4,43}}, function(x,y) return YEL, (y < 40 and 2 or 1) end)
  for j = -7,7 do for i = -8,8 do
    local d = (i/8)^2 + (j/7)^2
    if d <= 1 then
      local v = (-i*0.6 - j*0.9)/8
      put(c, 36+i, 32+j, d > 0.55 and METAL or RED, d > 0.55 and (v > 0.2 and 4 or v > -0.3 and 3 or 2) or (v > 0.1 and 4 or 2))
    end
  end end
  put(c, 34, 30, SKIN, 5); put(c, 35, 29, SKIN, 5)
  for y = 38,52 do for x = 48,71 do
    local v = math.sqrt(((x-61)/11)^2 + ((y-45)/5)^2) + (noise(x,y,541,4)-0.5)*0.5
    if v < 1 then put(c, x, y, SOIL, y < 43 and 4 or y < 47 and 3 or 2) end
  end end
  edge(c); save(c, "wreck_prop_bent_1")
end
do -- cable tangles
  local c = new(56, 30)
  shade_oval(c, 27, 22, 22, 5)
  cable(c, {{2,24},{10,14},{22,10},{30,18},{22,24},{14,18},{24,8},{38,12},{42,22},{32,26},{28,16},{40,8},{50,14},{54,24}}, 2)
  cable(c, {{4,18},{16,24},{30,22},{36,12},{28,6},{18,14},{26,26},{46,24},{52,18}}, 1)
  cable(c, {{8,26},{20,20},{34,24},{44,16},{46,6}}, 4)
  poly(c, {{30,18},{41,15},{44,21},{33,25}}, function(x,y) return SKIN, (y < 19 and 4 or 3) end)
  put(c, 46,5, RED,4); put(c,47,5, RED,4); put(c,46,6,RED,3); put(c,2,24,YEL,2); put(c,3,24,YEL,3); put(c,54,24,RED,4); put(c,54,25,RED,3)
  save(c, "wreck_cables_1")
  local d = new(38, 20)
  shade_oval(d, 18, 15, 15, 3)
  cable(d, {{2,16},{8,8},{18,6},{22,14},{12,16},{10,10},{22,3},{32,8},{36,16}}, 2)
  cable(d, {{4,10},{14,16},{26,14},{28,6},{18,11},{28,17},{34,13}}, 1)
  cable(d, {{6,17},{16,13},{24,10},{34,4}}, 4)
  put(d,34,3,YEL,3); put(d,35,3,YEL,2); put(d,2,16,RED,4); put(d,3,16,RED,3)
  save(d, "wreck_cables_2")
end
