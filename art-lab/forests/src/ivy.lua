-- Tall dwarf palms and poison ivy for The Pines (photos: saw palmetto, Toxicodendron radicans)
local HERE = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE,"..","..","flora","flora_lib.lua"))
local DIR = app.fs.joinPath(HERE,"..","pines")
local R = L.ramp
local FOL = R"1f4542 2a574e 37685a 487a66 5c8c72 7ba585"
local TAN = R"5c4030 80603e a08352 bfa46c"
local IVY = R"20332f 2a4636 3a5c3a 55783f 8fa650 d6dc8e"   -- dark glossy leaf, pale edge and veins
local ROPE = R"46342a 6a4d38 8f6d4c b0905f"
local DEAD = R"6b6250 837862 9c9076 b5a98c"
local seed = 5
local function rnd() seed = (seed*1103515245+12345) % 2147483648; return seed/2147483648 end
-- a stiff round fan on a stalk; blades split at the tips, dark gap under each fan
local function fan(c, x0,y0, cx,cy, r, ramp, base, mid, spread)
  L.line(c,x0,y0,cx,cy,TAN,1); L.line(c,x0+1,y0,cx+1,cy,TAN,2)
  local n = r>=12 and 13 or r>=9 and 11 or 9
  for pass=1,2 do for i=0,n-1 do
    local t = math.rad(mid - spread/2 + spread*i/(n-1)); local ux,uy = math.cos(t), -math.sin(t)*.88
    local lit = (ux*-.6 - uy*.8)
    local lv = base + (lit>.55 and 2 or lit>-.1 and 1 or 0)
    local len = r*(.9+.1*(i%2))
    for k=0,len,.5 do
      local q = k/len; local dr = q*q*2.2*math.abs(ux)
      local x,y = cx+ux*k, cy+uy*k+dr
      if pass==1 then L.set(c,x,y+1.6,ramp,1); L.set(c,x+1,y+1,ramp,1)
      else L.set(c,x,y,ramp, lv + (q>.55 and 1 or 0) - (i%2==1 and 1 or 0))
        if q>.3 and q<.75 then L.set(c,x+(math.abs(uy)>.6 and 1 or 0),y+(math.abs(uy)>.6 and 0 or 1),ramp,lv-(i%2)) end end
    end end end
  L.set(c,cx,cy,TAN,3); L.set(c,cx-1,cy,TAN,2)
end
local function palm(w,h,stem,list,name)
  local c = L.new(w,h); local m = w//2
  for _,s in ipairs(stem) do for o=0,2 do L.line(c,s[1]+o,h-2,s[2]+o,s[3],TAN,o==0 and 3 or o==1 and 2 or 1) end
    for y=s[3],h-3,3 do L.set(c,s[2]+(s[1]-s[2])*(y-s[3])/(h-2-s[3])+1,y,TAN,1) end end
  for _,f in ipairs(list) do fan(c,f[1],f[2],f[3],f[4],f[5],f[8] or FOL,f[9] or 2,f[6],f[7]) end
  L.save(c,DIR,name)
end
palm(48,38,{{21,20,22},{28,30,27}},{
  {22,24,23,16,12,90,220},{31,27,35,20,11,55,220},{21,24,12,20,11,130,220},
  {22,27,17,29,9,200,170,TAN,1},{31,28,36,30,10,-5,190},{21,25,10,28,9,165,190},{25,27,25,27,10,85,230}},"palm_tall_1")
palm(40,33,{{18,17,21}},{
  {18,22,20,14,11,85,220},{19,22,28,19,10,45,220},{17,22,11,19,10,140,220},
  {19,24,28,27,8,-10,180,TAN,1},{18,24,12,26,8,175,190},{19,24,21,24,9,80,230}},"palm_tall_2")
palm(30,25,{},{{14,22,15,12,9,90,220},{14,22,8,16,8,145,210},{15,22,21,16,8,40,210}},"palm_tall_3")

-- always three: two hooked claws and one toothed tongue, pale veins and pale hook tips
local BIG={"....444...444....","..4433344433332..",".443335535533322.","44335533533553322","43353322453223532",
"4352.4335332.2352","452..4335332..252","52..443353322..25","5...433353332...5","....443353322....",".....4335332.....",
"......43532......",".......452.......","........5........"}
local SMALL={"..444.433..",".4335453322","43532453532","452.435.252","52.43532.25","5..43532..5","....452....",".....5....."}
local function trio(c,x,y,s,dim)          -- x,y = where the three leaves meet
  local rows = s==1 and BIG or SMALL; local ox,oy = x-#rows[1]//2, y-2
  for pass=1,2 do for r,row in ipairs(rows) do for i=1,#row do local ch=row:sub(i,i)
    if ch~='.' then
      if pass==1 then L.set(c,ox+i-1,oy+r,IVY,1)
      else L.set(c,ox+i-1,oy+r-1,IVY,({['2']=1,['3']=2,['4']=4,['5']=6})[ch]-(dim and ch~='2' and 1 or 0)) end end end end end
end
local function patch(w,h,list,name)
  local c=L.new(w,h)
  for _,p in ipairs(list) do L.line(c,p[1],p[2],w/2+(p[1]-w/2)*.5,h-2,ROPE,2) end
  for _,p in ipairs(list) do trio(c,p[1],p[2],p[3],p[4]) end
  L.save(c,DIR,name)
end
patch(48,30,{{15,3,2,1},{33,3,2,1},{24,4,1,1},{9,12,1},{39,12,1},{24,15,1}},"ivy_1")
patch(34,22,{{17,2,2,1},{9,7,1},{26,9,2}},"ivy_2")
patch(20,17,{{10,2,1}},"ivy_3")
-- the hairy rope climbing a trunk, leaves of three on both sides
local c=L.new(38,44)
local function ropeX(y) return 19+math.sin(y*.17)*5 end
for y=2,42,.5 do local x=ropeX(y); L.set(c,x-1,y,ROPE,3); L.set(c,x,y,ROPE,2); L.set(c,x+1,y,ROPE,1)
  if (y*2)%6==0 then L.set(c,x-3,y+1,ROPE,2); L.set(c,x-2,y,ROPE,2); L.set(c,x+2,y,ROPE,1); L.set(c,x+3,y+1,ROPE,1) end end
trio(c,13,3,2,1); trio(c,28,9,2); trio(c,10,16,2); trio(c,28,23,1); trio(c,9,28,2)
L.save(c,DIR,"ivy_trunk")
-- nothing else grows here: withered ground
local g=L.new(120,64)
for y=0,63 do for x=0,119 do local dx,dy=(x-60)/57,(y-32)/29
  local a=math.atan(dy,dx); local d=math.sqrt(dx*dx+dy*dy)+.10*math.sin(a*5+1)+.07*math.sin(a*9)
  if d<.8 or (d<.96 and (x//2+y//2)%2==0) then L.set(g,x,y,DEAD,math.sin(x*.21+math.sin(y*.3)*1.3)+math.sin(y*.33+x*.05)>1.05 and 3 or 2) end end end
for i=1,60 do local x,y=10+rnd()*100,8+rnd()*48
  if L.get(g,x//1,y//1) then for k=0,3 do L.set(g,x+k,y,DEAD,4-(k//2)) end; L.set(g,x+1,y+1,DEAD,1); L.set(g,x+2,y+1,DEAD,1) end end
L.save(g,DIR,"withered_1",{noshadow=true})
