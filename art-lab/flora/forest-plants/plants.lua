local B=dofile("brush.lua")
local M={"1f3d28","2f5530","447238","648c48","8aab58","b4cc74"}      -- moss / leaf
local G={"142a26","1d3a30","28503c","386848","4c8058","689a62","8ab270"} -- cool leaf
local W={"2b2219","392c20","403226","544230","66523c","806a4c","9a8260"} -- bark
local N={"16302f","1f4542","2a574e","37685a","487a66","5c8c72","7aa88a"} -- pine
local C={"8a8248","a89c5a","c2b470","d6ca8c"}
local P={"8a623c","b48854","cda86c","e6cc90"}

---------------------------------------------------------------- A mossy stump
-- a moss cushion: small lit clumps, each placed by hand
local mo={o=M[6],l=M[5],m=M[4],d=M[3],k=M[2],K=M[1]}
local c1={".ol..","olmmd","lmmdk",".dkk."} local c2={".ll.","olmd",".dk."} local c3={"olm","mdk"} local c4={".oll..","olmmd.","lmmmdk",".mddk.","..kK.."}
local function moss(list) for _,q in ipairs(list) do B.grid(q[1],q[2],mo,q[3]) end end
B.new(52,42)
B.layer("shadow") B.shadow(26,36,25,4)
B.layer("back wall")
B.poly(W[3],{12,17,12,10,14,7,17,9,20,6,23,8,25,5,28,4,30,7,33,8,36,6,38,10,38,17})
B.line(W[4],{13,10,15,8,18,10,20,7}) B.line(W[4],{25,6,28,5,30,8}) B.line(W[4],{34,8,36,7})
B.poly("171210",{14,17,17,13,24,11,32,12,36,16,32,20,24,21,17,20})
B.line(W[2],{18,11,18,14}) B.line(W[2],{22,9,23,12}) B.line(W[2],{28,7,28,12}) B.line(W[2],{33,10,33,14})
B.layer("trunk")
B.poly(W[4],{12,14,15,18,20,20,25,21,31,20,36,17,38,14,38,24,40,29,46,34,43,36,38,34,35,34,32,38,27,38,24,35,21,37,17,38,15,35,9,38,4,37,6,34,10,30,12,24})
B.poly(W[5],{12,15,14,18,18,20,17,27,15,32,8,37,5,37,7,34,11,30,13,24})
B.poly(W[3],{33,19,38,15,38,24,40,29,45,34,42,35,37,32,34,27})
B.poly(W[3],{25,30,27,29,30,33,30,38,28,38})
B.line(W[6],{13,18,13,24,11,29,8,34}) B.px(W[6],{14,20,14,22,12,27,10,33,6,36,15,23})
B.on(W[4],{17,20,17,22,18,23,17,24,16,26,17,28,16,30,15,32,18,21,14,33,12,35})
B.on(W[3],{32,20,32,22,31,23,32,24,32,26,33,29,34,30,31,25})
B.line(W[2],{21,22,20,27,21,31,18,36}) B.line(W[2],{28,23,29,28,27,32}) B.line(W[2],{35,20,34,25,37,31}) B.line(W[2],{24,31,24,35})
B.px(W[6],{22,24,22,25,22,26,30,25,30,26,20,34,29,34})
B.px(W[2],{5,37,9,38,17,38,21,37,31,38,42,36,44,35,38,34})
B.line(W[7],{13,16,16,19,20,21}) B.line(W[6],{21,21,25,22,31,21,36,18})
B.layer("moss")
moss{{12,6,c1},{10,9,c4},{13,12,c2},{10,14,c4},{12,18,c4},{11,21,c1},{12,25,c3},{15,17,c4},{19,19,c4},{16,22,c1},{20,23,c2},{24,20,c1},{17,26,c3},{28,20,c3},{35,13,c2},{35,16,c1},{37,20,c3},{25,3,c3},{6,32,c1},{10,30,c3},{4,35,c3},{39,30,c1}}
B.layer("shelf mushrooms")
local mk={a=C[1],b=C[2],c=C[3],d=C[4],k=W[1]}
B.grid(29,22,mk,{"..cddc.",".cddccb","bccbbba",".kkkkk."})
B.grid(32,27,mk,{".cddc","ccbba",".kkk."})
B.grid(26,28,mk,{".dc","cba",".k."})
B.layer("sprout")
B.bend(24,15,24,7,27,1,{M[3],M[4],M[5]}) B.bend(23,15,21,9,16,4,{M[3],M[4]}) B.px(M[4],{25,2,28,3,24,5,26,5,28,1,23,8,26,8,17,3,19,4,17,6,20,6,19,8,21,9}) B.px(M[6],{27,0,26,3,16,3,18,5}) B.px(M[2],{25,6,22,10})
B.save("stump_large")

