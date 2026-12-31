local K=dofile("kit.lua")
local function rep(a,n) local o={} for i=1,n do o[i]=a[(i-1)%#a+1] end return o end
local function cat(...) local o={} for _,t in ipairs{...} do for _,r in ipairs(t) do o[#o+1]=r end end return o end
local W={}   -- kind -> {order, front, side, side_x, end_}; each a map part -> {rows,x,y}
---------------------------------------------------------------- FRAME
W.frame={order={"branch_1","branch_2"},sx=4,
 front={branch_1={{"H...H.","oLK.MK","oLMoMK",".oLMDK",".oLMDK",".oLMK.",".oLMK.","oLMDK.","oLMDK.","oLMDK.","oLMMDK","oLDMK.","oMLDK.","oLMDK.",".oLMDK",".oLMDK",".oLMK.","oLMDK.","oLMDK.","oLMDK.","oLMDK.","oLMDDK",".oDKK."},0,1},
  branch_2={{".H...H",".oL.MK",".oLMDK","..oLMK","..oLMK",".oLMDK",".oLMK.",".oLMK.",".oLMDK","..oLMK","..oLMK","..oLMK",".oLMDK",".oLMK.",".oLDK.",".oLMK.",".oLMDK","..oLMK","..oLMK","..oLMK",".oLMDK",".oLMDK","..ODK."},10,1},
  branch_2b={{"HLLL.......LLLLM","HRLLLLL..LLLMMMD","DMMMMMLLLLMMMDDK",".KKDDDMMMMDDKKK.","....KKKDDKKK...."},0,3}},
 side={branch_1={{"H....H.","MK..LK.","oLKoMK.",".oLMK..",".oLMK..",".oLMK..",".oLMK..","..oLMK.","..oLMK.","..oLMK.",".oLMK..",".oLMK..",".oLMK..",".oDK..."},4,1},
  branch_2={{"..oLMK..","..oLMK..","..oLMK..","..oMLK..","..oLMK..","..oLMK..","..oLMDK.","...oLMK.","...oLMK.","H..oLMKH","MK.oLMLK","oLKLMDMK",".KDMLMK.","..oLMK..","..oLMK..","..oLMK.."},4,0}},
 en={branch_1={{"H.....H.","MK...LK.","oLK.oMK.",".oLMMK..","..oLMK..","..oLMK..","..oLMK..","..oLMDK.","..oLMDK.","..oMLDK.","..oLMK..",".oLMDK..",".oLMDK..",".oLMK...",".oLMDK..","..oLMK..","..oLMK..","..oLMK..","..oLMDK.","..oLMDK.",".oLMDDK.","..oDKK.."},4,2},
  branch_2={{"..oLMK..","..oLMK..","..oLMK..","..oLMK..","..oHHR..",".oHRrHK.",".oHrRHK.","..KHHK..","...KK..."},4,0}}}
W.frame.front.branch_2[1][23]="..oDK."
---------------------------------------------------------------- LEAF: the front is the game's own wall
local post={".ttt.","tHHHt","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK","oLMDK",".oDK."}
W.leaf_wall={order={"palm_leaf_1","branch_1","branch_2","vine_1","moss_1"},sx=3,
 front={palm_leaf_1={{"...n..","nnnnnn","GNNNNn","nnnnnn","nnnGGG","nnnGGN","nnGGnn","GGnnnn","nnNNnn","nnnnnn","GGGGnn","nnGGGn","nnnnnn","GGnnnG","GNNNNn","nnnnnn","nGGGnn","GGGGGG","gggggg"},5,4},
  branch_1={post,0,2},branch_2={post,11,2},
  vine_1={{"rrr....rrrrrrrrr","...rrrrr........",".................",".................",".................","......rrrr......","rrr.......rrrrrr"},0,11},
  moss_1={{"yYy......","yyyy.....",".........",".........","......yYy","yYy...yyy","yyyy.....",".........",".........",".........","......yYy",".......yyy"},4,9}},
 side={palm_leaf_1={{".GnNnnGg..","GnNYnnnGg.",".nNnNnnGg.","GnNnnnNGgg",".NnnGnnGg.","GnnGGnnnGg","gGnNnnNnGg",".GNNnnnGg.","GnYNnNnGg.",".GnnnNNnGg","GNNnnnnGg.",".nnnGnnGg.","GnNnnNnnGg",".GnGGnnGg.","GnNnnNnnGg",".GnNYnnGg."},3,0},
  branch_1={{".ttt.","tHHHt","tHRHt","oLMDK",".KKK."},5,1},branch_2={{".ttt.","tHHHt","tHRHt","oLMDK",".KKK."},5,9},
  vine_1={{".......r.","..rrrrr..","rr.......",".........",".........",".........",".........",".rr....r.","r..rrrr.."},3,6},
  moss_1={{"yY......","yy......","........","......y.",".....yy."},3,3}},
 en={palm_leaf_1={{".GnNnnnGg.","GnNYnnnnGg",".nNnnnnnGg","GnnnnnnnGg",".NNnnnnNnG","GNnnnnnnNg","nnGnnnnGnG","nGnnnnnGGg","GnNnnnnnnG",".NNnnnnNnG","GnGnnnnGGg","nGNnnnnnnG","nNnnnnnNNG","GnnnnnnnGg",".nNnnnnGnG","GNNnnnnnnG","nGnnnnnNng","GnnnnnnnnG","GGnnnnnGGg",".GGnnnnGg.",".gGGGGGgg.","..gggggg.."},3,1},
  branch_1={post,5,2},branch_2={{"ttt","HHH"},6,0},
  vine_1={{".rrr...rr.","r..rrrr..r","..........","..........","..........","..........","..........","r..rrr....",".rr...rrrr"},3,10},
  moss_1={{"yY.......","yyy......",".........",".........","........y",".......yy",".........","yy.......",".y......."},3,8}}}
---------------------------------------------------------------- LOG: the front is the game's own wall
local function log(top,n,nick) local o={} for i,r in ipairs(top) do o[i]=r end for i=#top+1,n do o[i]=(nick and i>nick and i<=nick+5) and "MDMDK" or "LMMMD" end return o end
local ringN={"RHHHRK.","HHHHHHK","HHrrHLK","MHHHLDK","MLMMDDK"}
W.log_wall={order={"log_1","log_2","log_3","rope_1"},sx=4,
 front={log_1={{".HHH.","HHrHH","HHHHL","LHHHD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD","LMDMD","LMDMD","LMDMD","LMDMD","LMDMD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD"},0,2},
  log_2={{".HHH.","HHrHH","HHHHH","HHHHD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD","LMDMD","LMDMD","LMDMD","LMDMD","LMDMD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD"},5,1},
  log_3={{".HHH.","HHrHH","HHHHH","LHHHD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD","LMDMD","LMDMD","LMDMD","LMDMD","LMDMD","LMMMD","LMMMD","LMMMD","LMMMD","LMMMD"},11,4},
  rope_1={{"RRHRRRRHRRRRHRRR","rrrrrrrrrrrrrrrr","","","","","","","","RRHRRRRHRRRRHRRR","rrrrrrrrrrrrrrrr"},0,8}},
 side={log_1={{"..RHHHR.",".HHHHHHK",".HRrrRHK",".MHRRHLK",".MLMMDDK",".MMMDDK."},4,0},
  log_2={{".RHHHR..","HHHHHHK.","HRrrRHK.","MHRRHLK.","MLMMDDK."},4,6},
  log_3={{"..RHHHR.",".HHHHHHK",".HRrrRHK",".MHRRHLK",".MLMMDDK"},4,11},
  rope_1={{"R......r","","","","","r.....r.","R.....R.","","","","r......r","R......r"},4,4}},
 en={log_3={{"..RHHHR.",".HHHHHHK",".MHHHHLK"},4,0},
  log_1={cat({".RHHHR..","HHHHHHR.","HRrrrRHK","HRrHHrLK","MHRrrRDK","MLLMMDDK"},rep({"MLMMMDDK","MLMMMDDK","MLMDMDDK","MLMDMMDK","MLMDMDDK","MLMMMDDK","LLMMMDDK"},14),{".MMMDDK."}),4,2},
  rope_1={{"RRHRRRRr","rrrrrrrr","","","","","","","","RRHRRRRr","rrrrrrrr"},4,8}}}
---------------------------------------------------------------- STONE
W.stone_wall={order={"clay_1","stone_1","stone_2","stone_3"},sx=3,
 front={clay_1={{"..kcck.kcc.kcck.","ccccccccccccccck","cCckccCcckccCcck","ccccccccccccccck","cckcccccccckccck","cCcccCckccCcccck","ccccccccccccccck","ckcccCccccckcCck","ccccccccccccccck","cCckccccCcccccck","cccccckccccccckk","cckcccccccCccckk","cccCccccckccccck","ckccccccccccckkk","ccccckccccccccck","ckkccccckkccckkk",".kkkkkkkkkkkkkk."},0,6},
  stone_3={{"..SSS....SSSS...",".SSSss..SSSsssu.","SSsssuvSSssssuuv","SsssuuvSsssssuuv","sssuuvvsssssuuvv","usuuuv.ususuuuv.",".vvvv...vvvvvv.."},0,2},
  stone_2={{"SSs...SSSs...SSs","SssuvSSsssuv.Ssu","ssuuvSssssuuvSsu","suuvvsssuuuvvsuu","uvvv.uuuuvvv.uuv",".....vvvvv....v."},0,9},
  stone_1={{"..SSSSSs..SSSs..",".SSssssu.SSsssu.","SSsssssuvSssssuv","SssssssuvSsssuuv","ssssssuuvssssuuv","ussssuuuvususuvv","vuuuuuuvvvuuuvv.",".vvvvvvv..vvvvv."},0,15}},
 side={clay_1={{"kcccccccck","ccCccccck.","kcccccCcck","cccckccccc",".ccccccckk","kcCccccCck","cccccccccc","kccccckcck",".cccccccck","ccCcccccck","kccccCccck","cccccccckk","kckccccccc","cccccccck.","kccCcccckk","cccccccck."},3,0},
  stone_1={{".SSSs.SSs.","SSsssuSssu","SssssuSssv","sssuuvsuuv",".uvvv.uvv."},3,0},
  stone_2={{".SSs.SSSs.","SSsuSSsssu","SssuSssssv","ssuvsssuuv","uvv.uuuvv."},3,5},
  stone_3={{".SSSSSSs..","SSsssssuu.","SssssssuuV","sssssuuuvv","usuuuuvvv."},3,10}},
 en={clay_1={{"kcccccccck","ccCccccccc","kccccccCck","cccccccccc","ccccckccck","cCcccccccc","ccccccCcck","ckcccccccc","cccCcccckk","cccccccCck","ccccccccck","cCcckccccc","cccccccckk","ccccccCcck","kccccccccc","ccCccccckk","cccccccccc","ckcccccCck","cccccccckk","cccckccccc","ckccccccck",".kkcckckkk","..kkkkkkk."},3,0},
  stone_3={{"SsssuSssuv",".uuvv.uvv.","..SSSSS...",".SSSsssss.","SSssssssuv","Ssssssssuv","ssssssuuuv","usuuuuuuvv",".vvvvvvvv."},3,0},
  stone_2={{".SSs..SSs.","SSssu.SSsu","SsssuvSsuv","ssuuvvsuuv","uuvvv.uuvv",".vv....vv."},3,9},
  stone_1={{"..SSSSSs..",".SSssssss.","SSsssssssu","Sssssssuuv","ssssssuuuv","ussssuuuvv","vuuuuuuvvv",".vvvvvvvv."},3,15}}}
---------------------------------------------------------------- GATE
local gp1=cat({".HH","HRM","LMK"},rep({"LMK","LMK","LDK","LMK","oMK","LMK","LMK"},18),{".DK"})
local gp2=cat({"HH.","HRM","LMK"},rep({"LMK","oMK","LMK","LMK","LMK","LDK","LMK","LMK"},17),{"oDK"})
local P1={".HHR.","HRRRM","HRRLM","RRRLM","HRLRM","HRRLM","RRRLM","RRDLM","HRDLM","HRRLM","HRRRM","RLRLM","HRRLM","HRRLM","RRLRM","HRRLM","LMMMD"}
local P2={"HHRR.","HRRRM","HRRLM","HRLLM","RRRLM","RRRLM","HRRRM","HRRLM","HRRLM","RLRLM","RRRLM","HRDRM","HRDLM","HRRLM","HRRLM","RRRRM","HRRLM","LLMMD"}
local hinge={"RHRRRHr","rrRrrrr","","","","","","","","","RHRRRRr","rrrRrrr"}
W.gate={order={"branch_1","branch_2","plank_1","plank_2","rope_1"},sx=5,
 front={branch_1={gp1,0,2},branch_2={gp2,13,2},plank_1={P1,3,5},plank_2={P2,8,4},
  rope_1={hinge,0,7},rope_1b={{"RHRRr","rrRHr","..r.R"},11,11}},
 side={branch_1={{".LMMK.",".oMDK.","oHHHRK","HHrHLK","LMMMDK",".KKKK."},5,0},branch_2={{"oHHHRK","HHrHLK","LMMMDK"},5,13},
  plank_1={{"HRLK","RRLK","HRLK","HRMK","DDDK"},6,5},plank_2={{"HRLK","HRLK","RRLK","HLMK"},6,10},
  rope_1={{"RHrr","","","","","","","RRHr"},6,5}},
 en={plank_1={{"HRLK","HRLK","DDDK"},6,0},plank_2={{},0,0},branch_2={{},0,0},
  branch_1={cat({".HHHR.","HHrHHK","HHHHLK"},rep({"LLMMDK","LMMMDK","LMMDDK","LMMMDK","LMDMDK"},18),{".oDKK."}),5,2},
  rope_1={{"RHRRRr","rrRrrr","","","","","","","","","RHRRRr","rrRrrr"},5,7}}}
---------------------------------------------------------------- STONE FOOT and SPIKES: laid over a wall, same shapes as the walls
W.stone_foot={order={"stone_1","stone_2"},sx=3,
 front={stone_1={{"..SSSs..",".SSssssu","SSsssuuv","Sssssuuv","sssuuuvV",".vvvvvV."},0,18},stone_2={{".SSSSs..","SSsssssu","SssssuuV","sssssuuv","ussuuuvv",".VvvvvV."},8,18}},
 side={stone_1={{".SSs","SSsu","Sssu","sssv","suuv",".vV.","","","","","","","","","",""},1,1},stone_1b={{"SSs.","Sssu","sssu","ssuv","uuvV",".VV."},11,8},
  stone_2={{".Ss.","SSsu","Sssu","ssuv","suuv","uuvV",".VV."},1,8},stone_2b={{"SSs.","Sssu","sssu","ssuv","suuv","vvV."},11,1}},
 en={stone_1={{".SSs","SSsu","Sssu","sssv","suuv",".vV.","",".Ss.","SSsu","Sssu","ssuv","suuv","uuvV"},1,3},stone_1b={{".SSSs..","SSsssu.","Ssssuuv","sssuuuv","suuuvvV",".vvvvV."},1,17},
  stone_2={{"SSs.","Sssu","sssu","ssuv","suuv","vvV.","","SSs.","Sssu","sssu","ssuv","uuvV",".VV."},11,3},stone_2b={{".SSSSs.","SSssssu","Sssssuv","ssssuuv","ssuuuvV",".VvvvV."},8,18}}}
W.spikes={order={"resin_1","flint_1"},sx=3,
 front={flint_1={{".A.......A......",".A...A...A....A.",".Aa..A..Aa...Aa.",".AaB.Aa.AaB..AaB","AAaB.AaBAaB.AAaB","AaabBAaBAaaBAaaB","AabB.AabBabBAabB"},0,14},
  resin_1={{"..fF......fF....",".eFfe..e.eFfe.fe","jeee.ejejeeejeej"},0,21}},
 side={flint_1={{"..Aa","AAaa",".aab","...B","","","","","..Aa","AAab",".aaB","...B"},0,1},flint_1b={{"Aa..","AAAa","aab.","B...","","","","","AA..","AaAa","abb.","B..."},12,3},
  resin_1={{"Ff","fe","ee","","","","","","fF","ff","ee"},3,2},resin_1b={{"Ff","fe","ee","","","","","","fF","fe","ee"},11,4}},
 en={flint_1={{"..Aa","AAaa",".aab","...B","","","","","..Aa","AAab",".aaB","...B"},0,3},flint_1b={{"Aa..","AAAa","aab.","B...","","","","","AA..","AaAa","abb.","B..."},12,3},
  flint_1c={{"..A.......","..A...A...",".Aa...Aa..",".AaB.AAaB.",".AaB.AaaB.","AAaB.AaaB.","AaabBAabbB"},3,15},
  resin_1={{"Ff","fe","ee","","","","","","fF","ff","ee"},3,4},resin_1b={{"Ff","fe","ee","","","","","","fF","fe","ee"},11,4},resin_1c={{"fFff.fFffe","eeee.eeeee"},3,21}}}
local function parts(kind,sets)   -- sets: list of {shape, clip}
  local w=W[kind] local o={} for _,n in ipairs(w.order) do local p={n}
    for _,s in ipairs(sets) do for _,suf in ipairs{"","b","c"} do local g=w[s[1]][n..suf]
      if g then local rows=g[1] p[#p+1]={rows,g[2],g[3],s[2]} if s[1]=="side" then p[#p+1]={rows,g[2],g[3]+16,s[2]} p[#p+1]={rows,g[2],g[3]-16,s[2]} end end end end
    o[#o+1]=p end return o end
for _,k in ipairs{"frame","leaf_wall","log_wall","stone_wall","gate","stone_foot","spikes"} do local w=W[k]
  local L,R={0,0,w.sx+2,23},{13-w.sx,0,15,23}
  K.build(k,16,24,parts(k,{{"front"}}))
  K.build(k.."_side",16,24,parts(k,{{"side"}}))
  K.build(k.."_end",16,24,parts(k,{{"en"}}))
  local function two(n,first,firstclip,second,sclip) -- the arm lies under, whole; the turning piece on top
    local a,b=parts(k,{{first,firstclip}}),parts(k,{{second,sclip}})
    -- keep one layer per part: the arm's pixels that the turning piece covers are cut away
    K.build2(n,a,b) end
  K.build2=K.build2 or function(n,a,b)
    local s=Sprite(16,24,ColorMode.RGB) local cover=Image(16,24,ColorMode.RGB) local all=Image(16,24,ColorMode.RGB)
    local tmp={} for i=1,#a do tmp[i]=Image(16,24,ColorMode.RGB) end
    for i,p in ipairs(b) do for q=2,#p do K.stamp(cover,p[q]) end end
    for i,p in ipairs(a) do for q=2,#p do K.stamp(tmp[i],p[q]) end
      for y=0,23 do for x=0,15 do if app.pixelColor.rgbaA(cover:getPixel(x,y))>0 then tmp[i]:drawPixel(x,y,0) end end end end
    for i,p in ipairs(b) do for q=2,#p do K.stamp(tmp[i],p[q]) end
      local l=i==1 and s.layers[1] or s:newLayer() l.name=p[1] if l:cel(1) then s:deleteCel(l:cel(1)) end
      s:newCel(l,1,tmp[i],Point(0,0)) all:drawImage(tmp[i],Point(0,0)) tmp[i]:saveAs("out/"..n.."_part_"..p[1]..".png") end
    local o=K.outline(all) local l=s:newLayer() l.name="outline" s:newCel(l,1,o,Point(0,0)) l.isVisible=false
    all:saveAs("out/"..n..".png") o:saveAs("out/"..n.."_outline.png") s:saveCopyAs("out/"..n..".aseprite") s:close() end
  local top=k=="frame" and 4 or 2
  two(k.."_corner_back_left","front",R,"side",{0,top,15,23})
  two(k.."_corner_back_right","front",L,"side",{0,top,15,23})
  two(k.."_corner_front_left","front",R,"en")
  two(k.."_corner_front_right","front",L,"en")
  two(k.."_tee_down","front",nil,"side",{0,top,15,23})
  two(k.."_tee_up","side",{0,0,15,6},"front")
  two(k.."_tee_right","front",R,"side") two(k.."_tee_left","front",L,"side")
  SECOND=SECOND or {} SECOND[k]={corner_back_left={"side",top},corner_back_right={"side",top},tee_down={"side",top},corner_front_left={"en",0},corner_front_right={"en",0},tee_up={"front",0},tee_right={"side",0},tee_left={"side",0}}
end
-- the gate's other states, front and side
local f=W.gate.front
K.build("gate_untied",16,24,{{"branch_1",f.branch_1},{"branch_2",f.branch_2},{"plank_1",f.plank_1},{"plank_2",f.plank_2},{"rope_1",f.rope_1,{{"HRr","rRR","R.r","r.R","R..",".r."},12,11}}})
-- swung away from you on its hinges: the far edge is higher and narrower
local op1={"..H",".HR","HRR","HRL","RRL","HRL","HRR","RRL","RDL","HDL","HRR","RLL","HRL","HRR","RRL","HRL","RML","MM.","D.."}
local op2={".HM","HRM","HLM","RRM","HLM","RRM","HRM","HLM","RRM","RLM","HDM","HLM","RRM","HRM","RLM","MMD","D.."}
K.build("gate_open",16,24,{{"branch_1",f.branch_1},{"branch_2",f.branch_2},{"plank_1",{op1,3,3}},{"plank_2",{op2,6,2}},{"rope_1",{{"RHRr","rrRr","","","","","","","","","RHRr","rrRr"},0,7},{{"HR","rR","R.","rR",".R"},13,11}}})
local s=W.gate.side
K.build("gate_side_open",16,24,{{"branch_1",s.branch_1},{"branch_2",s.branch_2,{{".LMMK.",".oMDK."},5,16},{{"oHHHRK","HHrHLK","LMMMDK",".LMMK.",".LMMK."},5,18}},
 {"plank_1",{{"HHR.","HRRM","HRLM","RRLM","HRRM","HRLM","RDLM","RDRM","HRLM","HRLM","RLRM","HRLM","HRRM","RRLM","LMMD"},8,4}},{"plank_2",{{"HRR.","HRLM","RRLM","HRRM","HRLM","HRLM","RRLM","RLRM","HRLM","HRDM","RRDM","HRLM","HRRM","HRLM","LMMD"},12,3}},
 {"rope_1",{{"RHRr","rrRr","","","","","","","RHRr","rrRr"},6,6}}})

-- untied, seen from the side: shut, with the loose rope hanging off the lower post
K.build("gate_side_untied",16,24,{{"branch_1",s.branch_1,{s.branch_1[1],5,16}},{"branch_2",s.branch_2},{"plank_1",s.plank_1},{"plank_2",s.plank_2},{"rope_1",{{"RHrr","rr.."},6,5},{{"HRr",".rRr","..r.","..R.",".r.R",".R.."},9,14}}})
BPARTS=parts
