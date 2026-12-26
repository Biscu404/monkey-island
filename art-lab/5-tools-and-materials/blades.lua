dofile("D:/Monkey Island/art-lab/5-tools-and-materials/items.lua")
local I=I
-- point in local frame: u forward from base, w sideways
local PT={ -- leaf, jagged, long narrow, bone+flint, metal shard, barbed
 {{0,-1.2},{2.5,-3},{6,-2.4},{10,0},{6,2.4},{2.5,3},{0,1.2}},
 {{0,-1},{1,-3},{2.5,-1.6},{4,-3.4},{5,-1.4},{7,-2.4},{10,.3},{6.5,1.4},{6,3},{4,1.6},{2.5,3.4},{1,1.4},{0,1}},
 {{0,-1},{3,-2},{12,-.2},{12,.3},{3,1.8},{0,1}},
 {{0,-1.6},{3,-2.6},{9,-.5},{10,.6},{5,2.2},{0,1.6}},
 {{-.5,-1.5},{4,-2.8},{11,-2.2},{7,0},{8,1},{3,3},{0,1.5}},
 {{0,-1},{5,-1.2},{4.5,-1.4},{2.5,-3.6},{9,-1},{11,0},{9,1},{2.5,3.6},{4.5,1.4},{5,1.2},{0,1}}}
