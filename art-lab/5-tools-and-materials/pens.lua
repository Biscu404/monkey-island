dofile("D:/Monkey Island/art-lab/5-tools-and-materials/items.lua")
local I=I
-- feather shapes: slim, hand-cut, ragged, curved, down, decorated
local function feather(c,v,rm,a,b,w)
 local bend=({0.3,0.8,0.5,4,0.6,0.3})[v]
 w=({2.8,3.2,4.4,3,4,2.8})[v]*(w or 1)
 local dx,dy=b[1]-a[1],b[2]-a[2] local len=math.sqrt(dx*dx+dy*dy) local ux,uy=dx/len,dy/len
 local function spine(t) local k=math.sin(math.pi*t)*bend+((v==4) and t*t*3 or 0) return a[1]+dx*t-uy*(-k), a[2]+dy*t+ux*(-k) end
 local L_,R_={},{}
 for i=0,10 do local t=i/10
  local x,y=spine(0.2+0.8*t)
  local wd=w*math.sin(math.pi*math.min(.96,t*0.85+0.1))
  if v==3 and (i==3 or i==7) then wd=wd*0.35 end
  if v==2 and i%3==0 then wd=wd*0.7 end
  L_[#L_+1]={x+uy*wd,y-ux*wd} table.insert(R_,1,{x-uy*wd*0.8,y+ux*wd*0.8})
 end
 local poly={} for _,p in ipairs(L_) do poly[#poly+1]=p end for _,p in ipairs(R_) do poly[#poly+1]=p end
 I.f(c,poly,rm,3)
 for i=1,#L_ do local x,y=spine(0.2+0.8*(i-1)/10) local p=L_[i] c:path({{x,y},{p[1]-ux*1.5,p[2]-uy*1.5}},rm,(i%2==0) and 4 or 3)
  local q=R_[#R_+1-i] c:path({{x,y},{q[1]-ux*1.5,q[2]-uy*1.5}},rm,(i%2==0) and 2 or 3) end
 local pts={} for i=0,8 do local x,y=spine(i/8*0.93) pts[#pts+1]={x,y} end
 c:path(pts,(rm==R.cream) and R.dead or R.bone,4)
 if v==6 then local x,y=spine(0.22) I.wrap(c,{x-ux,y-uy},{x+ux*1.5,y+uy*1.5},0,1,1.6,R.bright,{solid=true}) c:path({{x,y},{x+2,y+3},{x+2,y+5}},R.straw,3) I.px(c,R.bone,5,{{math.floor(x+2),math.floor(y+5)}}) end
end
for _,f in ipairs{{"feather_white",R.cream},{"feather_red",R.red},{"feather_blue",R.blue}} do
 I.item(f[1],24,24,function(c,v) if v==5 then feather(c,v,f[2],{6,21},{18,6}) else feather(c,v,f[2],{3,22},{21,3}) end end)
end
local GR={R.wood,R.dead,R.pale,R.wood,R.dead,R.pale}
local function pen(name,tipm)
 I.item(name,24,24,function(c,v)
  local a,b={5,20},{16,8}
  if v==5 then a,b={7,19},{15,11} end
  local r=({1.2,1.6,1.3,1.4,2.2,1.3})[v]
  if v==2 then I.t(c,{{a[1],a[2],r},{10,16,r+.4},{b[1],b[2],r}},GR[v],{grain=2}) I.t(c,{{10,15,.9},{8,11,.7}},GR[v])
  else I.t(c,{{a[1],a[2],r},{b[1],b[2],r}},GR[v],{grain=(v==1) and 99 or 3}) end
  -- cut shoulder and nib
  local P=I.frame(b,{b[1]+11,b[2]-12})
  I.s(c,P{{-.5,-r-.2},{2,-r},{6,0},{2,r},{-.5,r+.2}},tipm,{grain=0.08})
  I.px(c,tipm,5,P{{2,-.6}}) I.px(c,tipm,1,P{{5,0}})
  if v==3 then c:leaf(a[1]+1,a[2]-2,-2.7,7,2.4,R.cream) c:leaf(a[1]+1,a[2]-1,0.4,6,2,R.red) I.wrap(c,{6,19},{8,17},0,1,1.8,R.rope) end
  if v==4 then I.wrap(c,{8,17},{13,11},0,1,1.8,R.teal) c:leaf(a[1],a[2],2.0,6,1.8,R.blue) end
  if v==5 then c:leaf(a[1],a[2],1.9,5,2.6,R.cream) I.wrap(c,{7,19},{9,17},0,1,2.6,R.leather) end
  if v==6 then I.wrap(c,{7,18},{10,14},0,1,1.7,R.bright) c:path({{7,19},{9,21},{12,21},{13,23}},R.straw,3) I.px(c,R.bone,5,{{12,21},{13,22}}) I.px(c,R.teal,4,{{9,21}}) end
  if v==1 then I.wrap(c,{13,11},{15,9},0,1,1.3,R.iron,{solid=true}) end
  if name=="pen_red" then I.px(c,R.red,3,{{21,5},{21,6},{20,6}}) end
 end)
end
pen("pen",R.bone) pen("pen_charcoal",R.char) pen("pen_red",R.red)
I.item("pen_quill",24,24,function(c,v)
 feather(c,v,R.cream,{4,21},{20,3},0.95)
 c:path({{3,22},{7,17}},R.pale,(v==2) and 3 or 4) c:path({{4,22},{7,18}},R.pale,3)
 I.px(c,R.char,1,{{2,22},{2,23},{3,22},{3,23}}) I.px(c,R.char,3,{{4,21}})
 if v==4 then I.wrap(c,{5,19},{8,16},0,1,1.5,R.leather) end
end)
I.item("head_band",24,24,function(c,v)
 local m=({R.leather,R.dead,R.head,R.teal,R.nut,R.cream})[v]
 local function back() local pts={{3,17},{6,14},{12,13},{18,14},{21,17}} c:path(pts,m,2) c:path({{4,17},{7,15},{12,14},{17,15},{20,17}},m,1) end
 local function front(th) local top={{3,16},{6,19},{12,20},{18,19},{21,16}} local p={} for _,q in ipairs(top) do p[#p+1]={q[1],q[2]} end for i=#top,1,-1 do p[#p+1]={top[i][1],top[i][2]+th} end I.s(c,p,m,{grain=(v==2 or v==5) and 0.3 or 0.08}) end
 back()
 local function fz(a,b,rm) feather(c,v,rm,a,b,0.6) end
 if v==1 then fz({11,19},{14,2},R.cream) front(3)
 elseif v==2 then fz({9,19},{5,4},R.cream) front(3) c:path({{5,20},{19,20}},R.straw,3) c:path({{19,20},{22,23}},m,3)
 elseif v==3 then fz({10,20},{4,2},R.red) fz({12,20},{14,1},R.cream) fz({14,20},{22,4},R.blue) front(3)
 elseif v==4 then fz({7,19},{20,6},R.blue) front(4) c:path({{4,19},{8,21},{12,23},{16,21},{20,19}},R.bone,4) c:path({{3,20},{2,23}},m,3)
 elseif v==5 then fz({8,19},{6,9},R.cream) fz({13,20},{15,10},R.red) front(4)
 else fz({12,19},{19,3},R.red) front(3) for x=5,19,3 do I.px(c,R.bone,5,{{x,(x<7 or x>17) and 20 or 21}}) end c:path({{4,20},{3,23}},R.straw,3) I.px(c,R.teal,4,{{3,23}}) end
end)
