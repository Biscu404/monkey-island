-- Batch 8: Gold Plains plants and all insects (+ hummingbird). Run: aseprite.exe -b --script draw.lua
local dir = "D:\\Monkey Island\\art-lab\\flora\\gold_meadow_lake"
local L = dofile("D:\\Monkey Island\\art-lab\\flora\\flora_lib.lua")
local R = {
  red = L.ramp("4a2418 6e3320 a2592a b48854 d6a878"),
  straw = L.ramp("5a4628 7a6236 9a8448 d9c48f f4eeda"),
  cream = L.ramp("6e5630 a8986a d8cfae f4eeda fdfaee"),
  earth = L.ramp("4a2418 6e3320 8e4a2c ad6a40 cc9060"),
}
local function save(c, name, noshadow) L.save(c, dir, name, {noshadow=noshadow}) end

-- a curved blade from (x,y), h high, leaning; dark foot, light tip
local function blade(c, x, y, h, lean, ramp, lv, thick)
  local px, py = x, y
  for i = 0, h-1 do
    local t = i / math.max(1, h-1)
    px, py = x + lean*t*t, y - i
    local l = lv + (t > 0.7 and 1 or 0) - (t < 0.25 and 1 or 0)
    L.set(c, px, py, ramp, l)
    if thick and t < 0.35 then L.set(c, px+1, py, ramp, l-1) end
  end
  return math.floor(px+0.5), math.floor(py+0.5)
end

---------------------------------------------------------------- red grass, 24x9
local function red_a(w, h, tufts)
  local c = L.new(w, h)
  for i, t in ipairs(tufts) do
    local x, s = t[1], t[2]
    local y = h-1
    blade(c, x, y, math.floor(5*s), -3, R.red, 2, true)
    blade(c, x-1, y, math.floor(3*s), -3, R.red, 3); blade(c, x+3, y, math.floor(4*s), 4, R.red, 2, true)
    blade(c, x+1, y, math.floor(6*s), (i%2==0) and 1 or -1, R.red, 2, true)
    blade(c, x+2, y, math.floor(6*s), 3, R.red, 3)
    local ax, ay = blade(c, x+1, y, math.floor(8*s), (i%2==0) and -2 or 2, R.red, 3)
    local d = (i%2==0) and -1 or 1
    L.set(c, ax+d, ay, R.red, 4); L.set(c, ax+d, ay+1, R.red, 4); L.set(c, ax+2*d, ay+2, R.red, 3)
  end
  return c
end
save(red_a(24, 9, {{3,1},{10,0.8},{18,1}}), "red_grass_a")
save(red_a(24, 9, {{3,1},{10,0.8},{18,1}}), "red_grass_1")
save(red_a(16, 8, {{3,0.9},{10,0.75}}), "red_grass_2")
save(red_a(9, 6, {{3,0.75}}), "red_grass_3")
-- B: wind combed, every blade and head swept one way
do local c = L.new(24, 9)
  for i, x in ipairs({0,2,4,7,9,11,14,16,18}) do
    local hh = ({4,8,6,5,9,7,4,8,6})[i]
    local ax, ay = blade(c, x, 8, hh, 6, R.red, (i%2==0) and 3 or 2, i%2==1)
    L.set(c, ax+1, ay, R.red, 4); L.set(c, ax+2, ay+1, R.red, 4); L.set(c, ax+3, ay+2, R.red, 3)
  end
  save(c, "red_grass_b") end
-- C: curly red sedge, mop heads of looping blades
do local c = L.new(24, 9)
  local function mop(x, s)
    for _, d in ipairs({-1, 1}) do
      for k = 0, 3 do
        local hh, reach = math.floor((3+k*1.5)*s), (8-k*1.6)*s
        for i = 0, 10 do
          local t = i/10
          local xx = x + d*reach*t
          local yy = 8 - hh*math.sin(t*math.pi*0.85)
          L.set(c, xx, yy, R.red, (k==3 and 4) or (k==2 and 3) or 2)
        end
        L.set(c, x + d*reach, 8 - hh*0.45 + 1, R.red, 4)
      end
    end
    L.set(c, x, 8, R.red, 1); L.set(c, x, 7, R.red, 2)
  end
  mop(6, 1); mop(17, 0.85)
  save(c, "red_grass_c") end

