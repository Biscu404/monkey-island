dofile("D:/Monkey Island/art-lab/8-big-places/lib.lua")
-- rock is FINE (200x240, shown x2), water is COARSE (134x160, shown x3); strips are in screen pixels
local W,H,w,h=200,240,134,160
local WET=R"171319 24232a 343a48 46453e 5a5952 7c796c"
local SHAPE={[101]={17,38},[103]={17,38},[111]={30,30},[113]={30,30},[121]={38,13},[123]={38,13},[125]={38,13},[127]={38,13},[129]={38,13},[131]={38,13},[141]={22,34},[143]={22,34},[161]={36,26},[171]={30,18},[173]={30,18}}
local function cliff(img,pts,seed,o) part(img,function(l) o=o or {} o.seed=seed local s=SHAPE[seed] or {24,22} o.cw=o.cw or s[1] o.ch=o.ch or s[2] rock(l,pts,o.ramp or STONE,o) end) end
local function wet(img,pts,seed) rock(img,pts,WET,{seed=seed,cw=18,ch=26,base=3,jag=3}) end
local function moss(img,list,seed) for i,p in ipairs(list) do clump(img,p[1],p[2],p[3],p[4],p[5] or VINE,seed+i*13) end end
local function bush(img,x,y,s,seed) clump(img,x-9*s,y+4*s,14*s,8*s,BLEAF,seed) clump(img,x+9*s,y+2*s,13*s,9*s,LEAF,seed+1) clump(img,x,y-5*s,13*s,9*s,LEAF,seed+2) end
-- water in coarse pixels. fall: x0,x1 at top; bx0,bx1 at foot
local function fall(l,x0,x1,y0,y1,bx0,bx1,f,seed)
  local len=y1-y0
  for y=y0,y1 do local t=(y-y0)/len
    local a,b=x0+(bx0-x0)*t*t, x1+(bx1-x1)*t*t
    a=a+(noise(y,1,seed,9)-0.5)*3 b=b+(noise(y,2,seed,9)-0.5)*3
    for x=math.floor(a),math.floor(b) do
      local s=hash(x,seed,1)                       -- one value per strand
      local v=noise(x*9,(y - f*6)%48 + s*97,seed+2,7)
      local gap=noise(x,y*0.12,seed+3,3)
      local c
      if gap>0.72 and y>y0+8 then c=nil
      elseif gap>0.6 then c=SEA[2]
      elseif v>0.7 then c=SEA[7] elseif v>0.55 then c=SEA[6] elseif v>0.36 then c=SEA[5] elseif v>0.2 then c=SEA[4] else c=SEA[3] end
      if y-y0<3 then c=SEA[y-y0==1 and 7 or 6] end
      if c then P(l,x,y,c) end
    end
  end
end
local function river(l,pts,f,seed)
  poly(l,pts,function(x,y)
    local v=noise(x,(y-f*3)%24*3,seed,6)
    if v>0.72 then return SEA[5] elseif v<0.28 then return SEA[3] end return SEA[4] end,2,seed)
end
local function pool(l,cx,cy,rx,ry,f,seed,foamx,foamw,foamy)
  for y=cy-ry-3,cy+ry+3 do for x=cx-rx-4,cx+rx+4 do
    local d=((x-cx)/rx)^2+((y-cy)/ry)^2+(noise(x,y,seed,9)-0.5)*0.35
    if d<1 then
      local c = d>0.82 and SEA[5] or (d>0.6 and SEA[4] or (d>0.28 and SEA[3] or SEA[2]))
      if d>0.55 and d<0.64 and (x+y)%2==0 then c=SEA[3] end
      local r=math.sqrt((x-foamx)^2+((y-foamy)*2.2)^2)
      local ring=(r - f*3)%12
      if r<foamw*2.2 and ring<1.6 and noise(x,y,seed+1,4)>0.4 then c=SEA[r<foamw*1.4 and 6 or 5] end
      if d>0.9 and noise(x,y,seed+2,4)>0.55 then c=SEA[6] end
      P(l,x,y,c)
    end
  end end
end
local function foam(l,cx,cy,rx,ry,f,seed)
  for y=cy-ry*2,cy+ry do for x=cx-rx-4,cx+rx+4 do
    local d=((x-cx)/rx)^2+((y-cy)/ry)^2+(noise(x+f*7,y-f*3,seed,4)-0.5)*1.3
    if d<0.35 then P(l,x,y,SEA[7]) elseif d<0.75 then P(l,x,y,SEA[6]) elseif d<1.05 and (x+y)%2==0 then P(l,x,y,SEA[6]) end
  end end
  for k=1,16 do local x=cx+(hash(k,f,seed)-0.5)*rx*2.6 local y=cy-ry-hash(k,f+9,seed)*ry*1.6 P(l,x,y,SEA[hash(k,2,seed)>0.5 and 6 or 7]) end
end

