dofile("D:/Monkey Island/art-lab/2-beach-rocks-water/lib.lua")
local W,H=94,100
local pc=app.pixelColor

-- a ringed trunk from the foot to the top, curved through mid
local function trunk(c,foot,mid,top,r0,r1,seed,rm)
 local pts={}
 for i=0,14 do local t=i/14 local u=1-t
  local r=r0+(r1-r0)*t
  if t<0.12 then r=r+(0.12-t)*18 end
  pts[#pts+1]={u*u*foot[1]+2*u*t*mid[1]+t*t*top[1], u*u*foot[2]+2*u*t*mid[2]+t*t*top[2], r}
 end
 c:tube(pts,rm or R.dead,{seed=seed,rings=5,bow=2.4,grain=3,square=true})
end
-- one frond from the heart: ang in degrees (0 = right, 90 = up), how far it reaches, how much the end falls
local function frond(c,x,y,ang,len,fall,o)
 o=o or {}
 local a=math.rad(ang)
 local ux,uy=math.cos(a),-math.sin(a)
 local p1={x+ux*len*0.62+(o.wind or 0)*0.4, y+uy*len*0.62-fall*0.35}
 local p2={x+ux*len+(o.wind or 0), y+uy*len*0.8+fall}
 c:frond({x,y},p1,p2,{n=math.floor(len*1.1),len=o.leaf or 13,droop=o.droop or 0.45,ramp=o.ramp or R.frond,shift=o.shift or 0,seed=o.seed or math.floor(ang),spine=5,every=o.every or 3})
end
-- back fronds darker, front fronds last
local function crown(c,x,y,list,o)
 o=o or {}
 for i,f in ipairs(list) do
  local oo={seed=(o.seed or 0)+i*7, shift=f[4] or 0, leaf=o.leaf, droop=o.droop, wind=o.wind, ramp=f[5]}
  frond(c,x,y,f[1],f[2],f[3],oo)
 end
end
local function nut(c,x,y,r)
 r=r or 3
 local id=c:part()
 for j=-r,r do for i=-r,r do
  local d=math.sqrt(i*i+j*j)
  if d<=r+0.2 then local t=L.toneOf(i/(r+0.5),j/(r+0.5),math.sqrt(math.max(0,1-(d/(r+0.5))^2))) c:put(x+i,y+j,R.nut,t,false,id) end
 end end
end
local function sandfoot(c,x,w,seed) c:foot(x-w,x+w+3,H-3,R.sand,seed,3) end
local function layers(t,cr) return {{"", {{"trunk",t:image()},{"crown",cr:image({nooutline=true})}}}} end

L.run{asset="palm", scale=3, cell_w=330, cell_h=320, surv=true, now_scale=1,
 now=function()
  local b=Image{fromFile=L.REF.."game-beach.png"}
  local im=Image(206,228,ColorMode.RGB) im:clear()
  -- today's palm cut out of the game picture (the sand around it is keyed out)
  for y=0,227 do for x=0,205 do
   local p=b:getPixel(514+x*170//206,62+y*226//228)
   local rr,g,bl=pc.rgbaR(p),pc.rgbaG(p),pc.rgbaB(p)
   if not (rr>170 and g>145 and bl>100) then im:drawPixel(x,y,p) end
  end end
  return {im}
 end,
 options={
 function() -- 1 the planned coconut palm
  local t,cr=L.canvas(W,H),L.canvas(W,H)
  trunk(t,{33,97},{34,58},{48,31},4.6,2.8,1)
  sandfoot(t,33,10,2)
  crown(cr,48,30,{{68,26,6,-1},{112,26,6,-1},{30,34,11,-1},{150,34,11,-1},{2,37,16},{178,37,16},{-40,29,13},{220,29,13},{92,20,2,-1},{-80,19,8,1}})
  nut(cr,45,33) nut(cr,52,34) nut(cr,49,37,2)
  return layers(t,cr)
 end,
 function() -- 2 wind bent
  local t,cr=L.canvas(W,H),L.canvas(W,H)
  trunk(t,{12,97},{13,54},{47,38},4.8,2.6,3)
  sandfoot(t,12,11,4)
  crown(cr,47,37,{{100,22,4,-1},{140,20,8,-1},{62,26,10,-1},{28,33,7},{8,36,8},{-12,36,8},{-32,31,8},{-58,23,7,1},{195,19,14},{44,26,6,1},{0,27,2,1}},{wind=7,droop=0.3,seed=40})
  nut(cr,45,41) nut(cr,51,40)
  return layers(t,cr)
 end,
 function() -- 3 old giant
  local t,cr=L.canvas(W,H),L.canvas(W,H)
  trunk(t,{42,97},{47,60},{43,23},4.2,2,5,R.warm)
  sandfoot(t,42,9,6)
  crown(cr,43,27,{{-62,27,12,0,R.dead},{242,27,12,0,R.dead},{-84,28,6,1,R.dead},{265,24,8,0,R.dead},{-45,20,11,-1,R.dead},{222,21,12,1,R.dead}},{leaf=6,droop=0.9,seed=60})
  crown(cr,43,22,{{70,19,4,-1},{115,20,4,-1},{35,24,8},{148,24,8},{4,26,11},{176,26,11},{-28,19,7,1},{210,19,7,1},{95,15,2,1}},{leaf=8,seed=70})
  nut(cr,41,25,2) nut(cr,46,26,2)
  -- old scars
  t:crack({{44,58},{46,61},{45,66}},-2) t:crack({{41,78},{43,82}},-2)
  return layers(t,cr)
 end,
 function() -- 4 heavy
  local t,cr=L.canvas(W,H),L.canvas(W,H)
  trunk(t,{42,97},{39,80},{45,52},7.4,5,7,R.wood)
  sandfoot(t,42,15,8)
  crown(cr,45,48,{{65,28,12,-1},{116,28,12,-1},{28,40,19},{152,40,19},{0,42,24},{182,42,24},{-35,34,22},{215,34,22},{90,24,6,1},{-70,26,18,1},{250,27,20,1},{48,28,8,1},{134,28,8,1}},{leaf=12,droop=0.55,seed=80})
  for _,n in ipairs{{38,54},{45,56},{52,53},{41,60},{49,61},{56,59},{34,58}} do nut(cr,n[1],n[2],3) end
  return layers(t,cr)
 end,
 function() -- 5 storm broken
  local t,cr=L.canvas(W,H),L.canvas(W,H)
  trunk(t,{38,97},{33,62},{40,31},5,3.4,9)
  sandfoot(t,38,11,10)
  -- split top and scars
  t:flat({{37,32},{38,21},{40,28},{42,18},{44,29},{45,32}},R.pale,4) t:line(38,21,40,28,R.pale,5) t:line(42,19,43,30,R.pale,2)
  t:flat({{35,54},{40,57},{37,66},{34,61}},R.pale,3) t:crack({{35,54},{40,57},{37,66}},-2,false)
  t:crack({{36,76},{39,81},{37,85}},-2)
  crown(cr,42,33,{{155,32,10,-1},{182,36,18},{218,30,18},{118,23,4,-1},{250,22,12,1},{30,13,2,-1}},{leaf=10,seed=90})
  -- the snapped frond hanging by the trunk, and two bare ribs
  cr:path({{43,32},{56,29},{63,30}},R.dead,4,true)
  cr:frond({62,30},{68,44},{63,66},{n=34,len=9,droop=0.5,ramp=R.dead,seed=4,spine=4})
  cr:path({{42,31},{52,20},{60,16},{66,17}},R.dead,3,true) cr:path({{40,31},{30,22},{28,15}},R.dead,3,true)
  nut(cr,40,37,3)
  nut(t,56,94,3) t:flat({{51,97},{56,94},{60,97}},R.sand,3,true)
  return layers(t,cr)
 end,
 function() -- 6 twin
  local t,cr=L.canvas(W,H),L.canvas(W,H)
  trunk(t,{43,97},{27,70},{24,46},4,2.4,11)
  trunk(t,{45,97},{56,62},{60,23},4.8,2.8,13)
  sandfoot(t,44,13,12)
  crown(cr,60,22,{{65,21,5,-1},{118,22,5,-1},{30,27,9},{150,27,9},{0,27,14},{180,28,14},{-38,23,12},{218,22,12},{90,16,2,1},{-78,16,8,1}},{leaf=9,seed=100})
  nut(cr,57,25,2) nut(cr,63,26,2)
  crown(cr,24,46,{{70,16,4,-1},{118,17,4,-1},{32,19,8},{150,21,9},{0,21,11},{182,22,12},{-40,17,9,1},{222,18,10,1},{95,12,2,1}},{leaf=8,seed=110})
  nut(cr,23,50,2) nut(cr,28,49,2)
  return layers(t,cr)
 end,
}}
