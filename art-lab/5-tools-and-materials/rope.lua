dofile("D:/Monkey Island/art-lab/5-tools-and-materials/items.lua")
local I=I
local function strand(c,pts,rm,t) c:path(pts,rm,t,true) end
local function thick(c,pts,rm,r) local q={} for _,p in ipairs(pts) do q[#q+1]={p[1],p[2],r} end I.t(c,q,rm,{grain=2}) end
local function tie(c,x1,y1,x2,y2) c:line(x1,y1,x2,y2,R.straw,4) c:line(x1,y1+1,x2,y2+1,R.straw,2) end
local function coil(c,cx,cy,rx,ry,rm,r)
 local pts={} for i=0,20 do local a=i/20*math.pi*2 pts[#pts+1]={cx+math.cos(a)*rx,cy+math.sin(a)*ry,r} end
 c:tube(pts,rm,{rings=3,bow=0.5})
end

I.item("palm_leaf",24,24,function(c,v)
 local g=R.frond
 if v==1 then c:frond({3,22},{7,8},{21,6},{len=12,seed=2,shift=0})
 elseif v==2 then for i,y in ipairs{18,14,10} do I.s(c,{{3,y},{9,y-4},{20,y-3},{21,y+1},{14,y+4},{5,y+4}},g,{base=(i==3) and 4 or 3,grain=0.15,seed=i,soft=true}) c:path({{4,y+1},{19,y-1}},g,5,true) end tie(c,11,6,12,21)
 elseif v==3 then I.t(c,{{5,18,4.6},{18,11,4.6}},g,{grain=1.5,soft=true}) c:cap(18,11,3,4,{ramp=R.green}) I.px(c,g,1,{{18,11},{17,11},{17,10}}) tie(c,9,11,14,20)
 elseif v==4 then I.f(c,{{12,2},{17,9},{17,19},{12,22},{7,19},{7,9}},g,2,true) strand(c,{{12,2},{12,21}},R.green,5) for i=0,7 do local y=3+i*2 strand(c,{{12,y},{8-(i%2),y+3},{6,y+7}},g,i<4 and 4 or 3) strand(c,{{12,y+1},{16+(i%2),y+4},{18,y+8}},g,i<4 and 3 or 2) strand(c,{{12,y+1},{9,y+3},{8,y+6}},g,3) strand(c,{{12,y},{15,y+3},{16,y+6}},g,2) end
 elseif v==5 then c:frond({2,20},{10,7},{22,13},{len=11,seed=9,shift=-1}) strand(c,{{15,11},{17,18},{19,21}},R.dead,3) strand(c,{{9,13},{7,20}},R.dead,4) I.px(c,R.dead,4,{{21,13},{22,14},{20,12}},true)
 else for i=0,6 do local x=5+i*2 I.s(c,{{x,21},{x-1,13-(i%2)},{x+4,3+i},{x+3,14}},g,{base=(i<3) and 4 or 3,soft=true,grain=0.05}) c:path({{x,20},{x+3,6+i}},g,(i<3) and 5 or 2,true) end tie(c,5,18,19,17) end
end)

I.item("vine",24,24,function(c,v)
 local m=R.wood
 local function leaf(x,y,a,l) c:leaf(x,y,a,l or 5,2,R.green) end
 if v==1 then thick(c,{{3,20},{8,14},{14,18},{17,12},{13,7},{18,4}},m,1.2) leaf(8,14,-2.4) leaf(14,18,0.5) leaf(17,12,-0.4,6) leaf(13,7,-2.8)
 elseif v==2 then thick(c,{{4,19},{19,8}},m,1.2) thick(c,{{4,15},{20,13}},m,1.2) thick(c,{{6,21},{18,7}},m,1.2) thick(c,{{4,18},{20,16}},m,1) tie(c,10,9,14,21) leaf(19,8,-0.6) leaf(4,15,-2.5) leaf(20,16,0.3)
 elseif v==3 then coil(c,12,15,7.5,5.5,m,1.3) coil(c,12,13,6,4,R.olive,1.1) leaf(17,10,-0.7) leaf(6,19,2.6) leaf(8,11,-2.3,4)
 elseif v==4 then thick(c,{{8,2},{10,8},{7,14},{9,21}},m,1.1) thick(c,{{15,2},{14,9},{17,15},{15,19}},m,1) for _,p in ipairs{{10,6,0.3},{8,12,2.8},{8,18,0.4},{14,7,2.7},{16,14,0.2},{15,19,2.4},{12,2,1.6}} do leaf(p[1],p[2],p[3],5) end
 elseif v==5 then thick(c,{{3,21},{7,15},{12,16},{15,9},{21,7}},m,1.6) strand(c,{{7,15},{4,10},{6,6}},m,3) strand(c,{{12,16},{16,20},{20,19}},m,3) strand(c,{{15,9},{13,4}},m,4) strand(c,{{21,7},{22,3}},m,4) strand(c,{{21,7},{23,10}},m,2) leaf(6,6,-1.2,4) leaf(20,19,0.3,4)
 else for i=0,3 do coil(c,12,18-i*3,8-i*0.6,3.4,(i%2==0) and m or R.olive,0.9) end leaf(12,8,-1.5,5) end
end)

I.item("dry_grass",24,24,function(c,v)
 local s=R.straw
 local function blade(x1,y1,x2,y2,bend,t) strand(c,{{x1,y1},{(x1+x2)/2+bend,(y1+y2)/2},{x2,y2}},s,t) end
 local function fan(x,y,n,spread,len,seed,up)
  local r=L.rng(seed)
  I.f(c,{{x-2,y+1},{x-spread,y-len*0.6},{x-spread*0.5,y-len*0.92},{x,y-len},{x+spread*0.5,y-len*0.9},{x+spread,y-len*0.6},{x+2,y+1}},s,2,true)
  for i=1,n do local u=(i-1)/(n-1)*2-1 local ex=x+u*spread+r(-1,1) local ey=y-len*(1-math.abs(u)*0.35)+r(-1.5,1.5)
   blade(x+u*2,y,ex,ey,r(-1.2,1.2),(u<-0.2) and 4 or ((u>0.45) and 2 or 3)) if i%3==0 then I.px(c,s,5,{{math.floor(ex),math.floor(ey)}},true) end end
 end
 if v==4 then I.f(c,{{9,6},{15,6},{19,18},{16,21},{12,19},{8,21},{5,17}},s,2,true) end
 if v==1 then fan(12,21,13,10,15,3) I.px(c,s,2,{{10,21},{11,21},{12,21},{13,21},{9,22},{14,22},{7,22},{17,21}},true)
 elseif v==2 then fan(12,14,10,8,11,5) for i=0,8 do blade(10+i*0.5,14,4+i*2,22,0,(i<4) and 3 or 2) end tie(c,8,14,16,14) tie(c,8,15,16,15)
 elseif v==3 then for _,q in ipairs{{12,16,8.5,6},{12,15,6,4},{11,15,3,2}} do local pts={} for i=0,24 do local a=i/24*math.pi*2 pts[#pts+1]={q[1]+math.cos(a)*q[3],q[2]+math.sin(a)*q[4],1.6} end c:tube(pts,s,{grain=2,soft=true}) end fan(17,13,5,4,8,9) strand(c,{{4,18},{2,22}},s,3)
 elseif v==4 then for i=0,8 do local x=6+i*1.5 blade(10+i*0.5,5,x+(i-4)*0.8,21-(i%3),(i-4)*0.6,(i<3) and 4 or ((i>6) and 2 or 3)) end fan(12,6,5,3,4,2) tie(c,9,6,15,6) tie(c,9,7,15,7)
 elseif v==5 then fan(9,21,9,9,13,11) fan(16,21,8,7,10,23) blade(2,17,21,12,-1,4) blade(3,22,22,18,1,2) blade(4,10,13,21,1,3)
 else for i=0,8 do local x=8+i blade(x,21,x+(i-4)*1.3,4+math.abs(i-4)*0.6,0,(i<3) and 4 or ((i>5) and 2 or 3)) I.px(c,s,4,{{math.floor(x+(i-4)*1.3),math.floor(4+math.abs(i-4)*0.6)}},true) end tie(c,7,14,17,14) tie(c,7,17,17,17) end
end)

I.item("fibre",24,24,function(c,v)
 local s=R.nut
 local g={R.dead,R.straw,R.dead,R.straw,R.dead,R.straw}
 local m=g[v]
 local function st(pts,t) strand(c,pts,m,t) end
 if v==1 then I.f(c,{{3,9},{8,13},{15,10},{21,8},{21,20},{9,21}},m,2,true) elseif v==2 then I.f(c,{{4,4},{11,9},{20,6},{20,18},{11,14},{4,19},{8,12}},m,2,true) elseif v==4 then I.f(c,{{10,3},{14,3},{19,19},{5,21}},m,2,true) elseif v==5 then I.f(c,I.blob(12,16,8,5,3,11,0.3),m,1,true) end
 if v==1 then for i=0,6 do st({{3,9+i*2},{8,13+i},{15,9+i*2},{21,8+i*2}},({4,3,5,3,4,2,3})[i+1]) end st({{4,10},{9,20},{18,21}},4)
 elseif v==2 then for i=0,5 do st({{5+i*0.5,4+i},{11,11+i*0.5},{19,6+i*2}},({5,4,3,4,3,2})[i+1]) st({{4+i*0.5,19-i},{11,12+i*0.5},{20,16+i}},({3,4,3,2,3,2})[i+1]) end tie(c,9,9,13,19) tie(c,10,9,14,19)
 elseif v==3 then for _,q in ipairs{{12,15,8,6,4},{12,15,5.5,4,3},{12,15,3,2,5}} do local pts={} for i=0,30 do local a=i/30*math.pi*2 pts[#pts+1]={q[1]+math.cos(a)*q[3],q[2]+math.sin(a)*q[4]} end st(pts,q[5]) local p2={} for _,p in ipairs(pts) do p2[#p2+1]={p[1],p[2]+1} end st(p2,q[5]-2) end st({{19,17},{22,21}},4) st({{5,12},{2,9}},4)
 elseif v==4 then for i=0,7 do st({{11+(i//3),3},{7+i*1.4,10},{6+i*1.8,17},{5+i*2,21-(i%3)}},({5,4,4,3,3,3,2,2})[i+1]) end tie(c,9,4,15,4) tie(c,9,5,15,5)
 elseif v==5 then local r=L.rng(7) for i=1,18 do local x,y=r(4,20),r(10,21) st({{x,y},{x+r(-4,4),y+r(-4,3)},{x+r(-7,7),y+r(-6,3)}},math.floor(r(2,5.9))) end
 else for i=0,2 do local x=7+i*5 thick(c,{{x-3,19},{x,13},{x+2,6}},m,2.1) for y=8,17,3 do c:line(x-3+(19-y)*0.3,y,x+1+(19-y)*0.3,y+1,m,2) end end tie(c,4,17,19,17) end
end)

I.item("rope",24,24,function(c,v)
 local m=R.rope
 local function end_(x,y) I.px(c,m,5,{{x,y}},true) I.px(c,m,3,{{x+1,y+1},{x-1,y+1},{x,y+2}},true) end
 if v==1 then thick(c,{{3,9},{9,8},{14,13},{8,17},{5,14},{10,11},{18,14},{19,19},{12,21},{6,20}},m,1.3) end_(3,9)
 elseif v==2 then for i=0,2 do thick(c,{{4,11+i*3},{9,9+i*3},{19,8+i*3},{21,11+i*3}},m,1.3) end thick(c,{{4,11},{3,15},{4,19}},m,1.3) tie(c,10,7,12,19) tie(c,11,7,13,19) end_(21,19)
 elseif v==3 then coil(c,12,16,8,5.5,m,1.6) coil(c,12,14,6.5,4,m,1.5) coil(c,12,13,4,2.3,m,1.3) thick(c,{{18,17},{21,21}},m,1.2) end_(21,21)
 elseif v==4 then for i=0,2 do local pts={} for k=0,20 do local a=k/20*math.pi*2 pts[#pts+1]={12+math.cos(a)*(3+i*2),13+math.sin(a)*(9-i*0.5),1} end c:tube(pts,m,{rings=3}) end tie(c,9,4,15,4) tie(c,9,5,15,5) end_(16,20)
 elseif v==5 then thick(c,{{4,20},{8,15},{15,17},{17,11},{11,10},{13,5},{19,4}},m,1.8) for _,p in ipairs{{4,20},{19,4}} do strand(c,{p,{p[1]-2,p[2]+2}},m,4) strand(c,{p,{p[1]+1,p[2]+3}},m,3) strand(c,{p,{p[1]+3,p[2]+1}},m,5) end strand(c,{{15,17},{17,21}},m,4)
 else I.t(c,{{6,17,5},{17,11,5}},m,{rings=3,bow=1}) c:cap(17,11,3.4,4.6,{ramp=m}) I.wrap(c,{8,10},{14,21},0.05,0.95,1.2,R.clay,{solid=true}) thick(c,{{6,20},{3,22}},m,1) end
end)

I.item("cloth",24,24,function(c,v)
 local m=R.cream
 local function sheet(p,b) I.s(c,p,m,{base=b or 3,grain=0.03}) end
 local function stripe(a,b) c:path({a,b},R.red,3) c:path({{a[1],a[2]+1},{b[1],b[2]+1}},R.red,2) end
 local function fold(pts) c:path(pts,m,2) local q={} for _,p in ipairs(pts) do q[#q+1]={p[1],p[2]-1} end c:path(q,m,5) end
 if v==1 then sheet({{2,17},{6,11},{10,12},{16,8},{21,11},{19,15},{22,19},{15,18},{11,22},{8,19}}) stripe({5,15},{17,10}) fold({{9,18},{13,14},{19,13}})
 elseif v==2 then sheet({{3,15},{10,9},{21,11},{14,17}},4) sheet({{3,15},{14,17},{14,22},{3,20}},3) sheet({{14,17},{21,11},{21,16},{14,22}},2) c:path({{3,18},{14,20},{21,14}},m,1) stripe({6,14},{16,11}) tie(c,8,10,9,22)
 elseif v==3 then I.t(c,{{6,18,4.6},{17,11,4.6}},m,{}) c:cap(17,11,3,4.2,{ramp=m}) I.px(c,m,2,{{17,11},{16,11},{16,10},{18,12},{18,11}}) stripe({7,13},{12,22})
 elseif v==4 then I.t(c,{{2,5,1.4},{22,5,1.4}},R.wood) sheet({{6,5},{18,5},{19,14},{17,21},{14,17},{11,22},{9,18},{6,20}}) fold({{10,19},{11,12},{10,7}}) fold({{15,16},{15,10},{16,7}}) stripe({7,9},{17,9})
 elseif v==5 then sheet({{2,13},{8,9},{9,12},{15,7},{14,11},{21,10},{18,15},{22,17},{15,19},{17,23},{9,18},{5,22},{6,17}}) for _,p in ipairs{{2,14},{22,18},{17,23},{5,22},{15,7}} do I.px(c,m,4,{{p[1],p[2]+1}}) end stripe({6,14},{18,12}) I.px(c,m,1,{{12,15},{13,15},{13,16}}) I.px(c,R.rust,3,{{8,13},{9,14}})
 else sheet({{4,12},{15,7},{21,13},{10,19}},4) sheet({{4,12},{10,19},{10,22},{4,15}},3) sheet({{10,19},{21,13},{21,16},{10,22}},2) c:path({{7,12},{15,9},{18,12},{10,17},{7,12}},R.teal,3) end
end)
