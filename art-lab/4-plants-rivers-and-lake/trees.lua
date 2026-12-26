-- willow_1..6 (layers trunk/crown, 3 sway frames), bush_1..6, berry_1..6 (+ _empty), ferns_1..6
dofile("D:/Monkey Island/art-lab/4-plants-rivers-and-lake/lib.lua")
local WIL = R"1c3024 2a4232 3c5634 526a3e 6c7e4a 8c9a58 a3ad66"
local MOSS = R"28342a 3c4a38 56664a 75805a 939a6c"

local function limb(im, pts, w0, w1, seed) -- a thick trunk or branch through points, lit on the left
  local n = #pts - 1
  for s = 1, n do
    local a, b = pts[s], pts[s+1]
    local steps = math.floor(math.max(math.abs(b[1]-a[1]), math.abs(b[2]-a[2]))*2) + 2
    for k = 0, steps do
      local u = k/steps
      local x, y = a[1] + (b[1]-a[1])*u, a[2] + (b[2]-a[2])*u
      local w = w0 + (w1-w0) * ((s-1+u)/n)
      for o = -math.floor(w), math.floor(w) do
        local f = o / math.max(1, w)
        local t = f < -0.55 and 4 or (f < 0.1 and 3 or (f < 0.6 and 2 or 1))
        local furrow = noise((o + math.floor(noise(0, y, 6, seed)*3))*2.6, y*0.35, 4, seed+1)
        if furrow > 0.66 then t = t - 1 elseif furrow < 0.26 then t = t + 1 end
        if math.abs(b[2]-a[2]) > math.abs(b[1]-a[1]) then put(im, x+o, y, tone(BARK, t)) else put(im, x, y+o, tone(BARK, t)) end
      end
    end
  end
end

local function strand(im, x, y, len, drift, sway, t, r, seed) -- one hanging willow strand with paired small leaves
  for k = 0, len do
    local u = k / math.max(1, len)
    local px = x + drift * u + sway * u * u + math.sin(k*0.3 + seed) * 0.5
    local v = t + (u < 0.2 and 1 or 0) - (u > 0.8 and 0 or 0) + (hash(k, seed, 3) < 0.15 and 1 or 0)
    put(im, px, y + k, tone(r, v - 0.6))
    if (k + seed) % 3 == 0 then put(im, px - 1, y + k, tone(r, v + 0.6)) put(im, px - 1, y+k+1, tone(r, v)) end
    if (k + seed) % 3 == 1 then put(im, px + 1, y + k, tone(r, v - 0.2)) put(im, px + 1, y+k+1, tone(r, v - 1)) end
    if k >= len - 1 then put(im, px, y+k+1, tone(r, v + 1)) end
  end
end

-- curtain: a dome at cx,cy (rx,ry) shedding strands
local function curtain(im, c, sway, seed)
  local rnd = rng(seed)
  local r = c.ramp or WIL
  local ground = c.ground or 118
  for layer = 1, 3 do -- back (dark), middle, front (light, upper part)
    local n = math.floor(c.rx * ({0.55, 0.5, 0.36})[layer] * (c.dens or 1))
    for i = 1, n do
      local u = rnd(-1, 1)
      local top = c.cy - c.ry * math.sqrt(1 - u*u)
      local y = top + rnd(0, c.ry * ({1.3, 1.0, 0.8})[layer])
      local x = c.cx + u * c.rx
      local len = math.floor(math.min(rnd(c.len*0.5, c.len), ground - y) )
      if c.gap and math.abs(x - c.cx - c.gap) < 15 then len = math.floor(math.min(len, c.cy - 8 + math.abs(x - c.cx - c.gap)*1.2 - y)) end
      local t = ({2, 3.2, 4.4})[layer] - u*0.9 - (y - c.cy)/c.ry*0.5
      if len > 3 then
        -- a clump of three strands from one anchor
        for j = -1, 1 do
          strand(im, x + j*2, y + math.abs(j)*2, len - math.floor(rnd(0, 8)), u*c.spread + (c.lean or 0) * len/40, sway, t + (j == -1 and 0.5 or 0), r, math.floor(rnd(1, 99)))
        end
      end
    end
    if layer < 3 then clump(im, c.cx, c.cy - c.ry*0.35, c.rx*0.7, c.ry*0.55, r, seed + layer, {mid = layer == 1 and 2.4 or 3.6}) end
  end
  for i = 1, math.floor(c.rx/6) do -- light clumps along the top
    local u = rnd(-0.85, 0.6)
    clump(im, c.cx + u*c.rx, c.cy - c.ry*math.sqrt(1-u*u)*0.75 + rnd(-2, 3), rnd(6, 10), rnd(4, 6), r, seed + 20 + i, {mid = 4.4 - u})
  end
