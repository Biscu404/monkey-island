dofile("lib.lua")
local function T() canvas(36,36) end
-- tables: top face y 14..23, ground at 34
local t={}
t[1]=function() -- split log on two stumps
 for _,x in ipairs({8,28}) do log("stump","bark",x,33,x,21,4,{seed=x}) cut("cut",x,33.5,4,1.2,{shift=-2}) end
 poly("body","bark",{{1,21},{35,20},{34,24},{29,27},{6,27},{2,25}},3,{grain="h",under=true})
 poly("top","wood",{{3,14},{33,13},{35,20},{1,21}},5,{grain="h",lit=true,seed=4})
 line("ring","wood",4,18,13,17,4,{}) line("crack","wood",22,16,32,16,3,{})
 log("barkedge","bark",2,13.5,34,12.5,1.2,{}) log("barkedge","bark",1,22,35,21,1.4,{})
 dots("moss","plant",{{3,24,3},{4,24,4},{5,25,3},{6,25,4},{4,25,3},{30,25,3},{31,25,4}})
end
t[2]=function() -- plane door on logs
 for _,x in ipairs({7,27}) do log("leg","bark",x-4,30,x+5,30,4.5,{seed=x}) cut("end",x-3,30,3.6,4) end
 poly("edge","cream",{{2,23},{34,21},{34,24},{2,26}},2,{under=true})
 poly("door","cream",{{5,11},{31,9},{34,12},{34,21},{31,23},{5,25},{2,22},{2,14}},4,{lit=true,grain="n"})
 line("seam","cream",6,13,30,11,3,{}) line("seam","cream",30,11,32,20,3,{}) line("seam","cream",6,13,5,22,3,{}) line("seam","cream",5,22,32,20,3,{})
 poly("win","steel",{{8,15},{12,14},{13,16},{13,19},{11,20},{8,19}},3,{lit=true}) line("glint","steel",9,16,11,15,6,{})
 poly("handle","steel",{{27,16},{30,16},{30,18},{27,18}},5,{under=true})
 poly("stripe","red",{{2,24},{34,22},{34,23},{2,25}},3,{noink=true})
 poly("rust","rust",{{26,9},{31,9},{34,13},{32,14},{30,12},{28,12}},4,{grain="n",noink=true}) dots("rust2","rust",{{16,21,4},{17,21,3},{17,22,4},{5,13,3}})
 dots("rivet","steel",{{9,12,3},{15,12,3},{21,11,3},{9,23,3},{15,22,3},{21,22,3}})
end
t[3]=function() -- driftwood planks lashed with rope
 log("leg","drift",9,34,7,20,2.2) log("leg","drift",28,34,30,19,2.2) log("leg","drift",13,30,11,21,1.6) log("leg","drift",24,30,26,20,1.6)
 log("brace","drift",8,29,29,27,1.2)
 local ys={11,15,19} for i,y in ipairs(ys) do
  poly("plank","drift",{{1+i%2*2,y+1},{34-(i%3),y-1},{36-(i%2)*2,y+1},{33,y+3},{2,y+4},{0+(i%2),y+2}},4+(i==2 and 1 or 0),{grain="h",lit=true,under=true,seed=i*9}) end
 poly("front","drift",{{2,23},{33,22},{33,24},{2,25}},3,{grain="h",under=true})
 for _,x in ipairs({6,29}) do for dx=0,2,2 do line("rope","dry",x+dx,11,x+dx+1,24,(dx==0) and 6 or 4,{}) end end
 dots("knot","drift",{{15,13,1},{16,13,2},{22,21,1}}) dots("weed","plant",{{13,26,3},{13,27,4},{14,28,3},{13,29,3},{14,30,2}})
end
t[4]=function() -- tree stump bench with an axe
 log("root","bark",9,30,2,34,2.4,{r1=1}) log("root","bark",27,30,34,33,2.4,{r1=1}) log("root","bark",18,30,20,35,2.2,{r1=1})
 log("trunk","bark",18,33,18,19,12.5,{r1=12,tone=3})
 cut("top",18,18,13,6.5) line("ring","wood",12,19,17,21,3,{}) line("ring","wood",17,21,23,20,3,{}) line("crack","wood",18,18,24,16,2,{})
 log("handle","wood",25,18,33,6,1.2,{smooth=true,tone=4})
 poly("axe","stone",{{21,13},{25,11},{29,17},{27,20},{23,19}},4,{lit=true,under=true}) line("bite","stone",22,15,25,18,6,{})
 lash(27,14,3,3)
 dots("chip","wood",{{6,34,6},{7,34,5},{30,35,6},{4,32,5}}) stone("moss",9,27,2.8,1.8,71,{ramp="plant",tone=3})
