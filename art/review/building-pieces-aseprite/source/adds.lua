-- the things put on walls, the coat and the damage. Letter rows placed by hand; run in Aseprite after walls.lua and roof.lua
local K=dofile("kit.lua") dofile("walls.lua")
local rgbA=app.pixelColor.rgbaA
local function A(im,x,y) return rgbA(im:getPixel(x,y)) end
local function load(p) return Image{fromFile=p} end
-- clay coat -----------------------------------------------------------------
local coat={
 front={clay_1={{"..CC...CCC...CC.",".CCCC.CCCCCC.CCC","CCCccCCCccccCCcc","CcccccccccccCccc","cccccccccccccccc","cccccccccccccccc","ccCCcccccccccccc","cccccccccccccccc","cccccccccckkcccc","cccccccccccccccc","cccccccccccccccc","cccckkcccccCCccc","cccccccccccccccc","cccccccccccccccc","cccccccccccccccc","kccccckccccccckc","kkckkkkkckkckkkk","k.kk.kkk.k.kkk.k"},0,5},
  dry_grass_1={{"","...T","....T.......T","...........T","","","......TT","","","..T..........T",".T..........T","","........T",".........T"},0,8}},
 side={clay_1={{"cCc....cck","CCcc..cccc","cCc....cck","cccc..cckk","Ccccccccck","cCcc.ccckk","cc......ck","Ccc....cck","cCcc..cccc","cccccccckk","CCcccccck.","cCc....cck","ccc....cck","Cccc..cckk","cCcccccccc","ccccccckck"},3,0},
  dry_grass_1={{"",".T","","","........T",".......T","","","","T",".T","","","","",""},3,0}},
 en={clay_1={{"CCc....cck","CCCc..cccc","CCCccccccc","CCccccccck","Ccccccccck","cccccccccc","Cccccccccc","cccccCCccc","ccccccccck","Ccccccccck","cccccccccc","cckkcccccc","cccccccccc","Cccccccccc","ccccccccck","cccccccccc","ccccccckkc","cccccccccc","cccccccccc","ckccccccck","kkckkkkckk","k.kk.kk.kk"},3,1},
  dry_grass_1={{"","","","...T","....T","","","","","......TT","","","","..T","...T"},3,2}}}
