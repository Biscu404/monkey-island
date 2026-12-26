dofile("lib.lua")
local function W() canvas(24,36,{wrap=true}) end
local function post(x,top,r,rn,o) o=o or {} o.seed=o.seed or math.floor(x*7+top) log("log",rn or "bark",x,35,x+(o.lean or 0),top,r,o) end
local function ties(y,sag) rope("rope",0,y,23,y+(sag or 0),2) end
local function foot(rn) for i=0,23,3 do stone("foot",i+1,34.5,2,1.3,200+i,{ramp=rn or "stone",tone=3}) end end
local function tufts(list) for _,t in ipairs(list) do local x=t[1] leaf("grass","plant",{x,36},{x-1,32},{x-3,30},2.4) leaf("grass","plant",{x,36},{x+1,32},{x+2,31},2.2) end end

-- LEAF WALLS
local L={}
-- 1 woven palm mats
L[1]=function()
 poly("dark","olive",{{0,8},{24,8},{24,35},{0,35}},1,{noink=true})
 for row=0,6 do local y=8+row*4 for c=0,5 do local x=c*4 local h=(c+row)%2==0
   local rn=(hash(c,row,5)<0.28) and "dry" or "olive" local t=(rn=="dry") and 4 or 4
   if h then poly("mat",rn,{{x-1,y},{x+4,y},{x+4,y+3},{x-1,y+3}},t+1,{lit=true,under=true,grain="h"})
   else poly("mat",rn,{{x,y-1},{x+3,y-1},{x+3,y+4},{x,y+4}},t,{lit=true,under=true,grain="v"}) end end end
 post(1,4,1.6,"wood") post(13,5,1.6,"wood")
 log("rail","wood",-1,8,25,8,1.4,{smooth=true}) lash(1,7,3,3) lash(13,7,3,3)
 ties(22) foot()
end
-- 2 overlapping leaf shingles
L[2]=function()
 poly("dark","teal",{{0,9},{24,9},{24,35},{0,35}},1,{noink=true})
 for row=0,3 do local y=27-row*6 local off=(row%2)*4
   for c=0,2 do local x=c*8+off+2
     local rn=(hash(c,row,8)<0.17) and "dry" or ((row%2==0) and "olive" or "plant")
     local t=(rn=="plant") and 3 or 4
     -- broad pointed leaf hanging down, shadowed under its tip
     poly("shadow",rn,{{x-4.5,y},{x+4.5,y},{x+4,y+6},{x+0.5,y+10},{x-3.5,y+6}},1,{noink=true})
     poly("leaf",rn,{{x-4,y-1},{x+4,y-1},{x+3.5,y+4},{x,y+8},{x-3.5,y+4}},t,{lit=true,grain="n"})
     poly("half",rn,{{x-4,y-1},{x,y-1},{x,y+8},{x-3.5,y+4}},t+1,{noink=true,noshade=true})
     line("rib",rn,x,y,x,y+6,t-1,{})
   end end
 log("rail","wood",-1,8,25,8,1.8,{smooth=true}) lash(5,6,3,4) lash(17,6,3,4)
 tufts({{5},{17}})
end
-- 3 upright bundles tied with vine
L[3]=function()
 poly("dark","olive",{{0,14},{24,14},{24,35},{0,35}},1,{noink=true})
 for b=0,2 do local cx=b*8+4
  for i=0,6 do local x=cx-3.5+i*1.15 local top=4+hash(i,b,4)*7
    local rn=(hash(i,b,6)<0.3) and "dry" or "olive"
    leaf("bundle",rn,{cx+(i-3)*0.7,35},{cx+(i-3)*0.3,22},{x+(i-3)*0.9,top},3.6,{tone=(i<3) and 5 or (i<5 and 4 or 3),noink=true}) end end
 rope("vine",0,17,23,18,2,{ramp="plant"}) rope("vine",0,28,23,27,2,{ramp="plant"})
 for b=0,2 do local cx=b*8+4 lash(cx,16,4,3) lash(cx,26,4,3) end
 foot("sand")