end
t[5]=function() -- heavy plank table with tool rail
 log("post","wood",4,34,4,3,2,{smooth=true}) log("post","wood",32,34,32,3,2,{smooth=true})
 log("rail","bark",2,5,34,5,1.5)
 -- hanging: stone hammer, coil of rope, knife
 line("h","wood",10,6,10,13,4,{}) poly("hammer","stone",{{7,11},{13,11},{13,14},{7,14}},4,{lit=true,under=true})
 rope("coil",17,7,15,11,2) rope("coil",15,11,19,13,2) rope("coil",19,13,21,9,2) rope("coil",21,9,18,7,2)
 line("h","wood",26,6,26,9,3,{}) poly("knife","steel",{{25,9},{28,9},{27,15},{25,13}},5,{lit=true})
 log("leg","wood",7,34,7,24,2.4,{smooth=true}) log("leg","wood",29,34,29,24,2.4,{smooth=true})
 poly("front","wood",{{1,23},{35,23},{35,27},{1,27}},3,{grain="h",under=true})
 for i=0,2 do poly("plank","wood",{{2,15+i*3},{34,15+i*3},{35,18+i*3},{1,18+i*3}},5-(i==1 and 1 or 0),{grain="h",lit=true,seed=i+20}) line("gap","wood",2,17.5+i*3,34,17.5+i*3,2,{}) end
 dots("nail","stone",{{4,16,1},{32,16,1},{4,25,1},{32,25,1}})
end
t[6]=function() -- stone slab on crossed branches
 local function x(cx) log("x","bark",cx-6,34,cx+5,18,2.1) log("x","wood",cx+6,34,cx-5,18,2.1) lash(cx,25,5,4) end
 x(9) x(27)
 poly("side","stone",{{1,18},{8,23},{30,22},{35,17},{34,22},{29,26},{8,27},{2,23}},3,{grain="n",under=true})
 poly("top","stone",{{1,17},{6,11},{17,10},{30,11},{35,16},{30,22},{8,23}},5,{grain="n",lit=true})
 line("crack","stone",22,11,19,15,3,{}) line("crack","stone",19,15,21,19,3,{}) dots("lich","plant",{{5,14,4},{6,14,5},{6,15,4},{29,20,4},{30,20,3}})
end
for n=1,6 do T() t[n]() save("table_"..n) end

-- chests 36x30, closed and open
local c={}
local function inside(pts) poly("inside","wood",pts,1,{noink=false}) end
local function loot(x,y) stone("loot",x,y,3,2,81,{}) dots("loot2","rust",{{x+5,y,5},{x+6,y,4},{x+5,y+1,3},{x+6,y-1,6}}) line("loot3","wood",x-6,y+1,x+9,y-2,6,{}) end
c[1]=function(o) -- plank box with rope handles
 if o then poly("lid","wood",{{4,1},{31,1},{31,10},{4,10}},3,{grain="h",lit=true}) log("batten","wood",9,2,9,10,1,{}) log("batten","wood",26,2,26,10,1,{})
   inside({{4,10},{32,10},{32,17},{4,17}}) loot(17,14)
 else poly("lid","wood",{{5,7},{30,7},{33,15},{2,15}},5,{grain="h",lit=true,seed=3}) line("gap","wood",4,11,31,11,3,{}) end
 poly("front","wood",{{3,16},{33,16},{32,28},{4,28}},4,{grain="h",lit=true,under=true})
 line("gap","wood",4,20,32,20,2,{}) line("gap","wood",4,24,32,24,2,{})
 for _,x in ipairs({6,28}) do poly("corner","wood",{{x,15},{x+3,15},{x+3,29},{x,29}},3,{grain="v",lit=true}) end
 rope("handle",1,18,2,24,2) rope("handle",34,18,33,24,2) rope("band",13,18,22,18,1,{sag=4})
 dots("nail","steel",{{7,18,1},{7,26,1},{29,18,1},{29,26,1}})
 if not o then poly("lip","wood",{{2,15},{33,15},{33,17},{2,17}},3,{}) end