local MAT={R.flint,R.flint,R.flint,R.flint,R.iron,R.bone}
local function point(c,v,base,to,s)
 local P=I.frame(base,to) local q={}
 for _,p in ipairs(PT[v]) do q[#q+1]={p[1]*s,p[2]*s} end
 local m=MAT[v]
 I.s(c,P(q),m,{grain=0.04,seed=v,base=(m==R.flint) and 3 or 3})
 c:path(P{{1*s,0},{(v==3 and 10 or 8)*s,0}},m,(v==6) and 2 or 4)
 I.px(c,(m==R.flint) and R.cream or m,5,P{{6.5*s,-1.2*s}})
 if v==5 then I.px(c,R.rust,3,P{{2*s,1.5*s},{3*s,1.6*s}}) end
 if v==4 then c:path(P{{0,1},{5*s,1.6*s}},R.bone,4) c:path(P{{0,0},{4*s,.6*s}},R.bone,3) end
end
local GRIP={R.wood,R.dead,R.wood,R.bone,R.wood,R.wood}
I.item("flint_knife",24,24,function(c,v)
 local a,b={4,21},{10,15}
 I.t(c,{{a[1],a[2],(v==3) and 1.4 or 1.9},{b[1],b[2],(v==3) and 1.3 or 1.6}},GRIP[v],{grain=(v==5) and 99 or 3})
 if v==4 then I.px(c,R.bone,5,{{3,20},{3,23},{5,23}},false) I.px(c,R.bone,2,{{5,21},{7,19}}) end
 point(c,v,{10.5,14},{20,5},(v==3) and 1.05 or 1.15)
 local wr=({R.green,R.straw,R.leather,R.leather,R.leather,R.rope})[v]
 if v==5 then I.wrap(c,a,b,0,0.9,1.8,R.cloth) I.px(c,R.red,3,{{7,18},{8,18}})
 else I.wrap(c,{8,17},{12,13},0,1,(v==3) and 1.6 or 2,wr) end
 if v==2 then I.px(c,R.straw,3,{{7,20},{7,21}}) end
 if v==6 then I.wrap(c,a,b,0,0.3,1.8,R.rope) c:path({{4,22},{6,23},{9,22}},R.rope,4) end
end)
local function spear(name,w,h,butt,neck,tip,s,r)
 I.item(name,w,h,function(c,v)
  local pipe=(v==5)
  local sh=({R.wood,R.dead,R.dead,R.pale,R.iron,R.wood})[v]
  if v==2 then local mx,my=(butt[1]+neck[1])/2,(butt[2]+neck[2])/2
   I.t(c,{{butt[1],butt[2],r},{mx+.8,my+.8,r+.3},{neck[1],neck[2],r}},sh,{grain=2})
  else I.t(c,{{butt[1],butt[2],r},{neck[1],neck[2],pipe and r or r*0.9}},sh,{grain=pipe and 99 or 4}) end
  local dx,dy=tip[1]-neck[1],tip[2]-neck[2]
  point(c,v,neck,tip,s*((v==3) and 1 or 1))
  local d=math.sqrt(dx*dx+dy*dy)
  local a={neck[1]-dx/d*3*s,neck[2]-dy/d*3*s} local b={neck[1]+dx/d*s,neck[2]+dy/d*s}
  local wr=({R.green,R.leather,R.straw,R.leather,R.cloth,R.rope})[v]
  I.wrap(c,a,b,0,1,r+((v==3) and 0.3 or 0.8),wr)
  if v==1 then c:leaf(a[1],a[2],2.5,5*s,1.6,R.green) end
  if v==2 then c:path({a,{a[1]+2,a[2]+4}},R.straw,3) c:leaf(a[1]+1,a[2]+1,0.8,4*s,1.4,R.straw) end
  if v==4 then I.px(c,R.cream,5,{{math.floor(a[1]+2),math.floor(a[2]+4)}}) c:path({a,{a[1]+1,a[2]+4*s}},R.leather,3) c:leaf(a[1]+1,a[2]+3*s,1.5,4*s,1.6,R.bone) end
  if v==5 then c:path({{butt[1]+1,butt[2]-3},{butt[1]+4,butt[2]-6}},R.leather,4) c:leaf(a[1],a[2],2.2,5*s,1.5,R.red) end
  if v==6 then I.wrap(c,butt,neck,0.3,0.45,r+0.6,R.rope) c:path({a,{a[1]+1,a[2]+3},{a[1]-1,a[2]+7*s}},R.rope,3) end
 end)
end
spear("flint_spear",24,24,{2.5,22},{13,11},{21,3},1.0,1.1)
spear("flint_spear_held",42,42,{3,39},{30,12},{41,1},1.15,1.3)
I.item("digging_stick",24,24,function(c,v)
 -- blunt wedge ends and grips: a farm tool, not a weapon
 local a,b={5,19},{18,5}
 local function scoop(p,m) I.s(c,p,m,{grain=0.15}) for _,q in ipairs{{3,21},{4,22},{6,23},{2,19},{9,22},{8,23},{3,23}} do I.px(c,R.mud,(q[1]%2==0) and 3 or 4,{q},true) end end
 if v==1 then I.t(c,{{6,18,1.5},{19,4,1.7}},R.wood,{grain=4}) scoop({{8,14},{11,17},{8,22},{3,22},{2,18}},R.dead) c:path({{8,17},{4,21}},R.dead,5)
 elseif v==2 then I.t(c,{{5,20,1.6},{10,13,1.8},{14,11,1.5},{19,4,1.4}},R.dead,{grain=2}) I.t(c,{{19,4,1.4},{14,2,1.3}},R.dead) scoop({{6,17},{9,19},{6,23},{3,21}},R.wood)
 elseif v==3 then I.t(c,{{5,19,1.6},{19,5,1.6}},R.nut,{grain=99}) for _,f in ipairs{.33,.66} do I.wrap(c,a,b,f,f+.04,2.3,R.nut,{solid=true}) end I.t(c,{{16,3,1.3},{22,8,1.3}},R.nut) scoop({{5,16},{9,19},{7,23},{4,21},{2,23},{2,18}},R.nut)
 elseif v==4 then I.t(c,{{8,16,1.5},{19,5,1.5}},R.wood,{grain=4}) scoop({{6,13},{11,17},{10,20},{5,23},{2,21},{2,17}},R.bone) I.wrap(c,{7,17},{11,13},0,1,2,R.leather) I.px(c,R.bone,5,{{4,18},{3,19}}) I.t(c,{{17,3,1.2},{21,7,1.2}},R.bone)
 elseif v==5 then I.t(c,{{8,16,1.4},{19,5,1.6}},R.wood,{grain=4}) scoop({{5,13},{11,14},{12,19},{8,23},{3,21},{1,17}},R.iron) c:path({{6,19},{10,15}},R.iron,5) I.px(c,R.rust,3,{{5,20},{6,21},{10,18}}) I.wrap(c,{15,9},{20,4},0,1,2,R.cloth)
 else I.t(c,{{6,18,1.5},{19,5,1.5}},R.pale,{grain=4}) I.t(c,{{3,15,1.3},{10,22,1.3}},R.wood) scoop({{4,17},{8,20},{6,23},{2,23},{2,20}},R.wood) I.t(c,{{15,3,1.2},{21,9,1.2}},R.wood) I.wrap(c,{8,16},{11,13},0,1,1.8,R.rope) end
end)
