-- Old Forest and Pale Wood (batch 7). Tones placed by hand. Run: aseprite.exe -b --script draw.lua
local dir = "D:\\Monkey Island\\art-lab\\flora\\old_forest_pale_wood"
local L = dofile("D:\\Monkey Island\\art-lab\\flora\\flora_lib.lua")

local R = {
  leaf = L.ramp("1a3a2c 2f5f2c 4a7f32 709552 8aab60 b4cc74"),
  red = L.ramp("5e2620 a95238 d26f50 eb9638 f8c468"),
  wood = L.ramp("2e1f16 453120 5d3f29 8a623c b48854 d8bc8a"),
  cap = L.ramp("5a4c40 8a7c6a b0a490 d4ccba ecE6d6"),
  glow = L.ramp("3f6a50 6aa878 8ccc94 bfe8b0 e4fad8"),
  white = L.ramp("7d8a78 aab4a0 cbd0c2 eae8da fbf8ec"),
  brown = L.ramp("4a2c22 6e4430 9a6a48 c2946a"),
  bark = L.ramp("6e4a3a a87868 cfa090 e2c8b0 f2e6cc fbf4e2"),
  pink = L.ramp("6e3a3a 9a5c4c b98470 d8ac90 eccdb0"),
  blue = L.ramp("1e3a5a 2a5478 3f7fb0 6fb2d6 b4e2ee"),
  stone = L.ramp("3c423a 565e50 737a66 939a80 b8bc9c"),
  bird = L.ramp("24262a 3c3e42 6a6c6e c8c6ba ece8d8"),
  tan = L.ramp("6e4c30 9a7a4c cda86c e8cc98"),
  cap2 = L.ramp("5a2a24 8a3a2c a95238"),
}
-- letter map for hand pictures
local map = {}
local function tones(chars, ramp) for i = 1, #chars do if chars:sub(i,i) ~= "-" then map[chars:sub(i,i)] = {ramp, i} end end end
tones("abcdef", R.leaf); tones("ABCDE", R.red); tones("stuvwx", R.wood); tones("klmno", R.cap)
tones("GHIJK", R.glow); tones("12345", R.white); tones("6789", R.brown); tones("!@#$%^", R.bark)
tones("PQRST", R.pink); tones("UVWXY", R.blue); tones("ghij-", R.stone); tones("pqr{}", R.bird); tones("yzZ&", R.tan); tones("<=>", R.cap2)

local function put(c, rows, x0, y0)
  for y, r in ipairs(rows) do for x = 1, #r do
    local m = map[r:sub(x,x)]
    if m then L.set(c, (x0 or 0)+x-1, (y0 or 0)+y-1, m[1], m[2]) end
  end end
