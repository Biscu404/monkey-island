-- reeds/cattail, lilies, floating, tallgrass, lowgrass, beach: 6 options each
dofile("D:/Monkey Island/art-lab/4-plants-rivers-and-lake/lib.lua")

local function base(im, cx, w, y, seed, r)
  for i = 1, math.floor(w*0.9) do local x = cx - w/2 + hash(i,1,seed)*w
    blade(im, x, y - (i%2), 2 + hash(i,2,seed)*4, (hash(i,3,seed)-0.5)*5, 0.2, 1, r, 2) end
end
local function shuffle_h(i, k, seed) return hash(k, i, seed) end

-- ---------------------------------------------------------------- reeds and cattails
local function plume(im, x, y, seed, lean, col) -- pale feathery seed head
  local r = col or CREAM
  for k = 0, 6 do
    local w = ({0,1,1,1,1,1,0})[k+1]
    local px = x + (lean or 0) * (6-k) / 4
    put(im, px, y + k - 3, r[3])
    if w > 0 then
      if hash(k, 1, seed) < 0.75 then put(im, px-1, y+k-2, r[4] or r[3]) end
      if hash(k, 2, seed) < 0.6 then put(im, px+1, y+k-1, r[2]) end
    end
  end
  put(im, x + (lean or 0)*1.5, y-4, r[4] or r[3])
end
local function head(im, x, y, lean) -- the brown cattail sausage with its spike
  for k = 0, 6 do local px = x + (lean or 0)*(6-k)/6
    put(im, px, y+k, C"5d3f29") put(im, px+1, y+k, C"2e1f16") end
  put(im, x + (lean or 0), y+1, C"8a623c") put(im, x + (lean or 0), y+2, C"8a623c")
  put(im, x + (lean or 0)*1.3, y-1, C"b48854") put(im, x + (lean or 0)*1.4, y-2, C"b48854")
end