end
c[2]=function(o) -- hollowed log with a lid
 log("body","bark",5,21,31,21,8,{tone=3}) cut("end",5,21,4.5,8) 
 if o then poly("hollow","wood",{{7,14},{30,14},{32,18},{29,21},{9,21},{6,18}},1,{}) loot(18,18)
   line("rim","wood",8,21,30,21,6,{}) log("lid","bark",8,7,32,3,3.6) poly("under","wood",{{7,9},{32,5},{31,8},{9,12}},5,{grain="h",under=true}) log("prop","wood",29,15,30,7,0.8)
 else poly("lid","wood",{{7,12},{30,12},{32,16},{6,16}},5,{grain="h",lit=true}) log("lidbark","bark",6,12,31,12,3,{hi=true})
   log("grip","wood",15,9,22,9,1.3,{smooth=true}) lash(10,13,2,4) end
 dots("moss","plant",{{25,28,3},{26,28,4},{27,27,4},{28,27,3},{12,28,3},{13,28,4}})
end
c[3]=function(o) -- plane locker with a new wooden lid
 if o then poly("lid","wood",{{5,0},{31,0},{31,9},{5,9}},4,{grain="v",lit=true}) log("batten","wood",6,3,30,3,1,{})
   inside({{5,9},{31,9},{31,15},{5,15}}) loot(17,12) end
 poly("front","cream",{{5,15},{31,15},{31,28},{29,29},{7,29},{5,27}},3,{lit=true,under=true,grain="n"})
 poly("side","cream",{{26,15},{31,15},{31,28},{26,29}},2,{noink=true})
 poly("stripe","red",{{5,20},{31,20},{31,23},{5,23}},3,{noink=true,grain="n"})
 poly("latch","steel",{{16,16},{20,16},{20,21},{16,21}},5,{lit=true,under=true})
 poly("rust","rust",{{5,23},{9,24},{10,26},{13,29},{6,29}},4,{grain="n",noink=true}) poly("rust","rust",{{27,15},{31,15},{31,18},{29,19}},3,{grain="n",noink=true})
 dots("rivet","steel",{{7,17,3},{13,17,3},{23,17,3},{7,25,3},{23,26,3},{29,25,3}})
 if not o then poly("top","wood",{{6,6},{30,6},{33,13},{3,13}},5,{grain="v",lit=true,seed=8}) poly("lip","wood",{{3,13},{33,13},{33,16},{3,16}},3,{grain="h"}) end