local falls={}
-- each: back(rock behind water), water(coarse), front(rock/plants in front)
falls[1]={ back=function(i)
    cliff(i,{8,224, 4,120, 22,50, 66,20, 92,40, 92,224},101) cliff(i,{108,224, 108,38, 140,16, 182,58, 196,130, 192,224},103)
    wet(i,{78,44, 122,42, 130,212, 70,212},105)
    poly(i,{86,128, 100,112, 116,124, 122,210, 80,210},DARK,2,4)   -- the shadow behind
    moss(i,{{40,42,30,11},{152,34,32,11},{74,70,12,7},{124,96,10,8},{18,128,12,8}},5) end,
  water=function(l,f) river(l,{50,0, 74,0, 76,28, 58,28},f,3) pool(l,67,138,54,18,f,7,67,18,132) fall(l,59,75,27,130,56,80,f,11) foam(l,68,131,18,7,f,9) end,
  front=function(i) cliff(i,{0,240, 4,196, 30,190, 44,214, 40,236},107) cliff(i,{158,236, 164,194, 188,186, 200,210, 196,240},109) bush(i,22,192,1.1,3) bush(i,182,186,1,9)
    vine(i,82,48,80,2) vine(i,120,42,58,9) vine(i,60,26,40,4) moss(i,{{58,212,9,5},{146,214,10,5}},8) survivor(i,44,234) end }
falls[2]={ back=function(i)
    cliff(i,{2,222, 0,96, 26,52, 46,62, 44,222},111) cliff(i,{168,222, 172,54, 188,46, 198,100, 196,222},113)
    wet(i,{38,58, 176,52, 178,206, 36,208},115)
    poly(i,{142,112, 160,104, 172,116, 174,204, 140,204},DARK,2,4)
    moss(i,{{24,58,24,12},{184,52,16,10},{46,110,9,7}},15) end,
  water=function(l,f) river(l,{40,0, 96,0, 116,40, 28,40},f,13) pool(l,66,136,62,20,f,17,58,30,128)
    fall(l,28,62,39,126,26,64,f,21) fall(l,63,92,37,128,64,92,f,23) foam(l,42,128,20,7,f,19) foam(l,76,129,20,7,f,29) end,
  front=function(i) cliff(i,{0,240, 0,188, 28,184, 40,220, 30,240},117) cliff(i,{150,240, 156,208, 188,196, 200,220, 198,240},119)
    bush(i,14,180,1,21) bush(i,186,196,0.9,23) vine(i,148,58,82,5) vine(i,164,56,104,12) vine(i,40,62,60,1) moss(i,{{44,70,14,6},{160,66,16,7}},25) survivor(i,172,222) end }
falls[3]={ back=function(i)
    cliff(i,{30,100, 36,30, 70,16, 80,30, 80,100},121) cliff(i,{122,100, 122,26, 144,14, 170,36, 176,104},123)
    cliff(i,{14,168, 20,92, 66,88, 72,100, 70,168},125) cliff(i,{136,168, 134,96, 180,90, 190,168},127)
    cliff(i,{2,232, 6,156, 52,150, 62,166, 58,232},129) cliff(i,{150,232, 146,158, 192,152, 200,230},131)
    wet(i,{70,28, 132,26, 150,200, 56,200},133) poly(i,{62,178, 76,166, 82,200, 60,200},DARK,2,4) end,
  water=function(l,f)
    river(l,{58,0, 76,0, 78,20, 56,20},f,31) fall(l,57,77,19,50,54,80,f,33) pool(l,70,56,30,8,f,35,67,10,52) foam(l,67,52,13,4,f,37)
    fall(l,58,80,62,96,56,84,f,39) pool(l,68,101,36,8,f,41,70,12,97) foam(l,70,97,15,4,f,43)
    fall(l,54,76,108,138,48,78,f,45) pool(l,64,146,52,12,f,47,63,16,141) foam(l,63,141,18,5,f,49) end,
  front=function(i) cliff(i,{60,176, 70,166, 80,180, 70,188},135,{cw=14,ch=12}) moss(i,{{48,30,22,9},{156,26,24,10},{34,94,22,8},{164,96,22,8},{20,156,18,8},{178,160,20,9},{86,82,7,4},{112,128,8,4}},35)
    bush(i,12,208,0.9,31) bush(i,188,212,1,33) vine(i,122,34,56,3) vine(i,134,98,60,7) vine(i,70,96,44,9) survivor(i,166,236) end }
falls[4]={ back=function(i)
    cliff(i,{4,224, 6,88, 34,36, 56,46, 52,224},141) cliff(i,{150,224, 148,42, 172,28, 196,84, 198,224},143)
    wet(i,{46,44, 154,38, 160,210, 40,210},145) poly(i,{92,150, 106,134, 116,152, 118,206, 86,206},DARK,2,4) end,
  water=function(l,f) river(l,{56,0, 80,0, 98,30, 36,30},f,51) pool(l,66,138,60,19,f,53,66,32,130)
    fall(l,36,55,29,128,28,56,f,55) fall(l,76,98,27,130,78,104,f,57) foam(l,42,129,17,7,f,59) foam(l,91,131,18,7,f,61) end,
  front=function(i)
    cliff(i,{94,16, 112,44, 118,86, 128,120, 122,168, 108,152, 96,176, 84,132, 82,96, 90,54},147,{cw=17,ch=22,ramp=R"292824 46453e 68665c 8a8676 a4a090 c9c0a6"})
    moss(i,{{100,44,12,7},{30,40,22,11},{176,34,22,11},{104,128,7,5},{122,116,6,5}},55)
    cliff(i,{0,240, 2,200, 24,192, 40,214, 34,240},149) cliff(i,{164,240, 168,200, 192,192, 200,240},151)
    bush(i,16,190,1,41) bush(i,188,190,0.9,43) vine(i,52,48,90,4) vine(i,150,44,74,8) vine(i,98,80,40,11) survivor(i,152,232) end }