end
-- 4 brushwood stuffed with leaves and moss
L[4]=function()
 poly("dark","wood",{{0,13},{24,13},{24,35},{0,35}},1,{noink=true})
 for i=1,15 do local x=hash(i,1,3)*24 local y=12+hash(i,2,3)*22
   log("brush",(i%3==0) and "drift" or "bark",x-7,y+hash(i,3,3)*10-5,x+7,y+hash(i,4,3)*10-5,0.8,{noink=true}) end
 for i=1,30 do local x=(i*7.3)%24 local y=12+hash(i,5,3)*20
   local rn=({"olive","plant","teal","olive","dry"})[1+i%5]
   leaf("stuff",rn,{x,y},{x+2,y+1},{x+hash(i,6,3)*8-4,y+4},3.5,{tone=(rn=="plant") and 3 or 4}) end
 for i=0,2 do local x=i*8+2 log("stake","wood",x,35,x+hash(i,7,3)*3-1,6+hash(i,8,3)*5,1.3) end
 for i=1,9 do stone("moss",(i*5.1)%24,31+hash(i,9,3)*3,2.4,1.6,300+i,{ramp="plant",tone=3}) end
end
-- 5 bamboo-like frame with leaf panels
L[5]=function()
 poly("panel","olive",{{0,7},{24,7},{24,33},{0,33}},3,{noink=true})
 for i=-2,10 do leaf("leaf",(i%3==0) and "teal" or "olive",{i*3+6,8},{i*3+4,15},{i*3-2,20},4,{tone=4,noink=true})
                leaf("leaf",(i%4==1) and "dry" or "olive",{i*3-2,21},{i*3+1,27},{i*3+5,33},4,{tone=4,noink=true}) end
 local function cane(x0,y0,x1,y1) log("cane","dry",x0,y0,x1,y1,1.7,{smooth=true,tone=4,hi=true})
   local n=math.floor(math.max(math.abs(x1-x0),math.abs(y1-y0))/7) for i=1,n do local k=(i-0.3)/(n+0.4) local x,y=x0+(x1-x0)*k,y0+(y1-y0)*k
     if x0==x1 then line("node","dry",x-1.5,y,x+1,y,2,{}) line("node","dry",x-1.5,y-1,x+1,y-1,6,{}) else line("node","dry",x,y-1.5,x,y+1,2,{}) end end end
 cane(-1,7,25,7) cane(-1,20,25,20) cane(-1,32,25,32) cane(2,35,2,3)  cane(14,35,14,4)
 lash(2,6,4,3) lash(14,6,4,3) lash(2,19,4,3) lash(14,19,4,3) lash(2,31,4,3) lash(14,31,4,3)
end
-- 6 rough mix with a scrap of plane cloth
L[6]=function()
 poly("dark","olive",{{0,12},{24,12},{24,35},{0,35}},1,{noink=true})
 for i=0,9 do local x=i*2.4 leaf("frond",(i%3==0) and "dry" or "olive",{x+1,35},{x-1,20},{x+hash(i,1,6)*6-3,5+hash(i,2,6)*8},5,{tone=4,serrate=true,noink=true}) end
 post(20,6,1.8,"wood",{lean=-1}) post(3,8,1.5,"drift",{lean=1})
 poly("cloth","cream",{{4,13},{11,12},{18,15},{17,23},{14,21},{13,29},{9,26},{6,30},{3,22}},3,{lit=true,grain="n"})
 poly("fold","cream",{{7,14},{10,14},{9,25},{7,27}},2,{noink=true}) poly("fold","cream",{{11,13},{14,14},{13,20},{11,22}},4,{noink=true})
 poly("band","red",{{4,17},{17,19},{17,21},{4,20}},3,{noink=true,grain="n"})
 rope("rope",3,13,4,7,1) rope("rope",17,15,20,9,1)
 log("rail","bark",-1,27,25,31,1.2) tufts({{2},{12},{20}})
end

-- LOG WALLS
local G={}
local XS={3,9,15,21}
local function back(rn) poly("dark",rn or "wood",{{0,12},{24,12},{24,35},{0,35}},1,{noink=true}) end
-- 1 upright logs with cut pale tops
G[1]=function() back()
 local tops={8,6,9,7}
 for i,x in ipairs(XS) do post(x,tops[i],3.1,(i==3) and "wood" or "bark",{smooth=false}) cut("cut",x,tops[i],3,2.3) end
 log("brace","wood",-1,26,25,26,1.6,{smooth=true}) for _,x in ipairs({3,15}) do lash(x,24,5,5) end
 dots("knot","wood",{{9,17,1},{9,18,1},{10,17,2},{21,30,1},{20,30,1}}) tufts({{8},{19}})
