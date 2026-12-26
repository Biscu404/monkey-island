dofile("D:/Monkey Island/art-lab/5-tools-and-materials/items.lua")
local I=I
local function skin(name,raw)
 I.item(name,24,24,function(c,v)
  local m=raw and R.hide or R.leather
  local function sh(p,b,g) I.s(c,p,m,{base=b or 3,grain=raw and (g or 0.22) or 0.03,seed=v}) end
  -- raw: hair side, ragged, pink flesh edge. leather: smooth, stitched, straight cut
  local function raw_(pts) if raw then for _,p in ipairs(pts) do I.px(c,R.meat,4,{p}) I.px(c,R.meat,3,{{p[1]+1,p[2]}}) end end end
  local function stitch(a,b) if not raw then for i=0,8,2 do I.px(c,R.straw,4,{{math.floor(a[1]+(b[1]-a[1])*i/8),math.floor(a[2]+(b[2]-a[2])*i/8)}}) end end end
  if v==1 then
   I.t(c,{{3,6,1},{4,22,1}},R.wood) I.t(c,{{21,6,1},{20,22,1}},R.wood) I.t(c,{{2,7,1},{22,7,1}},R.wood)
   sh(raw and {{6,9},{10,10},{14,9},{18,9},{16,13},{19,19},{15,18},{12,21},{9,18},{5,19},{8,13}} or {{6,9},{18,9},{17,19},{7,19}})
   for _,q in ipairs{{{4,7},{7,10}},{{20,7},{17,10}},{{4,20},{7,18}},{{20,20},{17,18}}} do c:path(q,R.straw,3) end stitch({8,11},{16,11}) stitch({8,17},{16,17}) raw_{{11,10},{15,19}}
  elseif v==2 then
   I.t(c,{{6,18,5},{17,11,5}},m,{grain=raw and 1.5 or 99}) c:cap(17,11,3.2,4.4,{ramp=raw and R.meat or R.hide}) I.wrap(c,{9,10},{14,21},0,1,1.2,R.straw)
   if raw then c:path({{3,20},{2,22}},m,4) c:path({{6,23},{8,23}},m,2) c:path({{9,11},{11,9}},m,4) end
  elseif v==3 then
   sh(raw and {{2,17},{4,13},{7,14},{11,10},{13,12},{20,10},{19,14},{22,15},{15,18},{11,17},{8,20}} or {{3,16},{13,9},{21,13},{11,20}},4)
   sh(raw and {{2,17},{8,20},{11,17},{15,18},{22,15},{21,19},{17,19},{14,23},{11,21},{8,23},{6,21},{3,22}} or {{3,16},{11,20},{21,13},{21,17},{11,23},{3,20}},2)
   stitch({6,16},{13,11}) stitch({13,11},{18,13}) raw_{{9,18},{13,17},{18,16}}
  elseif v==4 then
   I.t(c,{{1,8,1.4},{23,6,1.4}},R.wood)
   sh(raw and {{5,7},{19,6},{18,12},{21,16},{18,17},{19,22},{15,18},{13,21},{10,17},{6,21},{7,15},{3,13}} or {{5,7},{19,6},{19,20},{13,18},{6,21}})
   c:path({{5,7},{19,6}},m,5) c:path({{9,10},{10,17}},m,2) c:path({{15,9},{15,17}},m,2) stitch({7,17},{17,16}) raw_{{6,19},{17,20}}
  elseif v==5 then
   sh(raw and {{2,16},{5,14},{3,10},{8,11},{12,8},{15,12},{21,9},{19,15},{23,19},{17,18},{15,22},{11,19},{6,23},{7,18}} or {{3,14},{9,9},{14,12},{21,10},{20,17},{22,20},{13,19},{6,22},{5,18}},3,0.35)
   if raw then I.f(c,I.blob(12,15,3.5,2.5,8,8,0.3),R.meat,3) I.px(c,R.meat,5,{{11,14}}) raw_{{6,14},{18,16},{14,19}} c:path({{19,15},{23,13}},m,4) else c:path({{7,13},{12,16},{18,13}},m,2) c:path({{7,12},{12,15},{18,12}},m,4) end
  else
   sh(raw and {{4,11},{8,12},{12,9},{16,12},{20,11},{18,16},{21,21},{15,20},{12,22},{9,20},{3,21},{6,16}} or {{4,13},{16,8},{21,17},{9,22}},3)
   if raw then c:path({{12,11},{12,20}},m,2) else stitch({6,14},{16,10}) stitch({10,20},{19,16}) I.f(c,{{15,17},{21,17},{19,22},{13,22}},m,4) stitch({14,20},{19,20}) c:path({{8,11},{9,22}},R.straw,3) end
  end
 end)
end
skin("hide",true) skin("leather",false)
local function bone(c,a,b,r) I.t(c,{{a[1],a[2],r},{b[1],b[2],r}},R.bone,{grain=8})
 for _,e in ipairs{a,b} do local o=(e==a) and b or a local dx,dy=o[1]-e[1],o[2]-e[2] local n=math.sqrt(dx*dx+dy*dy) dx,dy=dx/n,dy/n
  I.t(c,{{e[1]-dy*r,e[2]+dx*r,r*1.15},{e[1]-dy*r+.1,e[2]+dx*r,r*1.15}},R.bone,{}) I.t(c,{{e[1]+dy*r,e[2]-dx*r,r*1.15},{e[1]+dy*r+.1,e[2]-dx*r,r*1.15}},R.bone,{}) end end