end
c[4]=function(o) -- woven basket chest with leather strap
 local function weave(pts,y0,y1,base) poly("weave","dry",pts,base,{lit=true})
   local q=C.parts[#C.parts]
   for k,_ in pairs(q.px) do local x,y=k%36,k//36 local row=(y-y0)//2 local cell=(x+row*2)%5
     local t=base if cell==0 then t=base-2 elseif cell==1 then t=base+1 end if (y-y0)%2==1 then t=t-1 end if x>27 then t=t-1 end if x<9 then t=t+1 end
     q.px[k]=math.max(1,math.min(6,t)) end end
 if o then weave({{8,2},{13,0},{23,0},{28,2},{30,9},{6,9}},0,9,4) log("rim","wood",5,9,31,9,1.2) inside({{5,10},{31,10},{32,16},{4,16}}) loot(17,13) end
 weave({{4,15},{32,15},{35,21},{31,28},{5,28},{1,21}},15,28,4)
 if not o then weave({{4,13},{6,8},{12,5},{24,5},{30,8},{32,13}},5,13,5) log("rim","wood",3,13,33,13,1.4) end
 log("rim","wood",3,15,33,15,1.6) log("base","wood",4,28,32,28,1.4)
 poly("strap","rust",{{16,(o and 16 or 5)},{21,(o and 16 or 5)},{21,29},{16,29}},2,{lit=true})
 poly("buckle","steel",{{17,18},{20,18},{20,22},{17,22}},5,{lit=true,under=true}) dots("pin","char",{{18,20,1},{19,20,1}})
end
c[5]=function(o) -- suitcase reinforced with wood
 if o then poly("lid","teal",{{5,1},{31,1},{32,11},{4,11}},4,{lit=true,grain="n"}) poly("lining","sand",{{7,3},{29,3},{30,10},{6,10}},4,{grain="n"}) line("strap","rust",9,4,26,9,3,{})
   inside({{4,11},{32,11},{33,17},{3,17}}) loot(17,14) poly("cloth","red",{{7,13},{13,12},{14,16},{7,16}},4,{lit=true}) end
 poly("front","teal",{{3,17},{33,17},{33,27},{31,29},{5,29},{3,27}},3,{lit=true,under=true,grain="n"})
 if not o then poly("top","teal",{{6,9},{30,9},{33,17},{3,17}},5,{lit=true,grain="n"}) line("seam","teal",4,17,32,17,2,{}) 
   log("grip","rust",14,7,22,7,1.2,{smooth=true}) line("g","rust",14,8,14,10,3,{}) line("g","rust",22,8,22,10,3,{}) end
 for _,x in ipairs({7,26}) do poly("batten","wood",{{x,o and 17 or 9},{x+4,o and 17 or 9},{x+4,29},{x,29}},4,{grain="v",lit=true,under=true}) dots("nail","stone",{{x+1,19,1},{x+1,27,1}}) end
 poly("latch","steel",{{16,18},{21,18},{21,21},{16,21}},5,{lit=true,under=true})
 poly("sticker","cream",{{13,23},{19,22},{20,26},{14,27}},3,{lit=true,noink=true}) dots("star","red",{{16,24,3},{17,24,3},{16,25,3}})
end
c[6]=function(o) -- low crate with stones on the lid
 if o then inside({{3,15},{33,15},{34,20},{2,20}}) loot(16,17) end
 poly("front","bark",{{2,20},{34,20},{33,28},{3,28}},3,{grain="h",under=true})
 for _,x in ipairs({2,9,16,23,30}) do poly("slat","wood",{{x,19},{x+4,19},{x+4,29},{x,29}},4,{grain="v",lit=true,under=true,seed=x}) end
 if o then -- lid leaning on the ground beside, stones rolled off
   poly("lid","wood",{{5,3},{28,1},{30,13},{7,15}},4,{grain="h",lit=true,under=true}) line("gap","wood",6,9,29,7,2,{}) stone("st",4,28,4,3,91) stone("st",33,29,3,2.4,92)
 else poly("lid","wood",{{4,11},{32,11},{35,19},{1,19}},5,{grain="h",lit=true}) line("gap","wood",3,15,33,15,2,{})
   stone("st",10,12,5,4,91) stone("st",19,14,4,3,93) stone("st",27,11,4.5,4,92) end
end
for n=1,6 do canvas(36,30) c[n](false) save("chest_"..n) canvas(36,30) c[n](true) save("chest_"..n.."_open") end

-- leaf stash 36x30
local s={}
local function fr(a,b,c_,len,rn,tone,w) frond("frond",rn or "plant",a,b,c_,len,{tone=tone,n=8,w=w or 3}) end
local function litter(cx,cy,rx,ry,n,seed,list) for i=1,n do local a=hash(i,seed,1)*6.283 local m=math.sqrt(hash(i,seed,2))
  local x,y=cx+math.cos(a)*rx*m,cy+math.sin(a)*ry*m local rn=list[1+math.floor(hash(i,seed,3)*#list)]
  local b=hash(i,seed,4)*6.283 leaf("litter",rn,{x-math.cos(b)*3,y-math.sin(b)*2},{x,y-1.5},{x+math.cos(b)*3,y+math.sin(b)*2},3.4,{tone=(rn=="plant") and 3 or 4}) end end
s[1]=function() -- fallen palm fronds over a hole
 poly("hole","char",{{7,20},{13,16},{25,16},{30,21},{24,26},{12,26}},2,{noink=true,grain="n"})
 fr({2,27},{12,9},{33,19},8,"olive",4) fr({34,28},{24,12},{3,18},7,"dry",4) fr({8,29},{19,16},{35,24},6,"olive",5) fr({1,23},{10,14},{27,28},7,"plant",3)
end
s[2]=function() -- a bush that is slightly wrong: leaves too flat, stems cut, one dead side
 local cl={{11,21,7},{24,21,8},{18,15,8},{17,25,8},{28,25,5},{7,26,5}}
 for i,c_ in ipairs(cl) do litter(c_[1],c_[2],c_[3],c_[3]*0.65,16,i*3,(i==5) and {"dry","dry","olive"} or {"plant","plant","olive"}) end
 for i=1,9 do local x,y=5+hash(i,1,7)*25,9+hash(i,2,7)*15 leaf("tip","plant",{x,y+4},{x-1,y+1},{x+hash(i,3,7)*4-2,y-2},3.4,{tone=4}) end
 log("stem","wood",27,29,31,21,0.8) cut("cut",31,20.5,1.6,1.3) log("stem","wood",9,29,6,22,0.7) cut("cut",6,21.5,1.4,1.2)
 line("twine","dry",12,27,23,28,6,{})
end
s[3]=function() -- leaf litter against a root
 log("root","bark",1,8,14,16,4.5,{r1=3.5}) log("root","bark",14,16,34,28,3.5,{r1=1.5}) log("root","bark",12,15,9,28,2.4,{r1=1.2})
 for i,c_ in ipairs({{20,21,10},{17,24,12},{23,26,9}}) do litter(c_[1],c_[2],c_[3],4,18,i+20,{"dry","dry","rust","olive"}) end
 line("twig","wood",12,22,27,27,4,{}) line("twig","wood",18,19,24,24,3,{})
 dots("moss","plant",{{4,9,4},{5,9,5},{6,10,4},{7,10,3}})
end
s[4]=function() -- driftwood and seaweed
 for _,c_ in ipairs({{12,24,8,5,1},{23,25,8,4,2}}) do stone("sand",c_[1],c_[2],c_[3],c_[4],100+c_[5],{ramp="sand",tone=3}) end
 log("drift","drift",2,27,27,13,2.4,{r1=1.6}) log("drift","drift",33,27,10,14,2.8,{r1=1.4}) log("drift","drift",20,16,24,8,1.2,{r1=0.7}) log("drift","drift",4,21,32,22,1.8)
 cut("end",33,27,2.6,2.6,{ramp="drift",shift=-1})
 for i=1,11 do local x=4+hash(i,4,8)*27 local y=17+hash(i,5,8)*5 leaf("weed",(i%3==0) and "olive" or "teal",{x,y},{x+4*(hash(i,6,8)-0.5),y+5},{x+6*(hash(i,7,8)-0.5),y+9+hash(i,8,8)*3},3,{tone=3+i%2,serrate=true}) end
 dots("shell","cream",{{8,28,5},{9,28,4},{8,27,4},{27,28,5},{28,28,3}})
end
s[5]=function() -- flat rock with leaves around
 litter(8,21,8,5,16,31,{"plant","olive","dry"}) litter(28,20,8,5,16,32,{"plant","olive","dry"}) litter(18,16,11,4,14,33,{"plant","olive"})
 stone("rock",18,21,13,6.5,111,{n=9}) line("crack","stone",14,17,18,21,2,{}) line("crack","stone",18,21,23,22,2,{})
 litter(9,27,7,2,9,34,{"plant","olive","dry"}) litter(27,27,7,2,9,35,{"plant","olive","dry"})
 dots("lich","sand",{{22,18,5},{23,18,4},{23,19,5}})
end
s[6]=function() -- rotten log with a dark opening
 log("log","bark",10,20,31,17,7,{tone=3}) cut("end",31,17,3.6,6.6,{shift=-1}) 
 poly("mouth","char",{{3,17},{7,13},{13,13},{15,19},{13,26},{6,27},{3,23}},1,{}) 
 line("lip","wood",4,15,8,12,5,{}) line("lip","wood",8,12,14,13,4,{}) line("lip","wood",3,23,7,28,3,{})
 poly("splinter","wood",{{13,13},{16,9},{17,14}},4,{lit=true}) poly("splinter","wood",{{19,13},{20,10},{22,13}},3,{lit=true})
 for i,p in ipairs({{19,13},{22,12},{25,13}}) do stone("moss",p[1],p[2],3.4,2,120+i,{ramp="plant",tone=3}) end
 dots("shroom","cream",{{24,23,4},{25,23,5},{26,23,3},{25,24,2},{27,25,4},{28,25,3}})
 litter(8,27,6,2,8,41,{"dry","rust","olive"}) litter(27,26,8,3,10,42,{"dry","olive","plant"})
 dots("glint","dry",{{8,21,6},{9,22,5}})
end
for n=1,6 do canvas(36,30) s[n]() save("stash_"..n) end
