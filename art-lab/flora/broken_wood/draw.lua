-- Broken Wood plants (batch 6). Every tone placed by hand. Run: aseprite.exe -b --script draw.lua
local dir = "D:\\Monkey Island\\art-lab\\flora\\broken_wood"
local L = dofile("D:\\Monkey Island\\art-lab\\flora\\flora_lib.lua")
local map = {}
local function tones(chars, hexes)
  local r = L.ramp(hexes)
  for i = 1, #chars do map[chars:sub(i,i)] = {r, i} end
end
tones("Sabcd", "46222f 1f4542 37685a 5c8c72 8fb6a0")   -- dark stem, narrow leaves
tones("mnoq", "7c3f6a a5588c cf86b0 e8b4d0")           -- magenta
tones("12345", "2f5f2c 4a7f32 6fa83a 97c94e c2e07a")   -- new green
tones("wxyztu", "453120 5d3f29 8a623c b48854 d8bc8a efe0bc")
tones("hijk", "4a4e52 7c8288 b4b8b8 e6e4dc")           -- ash grey, seed fluff

local P = {}
-- 1. FIREWEED. A: loose stand of spikes. B: one great leaning candelabra. C: gone to seed, white silk.
P.fireweed_a = {
"....q.............",
"...oo.......q.....",
"...on......oo.....",
"..onn..q...on.....",
"..nmo.oo..onn..q..",
"...nm.on..nm...oo.",
"...S..nm...S..onn.",
"...S..nm...Sc..nm.",
".ccSbb.Sccdd.S....",
"...S...S..bS.ccS..",
".bbScc.Sbb.Sbb.S..",
"...Saa.S...S..aS..",
".ccSbbaSccaSbbaScc",
"..aaaaSaaaaaaaaaa.",
}
P.fireweed_b = {
".......oqq........",
".....oonnoqq......",
"....onnmm.ooq.....",
"....nm.nn..on.....",
"...qm.onnm..q.....",
"...q..ooonm.......",
"......oonnm.......",
".......onnm.......",
"..oq...SSm....qo..",
"..onn..bSSc..onn..",
"...Sm.cbSSbb.nm...",
"..cbSSbbSSccSSbc..",
".dccbbbaSSaabbccb.",
"abaaa.aaSSaa.aaaba",
}
P.fireweed_c = {
"....k.......k.....",
"...kk..k...kkj....",
"..k.j.kkj..j.k....",
"..jkS..jS...Sj..k.",
"...Sj.k.S.k.S..kk.",
".k.S..jkS.jkS.j.j.",
".kjS...S..j.S..S..",
"..jS.x.S.x..S.xS..",
"...S..xS....SxxS..",
".x.Sx..Sx..xS..S..",
"..xSx..S..x.S..Sx.",
"...S.x.S.xx.S.xS..",
"..y.Sx.Sx...SxS.y.",
".xw.wwwSwwwwSwSww.",
}
-- favourite (A) sizes
P.fireweed_1 = P.fireweed_a
P.fireweed_2 = {
"....q......",
"...oo......",
"...on...q..",
"..onn..oo..",
"..nmm..on..",
"...nm.onn..",
"...S..nm...",
".ccSbb.S...",
"...S...Scc.",
".bbS...S...",
"...Sccbbaa.",
".ccaSaaSbb.",
".aaaaSaaaa.",
}
P.fireweed_3 = {
"..q..",
".oo..",
".onn.",
".nmo.",
"..nm.",
"..Sm.",
"ccS..",
"..Sbb",
"bbS..",
"..Scc",
"aaSaa",
}
-- 2. ASH FERN. A: thick curled heads. B: one giant coil. C: horsetails.
P.ash_fern_a = {
"..........",
".455......",
"4..3..455.",
"3.53.4..3.",
"3..3.3.53.",
".32...3...",
"..2..32.45",
"4.23.2.32.",
".32222322.",
".1121221..",
}
P.ash_fern_b = {
"...4555....",
"..43..44...",
".43.55.34..",
".3.4..4.3..",
".3.3.44.3..",
".32.....3..",
"..2....33..",
"..22..33...",
"...222....",
"45.22..455.",
"3.32...3.3.",
".32223233..",
".1121211...",
}
P.ash_fern_c = {
".......5...",
"...5...4...",
"...4...1...",
"...1.5.4..5",
"5..4.4.3..4",
"4..3.1.1..1",
"1..1.4.4..4",
"4..4.3.3..3",
"3..3.1.1..1",
"3..3.3.3.33",
".21212122..",
}
P.ash_fern_1 = P.ash_fern_a
P.ash_fern_2 = {
"......",
".45...",
"4..3..",
"3.53.5",
".23.43",
"..2.2.",
"122221",
}
-- 3. STUMP SHOOTS. A: tight bunch of shoots. B: long arching whips. C: moss crown.
P.stump_shoots_a = {
"....5.......",
"...454..5...",
".5..4..454..",
"454.3.5.3...",
".3.32454.55.",
"..2..3.3.343",
".55.2.2.32..",
"..432.22.2..",
"....1221.21.",
".....1111...",
}
P.stump_shoots_b = {
".455.......554.",
"45y45.....54y54",
".4y.4.....4.y4.",
"..y...545...y..",
"45y...4y54..y54",
".4y5...y...5y4.",
"...y4..y..4y...",
"45..y..y..y..54",
".44..y.y.y..44.",
"..yyy.yyy.yyy..",
".....2xxx1.....",
}
P.stump_shoots_c = {
"..t...........",
"..y....t......",
"..y....y...t..",
"..y.555y...y..",
"..4554445..y..",
".45444333455..",
"4543333322445.",
"43322222233344",
"32211.2222.223",
"211....21...12",
".1.....1.....1",
}
P.stump_shoots_1 = P.stump_shoots_a
P.stump_shoots_2 = {
"...5....",
".5.4.55.",
"454354..",
".3.2.3.5",
"..3232.4",
"...221..",
"...11...",
}
-- 4. SHELF FUNGUS. A: stacked shelves. B: one great wavy fan. C: burn morels at the foot.
P.shelf_fungus_a = {
".uuuu...",
"utttzz..",
"zyyyyx..",
"..uuuuu.",
".utzzttz",
".xyyyyyx",
"uuuu....",
"zttzz...",
"xyyx....",
}
P.shelf_fungus_b = {
"uuuu........",
"ttttuuu.....",
"zzzztttuu...",
"tttzzzzttu..",
"yyyttttzztu.",
"zzzyyyttzttu",
"uuuzzzytzzt.",
"ttttuuzyyyuu",
"xyyytuuuuzt.",
".xx.xyytt.y.",
".....xx.x...",
}
P.shelf_fungus_c = {
"....z........",
"...ztz....z..",
"..ztxtz..ztz.",
"..txtxt.ztxz.",
"..xtxtx.xtxt.",
".z.xtx..txtx.",
"ztz.u....xt..",
"xtx.u..z..u..",
".u..uuztz.u..",
".u....xtx.uu.",
"wuwwwwwuwwuww",
}
P.shelf_fungus_1 = P.shelf_fungus_a
P.shelf_fungus_2 = {
".uuu.",
"utzz.",
"xyyx.",
".uttz",
".xyyx",
}
-- wild card: a passenger seat from the crash with fireweed through it
P.wild_seat = {
"....q................",
"...oo..hjjjjh........",
"...on.hjjiiiih....q..",
"..onnhjiiiiiih...oo..",
"..nm.hjiihhiih...on..",
"...nmhjiiiiiih..onn..",
"...S.hjihiiiih..nm...",
"...Sbhiiiiwwih...S...",
".c.S.hiiiwxxwh.c.S...",
"..bSchhiiiwwihbb.S...",
"...SbhhhhhhhhhhhhSh..",
"...S.hjjjjjjjjjjjiiih",
"..cSbhiiiiiiiiiiiiiih",
"...S..hhhhhhhhhhhhhh.",
".c.Sb..hh....S....hh.",
"..bSba.hh.bc.Sbc..hh.",
".abSaaahhaaaaSaaaahha",
}
for name, rows in pairs(P) do
  local flat = name:find("shelf_fungus_[12ab]") ~= nil  -- hangs on a trunk: no ground shadow
  L.save(L.ascii(rows, map), dir, name, {noshadow = flat})
end