I.item("bone",24,24,function(c,v)
 if v==1 then bone(c,{5,19},{18,7},1.8) I.px(c,R.bone,2,{{11,14},{12,13}})
 elseif v==2 then bone(c,{5,18},{19,11},1.5) bone(c,{8,9},{17,20},1.5) I.wrap(c,{11,11},{14,18},0,1,1.6,R.straw)
 elseif v==3 then for i=0,2 do I.t(c,{{4,11+i*4,1.6},{11,8+i*4,1.4},{19,10+i*4,1.3},{21,14+i*3,0.6}},R.bone) end I.t(c,{{5,9,2},{5,21,1.8}},R.bone)
 elseif v==4 then bone(c,{5,14},{19,9},1.7) I.t(c,{{2,19,1.3},{22,14,1.3}},R.wood) I.wrap(c,{11,9},{13,18},0,1,1,R.straw)
 elseif v==5 then bone(c,{6,19},{17,8},2.3) I.f(c,I.blob(10,16,2.5,2,4,7,.3),R.meat,3) I.f(c,I.blob(16,10,2,2,9,7,.3),R.meat,2) I.px(c,R.meat,4,{{9,15},{15,9}})
 else I.t(c,{{4,20,2},{16,10,1.7}},R.bone) c:cap(16,10,1.6,2,{ramp=R.bone,hollow=true}) I.t(c,{{8,22,1.2},{21,15,0.5}},R.bone) I.t(c,{{3,23,2.2},{4,21,2.2}},R.bone) end
end)
I.item("tusk",24,24,function(c,v)
 local function tusk(p,m) I.t(c,p,m or R.bone,{grain=9}) end
 if v==1 then tusk{{3,17,2.8},{8,19,2.6},{14,17,2.1},{19,12,1.3},{21,5,0.5}}
 elseif v==2 then tusk{{4,20,2.2},{6,13,2},{10,8,1.5},{17,6,0.5}} tusk{{9,22,2.2},{16,21,2},{20,16,1.4},{21,10,0.5}} I.wrap(c,{5,17},{13,22},0,1,1.3,R.rope)
 elseif v==3 then tusk{{3,13,3},{10,19,2.6},{18,18,1.6},{22,11,0.5}} I.f(c,I.blob(3,12,2.5,2,3,8,.3),R.meat,3) c:crack({{8,18},{16,19}},-1)
 elseif v==4 then I.t(c,{{2,8,1.3},{22,7,1.3}},R.wood) c:path({{9,8},{10,11}},R.straw,3) tusk{{10,11,2.6},{9,16,2.3},{11,20,1.6},{17,21,0.5}}
 elseif v==5 then tusk{{4,19,3.4},{9,19,2.8},{14,14,2},{15,8,1.2},{13,4,0.5}} I.f(c,I.blob(4,20,3,2.8,6,8,.25),R.meat,3) I.px(c,R.meat,5,{{3,19}}) I.px(c,R.mud,3,{{10,21},{11,20}})
 else tusk{{4,20,2.6},{10,18,2.2},{16,12,1.5},{20,4,0.4}} c:cap(4,20,2.2,2.6,{ramp=R.bone}) c:path({{7,17},{9,22}},R.teal,3) c:path({{8,17},{10,21}},R.teal,4) c:path({{12,14},{14,17}},R.dead,2) end
end)
I.item("fat",24,24,function(c,v)
 local m=R.fat
 local function lump(p,b) I.s(c,p,m,{base=b or 3,grain=0.06}) end
 local function streak(a,b) c:path({a,b},R.meat,4) end
 if v==1 then lump({{2,17},{5,13},{12,11},{19,13},{22,18},{17,20},{11,19},{6,21}},4) streak({7,16},{13,14}) streak({13,17},{18,16}) for _,p in ipairs{{2,17},{22,18},{6,21}} do I.px(c,R.meat,3,{p}) end
 elseif v==2 then I.t(c,{{6,18,4.6},{17,12,4.6}},m,{}) c:cap(17,12,3,4,{ramp=m}) c:path({{16,11},{18,12},{17,14},{16,13}},R.meat,4) I.wrap(c,{9,10},{13,21},0,1,1,R.straw) I.wrap(c,{13,8},{17,19},0,1,.6,R.straw)
 elseif v==3 then lump({{3,17},{9,11},{21,13},{15,18}},4) lump({{3,17},{15,18},{15,22},{11,20},{8,23},{6,20},{3,21}},3) lump({{15,18},{21,13},{20,18},{15,22}},2) streak({5,19},{14,20}) streak({9,14},{15,15})
 elseif v==4 then I.t(c,{{1,7,1.3},{23,5,1.3}},R.wood) lump({{6,6},{11,6},{11,13},{13,17},{10,21},{6,18},{8,13}}) lump({{13,5},{18,5},{17,11},{19,16},{15,19},{13,14}}) streak({8,9},{9,19}) streak({15,8},{16,17})
 elseif v==5 then lump(I.blob(11,15,7,6,4,11,0.3)) lump(I.blob(17,18,4.5,3.5,9,9,0.3)) streak({7,13},{12,19}) streak({8,12},{13,18}) I.px(c,R.meat,2,{{5,19},{6,20},{20,20}}) I.px(c,m,5,{{9,11},{10,11},{9,12}})
 else lump({{4,13},{10,10},{14,13},{8,16}},4) lump({{4,13},{8,16},{8,21},{4,18}},3) lump({{8,16},{14,13},{14,18},{8,21}},2) lump({{12,17},{17,14},{21,17},{16,20}},4) lump({{12,17},{16,20},{16,23},{12,20}},3) lump({{16,20},{21,17},{21,20},{16,23}},2) streak({9,19},{13,16}) end
end)