B.new(38,28)
B.layer("shadow") B.shadow(18,24,16,2)
B.layer("wood")
B.poly(W[3],{8,12,8,8,11,9,14,6,17,8,21,7,24,9,27,6,28,12})
B.line(W[4],{8,9,11,10,14,7,17,9})
B.poly("171210",{10,13,14,10,21,10,26,12,23,15,16,16})
B.poly(W[4],{8,11,11,15,17,16,24,15,28,11,28,18,31,23,34,25,29,26,25,24,22,26,18,24,14,26,11,24,5,26,3,24,7,20})
B.poly(W[5],{8,12,11,15,12,20,9,24,4,25,7,20}) B.poly(W[3],{25,15,28,12,28,18,31,23,32,25,28,24,25,20})
B.on(W[4],{12,17,12,19,11,20,11,22,10,23}) B.on(W[3],{24,17,24,19,25,21,25,23})
B.line(W[2],{15,18,14,22,14,25}) B.line(W[2],{21,17,22,21,21,25}) B.line(W[6],{8,14,8,18,5,23}) B.px(W[6],{17,20,17,21,23,19})
B.px(W[2],{34,25,29,26,22,26,14,26,5,26})
B.layer("moss")
moss{{25,7,c1},{25,10,c4},{21,12,c4},{17,14,c1},{20,16,c1},{25,15,c1},{23,19,c3},{17,18,c3},{4,20,c1},{7,8,c3},{30,22,c3}}
B.layer("shelf mushrooms")
B.grid(9,17,mk,{".cddc.","bccbba",".kkkk."}) B.grid(12,21,mk,{"cdc","bba",".k."})
B.save("stump_small")

---------------------------------------------------------------- B big fern
-- one frond: a bent stem, side leaflets hung off it by hand-set lengths, gaps between
local function frond(x0,y0,cx,cy,x1,y1,len,cs,stem)
  local L=math.sqrt((x1-cx)^2+(y1-cy)^2)+math.sqrt((cx-x0)^2+(cy-y0)^2)
  local n=math.floor(L/2)
  local dir=(x1>=x0) and 1 or -1
  for i=math.floor(n*.22),n-1 do local t=i/n
    local x,y=B.at(x0,y0,cx,cy,x1,y1,t); local xa,ya=B.at(x0,y0,cx,cy,x1,y1,math.min(1,t+.04))
    local dx,dy=xa-x,ya-y; local d=math.sqrt(dx*dx+dy*dy)+1e-6; dx,dy=dx/d,dy/d
    local s=len*math.sin(math.pi*(0.18+0.80*t))^0.8
    -- both sides sweep forward to the tip
    for side=-1,1,2 do local nx,ny=-dy*side,dx*side
      local up=(ny<0)
      local l=s*(up and .85 or 1)
      local ex,ey=x+nx*l+dx*l*.55,y+ny*l+dy*l*.55+(up and 0 or .4)
      local m=math.ceil(l)
      for k=1,m do local q=k/m
        B.p(x+(ex-x)*q,y+(ey-y)*q, up and (q>.55 and cs[4] or cs[3]) or (q>.6 and cs[1] or cs[2])) end
    end
  end
  B.bend(x0,y0,cx,cy,x1,y1,{stem[1],stem[1],stem[2],stem[2],stem[3]})