local REED = {
  {r = GROUND, h = {20,28}, bend = 2, lean = 0, t = 3},
  {r = GROUND, h = {17,25}, bend = 10, lean = 8, t = 3},
  {r = GOLD,   h = {17,27}, bend = 4, lean = 1, t = 3.6},
  {r = OLIVE,  h = {16,26}, bend = 4, lean = 0, t = 3, dense = 1.7},
  {r = SAGE,   h = {14,26}, bend = 4, lean = 1, t = 3, broken = true},
  {r = GROUND, h = {8,28}, bend = 5, lean = 1, t = 3.3, young = true},
}
local function reeds(i, cat)
  local o = REED[i]
  local w, h = cat and 24 or 34, cat and 34 or 38
  local H = cat and 0.82 or 1
  local im = new(w, h)
  local cx, foot = w/2, h - 4
  local n = math.floor((cat and 13 or 20) * (o.dense or 1))
  local seed = i*17 + (cat and 5 or 0)
  for k = 1, n do
    local u = hash(k,1,seed)*2-1
    local len = (o.h[1] + hash(k,2,seed)*(o.h[2]-o.h[1])) * H * 0.9
    local reach = u*5 + o.lean * (0.5 + hash(k,3,seed)*0.6) + (cat and 0 or u*2)
    local t = o.t + (u < 0 and 0.7 or -0.4) + (hash(k,4,seed)-0.5)*1.6
    local bx = cx + u*w*0.22 - o.lean*0.5
    blade(im, bx, foot + (k%3) - 1, len, reach, o.bend > 8 and 0.9 or 0.25, (cat and 2 or 1) + (k%5 == 0 and 1 or 0), o.r, t)
    if o.young and k % 4 == 0 then blade(im, bx+1, foot, 6 + k%5, u*3, 0.2, 2, GROUND, 5) end
  end
  if cat and i == 4 then for k = 1, 10 do local u = hash(k,11,seed)*2-1 blade(im, cx + u*5, foot, 12 + k%7, u*11, 0.9, 2, o.r, 3.4 - u) end end
  local heads = cat and (i == 4 and 3 or 5) or 6
  for k = 1, heads do
    local u = (k-0.5)/heads*2-1
    local len = (o.h[1] + 3 + hash(k,6,seed)*(o.h[2]-o.h[1])) * H
    if o.young and k % 2 == 0 then len = len * 0.65 end
    local bx = cx + u*w*0.2 - o.lean*0.5
    local reach = u*4 + o.lean*(0.7 + hash(k,7,seed)*0.4)
    if o.broken and k % 2 == 0 then
      local tx, ty = blade(im, bx, foot, len*0.45, u*2, 0, 1, o.r, 4)
      local d = u < 0 and -1 or 1
      for s = 0, 9 do put(im, tx + d*s*0.8, ty + s*(k == 2 and 1.1 or 0.5), tone(o.r, s < 6 and 4 or 3)) end
    else
      len = math.min(len, foot - 6)
      local tx, ty = blade(im, bx, foot, len, reach, o.bend > 8 and 0.9 or 0.1, 1, o.r, 4)
      local lean = o.lean > 3 and 2 or 0
      if cat then
        if i == 4 then ty = ty + 7 end
        head(im, tx - lean, ty - 4, lean)
        if i == 3 and k % 2 == 1 then -- burst head shedding fluff
          for q = 1, 14 do put(im, tx - 2 + hash(q,k,61)*7, ty - 4 + hash(q,k,62)*7, q%3 == 0 and C"c9c0a6" or C"e6cc90") end
          put(im, tx + 5, ty - 6, C"f4eeda") put(im, tx + 7, ty - 2, C"f4eeda") end
      else plume(im, tx, ty - 1, seed+k, lean, i == 3 and R"8a623c b48854 cebd92 e6cc90" or nil) end
    end
  end
  base(im, cx, w*0.55, h-2, seed, o.r)
  if o.broken then for k = 1, 3 do for s = 0, 7 do put(im, 2 + k*6 + s, h - 2 - (k%2) + (s > 4 and 1 or 0), tone(DRY, s < 3 and 3 or 4)) end
      put(im, 1 + k*6, h-1, C"8bc3b0") end end
  return im
end

-- ---------------------------------------------------------------- water lilies
local function pad(im, cx, cy, rx, ry, r, o)
  o = o or {}
  for y = math.floor(cy-ry-1), math.ceil(cy+ry+1) do for x = math.floor(cx-rx-1), math.ceil(cx+rx+1) do
    local dx, dy = (x-cx)/rx, (y-cy)/ry
    local e = dx*dx + dy*dy + (o.torn and (noise(x,y,2.5,o.torn)-0.5)*0.9 or 0)
    local a = math.atan(dy, dx)
    local notch = math.abs(a - (o.notch or 0.9)) < 0.32 and e > 0.06
    local bite = o.torn and noise(x,y,2,o.torn+3) > 0.74 and e > 0.15
    if e <= 1.05 and not notch and not bite then
      local v = 3.6 - dy*1.1 - dx*0.7
      if e > 0.62 then v = dy < -0.1 and v + 1.2 or (dy > 0.35 and 1.4 or v - 0.6) end
      if o.raised and e > 0.55 and e < 0.75 then v = dy < 0 and 2 or 5 end
      local c = tone(r, v)
      if o.edge and e > 0.66 then c = C(dy < 0 and "a95238" or "5e2a2a") end
      put(im, x, y, c)
    end
  end end
  for k = 1, 3 do local a = 3.4 + k*0.9
    for s = 1, math.floor(rx*0.6) do put(im, cx + math.cos(a)*s, cy + math.sin(a)*s*ry/rx, tone(r, 5)) end end
  for x = math.floor(cx - rx*0.7), math.ceil(cx + rx*0.7) do
    local y = math.floor(cy + ry*math.sqrt(math.max(0, 1-((x-cx)/rx)^2)) + 1.5)
    if not solid(im, x, y) then put(im, x, y, C(o.raised and "3a2028" or "1f4228")) end
  end
