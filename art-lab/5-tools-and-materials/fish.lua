dofile("D:/Monkey Island/art-lab/5-tools-and-materials/items.lua")
local I=I
local function claw(c,ox,oy,s,a)
 local ca,sa=math.cos(a),math.sin(a)
 local function P(p) local q={} for _,v in ipairs(p) do q[#q+1]={ox+(v[1]*ca-v[2]*sa)*s, oy+(v[1]*sa+v[2]*ca)*s} end return q end
 -- one crab pincer: fat palm, two curved fingers with pale tips
 I.s(c,P{{-4,1},{-3,-3},{0,-6},{4,-6},{6,-3},{3,-3.6},{1,-2},{1,0},{5,1},{6,0},{4,4},{0,5},{-3,4}},R.head,{grain=0.08})
 I.px(c,R.bone,4,P{{5,-3.6},{4.4,-4.2},{5.4,.6}}) I.px(c,R.head,5,P{{-2,-2},{-1,-3}}) I.px(c,R.head,1,P{{1.5,0},{2.5,.3},{-2,3}})
end
I.item("red_claw",24,24,function(c,v)
 local pose={{11,15,1.45,0.2},{12,15,1.5,-0.5},{11,16,1.35,0.9},{13,14,1.4,-0.1},{11,14,1.3,0},{12,15,1.4,1.5}}
 local p=pose[v]
 if v==3 then I.t(c,{{3,22,1.6},{8,18,1.6}},R.head,{rings=2.4}) end
 if v==4 then I.t(c,{{4,21,1.5},{9,17,1.8}},R.bone) end
 claw(c,p[1],p[2],p[3],p[4])
 if v==5 then I.wrap(c,{6,19},{14,21},0,1,1.6,R.teal) c:path({{7,21},{5,23}},R.teal,4) end
 if v==2 then I.px(c,R.moss,3,{{8,19},{9,20}}) end
 if v==6 then I.px(c,R.iron,4,{{7,13},{8,12},{9,12}}) I.wrap(c,{9,17},{13,20},0,1,1.6,R.iron,{solid=true}) end
end)
local ROD={R.pale,R.wood,R.nut,R.wood,R.dead,R.iron}
local function rod(name,hook)
 I.item(name,24,24,function(c,v)
  local m=ROD[v]
  local tip
  if v==2 then I.t(c,{{3,22,1.6},{7,15,1.4},{12,12,1.2},{14,6,1},{19,3,0.8}},m,{grain=3}) I.t(c,{{12,12,0.9},{11,8,0.7}},m) tip={19,3}
  elseif v==3 then I.t(c,{{3,22,1.5},{19,3,0.9}},m,{grain=99}) for _,f in ipairs{.22,.46,.7,.9} do I.wrap(c,{3,22},{19,3},f,f+.03,1.9,R.straw,{solid=true}) end tip={19,3}
  elseif v==6 then I.t(c,{{3,22,1.3},{12,11,1},{18,4,0.8}},m,{grain=99}) c:cap(9,17,2.2,2.2,{ramp=R.iron,hollow=true}) I.wrap(c,{3,22},{6,19},0,1,1.7,R.black) tip={18,4}
  else I.t(c,{{3,22,(v==1) and 1.4 or 1.6},{19,3,0.8}},m,{grain=4}) tip={19,3} end
  if v==4 then I.t(c,{{2,23,2},{4,21,1.8}},R.bone) c:path({{18,2},{21,3},{20,5}},R.bone,4) I.wrap(c,{10,14},{13,11},0,1,1.5,R.bone) tip={20,4} end
  if v==5 then I.wrap(c,{4,21},{8,16},0,1,1.7,R.red) I.wrap(c,{11,13},{13,10},0,1,1.4,R.teal) c:leaf(17,5,2.4,5,1.5,R.bright) end
  if v==1 then I.wrap(c,{5,20},{9,15},0,1,1.5,R.leather) end
  local x=tip[1]+1
  c:path({tip,{x+1,8},{x,hook and 14 or 15}},R.cream,(v==6) and 2 or 4,true)
  if hook then claw(c,18,18,0.68,({2.9,2.6,3.2,2.9,2.7,3.1})[v]) I.px(c,R.straw,3,{{x,14}})
  else
   I.s(c,I.blob(x,13,1.8,2.2,v,8,0.05),({R.head,R.wood,R.nut,R.bone,R.teal,R.rust})[v],{}) I.px(c,R.cream,5,{{x-1,12}})
   c:path({{x,16},{x,18},{x-1,19},{x-2,18}},(v==4) and R.bone or R.iron,4)
   if v==5 then c:leaf(x,18,1.2,4,1.3,R.bright) end
  end
 end)
end
rod("fishing_rod",false) rod("hook_rod",true)
I.item("snips",24,24,function(c,v)
 local function stick(pts,m,o) I.t(c,pts,m,o or {grain=3}) end
 local function tie(a,b,m,h,o) I.wrap(c,a,b,0,1,h or 2,m,o) end
 if v==1 then stick({{3,21,1.6},{12,13,1.6}},R.pale) stick({{8,23,1.5},{11,13,1.5}},R.pale) claw(c,14,9,1.2,0.75) tie({9,15},{13,12},R.straw)
 elseif v==2 then -- two claws facing, on crossed branches
  stick({{4,22,1.4},{9,19,1.3},{15,11,1.3}},R.wood,{grain=2}) stick({{20,22,1.4},{15,19,1.3},{9,11,1.3}},R.wood,{grain=2})
  claw(c,7,8,0.85,-0.4) claw(c,17,8,0.85,1.5) tie({12,13},{12,17},R.rope,2.4)
 elseif v==3 then -- long bamboo handles, small claw
  stick({{2,20,1.3},{14,9,1.3}},R.nut,{grain=99}) stick({{6,23,1.3},{15,10,1.3}},R.nut,{grain=99})
  for _,q in ipairs{{{2,20},{14,9}},{{6,23},{15,10}}} do I.wrap(c,q[1],q[2],.3,.34,2,R.straw,{solid=true}) I.wrap(c,q[1],q[2],.65,.69,2,R.straw,{solid=true}) end
  claw(c,18,6,0.85,0.75) tie({14,11},{17,8},R.green,1.8)
 elseif v==4 then -- bone handles with knobbed ends
  stick({{4,17,1.7},{13,13,1.6}},R.bone) stick({{10,22,1.7},{13,13,1.6}},R.bone)
  for _,p in ipairs{{3,16},{3,19},{9,23},{12,23}} do stick({{p[1],p[2],1.6},{p[1]+.2,p[2],1.6}},R.bone,{}) end
  claw(c,15,9,1.15,0.4) tie({11,14},{15,11},R.leather)
 elseif v==5 then -- short stubby grip, huge claw
  stick({{4,21,2.6},{9,16,2.6}},R.cloth,{}) tie({3,22},{6,19},R.head,2.6) tie({7,18},{9,16},R.teal,2.6)
  claw(c,13,11,1.55,0.6) tie({8,17},{11,14},R.bright,2.4)
 else -- claw riveted to a strip of wreck metal, plate handle
  stick({{2,22,1.2},{9,17,1.3},{14,12,1.3}},R.iron,{grain=99}) I.s(c,{{8,22},{5,19},{13,11},{21,13},{20,15},{14,15}},R.iron,{grain=0.03})
  claw(c,14,8,1.2,0.5) I.px(c,R.cream,5,{{12,14},{9,18}}) I.px(c,R.iron,1,{{11,15},{8,20}}) I.px(c,R.rust,3,{{13,16},{7,19},{8,18}}) tie({3,21},{6,19},R.black,1.7)
 end
end)
I.item("rope_cutting",24,24,function(c,v)
 -- a cut length of vine to replant: knot, fresh pale cut end, young leaves
 local m=({R.olive,R.wood,R.nut,R.dead,R.olive,R.jungle})[v]
 local P={{{4,21},{10,15},{13,10},{19,5}},{{3,19},{9,20},{14,14},{13,8},{18,4}},{{4,22},{9,16},{15,11},{20,3}},{{4,20},{8,13},{15,15},{18,8}},{{5,22},{6,16},{11,11},{12,5},{17,4}},{{3,22},{12,18},{11,12},{20,9}}}
 local q={} for i,p in ipairs(P[v]) do q[i]={p[1],p[2],1.5} end
 I.t(c,q,m,{rings=(v==3) and 4 or 9,grain=3})
 local a=P[v][1] c:cap(a[1],a[2],1.8,1.6)
 local function leaf(i,ang,l) local p=P[v][i] c:leaf(p[1],p[2],ang,l,2.2,R.green) end
 local n=#P[v]
 leaf(n,-1.3,4) leaf(n,0.2,5) leaf(2,(v%2==0) and -2.6 or 0.6,5) leaf(3,(v<4) and -2.5 or 0.3,4)
 if v==1 then I.wrap(c,{8,17},{11,14},0,1,2,R.straw) elseif v==4 then I.wrap(c,{9,13},{13,15},0,1,2,R.cloth) I.px(c,R.bone,5,{{11,17},{11,18}})
 elseif v==5 then I.wrap(c,{5,19},{7,15},0,1,2,R.red) elseif v==6 then I.wrap(c,{9,19},{13,16},0,1,2,R.iron) c:path({{5,21},{3,23}},R.jungle,4) c:path({{6,22},{8,23}},R.jungle,3) end
end)