end
local back={G[2],G[3],G[4],G[5]}
local mid={M[1],M[2],M[3],M[4]}
local front={M[2],M[3],M[4],M[5]}
B.new(62,46)
B.layer("shadow") B.shadow(31,41,18,2)
B.layer("back fronds")
frond(30,38,27,18,21,3,5,back,{G[3],G[4],G[5]})
frond(32,38,36,17,43,5,5,back,{G[3],G[4],G[5]})
frond(31,38,31,16,33,1,4.5,back,{G[3],G[5],G[5]})
B.layer("side fronds")
frond(29,39,20,15,4,17,5.5,mid,{M[2],M[4],M[4]})
frond(33,39,42,16,58,20,5.5,mid,{M[2],M[4],M[4]})
B.layer("front fronds")
frond(29,40,19,24,5,32,5,front,{M[3],M[5],M[6]})
frond(33,40,43,25,56,34,5,front,{M[3],M[5],M[6]})
frond(31,40,26,26,19,14,4.5,front,{M[3],M[5],M[6]})
frond(32,40,37,25,42,16,4,front,{M[3],M[5],M[6]})
B.layer("curled young frond + foot")
B.line(M[4],{31,38,32,30,31,25}) B.grid(29,21,{a=M[6],b=M[5],c=M[3]},{".aab","ab.b","b..c",".bc."})
B.poly(W[3],{27,39,30,36,34,36,36,39,33,41,29,41}) B.px(W[5],{28,39,30,37,32,38}) B.px(W[2],{29,41,31,41,33,41,35,40}) B.px(M[3],{30,39,34,38,33,37})
B.save("fern_large")

B.new(40,28)
B.layer("shadow") B.shadow(20,24,11,2)
B.layer("back fronds")
frond(19,22,17,10,12,2,4,back,{G[3],G[4],G[5]}) frond(21,22,24,10,29,3,4,back,{G[3],G[4],G[5]})
B.layer("front fronds")
frond(19,23,12,9,3,14,4.2,mid,{M[2],M[4],M[4]}) frond(21,23,29,11,37,16,4,front,{M[3],M[5],M[6]})
frond(20,23,18,13,20,5,3.5,front,{M[3],M[5],M[6]})
B.poly(W[3],{17,23,19,21,22,21,23,23,20,24}) B.px(W[5],{18,23,20,22})
B.save("fern_small")

---------------------------------------------------------------- C elephant ear
local FL={"..lll...mm...",".lLLLl.mmmm..","lLLLLlvmmmmd.","lLLvLLvmmdmmd","lLLLvLvmdmmmd","lLvLLvvvmmdmd","lLLvLLvmmdmdk",".lLLvLvmdmmdk",".lLLLvvvmmdk.",".lLLLLvmmmdk.","..lLLLvmmdk..","..llLLvmmdk..","...llLvmdk...","....llvdk....",".....lvk.....","......k......"}
local SD={"......llll...","....lLLLLLl..","...lLLLLLvmm.","..lLLLvLvmmmd",".lLLLLvvmmmmd",".lLvLLvmmdmmd","lLLLvvmmdmmd.","lLLLvmmmmmdd.","lLvLvmmdmdk..","lLLvmmmmdk...",".lLvmmddk....",".lvmmdk......","lvddk........","vk..........."}
local SM={"..ll.mm..",".lLLvmmd.","lLLLvmmmd","lLvLvmdmd","lLLvvvmdk",".lLLvmmdk",".lLLvmdk.","..lLvdk..","...lvk...","....k...."}
local lit={l=M[6],L=M[5],v=M[6],m=M[4],d=M[3],k=M[2]}
local nor={l=M[5],L=M[4],v=M[5],m=M[3],d=M[2],k=M[1]}
local dim={l=M[4],L=M[3],v=M[4],m=M[2],d=M[1],k=M[1]}
local rdim={l=M[2],L=M[3],v=M[5],m=M[4],d=M[4],k=M[5]}
local st={M[2],M[3],M[4]}
B.new(56,52)
B.layer("shadow") B.shadow(28,47,19,3)
B.layer("back leaves")
B.bend(27,47,24,26,19,8,st) B.bend(29,47,32,26,40,7,st)
B.grid(11,9,dim,SD) B.grid(36,5,dim,B.flip(SD)) 
B.bend(28,47,31,30,26,5,{M[3],M[4],M[5]}) B.grid(20,1,nor,FL)
B.layer("side leaves")
B.bend(27,47,18,28,9,20,{M[3],M[4],M[5]}) B.bend(29,47,38,28,47,19,{M[3],M[4],M[5]})
B.grid(1,19,nor,SD) B.grid(42,18,rdim,B.flip(SD))
B.layer("front leaves")
B.bend(27,47,22,34,19,25,{M[3],M[4],M[5]}) B.bend(29,47,33,36,35,26,{M[3],M[4],M[5]})
B.grid(13,24,lit,FL) B.grid(30,25,nor,FL)
B.layer("foot") B.px(M[2],{25,47,26,48,28,48,30,48,31,47}) B.px(M[4],{26,46,27,47,29,46,30,47}) B.px(W[4],{24,48,27,49,29,49,32,48})
B.save("ear_large")
B.new(36,34)
B.layer("shadow") B.shadow(18,30,12,2)
B.layer("back leaf") B.bend(18,30,20,16,23,6,st) B.grid(19,4,dim,B.flip(SD))
B.bend(18,30,14,14,10,5,{M[3],M[4],M[5]}) B.grid(4,3,nor,FL)
B.layer("front leaves") B.bend(17,30,10,22,6,17,{M[3],M[4],M[5]}) B.bend(19,30,23,22,26,17,{M[3],M[4],M[5]})
B.grid(1,16,lit,SM) B.grid(22,16,nor,SM) B.px(W[4],{16,31,20,31}) B.px(M[2],{17,31,18,31,19,31})
B.save("ear_small")

