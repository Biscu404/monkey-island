-- Batch 3, Crab Rocks. Run: aseprite.exe -b --script draw.lua
local DIR = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
if DIR == "" then DIR = "." end
local L = dofile(app.fs.joinPath(DIR, "..", "flora_lib.lua"))
local R = L.ramp
local LEAF  = R"32402c 46563a 5f7a48 86a060 aabd74"
local RED   = R"421e20 5e2a2a 873a30 a95238"
local SILV  = R"435447 5f7462 8f9f86 b4bfa2 d8ddc0"
local WOOD  = R"342d27 51463b 75685a 978a74 bcae92"
local PINK  = R"8a4672 a5588c cf86b0 f0cadc"
local OLIVE = R"2e3418 4a4a24 6b6a2e 8a8a38"
local GREEN = R"2c4a24 436a2c 669234 8cb446 bcd262"
local CRAB  = R"1c2e28 2f463a 5c7c62"
local CLEG  = R"873a30 a95238"
local PALE  = R"8a8a74 c6c4a6 ece8cc"
local OCTO  = R"3a2440 55355c 764c78 9c6c94"
local MUD   = R"2c3426 4a5238 6e7450 9a9a72"
local set, line = L.set, L.line
local function save(c,n,shadow) L.save(c, DIR, n, {noshadow = not shadow}) end

-- every letter is one fixed colour, so hand-placed pictures stay clean
local MAP = {}
local function keys(s, ramp) for i=1,#s do MAP[s:sub(i,i)] = {ramp,i} end end
keys("12345", LEAF); keys("rstu", RED); keys("vwxyz", SILV); keys("ghijk", WOOD)
keys("opqP", PINK); keys("ABCD", OLIVE); keys("EFGHI", GREEN); keys("KLM", CRAB); keys("NO", CLEG)
keys("QSW", PALE); keys("TUVX", OCTO); keys("abcd", MUD)
local function paint(c, x0, y0, rows)
  for y,row in ipairs(rows) do for x=1,#row do
    local m = MAP[row:sub(x,x)]
    if m then set(c, x0+x-1, y0+y-1, m[1], m[2]) end
  end end
