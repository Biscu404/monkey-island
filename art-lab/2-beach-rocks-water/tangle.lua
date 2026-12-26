dofile("D:/Monkey Island/art-lab/2-beach-rocks-water/lib.lua")
local W,H=54,40
local function one(c) return {{"", {{"tangle", c:image()}}}} end
-- a bent stem through three points, thick to thin
local function arc(c,p0,p1,p2,r0,r1,rm,seed,o)
 local pts={}
 for i=0,12 do local t=i/12 local u=1-t
  local w=(seed and (L.noise(i*3,seed,4,seed)-0.5)*2.4) or 0
  pts[#pts+1]={u*u*p0[1]+2*u*t*p1[1]+t*t*p2[1]+w*(t*(1-t)*4), u*u*p0[2]+2*u*t*p1[2]+t*t*p2[2]+w*(t*(1-t)*4), r0+(r1-r0)*t}
 end
 o=o or {} o.seed=seed o.grain=o.grain or 4
 c:tube(pts,rm,o)
 return pts
end
local function leaves(c,n,seed,x1,x2,y1,y2,rm)
 local rn=L.rng(seed)
 for i=1,n do c:leaf(rn(x1,x2),rn(y1,y2),rn(-3.1,0.1),rn(3,6),1.6,rm or R.leaf,{tone=3}) end
end

L.run{asset="tangle", scale=2, cell_w=220, cell_h=120, surv=true,
 now=function() return {L.load("art/wood/root_tangle.png")} end,
 options={
 function() -- thick arching roots
  local c=L.canvas(W,H)
  arc(c,{4,37},{10,2},{30,36},4,2,R.wood,2)
  arc(c,{50,37},{40,0},{18,37},4.5,1.8,R.wood,3)
  arc(c,{14,37},{24,8},{48,34},3,1.5,R.wood,5)
  arc(c,{2,30},{22,14},{40,38},2.4,1.2,R.wood,8)
  arc(c,{24,38},{28,18},{36,38},3,2.2,R.wood,9)
  arc(c,{52,28},{34,16},{8,38},2,1,R.wood,11)
  c:moss{seed=6,amount=0.55,depth=3,size=4}
  c:foot(1,52,38,R.mud,3,3) leaves(c,5,3,3,50,35,38)
  return one(c)
 end,
 function() -- thorny vines woven tight
  local c=L.canvas(W,H)
  local rn=L.rng(7)
  arc(c,{8,38},{26,6},{46,38},9,9,R.olive,1,{grain=2})
  local vines={{{3,37},{8,6},{36,14}},{{51,37},{44,4},{16,13}},{{4,28},{28,2},{50,27}},{{10,38},{40,22},{50,10}},{{46,38},{14,24},{3,11}},{{20,38},{14,14},{42,8}},{{34,38},{42,16},{12,8}},{{2,34},{26,30},{52,34}},{{6,19},{28,16},{48,20}}}
  for i,v in ipairs(vines) do
   local pts=arc(c,v[1],v[2],v[3],1.6,0.9,(i%3==0) and R.wood or R.dead,20+i,{min=2})
   for k=2,#pts-1,2 do local p=pts[k] local s=(k%4==0) and -1 or 1
    local x,y=math.floor(p[1]),math.floor(p[2])
    c:put(x+s,y-2,R.dead,5) c:put(x+s*2,y-3,R.cream,4)
   end
  end
  leaves(c,14,5,6,48,10,34,R.olive)
  for i=1,6 do local x,y=math.floor(rn(10,44)),math.floor(rn(14,32)) c:put(x,y,R.red,4) c:put(x+1,y,R.red,3) c:put(x,y+1,R.red,2) end
  c:foot(2,51,38,R.mud,5,2)
  return one(c)
 end,
 function() -- fallen crown of dead branches
  local c=L.canvas(W,H)
  arc(c,{3,35},{24,30},{52,33},4.5,2.5,R.bleach,31)
  local b={{{14,33},{8,18},{3,8},2.4},{{18,32},{20,12},{32,3},2.8},{{26,31},{20,20},{10,13},1.8},{{30,32},{38,18},{36,7},2},{{36,32},{42,22},{52,14},2.4},{{42,32},{38,26},{26,14},1.6},{{22,22},{14,8},{17,2},1.3},{{45,24},{46,10},{43,4},1.2},{{8,19},{2,20},{1,27},1},{{33,16},{46,12},{51,6},0.9},{{12,37},{26,22},{46,21},1.5}}
  for i,v in ipairs(b) do arc(c,v[1],v[2],v[3],v[4],0.5,(i%3==0) and R.dead or R.bleach,40+i) end
  c:cap(4,35,2.5,4.5)
  local rn=L.rng(3)
  for i=1,14 do c:leaf(rn(6,48),rn(6,34),rn(0.3,2.8),rn(3,4.5),1.3,R.dead,{tone=3}) end
  c:foot(1,52,38,R.sand,9,2)
  return one(c)
 end,
 function() -- roots gripping a boulder
  local c=L.canvas(W,H)
  c:rock({{11,36},{9,21},{17,9},{31,6},{43,13},{46,27},{43,37}},{seed=63,ramp=R.stone,facets=3,jag=1.3})
  arc(c,{30,1},{14,6},{9,22},3.6,2.6,R.wood,51) arc(c,{9,22},{8,30},{1,38},2.6,1,R.wood,52)
  arc(c,{30,1},{26,16},{30,26},3.6,2.2,R.wood,53) arc(c,{30,26},{32,32},{22,38},2.2,1,R.wood,54)
  arc(c,{30,1},{46,6},{46,24},3.6,2.4,R.wood,55) arc(c,{46,24},{46,32},{53,37},2.4,1,R.wood,56)
  arc(c,{30,26},{38,30},{38,38},1.8,0.8,R.wood,57) arc(c,{10,24},{22,22},{29,20},1.4,0.8,R.wood,58)
  c:cap(30,3,4.5,2.5)
  c:moss{seed=8,amount=0.45,depth=4}
  c:foot(2,52,38,R.mud,7,2) c:tuft(14,37,2,R.moss,6) c:tuft(44,37,5,R.moss,5)
  return one(c)
 end,
 function() -- hanging vines and roots like a curtain
  local c=L.canvas(W,H)
  arc(c,{1,9},{27,0},{53,8},3.6,3.6,R.wood,71)
  local rn=L.rng(11)
  local x=4
  local i=0
  while x<50 do
   i=i+1
   local len=rn(32,38) if i%4==0 then len=rn(20,28) end
   local rm=(i%3==0) and R.moss or ((i%3==1) and R.wood or R.dead)
   arc(c,{x,7},{x+rn(-5,5),rn(18,28)},{x+rn(-4,4),len},(i%3==1) and 2 or 1.2,0.7,rm,80+i,{grain=5,min=(rm==R.moss) and 2 or 1})
   if i%3==0 then for y=13,math.floor(len),5 do c:leaf(x,y,rn(0,1)<0.5 and 0.5 or 2.6,rn(3.5,5),1.7,R.leaf,{tone=3}) end end
   x=x+rn(2.8,4.4)
  end
  leaves(c,16,13,4,50,3,11)
  c:foot(2,51,38,R.mud,9,2) c:tuft(6,38,4,R.moss,5) c:tuft(47,38,6,R.moss,6)
  return one(c)
 end,
 function() -- bamboo fallen crosswise
  local c=L.canvas(W,H)
  local function cane(a,b,rad,rm,seed)
   c:tube({{a[1],a[2],rad},{b[1],b[2],rad}},rm,{seed=seed,square=true,soft=false})
   local dx,dy=b[1]-a[1],b[2]-a[2]
   local len=math.sqrt(dx*dx+dy*dy)
   local nx,ny=-dy/len,dx/len
   for d=7,len-3,9 do
    local x,y=a[1]+dx*d/len, a[2]+dy*d/len
    c:line(x+nx*rad,y+ny*rad,x-nx*rad,y-ny*rad,R.dead,2)
    c:line(x+nx*rad+dx/len,y+ny*rad+dy/len,x-nx*rad+dx/len,y-ny*rad+dy/len,rm,5)
   end
   c:cap(b[1],b[2],rad*0.8,rad,{hollow=true,ramp=R.pale})
  end
  cane({3,36},{46,8},2.6,R.nut,1) cane({51,35},{12,6},2.6,R.dead,2)
  cane({1,24},{50,21},2.4,R.nut,3) cane({10,38},{34,3},2.1,R.dead,4)
  cane({44,38},{24,9},2.2,R.nut,5) cane({2,33},{52,31},2.8,R.dead,6)
  c:flat({{34,3},{36,-1},{37,4},{40,2},{37,7}},R.pale,4)
  leaves(c,10,21,5,48,5,30,R.olive)
  c:foot(1,52,39,R.sand,13,2)
  return one(c)
 end,
}}