---------------------------------------------------------------- D snapped pine
local wood={a=P[4],b=P[3],c=P[2],d=P[1]}
B.new(48,58)
B.layer("shadow") B.shadow(23,53,20,3)
B.layer("trunk")
B.poly(W[4],{15,22,31,20,31,40,33,46,37,52,33,53,29,51,27,55,22,55,20,52,14,54,10,53,13,47,15,40})
B.poly(W[5],{15,22,20,22,20,44,17,50,13,53,11,53,14,46,15,40}) B.poly(W[3],{28,21,31,20,31,40,33,46,37,52,33,52,29,48})
B.line(W[6],{16,23,16,40,14,47,12,51}) B.line(W[6],{18,26,18,33})
B.on(W[4],{20,24,19,25,20,26,19,29,20,30,20,34,19,37,20,38,18,43,19,46,17,48,16,51}) B.on(W[3],{27,22,27,24,28,25,27,28,27,30,26,33,27,34,27,38,28,41,27,44,28,46})
-- bark plates: short broken cracks, never one straight rule
B.line(W[2],{15,28,18,29,21,28}) B.line(W[2],{22,33,25,34,28,33}) B.line(W[2],{16,37,19,38,22,37}) B.line(W[2],{24,42,28,43,31,42}) B.line(W[2],{17,46,20,45})
B.line(W[2],{22,28,22,33}) B.line(W[2],{25,34,24,42}) B.line(W[2],{21,38,22,46,20,52}) B.line(W[2],{28,43,28,50}) B.line(W[2],{25,24,26,28})
B.px(W[6],{23,29,23,30,26,35,26,36,22,39,23,47,24,48,29,44,16,38,17,30}) B.px(W[2],{10,54,14,54,22,56,26,56,33,54,37,53})
B.layer("broken top")
B.poly(P[2],{15,23,15,18,17,20,18,13,20,16,21,7,23,2,24,9,26,13,27,10,28,17,30,15,31,21,28,23,23,21,19,24})
B.poly(P[3],{16,21,18,15,20,18,22,8,23,4,23,14,25,18,22,20,18,22}) B.line(P[4],{16,20,18,14}) B.line(P[4],{21,14,22,7,23,3}) B.px(P[4],{26,14,27,11,20,19})
B.line(P[1],{24,10,25,15,25,20}) B.line(P[1],{20,17,20,22}) B.line(P[1],{28,17,29,21}) B.px(W[3],{15,24,17,24,19,25,21,23,24,22,26,24,29,23,31,22}) B.px(W[4],{16,24,22,22,25,22,28,24,17,21,17,22,17,23,21,20,21,21}) B.px(W[3],{27,21,27,22,27,20,30,20,30,21})
B.layer("limb and resin")
B.poly(W[4],{31,30,36,28,40,24,41,25,38,30,31,33}) B.line(W[6],{31,30,36,28,40,24}) B.line(W[2],{31,34,37,31,41,26}) B.px(P[3],{41,23,42,24}) 
B.px("d08a34",{23,24,23,25,23,26,23,27}) B.px("e8b45c",{23,25})
B.layer("needles at the foot")
B.bend(5,54,8,51,13,52,{N[3],N[4]}) B.bend(6,55,9,53,12,55,{N[4],N[5]}) B.bend(38,55,41,52,45,53,{N[3],N[5]}) B.bend(39,54,40,51,42,50,{N[4],N[5]}) B.px("803f22",{8,56,15,56,36,56,30,56,43,55}) B.px("a2593a",{10,56,33,55,18,56})
B.save("snapped_large")
B.new(36,34)
B.layer("shadow") B.shadow(18,29,16,3)
B.layer("trunk")
B.poly(W[4],{9,15,26,14,26,22,29,28,25,29,22,27,19,31,15,28,9,31,5,29,8,24})
B.poly(W[5],{9,15,14,15,13,24,9,29,6,29,9,23}) B.poly(W[3],{23,14,26,14,26,22,29,28,25,28,23,23}) B.line(W[6],{10,16,10,22,7,27})
B.on(W[4],{14,17,13,18,14,21,12,24,11,26}) B.on(W[3],{22,16,22,18,21,21,22,23,22,25})
B.line(W[2],{10,20,13,21,16,20}) B.line(W[2],{17,24,20,25,23,24}) B.line(W[2],{16,20,17,24,15,28}) B.line(W[2],{20,16,21,20}) B.px(W[6],{17,17,17,18,18,21,18,27}) B.px(W[2],{5,30,9,31,19,31,25,30,29,29})
B.layer("broken top")
B.poly(P[2],{9,16,9,11,11,13,12,8,14,11,15,4,17,9,19,12,21,8,23,13,25,10,26,15,21,16,15,17}) B.poly(P[3],{10,15,12,10,14,13,15,6,17,12,15,15}) B.line(P[4],{10,13,12,9}) B.line(P[4],{14,12,15,5}) B.px(P[4],{21,9,20,11})
B.line(P[1],{17,11,17,16}) B.line(P[1],{23,13,23,15}) B.px(W[4],{10,15,10,16,13,16,13,15,18,15,18,16,17,16}) B.px(W[3],{11,17,14,18,18,17,21,17,25,16,22,14,22,15,25,14,25,15,21,15}) 
B.layer("fallen piece") B.poly(W[4],{26,29,32,27,34,29,28,32}) B.line(W[6],{26,29,32,27}) B.px(P[3],{33,28,34,29,33,29}) B.bend(2,31,4,29,8,30,{N[3],N[5]}) B.px("803f22",{11,32,21,32,24,31})
B.save("snapped_small")

