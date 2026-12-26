-- Batch 4, White Sands. Run: aseprite.exe -b --script draw.lua
local DIR = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
if DIR == "" then DIR = "." end
local L = dofile(app.fs.joinPath(DIR, "..", "flora_lib.lua"))
local set, line = L.set, L.line

-- one letter = one fixed colour
local C = {
 -- gold straw, dark to light
 a="6e5630", b="8f7238", c="b48854", d="d2a85c", e="ecd08a",
 -- grey-green, dark to light
 f="465a4a", g="66785c", h="87976e", i="a3ac84", j="c3c79e",
 -- runner leaf
 k="35523a", l="4f7246", m="749456",
 -- whites and flower
 W="fdfbf2", V="d9dccb", U="9fa592", y="f2c43c", Y="b9862a", p="d9b8c8",
 -- brown wrack / wood
 q="4e3620", r="6e4c2a", s="96703a", t="bd9a52",
 -- sand
 n="f7efcd", o="cdbb88", z="a8966a",
 -- crab
 A="58462a", B="c2a268", D="fff9e6", E="2e261c",
 -- bird
 F="2a2a30", G="6f767e", H="a3a9ae", I="d8dcda", J="8a6a44",
}
local function put(c, x, y, ch) if C[ch] then set(c, x, y, {C[ch]}, 1) end end
local function paint(c, x0, y0, rows)
  for y,row in ipairs(rows) do for x=1,#row do put(c, x0+x-1, y0+y-1, row:sub(x,x)) end end