-- damage: cuts and holes, a little and a lot --------------------------------
local dmg={
leaf_wall={
 {front={{"...g..","..gKgn",".gKVKg","gKVKKg",".gKKg.","..gKgY","...g.y",".....n"},5,7},side={{"..g...",".gKg..","gKVKg.",".gKKgY","..gg.y"},5,6},en={{"...g..","..gKgn",".gKVKg","gKVKKg",".gKKg.","..gg.Y",".....y"},4,8}},
 {front={{"..........HH....",".....gg...KR....","....gKKg.HKKH...","...gKVVKg.LKRn..","..HKVVVVKgKL....",".HRKVVVVVK......","..KgKVVVKg......","...LKVVKKgY.....",".....gKKg.y.....","..n...gg...gg...",".Y.g......gKVg..",".yn......gKVKg..","..........gKg.Y.","...........g.yn."},0,5},
  side={{"...gg...","..gKKg..",".gKVVKg.","gKVVVVKg","HKVVVVKg","RKKVVKgY",".LgKKg.y","...gg..n"},4,3},en={{"...gg...","..gKKg..",".gKVVKgn","gKVVVVKg","HKVVVVKH","RKKVVVKR",".LKVVKgY","..gKKg.y","...gg..n","","..gg....",".gKVg...","..gg...."},4,5}}},
log_wall={
 {front={{"......HHR.......","....HHRRKK......","....KKKKL.......","................","...........RHH..",".........HRRKK..",".........KKK...."},0,10},side={{"..HH..",".HRRK.","..KKLK",".....K"},5,3},en={{"..HHR.",".HRRKK","..KKK.","","","RHH...","KKRRH.","..KKK."},5,8}},
 {front={{"..........K.....",".....H...KVK....","....HRH.HKVVH...","...HRRRKRKVKRH..","..HRRKKVVVVVRR..",".KKKVVVVVVVVKK..","....KKVVVVKKRH..","..R..HKKKKHRRK..",".HRH.RRHHRRKK...","KKRRHKKRKKK.....","..KKK..K........",".........HHR....","........HRRKK..."},0,6},
  side={{"..HHH...",".HRRRK..","HRKVVKH.","KKVVVVRK",".KVVVKRK","..KKKRH.","...HRK.."},4,4},en={{"..HHH...",".HRRRKH.","HRKVVVRH","KKVVVVVK","RKVVVVKR",".RKKVKRH","..HRKRK.","...KHK..","","..RHH...",".KKRRH..","...KKK.."},4,6}}},
stone_wall={
 {front={{"......K.........",".....KV.........","....KK..........","...VKVK.....K...",".....VKK...KV...","......SK..KK....",".......KKKK.....","........VKV.....",".........KK.....","..........VK...."},0,5},side={{"...K..","...KV.","..KK..",".KVK..",".K..K.","....VK"},5,4},en={{"...K..","...KV.","..KK..",".KVK..",".K..K.","....VK","...KV.","...K.."},5,7}},
 {front={{"....V.....V.....","...VVV...VV.....","..kVVVVk..V.....",".kKKKKVVk.VV....",".VKKKKKVk..Vv...","..kKKKKk...V....",".V.kkVkk..VkVVk.",".VV..V...kKKKKVk","..V......VKKKKKk","..VV......kkKkk.","............V...","..Ss.........V..",".Sssv.....Ss....","..vv.....Sssv...","..........vv...."},0,5},
  side={{"..V.....","..VVkk..",".kKKKVk.",".VKKKKk.","..kKKk.V","...V..VV","..VV..V."},4,4},en={{"..V.....",".VVkk...",".kKKKVk.",".VKKKKVk","..kKKKk.","...Vk...","...VV...",".V...V..",".VVk.VV.","..KKk.V.","..kk...."},4,6}}},
gate={
 {front={{".....H..","..H.KKR.","..KKR...","........","....HR..","...KKKH.",".....KK."},4,8},side={{"RHK.","KKR.",".KK."},6,7},en={{".HR..","KKKR.","..KK."},5,8}},
 {front={{"....K.....","...HVK....","..HRVVKR..","..KVVVVRH.",".HRVVVVK..","..RKVVKRK.","....KVRH..","...HRKK...","....KK.H..","......KRR.",".....KVVK.","......KK.."},3,6},side={{"RHKR","KVVK","RVVK","KKRH",".HK."},6,6},en={{"..H..",".RKH.","KVVKR","RKVVK",".HKK."},5,8}}},
leaf_roof={
 {front={{".....gg.........","...gKKKg........","..gKVVVKgn......",".gKVVVVKg.......","..nKVVKg.Y......","...gKgn.ny......",".....Y...n......"},6,8}},
 {front={{"......ggg...............","....gKKKKgg.............","..ngKVVVVKKg............","..gKVVVVVVVKgn..........",".gKVVVVVVVVVKg..........","gKHRLLRLLHRVVKg.........",".gDMMMDMMMDKVKgn........","..gKVVVVVVVVKg.Y........","...gKVVVVVKKg.ny........","..Y.ngKKKKg....n........",".ny...ggg...............","..n.............gg......","..............ggKKg.....",".............gKVVVKg....","............ngKVVVVKg...",".............gKKVVKgn...","..............nggKg.Y...",".................n.ny..."},3,5}}}}
local SH={"","_side","_end","_corner_back_left","_corner_back_right","_corner_front_left","_corner_front_right","_tee_down","_tee_up","_tee_right","_tee_left"}
local function save(name,w,h,ls)
  local s=Sprite(w,h,ColorMode.RGB) local all=Image(w,h,ColorMode.RGB)
  for i,p in ipairs(ls) do local l=i==1 and s.layers[1] or s:newLayer() l.name=p[1] if l:cel(1) then s:deleteCel(l:cel(1)) end
    s:newCel(l,1,p[2],Point(0,0)) all:drawImage(p[2],Point(0,0)) if #ls>1 then p[2]:saveAs("out/"..name.."_part_"..p[1]..".png") end end
  all:saveAs("out/"..name..".png") s:saveCopyAs("out/"..name..".aseprite") s:close() end
