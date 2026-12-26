dofile("D:/Monkey Island/art-lab/8-big-places/lib.lua")
local W,H=480,270
local BASALT=R"171319 221f26 302b32 413a40 554c4e 6e6462"
local ASH=R"292824 46453e 5a5650 6e6a62 827e74 9a968a"
local BROWN=R"2e1f16 453120 5d3f29 7a5636 94703e b48854"
local GREY=R"292824 46453e 68665c 7c796c 8a8676 a4a090"
local LIME=R"68665c 8a8676 a29c8c c9c0a6 e0d8bc f4eeda"
local REDR=R"3a2028 5c2f22 803f22 a2592a b87040 d09058"
local MOSSR=R"121f1f 1f4228 34483a 4c5c48 647058 7c8468"
local GLASS=R"171319 1e181e 2b2a3a 343a48 45697a a8ccc8"
local GREEN=R"203426 3c5634 526a3e 6c7e4a 8c9a58 a4ac68"

-- ground apron with fallen stones, so the foot sits in the land
local function apron(img,ramp,y0,seed,x0,x1)
  x0,x1=x0 or 6,x1 or 474
  poly(img,{x0+20,y0, 140,y0-10, 300,y0+2, x1-24,y0-8, x1,y0+22, 390,264, 250,258, 100,266, x0,y0+26},function(x,y)
    local n=noise(x,y,seed,16) local m=noise(x,y,seed+1,3)
    local t=4+(n>0.6 and 1 or (n<0.36 and -1 or 0))+(m>0.78 and 1 or (m<0.2 and -1 or 0))
    if y>250 and (x+y)%2==0 then t=t-1 end
    return pick(ramp,t) end,5,seed)
end
local function boulder(img,x,y,rx,ry,ramp,seed)
  part(img,function(l) rock(l,{x-rx,y, x-rx*0.7,y-ry*0.8, x-rx*0.1,y-ry, x+rx*0.7,y-ry*0.6, x+rx,y-ry*0.1, x+rx*0.6,y+ry*0.3, x-rx*0.6,y+ry*0.25},ramp,{seed=seed,cw=rx*1.1,ch=ry*1.1,base=3,jag=2}) end)
end
local function scatter(img,ramp,seed,y0,y1,n)
  for k=1,n do local x,y=30+hash(k,1,seed)*420, y0+hash(k,2,seed)*(y1-y0) local r=3+hash(k,3,seed)^3*16 boulder(img,x,y,r,r*0.75,ramp,seed+k) end