end
local function pic(rows, w, h)
  if not w then w = 0 for _,r in ipairs(rows) do w = math.max(w,#r) end end
  local c = L.new(w, h or (#rows+1)); paint(c,0,0,rows); return c
end
local function ln(c, x0,y0,x1,y1, ch) line(c,x0,y0,x1,y1,{C[ch]},1) end
local function save(c,n,shadow) L.save(c, DIR, n, {noshadow = not shadow}) end

---------------------------------------------------------------- 1 sea oats
local function tuft(c, x, h, list)   -- short blades at the foot of a stem
  for _,b in ipairs(list) do ln(c, x, h-2, x+b[1], h-2-b[2], b[3]) end
end
-- a stem that rises, then nods; flat seed flakes hang under the nodding part
local function oat(c, H, foot, tx, ty, droop, flakes)
  local mx, my = foot + math.floor((tx-foot)/2), math.floor((H-2+ty)/2)+1
  ln(c, foot, H-2, foot, my, "a"); ln(c, foot, my, tx, ty, "b")
  local px, py = tx, ty
  for i,d in ipairs(droop) do
    px, py = px+d[1], py+d[2]; put(c, px, py, "b")
    if flakes[i] then
      put(c, px,   py+1, "d"); put(c, px+1, py+1, "c")
      put(c, px,   py+2, "c"); put(c, px+1, py+2, "a")
      put(c, px,   py, "e")
    end
  end
end
local NOD = {{1,-1},{1,0},{1,1},{0,2},{1,1}}
local function oatsA(w,H,stems,name)
  local c = L.new(w,H)
  for _,s in ipairs(stems) do
    oat(c, H, s[1], s[1]+1, s[2], s[3] or NOD, s[4] or {false,true,false,true,true})
    tuft(c, s[1], H, {{-3,1,"h"},{-1,3,"g"},{2,2,"i"}})
  end
  save(c, name, true)
end
oatsA(20,20, {{2,4},{6,1},{10,3},{14,7}}, "sea_oats_a")
oatsA(20,20, {{2,4},{6,1},{10,3},{14,7}}, "sea_oats_1")
oatsA(13,18, {{2,3},{6,1}}, "sea_oats_2")
oatsA(7,16,  {{2,1,{{1,-1},{1,0},{0,1},{0,2}},{false,true,false,true}}}, "sea_oats_3")
do -- B: every stem swept flat by the wind, long flags of seed
  local c = L.new(22,20)
  local FLAG = {{1,-1},{1,0},{1,0},{2,1},{2,0},{2,1}}
  for _,s in ipairs({{2,2},{7,7},{12,11}}) do
    oat(c, 20, s[1], s[1]+1, s[2], FLAG, {false,true,true,true,true,true})
    tuft(c, s[1], 20, {{2,2,"b"},{3,1,"a"},{1,3,"a"}})
  end
  save(c, "sea_oats_b", true)
end
do -- C: hare's tail grass, soft pale tufts on thin stems
  local c = L.new(20,18)
  local TAIL = {".ne.","neec","eedc","dcca",".aa."}
  for _,s in ipairs({{2,5,0},{6,1,1},{10,6,-1},{14,2,1}}) do
    local x, ty, lean = s[1], s[2], s[3]
    ln(c, x+1, 16, x+1, 10, "g"); ln(c, x+1, 10, x+1+lean, ty+4, "g")
    paint(c, x+lean, ty, TAIL)
    tuft(c, x+1, 18, {{-2,1,"f"},{-1,3,"g"},{2,2,"f"}})
  end
  save(c, "sea_oats_c", true)
end

---------------------------------------------------------------- 2 salt cushion
-- A: gallery "Beach plants" 4, redrawn low in its own tones, sand blown up on the left
local cushA = {
 L = {"........jj..ji......",
      "......jiihjjiihji...",
      ".....iihgiihiihhhjj.",
      "..nn.ihqghhgqghgiih.",
      ".nnnngfqfggfrfggfhg.",
      "nnnooofffqfffqffff..",
      "nooooz.zf.z.ff.z.f.."},
 M = {"......jj......",
      "....jiihjji...",
      "..nniihiihhjj.",
      ".nnnhqghgqghg.",
      "nnoogfrfffqff."},
 S = {"....jj..",
      "..niihj.",
      ".nnhqhhg"},
}
for k,n in pairs({L="salt_cushion_1", M="salt_cushion_2", S="salt_cushion_3"}) do
  local h = ({L=8,M=6,S=4})[k]
  save(pic(cushA[k], #cushA[k][1], h), n, true)
end
save(pic(cushA.L, 20, 8), "salt_cushion_a", true)
-- B: a tall hump of sand with the plant riding on top of it
save(pic({
 "........jj.jj.......",
 "......jiihiihji.....",
 ".....iihghhgihhj....",
 "....nhgqfgqfghfgj...",
 "...nnnofqoffqoof....",
 "..nnnnoooooooooooo..",
 "nnnnooooozooozoooooo"}, 20, 8), "salt_cushion_b", true)
-- C: sandwort, stacked little star columns, like a green coral
save(pic({
 ".....j......j.......",
 "..j.jij..j.jij..j...",
 ".jijihij.ij.hij.ij..",
 "..h..gj.jij.gj.jij..",
 ".jijnghj.h.jghj.hij.",
 "..hnnngfgfjgfhgfgf..",
 "nnnooffzffzffzfzff.."}, 20, 8), "salt_cushion_c", true)

---------------------------------------------------------------- 3 white glory
local LEAF2 = {"ml","lk"}
local BIG   = {".m.","mlk",".k."}
local TRUMPET = {".WWW.","WWyWV","VWYVU",".UVU."}
local SMALL   = {".W.","WyV",".U."}
local function runner(w,h,y, leaves, flowers, name, fl)
  local c = L.new(w,h)
  local pts = {}
  for x=0,w-1 do
    local off = ({0,0,0,-1,-1,-1,0,0,1,1,1,0})[(x%12)+1]
    put(c, x, y+off, "r")
  end
  for _,p in ipairs(leaves) do paint(c, p[1], p[2], p[3] and BIG or LEAF2) end
  for _,p in ipairs(flowers) do paint(c, p[1], p[2], p[3] and SMALL or (fl or TRUMPET)) end
  save(c, name, false)
end
local g1l = {{2,2},{6,5},{8,1},{13,4},{17,1},{19,5},{25,2},{29,5},{31,1}}
runner(34,7,4, g1l, {{3,0},{20,1},{27,3,true}}, "white_glory_a")
runner(34,7,4, g1l, {{3,0},{20,1},{27,3,true}}, "white_glory_1")
runner(22,6,3, {{1,1},{5,4},{9,1},{13,3},{19,2}}, {{3,0,true},{14,0}}, "white_glory_2")
-- B: fewer, huge flowers standing up like little horns, dark round leaves
do
  local c = L.new(34,9)
  local HORN = {"WWWWWWV","VWWyWVU",".VWYVU.","..VWU..","...k..."}
  for x=0,33 do put(c, x, ({7,7,6,6,7,7,8,8})[(x%8)+1], "r") end
  for _,p in ipairs({{0,5},{9,6},{13,4},{23,5},{31,6}}) do paint(c,p[1],p[2],BIG) end
  paint(c,2,1,HORN); paint(c,16,0,HORN); paint(c,26,2,{"WWWV","VyVU",".VU.","..k."})
  save(c, "white_glory_b", false)
end
-- C: beach evening primrose, silver rosettes strung on a red runner, yellow cups
do
  local c = L.new(34,7)
  local ROSE = {"..j.j..",".ihjhi.","fgihigf",".f.g.f."}
  for x=2,31 do put(c, x, 5 + ((x//5)%2), "s") end
  for _,p in ipairs({{0,3},{9,2},{18,3},{27,2}}) do paint(c,p[1],p[2],ROSE) end
  for _,p in ipairs({{2,1},{20,1},{29,0}}) do paint(c,p[1],p[2],{"yey","YyY",".Y."}) end
  save(c, "white_glory_c", false)
end

---------------------------------------------------------------- 4 wrack line (flat, joins at y = h-3)
local function strand(c, w, h, wave, ch1, ch2, thick)
  for x=0,w-1 do
    local y = h-3 + wave[(x % #wave)+1]
    if x >= w-3 or x < 3 then y = h-3 end
    put(c, x, y, ch1)
    if thick[(x % #thick)+1] > 0 then put(c, x, y-1, ch2) end
    if thick[(x % #thick)+1] > 1 then put(c, x, y+1, "q") end
  end
end
local SHELL, SHELL2 = {".Wp","WVU"}, {"nV","VU"}
local function wrackA(w, name, bits)
  local c = L.new(w,5)
  strand(c, w, 5, {0,0,-1,-1,0,1,1,0,0,0,-1,0,1}, "r", "s", {1,1,0,2,2,1,0,0,1,2,1,0,1,1,0,0,2})
  for i,p in ipairs(bits) do paint(c, p[1], p[2], p[3]) end
  save(c, name, false)
end
local bits1 = {{5,0,{"t..t",".s.s","..s."}},{14,3,SHELL},{23,0,{"t.t",".s."}},{30,1,SHELL2},{37,0,{".t.t","s.s.",".s.."}}}
wrackA(44, "wrack_line_a", bits1); wrackA(44, "wrack_line_1", bits1)
wrackA(32, "wrack_line_2", {{5,0,{"t..t",".s.s","..s."}},{14,3,SHELL},{23,1,{"t.t",".s."}}})
wrackA(20, "wrack_line_3", {{5,1,SHELL2},{12,0,{"t.t",".s."}}})
do -- B: a tide heap: thick kelp ribbons, a bleached stick and a scrap of net
  local c = L.new(44,7)
  strand(c, 44, 7, {0,0,-1,-1,0,0,1,0}, "r", "s", {1,2,2,1,0,2,2,2,1,0,1})
  paint(c,3,1,{"..sts.....",".sr.rsts..","sr....r.st"})
  paint(c,15,0,{"DD.........","..DD.....D.","....DDDDDD.",".......B...","......B...."})
  paint(c,29,1,{"z.z.z.z.","zzzzzzzz",".z.z.z.z","..zzzzz.","...z.z.."})
  paint(c,39,3,SHELL)
  save(c, "wrack_line_b", false)
end
do -- C: a line of lost things: feathers, shells, cuttlebone, a little dry weed
  local c = L.new(44,6)
  strand(c, 44, 6, {0,0,0,1,1,0,0,-1}, "t", "o", {0,0,1,0,0,0,0,1,0,0,0})
  paint(c,3,1,{"....WWW",".VVVVV.","qU....."})
  paint(c,13,2,SHELL); paint(c,19,1,{".WWWW.","WVVVWU",".UUUU."})
  paint(c,28,0,{"WV....",".WVV..","..UVV.","....Uq"}); paint(c,36,2,SHELL2); paint(c,39,3,{"rs.",".r"})
  save(c, "wrack_line_c", false)
end

---------------------------------------------------------------- 5 ghost crab (FINE)
local function frame(rows, w, h, name, shadow) save(pic(rows,w,h), name, shadow ~= false) end
local sit1 = {"...E...E...",
              "...A...A...",
              "..ADDDDDA..",
              "A.ADDDDDA.A",
              "DAABBBBBAAD",
              ".A.AAAAA.A.",
              "A.A.....A.A"}
local sit2 = {"...........",
              "..EA...AE..",
              "..ADDDDDA..",
              "..ADDDDDA..",
              "ADABBBBBADA",
              "DA.AAAAA.AD",
              "A.A.....A.A"}
frame(sit1,11,8,"ghost_crab_a"); frame(sit1,11,8,"ghost_crab_sit_1"); frame(sit2,11,8,"ghost_crab_sit_2")
local body = {"...E...E...", "...A...A...", "..ADDDDDA..", "..ADDDDDA.."}
local legs = {
 {"DAABBBBBAAD", "A..AAAAA..A", "..A......A."},
 {".DABBBBBAD.", ".AAAAAAAAA.", ".A.A...A.A."},
 {"DAABBBBBAAD", "..AAAAAAA..", ".A..A.A..A."},
 {".DABBBBBAD.", "A.AAAAAAA.A", "A..A...A..A"}}
for i,lg in ipairs(legs) do
  local r = {} for _,x in ipairs(body) do r[#r+1]=x end for _,x in ipairs(lg) do r[#r+1]=x end
  frame(r,11,8,"ghost_crab_run_"..i)
end
frame({"...........","...........","...E...E...","...A...A...","..ADDDDDA..","AADBBBBBDAA","oozqqqqqzoo"},11,8,"ghost_crab_down_1",false)
frame({"...........","...........","...........","...........","...E...E...","..oAqqqAo..","onozzzzzono"},11,8,"ghost_crab_down_2",false)
frame({".nnn...",".zqqzn.","zqqqqzn",".zzzz.n"},7,4,"ghost_hole",false)
-- B: horned ghost crab, tall eye tufts and one big claw held up
frame({"...A...A...",
       "DD.E...E...",
       "DAAA...A...",
       "AD.ADDDDA..",
       ".ADDDDDDA.A",
       "..ABBBBBAAD",
       "..AAAAAAA..",
       ".A.A...A.A."},11,9,"ghost_crab_b")
-- C: mole crab, a smooth egg with feelers, digs backwards
frame({"A.........A",
       ".A.......A.",
       "..AE...EA..",
       "..ADDDDDA..",
       ".ADDDDDBBA.",
       ".ABABABABA.",
       "..ABBBBBA..",
       "..A.AAA.A.."},11,9,"ghost_crab_c")

---------------------------------------------------------------- 6 sanderling (FINE, faces left)
local stand = {"..GG.....",
               ".GFHG....",
               "FFIIHHG..",
               "..IIHHHGF",
               "..IIIIHF.",
               "...IIII..",
               "....F.F..",
               "...FF.FF."}
frame(stand,9,9,"sanderling_a"); frame(stand,9,9,"sanderling_stand")
frame({".........",".....GG..","...GHHHHF","..GIHHHF.",".GGIIII..","GFGIII...","FF..F.F..","F..FF.FF."},9,9,"sanderling_peck_1")
frame({".........",".........",".....HHGF","...GHHHHF","..GIIII..",".GGIII...",".FF.F.F..","FF.FF.FF."},9,9,"sanderling_peck_2")
local top = {"..GG.....", ".GFHG....", "FFIIHHG..", "..IIHHHGF", "..IIIIHF.", "...IIII.."}
for i,lg in ipairs({{"..F....F.",".F......F"},{"...F..F..","...F.F..."},{"....FF...","....F...."},{"...F..F..","..F....F."}}) do
  local r = {} for _,x in ipairs(top) do r[#r+1]=x end r[7]=lg[1]; r[8]=lg[2]
  frame(r,9,9,"sanderling_run_"..i)
end
frame({"...G...G.","...GG.GG.","..GGGGG..",".GFIHGG..","FFIIHHHGF","..IIIIF..","...II....","........."},9,9,"sanderling_fly_1",false)
frame({".........",".........",".GG......",".GFHHHG..","FFIIHHHGF","..GGGGF..","...GG.G..","....G...."},9,9,"sanderling_fly_2",false)
-- B: black stilt-legged bird, long bill, white belly: a sharp two-tone shape
frame({"...FF....",
       "..FWFF...",
       "YyyFFF...",
       "...WFFFF.",
       "...WWFFFF",
       "....WWW..",
       "....Y.Y..",
       "....Y.Y..",
       "...YY.YY."},9,10,"sanderling_b")
-- C: plover chick, a ball of fluff on long legs
frame({"...JJJ...",
       "..JFDDJ..",
       "FFDDDDJ..",
       "..FFFFJJ.",
       ".JIIIIDJJ",
       ".IIIIIIJ.",
       "..IIII...",
       "...F.F...",
       "..FF.FF.."},9,10,"sanderling_c")

---------------------------------------------------------------- wild card: compass grass
-- the wind swings one bent stem round and round until it has drawn a circle in the sand
do
  local c = L.new(30,20)
  for i=0,95 do
    local a = i/96*math.pi*2
    if not (a > 5.6 or a < 0.15) then
      local x, y = 14 + math.cos(a)*13, 14 + math.sin(a)*5
      put(c, x, y, "z"); put(c, x, y+1, "n")
    end
  end
  for i=0,40 do local a = 0.5 + i/40*2.2; put(c, 14+math.cos(a)*8, 14+math.sin(a)*3, "o") end
  ln(c,13,14,14,6,"a"); ln(c,14,6,17,2,"a"); ln(c,17,2,21,2,"b"); ln(c,21,2,24,5,"b"); ln(c,24,5,26,11,"b"); put(c,26,12,"a"); put(c,26,13,"a")
  paint(c,19,3,{"ed","ca"}); paint(c,23,6,{"ed","ca"})
  ln(c,13,15,9,11,"a"); ln(c,13,15,11,9,"b"); ln(c,13,15,16,11,"a")
  save(c, "wild_compass_grass", false)
end