-- one part of an overlay, shaped to a wall: front rows on its front, side rows on its side, nothing outside the wall
local function shaped(k,sh,sets)
  local base=load("out/"..k..sh..".png") local im=Image(16,24,ColorMode.RGB)
  local first,second="front",nil local n=sh:sub(2)
  if n:find("^side") then first="side" elseif n=="end" then first="en" end
  local cover local sec=SECOND[k][n]
  if sec then second=sec[1] if n=="tee_up" then first="side" end cover=Image(16,24,ColorMode.RGB)
    for _,p in ipairs(BPARTS(k,{{second,{0,sec[2],15,23}}})) do for q=2,#p do K.stamp(cover,p[q]) end end end
  local a=Image(16,24,ColorMode.RGB) local b=Image(16,24,ColorMode.RGB)
  for _,g in ipairs(sets(first)) do K.stamp(a,g) end if second then for _,g in ipairs(sets(second)) do K.stamp(b,g) end end
  for y=0,23 do for x=0,15 do if A(base,x,y)>0 then local s=(cover and A(cover,x,y)>0) and b or a if A(s,x,y)>0 then im:drawPixel(x,y,s:getPixel(x,y)) end end end end
  return im end
for _,k in ipairs{"leaf_wall","log_wall","stone_wall","gate"} do
  local list={table.unpack(SH)} if k=="gate" then for _,x in ipairs{"_open","_untied","_side_open","_side_untied"} do list[#list+1]=x end end
  for _,sh in ipairs(list) do
    if k~="stone_wall" then local ls={} for i,p in ipairs{"clay_1","dry_grass_1"} do
      ls[i]={p,shaped(k,sh,function(v) local g=coat[v][p] if v=="side" then return {g,{g[1],g[2],g[3]+16}} end return {g} end)} end
      for y=0,23 do for x=0,15 do if A(ls[1][2],x,y)==0 then ls[2][2]:drawPixel(x,y,0) end end end
      save("daub_"..k..sh,16,24,ls) end
    for lv=1,2 do save(k..sh.."_damage_"..lv,16,24,{{"damage",shaped(k,sh,function(v) return {dmg[k][lv][v]} end)}}) end
  end end
-- roof: the clay is smeared row by row, leaf tips still show between
local RC={{{".CCCCC.CCCCCCC..","CCCcccccCCcccccc","cccccccccccccccc","cccccccccccccccc","ccccckccccccckc.",".kckk.kkck.ckkk.","..k....k....k..."},{"..CCCCCC.CCCCC..",".CCCcccccccCCccc","cccccccccccccccc","cccccccccccccccc","kccccccckccccccc",".kkk.kckk.kkckk.","...k...k....k..."}},
 {{"","","....TT"},{"","","","...........T","..........T"}}}
local function roofcoat(name,h,src)
  local base=load("out/"..src..".png") local ls={}
  for p=1,2 do local im=Image(32,h,ColorMode.RGB) for j=0,3 do for i=-1,2 do K.stamp(im,{RC[p][(i+j)%2+1],i*16+(j%2)*6,j*8+(h==12 and 1 or 0)}) end end
    for y=0,h-1 do for x=0,31 do if A(base,x,y)==0 or (h==12 and y>6) then im:drawPixel(x,y,0) end end end ls[p]={p==1 and "clay_1" or "dry_grass_1",im} end
  save(name,32,h,ls) end
for _,q in ipairs{"","_edge_left","_edge_right","_edge_back","_corner_back_left","_corner_back_right","_narrow","_single"} do roofcoat("daub_leaf_roof"..q,32,"leaf_roof"..q)
  for lv=1,2 do local im=Image(32,32,ColorMode.RGB) K.stamp(im,dmg.leaf_roof[lv].front) save("leaf_roof"..q.."_damage_"..lv,32,32,{{"damage",im}}) end end
for _,q in ipairs{"","_left","_right","_both"} do roofcoat("daub_leaf_roof_front"..q,12,"leaf_roof_front"..q) end
-- shelf, lamp, bells ---------------------------------------------------------
K.build("shelf",16,24,{{"plank_1",{{"HHHHHRHHH.HHHHH.","HRRRLRRRRRRLRRRM","LMMMMMMLMMMMMMMD",".KKDKKKKK.KKDKK."},0,11}},{"tie_1",{{".R",".r","","RH","Rr","rr",".R"},2,8},{{"R.","r.","","HR","rR","rr","R."},12,8}}})
K.build("shelf_side",16,24,{{"plank_1",{{"KHHR","KHRM","KHRL","HRRM","HLRM","HRRM","HRRM","HRLM","HRRM","HRRM","RLRM","HRRM","HRRM","LMMD"},12,1}},{"tie_1",{{"rRHR"},11,3},{{"rRRH"},11,11}}})
K.build("shelf_side_left",16,24,{{"plank_1",{{".HHR","HRRM","HRLM","HRRM","HLRM","HRRM","HRRM","HRLM","HRRM","HRRM","RLRM","HRRM","HRRM","LMMD"},0,1}},{"tie_1",{{"RHRr"},1,3},{{"HRRr"},1,11}}})
local tie={"..rR..",".r..R.",".R..r.","..rr.."}
local bot={"..QQ..",".QqqQ.",".WWwq.","QWwwqQ","QWwwqQ","QWwwqQ","QwwqqQ",".QQQQ."}
K.build("lamp",16,24,{{"empty_bottle_1",{bot,10,6}},{"tie_1",{tie,10,3}}})
K.build("lamp_full",16,24,{{"empty_bottle_1",{bot,10,6}},{"tie_1",{tie,10,3}},{"resin_1",{{".Ff.","Fffe","feee"},11,10}}})
local fl={{"..QQ..",".QfqQ.",".FFfw.","QFZFfQ","QZZFfQ","QFZFfQ","QffeeQ",".QQQQ."},{"..QQ..",".QqfQ.",".wFFf.","QfZFFQ","QFZZFQ","QFZZfQ","QfeefQ",".QQQQ."},{"..QQ..",".QqqQ.",".wFfw.","QFFFfQ","QFZFfQ","QZZZfQ","QeffeQ",".QQQQ."}}
for i=1,3 do K.build("lamp_burning_"..i,16,24,{{"flame",{fl[i],10,6}},{"tie_1",{tie,10,3}}}) end
local string={"rR...........Rr","..RrR.....RrR..",".....RrHrR....."}
local shell={{".KKKK.","KLLLLK","KDooDK","KMMMDK",".KMDK.","..KK.."},{".KKKK.","KLLLLK","KDooDK","KMMDDK",".KMDK.","..KK.."}}
local can={{".VVV.","VSSsV","VEEEV","VSsuV","VssuV",".VVV."},{".VVV.","VSSsV","VEEEV","VSsuV","VsuuV",".VVV."}}
for n,p in pairs{shell=shell,empty_can=can} do
  K.build("bell_"..n,16,24,{{"tie_1",{string,0,5}},{n.."_1",{p[1],1,8}},{n.."_2",{p[2],n=="shell" and 9 or 10,8}}})
  K.build("bell_"..n.."_side",16,24,{{"tie_1",{{"rRrR","...r","...R","..r.","..R.","..r.","..R.","..r."},9,2}},{n.."_1",{p[1],10,4}},{n.."_2",{p[2],10,11}}}) end
K.build("bell_moss",16,24,{{"moss_1",{{".yY......yY.","nyyn....nyyN","Gnnn....Gnnn",".GG......GG."},2,10}}})
K.build("bell_moss_side",16,24,{{"moss_1",{{".yY.","nyyN","Gnnn",".GG."},11,5},{{"yYy.","nyyN",".Gn."},11,12}}})
-- hearth and spit: 36 x 32, the 24 x 24 campfire sits at 6,5 --------------------
local a={"..SSSs..",".SSssssu","SSssssuv","sssssuuv","usuuuvvV",".vvvvvV."} local b={".SSSs.","SSsssu","Ssssuv","sssuuv","uuuvvV",".vvvV."} local c={".SSs.","SSssu","sssuv","uuvvV",".vvV."}
local d={".Sssu.","Sssuuv","ssuuvv",".vvvV."}
local ring={}
for _,q in ipairs{{8,12,23},{9,8,27},{10,6,29},{11,5,30},{12,4,31},{13,3,32},{14,2,33},{15,2,33},{16,2,33},{17,2,33},{18,2,33},{19,2,33},{20,2,33},{21,3,32},{22,3,32},{23,4,31},{24,5,30},{25,6,29},{26,8,27},{27,10,25},{28,12,23}} do
  local r={} for x=q[2],q[3] do r[#r+1]=(q[1]<11+(x-17)*(x-17)//40 or x<q[2]+4) and "k" or ((x*x+q[1]*7)%23==0 and "C") or "c" end ring[#ring+1]={{table.concat(r)},q[2],q[1]} end
K.build("hearth",36,32,{{"clay_1",table.unpack(ring)},{"stone_1",{d,11,6},{d,17,5},{d,23,7},{c,6,8},{c,28,9}},{"stone_2",{b,1,12},{b,0,18},{b,29,13},{b,30,18},{c,3,23},{c,28,23}},{"stone_3",{b,7,25},{a,13,26},{b,21,26},{c,26,25}}})
local post={"H...H.","LK.oMK","oLKLMK",".oLMK.",".oLMK.",".oLMK.",".oLMD.",".oLMK.","oLMDK.","oLMK..","oLMK..","oLMDK.",".oLMK.",".oLMK.",".oLMK.",".oLMK.",".oLDK.",".oLMK.","oLMDK.","oLMK..","oLMK..","oLMDK.",".oLMK.",".oLMK.",".oLMDK",".oDKK."}
K.build("spit",36,32,{{"branch_1",{post,0,4},{post,30,5},{{"HL..................................","RLLLLL....................LLLLLLLLLM","DMMMMLLLLLLLLL......LLLLLLLMMMMMMMMD","KDDDDMMMMMMMMLLLLLLLMMMMMMMDDDDDDDK.","..KKKDDDDDDDMMMMMMMMDDDDDDKKKKK.....","........KKKKDDDDDDDDKKKK............"},0,4}},
 {"tie_1",{{"rR.","RrR","rRr","RrH",".rR"},1,4},{{".Rr","RrR","rHr","RrR","rR."},31,4}}})
-- crafting table additions: 24 x 24 over the table ------------------------------
K.build("whetstone",24,24,{{"clay_1",{{"kcCcccCcckk",".kcckkcckk."},0,10}},{"stone_1",{{".SSSSSSSs..","SSsssssssS.","SsuwWWwusSs","SsssuuusssV","vuuuuuuuuvV",".VVVVVVVV.."},0,5}}})
K.build("saw_edge",24,24,{{"flint_1",{{".A..A...A..A","AAaAAa.AAaAa","AaaAabAAabab","aabaabaabaaB"},12,4}},{"rope_1",{{"HRLRHRLLRHRM","rRMRrRMMRrRD","KrDKrKDDKrDK"},12,8}}})
-- stockpile: two branch rails, 40 x 20, its middle is the spot -------------------
local function rail(y,bow,nick) local im={} for r=1,9 do im[r]={} for x=1,38 do im[r][x]="." end end
  for x=1,38 do local d=bow[(x-1)//4+1] local c={"L","M","D","K"} if x<=2 then c={"H","R","r","D"} elseif x==38 then c={"D","D","K","K"} elseif x%nick==5 then c[2]="D" elseif x%nick==9 then c[1]="H" end for i=1,4 do im[d+i+3][x]=c[i] end end
  for _,x in ipairs{4,34} do for r=1,5 do im[r][x]="L" im[r][x+1]="M" im[r][x+2]="K" end im[1][x]="H" im[1][x+1]="H" im[1][x+2]="." end
  local o={} for r=1,9 do o[r]=table.concat(im[r]) end return {o,1,y} end
K.build("stockpile",40,20,{{"branch_1",rail(0,{1,1,0,0,0,0,0,1,1,1},13)},{"branch_2",rail(10,{0,0,1,1,1,1,1,0,0,0},11)}})
-- home ------------------------------------------------------------------------
K.build("seat",22,13,{{"log_1",{{"...HHHHRHHHHHHRHH...",".HHRRRRRHRRRRRRRHHH.","HRRRLRRRRRRLRRRHHrHH","RLLLRLLLLRLLLRHHrHrHK","LMMMMLMMMMMMLMHrHHrHK","LMMDMMMMLMMMMMHHrrHHK","MMMMMMDMMMMMDMMHHHHLK","DMMDMMMMMDMMMDDMLLDK","oDMMMDDMMMMDDMDDDDK",".oDDDDDMDDDDDDKKKK","..oDK.......oDK","..oKK.......oKK"},1,1}}})
local wv={"HTTTjyNn","TTTJjYyN","JJJjjyNn","jyNnHTTT","jYyNTTTJ","jyNnJJJj"}
local function mat(i) local p={"palm_leaf_"..i} local lo={0,0,2,1,0,3,1,0,2,0,1,3,0,1,2} 
  for r=0,4 do local y=(i-1)*5+r local row="" for x=0,27 do row=row..wv[(y%6)+1]:sub((x+(y//6)*4)%8+1,(x+(y//6)*4)%8+1) end
    local l=lo[y+1] local rr=lo[15-y] p[#p+1]={{(" "):rep(l)..row:sub(l+1,28-rr)},1,y+1} end
  p[#p+1]={{"T","","y"},0,(i-1)*5+1} p[#p+1]={{"J","","T"},29,(i-1)*5+2} return p end
K.build("mat",30,18,{mat(1),mat(2),mat(3),{"fibre_1",{{"R","H","","R","r","","H","R","","R","r","","H"},4,2},{{"H","R","","r","R","","R","H","","r","R","","R"},25,2}}})
local soft={
 dry_grass={"TrTJTTrJTRTr","rTTTrJTTRTJT","TJrTTTTrTTrT","TTTJrTRTJTTT","JTrTTrTTTrTJ","TTRTJTTrTTTr"},
 moss={"nyyNnnyYnnNn","NnyYynNnynnG","GnnynnnGnnyy","nyNnnGnyYynn","yYynnnnnyNnG","nNnGnyynnnnN"},
 husk={"MLJMRLMJLMMR","LMRMJMLMMRLJ","JMMLMRJMLMMM","MRLMMLMMRJML","MLMJRMMLMMLM","RMMLMJMRLMJM"}}
local edge={dry_grass={"J","j"},moss={"G","g"},husk={"D","K"}}
local up={2,1,1,0,1,0,0,1,1,0,0,1,0,1,1,0,1,1,0,0,1,1,2,1,2,3} local ends={3,1,0,1,0,2,0,1,0,2,1,0,1,3}
for n,t in pairs(soft) do local function fill(h) local p={n.."_"..h}
    for y=0,13 do for x=(h==1 and 0 or 13),(h==1 and 12 or 25) do local lift=(h==1 and 1 or 0)
      if y>=up[x+1] and x<=25-ends[y+1] then local ch=t[y%6+1]:sub((x+(y//6)*5)%12+1,(x+(y//6)*5)%12+1)
        if y>=12 then ch=edge[n][1] end if y==13 then ch=edge[n][2] end if h==1 and x==12 and y>1 then ch=edge[n][1] end
        if y==up[x+1] and x%3>0 then ch=({dry_grass="H",moss="Y",husk="L"})[n] end
        p[#p+1]={{ch},7+x,3+y-(h==1 and 1 or 0)} end end end return p end
  K.build("bed_"..n,36,22,{fill(1),fill(2),{"log_1",{{"..LLLM..",".LLMMMK.","HLLMDMDK","HLMMMMDK","LLMMDMDK","LLMMMMDK","LMMMMMDK","LLMDMMDK","LLMMMMDK","LLMMMDDK","LMMMMMDK","LLMMMMDK","RHHHHHRK","HHrrrHHK","HrHHHrHK","HrHrHrHK","HrrHHrLK","MHHrrHLK",".MLLLDK.","..KKKK.."},0,1}},
   {"branch_1",{{"....................HLLLL..","HLLLLL.......LLLLLLLLMMMMDK","LMMMMMLLLLLLLMMMMMMMMDDDDK.","KDDDDDMMMMMMMDDDDDDDDKKKK..",".KKKKKDDDDDDDKKKKKK........","......KKKKKKK.............."},7,15},{{"HR.","LMK","LMK","LMK","LDK","oMK","LMK","LMK","LMK","LDK","LMK","LMK"},32,5}}}) end
-- cosy icon: 28 x 24 -------------------------------------------------------------
local house={".........ooDDDDDDDoo........","......ooDMLLLHLLLLMDoo......","....ooMLLLLHLLLLLHLLLMoo....","..ooMLLMMMMMMMMMMMMMMLLMoo..",".oMLLMMLLLLLLHLLLLLLLMMLLMo.","oMLLMLLLHLLLLLLLLHLLLLLMLLMK","oDMMMMMMMMMMMMMMMMMMMMMMMMDK","oLLLLHLLLLLLLHLLLLLLLHLLLLMK","KDDDDDDDDDDDDDDDDDDDDDDDDDKK",".KKKKKKKKKKKKKKKKKKKKKKKKKK.","..oRRLRRRRRLRRRRRLRRRRRLRK..","..oLLLLLLLLLLLLLLLLLLLLLMK..","..oDooooDooooDDooooDooooDK..","..oRoKKoRoKKoRRoKKoRoKKoRK..","..oLoKKoLoKKoLLoKKoLoKKoMK..","..oDoKKoDoKKoDDoKKoDoKKoDK..","..oRooooRooooRRooooRooooRK..","..oLLLLLLLLLLLLLLLLLLLLLMK..","..oDDDDDDDDDDDDDDDDDDDDDDK..","..oRRRLRRRRRRLRRRRRRLRRRLK..","..oLLMLLLLLMLLLLLMLLLLLMMK..","..KKKKKKKKKKKKKKKKKKKKKKKK.."}
local wins={5,10,16,21} local ls={{"house",{house,0,1}}} for i=1,4 do ls[#ls+1]={"window_"..i,{{"ZF","Ff","fe"},wins[i]+1,14}} end
K.build("cosy_house",28,24,ls)
-- mended tools: a fibre wrapping over each tool's own handle, laid between two marks along it
local M={flint_axe={-12,-7},stone_axe={-11,-5},flint_pickaxe={-11,-5},stone_pickaxe={-11,-4},digging_stick={2,7},flint_spear={-12,-6},flint_knife={-11,-4},fishing_rod={-6,1},hook_rod={-6,1},flint_spear_held={-10,-3}}
local function wrap(n,test) local t=load("ref/art/items/"..n..".png") local im=Image(t.width,t.height,ColorMode.RGB)
  for y=0,t.height-1 do for x=0,t.width-1 do if A(t,x,y)>0 then local v=test(x,y) if v then local p=t:getPixel(x,y) local lum=app.pixelColor.rgbaR(p)+app.pixelColor.rgbaG(p)
    local ch=v==0 and "o" or lum>190 and "1" or "2" im:drawPixel(x,y,K.col(K.C[ch])) end end end end
  save("mended_"..n,t.width,t.height,{{"wrapping",im}}) end
for n,m in pairs(M) do wrap(n,function(x,y) local d=x-y if d>=m[1] and d<=m[2] and (n~="fishing_rod" and n~="hook_rod" or x<11 and (y<10 or x<6)) then return (d-m[1])%3==2 and 0 or 1 end end) end
wrap("fire_bow",function(x,y) if x<=4 and y>=6 and y<=10 then return (y+x//2)%3==0 and 0 or 1 end end)
