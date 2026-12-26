dofile("lib.lua")
-- canvas 36x48: the ring sits in the bottom 30, room above for flames
local CX,CY=18,36
local function ringstones(back,list) for i,s in ipairs(list) do if (s[2]<CY)==back then stone("stone",s[1],s[2],s[3],s[4],s[5],s[6]) end end end
local function ash(rx,ry) local pts={} for i=0,11 do local a=i/12*6.283 local m=0.85+hash(i,3,7)*0.3 pts[#pts+1]={CX+math.cos(a)*rx*m,CY+1+math.sin(a)*ry*m} end
 poly("ash","char",pts,3,{grain="n",noink=true}) end
local function embers(n,s) local l={} for i=1,n do l[#l+1]={CX-7+hash(i,s,1)*14, CY-2+hash(i,s,2)*7, 2+math.floor(hash(i,s,3)*3)} end dots("ember","flame",l) end
local function fire(f,list) for i,t in ipairs(list) do
 local h=t[4]*(({1,0.84,1.12})[((f+i)%3)+1]) local lean=(({-2,1.5,0})[((f+i)%3)+1])+(t[5] or 0)
 tongue(t[1],t[2],t[3],h,lean,f*7+i) end
 dots("spark","flame",{{CX-5+f*3,CY-20+f*2,4},{CX+6-f*2,CY-18-f,3}}) end

local D={}
-- 1 beach stones, crossed sticks
D[1]={function(lit)
 ash(12,7)
 ringstones(true,{{8,32,4,3,1},{15,28,4.5,3,2},{24,29,4,3,3},{29,33,3.5,3,4}})
 log("wood","wood",9,40,27,31,2,{}) log("wood","wood",10,31,26,41,2,{}) cut("cut",9,40,2.2,1.9) cut("cut",26,41,2.2,1.9)
 log("wood","bark",18,44,19,34,1.2,{})
 if lit then embers(14,1) end
end,function()
 ringstones(false,{{6,38,4,3.5,5},{11,43,4.5,3,6},{20,45,4,3,7},{28,42,4.5,3.5,8},{31,37,3,3,9}})
end,{{13,37,8,15,-3},{19,38,11,25},{26,36,6,11,2}}}
-- 2 dug pit, sand rim
D[2]={function(lit)
 local o={} for i=0,15 do local a=i/16*6.283 local m=0.88+hash(i,9,2)*0.24 o[#o+1]={CX+math.cos(a)*17*m,CY+2+math.sin(a)*10*m} end
 poly("sand","sand",o,4,{grain="n",lit=true,under=true})
 stone("sand",6,39,4,2.5,21,{ramp="sand",tone=4}) stone("sand",29,32,3.5,2.5,22,{ramp="sand",tone=4}) stone("sand",25,45,4,2.5,23,{ramp="sand",tone=4})
 poly("pit","sand",{{8,33},{14,30},{23,31},{29,35},{26,40},{18,42},{10,39}},1,{noink=true})
 poly("ash","char",{{10,36},{15,34},{24,35},{27,37},{23,40},{14,40}},3,{grain="n",noink=true})
 log("wood","wood",12,35,24,39,1.6) log("wood","bark",14,40,23,32,1.6) log("wood","wood",19,33,17,40,1.2)
 cut("cut",12,35,1.6,1.5)
 if lit then embers(12,2) end
end,function()
 stone("sand",31,36,5,4.5,24,{ramp="sand",tone=4,n=7}) stone("sand",32,31,3,3,25,{ramp="sand",tone=4})
 log("stick","drift",2,30,12,37,1.3,{r1=0.8}) log("stick","drift",5,32,4,27,0.8,{r1=0.6}) log("shovel","wood",30,37,33,20,1.0,{smooth=true}) poly("shovel","cream",{{31,21},{30,16},{33,13},{36,17},{35,22}},3,{lit=true,under=true})
 dots("shell","cream",{{5,35,4},{6,35,3},{30,42,5},{31,42,3},{13,46,3}}) end,{{13,38,7,10,-2},{18,39,10,20},{24,38,6,12,2}}}
-- 3 three long logs meeting
D[3]={function(lit)
 ash(8,5)
 log("wood","wood",18,36,17,23,3.4,{r1=3}) cut("cut",17,23,3.2,2.2)
 log("wood","bark",17,37,3,43,3.3,{}) cut("cut",4,43,3,3.2)
 log("wood","wood",19,37,33,43,3.3,{}) cut("cut",32,43,3,3.2)
 poly("char","char",{{13,35},{18,32},{23,36},{19,40},{14,39}},2,{grain="n"})
 dots("ash","stone",{{15,35,5},{19,34,4},{21,37,5},{17,39,4},{16,37,3}})
 line("crack","wood",7,40,11,39,2) line("crack","wood",25,40,29,42,2)
 if lit then embers(12,3) end
end,function() stone("stone",8,33,2.5,2,31) stone("stone",28,33,2,1.8,32) end,{{18,38,9,22},{13,39,5,9,-2},{23,39,6,13,2}}}
-- 4 curved piece of plane metal
D[4]={function(lit)
 poly("metal","cream",{{3,31},{9,26},{19,24},{29,27},{33,32},{29,37},{8,37}},3,{lit=true})
 poly("inside","steel",{{6,32},{12,29},{22,28},{30,32},{28,39},{9,39}},1,{noink=true})
 ash(10,4)
 log("wood","wood",10,39,26,33,1.8) log("wood","bark",11,33,26,39,1.8) cut("cut",10,39,1.9,1.7)
 log("wood","drift",17,42,21,32,1.2)
 if lit then embers(12,4) end
end,function()
 poly("metal","cream",{{2,33},{6,37},{12,41},{23,42},{31,38},{34,32},{33,40},{26,46},{11,46},{4,41}},3,{lit=true,under=true})
 poly("stripe","red",{{3,37},{11,42},{24,43},{33,37},{33,39},{24,45},{11,44},{3,39}},3,{noink=true})
 poly("rust","rust",{{26,42},{30,40},{33,38},{31,42},{28,44}},4,{noink=true,grain="n"})
 poly("rust","rust",{{5,40},{8,42},{9,45},{6,43}},3,{noink=true,grain="n"})
 dots("rivet","cream",{{7,39,1},{13,43,1},{19,44,1},{25,43,1}})
 stone("stone",5,45,3,2,41)
end,{{11,38,6,13,-1},{18,39,9,18},{25,38,7,22,2}}}
-- 5 tall teepee
D[5]={function(lit)
 ash(12,6)
 local ax,ay=18,13
 log("wood","bark",26,32,ax-3,ay,1.5,{r1=0.8}) log("wood","bark",10,32,ax+3,ay-1,1.5,{r1=0.8})
 log("wood","wood",18,33,ax+1,ay-3,1.3,{r1=0.8})
 if lit then embers(14,5) end
end,function()
 local ax,ay=18,14
 log("wood","wood",5,41,ax+2,ay,2.1,{r1=0.9}) log("wood","bark",31,41,ax-2,ay-1,2.1,{r1=0.9})
 log("wood","wood",12,45,ax+4,ay-4,1.8,{r1=0.8}) log("wood","bark",25,45,ax-4,ay-2,1.8,{r1=0.8})
 lash(18,17,6,4)
 dots("grass","dry",{{15,40,5},{16,39,6},{17,40,4},{19,41,5},{20,40,6},{21,39,5},{18,41,4},{14,41,4},{22,41,4}})
 stone("stone",6,43,2.5,2,51) stone("stone",30,44,2.5,2,52)
end,{{18,39,12,27},{14,39,6,15,-2},{23,39,6,17,2}},front=true}
-- 6 slab hearth with cooking stick
D[6]={function(lit)
 stone("slab",17,30,8,4,61,{n=5}) stone("slab",7,37,6.5,4.5,62,{n=5,tone=3}) stone("slab",29,36,6,4.5,63,{n=5,ramp="drift"}) stone("slab",13,43,7,3.5,64,{n=5}) stone("slab",26,43,7,3.5,65,{n=5,tone=3})
 poly("ash","char",{{11,34},{18,32},{25,35},{23,39},{13,39}},3,{grain="n"})
 log("wood","wood",12,37,24,35,1.6) log("wood","bark",14,34,22,39,1.5) cut("cut",12,37,1.6,1.5)
 if lit then embers(10,6) end
end,function()
 local function fork(x,y) log("stick","wood",x,y,x,y-19,1.3,{smooth=true}) line("stick","wood",x,y-18,x-3,y-22,4,{}) line("stick","wood",x,y-18,x+2,y-23,3,{}) end
 fork(4,41) fork(31,40)
 log("stick","bark",2,22,34,20,1.0,{smooth=true})
 poly("fish","steel",{{12,22},{15,20},{23,21},{26,19},{26,25},{23,23},{15,25}},4,{lit=true,under=true})
 dots("eye","char",{{14,22,1}}) lash(18,20,2,3)
end,{{15,37,8,12,-1},{20,37,7,10,1}}}

for n=1,6 do
 for f=0,3 do
  canvas(36,48)
  local d=D[n]
  d[1](f>0)
  if f>0 and not d.front then fire(f,d[3]) end
  if f>0 and d.front then fire(f,d[3]) end
  d[2]()
  save("campfire_"..n..(f>0 and ("_fire"..f) or ""))
 end
end