---------------------------------------------------------------- E pine seedling: a soft fountain of long needles
local function tuft(x,y,list,cs) for _,q in ipairs(list) do B.bend(x+(q[5] or 0),y,x+q[1],y+q[2],x+q[3],y+q[4],cs) end end
local wide={{-6,-12,-17,-5},{-7,-15,-17,-9},{-6,-17,-14,-13},{-4,-19,-11,-17},{-3,-19,-7,-20},{-1,-18,-3,-23},{1,-18,2,-22},{3,-19,6,-21},{4,-19,10,-17},{6,-17,13,-13},{7,-14,16,-8},{6,-11,16,-4},{-5,-9,-14,-1},{5,-8,13,0}}
local inner={{-4,-9,-13,-7},{-4,-12,-11,-12},{-3,-13,-7,-16},{-1,-13,-2,-19},{1,-13,4,-17},{3,-12,8,-13},{4,-10,12,-8},{-3,-6,-11,-3},{3,-6,11,-3}}
local top={{-3,-9,-10,-9},{-3,-11,-7,-14},{-1,-11,-4,-17},{0,-10,1,-15},{2,-10,5,-14},{2,-8,8,-10},{-2,-5,-9,-5},{2,-4,8,-5}}
local function seedling(x,y,bud)
  B.layer("dead needles") B.px("803f22",{x-9,y+1,x-8,y+1,x-6,y+2,x-3,y+2,x+2,y+2,x+3,y+2,x+7,y+1,x+10,y+1}) B.px("a2593a",{x-7,y+2,x-2,y+2,x+6,y+2,x+8,y+2}) B.px(N[1],{x-1,y+1,x,y+1,x+1,y+1})
  B.layer("back needles") tuft(x,y,wide,{N[1],N[2],N[3],N[3]})
  B.layer("middle needles") tuft(x,y,inner,{N[1],N[3],N[4],N[4]})
  B.layer("front needles") tuft(x,y,top,{N[2],N[4],N[5],N[6]})
  if bud then B.grid(x-1,y-19,{a="e6cc90",b=C[3],c=C[1]},{".a.",".ab","aab","abc",".bc"}) end