end
local FLOWER = {"..c.c..", "c.cbc.c", "bbcabcb", ".bbabb.", "..ddd.."}
local CUP    = {"...c...", ".c.c.c.", ".bcbcb.", ".bbabb.", "..ddd.."}
local BUD    = {"..c..", ".cbb.", ".bbd.", "..d..", "..d.."}
local function fkey(r) return {a = C"ffd56c", b = tone(r, #r-1), c = tone(r, #r), d = tone(r, math.max(1, #r-3))} end

local LILY = {
  {r = GROUND, rx = 8, ry = 4.2, fl = R"75736f a29c8c c9c0a6 f4eeda"},
  {r = GROUND, rx = 8, ry = 4.2, fl = PINK, edge = true},
  {r = GROUND, rx = 11, ry = 5.8, fl = PINK, raised = true},
  {r = OLIVE, rx = 4.5, ry = 2.6, fl = R"75736f a29c8c c9c0a6 f4eeda", crowd = 3},
  {r = SAGE, rx = 8, ry = 4.2, fl = PINK, lotus = true},
  {r = OLIVE, rx = 8, ry = 4.2, fl = YELLOW, torn = true},
}
local function lilyleaf(im, i, x, y, s, k)
  local o = LILY[i]
  pad(im, x, y, o.rx*s, o.ry*s, o.r, {edge = o.edge, raised = o.raised, torn = o.torn and (600+k), notch = ({0.9, 2.5, -0.6, 0.2})[k%4+1]})
end
local function lilies(i) -- sheet 64x30: three leaves, open flower, bud
  local o = LILY[i]
  local im = new(64, 30)
  if o.lotus then
    pad(im, 10, 24, 7.5, 3.8, GROUND, {notch = 2.6})
    for _, p in ipairs({{22,13,1.1},{36,18,0.85}}) do
      for y = p[2], 27 do put(im, p[1], y, C"4a7f32") end
      local rx, ry = 8.5*p[3], 4.8*p[3]
      for yy = -6, 7 do for xx = -10, 10 do
        local e = (xx/rx)^2 + (yy/ry)^2 + (noise(xx+p[1], yy, 3, 66)-0.5)*0.25
        if e <= 1 then local v
          if e > 0.62 then v = yy < 0 and 5.5 or (yy > 1 and 2.4 or 4) else v = (yy < 0 and 2.6 or 3.8) + (xx > 0 and 0.4 or -0.2) end
          put(im, p[1]+xx, p[2]+yy, tone(GROUND, v)) end end end
      for a = 0, 5 do local an = a*1.05 + 0.3
        for q = 1, math.floor(rx*0.55) do put(im, p[1] + math.cos(an)*q, p[2] + math.sin(an)*q*0.55, GROUND[5]) end end
    end
    for y = 16, 27 do put(im, 49, y, C"66785c") put(im, 58, y+4 > 27 and 27 or y+4, C"4a5f4c") end
    stamp(im, 45, 9, {"....c....", "..c.c.c..", ".cbcbcbc.", "cbbcacbbc", ".bbbabbb.", "..dbbbd..", "...ddd..."}, fkey(PINK))
    stamp(im, 56, 14, {"..c..", ".cbc.", ".cbb.", "cbbbd", ".bbd.", "..d.."}, fkey(PINK))
  else
    if o.crowd then
      for k, p in ipairs({{7,21},{15,18},{14,25},{23,23},{24,15},{32,20},{33,27},{6,13},{41,25}}) do lilyleaf(im, i, p[1], p[2], 0.8 + (k%3)*0.15, k) end
    else
      lilyleaf(im, i, 13, 11, 0.8, 1) lilyleaf(im, i, 14, 22, 1.1, 2) lilyleaf(im, i, 33, 18, 0.95, 3)
    end
    stamp(im, 46, 17, FLOWER, fkey(o.fl))
    stamp(im, 56, 17, BUD, fkey(o.fl))
    for x = 46, 52, 2 do put(im, x, 23, C"224860") end
  end
  return im
end

-- ---------------------------------------------------------------- floating things: carpet 48x24, algae, extra
local function carpet(im, ox, oy, i)
  local rnd = rng(700+i)
  local function inside(x, y) return ((x-24)/23)^2 + ((y-12)/11)^2 + (noise(x,y,6,700+i)-0.5)*1.3 < 0.85 end
  for k = 1, ({420, 130, 160, 330, 90, 120})[i] do
    local x, y = math.floor(rnd(1,46)), math.floor(rnd(1,22))
    local ok = inside(x, y)
    if i == 3 then ok = ok and noise(x,y,4,705) > 0.45 end
    if i == 4 then ok = ok or (y < 7 and noise(x,y,5,706) > 0.3) end
    if ok then
      local t = 3 + rnd(-1, 2.2) - (y-12)/10 - (x-24)/30
      local a, b = tone(GROUND, t+1), tone(GROUND, t-1)
      if i == 1 then stamp(im, ox+x, oy+y, {"a", "b"}, {a = a, b = b})
      elseif i == 2 then stamp(im, ox+x, oy+y, {".aa.", "aaab", ".bb."}, {a = a, b = b})
      elseif i == 3 then stamp(im, ox+x, oy+y, {"aa.", "aab"}, {a = a, b = b})
      elseif i == 4 then stamp(im, ox+x, oy+y, {"aab", "bb."}, {a = tone(GOLD, t+0.5), b = tone(OLIVE, t)})
      elseif i == 5 then stamp(im, ox+x, oy+y, {"..a..", "aacaa", ".aab.", ".b.b."}, {a = a, b = b, c = C"a3bd6e"})
      else stamp(im, ox+x, oy+y, {"a.a.a", ".aaa.", "b.a.b", "..b.."}, {a = a, b = b}) end
    end
  end
end
local function algae(im, ox, oy, i)
  local D, M, L = C"1f4542", C"2a574e", C"37685a"
  if i == 1 or i == 3 then
    for y = 0, 23 do for x = 0, 39 do
      local n = noise(x, y, i == 1 and 7 or 4, 710+i) - ((x-20)/26)^2 - ((y-12)/15)^2
      if n > (i == 1 and 0.22 or 0.34) then put(im, ox+x, oy+y, (n > 0.5) and ((x+y)%2 == 0 and M or D) or (n > 0.34 and M or (((x+y)%2 == 0) and M or nil))) end
    end end
  else
    local n = ({0, 9, 0, 26, 11, 9})[i]
    for k = 1, n do
      local x, y = 3 + hash(k,1,720+i)*24, 4 + hash(k,2,720+i)*18
      local len = 10 + hash(k,3,720+i)*14
      for s = 0, math.floor(len) do
        local px = x + s*(i == 6 and 0.55 or 0.8)
        local py = y + math.sin(s*0.35 + k)*(i == 4 and 1 or 2) - (i == 6 and (s/len)^2*9 or 0)
        put(im, ox+px, oy+py, s > len*0.6 and L or M)
        if i == 2 and s < len-3 then put(im, ox+px, oy+py+1, D) end
        if i == 5 then local w = math.floor(2.4*math.sin(math.pi*s/len)+0.5) for q = -w, w do put(im, ox+px, oy+py+q, q < 0 and L or (q > 0 and D or M)) end end
        if i == 6 and s % 3 == 0 then put(im, ox+px+1, oy+py-1, L) put(im, ox+px-1, oy+py+1, D) end
      end
    end
  end
end
local function extra(im, ox, oy, i)
  if i == 1 then stamp(im, ox, oy+3, {"....aaaaa...", "..aaaaacaab.", "daaccccccbbb", "..bbaaaabbb.", "....bbbbb..."}, {a = C"b48854", b = C"8a623c", c = C"e6cc90", d = C"5d3f29"})
  elseif i == 2 then
    for y = 0, 6 do for x = 0, 25 do if not ((x < 2 and (y < 1 or y > 4)) or (x > 22 and y < x-22)) then
      local t = ({4,4,3,3,2,2,1})[y+1] + (noise(x*0.5,y*2,3,730) > 0.65 and -1 or 0)
      put(im, ox+x, oy+3+y, tone(BARK, t)) end end end
    stamp(im, ox, oy+4, {".aa", "abb", "abb", ".aa"}, {a = BARK[4], b = BARK[5]})
    for k = 1, 30 do local x = 5 + math.floor(hash(k,1,731)*17) put(im, ox+x, oy+3+math.floor(hash(k,2,731)*3), tone(GROUND, 3 + k%3)) end
    for x = -1, 26, 2 do put(im, ox+x, oy+10, C"8bc3b0") end
  elseif i == 3 then for k, p in ipairs({{0,3},{7,0},{11,6},{17,2},{4,8},{21,7}}) do
      stamp(im, ox+p[1], oy+p[2], k%2 == 0 and {".aa", "aab"} or {"aa.", ".ab"}, {a = tone(PINK, 4 + k%2), b = PINK[2]}) end
  elseif i == 4 then stamp(im, ox, oy+2, {"..........aaaa..", "......aaaaaaab..", "...aaaacccccbb..", ".aacccccbbbbb...", "cc.bbbbbbb......", "c..............."}, {a = C"f4eeda", b = C"a29c8c", c = C"c9c0a6"})
  elseif i == 5 then for k, p in ipairs({{0,2},{9,6},{15,0}}) do
      stamp(im, ox+p[1], oy+p[2], {"..aaaa...", ".accccab.", "abababbbd", ".bbbbbbdd", "...bbb..."}, {a = BARK[4], b = BARK[3], c = BARK[5], d = BARK[1]}) end
  else
    for k, t in ipairs({{0,9,24,2},{1,4,23,10},{3,12,26,6},{2,7,22,5},{5,3,19,11}}) do
      for s = 0, 30 do local u = s/30 local x, y = t[1] + (t[3]-t[1])*u, t[2] + (t[4]-t[2])*u
        put(im, ox+x, oy+y, tone(BARK, 3 + k%3)) put(im, ox+x, oy+y+1, BARK[1]) end end
    stamp(im, ox+10, oy+3, {".aa.", "aaab"}, {a = GROUND[5], b = GROUND[3]})
  end
end
local function floating(i) -- sheet 130x26
  local im = new(132, 26)
  carpet(im, 0, 1, i) algae(im, 54, 0, i) extra(im, 102, 6, i)
  return im
end

-- ---------------------------------------------------------------- tall grass: patch 40x34 (+ edge 28x20)
local TALL = {
  {r = OLIVE, wid = 3, n = 17, h = {13,27}, reach = 12, bend = 0.7, tip = "e6cc90", goldtip = true},
  {r = SAGE, wid = 2, n = 16, h = {13,24}, reach = 6, bend = 0.2, plumes = 6},
  {r = GROUND, wid = 2, n = 15, h = {18,28}, reach = 2, bend = 0, cane = true},
  {r = GOLD, wid = 1, n = 46, h = {11,26}, reach = 10, bend = 0.4, roots = true},
  {r = BLUEG, wid = 3, n = 18, h = {13,27}, reach = 8, bend = 0.2, fold = true},
  {r = GROUND, wid = 2, n = 24, h = {6,27}, reach = 8, bend = 0.4, seeds = 8},
}
local function tall(i, edge)
  local o = TALL[i]
  local w, h = edge and 28 or 42, edge and 22 or 34
  local S = edge and 0.6 or 1
  local im = new(w, h)
  local cx, foot = w/2, h - 3
  local n = math.floor(o.n * (edge and 0.6 or 1))
  local seed = 800 + i*9 + (edge and 3 or 0)
  for k = 1, n do
    local u = (k-0.5)/n*2-1 + (hash(k,1,seed)-0.5)*0.25
    local back = 1 - ((k*7)%n)/n
    local len = (o.h[1] + hash(k,2,seed)*(o.h[2]-o.h[1])) * S
    local bx, by = cx + u*w*0.24, foot - math.floor(back*3)
    local reach = (u*o.reach + (hash(k,3,seed)-0.5)*6) * S
    local t = (i == 1 and 5.6 or (i == 5 and 5.8 or 4.6)) - back*2.2 - (u > 0.3 and 0.8 or 0)
    if o.cane then
      local tx, ty = blade(im, bx, by, len, reach, 0, 2, o.r, t)
      for y = math.floor(ty), by, 6 do local x = bx + reach*((by-y)/len)^1.7 put(im, x, y, o.r[1]) put(im, x+1, y, o.r[1])
        blade(im, x, y, 3 + k%3, (k%2 == 0 and -6 or 6)*S, -0.2, 2, o.r, t+0.6) end
    elseif o.fold then
      local d = (k % 4 == 0) and -1 or 1
      local tx, ty = blade(im, bx, by, len*0.75, d*2 + u*3, 0, o.wid, o.r, t)
      for s = 0, math.floor(9*S) do for q = 0, (s < 5 and 1 or 0) do put(im, tx + d*s, ty + s*s*0.11 + q, tone(o.r, t + 1.4 - q*2 - (s > 6 and 1 or 0))) end end
    else
      local tx, ty = blade(im, bx, by, len, reach, o.bend, o.wid, o.r, t)
      if o.goldtip then put(im, tx, ty, C"e6cc90") put(im, tx, ty+1, C"cfb660") put(im, tx, ty+2, C"b09a4c") end
    end
  end
  for k = 1, math.floor((o.plumes or o.seeds or 0) * (edge and 0.5 or 1)) do
    local u = (k-0.5)/((o.plumes or o.seeds)*(edge and 0.5 or 1))*2-1
    local len = (18 + hash(k,8,seed)*10)*S
    local tx, ty = blade(im, cx + u*w*0.2, foot-1, len, u*7*S, 0.1, 1, o.r, 5)
    if o.plumes then plume(im, tx, ty, seed+k, u < 0 and -1 or 1, R"8a623c b48854 cebd92 e6cc90")
    else stamp(im, tx-1, ty-2, {".a.", "aab", ".ab", ".b."}, {a = C"cfb660", b = C"8a623c"}) end
  end
  for k = 1, math.floor(w*0.35) do local x = cx + (hash(k,4,seed)-0.5)*w*0.55
    blade(im, x, foot + (k%3), 3 + hash(k,5,seed)*5*S, (hash(k,6,seed)-0.5)*9, 0.2, o.wid > 1 and 2 or 1, o.roots and BARK or o.r, o.roots and 2 or 2.6) end
  return im
end

-- ---------------------------------------------------------------- low grass and flowers: sheet 74x14 (2 tufts 16x9, 3 flowers 12x11)
local LOW = {
  {r = GROUND, kind = "fine", fl = {".c.", "cac", ".b."}},
  {r = GROUND, kind = "clover", fl = {".cc.", "cacb", ".bb."}},
  {r = OLIVE, kind = "broad", fl = {".cc.", "ccbb", "c..b"}},
  {r = GOLD, kind = "dry", fl = {"c.c", ".a.", "b.b"}},
  {r = GROUND, kind = "moss", fl = {"c"}},
  {r = GROUND, kind = "sparse", fl = {".c.c.", "ccacb", ".cab.", "..b.."}},
}
local FCOL = {{"c9c0a6","f4eeda","ffd56c"}, {"c45a2a","ffd56c","803f22"}, {"5a3670","a27cb8","ffd56c"}}
local function tuft(im, i, x, y, n, seed)
  local o = LOW[i]
  if o.kind == "clover" then
    for k = 1, n do local px, py = x + math.floor((hash(k,1,seed)-0.5)*11), y - math.floor(hash(k,2,seed)*4)
      stamp(im, px-1, py-2, {"a.a", ".b.", ".a."}, {a = tone(o.r, 3 + k%3), b = o.r[2]}) end
  elseif o.kind == "moss" then
    for yy = -4, 1 do for xx = -7, 7 do if (xx/7)^2 + ((yy+0.5)/3.6)^2 + (noise(x+xx,y+yy,2,seed)-0.5) < 0.8 then
      put(im, x+xx, y+yy, tone(o.r, 3.2 - yy*0.55 - xx*0.12 + (hash(xx,yy,seed)-0.5)*1.8)) end end end
  else
    for k = 1, n do local u = (k-0.5)/n*2-1
      local h = 2 + hash(k,2,seed)*(o.kind == "broad" and 4 or 5)
      local tx, ty = blade(im, x + u*4, y - (k%2), h, u*(o.kind == "sparse" and 2 or 4), 0.3, o.kind == "broad" and 2 or 1, o.r, o.kind == "dry" and 3 or 3.4 + (u < 0 and 0.6 or -0.4))
      if o.kind == "dry" then put(im, tx, ty, C"cebd92") end
    end
  end
end
local function lowgrass(i)
  local o = LOW[i]
  local im = new(74, 16)
  tuft(im, i, 8, 13, i == 6 and 4 or 8, 900+i)
  tuft(im, i, 24, 13, i == 6 and 3 or 5, 950+i)
  for f = 1, 3 do
    local ox = 34 + (f-1)*14
    local c = FCOL[f]
    local key = {a = C(c[3]), b = C(c[1]), c = C(c[2])}
    local heads = i == 6 and {{5,3}} or (i == 5 and {{2,10},{6,8},{9,11},{4,12},{8,13}} or {{1,4},{6,2},{8,7},{3,8}})
    if i == 5 then tuft(im, i, ox+6, 13, 6, 970+f) else tuft(im, i, ox+6, 14, i == 6 and 2 or 5, 970+f+i) end
    for k, p in ipairs(heads) do
      if i ~= 5 then for y = p[2]+2, 13 do put(im, ox+p[1]+1, y, o.r[3]) end end
      stamp(im, ox+p[1], p[2], (i == 5 and k % 2 == 0) and {"cb"} or o.fl, key)
    end
  end
  return im
end

-- ---------------------------------------------------------------- beach plants: each sheet 3 pictures 30x18
local function oval(im, x, y, rx, ry, r, t) -- a small leaf seen at an angle
  for yy = -math.ceil(ry), math.ceil(ry) do for xx = -math.ceil(rx), math.ceil(rx) do
    local e = (xx/rx)^2 + (yy/ry)^2
    if e <= 1.1 then local v = t - yy/ry*0.8 - xx/rx*0.4 if e > 0.55 and yy > 0 then v = t - 1.6 end
      put(im, x+xx, y+yy, tone(r, v)) end end end
  put(im, x - 1, y - math.floor(ry*0.5), tone(r, t+2))
end
local function beachpic(im, i, ox, p)
  local seed = 1000 + i*10 + p
  local rnd = rng(seed)
  local cx, foot = ox + 15, 15
  local size = ({1, 0.8, 0.6})[p]
  if i == 1 then
    for v = 1, 2 do local dir = v == 1 and -1 or 1
      for s = 0, math.floor(13*size) do
        local x, y = cx + dir*s, 11 + math.sin(s*0.45 + v*2 + p)*2.4
        put(im, x, y, C"5d3f29") put(im, x, y+1, C"9a8d6c")
        if s % 3 == 1 then oval(im, x, y - ((s%2 == 0) and 2 or -1), 2, 1.5, GROUND, 3.6 + rnd(-0.6, 0.8)) end
        if s % 7 == 5 then stamp(im, x-1, y-4, {".c.", "cac", ".b."}, {a = C"ffd56c", b = C"5a3670", c = C"a27cb8"}) end
      end
    end
  elseif i == 2 then
    for k = 1, math.floor(17*size) do local u, v = rnd(-1,1), rnd(0,1)
      local x, y = cx + u*10*size, foot - 1 - v*8*size + math.abs(u)*2
      oval(im, x+1, y+1, 1.6, 2.4, SAGE, 1.4) oval(im, x, y, 1.4, 2.2, SAGE, 3.6 + v*1.6 - u) end
  elseif i == 3 then
    for c, q in ipairs({{-7,0},{6,1},{0,-2}}) do if c <= 4 - p then
      for k = 1, 11 do local u = (k-6)/5
        blade(im, cx + q[1] + u*2, foot + q[2], 5 + rnd(0,7)*size, u*6 + 2, 0.5, 1, GOLD, 3.6 + rnd(-1,1.4)) end end end
  elseif i == 4 then
    for k = 1, math.floor(7*size) + 2 do twig(im, cx, foot, cx + rnd(-10,10)*size, foot - rnd(3,11)*size, BARK[3]) end
    for k = 1, math.floor(62*size) do local u, v = rnd(-1,1), rnd(0,1)
      stamp(im, cx + u*11*size, foot - 2 - v*9*size*(1-u*u*0.6), k%3 == 0 and {"ab"} or {"aa", ".b"},
        {a = tone(SAGE, 3.4 + v*2 - u + rnd(-0.5,0.8)), b = tone(SAGE, 2 + v)}) end
  elseif i == 5 then
    local n = math.floor(9*size) + 2
    for k = 1, n do local u = (k-0.5)/n*2-1
      local x, y = cx + u*10*size, foot - 2 - rnd(0,8)*size*(1-u*u*0.5)
      twig(im, cx, foot, x, y, BARK[3])
      oval(im, x, y, 3, 2.4, REDLF, 3.8 - u + rnd(-0.6, 0.6))
      put(im, x, y, C"873a30") put(im, x+1, y, C"873a30")
      if k % 4 == 0 then oval(im, x+2, y+2, 2, 1.6, R"3a2028 5e2a2a 873a30 a95238 d26f50", 3.4) end
    end
  else
    for k = 1, math.floor(10*size) + 3 do
      local x2, y2 = cx + rnd(-13,13)*size, foot - rnd(1,11)*size
      twig(im, cx + rnd(-2,2), foot, x2, y2, BARK[k%2+3])
      twig(im, (cx+x2)/2, (foot+y2)/2, x2 + rnd(-4,4), y2 + rnd(-1,3), C"8a8676")
      if k % 3 == 0 then oval(im, x2, y2, 2, 1.4, DRY, 4) end
    end
    for y = foot-2, foot+2 do for x = cx-9, cx+9 do
      if ((x-cx-1)/10)^2 + ((y-foot-1)/3)^2 + (noise(x,y,3,seed)-0.5)*0.5 < 0.8 then
        put(im, x, y, C(y < foot and "d9c48f" or ((x+y)%3 == 0 and "ae9468" or "c7ae7c"))) end end end
  end
  for k = 1, 8 do local x = cx + math.floor(rnd(-12,12)*size) put(im, x, foot + 1 + k%2, C"9a8d6c") if k%2 == 0 then put(im, x+1, foot+1, C"ae9468") end end
end
function twig(im, x0, y0, x1, y1, c)
  local n = math.floor(math.max(math.abs(x1-x0), math.abs(y1-y0))) + 1
  for k = 0, n do put(im, x0 + (x1-x0)*k/n, y0 + (y1-y0)*k/n - math.sin(k/n*3.14)*1.2, c) end
end

for i = 1, 6 do
  save("reed_" .. i, reeds(i, false))
  save("cattail_" .. i, reeds(i, true))
  save("lily_" .. i, lilies(i))
  save("float_" .. i, floating(i))
  save("tallgrass_" .. i, tall(i, false))
  save("tallgrass_" .. i .. "_edge", tall(i, true))
  save("lowgrass_" .. i, lowgrass(i))
  local b = new(92, 20)
  for p = 1, 3 do beachpic(b, i, (p-1)*31, p) end
  save("beach_" .. i, b)
end
print("small done")