end
local function pic(rows, w, h)
  local mw = 0 for _, r in ipairs(rows) do mw = math.max(mw, #r) end
  w, h = w or mw, h or #rows
  local c = L.new(w, h)
  put(c, rows, (w-mw)//2, h-#rows)
  return c
end

-- a broad paddle leaf along a curve: lit half upper left, darker half, pale midrib
local function paddle(c, x0,y0, mx,my, x1,y1, hw, lit, rib)
  local px = {}
  for i = 0, 60 do
    local t = i/60
    local x = (1-t)^2*x0 + 2*(1-t)*t*mx + t*t*x1
    local y = (1-t)^2*y0 + 2*(1-t)*t*my + t*t*y1
    local dx = 2*(1-t)*(mx-x0) + 2*t*(x1-mx)
    local dy = 2*(1-t)*(my-y0) + 2*t*(y1-my)
    local n = math.max(0.001, math.sqrt(dx*dx+dy*dy))
    local nx, ny = -dy/n, dx/n
    if nx + ny > 0 then nx, ny = -nx, -ny end -- n points to the light
    local w = t < 0.22 and 0 or hw*math.sin(math.pi*((t-0.22)/0.78)^0.75)
    for k = -12, 12 do
      local s = k/12*w
      local X, Y = math.floor(x+nx*s+0.5), math.floor(y+ny*s+0.5)
      local lv = s > 0.4 and lit or lit-1
      if math.abs(s) > w-0.75 and s < 0 then lv = lit-2 end
      px[Y*200+X] = {X, Y, lv}
    end
    px[math.floor(y+0.5)*200+math.floor(x+0.5)] = {math.floor(x+0.5), math.floor(y+0.5), rib or (t < 0.22 and lit-1 or lit+1)}
  end
  for _, p in pairs(px) do L.set(c, p[1], p[2], R.leaf, p[3]) end
end

local P = {}
-- ===== 1. HELICONIA =====
local claw_down = { -- zigzag hanging flower: red claws left and right, orange edges
  ".b.",".b.","ED.",".bE","..D","BDE","ED.","DCB",".bDE","..BD",".ED","CB." }
local function hang(c, x, y, n)
  local parts = { {"EEC","BCC"}, {"CEE","CCB"} }
  L.set(c, x, y-1, R.leaf, 5); L.set(c, x, y, R.leaf, 5)
  for i = 0, n-1 do
    local yy = y+1+i*3
    L.set(c, x, yy, R.leaf, 5); L.set(c, x, yy+1, R.leaf, 5); L.set(c, x, yy+2, R.leaf, 5)
    if i % 2 == 0 then put(c, {"DCC.", ".CBD", "..B."}, x-3, yy) else put(c, {".CCD", "DBC.", ".B.."}, x, yy) end
  end
  L.set(c, x, y+1+n*3, R.red, 5)
end
local c = L.new(24,24) -- A: paddles with two hanging flowers
paddle(c, 11,22, 10,6, 17,0, 4, 4)
paddle(c, 11,22, 2,10, 0,8, 3.4, 5)
paddle(c, 12,22, 20,8, 23,12, 3.4, 3)
paddle(c, 11,22, 4,17, 1,20, 2.4, 3)
paddle(c, 12,22, 18,17, 22,21, 2.4, 4)
hang(c, 8, 8, 4); hang(c, 17, 11, 3)
L.line(c, 11,22, 8,7, R.leaf, 4); L.line(c, 12,22, 17,10, R.leaf, 4)
P.heliconia_a = c; P.heliconia_1 = c
c = L.new(24,24) -- B: one giant flower chain off an arching stalk, few big torn leaves
paddle(c, 6,22, 2,4, 9,1, 4, 4)
paddle(c, 6,22, 0,14, 0,19, 2.8, 5)
paddle(c, 7,22, 14,16, 22,20, 2.6, 3)
L.line(c, 6,22, 9,6, R.leaf, 4); L.line(c, 9,6, 13,3, R.leaf, 4); L.line(c, 13,3, 17,4, R.leaf, 5)
for i, q in ipairs({ {14,5,1},{18,7,-1},{15,10,1},{19,13,-1},{16,16,1} }) do
  if q[3] == 1 then put(c, {"DDCCC.", ".CCBBD", "...BB."}, q[1]-4, q[2]) else put(c, {".CCCDD", "DBBCC.", ".BB..."}, q[1]-1, q[2]) end
end
L.line(c, 17,4, 17,18, R.leaf, 5); put(c, {".E","E.","D."}, 16, 19)
P.heliconia_b = c
c = L.new(24,24) -- C: torch ginger: pale-rimmed flame heads on bare canes, narrow leaves
local function torch(c, x, y) put(c, {"...E...", ".D.D.D.", ".DCDCD.", "DCBDBCD", ".DCBCD.", "DBBCBBD", ".AABAA."}, x-3, y) end
paddle(c, 12,22, 2,14, 0,11, 2.2, 4); paddle(c, 12,22, 22,14, 23,9, 2.2, 3)
paddle(c, 12,22, 5,18, 1,21, 1.8, 3); paddle(c, 12,22, 19,18, 23,21, 1.8, 4)
L.line(c, 11,22, 7,9, R.leaf, 4); L.line(c, 12,22, 16,7, R.leaf, 4); L.line(c, 12,22, 12,14, R.leaf, 5)
torch(c, 6,3); torch(c, 16,1); torch(c, 12,10)
P.heliconia_c = c
c = L.new(17,19)
paddle(c, 8,17, 7,4, 12,0, 3, 4); paddle(c, 8,17, 1,8, 0,8, 2.5, 5); paddle(c, 9,17, 14,7, 16,11, 2.4, 3)
paddle(c, 9,17, 13,13, 16,16, 1.8, 4)
hang(c, 6, 6, 3); L.line(c, 8,17, 6,5, R.leaf, 4)
P.heliconia_2 = c
c = L.new(11,14)
paddle(c, 5,12, 4,3, 8,0, 2.4, 4); paddle(c, 5,12, 0,7, 0,8, 1.8, 5); paddle(c, 6,12, 9,8, 10,11, 1.6, 3)
hang(c, 5, 4, 2)
P.heliconia_3 = c

-- ===== 2. BROMELIAD (sits on trunks and logs; drawn from the side and from above) =====
P.bromeliad_a = pic({ -- rosette, red heart, side view
"f...........f",
"ee....D....ee",
".dd..DC...dd.",
"f.cd.DCD.dc.f",
"ee.ccCBDcc.ee",
".dddcBBBcddd.",
"...ccbBbcc...",
"..dd.bbb.cc..",
".....bab....."},13,9)
P.bromeliad_b = pic({ -- tall flower sword from a tight urn
"......D......",
".....DC......",
"e....DCD...f.",
".d...CB...ee.",
".cd..DB..dd..",
"..cd.CB.dd...",
"f..cdCBdc..ef",
".ddccbbbccdd.",
"....abbba...."},13,9)
P.bromeliad_c = pic({ -- hanging beard: rosette with long silver-green trails
"f.f.....f..f.",
".eff.e.ffee..",
"..deffffed...",
"...cdDCdc....",
"..d.cddc.d...",
"..e..e.c..e..",
".e..e..d..e..",
".....e..e....",
"....e...e...."},13,9)
P.bromeliad_1 = P.bromeliad_a
P.bromeliad_top_1 = pic({
"......f......",
"..ff..e..ff..",
"...ee.e.ee...",
"....dDCDd....",
"ffeedCDCdeeff",
"....cBCBc....",
"...cc.b.cc...",
"..bb..b..bb..",
"......a......"},13,9)
P.bromeliad_2 = pic({
"f........f",
"ee..DC..ee",
".dd.DC.dd.",
"..cdCBdc..",
"ee.cBBc.ee",
".dccbbccd.",
"...abba...",
".........."},10,8)
P.bromeliad_3 = pic({
"f.....f",
".e.D.e.",
"f.dCd.f",
".dcBcd.",
"..bbb..",
"...a..."},7,6)
P.bromeliad_top_2 = pic({
"....f.....",
".ff.e.ff..",
"...dDd....",
"ffedCDdeff",
"...cBc....",
".bb.b.bb..",
"....a.....",
".........."},10,8)
P.bromeliad_top_3 = pic({
"...f...",
".e.e.e.",
"..dDd..",
"feCCCef",
"..cbc..",
".b.a.b."},7,6)

-- ===== 3. GLOW SHROOM (letters: k..o cap, G..K night) =====
P.glow_shroom_a = pic({ -- row of round caps on a rotten stick
"..noo.....",
".mnnnm.no.",
".lkkkllnnm",
"noo.l..lk.",
"mkl.l..l..",
"tvuvvuvuvt"})
P.glow_shroom_b = pic({ -- tall thin bonnets, pointed
"...o......",
"..nnm..o..",
".nmmml.nm.",
"..kl..mmll",
"o..l...l..",
"tvuvvuvvut"})
P.glow_shroom_c = pic({ -- stair of flat ears up a broken stub
"....nooon.",
"....kkklt.",
".nooon.vu.",
"..kkklvut.",
"nooon.vut.",
".kklsvvuts"})
P.glow_shroom_1 = P.glow_shroom_a
P.glow_shroom_2 = pic({
".noo..",
"mkkkno",
"..l.lk",
"tvuvvt"})

-- ===== 4. SWAMP ORCHID =====
local function bloom(c, x, y, v) -- white outside, soft brown inside
  if v == 1 then put(c, {".5.", "585", "4.4"}, x, y)
  elseif v == 2 then put(c, {"5.5", ".8.", "575"}, x, y)
  else put(c, {"5.", "58"}, x, y) end
end
local function fold(c, x0,y0, mx,my, x1,y1, hw, lit) paddle(c, x0,y0, mx,my, x1,y1, hw, lit, lit-2) end
c = L.new(14,17)
fold(c, 6,15, 0,8, 0,10, 1.8, 4); fold(c, 7,15, 12,7, 13,11, 1.8, 3); fold(c, 6,15, 2,13, 0,15, 1.2, 3); fold(c, 7,15, 11,13, 13,14, 1.2, 4)
L.line(c, 7,15, 7,3, R.leaf, 2)
bloom(c,5,0,1); bloom(c,8,3,2); bloom(c,3,4,1); bloom(c,8,7,1); bloom(c,4,8,3)
P.swamp_orchid_a = c
c = L.new(14,17) -- B: a great arching spray
fold(c, 3,15, 0,6, 3,4, 2.2, 4); fold(c, 4,15, 11,9, 13,13, 2.2, 3); fold(c, 3,15, 7,12, 11,15, 1.2, 4)
L.line(c, 3,15, 4,3, R.leaf, 2); L.line(c, 4,3, 8,1, R.leaf, 2); L.line(c, 8,1, 12,3, R.leaf, 2)
bloom(c,4,0,2); bloom(c,8,2,1); bloom(c,11,4,2); bloom(c,10,8,1); bloom(c,5,4,3)
P.swamp_orchid_b = c
c = L.new(14,17) -- C: lantern orchid: white closed bells hanging from a bent cane
fold(c, 9,15, 14,8, 13,9, 1.8, 3); fold(c, 8,15, 3,12, 0,15, 1.8, 4); fold(c, 9,15, 12,13, 13,15, 1.2, 4)
L.line(c, 9,15, 9,3, R.leaf, 2); L.line(c, 9,3, 6,1, R.leaf, 2); L.line(c, 6,1, 2,3, R.leaf, 2)
for _, q in ipairs({{0,4},{4,3},{2,9},{8,6}}) do put(c, {".c.", "454", "555", "373"}, q[1], q[2]) end
P.swamp_orchid_c = c
P.swamp_orchid_1 = P.swamp_orchid_a
c = L.new(9,14)
fold(c, 4,12, 0,7, 0,8, 1.3, 4); fold(c, 5,12, 8,7, 8,10, 1.3, 3)
L.line(c, 4,12, 4,3, R.leaf, 2); bloom(c,3,0,1); bloom(c,5,3,2); bloom(c,1,5,3)
P.swamp_orchid_2 = c

-- ===== 5. WATER FERN: upright, single feathered, new fronds pink-bronze =====
local function frond(c, x0,y0, mx,my, x1,y1, len, ramp, lit)
  local i = 0
  local n = 30
  for k = 0, n do
    local t = k/n
    local x = (1-t)^2*x0 + 2*(1-t)*t*mx + t*t*x1
    local y = (1-t)^2*y0 + 2*(1-t)*t*my + t*t*y1
    local X, Y = math.floor(x+0.5), math.floor(y+0.5)
    L.set(c, X, Y, ramp, lit-1)
    if k % 5 == 0 and t > 0.15 and t < 0.92 then -- leaflet pairs with gaps between
      local ln = math.max(1, math.floor(len*(1-t*0.6)+0.5))
      for s = 1, ln do
        L.set(c, X-s, Y-(s>1 and 1 or 0), ramp, lit+(s==ln and 1 or 0))
        L.set(c, X+s, Y-(s>1 and 1 or 0), ramp, lit-1+(s==ln and 1 or 0))
      end
    end
  end
  L.set(c, x1, y1, ramp, lit+1)
end
c = L.new(22,12)
frond(c, 10,10, 2,3, 1,5, 2, R.leaf, 2); frond(c, 12,10, 20,3, 20,5, 2, R.leaf, 2)
frond(c, 10,10, 6,0, 5,1, 2, R.leaf, 3); frond(c, 12,10, 16,0, 16,1, 2, R.leaf, 3)
frond(c, 11,10, 11,3, 9,1, 1, R.pink, 4); frond(c, 11,10, 12,5, 13,3, 1, R.pink, 3)
P.water_fern_a = c
c = L.new(22,12) -- B: stiff tall fan on a stubby trunk, one big bronze frond
for y = 8, 10 do L.line(c, 9,y, 12,y, R.wood, y==8 and 4 or 3) end
frond(c, 10,8, 3,5, 1,8, 2, R.leaf, 2); frond(c, 11,8, 19,5, 21,8, 2, R.leaf, 2)
frond(c, 10,8, 4,0, 2,1, 2, R.leaf, 3); frond(c, 11,8, 18,0, 19,1, 2, R.leaf, 3)
frond(c, 11,8, 10,2, 12,0, 3, R.pink, 4)
P.water_fern_b = c
c = L.new(22,12) -- C: fiddlehead harp: curled pink croziers standing over low fronds
frond(c, 11,10, 4,6, 0,9, 2, R.leaf, 2); frond(c, 11,10, 18,6, 21,9, 2, R.leaf, 2); frond(c, 11,10, 5,6, 4,6, 1, R.leaf, 3); frond(c, 11,10, 17,6, 18,6, 1, R.leaf, 3)
local function crozier(c, x, y, h, flip)
  local g = flip and {"544.", "4..4", "4.54", "...."} or {".445", "4..4", "45.4", "...."}
  for i = 1, 3 do for j = 1, 4 do local ch = g[i]:sub(j,j) if ch ~= "." then L.set(c, x+j-1, y+i-1, R.pink, tonumber(ch)) end end end
  L.line(c, flip and x+3 or x, y+2, flip and x+3 or x, y+h, R.pink, 3)
end
crozier(c, 6,1,8,true); crozier(c, 12,0,9,false); crozier(c, 15,4,5,false)
P.water_fern_c = c
P.water_fern_1 = P.water_fern_a
c = L.new(15,10)
frond(c, 7,8, 2,2, 0,4, 2, R.leaf, 2); frond(c, 8,8, 13,2, 14,4, 2, R.leaf, 2); frond(c, 7,8, 4,0, 4,1, 1, R.leaf, 3); frond(c, 8,8, 11,0, 11,1, 1, R.leaf, 3)
frond(c, 7,8, 7,3, 8,1, 1, R.pink, 4)
P.water_fern_2 = c
c = L.new(9,7)
frond(c, 4,5, 1,2, 0,2, 1, R.leaf, 3); frond(c, 4,5, 7,2, 8,2, 1, R.leaf, 2); frond(c, 4,5, 4,2, 5,0, 1, R.pink, 4)
P.water_fern_3 = c

-- ===== 6. BARK CURLS (letters ! @ # $ % ^) half covered by grass =====
P.bark_curls_a = pic({ -- loose strips, rolled ends
".%^%.....$%%...",
"%@!^%%%%%#@%^..",
"^%##$$$$^^^%!^.",
".c.%%%e%%$$@%%%",
"ce.ce.ece.c.ec."})
P.bark_curls_b = pic({ -- big scrolls standing on end
"..%^^%.........",
".%@!@^%...%^^%.",
".^@%!@^..%@!@^.",
".e%##%%e.^%##%e",
"cecebcecbcecbec"})
P.bark_curls_c = pic({ -- a long peeled ribbon looping over a stick
".....%^^%......",
"....%#..#^.....",
"%^%^@....#%%^^%",
"tvvvvvvvvvvvt@#",
"ce..ec.e..ce.ec"})
P.bark_curls_1 = P.bark_curls_a
P.bark_curls_2 = pic({
".%^%..$%%.",
"^@!@%%#@%^",
".##$$^^%!.",
"cec.ecec.e"})
P.bark_curls_3 = pic({
".%^^%.",
"%@##^@",
"ce.ece"})

-- ===== ANIMALS =====
-- morpho 9x7: open, half, shut
P.morpho_a = pic({
"XX.....XX",
"XYX...XXX",
".XXXqXXX.",
"..WWqWW..",
".WWVqVWW.",
".VV.q.VV.",
"........."},9,7)
P.morpho_b = pic({ -- swallow tails, pale bars
"X.......X",
"XXX...XXX",
".YYXqXYY.",
"..XXqXX..",
"...WqW...",
"..W.q.W..",
".V.....V."},9,7)
P.morpho_c = pic({ -- glasswing: clear windows framed pale
"44.....44",
"4.34.43.4",
".4..q..4.",
"..44q44..",
".4.3q3.4.",
"..44.44..",
"........."},9,7)
P.morpho_2 = pic({
".........",
"..XX.XX..",
"..XXqXX..",
"...WqW...",
"..VWqWV..",
"....q....",
"........."},9,7)
P.morpho_3 = pic({
".........",
"...89....",
"...878...",
"...6787..",
"....q6...",
"....q....",
"........."},9,7)
-- leaf ant 3x2
P.leaf_ant_a = pic({"ee.",".q."},3,2)
P.leaf_ant_a2 = pic({".ee",".q."},3,2)
P.leaf_ant_b = pic({".f.",".q."},3,2)   -- leaf held upright like a sail
P.leaf_ant_c = pic({"55.",".qq"},3,2)   -- white petal carriers
-- woodpecker 9x13 FINE, clinging to a trunk on its right
P.woodpecker_a = pic({
"...<=>...",
"..zqZ&qqq",
"..qZZZZ..",
"....pz&..",
"....rqr..",
"...ppp&..",
"...{}{&..",
"...ppp&..",
"...{}{&..",
"...ppppr.",
"....ppr..",
"....qq...",
"....q...."},9,13)
P.woodpecker_b = pic({ -- tall swept crest, big white cheek stripe
".>.......",
".=>>=>...",
"..<==>...",
"..y{}p...",
"yy{}{p...",
"....qp}..",
"...qp{}..",
"...qqp}..",
"...p{}p..",
"...qp{}r.",
"....qpr..",
"....qp...",
"....q...."},9,13)
P.woodpecker_c = pic({ -- nuthatch, head down
"....q....",
"...qVq...",
"...VWV&..",
"...VWW}r.",
"...VWWy&.",
"...WXWy&.",
"...VWW}&.",
"...qVq}}.",
"...pp}}..",
"..Zqqq}..",
".z.}}}...",
".z..pp...",
"........."},9,13)
P.woodpecker_cling = P.woodpecker_a
P.woodpecker_knock1 = P.woodpecker_a
P.woodpecker_knock2 = pic({ -- head in to the trunk
".........",
"....<=>..",
"...zqZ&qq",
"...qZZZZ.",
"....rqz&.",
"...ppp&..",
"...{}{&..",
"...ppp&..",
"...{}{&..",
"...ppppr.",
"....ppr..",
"....qq...",
"....q...."},9,13)
P.woodpecker_fly1 = pic({
".........",".........",
"{}.......",
"p{}p.....",
".p{}p....",
"..p{}p<=.",
"...qpp&Zq",
"..qqzzZ..",
".qq......",
".........",".........",".........","........."},9,13)
P.woodpecker_fly2 = pic({
".........",".........",".........",".........",".........",
".....<=>.",
"qqp{ppZ&q",
".qp}{zzZ.",
"..p{}p...",
".p{}p....",
"{}p......",
".........","........."},9,13)
-- white moth 6x5
P.white_moth_a = pic({"55..55","5535.5",".5335.",".45.54","......"},6,5)
P.white_moth_a2 = pic({"......",".5..5.",".5335.","..55..","......"},6,5)
P.white_moth_b = pic({"55..55",".5555.","..33..","..44..",".3..3."},6,5) -- long tails
P.white_moth_c = pic({"5....5",".4..4.","554455","..33..",".3..3."},6,5) -- plume moth

-- ===== WILD CARDS =====
P.wild_stone_head = pic({ -- a carved face held by roots, a bromeliad growing on its crown
"..........f..E..f.......",
"...........ddEDdd.......",
"............cCCc........",
"........hhiijjbjii......",
"......vvhijjjjjjiih.....",
".....vuhijjjjjjjjihv....",
"....vuhhhhhhiihhhhhuv...",
"....v.hgggihijhgggiuv...",
"...uv.hiiiihjiiiiih.uv..",
"...u..hiiihjjghiiih..v..",
"..vu..hiiihgggiiiih..uv.",
"..v...ghiiiiiiiiih...u..",
".uv....hhggggghhg...tv..",
".u.eee.ghiiiiihg...tuve.",
"uteeccd.gghhhgg.dceutcee",
"tsbccb.cb..c..bccbbstsb."})
P.wild_ghost = pic({ -- a white sapling among the green
".......55.......",
"..55..5444..55..",
".5444.344..5444.",
"..344..3..5.344.",
"....3.55.544.3..",
".55..544.34.3...",
"54445.34..3.55..",
".3444..3.3.5444.",
"...33..3.3544...",
".55..3.333..55..",
"5444..333..5444.",
".3443..3..3443..",
"....33.3.33.....",
"......333.......",
".......3........",
".....e3e3c......",
"....ecbcbce....."})

for name, v in pairs(P) do
  L.save(v, dir, name, {noshadow = name:match("^morpho") or name:match("^white_moth") or name:match("^woodpecker") or name:match("^leaf_ant")})
end
-- night versions: caps glow, two tones
for _, n in ipairs({"glow_shroom_a","glow_shroom_b","glow_shroom_c","glow_shroom_1","glow_shroom_2"}) do
  local v = P[n]
  for k, p in pairs(v.px) do if p.r == R.cap then v.px[k] = {r = R.glow, l = p.l >= 4 and 4 or 3} end end
  L.save(v, dir, n .. "_night")
end