end
B.new(60,36) B.layer("shadow") B.shadow(43,27,15,2) B.shadow(20,31,17,3)
seedling(42,25,true) seedling(19,30,true)
B.save("seedling_large")
B.new(38,30) B.layer("shadow") B.shadow(18,26,14,2) seedling(18,26,true) B.save("seedling_small")

---------------------------------------------------------------- F fan palm
local S={"24473f","37685a","4f8470","78a68e","a4c8aa"}
-- a fan: fingers from one hub, light on the upper left, folds between them
local function fan(hx,hy,tips,d)
  local n=#tips//2
  for i=1,n do local tx,ty=tips[i*2-1],tips[i*2]; local lv=(i<=n*.62) and 4 or 3; lv=math.max(1,lv-d)
    local mx,my=hx+(tx-hx)*.62,hy+(ty-hy)*.62
    B.poly(S[math.max(1,lv-(i%2))],{hx,hy,mx-1,my,tx,ty,mx+1,my+1})
    B.line(S[math.min(5,lv+((i%2==1) and 1 or 0))],{hx,hy,mx,my,tx,ty})
  end
  B.px(S[2],{hx,hy,hx-1,hy,hx+1,hy})
end
B.new(56,40)
B.layer("shadow") B.shadow(28,35,21,3)
B.layer("creeping trunk") B.poly(W[4],{18,34,24,31,33,32,39,35,34,37,22,37}) B.line(W[6],{19,33,24,31,32,32}) B.px(W[2],{22,35,25,34,28,36,31,34,34,36,37,35,24,37,30,37})
B.layer("stalks") B.bend(27,33,26,24,27,18,{S[1],S[2],S[3]}) B.bend(25,33,19,28,14,25,{S[1],S[2],S[3]}) B.bend(30,33,36,28,42,25,{S[1],S[2],S[3]}) B.bend(29,33,34,24,37,17,{S[1],S[2]}) B.bend(26,33,20,24,18,17,{S[1],S[2]})
B.layer("back fans")
fan(18,18,{5,17,5,12,8,7,12,3,17,2,22,4,25,8},2) fan(37,18,{30,7,34,3,39,2,44,4,48,8,50,13,49,18},2)
B.layer("middle fan") fan(27,20,{15,18,15,12,18,7,21,3,25,1,32,2,36,7,39,12,39,18},1)
B.layer("front fans")
fan(14,27,{1,30,1,25,3,20,7,16,12,14,17,15,21,18,23,23},0) fan(42,27,{33,23,35,18,39,15,44,14,49,16,53,20,55,25,55,30},1)
B.layer("low front fan") fan(28,32,{17,33,18,28,21,24,26,21,31,22,35,25,38,29,38,33},0)
B.save("palm_large")
B.new(38,26)
B.layer("shadow") B.shadow(19,22,14,2)
B.layer("trunk") B.poly(W[4],{13,21,18,19,24,20,26,22,20,24,15,23}) B.px(W[6],{14,21,17,19,19,19}) B.px(W[2],{17,22,21,23,24,22})
B.layer("back fan") fan(24,15,{15,9,18,4,22,1,27,2,31,5,34,10,35,15},2)
B.layer("front fans") fan(12,18,{1,20,1,15,3,10,7,6,12,5,17,7,21,11,22,16},0) fan(26,21,{18,21,19,16,23,13,28,12,33,15,36,19,36,23},1)
B.save("palm_small")

---------------------------------------------------------------- fallen branches
local lf={a={".lL.","lLmd",".mdk"},b={"lL.","Lmd",".dk"},c={".Lm.","Lmmd","dddk",".k.."}}
local vi={l=M[6],L=M[5],m=M[4],d=M[3],k=M[1]}
local vd={l=M[4],L=M[4],m=M[3],d=M[2],k=M[1]}
local function leaves(map,list) for _,q in ipairs(list) do B.grid(q[1],q[2],map,lf[q[3]]) end end
local function limb(cc)
  B.poly(cc[3],{2,22,2,19,9,17,17,15,25,16,25,18,17,18,10,20}) B.line(cc[5],{3,19,9,17,17,15,25,16}) B.line(cc[4],{3,20,9,18,17,16,24,17}) B.line(cc[1],{3,22,10,20,17,18,25,18})
  B.bend(12,17,15,11,21,8,{cc[3],cc[4],cc[4]}) B.bend(13,17,16,12,21,9,{cc[2],cc[3]}) B.bend(24,17,29,18,33,21,{cc[4],cc[3]}) B.bend(24,18,28,19,32,22,{cc[1],cc[2]}) B.bend(24,16,29,13,33,11,{cc[4],cc[4],cc[3]})
  B.px(cc[1],{8,19,14,17,20,17}) B.px(P[4],{1,20,2,19}) B.px(P[3],{1,21,2,20,2,21}) B.px(P[2],{2,22})