end
local function deadtree(img,x,y,h,seed)
  part(img,function(l)
    local function br(x,y,a,len,w,d) local ex,ey=x+math.sin(a)*len,y-math.cos(a)*len
      line(l,x,y,ex,ey,OLDW[3],w) line(l,x,y,ex,ey,OLDW[5],math.max(1,w//3))
      if d>0 then br(ex,ey,a-0.5-hash(d,1,seed)*0.6,len*0.68,math.max(1,w-2),d-1) br(ex,ey,a+0.35+hash(d,2,seed)*0.6,len*0.6,math.max(1,w-2),d-1) end end
    br(x,y,(hash(seed,1,1)-0.5)*0.5,h*0.5,5,3)
  end)
end
local function crack(img,x,y,len,dir,seed,hot)
  local px,py=x,y
  for k=1,len do
    local nx,ny=px+dir*4+(hash(k,seed,1)-0.5)*9, py+4+hash(k,seed,2)*5
    if G(img,math.floor(nx),math.floor(ny))==0 then break end
    line(img,px,py,nx,ny,RUST[2],3) line(img,px+1,py,nx+1,ny,FIRE[hot and 3 or 2])
    if hot and k%3==0 then P(img,nx+1,ny,FIRE[4]) end
    if hash(k,seed,3)>0.7 then line(img,nx,ny,nx-dir*7,ny+4,FIRE[1]) end
    px,py=nx,ny
  end
end
local function smoke(img,x,y,n,seed,ramp,rise)
  ramp=ramp or ASH
  for k=n,1,-1 do local t=k/n
    local cx,cy=x+math.sin(k*1.3+seed)*9+t*t*(rise and 14 or 44), y-t*(rise or (y-8))
    local r=rise and (3+t*7) or (6+t*17)
    for j=math.floor(-r),math.floor(r) do for i=math.floor(-r*1.3),math.floor(r*1.3) do
      local d=(i/(r*1.3))^2+(j/r)^2+(noise(cx+i,cy+j,seed,6)-0.5)*0.9
      if d<0.85 and not (t>0.7 and (i+j)%2==0) then
        local tone=4-(i/r)*0.8-(j/r)*1.4
        P(img,cx+i,cy+j,pick(ramp,tone)) end
    end end
  end
end
-- a mountain body: silhouette shaded by radial ridges, lit from the upper left
local function cone(img,pts,apx,apy,ramp,seed,o)
  o=o or {}
  poly(img,pts,function(x,y)
    local ang=math.atan(x-apx, y-apy+26)
    local r=(ang*(o.ridges or 9))+noise(x,y,seed,20)*2.6
    local f=r%2
    local t=3.2 + (f<1 and 1.1 or -0.7) - ang*1.3 + (noise(x,y,seed+2,7)-0.5)*1.6
    if f<0.14 then t=t+1 elseif f>1.86 then t=t-1.2 end
    if (y+math.floor(noise(x,y,seed+3,30)*20))%19==0 and noise(x,y,seed+4,6)>0.45 then t=t-1.3 end
    if y>215 and (x+y)%2==0 then t=t-1 end
    return pick(ramp,t) end,o.jag or 4,seed)
end
local function crater(img,cx,cy,rx,ry,inner,rim,seed)
  for y=cy-ry-6,cy+ry+6 do for x=cx-rx-6,cx+rx+6 do
    local d=((x-cx)/rx)^2+((y-cy)/ry)^2+(noise(x,y,seed,8)-0.5)*0.45
    if d<1 then
      local c=inner(x,y,d,(y-cy)/ry)
      if c then P(img,x,y,c) end
    elseif d<1.35 then P(img,x,y,rim[y<cy and ((x<cx) and 6 or 5) or ((x<cx) and 5 or 3)]) end
  end end
end
local function hotmouth(x,y,d,v)
  if v<-0.35 then return BASALT[d>0.7 and 2 or 3] end
  local n=noise(x,y,5,7)
  if d<0.18 then return FIRE[4] elseif d<0.4 then return FIRE[n>0.5 and 3 or 2] elseif d<0.62 then return FIRE[n>0.6 and 2 or 1] end
  return RUST[1]
end

local vol={}
vol[1]=function(img) apron(img,ASH,226,11)
  part(img,function(l) cone(l,{30,238, 96,190, 150,120, 196,66, 214,56, 280,58, 300,72, 350,134, 400,196, 452,236, 360,248, 240,240, 110,250},244,60,BASALT,13)
    crater(l,247,64,44,13,hotmouth,BASALT,14)
    crack(l,226,78,14,-0.6,1,true) crack(l,262,78,18,0.5,2,true) crack(l,246,80,9,0,3) end)
  smoke(img,250,56,13,3) scatter(img,BASALT,15,226,254,24)
  deadtree(img,70,246,52,1) deadtree(img,112,236,34,2) deadtree(img,396,244,60,3) deadtree(img,432,252,30,4) survivor(img,226,254) end
vol[2]=function(img) apron(img,ASH,224,21)
  part(img,function(l) cone(l,{26,236, 90,168, 140,92, 178,54, 196,70, 212,108, 236,132, 262,112, 284,60, 306,48, 348,104, 398,180, 456,236, 340,246, 250,236, 120,250},236,80,BROWN,23)
    poly(l,{182,62, 200,74, 214,104, 236,124, 258,108, 280,66, 270,120, 254,150, 222,148, 196,110},function(x,y) local n=noise(x,y,6,8) return y>112 and BASALT[2] or FIRE[n>0.6 and 2 or 1] end,3,4)
    -- the old flow, a broad path down to the foot
    poly(l,{222,142, 252,144, 244,178, 278,204, 262,232, 300,262, 196,262, 214,228, 200,200, 232,172},function(x,y)
      local n=noise(x,y*2.4,31,9) return pick(BASALT,n>0.66 and 5 or (n>0.45 and 4 or (n>0.28 and 3 or 2))) end,4,32)
    for k=0,7 do local y=156+k*13 line(l,222+math.sin(k)*14,y,246+math.sin(k)*16,y+3,BASALT[6]) line(l,222+math.sin(k)*14,y+2,246+math.sin(k)*16,y+5,BASALT[1]) end
    crack(l,232,134,8,-0.2,5,true) crack(l,238,190,5,0.3,6) end)
  smoke(img,238,108,9,7) scatter(img,BROWN,25,226,256,22) deadtree(img,84,240,46,5) deadtree(img,390,246,54,6) deadtree(img,360,232,30,7) survivor(img,252,240) end
vol[3]=function(img) apron(img,GREEN,222,41)
  part(img,function(l) cone(l,{20,232, 80,180, 130,104, 170,78, 310,76, 356,106, 402,178, 462,230, 360,244, 240,234, 110,246},240,84,GREY,43,{ridges=12})
    for k,p in ipairs{{118,190,44,28},{160,128,30,20},{360,186,46,30},{322,128,26,18},{210,212,50,22},{290,206,30,26},{66,222,34,14},{420,222,34,14},{240,150,18,30}} do
      for j=1,3 do clump(l,p[1]+(j-2)*p[3]*0.45,p[2]+(j%2)*7,p[3]*0.6,p[4]*0.6,(k+j)%3==0 and BLEAF or LEAF,k*9+j) end end
    crater(l,240,94,72,24,function(x,y,d,v)
      if v<-0.45 then return pick(GREY,d>0.8 and 3 or 2) end
      if d>0.72 then return (noise(x,y,8,4)>0.55) and SAND[6] or FIRE[3] end
      local n=noise(x,y*3,9,10) return d>0.5 and SEA[5] or (n>0.68 and SEA[5] or (d>0.2 and SEA[4] or SEA[3])) end,GREY,44) end)
  smoke(img,222,86,6,11,CREAM) smoke(img,268,92,4,13,CREAM) scatter(img,GREY,45,228,256,14)
  for k,p in ipairs{{56,238},{94,250},{386,248},{430,236}} do clump(img,p[1],p[2]-8,18,11,LEAF,k*5) end survivor(img,200,252) end
vol[4]=function(img) apron(img,ASH,150,51,4,476)
  poly(img,{6,170, 70,150, 200,158, 330,146, 474,166, 470,244, 380,262, 240,254, 90,264, 10,236},function(x,y)
    local n=noise(x+math.sin(y/7)*9,y*3.2,52,11) return pick(ASH,n>0.68 and 6 or (n>0.5 and 5 or (n>0.32 and 4 or 3))) end,5,53)
  part(img,function(l) cone(l,{96,158, 166,104, 218,52, 262,50, 306,100, 388,156, 300,162, 240,150, 170,164},240,52,BASALT,54) crater(l,240,54,24,7,hotmouth,BASALT,55) crack(l,234,62,7,-0.4,8,true) end)
  smoke(img,242,48,8,17)
  local function vent(x,y,s,seed)
    part(img,function(l) rock(l,{x-26*s,y, x-10*s,y-20*s, x+8*s,y-22*s, x+26*s,y, x+10*s,y+7*s, x-14*s,y+6*s},GREY,{seed=seed,cw=12,ch=10,jag=2})
      crater(l,math.floor(x),math.floor(y-20*s),math.floor(9*s),math.floor(4*s),function() return DARK end,SAND,seed) end)
    patch(img,math.floor(x-10*s),math.floor(y-10*s),math.floor(8*s),math.floor(6*s),R"735738 ae9468 d9c48f ffd56c eb9638",seed)
    smoke(img,x,y-22*s,5,seed,CREAM,44*s) end
  vent(96,200,1,1) vent(354,186,0.8,2) vent(268,240,1.2,3) vent(424,234,0.7,4)
  crack(img,160,196,9,1,9) crack(img,300,190,8,-1,10,true) scatter(img,BASALT,56,180,256,16) deadtree(img,44,232,44,9) deadtree(img,190,184,30,10) survivor(img,190,240) end
vol[5]=function(img) apron(img,BASALT,228,61)
  local function shard(x0,y0,tx,ty,x1,y1,seed)
    part(img,function(l)
      poly(l,{x0,y0, x0+(tx-x0)*0.3-9,y0+(ty-y0)*0.4, x0+(tx-x0)*0.5+4,y0+(ty-y0)*0.55, tx-13,ty+22, tx,ty, tx+5,ty+17, tx+17,ty+9, tx+(x1-tx)*0.35,ty+(y1-ty)*0.42, tx+(x1-tx)*0.66+11,ty+(y1-ty)*0.6, x1,y1, (x0+x1)/2,(y0+y1)/2+10},function(x,y)
        local mid=tx+((x0+x1)/2-tx)*(y-ty)/((y0+y1)/2-ty)
        local t= x<mid and 4 or 2
        if x<mid and noise(x*3,y,seed,7)>0.62 then t=5 end
        if noise(x*3-y,y,seed+1,9)>0.72 then t=t-1 end
        return pick(GLASS,t) end,1,seed)
      line(l,tx,ty,(x0+x1)/2,(y0+y1)/2+4,GLASS[6]) line(l,tx-1,ty+6,x0+(tx-x0)*0.45,y0+(ty-y0)*0.45,GLASS[5])
    end)
  end
  shard(150,190,196,40,250,190,1) shard(230,184,286,52,330,188,2) shard(188,186,240,86,292,190,3)
  shard(80,220,132,92,188,218,4) shard(296,218,356,84,408,222,5) shard(40,240,70,156,126,238,6)
  shard(360,238,422,142,450,236,7) shard(130,236,176,140,232,236,8) shard(252,232,312,132,356,236,9) shard(206,244,238,184,276,242,10)
  for k,p in ipairs{{224,188},{268,200},{160,226},{334,232}} do crack(img,p[1],p[2],7,k%2==0 and 1 or -1,k+11,true) end
  smoke(img,244,70,9,23) for k=1,40 do local x,y=40+hash(k,1,62)*400,234+hash(k,2,62)*26 line(img,x,y,x+4,y-7,GLASS[5],2) P(img,x+4,y-7,GLASS[6]) end survivor(img,104,254) end
vol[6]=function(img) apron(img,ASH,218,71)
  local function needle(x,y,h,w,seed)
    part(img,function(l) poly(l,{x-w,y, x-w*0.55,y-h*0.5, x-w*0.2,y-h*0.8, x+w*0.1,y-h, x+w*0.3,y-h*0.66, x+w*0.7,y-h*0.34, x+w,y, x,y+9},function(i,j)
        local mid=x+w*0.05 local t=i<mid and 4 or 2
        if (i+math.floor(noise(i,j,seed,8)*5))%7==0 then t=t-1 end
        if i<mid and noise(i,j,seed+1,6)>0.66 then t=t+1 end return pick(BASALT,t) end,3,seed) end)
  end
  needle(150,170,120,22,1) needle(206,152,142,24,2) needle(278,154,128,22,3) needle(336,172,138,24,4)
  part(img,function(l) cone(l,{150,224, 196,180, 216,166, 270,166, 292,182, 338,226, 244,234},244,160,BASALT,72,{ridges=7}) crater(l,244,172,30,11,hotmouth,BASALT,73)
    crack(l,232,184,7,-0.6,14,true) crack(l,258,184,7,0.6,15,true) end)
  smoke(img,246,164,9,29)
  needle(78,236,150,30,5) needle(404,234,164,32,6) needle(132,252,68,20,7) needle(360,256,76,20,8)
  scatter(img,BASALT,75,226,258,18) deadtree(img,40,252,34,11) survivor(img,240,254) end

-- a face of rock: slabs with a lit top lip and a shadow line under it
local function face(img,pts,ramp,seed,cw,ch,o)
  part(img,function(l) o=o or {} o.seed=seed o.cw=cw o.ch=ch o.jag=o.jag or 3 rock(l,pts,ramp,o) end)
end
local function lip(img,pts,ramp,seed,greens) -- walkable ledge or top: flat lighter band with grass
  local n=#pts
  part(img,function(l) poly(l,pts,function(x,y) local v=noise(x,y,seed,9) return pick(ramp,v>0.62 and 6 or (v<0.3 and 4 or 5)) end,3,seed) end)
  if greens then
    for k=1,n-1,2 do local x,y=pts[k],pts[k+1] if hash(k,seed,3)>0.25 then clump(img,x,y,14+hash(k,seed,4)*12,6,greens,seed+k) end end
  end
end
local function pathup(img,pts,ramp,seed)
  for i=1,#pts-3,2 do
    local x0,y0,x1,y1=pts[i],pts[i+1],pts[i+2],pts[i+3]
    local n=math.floor(math.abs(y1-y0)/6)+1
    for k=0,n do local t=k/n local x,y=x0+(x1-x0)*t,y0+(y1-y0)*t
      part(img,function(l) rect(l,math.floor(x-13),math.floor(y-3),27,4,ramp[6]) rect(l,math.floor(x-13),math.floor(y+1),27,4,ramp[3]) rect(l,math.floor(x-13),math.floor(y+3),27,2,ramp[2])
        if hash(k,i,seed)>0.6 then rect(l,math.floor(x+6),math.floor(y-3),4,3,ramp[3]) end end,ramp[1]) end
  end
end
local mts={}
local function wall(img,ramp,seed,cw,ch,greens,topg,o)
  -- back wall, a corner that steps forward, one ledge, one path up
  face(img,{14,210, 20,56, 60,34, 120,42, 176,22, 248,40, 320,28, 316,210},ramp,seed,cw,ch,o)
  lip(img,{18,56, 60,30, 120,38, 176,18, 248,36, 320,24, 318,44, 250,56, 176,40, 120,58, 60,50, 22,72},ramp,seed+1,topg)
  face(img,{296,230, 300,52, 330,16, 396,8, 452,36, 466,230},ramp,seed+2,cw,ch,o)
  lip(img,{300,52, 330,12, 396,4, 452,32, 450,54, 394,28, 338,34, 304,72},ramp,seed+3,topg)
  face(img,{18,230, 26,156, 100,142, 180,152, 250,138, 300,150, 302,232},ramp,seed+4,cw,ch,o)
  lip(img,{24,156, 100,140, 180,150, 250,134, 302,148, 300,168, 250,158, 180,170, 100,160, 28,176},ramp,seed+5,greens)
  pathup(img,{196,238, 262,190, 270,160},ramp,seed) pathup(img,{120,150, 92,100, 96,58},ramp,seed+9)
end
local function foot(img,ramp,seed,ground) apron(img,ground,230,seed) scatter(img,ramp,seed+3,228,252,16) end
local function after(img) survivor(img,232,252) survivor(img,128,153) end
mts[1]=function(img) foot(img,BROWN,81,SAND) wall(img,BROWN,82,54,14,VINE,GREEN) after(img) vine(img,300,60,80,2) vine(img,64,170,40,4)
  for k,p in ipairs{{40,230},{420,232},{300,234}} do clump(img,p[1],p[2],22,11,LEAF,k) end end
mts[2]=function(img) foot(img,GREY,91,GREEN) wall(img,GREY,92,16,66,GREEN,LEAF) after(img)
  for k,p in ipairs{{40,48,30},{150,36,36},{280,36,34},{370,16,44},{440,44,24},{350,230,26},{56,232,30}} do clump(img,p[1],p[2],p[3],10,GREEN,k*7) clump(img,p[1]+12,p[2]+4,p[3]*0.6,9,LEAF,k*8) end end
mts[3]=function(img) foot(img,BASALT,101,ASH)
  local function cols(x0,x1,top,bot,seed)
    local x=x0 local k=0
    while x<x1 do k=k+1
      local w=13+math.floor(hash(k,seed,1)*7) local t=top+hash(k,seed,2)*24
      part(img,function(l)
        rect(l,x,math.floor(t),w,math.floor(bot-t),BASALT[3]) rect(l,x,math.floor(t),math.floor(w*0.42),math.floor(bot-t),BASALT[5]) rect(l,x+w-4,math.floor(t),4,math.floor(bot-t),BASALT[2])
        rect(l,x,math.floor(t),1,math.floor(bot-t),BASALT[6])
        for y=math.floor(t)+18,bot,19+k%5 do local yy=y+(k*7)%11 rect(l,x,yy,w,2,BASALT[1]) rect(l,x,yy+2,w,1,BASALT[5]) end
        poly(l,{x,t, x+4,t-5, x+w-3,t-6, x+w,t, x+w-4,t+4, x+3,t+4},BASALT[6]) end)
      x=x+w-1 end
  end
  cols(16,306,30,220,1) cols(304,460,8,234,2) cols(20,300,148,234,3)
  pathup(img,{196,240, 262,192, 270,162},BASALT,4) pathup(img,{120,150, 92,100, 96,50},BASALT,5)
  for k,p in ipairs{{46,148},{150,152},{282,150},{210,50},{404,20}} do clump(img,p[1],p[2],16,5,VINE,k*3) end after(img) end
mts[4]=function(img) foot(img,LIME,111,GREEN) wall(img,LIME,112,38,34,VINE,GREEN)
  for k,p in ipairs{{70,96,11,14},{158,82,16,19},{232,108,9,10},{364,96,20,26},{420,150,10,13},{60,200,13,11},{150,206,8,9},{340,186,12,15},{256,70,7,8}} do
    crater(img,p[1],p[2],p[3],p[4],function(x,y,d,v) return pick(R"171319 302628 46453e 68665c",v<-0.3 and 1 or (v>0.55 and 3 or 2)) end,LIME,k) end
  for k,p in ipairs{{74,108,60},{158,100,48},{364,122,86},{386,108,50},{240,116,40},{444,44,100},{316,40,70},{196,30,46},{30,70,60}} do vine(img,p[1],p[2],p[3],k*2) end
  for k,p in ipairs{{46,232},{380,240},{452,226}} do clump(img,p[1],p[2],24,12,BLEAF,k) end after(img) end
mts[5]=function(img) foot(img,REDR,121,SAND)
  local function crag(pts,seed) face(img,pts,REDR,seed,30,46,{shade=function(x,y) return (noise(x-y*0.6,0,seed,20)>0.55) and -1.4 or 0.5 end,jag=5}) end
  crag({14,220, 26,80, 58,96, 80,24, 106,70, 150,6, 178,74, 214,42, 236,96, 280,20, 318,90, 320,220},122)
  crag({290,232, 310,100, 344,40, 366,64, 394,4, 420,66, 446,44, 468,232},123)
  crag({18,232, 30,158, 70,146, 96,164, 150,140, 184,160, 250,134, 300,156, 304,234},124)
  lip(img,{30,158, 70,144, 96,162, 150,138, 184,158, 250,132, 300,154, 296,166, 250,148, 186,174, 150,154, 96,178, 70,160, 32,174},REDR,125,nil)
  pathup(img,{196,240, 262,192, 270,158},REDR,6) pathup(img,{128,150, 102,110, 108,80},REDR,7)
  deadtree(img,394,14,20,2) deadtree(img,60,152,30,3) for k,p in ipairs{{40,232},{300,236},{430,238}} do clump(img,p[1],p[2],18,9,GREEN,k) end after(img) end
mts[6]=function(img) foot(img,MOSSR,131,GREEN) wall(img,MOSSR,132,28,30,BLEAF,LEAF)
  for k,p in ipairs{{40,60,18,10},{76,120,22,14},{150,70,26,18},{214,110,20,22},{330,80,18,26},{402,120,26,20},{446,70,16,16},{62,196,20,10},{230,190,18,12},{360,196,30,16}} do
    clump(img,p[1],p[2],p[3],p[4],k%3==0 and VINE or (k%3==1 and BLEAF or LEAF),k*11) end
  local function stream(x,y0,y1,w) for y=y0,y1 do local xx=x+math.floor((noise(y,x,3,14)-0.5)*7)
      for i=0,w-1 do local v=noise(i*9,y-i*5,x,6) P(img,xx+i,y,SEA[v>0.62 and 7 or (v>0.4 and 5 or 4)]) end P(img,xx-1,y,SEA[2]) end
    for k=1,30 do local i,j=x-8+hash(k,1,x)*(w+16),y1-4+hash(k,2,x)*9 rect(img,math.floor(i),math.floor(j),2,2,SEA[hash(k,3,x)>0.5 and 7 or 6]) end end
  stream(184,36,156,8) stream(190,172,236,11) stream(378,22,230,13)
  for k,p in ipairs{{26,230},{330,236},{452,232},{150,238}} do clump(img,p[1],p[2],22,13,LEAF,k*4) end
  for k,p in ipairs{{120,46},{300,40},{420,28},{40,160}} do vine(img,p[1],p[2],70,k*5) end after(img) end

local a,b={},{}
for i=1,6 do local img=new(W,H) vol[i](img) save(img,"volcano_"..i) a[i]="volcano_"..i end
for i=1,6 do local img=new(W,H) mts[i](img) save(img,"cliffs_"..i) b[i]="cliffs_"..i end
sheet(a,2,1,"677c46",DIR.."_sheet_volcano.png") sheet(b,2,1,"677c46",DIR.."_sheet_cliffs.png")