end

local function roots(im, x, w)
  for _, d in ipairs({-1, 1}) do limb(im, {{x + d*w*0.4, 134}, {x + d*(w+5), 139}}, 2.6, 0.6, 7) end
  limb(im, {{x, 134}, {x+2, 140}}, w*0.6, 1, 8)
end
local function footgrass(im, x, w)
  for i = 1, 22 do local gx = x + math.floor((hash(i,1,5)-0.5)*w*5)
    blade(im, gx, 140 + (i%3), 3 + i%4, (i%3)-1, 0.2, 1, GROUND, 3) end
end

local WILLOWS = {
  {c = {{cx=70,cy=40,rx=54,ry=32,len=66,spread=7}}, trunk = {{{70,139},{69,112},{72,86},{70,48}}}, w = {9,4}, branches = {{{71,80},{48,52},{32,46}}, {{71,74},{92,50},{108,48}}}},
  {c = {{cx=54,cy=44,rx=44,ry=27,len=74,spread=-4,lean=-10,ground=136}}, trunk = {{{108,139},{100,112},{78,82},{56,52},{42,40}}}, w = {10,3}, branches = {{{88,96},{80,60},{68,44}}}},
  {c = {{cx=40,cy=42,rx=33,ry=25,len=56,spread=4},{cx=100,cy=34,rx=34,ry=26,len=62,spread=6}}, trunk = {{{68,139},{58,116},{44,86},{40,46}}, {{74,139},{80,112},{96,78},{102,40}}}, w = {7,3}, branches = {{{50,100},{24,60}}, {{92,84},{120,56}}}, split = true},
  {c = {{cx=70,cy=34,rx=30,ry=28,len=88,spread=3,dens=1.2,ground=128}}, trunk = {{{70,139},{72,108},{68,76},{70,26}}}, w = {7,2.5}, branches = {{{70,70},{52,40}}, {{69,62},{88,34}}}},
  {c = {{cx=70,cy=62,rx=58,ry=34,len=62,spread=9,dens=1.35,gap=16,ground=138}}, trunk = {{{66,139},{70,120},{68,100},{70,60}}}, w = {8,4}, branches = {{{69,100},{40,66}}, {{69,94},{104,70}}}},
  {c = {{cx=44,cy=46,rx=28,ry=22,len=54,spread=4,dens=0.9},{cx=92,cy=36,rx=26,ry=20,len=40,spread=5,dens=0.6,ramp=MOSS}}, trunk = {{{72,139},{68,112},{74,84},{66,54},{52,40}}}, w = {10,3}, branches = {{{72,86},{94,46},{112,30}}, {{74,76},{110,62},{126,66}}, {{68,56},{80,26},{78,10}}}, bare = true},
}
local function willows()
  for i, o in ipairs(WILLOWS) do
    local trunk = new(140, 144)
    for k, t in ipairs(o.trunk) do limb(trunk, t, o.w[1], o.w[2], 30 + k + i) end
    for k, b in ipairs(o.branches) do limb(trunk, b, o.w[1]*0.42, 1, 40 + k) end
    for k, t in ipairs(o.trunk) do roots(trunk, t[1][1], o.w[1]) end
    if o.split then for y = 112, 134 do put(trunk, 71 + math.floor(noise(0,y,5,3)*3), y, BARK[1]) end end
    if i == 3 or i == 6 then stamp(trunk, o.trunk[1][2][1]-3, o.trunk[1][2][2]-2, {".aaa.", "abbba", "abbba", ".aaa."}, {a = BARK[4], b = BARK[1]}) end
    outline(trunk, C"2e1f16", true)
    for k, t in ipairs(o.trunk) do footgrass(trunk, t[1][1], o.w[1]) end
    local frames = {}
    for f = 0, 2 do
      local crown = new(140, 144)
      local sway = ({0, 2.2, -1.6})[f+1]
      for k, c in ipairs(o.c) do curtain(crown, c, sway, i*100 + k*13) end
      if o.bare then
        for k = 1, 14 do local x = 56 + k*5 local y = 30 + math.floor(hash(k,2,6)*40)
          strand(crown, x, y, 10 + math.floor(hash(k,3,6)*28), 0, sway*0.6, 2.4, k%2==0 and MOSS or GROUND, k) end
      end
      frames[#frames+1] = {trunk, crown}
    end
    save("willow_" .. i, frames, {"trunk", "crown"})
  end
end

local function twig(im, x0, y0, x1, y1, c)
  local n = math.floor(math.max(math.abs(x1-x0), math.abs(y1-y0))) + 1
  for k = 0, n do put(im, x0 + (x1-x0)*k/n, y0 + (y1-y0)*k/n - math.sin(k/n*3.14)*1.5, c) end
end
local BROAD = {".aaa..", "accaa.", "aaccab", ".abbcb", "..bbbb"}
local TINY = {"aa", "ab"}

local function bush(i, seed)
  local im = new(46, 36)
  if i == 1 then
    clump(im, 13, 25, 11, 8, OLIVE, seed+1, {mid=3.2}) clump(im, 33, 24, 11, 9, OLIVE, seed+2, {mid=2.9})
    clump(im, 23, 19, 12, 10, OLIVE, seed+3, {mid=3.8}) clump(im, 22, 29, 10, 5, OLIVE, seed+4, {mid=2.4})
  elseif i == 2 then
    clump(im, 23, 27, 11, 7, BLUEG, seed, {mid=2.6})
    for k = 1, 46 do local u = hash(k,1,seed)*2-1 local v = hash(k,2,seed)
      local x, y = 23 + u*10*(1-v*0.5), 34 - v*19 + math.abs(u)*3
      leaf(im, x, y, 90 - u*38, 7 + hash(k,3,seed)*5, 3.4, GROUND, 1.6 + v*2.6 - u*0.7) end
  elseif i == 3 then
    clump(im, 23, 25, 13, 8, BLUEG, seed, {mid=2})
    local L = {{23,28,168,17},{23,28,12,17},{21,25,140,16},{26,25,42,16},{20,30,198,14},{27,30,-18,14},{23,23,105,15},{24,27,68,14},{22,31,235,10},{25,31,-60,11},{23,28,122,13}}
    for k, l in ipairs(L) do leaf(im, l[1], l[2], l[3], l[4], 8, GROUND, 2.4 + (l[3] > 60 and 1 or 0) + (l[3] > 90 and l[3] < 180 and 0.8 or 0), true, l[3] > 60 and l[3] < 120 and 1 or 4) end
  elseif i == 4 then
    clump(im, 23, 22, 17, 12, OLIVE, seed, {mid=3.3, shape=TINY, n=170})
    clump(im, 14, 25, 9, 8, OLIVE, seed+1, {mid=3, shape=TINY, n=60}) clump(im, 33, 26, 9, 7, OLIVE, seed+2, {mid=2.6, shape=TINY, n=55})
    for y = 22, 34 do for x = 18, 32 do if ((x-25)/6)^2 + ((y-31)/8)^2 + (noise(x,y,3,seed)-0.5)*0.6 < 1 then
      put(im, x, y, ((x-26)^2/9 + (y-32)^2/20 < 1) and C"121f1f" or C"203426") end end end
    twig(im, 23, 34, 21, 27, BARK[2]) twig(im, 27, 34, 30, 26, BARK[1])
  elseif i == 5 then
    for _, t in ipairs({{27,33,38,14},{29,28,43,22},{33,22,36,10},{35,25,44,29},{26,33,31,12},{34,20,41,17},{30,30,42,31}}) do
      twig(im, t[1], t[2], t[3], t[4], BARK[3]) twig(im, t[1]+1, t[2], t[3]+1, t[4], BARK[2]) put(im, t[3], t[4], C"c9c0a6") end
    clump(im, 15, 23, 12, 10, OLIVE, seed, {mid=3.3}) clump(im, 22, 28, 10, 6, OLIVE, seed+1, {mid=2.7})
    clump(im, 28, 32, 4, 2.5, DRY, seed+2, {mid=2.4})
  else
    clump(im, 16, 24, 12, 9, OLIVE, seed, {mid=3.1}) clump(im, 30, 23, 11, 10, OLIVE, seed+1, {mid=3.3}) clump(im, 23, 27, 13, 6, OLIVE, seed+2, {mid=2.5})
    for _, f in ipairs({{11,20},{19,17},{29,15},{36,22},{24,24},{15,27}}) do
      stamp(im, f[1], f[2], {".a.a.", "abcba", ".bbb.", "..d.."}, {a = RED[5], b = RED[4], c = C"e6cc90", d = RED[3]}) end
  end
  for k = 1, 9 do blade(im, 9 + k*3 + hash(k,8,seed)*2, 35, 2 + k%3, (k%3)-1, 0.2, 1, GROUND, 2.6) end
  return im
end

local function cluster(im, x, y, r, n, hang) -- berries: each 2x2 with a glint
  for k = 1, n do
    local bx, by
    if hang then bx, by = x + ((k%3)-1)*2 + (k > 3 and 1 or 0), y + math.floor((k-1)/2)*2
    else bx, by = x + ((k-1)%3)*3 - 3, y + ((k-1)//3)*2 + (k%2) end
    stamp(im, bx, by, {"cb", "ba"}, {a = r[1], b = r[3], c = r[5] or r[#r]})
    put(im, bx+1, by+2, r[1])
  end
end

local function berry(i, full)
  local im = new(40, 32)
  if i == 1 then
    clump(im, 13, 20, 11, 9, OLIVE, 501) clump(im, 27, 19, 11, 10, OLIVE, 502) clump(im, 20, 25, 13, 6, OLIVE, 503, {mid=2.6})
    if full then for _, p in ipairs({{8,19},{16,13},{26,14},{31,21},{20,22},{12,25}}) do cluster(im, p[1], p[2], RED, 5, true) end end
  elseif i == 2 then
    clump(im, 20, 25, 10, 5, OLIVE, 511, {mid=2.6})
    local A = {{-17,11},{-12,21},{-4,25},{6,24},{14,19},{18,9},{-8,16},{10,15}}
    for k, a in ipairs(A) do
      for s = 0, 26 do local u = s/26
        local x, y = 20 + a[1]*u, 30 - a[2]*math.sin(u*2.1)
        put(im, x, y, BARK[3])
        if s % 3 == 1 then stamp(im, x-1, y-2 + (s%2)*2, {"aa.", ".ab"}, {a = tone(OLIVE, 4 + (a[1] < 0 and 1 or 0)), b = OLIVE[2]}) end
        if full and s > 8 and s % 5 == 2 then stamp(im, x-1, y+1, {"cb", "ba"}, {a = RED[2], b = RED[4], c = RED[5]}) end
      end
    end
  elseif i == 3 then
    clump(im, 11, 25, 10, 6, OLIVE, 521) clump(im, 29, 25, 10, 6, OLIVE, 522) clump(im, 20, 23, 13, 7, OLIVE, 523, {mid=3.7})
    if full then for _, p in ipairs({{9,19},{18,16},{27,19},{15,21},{33,23},{23,22}}) do cluster(im, p[1], p[2], RED, 4) end end
  elseif i == 4 then
    clump(im, 14, 19, 11, 10, BLUEG, 531) clump(im, 27, 22, 11, 8, BLUEG, 532) clump(im, 20, 14, 8, 8, BLUEG, 533, {mid=4}) clump(im, 20, 26, 13, 5, BLUEG, 534, {mid=2.4})
    if full then for _, p in ipairs({{9,17},{19,10},{28,19},{15,23},{24,26},{33,24},{21,18}}) do cluster(im, p[1], p[2], VIOLET, 4, true) end end
  elseif i == 5 then
    for _, t in ipairs({{20,31,5,13},{20,31,11,6},{21,31,21,4},{21,31,31,8},{22,31,36,17},{19,31,4,23},{22,31,35,26}}) do
      twig(im, t[1], t[2], t[3], t[4], BARK[3]) twig(im, t[1]+1, t[2], t[3]+1, t[4], BARK[1])
      for k = 1, 7 do local u = k/8 local x, y = t[1] + (t[3]-t[1])*u, t[2] + (t[4]-t[2])*u
        put(im, x + (k%2==0 and -2 or 2), y, C"c9c0a6") put(im, x + (k%2==0 and -1 or 1), y+1, BARK[4]) end
    end
    for k, p in ipairs({{8,15},{13,9},{21,6},{29,10},{34,18},{9,23},{31,25},{20,17},{15,26},{25,23}}) do
      clump(im, p[1], p[2], 4.5, 3.5, SAGE, 540+k, {n=9, airy=true, mid=2.6}) end
    if full then for _, p in ipairs({{7,16},{14,11},{22,8},{30,12},{33,19},{19,19},{11,24},{26,24}}) do cluster(im, p[1], p[2], ORANGE, 3) end end
  else
    for y = 10, 31 do for x = 3, 37 do
      local e = ((x-21)/16)^2 + ((y-25)/13)^2 + (noise(x,y,5,551)-0.5)*0.55
      if e < 1 and y < 31 then
        local t = 3.6 - (x-21)/11 - (y-22)/6
        if noise(x,y,4,552) > 0.66 then t = t - 1.2 end
        put(im, x, y, tone(STONE, t)) end
    end end
    outline(im, INK, true)
    for x = 6, 34 do put(im, x, 29 - math.sin((x-6)/9)*8 - x*0.25, BARK[2]) end
    for k, p in ipairs({{8,27},{11,21},{17,18},{23,16},{29,17},{34,22},{33,28},{15,26}}) do
      clump(im, p[1], p[2], 5.5, 4, OLIVE, 560+k, {n=12, airy=true, mid=3.8 - (p[1]-20)/14}) end
    if full then for _, p in ipairs({{9,23},{17,17},{26,15},{32,21},{13,26},{33,28}}) do cluster(im, p[1], p[2], RED, 4, true) end end
  end
  for k = 1, 8 do blade(im, 7 + k*3 + hash(k,9,i)*2, 31, 2 + k%3, (k%3)-1, 0.2, 1, GROUND, 2.6) end
  return im
end

-- a family of three: a = fern (28x14), b = big leaf (30x26), c = ground leaf (13x10), one sheet 80x28
local function frond(im, x, y, ang, len, droop, t, r, leaflet)
  local a = math.rad(ang)
  for s = 0, math.floor(len) do
    local u = s/len
    local px, py = x + math.cos(a)*s, y - math.sin(a)*s + droop*u*u
    local l = math.floor(leaflet*(1-u*0.7) + 0.5)
    if s % 2 == 1 then
      local nx, ny = math.sin(a), math.cos(a)
      for k = 1, l do
        put(im, px - nx*k + math.cos(a)*k*0.6, py - ny*k + k*0.2, tone(r, t + 1 - (k == l and -0.6 or 0)))
        put(im, px + nx*k + math.cos(a)*k*0.6, py + ny*k + k*0.35, tone(r, t - 0.9))
      end
    end
    put(im, px, py, tone(r, t + (u > 0.6 and 1 or 0)))
  end
end

local function plant(im, i, x, y, big, seed)
  local s = big
  local function arch(list, f) for k, a in ipairs(list) do f(k, a) end end
  if i == 1 then
    arch({75, 105, 40, 140, 12, 168, 58, 122, 90, 27, 153, 66, 114}, function(k, a)
      frond(im, x, y-1, a, (7 + (k%3)*2)*s, (a < 60 or a > 120) and 5*s or 2*s, (k < 3 and 2.2 or 3) + (k%2)*0.6 + (a > 90 and 0.6 or -0.4), GROUND, 4*s) end)
  elseif i == 2 then
    arch({90, 140, 40, 172, 8, 115, 62}, function(k, a)
      leaf(im, x, y-1, a, (k == 1 and 13 or 11)*s, 7.5*s, GROUND, 2.6 + (a > 90 and 0.8 or 0), true, (a > 60 and a < 120) and 0 or 3*s, seed+k) end)
  elseif i == 3 then
    arch({90, 108, 72, 128, 52, 148, 30, 165, 98}, function(k, a)
      leaf(im, x + (a-90)*-0.03, y, a, (16 - math.abs(a-90)*0.07 + (k%2)*2)*s, 3.2*s, GROUND, 2.2 + (a > 90 and 1.2 or 0) + (k%2)*0.5, true, math.abs(a-90)*0.05*s) end)
  elseif i == 4 then
    local P = {{-8,-7,200},{7,-9,-20},{-2,-13,255},{-5,-3,190},{6,-3,-10},{2,-6,285}}
    for _, k in ipairs({3,2,1,6,4,5}) do local p = P[k]
      local lx, ly = x + p[1]*s, y + p[2]*s
      twig(im, x, y, lx, ly, GROUND[2])
      leaf(im, lx - math.cos(math.rad(p[3]))*3*s, ly + math.sin(math.rad(p[3]))*3*s, p[3], 8*s, 7.5*s, GROUND, 2.6 + (p[1] < 0 and 1 or 0) + (k == 3 and 0.4 or 0), true) end
  elseif i == 5 then
    for k, d in ipairs({{-7,9},{6,11},{0,14},{-3,7},{9,6}}) do
      local tx, ty = x + d[1]*s, y - d[2]*s
      twig(im, x, y, tx, ty, GROUND[3]) twig(im, x+1, y, tx+1, ty, GROUND[2])
      local dir = d[1] < 0 and -1 or 1
      for j = 0, 16 do local a = -1.6 + j*0.36 local rr = (3.6 - j*0.19)*s
        put(im, tx + dir*(rr*math.cos(a)*-1 + 2*s), ty + rr*math.sin(a) + 1, tone(GROUND, 5 - j*0.15))
        if j < 9 then put(im, tx + dir*(rr*math.cos(a)*-1 + 2*s), ty + rr*math.sin(a) + 2, GROUND[3]) end end
    end
    frond(im, x, y, 165, 9*s, 3, 2.4, GROUND, 2) frond(im, x, y, 15, 9*s, 3, 2.2, GROUND, 2)
  else
    arch({95, 135, 45, 165, 15, 70}, function(k, a)
      leaf(im, x, y-1, a, (k == 1 and 17 or 14)*s, 9*s, GROUND, 2.5 + (a > 90 and 0.9 or 0), true, math.abs(a-90)*0.07*s)
      local r = math.rad(a)
      for j = 1, 4 do local u = 0.24 + j*0.15 + hash(k,j,seed)*0.08
        local cx, cy = x + math.cos(r)*14*s*u, y - 1 - math.sin(r)*14*s*u + math.abs(a-90)*0.07*s*u*u
        for q = 0, math.floor(5*s) do put(im, cx + math.sin(r)*q + math.cos(r)*q*0.5, cy + math.cos(r)*q - math.sin(r)*q*0.3, 0x00000000) end
      end end)
  end
end

local function ferns(i)
  local im = new(80, 30)
  plant(im, i, 17, 27, 1.15, 11)
  plant(im, i, 50, 28, 1.4, 23)
  plant(im, i, 72, 28, 0.6, 37)
  return im
end

willows()
for i = 1, 6 do
  save("bush_" .. i, bush(i, 100*i))
  save("berry_" .. i, berry(i, true))
  save("berry_" .. i .. "_empty", berry(i, false))
  save("ferns_" .. i, ferns(i))
end
print("trees done")