end
B.new(44,30)
B.layer("shadow") B.shadow(24,23,17,2)
B.layer("back leaves") leaves(vd,{{16,3,"c"},{21,2,"a"},{26,6,"c"},{31,5,"a"},{35,9,"c"},{31,14,"a"},{36,17,"c"},{29,22,"a"},{35,23,"b"}})
B.layer("wood") limb(W)
B.layer("leaves") leaves(vi,{{13,6,"a"},{17,7,"b"},{18,4,"a"},{22,6,"a"},{24,3,"b"},{22,10,"b"},{28,8,"a"},{31,8,"b"},{33,11,"a"},{36,7,"a"},{29,12,"b"},{37,12,"b"},{30,18,"a"},{34,20,"a"},{38,20,"b"},{31,23,"b"},{33,16,"b"}})
B.save("branch_leaves")
B.new(44,30)
B.layer("wood")
B.line(W[3],{7,21,11,20,14,18}) B.line(W[5],{7,20,11,19,14,17}) B.px(P[3],{6,21}) B.line(W[3],{24,16,27,18,30,18}) B.line(W[5],{24,15,27,17}) B.px(W[4],{12,17,29,17})
B.layer("leaves") leaves(vi,{{15,10,"a"},{26,8,"b"},{33,13,"a"},{18,21,"a"},{29,22,"b"},{36,20,"a"}}) leaves(vd,{{21,12,"b"},{33,24,"a"},{12,24,"b"}})
B.save("branch_leaves_picked")
local function brush(x,y,dx,dy,q) -- a needle brush at a twig's end, sweeping outwards
  local t={{-5,-3},{-3,-5},{0,-6},{3,-5},{5,-3},{6,0},{5,3},{2,4},{-2,3}}
  for i,v in ipairs(t) do B.bend(x-dx,y-dy,x,y,x+v[1]+dx,y+v[2]+dy,(i<=4) and {N[3+q],N[4+q],N[5+q]} or {N[1+q],N[2+q],N[3+q]}) end
  B.bend(x-dx,y-dy,x,y,x+dx*3,y+dy*3,{N[4+q],N[5+q]})
end
B.new(46,32)
B.layer("shadow") B.shadow(24,24,17,2)
B.layer("back needles") brush(18,8,-1,-1,0) brush(32,17,1,0,0)
B.layer("wood") limb(W)
B.layer("needles") brush(23,8,1,-1,1) brush(35,11,1,-1,1) brush(35,22,1,1,1) brush(28,14,1,-1,0)
B.layer("cone") B.grid(17,18,{a=W[6],b=W[4],c=W[2]},{".ab.","abab","babc",".cc."})
B.save("branch_pine")
B.new(46,32)
B.layer("wood") B.line(W[3],{8,21,12,20,15,18}) B.line(W[5],{8,20,12,19,15,17}) B.px(P[3],{7,21}) B.line(W[3],{25,16,28,18,31,18}) B.line(W[5],{25,15,28,17})
B.layer("needles")
local sp={a={"..l...l","l..lml.",".lmmd..","..mdkmm",".d.k..."},b={"l..l..",".lm.ml","..mmd.","lmdkmd","...d.."},c={".l..",".mll","lmd.",".dkm"}}
local sm={l=N[6],m=N[5],d=N[3],k=N[2]} local sd={l=N[5],m=N[4],d=N[3],k=N[1]}
B.grid(15,9,sd,sp.b) B.grid(32,11,sm,sp.a) B.grid(27,23,sm,sp.b) B.grid(17,22,sm,sp.a) B.grid(36,20,sd,sp.c) B.grid(24,11,sm,sp.c)
B.layer("cone") B.grid(26,21,{a=W[6],b=W[4],c=W[2]},{".ab.","abab","babc",".cc."})
B.save("branch_pine_picked")
