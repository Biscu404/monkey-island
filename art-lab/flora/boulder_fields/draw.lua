-- Batch 5, Boulder Fields. Run: aseprite.exe -b --script draw.lua
local DIR = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
if DIR == "" then DIR = "." end
local L = dofile(app.fs.joinPath(DIR, "..", "flora_lib.lua"))
local set = L.set
local C = {
 -- red moss
 a="4a2024", b="5e2a2a", c="873a30", d="a95238", e="bd6c4a",
 -- white / cream
 W="f4f4ea", V="cfd2c4", U="9a9e90",
 -- stone (rock_group_1) and pale lip
 s="535148", t="68665c", u="7c796c", v="8a8676", w="a9ada0", x="c2c6b8",
 -- yellow
 Y="f2d24a", y="d9a92c", O="94701f",
 -- daisy leaf / stem (dark olive)
 f="2f4430", g="435c3c", h="5f7a4c",
 -- cushion moss: grey-green, frosted top
 i="3d4f48", j="546a60", k="6e857a", l="93a79a", m="bccbbe",
 -- cactus blue-green
 n="24484a", o="33605e", p="477b74", q="66988a", P="d6e6cc",
 -- lichen
 A="8f9066", B="b4b684", D="d3d3a6", R="7c4526", S="a5622f",
}
local function put(c,x,y,ch) if C[ch] then set(c,x,y,{C[ch]},1) end end
local function paint(c,x0,y0,rows) for y,r in ipairs(rows) do for x=1,#r do put(c,x0+x-1,y0+y-1,r:sub(x,x)) end end end
local function save(c,n,flat) L.save(c,DIR,n,{noshadow=flat}) end
local function pic(name, rows, flat, w, h)
  if not w then w=0 for _,r in ipairs(rows) do w=math.max(w,#r) end end
  local c = L.new(w, h or (#rows + (flat and 0 or 1))); paint(c,0,0,rows); save(c,name,flat)
end

------------------------------------------------ 1 red moss
-- a mat from a few flat ellipses; lit lower lip and shaded upper wall make the stone dip
local function inside(ells,x,y)
  for _,e in ipairs(ells) do if ((x-e[1])/e[3])^2 + ((y-e[2])/e[4])^2 <= 1 then return true end end
  return false
end
local function moss(name,w,h,ells,beads,flowers)
  local c = L.new(w,h)
  for y=0,h-1 do for x=0,w-1 do
    if inside(ells,x,y) then
      local ch = "c"
      if not inside(ells,x,y+1) then ch="b" elseif not inside(ells,x,y-1) or not inside(ells,x-1,y-1) then ch="d" end
      put(c,x,y,ch)
    elseif inside(ells,x,y+1) then if (x*7)%11 > 1 then put(c,x,y,"s") end      -- shaded wall of the dip
    elseif inside(ells,x,y-1) then if (x*5)%13 > 2 then put(c,x,y,(x%9<5) and "x" or "w") end  -- lit lip
    elseif inside(ells,x+1,y) then put(c,x,y,"t")
    elseif inside(ells,x-1,y) then put(c,x,y,"w")
    end
  end end
  for _,b in ipairs(beads) do
    if inside(ells,b[1],b[2]) and inside(ells,b[1]+2,b[2]+1) then paint(c,b[1],b[2], b[3]==1 and {"ed","bb"} or {".dd","bb."}) end
  end
  for _,f in ipairs(flowers) do
    if f[3]==1 then paint(c,f[1],f[2],{"WW",".V"}) else paint(c,f[1],f[2],{"W"}) end
  end
  save(c,name,true)
end
local A_L = {{6,11,5,4},{10,8,5,3},{15,10,6,4},{23,6,7,4},{29,4,4,3},{27,10,3,2}}
local BE = {{3,10,1},{8,6,2},{6,12,2},{20,3,1},{24,8,1},{29,3,2},{13,11,1},{25,4,2}}
local FL = {{13,9,1},{17,10,1},{19,7,0},{11,8,0},{21,6,0}}
moss("red_moss_a",34,16,A_L,BE,FL)
moss("red_moss_1",34,16,A_L,BE,FL)
moss("red_moss_2",22,11,{{6,6,5,3},{12,5,6,4},{17,6,4,3}},{{3,5,1},{10,3,2},{15,6,1},{8,7,2}},{{9,4,1},{13,6,0},{11,7,0}})
moss("red_moss_3",12,6,{{4,3,3,2},{8,3,3,2}},{{2,2,1},{7,3,2}},{{5,2,0},{6,3,0}})
do -- B: a red river in the cracks of the stone, forked
  pic("red_moss_b", {
   "..ss..............................",
   ".sddss.....................sss....",
   "..bcddsss.................sddds...",
   "...xbccdds.....ssss......sdccbx...",
   ".....xbbcddsssdddddss..ssdcbbx....",
   "........xbccccccWccddssdccbx......",
   "..........xbbccccccccccWcbx.......",
   "...........sdccWcccccccccdsss.....",
   "........sssdccbbxbbccWccccddddsss.",
   "......ssddccbx.....xbbcccbbbcccdds",
   "....ssdccbbbx........sdccx...xbbcx",
   "...sddcbx.............sdcds.....x.",
   "..sdcbx................xbcds......",
   "..bbx....................xbcs.....",
   "...........................xx.....",
  }, true, 34, 16)
end
do -- C: houseleek, flat red rosettes with grey-green hearts
  local c = L.new(34,16)
  local BIG = {
   "....e...e....",
   "..e.dd.dd.e..",
   "..dd.dcd.dd..",
   "e..ccjljcc..e",
   ".dddjlmljddd.",
   "...ccjljcc...",
   "..ddbbcbbdd..",
   ".bb.bb.bb.bb.",
   ".....b.b....."}
  local MID = {
   "..e...e..",
   "..dd.dd..",
   "eddjljdde",
   "..cjmjc..",
   ".ddcccdd.",
   ".bb.b.bb."}
  local SM = {".e.e.","edjde",".cmc.","bb.bb"}
  paint(c,19,1,MID); paint(c,1,3,MID); paint(c,8,0,SM); paint(c,8,5,BIG); paint(c,23,7,BIG); paint(c,1,11,SM); paint(c,19,11,SM)
  save(c,"red_moss_c",true)
end

------------------------------------------------ 2 rock daisy
local DA = {
 ".YY.....YY....",
 "YOOY...YOOY...",
 ".yy..YY.yy....",
 "..g.YOOY.g.YY.",
 "..g..yy..g.yOy",
 "...g..g.g...g.",
 ".hhg.fg.ghhg..",
 "..fghfgfgffg..",
}
pic("rock_daisy_a", DA); pic("rock_daisy_1", DA)
pic("rock_daisy_2", {"..YY....",".YOOY...","..yy.YY.","...g.yOy",".h.g..g.",".hhg.gh.","..fgfgf."})
pic("rock_daisy_b", { -- bent hard by the wind, all heads one way
 "........YY..YY..",
 "......gYOOgYOOY.",
 "....gg..yggg.yY.",
 "...g..ggg.....Y.",
 "..g..gg..gggYOOY",
 ".gg.g.gg....yy..",
 ".hggggg.........",
 "..ffgfhh........",
})
pic("rock_daisy_c", { -- edelweiss: woolly white stars
 "..W.....W.....",
 "WWYWW.WWYWW...",
 ".WVW...VWV.W..",
 "V.g.V.V.g.WYW.",
 "..g..WYW.gV.V.",
 "..Ug..g.gg.g..",
 ".VUUgUgUgVUgU.",
 "..UfUfUfUfUf..",
})

------------------------------------------------ 3 cushion moss
local CU = {
 "...mmm........",
 "..mllkm..mmm..",
 ".lkkkkjlmllkm.",
 "lkkjkjjjkkkjjl",
 "ijjijjiijjijji",
}
pic("cushion_moss_a", CU); pic("cushion_moss_1", CU)
pic("cushion_moss_2", {"..mmm....",".mllkm...","lkkjkjmm.","ijjijjjji"})
pic("cushion_moss_3", {".mmm..","mlkkj.","ijjiji"})
pic("cushion_moss_b", { -- an old cushion grown into a ring, bare stone inside
 "...mmlmm.mm...",
 ".mlkkjjklmllm.",
 "mlkj......jklk",
 "lkjmm..mmlkkj.",
 ".ijjkklkkjij..",
}, false, 14)
pic("cushion_moss_c", { -- reindeer lichen: pale antler tangle
 "..m..m.x..m.m.",
 ".m.xm.mm.xm.m.",
 "xmmm.xmlmm.mmm",
 ".lmlmllklmlll.",
 "kjlkklkjklkjk.",
})

------------------------------------------------ 4 prickly pear
local PP = {
 ".........YY.....",
 "...qqq..YyyY....",
 "..qPppqq.pp.qq..",
 ".qpppPpoqPpqPpq.",
 ".opPpppoppppppo.",
 "..noooonqPpoooqq",
 "..qqPpq.oppqqPpo",
 ".oppppPonnopppon",
 "..nnoonn..nnnn..",
}
pic("prickly_pear_a", PP, false, 16, 10); pic("prickly_pear_1", PP, false, 16, 10)
pic("prickly_pear_2", {"....YY....","...YyyY...",".qq.pp....","qPpqqPpq..","opppoppPo.",".nooqPpon.","...qpppon.","....nnn..."}, false, 10, 9)
pic("prickly_pear_b", { -- a sprawling chain of long ear pads
 "..............YY",
 ".qq..........qpy",
 "qPpq........qPo.",
 "qppo.......qpon.",
 ".ppPo.qqqq.ppo..",
 "..opoqPppPqpo...",
 "...nqpppppppo...",
 "....noPpppPon...",
 ".....nnoonnn....",
}, false, 16, 10)
pic("prickly_pear_c", { -- barrel cactus, ribbed domes with a yellow crown
 ".....YyYyY......",
 "....qPPYPPq.....",
 "...qPoqPoqPo....",
 "..qPpoPpoPpon...",
 "..qppoPpoPpon.yY",
 "..ppooppoppnnqPq",
 "..opnopnopnnqPpo",
 "...onnonnonnpoPo",
 "....nnnnnnn.nnn.",
}, false, 16, 10)

------------------------------------------------ 5 lichen (flat overlay for rocks)
pic("lichen_a", {".DB.....",".BBDD.S.","..BBBBSR",".SA.BBA.",".RR..A.."}, true)
pic("lichen_1", {".DB.....",".BBDD.S.","..BBBBSR",".SA.BBA.",".RR..A.."}, true)
pic("lichen_2", {"..DD..",".DBBB.","S.BBA.","R..A.."}, true)
pic("lichen_3", {".DB.","BBA.","..SR"}, true)
pic("lichen_b", {"..DDD...",".D...B..",".D.S.B.S",".B...ASR","..BAA..."}, true)

------------------------------------------------ wild card: a giant footprint in the stone
do
  local c = L.new(28,17)
  local sole = {{7,11,6,4.6},{13,11,5,2.7},{18,9,6,5}}
  local toes = {{26,7,1.8,2.2},{25,2,1.6,1.4},{21,1,1.5,1.2},{17,1,1.3,1.2},{13,3,1.2,1.1}}
  local all = {} for _,e in ipairs(sole) do all[#all+1]=e end for _,e in ipairs(toes) do all[#all+1]=e end
  for y=0,16 do for x=0,27 do
    if inside(all,x,y) then
      local ch = "t"
      if not inside(all,x,y-1) then ch="s" elseif not inside(all,x,y+1) then ch="v" end
      put(c,x,y,ch)
    elseif inside(all,x,y-1) then put(c,x,y,"x") end
  end end
  -- rain water in the heel, red moss creeping out of the arch
  paint(c,3,10,{"..nnnn..",".nooooo.","nooPPoop",".ppppp."})
  paint(c,15,10,{"..dde..",".dcccdd","dccWccb",".bbccb.","...bb.."})
  save(c,"wild_footprint",true)
end