end
-- 2 sharpened palisade
G[2]=function() back()
 local tops={9,5,11,7}
 for i,x in ipairs(XS) do post(x,tops[i]+4,3.1,"bark",{lean=0}) tip("tip",x,tops[i]+4,6.2,8,{lean=({0,-1,1,0})[i]}) end
 rope("rope",0,19,23,20,2) rope("rope",0,29,23,28,2)
 for _,x in ipairs(XS) do dots("char","char",{{x,tops[(x+3)/6]-4,3}}) end
 foot()
end
-- 3 stacked horizontal logs, notched ends
G[3]=function()
 for i=0,3 do local y=32-i*7 log("log",(i%2==0) and "bark" or "wood",-4,y,28,y,3.7,{seed=40+i,hi=true}) end
 for i=0,3 do local y=32-i*7 local x=(i%2==0) and 4 or 8
   cut("end",x,y,3.3,3.5) dots("notch","wood",{{x+4,y-2,1},{x+4,y-1,1},{x-4,y+2,1}}) end
 line("crack","bark",15,18,21,18,1) line("crack","bark",17,32,20,31,1)
 for i=1,6 do stone("moss",13+i*1.7,8+hash(i,1,1)*2,1.8,1.2,400+i,{ramp="plant",tone=3}) end
end
-- 4 upright logs braced by a diagonal beam and rope
G[4]=function() back()
 local tops={7,9,6,8}
 for i,x in ipairs(XS) do post(x,tops[i],3.1,"bark") cut("cut",x,tops[i],3,2.2,{shift=-1}) end
 log("beam","wood",1,32,22,13,2.4,{smooth=true,hi=true}) cut("end",22,13,2.6,2.6) cut("end",1.5,32,2.4,2.4)
 log("rail","wood",-1,13,25,13,1.5,{smooth=true})
 lash(12,21,8,6) lash(3,11,5,5) rope("rope",12,27,14,32,1) foot()
end
-- 5 split half logs, bark side out
G[5]=function() back()
 for i=0,3 do local x=i*6 local top=({8,6,7,9})[i+1]
   poly("half","bark",{{x,35},{x,top+2},{x+2,top},{x+5,top+1},{x+6,35}},3,{grain="v",seed=60+i})
   poly("lit","bark",{{x+1,35},{x+1,top+3},{x+2,top+2},{x+2,35}},5,{noink=true,grain="v",seed=70+i})
   poly("pale","wood",{{x,top+2},{x+2,top},{x+5,top+1},{x+5,top+3},{x+2,top+2}},5,{lit=true})
   line("gap","wood",x+5.4,top+2,x+5.4,35,1) end
 poly("peel","wood",{{8,14},{11,13},{11,22},{10,27},{9,21}},5,{lit=true,grain="v"})
 rope("rope",0,15,23,16,2) rope("rope",0,28,23,27,2)
 for _,x in ipairs({3,15}) do lash(x,14,4,5) lash(x,26,4,5) end
 tufts({{6},{18}})
end
-- 6 mixed logs patched with aircraft metal
G[6]=function() back()
 post(3,7,3.2,"bark") cut("cut",3,7,3,2.2) post(9,13,3,"drift") tip("tip",9,13,6,7) post(15,9,3.1,"wood") cut("cut",15,9,3,2.2) post(21,6,3.1,"bark") tip("tip",21,6,6,5)
 poly("metal","cream",{{2,15},{9,17},{22,14},{21,21},{23,24},{20,30},{9,29},{3,31},{4,23}},3,{lit=true,under=true})
 poly("seam","cream",{{12,17},{13,17},{13,29},{12,29}},2,{noink=true,noshade=true})
 poly("window","steel",{{5,19},{9,19},{10,21},{10,23},{8,24},{5,23}},2,{lit=true})
 line("glint","steel",6,20,7,20,6,{})
 poly("stripe","red",{{3,26},{22,25},{21,28},{3,28}},3,{noink=true,grain="n"})
 poly("rust","rust",{{17,15},{22,14},{21,18},{19,17}},4,{noink=true,grain="n"})
 poly("rust","rust",{{14,30},{15,27},{18,28},{20,30}},3,{noink=true,grain="n"})
 dots("rivet","cream",{{15,17,1},{15,20,1},{15,23,1},{4,17,1},{20,23,1}})
 log("rail","wood",-1,32,25,31,1.5,{smooth=true}) foot()
end

for n=1,6 do W() L[n]() save("leafwall_"..n) end
for n=1,6 do W() G[n]() save("logwall_"..n) end