end
local function pic(rows, extra)  -- rows -> canvas, with room under for the contact shadow
  local w = 0 for _,r in ipairs(rows) do w = math.max(w,#r) end
  local c = L.new(w, #rows + (extra or 0)); paint(c,0,0,rows); return c
end
local function stems(c, list, ramp, lv) for _,s in ipairs(list) do line(c,s[1],s[2],s[3],s[4],ramp,lv) end end
local function many(c, rows, pts) for _,p in ipairs(pts) do paint(c,p[1],p[2],rows) end end

---------------------------------------------------------------- 1 sea purslane
local FAT  = {".44.","4332",".22."}   -- one fat leaf
local FAT2 = {"43","32"}
local STAR = {".q.","qPq",".q."}
-- A: low mat, red stems showing in the gaps
local function purslaneA()
  local c = L.new(28,7)
  stems(c, {{1,5,8,3},{8,3,13,4},{13,4,19,2},{19,2,26,4},{4,4,7,5},{16,4,22,5}}, RED, 3)
  many(c, FAT,  {{0,3},{5,1},{6,4},{11,2},{13,0},{17,3},{21,1},{24,3}})
  many(c, FAT2, {{3,4},{10,4},{17,0},{22,4}})
  many(c, {"q"}, {{8,1},{19,1},{15,3}}); many(c, {"P"}, {{3,3}})
  return c
end
-- B: long wine-red arms crawling out, big paired beads, ground showing
local function purslaneB()
  local c = L.new(30,9)
  stems(c, {{14,7,7,4},{7,4,1,5},{14,7,13,2},{14,7,21,3},{21,3,28,2},{14,7,22,7},{22,7,28,6},{14,7,6,7}}, RED, 3)
  stems(c, {{13,8,15,8},{14,6,14,6}}, RED, 2)
  many(c, FAT, {{0,3},{4,1},{11,0},{19,1},{26,0},{26,5},{3,6},{19,5}})
  many(c, FAT2,{{9,3},{8,6},{15,3},{24,2},{17,7}})
  many(c, STAR, {{11,0},{25,1}})
  return c
end
-- C: ice plant, frosted silver rosettes joined by runners
local function purslaneC()
  local ROSE = {"..y.y..",".yxzxy.","yxwqwxw",".wvwvw."}
  local BUD  = {".y.y.","yxzxw",".wvw."}
  local c = L.new(28,7)
  stems(c, {{3,5,11,4},{11,4,19,5},{19,5,25,4}}, RED, 4)
  many(c, BUD,  {{8,1}, {23,3}})
  many(c, ROSE, {{0,3},{12,2},{17,3}})
  many(c, {".y.","ywv"}, {{9,5},{4,1},{24,1}})
  return c
end
-- A, medium and small
local function purslane2()
  local c = L.new(18,6)
  stems(c, {{1,4,7,2},{7,2,12,3},{12,3,16,3}}, RED, 3)
  many(c, FAT, {{0,2},{4,0},{7,3},{10,1},{14,3}}); many(c, FAT2, {{3,4},{13,2}})
  many(c, {"q"}, {{9,0},{5,3}})
  return c
end
local function purslane3()
  local c = L.new(10,5)
  stems(c, {{1,3,8,2}}, RED, 3)
  many(c, FAT, {{0,1},{4,2}}); many(c, FAT2, {{4,0},{8,2}}); many(c, {"q"}, {{7,1}})
  return c
end

---------------------------------------------------------------- 2 glasswort
-- one jointed finger: foot (x,y), height, lean; green below, wine red tip, pale joint marks
local function finger(c, x, y, h, lean, lit, wide)
  local ramp = lit and 1 or 0
  for i=0,h-1 do
    local xx = math.floor(x + lean*(i/math.max(1,h-1))^2 + 0.5)
    local top = i >= h - math.ceil(h*0.4)
    local r, l = LEAF, 3 + ramp
    if top then r, l = RED, 2 + ramp + (i==h-1 and 1 or 0)
    elseif i % 3 == 2 then l = 2 + ramp end
    set(c, xx, y-i, r, l)
    if wide then set(c, xx+1, y-i, r, math.max(1,l-1)) end
  end
end
local function glassA()
  local c = L.new(18,9)
  finger(c,1,7,4,-1,false,true); finger(c,4,7,6,0,true,true); finger(c,7,7,8,-1,true,true)
  finger(c,10,7,6,1,false,true); finger(c,13,7,7,0,true,true); finger(c,15,7,4,1,false,true)
  paint(c,2,7,{"22222222222222"}); return c
end
local function glassB()  -- candelabra: thick arms that branch like a tiny cactus forest, blunt
  local c = L.new(20,10)
  paint(c,0,0,{
    "........tt..........",
    "........ts.....tt...",
    "..tt....33.....ts...",
    "..ts.tt.43.tt..33...",
    "..33.ts.33.ts..43.tt",
    "..43.33.43333..33.ts",
    "..43343.33.....43.33",
    "...333333322.2333333",
    "....2233222...2232..",
    ".....2222......222.."})
  local d = L.new(20,10); d.px = c.px; return d
end
local function glassC()  -- salt beads: a low cushion of blunt beads, reddening on top
  local c = L.new(18,9)
  paint(c,0,0,{
    ".......tu.........",
    "......tsst.tu.....",
    "...tu..ss.tsst....",
    "..tsst.43..ss.tu..",
    "...ss.4332.43tsst.",
    ".43.4343224332ss..",
    "4332332.32332.4332",
    "3322.322.322.33221",
    ".22..22..22...22.."})
  return c
end
local function glass2()
  local c = L.new(12,8)
  finger(c,1,6,4,-1,false,true); finger(c,3,6,7,0,true,true); finger(c,6,6,5,0,true,true); finger(c,9,6,6,1,false,true)
  paint(c,2,6,{"22222222"}); return c
end
local function glass3()
  local c = L.new(7,7)
  finger(c,1,5,4,-1,true,false); finger(c,3,5,6,0,true,true); finger(c,6,5,3,0,false,false)
  paint(c,2,5,{"2222"}); return c
end

---------------------------------------------------------------- 3 buttonwood
-- a leaf tuft: light upper left, darker lower rim
local T1 = {"..xyx..",".xyyxx.","xxxxwww","wxwwwvv",".vwvvv."}
local T2 = {".xyx.","xyxww","wxwvv",".vvv."}
local T3 = {"xy.","xwv",".v."}
local function limb(c, pts, th)  -- twisted wood, lit on top
  for i=1,#pts-1 do
    local a,b = pts[i], pts[i+1]
    line(c,a[1],a[2],b[1],b[2],WOOD,th[i] >= 2 and 4 or 3)
    if th[i] >= 2 then line(c,a[1],a[2]+1,b[1],b[2]+1,WOOD,3) end
    if th[i] >= 3 then line(c,a[1],a[2]+2,b[1],b[2]+2,WOOD,2) end
  end
end
local function woodA()  -- flag shrub: trunk lying flat, all leaves blown to the right
  local c = L.new(34,16)
  limb(c, {{2,13},{6,11},{10,12},{15,9},{19,8},{24,5}}, {3,3,3,2,2})
  limb(c, {{10,11},{13,7},{17,6},{20,3}}, {2,1,1})
  limb(c, {{16,9},{22,10},{27,9}}, {1,1})
  limb(c, {{5,11},{2,8},{0,8}}, {1,1}); limb(c, {{8,11},{9,8},{8,6}}, {1,1})
  paint(c,0,14,{".gg.ggg...g"})
  many(c,T1,{{17,0},{25,3},{23,7}}); many(c,T2,{{22,1},{29,6},{19,5}}); many(c,T3,{{31,3},{15,3},{29,11}})
  return c
end
local function woodB()  -- bolder: a high wooden arch, leaves streaming off the far end
  local c = L.new(34,16)
  limb(c, {{3,13},{4,8},{8,4},{14,2},{20,3},{25,6},{27,10}}, {3,3,3,2,2,1})
  limb(c, {{4,12},{9,11},{12,13}}, {2,2}); limb(c, {{8,4},{5,1},{2,1}}, {1,1}); limb(c,{{4,9},{1,7}},{1})
  limb(c, {{14,3},{15,8},{18,10}}, {1,1})
  paint(c,1,14,{".ggggg....ggg"})
  many(c,T2,{{16,0},{29,11}}); many(c,T1,{{20,1},{24,4},{27,7}}); many(c,T3,{{31,4},{23,9},{13,1}})
  return c
end
local function woodC()  -- sea heliotrope: silver rosettes on bare forked legs, small white curls
  local c = L.new(30,16)
  limb(c, {{14,14},{12,10},{7,8},{5,5}}, {3,2,1}); limb(c, {{14,13},{15,9},{14,5}}, {3,2})
  limb(c, {{15,13},{19,10},{23,9},{25,6}}, {3,2,1}); limb(c, {{12,10},{10,4}}, {1})
  paint(c,11,14,{"gggggg"})
  local RO = {"..y.y..",".yzxzx.","yxxwxxw",".wwvww.","..v.v.."}
  many(c,RO,{{1,2},{7,0},{13,2},{22,3}})
  many(c,{".WW.","W..S","..S."},{{5,0},{19,1},{27,2}})
  return c
end
local function wood2()
  local c = L.new(24,12)
  limb(c, {{2,9},{6,8},{10,8},{13,5},{17,4}}, {3,3,2,2}); limb(c, {{9,8},{11,3}}, {1}); limb(c, {{12,7},{18,8}}, {1})
  limb(c, {{4,8},{1,5}}, {1}); paint(c,0,10,{".gg.gg"})
  many(c,T1,{{13,1},{16,5}}); many(c,T2,{{10,0},{19,3}}); many(c,T3,{{21,8}})
  return c
end

---------------------------------------------------------------- 4 pool weed (hangs over a wet edge, no shadow)
local function weedA() return pic{
  ".GH.GHHG..GHG..HG...",
  "GHHGGHGGFGHHGFGHGF..",
  "FGGFGCFGFFGGFFGGFGF.",
  ".FG.FC.FG.BF.FC.FG..",
  ".F..CB.F..C..BC.F...",
  "....C..E..C...C.E...",
  "....B.....B...B....."} end
local function weedB() return pic{
  "....CDDC.DDC........",
  "..CDDCCCDCCCDDC.....",
  ".CCB.CCBCCB.CCDDC...",
  "CB..CC.CC.CC..CCCDC.",
  "B...CB.CB..CC..BCCDD",
  "....B..CC...CB...BCC",
  "......CB.....CB....B",
  "......B......B......"} end
local function weedC() return pic{  -- sea lettuce: bright ruffled sheets
  "...HII....HI........",
  "..HHHHI.HHHHHI.HI...",
  ".HGGGHHHGGGHHHHHHI..",
  "HGGFGGHGGFFGGHGGGHH.",
  "GFFEFGGFFEEFGGFFGGGG",
  ".EE..FFE....EFE..FF.",
  "......E............."} end
local function weed2() return pic{
  ".GH.GHHG..HG..",
  "GHGFGHGGFGHGF.",
  "FGFCFGFFGFGFGF",
  ".F.C.FC.BF.F..",
  "...B..C.....C.",
  "......B......."} end
local function weed3() return pic{
  ".GHHG.HG.",
  "GHGGFGHGF",
  "FFGCFFGFF",
  ".F.C..C..",
  "...B....."} end

---------------------------------------------------------------- animals
-- rock crab: dark shell with a lit green back and two pale eye glints so it reads
local crabA     = pic({".S.S...","MMMMMMK","LLLLLLK","OKKKKKO","O.O.O.O"},0)
local crabA_r1  = pic({".S.S...","MMMMMMK","LLLLLLK","NKKKKKN",".O...O."},0)
local crabA_r2  = pic({".S.S...","MMMMMMK","OLLLLLO",".KKKKK.","O.O.O.O"},0)
local crabB     = pic({"OO...OO","O.S.S.O",".MMMMM.",".LLLLK.","O.O.O.O"},0)
local mudskip   = pic({"SS..a....","ddddab...","cccccbbba",".QQQbbba.",".N..N...."},0)
local fishB2 = pic({".KKKL.","KKKKKS","......"},0)
local fishA1 = pic({"KKK.",".K.K"},0)
local fishA2 = pic({"KKKK","..K."},0)
local fishB  = pic({"K.KKK.",".KKKLS","K....."},0)
local fishC  = pic({"N.WWW","..O.Q"},0)

---------------------------------------------------------------- wild card: an octopus peeking out of a pool
local octo = pic{
  "..........................",
  "......VVXX................",
  ".....VVVVVX.......XX......",
  "....VSKVVSKU.....V..X.....",
  "....VSKUVSKU........V.....",
  "....UUUUUUUT.......VU.....",
  "..VVUTUUTUTUVV....VU......",
  ".VT..UT.UT..TUUVVVU.......",
  "VT...VT..UT...TTTT........",
  "T..X.U....UX..............",
  "....T......T.............."}

save(purslaneA(),"sea_purslane_a",true); save(purslaneB(),"sea_purslane_b",true); save(purslaneC(),"sea_purslane_c",true)
save(purslaneA(),"sea_purslane_1",true); save(purslane2(),"sea_purslane_2",true); save(purslane3(),"sea_purslane_3",true)
save(glassA(),"glasswort_a",true); save(glassB(),"glasswort_b",true); save(glassC(),"glasswort_c",true)
save(glassA(),"glasswort_1",true); save(glass2(),"glasswort_2",true); save(glass3(),"glasswort_3",true)
save(woodA(),"buttonwood_a",true); save(woodB(),"buttonwood_b",true); save(woodC(),"buttonwood_c",true)
save(woodA(),"buttonwood_1",true); save(wood2(),"buttonwood_2",true)
save(weedA(),"pool_weed_a"); save(weedB(),"pool_weed_b"); save(weedC(),"pool_weed_c")
save(weedA(),"pool_weed_1"); save(weed2(),"pool_weed_2"); save(weed3(),"pool_weed_3")
save(crabA,"rock_crab_small_a"); save(crabB,"rock_crab_small_b"); save(mudskip,"rock_crab_small_c")
save(crabA,"rock_crab_small_sit"); save(crabA_r1,"rock_crab_small_run_1"); save(crabA_r2,"rock_crab_small_run_2")
save(fishA1,"pool_fish_a"); save(fishB,"pool_fish_b"); save(fishC,"pool_fish_c")
save(fishB,"pool_fish_1"); save(fishB2,"pool_fish_2")
save(octo,"wild_octopus")