falls[5]={ back=function(i)
    cliff(i,{2,228, 6,96, 30,40, 78,14, 126,12, 172,38, 196,100, 198,228, 162,228, 158,124, 142,82, 104,66, 66,80, 46,120, 42,228},161,{cw=26,ch=22})
    wet(i,{38,228, 44,118, 66,76, 104,64, 144,80, 162,124, 164,228},163)
    poly(i,{124,140, 138,122, 152,142, 156,212, 122,212},DARK,2,4) end,
  water=function(l,f) pool(l,68,140,48,18,f,63,66,18,134) fall(l,56,76,46,132,50,82,f,65) foam(l,66,133,19,7,f,67) end,
  front=function(i)
    cliff(i,{52,58, 72,40, 104,34, 138,46, 150,70, 130,62, 104,56, 76,64},165,{cw=20,ch=14})
    moss(i,{{52,34,28,11},{104,18,34,11},{156,32,28,11},{92,44,14,5},{16,110,12,10},{188,118,12,10}},65)
    vine(i,50,88,90,2) vine(i,66,68,56,5) vine(i,134,64,72,9) vine(i,152,84,100,13) vine(i,118,58,34,3)
    cliff(i,{0,240, 4,204, 34,196, 46,226, 40,240},167) cliff(i,{154,240, 160,206, 190,200, 200,240},169)
    bush(i,22,200,1,51) bush(i,180,200,1,53) survivor(i,56,234) end }
falls[6]={ back=function(i)
    cliff(i,{0,216, 0,126, 20,96, 56,106, 52,216},171) cliff(i,{150,216, 148,100, 186,88, 200,130, 200,216},173)
    wet(i,{44,106, 160,98, 164,210, 40,212},175) poly(i,{150,150, 162,142, 170,156, 170,198, 146,198},DARK,2,4) end,
  water=function(l,f) river(l,{26,26, 108,24, 108,72, 28,74},f,71) pool(l,67,134,64,23,f,73,66,38,122)
    fall(l,28,108,70,120,22,114,f,75) foam(l,44,122,22,9,f,77) foam(l,70,124,24,10,f,79) foam(l,96,122,20,9,f,81) end,
  front=function(i)
    cliff(i,{20,44, 42,30, 46,104, 24,112},177,{cw=16,ch=20}) cliff(i,{158,26, 178,44, 182,100, 156,108},179,{cw=16,ch=20})
    cliff(i,{0,184, 22,172, 62,178, 66,192, 40,200, 4,202},181,{cw=20,ch=12}) cliff(i,{138,190, 160,174, 198,178, 200,198, 156,204},183,{cw=20,ch=12})
    cliff(i,{68,208, 82,200, 96,208, 88,216, 70,216},185,{cw=14,ch=10}) cliff(i,{108,212, 122,204, 136,212, 126,220},187,{cw=14,ch=10})
    moss(i,{{28,36,20,10},{170,30,22,10},{26,178,20,6},{48,184,14,5},{172,180,22,6},{82,204,9,4},{100,104,6,4}},75)
    bush(i,14,88,1,61) bush(i,190,80,0.9,63) vine(i,40,104,54,2) vine(i,152,100,60,6) survivor(i,26,180) end }

local names={}
for n,F in ipairs(falls) do
  local back,front=new(W,H),new(W,H) F.back(back) F.front(front)
  local strip=new(400*4,480)
  for f=0,3 do
    local wl=new(w,h) F.water(wl,f)
    for y=0,479 do for x=0,399 do
      local v=front:getPixel(x//2,y//2)
      if not solid(v) then v=wl:getPixel(x//3,y//3) end
      if not solid(v) then v=back:getPixel(x//2,y//2) end
      if solid(v) then strip:drawPixel(f*400+x,y,v) end
    end end
  end
  local one=Image(strip,Rectangle(0,0,400,480))
  save(one,"fall_"..n) strip:saveAs(DIR.."fall_"..n.."_strip.png") names[n]="fall_"..n
  local s=Sprite(400,480,ColorMode.RGB)
  for f=0,3 do if f>0 then s:newEmptyFrame() end local im=Image(strip,Rectangle(f*400,0,400,480)) s:newCel(s.layers[1],f+1,im,Point(0,0)) s.frames[f+1].duration=0.12 end
  s:saveAs(DIR.."fall_"..n..".aseprite") s:close()
end
sheet(names,3,1,"677c46",DIR.."_sheet_fall.png")