---------------------------------------------------------------- beard grass, 14x9
local function head(c, x, y, kind)
  L.set(c,x,y,R.cream,4); L.set(c,x+1,y,R.cream,5); L.set(c,x,y-1,R.cream,5); L.set(c,x+1,y+1,R.cream,3); L.set(c,x-1,y,R.cream,3)
end
local function beard_a(w, h, stems)
  local c = L.new(w, h)
  for _, s in ipairs(stems) do
    local x, hh, lean = s[1], s[2], s[3]
    local ax, ay = blade(c, x, h-1, hh, lean, R.straw, 2)
    head(c, ax, ay+1)
  end
  blade(c, w//2-1, h-1, 4, -3, R.straw, 2); blade(c, w//2+1, h-1, 3, 3, R.straw, 3)
  return c
end
save(beard_a(14, 9, {{2,6,-1},{6,9,-1},{9,7,2},{11,5,1}}), "beard_grass_a")
-- B: long white flags blown sideways
do local c = L.new(14, 9)
  for i, s in ipairs({{2,8},{5,9},{7,6}}) do
    local ax, ay = blade(c, s[1], 8, s[2], 2, R.straw, 2)
    for k = 0, 5 do L.set(c, ax+k, ay + k//3, R.cream, k<2 and 5 or 4) end
    for k = 1, 4 do L.set(c, ax+k, ay + 1 + k//3, R.cream, k<3 and 3 or 2) end
  end
  blade(c, 3, 8, 3, -3, R.straw, 2)
  save(c, "beard_grass_b"); save(c, "beard_grass_1") end
do local c = L.new(9, 8)
  local ax, ay = blade(c, 2, 7, 7, 2, R.straw, 2)
  for k = 0, 4 do L.set(c, ax+k, ay + k//3, R.cream, k<2 and 5 or 4) end
  for k = 1, 3 do L.set(c, ax+k, ay + 1 + k//3, R.cream, 3) end
  blade(c, 3, 7, 3, -3, R.straw, 2)
  save(c, "beard_grass_2") end
-- C: seed clocks, hollow round puffs
do local c = L.new(14, 9)
  local function puff(x, y)
    for _, p in ipairs({{0,-2,5},{-1,-1,5},{1,-1,4},{-2,0,4},{2,0,3},{-1,1,3},{1,1,2},{0,2,2},{0,0,1}}) do L.set(c, x+p[1], y+p[2], R.cream, p[3]) end
  end
  blade(c, 3, 8, 5, 0, R.straw, 2); blade(c, 9, 8, 6, 1, R.straw, 2)
  puff(3, 3); puff(10, 2)
  blade(c, 6, 8, 3, -2, R.straw, 3); blade(c, 7, 8, 4, 2, R.straw, 2)
  save(c, "beard_grass_c") end

---------------------------------------------------------------- termite mounds (FINE)
-- towers: {centre, height, base half width, top half width}; lit left, dark right, soft ridges
local function mound(w, h, towers, grass)
  local c = L.new(w, h)
  for _, t in ipairs(towers) do
    local cx, th, bw, tw = t[1], t[2], t[3], t[4] or 1
    for i = 0, th-1 do
      local f = i/(th-1)
      local half = tw + (bw-tw)*(1-f)^1.4
      if i >= th-2 then half = half - 0.6*(i-th+3) end
      local y = h-2-i
      local x0, x1 = math.floor(cx-half+0.5), math.floor(cx+half+0.5)
      for x = x0, x1 do
        local u = (x-x0)/math.max(1, x1-x0)
        local lv = (u < 0.2 and 4) or (u < 0.55 and 3) or (u < 0.85 and 2) or 1
        -- ridges: a few short vertical grooves that wander slowly
        local g = (x - math.floor(cx) + (i//5)) % 4
        if g == 0 and u > 0.15 and f < 0.85 then lv = lv - 1 end
        if i == th-1 or (i == th-2 and u < 0.5) then lv = 5 end
        L.set(c, x, y, R.earth, lv)
      end
    end
  end
  for _, x in ipairs(grass) do
    blade(c, x, h-1, 3, -2, R.straw, 3); blade(c, x+1, h-1, 5, 0, R.straw, 3); blade(c, x+2, h-1, 3, 2, R.straw, 2)
  end
  return c
end
local mA = function() return mound(22, 30, {{8,28,6},{14,20,6},{5,11,4}}, {0,12,18}) end
save(mA(), "termite_mound_a"); save(mA(), "termite_mound_1")
save(mound(17, 22, {{7,20,5},{12,12,4}}, {0,13}), "termite_mound_2")
save(mound(12, 13, {{6,11,4,2}}, {0,8}), "termite_mound_3")
-- B: one cathedral spire with buttresses
save(mound(22, 30, {{11,29,4,0},{7,17,3},{16,14,3},{3,8,2},{19,7,2},{11,10,8,1}}, {0,17}), "termite_mound_b")
-- C: compass mound, a thin flat slab with a jagged top
do local top = {10,14,19,17,24,22,27,29,25,26,21,23,16,13}
  local c = L.new(22, 30)
  for k, th in ipairs(top) do
    local x = k+3
    for i = 0, th-1 do
      local y = 28-i
      local lv = (k <= 3 and 4) or (k <= 9 and 3) or 2
      if (k%3 == 0) and i < th-3 then lv = lv-1 end
      if i >= th-1 then lv = 5 end
      L.set(c, x, y, R.earth, lv)
    end
  end
  for x = 17, 19 do for i = 0, 5-(x-17)*2 do L.set(c, x, 28-i, R.earth, 1) end end
  for x = 2, 3 do for i = 0, (x-2)*4+2 do L.set(c, x, 28-i, R.earth, 4) end end
  for _, x in ipairs({0,8,16}) do blade(c,x,29,3,-2,R.straw,3); blade(c,x+1,29,5,0,R.straw,3); blade(c,x+2,29,3,2,R.straw,2) end
  save(c, "termite_mound_c") end

---------------------------------------------------------------- insects: every pixel placed by letter
local pal = {
  a="3a2014", b="6e3320", c="a2501f", d="d9772c", e="f2a65a", f="fbe0b0",   -- browns and oranges
  g="24401e", h="3f6b2a", i="6fa83a", j="b4d46a",                           -- greens
  k="1c3050", l="2a5a8a", m="4a90d0", n="8cc4ee", o="d0ecfa",               -- blues
  p="0f4a48", q="17807a", r="2cc4b0", s="a4f0e0",                           -- teals
  t="5a5240", u="8a826a", v="c8c2a8", w="f4eeda", x="ffffff",               -- greys, cream
  y="7a1e28", z="c8383c", A="f07060",                                       -- reds
  B="4a2a66", C="7a4aa8", D="b48ad8",                                       -- violets
  E="b8c8d0", F="e4f2f4",                                                   -- clear wing
  G="d8ff6a", H="f6ffc8", I="7ab83a", J="9ff0c0",                           -- glow
}
local function pic(name, rows)
  local w = 0 for _, r in ipairs(rows) do w = math.max(w, #r) end
  local img = Image(w, #rows, ColorMode.RGB)
  for y, r in ipairs(rows) do
    assert(#r == w, name .. " row " .. y)
    for x = 1, #r do
      local ch = r:sub(x,x)
      if ch ~= "." then assert(pal[ch], name .. " " .. ch); img:drawPixel(x-1, y-1, L.hex(pal[ch])) end
    end
  end
  local s = Sprite(w, #rows, ColorMode.RGB)
  s.cels[1].image = img
  s:saveCopyAs(dir .. "\\" .. name .. ".aseprite")
  s:saveCopyAs(dir .. "\\" .. name .. ".png")
  s:close()
end
local function sub(rows, from, to) local o = {} for i, r in ipairs(rows) do o[i] = (r:gsub(from, to)) end return o end

-- butterflies: open and half shut. M main, K rim, P spot
local open_a = {"KK...KK", "KMM.MMK", "KPMaMPK", ".KMaMK.", ".KMaMK.", "..K.K.."}
local half_a = {".......", "..K.K..", ".KMaMK.", ".KPaPK.", "..MaM..", "..K.K.."}
local open_b = {"K.a.a.K", "KMM.MMK", "KMPaPMK", ".KMaMK.", ".MK.KM.", ".K...K."}
local half_b = {"..a.a..", "..K.K..", "..MaM..", ".KPaPK.", "..MaM..", "..K.K.."}
local open_c = {".KK.KK.", "KPMKMPK", "KMMaMMK", "KKMaMKK", ".KPaPK.", "..K.K.."}
local half_c = {".......", "..K.K..", "..PaP..", ".KMaMK.", ".KMaMK.", "..K.K.."}
local function fly(name, open, half, K, M, P)
  local function col(r) return sub(sub(sub(r, "K", K), "M", M), "P", P) end
  pic(name, col(open)); pic(name .. "_f2", col(half))
end
fly("butterfly_gold_a", open_a, half_a, "b", "d", "f")
fly("butterfly_gold_b", open_b, half_b, "b", "w", "d")
fly("butterfly_gold_c", open_c, half_c, "a", "c", "e")
fly("butterfly_blue_a", open_a, half_a, "l", "n", "o")
fly("butterfly_blue_b", open_b, half_b, "k", "m", "o")
fly("butterfly_blue_c", open_c, half_c, "l", "o", "m")
fly("butterfly_white_a", open_a, half_a, "u", "w", "x")
fly("butterfly_white_b", open_b, half_b, "u", "w", "d")
fly("butterfly_white_c", open_c, half_c, "v", "x", "i")

-- grasshoppers: sit, jump
pic("grasshopper_a", {"...hj", ".iii.", "hb.b.", "b...b"})
pic("grasshopper_a_f2", {"w...hj", ".wiii.", "bbii..", "b....."})
pic("grasshopper_b", {"....hj", ".ddbbi", "dbbbb.", "b..b.."})
pic("grasshopper_b_f2", {"ww....", ".wwAhj", ".dbbb.", "zb...."})
pic("grasshopper_c", {"...ii", "...ih", "..ii.", "hii.i", "h.h.."})
pic("grasshopper_c_f2", {"..iij", ".iih.", "..i..", "hii..", "h...h"})

-- dragonflies from above: open, wings swept. M body, H head, W wing, R wing rim
local d_open = {"....H.H....", "....HMH....", "RWWWWMWWWWR", ".RWWWMWWWR.", "RWWWWMWWWWR", ".....M.....", ".....M.....", ".....M....."}
local d_swept = {"....H.H....", "....HMH....", ".....M.....", "..RWWMWWR..", ".RWWWMWWWR.", "RW...M...WR", ".....M.....", ".....M....."}
local b_open = {"....H.H....", "....HHH....", "RWWWMMMWWWR", ".RWWMMMWWR.", "RWWWMMMWWWR", "....MMM....", ".....M....."}
local b_swept = {"....H.H....", "....HHH....", "....MMM....", "..RWMMMWR..", ".RWWMMMWWR.", "RW..MMM..WR", ".....M....."}
local c_open = {"....H.H....", "....HMH....", "WRRWWMWWRRW", ".RRRWMWRRR.", "..RRWMWRR..", ".....M.....", ".....M.....", ".....M....."}
local c_swept = {"....H.H....", "....HMH....", ".....M.....", "...WWMWW...", ".RRWWMWWRR.", "RRR..M..RRR", ".....M.....", ".....M....."}
local function df(name, open, swept, M, H, W, R2)
  local function col(r) return sub(sub(sub(sub(r, "M", "1"), "H", "2"), "W", "3"), "R", "4") end
  local function paint(r) return sub(sub(sub(sub(col(r), "1", M), "2", H), "3", W), "4", R2) end
  pic(name, paint(open)); pic(name .. "_f2", paint(swept))
end
df("dragonfly_blue_a", d_open, d_swept, "m", "k", "F", "E")
df("dragonfly_blue_b", b_open, b_swept, "n", "k", "F", "E")
df("dragonfly_blue_c", c_open, c_swept, "m", "l", "F", "l")
df("dragonfly_brown_a", d_open, d_swept, "b", "a", "v", "u")
df("dragonfly_brown_b", b_open, b_swept, "c", "a", "F", "u")
df("dragonfly_brown_c", c_open, c_swept, "b", "a", "f", "c")
df("extra_emerald", d_open, d_swept, "q", "i", "F", "E")
df("extra_scarlet", b_open, b_swept, "z", "y", "F", "A")
df("extra_amber", c_open, c_swept, "b", "a", "f", "d")
df("extra_violet", d_open, d_swept, "C", "B", "F", "D")
-- sitting, side view, on a reed tip (the dark last row is the tip)
pic("dragonfly_sit_a", {"..FFFFF..", "...FFFFF.", "kk...FF..", "kkmmmmmmm", "..a.a....", "...hh...."})
pic("dragonfly_sit_b", {"..FFFFF..", "...FFFFF.", "kknnnFF..", "kknnnnnmm", "..a.a....", "...hh...."})
pic("dragonfly_sit_c", {"..Fllll..", "...Fllll.", "ll...ll..", "llmmmmmmm", "..a.a....", "...hh...."})

-- damselflies: flying two frames, sitting with wings shut
pic("damselfly_a", {"k.k....", "FFrF...", ".FrFF..", "..r....", "..q....", "..q....", "..q...."})
pic("damselfly_a_f2", {"k.k....", "..r....", "FFrFF..", "FFrFF..", "..q....", "..q....", "..q...."})
pic("damselfly_a_sit", {"...FFF.", "kFFFF..", "krrqqqq", ".a.a..."})
pic("damselfly_b", {"..k.k..", "...r...", "qqqrqqq", "qrrrrrq", "pqqrqqp", "...r...", "...q..."})
pic("damselfly_b_f2", {"..k.k..", "...r...", "...r...", ".qqrqq.", "qrqrqrq", "pq.r.qp", "...q..."})
pic("damselfly_b_sit", {"..qqqq.", ".qrrrq.", "krrrqp.", "krrrrrr", ".a.a..."})
-- C: a mating pair flying as one heart shaped loop
pic("damselfly_c", {".F.rr.F..", "FFrr.rrFF", ".Frk.krF.", "..rq.mm..", "...qmm...", "....m...."})
pic("damselfly_c_f2", {"...rr....", ".Frr.rrF.", "FFrk.krFF", ".Frq.mmF.", "...qmm...", "....m...."})
pic("damselfly_c_sit", {"...rr..", ".rr..r.", "krk..mm", ".a..mm."})

-- water striders and whirligigs (the dents are ripple pixels on the water)
pic("water_strider_a", {"a.....a", ".a...a.", "..aba..", "..aba..", ".a...a.", "o.....o"})
pic("water_strider_a_f2", {".......", "aa...aa", "..aba..", "..aba..", "aa...aa", "o.....o"})
pic("water_strider_b", {"a.......a", ".a.....a.", "..a.w.a..", "...aba...", "...aba...", "..a...a..", ".a.....a.", "o.......o"})
pic("water_strider_b_f2", {".........", "a.......a", ".aa.w.aa.", "...aba...", "...aba...", ".aa...aa.", "a.......a", "o.......o"})
pic("water_strider_c", {".oo...", "oaxo..", "oaao..", ".oo.oo", "...oxa", "...oaa", "....oo"})
pic("water_strider_c_f2", {"......", ".xa.oo", ".aaoax", "..o.aa", "..oo..", ".oxa..", "..aa.."})

-- fireflies (night only)
pic("firefly_a", {"GH", "IG"}); pic("firefly_a_f2", {"a.", ".I"})
pic("firefly_b", {".G.", "GHG", ".a."}); pic("firefly_b_f2", {"...", ".I.", ".a."})
pic("firefly_c", {"I....", ".J.GH", "...JG"}); pic("firefly_c_f2", {".....", "...aI", "....."})

-- hummingbird (FINE): hover two frames, dart one
pic("hummingbird_a", {"...vv....", "...vvv...", "....vqq..", "...qrqqaa", "..qqCC...", ".pqwC....", "pp.ww...."})
pic("hummingbird_a_f2", {".........", ".....qq..", "...qrqqaa", ".vvqqCC..", "vvvqwC...", ".pp.ww...", "pp......."})
pic("hummingbird_a_dart", {"..vvv.......", "...vvv......", "pp..vqrqq...", ".pppqqqqqaaa", "...pwwCC...."})
pic("hummingbird_b", {"...vv......", "...vvv.....", "....vrr....", "...rsrraaaa", "..qrDD.....", ".q.ww......", "q..q.......", "B...q......", "BB.BB......"})
pic("hummingbird_b_f2", {".....rr....", "...rsrraaaa", ".vvqrDD....", "vvv.ww.....", ".q..q......", "q....q.....", "q....q.....", "B....B.....", "BB..BB....."})
pic("hummingbird_b_dart", {"...vvv.......", "BB..vvv......", "BBqq.vrrr....", "..qqqqrrrraaa", "BBqqqwwDD....", "BB..........."})
-- C: hummingbird hawk moth, an insect that hovers like the bird
pic("hummingbird_c", {"e.....a.a", "ee.....a.", ".ede.ttaa", "..etuut..", "..wtuw...", ".a.w.....", "a.a......"})
pic("hummingbird_c_f2", {"......a.a", ".......a.", "....ttta.", ".eetuut..", "eedtuw...", "eea.w....", "a.a......"})
pic("hummingbird_c_dart", {"ee.......a.", ".eede...a..", "a..etuuttaa", "aa.wtuww...", "a.........."})

---------------------------------------------------------------- wild cards
-- dung beetle pushing its ball (two steps)
pic("wild_beetle", {"..cccc.....", ".cdddcb....", "cddccbbq...", "cdccbbbqq.a", "ccbbbbaqrqa", ".bbbaa.qqa.", "..aa..a.a.."})
pic("wild_beetle_f2", {"..cccc.....", ".ccddcb....", "ccddcbb.q..", "cdddcbbqqqa", "cbccbbaqrqa", ".bbbaa.qqa.", "..aa...a.a."})
-- moon moth, big and pale, long tails
pic("wild_moonmoth", {"..C.....C..", "CC..a.a..CC", "JJJ.www.JJJ", "JJJJJwJJJJJ", ".JJBJwJBJJ.", "..JJJwJJJ..", "...JJ.JJ...", "..JJ...JJ..", "..J.....J..", ".J.......J."})
pic("wild_moonmoth_f2", {"...........", "....a.a....", "..C.www.C..", ".CJJJwJJJC.", ".JJBJwJBJJ.", ".JJJJwJJJJ.", "...JJ.JJ...", "...J...J...", "..JJ...JJ..", "..J.....J.."})
-- mayfly (the swarm is many of these)
pic("wild_mayfly", {"F.F", "FwF", ".w.", "v.v"})
pic("wild_mayfly_f2", {"...", "FwF", "FwF", "v.v"})
print("done")
