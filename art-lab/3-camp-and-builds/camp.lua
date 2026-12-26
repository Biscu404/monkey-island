dofile("lib.lua")
-- ============ LEAF SHADE 69x54: ground line y=52, front open
local function pole(x0,y0,x1,y1,r,rn) log("pole",rn or "wood",x0,y0,x1,y1,r or 1.8,{smooth=false}) end
local function palm(a,b,c_,len,tone,rn) frond("thatch",rn or "olive",a,b,c_,len,{tone=tone,n=10,w=4}) end
local function bed() poly("bed","dry",{{19,42},{52,42},{55,49},{16,49}},4,{grain="h",lit=true,under=true})
 for x=20,50,5 do line("weave","dry",x,43,x-1,48,3,{}) end line("weave","dry",18,45,53,45,6,{}) poly("roll","olive",{{19,41},{26,41},{25,45},{18,45}},5,{lit=true,under=true}) end
local function matroof(pts,base,rn) poly("under",rn,pts,base,{lit=true,under=true}) end
local function shingles(y0,rows,xl,xr,dx,rn,seed) for r=0,rows-1 do local y=y0+r*6 local a,b=xl-r*dx,xr+r*dx
  for x=a,b,5 do local rr=(hash(x,r,seed)<0.16) and "dry" or rn
   leaf("shingle",rr,{x+2,y-3},{x+1,y+3},{x+hash(x,r,seed+1)*4-2,y+10},7,{tone=(r==0) and 5 or ((r==rows-1) and 3 or 4),leafy=true}) end end end
local S={}
S[1]=function() -- lean-to of palm leaves
 pole(17,40,19,10,1.6) pole(54,40,52,10,1.6)
 bed()
 poly("back","olive",{{14,12},{57,12},{62,30},{9,30}},2,{grain="n"})
 pole(6,52,14,23,2.2) pole(63,52,57,23,2.2)
 poly("roof","olive",{{13,8},{57,7},{66,25},{4,26}},3,{grain="n"})
 for i=0,8 do local x=12+i*5.6 local rn=(i%4==2) and "dry" or "olive" frond("thatch",rn,{x,7},{x-2+i*0.3,17},{x-8+i*2,31},5.5,{tone=(i%2==0) and 5 or 4,n=7,w=3}) end
 pole(9,8,61,7,2,"bark") lash(14,6,3,4) lash(55,5,3,4)
 stone("st",7,51,3,2,501) stone("st",64,51,3,2,502)
end
S[2]=function() -- four posts, flat leaf roof
 pole(14,38,14,14,1.8,"bark") pole(55,38,55,14,1.8,"bark")
 bed()
 pole(5,52,6,17,2.6,"bark") pole(63,52,62,17,2.6,"bark")
 pole(3,20,66,19,1.8) 
 poly("roof","olive",{{9,4},{60,3},{67,17},{2,18}},3,{grain="n"})
 for i=0,6 do frond("thatch",(i%3==1) and "dry" or "olive",{5+i*10,4},{9+i*9.4,10},{4+i*10,19},6,{tone=(i%2==0) and 5 or 4,n=6,w=3}) end
 for i=0,12 do local x=4+i*5 leaf("fringe",(i%5==3) and "dry" or "olive",{x,16},{x+1,20},{x+hash(i,1,9)*3-1,22+hash(i,2,9)*4},3.6,{tone=3+i%2}) end
 log("top","wood",7,5,62,4,1.3) lash(6,18,5,5) lash(62,18,5,5)
end
S[3]=function() -- A-frame of branches
 poly("backwall","teal",{{34,6},{55,40},{14,40}},1,{noink=true,grain="n"})
 bed()
 poly("left","olive",{{31,4},{36,4},{15,50},{3,49}},3,{grain="n"}) poly("right","olive",{{33,4},{38,4},{66,49},{54,50}},2,{grain="n"})
 for i=0,5 do local k=i/5.4 local x,y=31-k*25,7+k*37 leaf("thatch",(i==2) and "dry" or "olive",{x+5,y-4},{x-1,y},{x-3,y+10},8,{tone=5}) leaf("thatch","olive",{x+9,y-1},{x+5,y+3},{x+4,y+12},6,{tone=4})
   local x2=38+k*25 leaf("thatch",(i==4) and "dry" or "olive",{x2-5,y-4},{x2+1,y},{x2+3,y+10},8,{tone=3}) end
 pole(9,52,39,1,2) pole(60,52,30,1,2) pole(34,4,34,13,1.5) lash(34,7,7,6)
 pole(19,52,35,14,1.2,"bark") 
 stone("st",9,51,3,2,511) stone("st",60,51,3,2,512)
end
S[4]=function() -- plane cloth stretched between poles
 pole(19,38,19,14,1.5) pole(52,38,52,12,1.5)
 bed()
 pole(5,52,9,19,2,"drift") pole(64,52,59,13,2,"drift")
 line("guy","dry",9,19,1,44,5,{}) line("guy","dry",59,13,68,42,5,{}) log("peg","wood",1,48,1,43,1,{}) log("peg","wood",67,47,68,42,1,{})
 poly("cloth","cream",{{9,18},{20,9},{34,13},{50,6},{60,12},{62,21},{56,26},{51,22},{44,27},{33,24},{25,30},{16,26},{7,27}},3,{lit=true,under=true})
 poly("fold","cream",{{20,9},{27,12},{23,27},{17,26}},4,{noink=true,noshade=true}) poly("fold","cream",{{34,13},{39,11},{36,24},{32,24}},2,{noink=true,noshade=true}) poly("fold","cream",{{50,6},{55,11},{49,23},{45,26}},4,{noink=true,noshade=true}) poly("fold","cream",{{55,11},{60,12},{62,21},{57,24}},2,{noink=true,noshade=true})
 poly("stripe","red",{{9,20},{34,17},{59,14},{60,18},{34,21},{8,24}},3,{noink=true,grain="n"})
 poly("tear","cream",{{40,27},{42,22},{46,26},{44,33}},3,{lit=true})
 dots("eyelet","steel",{{10,19,3},{20,11,3},{50,8,3},{59,13,3}}) poly("stain","rust",{{27,14},{31,15},{30,18},{26,17}},3,{noink=true,grain="n"})
 lash(9,17,4,4) lash(59,11,4,4) stone("st",6,51,3,2,521) stone("st",63,51,3,2,522)
end
S[5]=function() -- half round of bent branches
 local function arch(xl,xr,top,by,r,tone) local n=10 local px,py
   for i=0,n do local a=math.pi*i/n local x=(xl+xr)/2-math.cos(a)*(xr-xl)/2 local y=by-math.sin(a)^0.8*(by-top) if px then log("arch",(tone or "bark"),px,py,x,y,r,{seed=i}) end px,py=x,y end end
 poly("back","olive",{{12,40},{14,24},{22,15},{34,12},{47,15},{55,24},{57,40}},1,{noink=true,grain="n"})
 bed()
 arch(13,56,13,40,1.4)
 local function clump(x,y,i) leaf("cover",(i%5==2) and "dry" or ((i%3==0) and "plant" or "olive"),{x,y-4},{x+1,y},{x+hash(i,1,2)*5-2,y+6},8,{tone=(y<16) and 5 or ((i%3==0) and 3 or 4)}) end
 local i=0 for row,rr in ipairs({{23,9},{29,15},{31,22}}) do for k=0,11 do i=i+1 local a=math.pi*(k/11) local x=34.5-math.cos(a)*(rr[1]-1) local y=40-math.sin(a)^0.8*(40-rr[2]) 
   if y<36 or row==3 then clump(x,y-2,i) end end end
 arch(5,64,11,51,1.9,"wood")
 lash(34,9,3,5) lash(14,26,3,4) lash(55,26,3,4)
 stone("st",6,51,3.4,2.2,531) stone("st",63,51,3.4,2.2,532)
end
S[6]=function() -- a plane wing piece on posts
 pole(18,39,18,16,1.8,"bark") pole(55,36,55,10,1.8,"bark")
 bed()
 pole(8,52,9,24,2.6,"bark") pole(62,49,61,16,2.6,"bark") pole(9,45,20,28,1.2) pole(61,42,50,22,1.2)
 poly("thick","steel",{{2,24},{60,15},{68,16},{66,20},{58,21},{4,31}},3,{under=true})
 poly("wing","cream",{{2,24},{9,13},{52,3},{58,6},{55,9},{66,8},{63,12},{68,16},{60,15}},4,{lit=true,grain="n"})
 line("seam","cream",12,14,16,22,2,{}) line("seam","cream",28,10,32,19,2,{}) line("seam","cream",44,6,47,16,2,{}) line("seam","cream",8,20,57,11,3,{})
 poly("mark","red",{{33,9},{42,7},{45,15},{36,17}},3,{noink=true,grain="n"}) poly("markin","cream",{{37,11},{40,10},{41,13},{38,14}},4,{noink=true,noshade=true})
 poly("rust","rust",{{55,9},{66,8},{63,12},{57,13}},3,{noink=true,grain="n"}) poly("rust","rust",{{3,23},{7,18},{12,22},{10,24}},4,{noink=true,grain="n"})
 dots("rivet","steel",{{14,16,3},{20,14,3},{24,20,3},{48,8,3},{52,12,3},{30,13,3}})
 for _,v in ipairs({{50,4,46,12},{53,6,57,14}}) do rope("vine",v[1],v[2],v[3],v[4],1,{ramp="plant",sag=2}) end
 for i=1,6 do leaf("leaf","plant",{46+i*2,4+i},{48+i*2,7+i},{46+i*2.3,11+i*1.4},3.5,{tone=3+i%2}) end
 lash(10,30,5,4) lash(61,20,5,4) stone("st",5,51,3,2,541) stone("st",66,48,2.6,2,542)
end
for n=1,6 do canvas(69,54) S[n]() save("shade_"..n) end

-- ============ SIGN 30x33 (face plain and light)
local G={}
local function face(pts,rn,t) poly("face",rn,pts,t or 5,{lit=true,under=true}) end
local function post(x,top,rn) log("post",rn or "wood",x,32,x,top,1.8) stone("foot",x,31.5,3.4,1.5,601) end
G[1]=function() post(15,8) face({{3,4},{27,3},{26,11},{3,12}},"wood",5) face({{4,13},{27,12},{28,20},{3,21}},"sand",5) line("grain","wood",6,9,12,9,4,{}) line("grain","sand",18,18,24,17,4,{}) dots("nail","char",{{15,6,3},{15,16,3}}) end
G[2]=function() log("stick","wood",15,32,16,14,1.6) stone("foot",15,31.5,3.4,1.5,602)
 face({{3,5},{9,2},{26,4},{28,8},{25,10},{27,20},{4,22}},"cream",4) poly("edge","steel",{{4,22},{27,20},{26,22},{5,24}},3,{}) poly("rust","rust",{{23,5},{26,4},{28,8},{25,10},{24,8}},4,{noink=true,grain="n"}) poly("band","red",{{4,19},{27,17},{27,20},{4,22}},3,{noink=true}) dots("rivet","steel",{{6,7,3},{24,12,3},{6,16,3},{15,23,4}}) end
G[3]=function() log("post","drift",6,32,6,3,1.8) log("arm","drift",2,6,28,3,1.6) rope("rope",9,6,9,13,1) rope("rope",24,4,24,12,1) stone("foot",6,31.5,3.4,1.5,603)
 face({{5,13},{14,11},{28,12},{27,17},{29,21},{19,23},{7,22},{8,18}},"drift",5) line("crack","drift",22,13,27,14,3,{}) line("crack","drift",8,20,13,21,3,{}) dots("shell","cream",{{23,25,5},{24,25,4},{24,26,3}}) line("s","dry",23,22,23,24,5,{}) end
G[4]=function() log("l","wood",5,32,6,2,1.5) log("r","wood",25,32,24,3,1.5) log("t","bark",3,5,27,4,1.3) log("b","bark",3,23,27,23,1.3)
 face({{7,7},{23,6},{22,10},{24,15},{22,21},{8,21},{7,15}},"sand",6) poly("curl","wood",{{7,19},{9,21},{8,23},{6,21}},4,{lit=true}) line("fibre","sand",10,18,19,18,4,{}) for _,p in ipairs({{5,5},{24,4},{5,22},{24,22}}) do lash(p[1],p[2]-1,4,3) end end
G[5]=function() log("grip","wood",15,32,15,21,1.8,{smooth=true}) stone("foot",15,31.5,4,2,605) face({{13,2},{18,2},{23,5},{26,11},{24,18},{18,23},{12,23},{6,18},{4,11},{7,5}},"wood",5) line("grain","wood",12,5,11,8,4,{}) line("grain","wood",20,17,18,20,4,{}) line("split","wood",15,2,15,6,2,{}) lash(15,25,4,5) end
G[6]=function() post(15,18,"bark") log("log","bark",3,13,27,12,8,{tone=3}) face({{4,7},{26,6},{28,9},{27,16},{24,18},{5,19},{3,16},{3,10}},"sand",5) cut("end",3.5,13,2,6.5,{shift=-1}) line("ring","sand",7,16,14,16,4,{}) line("ring","sand",18,9,23,9,4,{}) dots("moss","plant",{{22,4,4},{23,4,5},{24,4,4},{21,5,3},{25,5,3}}) end
for n=1,6 do canvas(30,33) G[n]() save("sign_"..n) end

-- ============ FLAG 105x86: pole at x=20, cloth grey (tinted by the game)
local F={}
local function cloth(pts,folds) poly("cloth","drift",pts,4,{lit=true,under=true,grain="n"}) local base_=C.parts[#C.parts] for _,f in ipairs(folds) do poly("fold","drift",f[1],f[2],{noink=true,noshade=true}) local q=C.parts[#C.parts] for k,_ in pairs(q.px) do if not base_.px[k] then q.px[k]=nil end end end end
local function base(seed) for i,p in ipairs({{13,82,5,3.5},{27,82,5,3.5},{20,83,6,3.5}}) do stone("base",p[1],p[2],p[3],p[4],seed+i) end end
local function wave(x0,y0,x1,y1,h,tail) -- flying cloth from the pole
 local pts={} local n=10 for i=0,n do local k=i/n pts[#pts+1]={x0+(x1-x0)*k, y0+(y1-y0)*k+math.sin(k*7)*4*k} end
 if tail then pts[#pts+1]={x1-10,y1+h*0.45} end
 for i=n,0,-1 do local k=i/n pts[#pts+1]={x0+(x1-x0)*k, y0+h+(y1-y0-h*0.2)*k+math.sin(k*7+0.7)*4*k} end
 cloth(pts,{{{{x0+14,y0+3},{x0+24,y0+1},{x0+20,y0+h},{x0+11,y0+h+2}},5},{{{x0+30,y0+3},{x0+38,y0+5},{x0+35,y0+h+2},{x0+28,y0+h}},3},{{{x0+48,y0+6},{x0+54,y0+5},{x0+51,y0+h+1},{x0+46,y0+h}},5}}) end
F[1]=function() log("pole","wood",20,83,20,5,2.2) wave(22,8,84,12,30) lash(20,8,6,7) lash(20,34,6,7) cut("top",20,5,2.4,1.8) base(610) end
F[2]=function() poly("strut","steel",{{17,84},{18,6},{21,3},{23,6},{23,84}},4,{lit=true}) line("edge","steel",19,8,19,82,6,{}) poly("rust","rust",{{17,60},{23,58},{23,72},{19,70},{17,74}},3,{noink=true,grain="n"}) for y=14,74,10 do dots("rivet","steel",{{21,y,2}}) end
 poly("cap","red",{{18,10},{22,10},{22,16},{18,16}},3,{noink=true})
 cloth({{23,10},{92,16},{86,22},{93,27},{80,29},{23,38}},{{{{34,12},{46,13},{40,36},{31,36}},5},{{{58,15},{68,16},{62,31},{54,32}},3}}) lash(20,9,8,4) lash(20,36,8,4) base(620) end
F[3]=function() log("pole","drift",22,83,17,58,2.8) log("pole","drift",17,58,22,32,2.4) log("pole","drift",22,32,18,6,2.0) log("branch","drift",18,9,30,3,1.3) log("branch","drift",21,32,12,24,1.0)
 wave(21,10,76,26,28,true) lash(19,10,6,5) lash(20,34,6,5) base(630) dots("shell","cream",{{12,27,5},{12,28,4},{13,29,3}}) end
F[4]=function() log("pole","dry",20,83,20,4,2.4,{smooth=true,tone=4,hi=true}) for y=16,76,14 do line("node","dry",18,y,22,y,2,{}) line("node","dry",18,y-1,22,y-1,6,{}) end
 log("yard","dry",16,9,90,11,1.4,{smooth=true,tone=4}) line("s","dry",20,4,88,10,5,{})
 cloth({{26,12},{86,13},{84,30},{87,48},{74,45},{62,50},{48,46},{36,49},{27,45}},{{{{36,13},{45,13},{42,46},{37,47}},5},{{{58,14},{66,14},{68,47},{62,49}},3},{{{75,14},{80,14},{79,44},{74,44}},5}}) for _,x in ipairs({27,56,84}) do lash(x,9,3,5) end base(640) end
F[5]=function() log("pole","bark",20,78,21,6,2.2) wave(22,9,70,30,34) lash(20,9,6,7) lash(20,40,6,7) cut("top",21,6,2.3,1.8)
 for i,p in ipairs({{11,81,7,5},{29,81,7,5},{20,83,8,4},{15,75,5,4},{26,74,5,4},{20,69,4,3}}) do stone("cairn",p[1],p[2],p[3],p[4],650+i) end dots("moss","plant",{{8,77,4},{9,77,5},{10,77,4},{30,77,3}}) end
F[6]=function() log("pole","wood",20,83,20,3,2.2) log("cross","bark",6,11,86,9,1.8) 
 cloth({{28,11},{80,10},{77,26},{81,45},{68,38},{56,56},{44,40},{30,47},{32,28}},{{{{38,12},{47,12},{46,38},{39,42}},5},{{{62,11},{70,11},{68,36},{60,48}},3}}) 
 rope("rope",20,3,84,9,1) rope("rope",20,3,7,11,1) rope("rope",84,9,88,32,1) lash(20,7,7,8) for _,x in ipairs({30,54,78}) do lash(x,8,3,5) end
 for i=0,2 do leaf("feather","cream",{88,32+i},{90+i*2,38},{87+i*3,44+i},3.5,{tone=4,leafy=false}) end
 log("strut","wood",10,83,19,64,1.6) log("strut","wood",31,83,21,64,1.6) lash(20,62,6,7) stone("s1",10,83,4,2.5,661) stone("s2",31,83,4,2.5,662) end
for n=1,6 do canvas(105,86) F[n]() save("flag_"..n) end

-- ============ ALARMS 36x24 and SNARE 30x21
-- each option is a frame builder: ends(a) returns the two anchor points of the line
local function peg(x,y,h,carved) log("peg","wood",x,y,x,y-h,1.4,{smooth=true}) cut("pc",x,y-h,1.6,1.1) if carved then line("n","char",x-1,y-h+3,x+1,y-h+3,3,{}) line("n","wood",x-1,y-h+4,x+1,y-h+4,6,{}) end end
local function can(x,y,i) poly("can",(i%3==1) and "red" or "steel",{{x-2.5,y},{x+2.5,y},{x+2.5,y+6},{x-2.5,y+6}},(i%3==1) and 3 or 4,{lit=true,under=true}) line("hl","cream",x-1,y+1,x-1,y+4,4,{}) line("lip","steel",x-2,y,x+1,y,6,{}) if i%3==2 then dots("r","rust",{{x,y+4,4},{x+1,y+5,3},{x+1,y+4,4}}) end end
local function shell(x,y,i) poly("shell",(i%3==0) and "sand" or "cream",{{x-0.5,y},{x+2,y+1},{x+3.5,y+4},{x+1,y+6},{x-2.5,y+5},{x-2.5,y+2}},(i%3==0) and 5 or 4,{lit=true,under=true}) line("rb","cream",x,y+1,x-1,y+4,2,{}) line("rb","cream",x+1,y+2,x+2,y+4,3,{}) end
local function hang(item,x,y,i,drop) line("str","dry",x,y,x,y+drop,3,{}) item(x,y+drop,i) end
local function weeds(list) for _,x in ipairs(list) do leaf("grass","plant",{x,23},{x-1,19},{x-3,17},2.4) leaf("grass","plant",{x,23},{x+1,19},{x+2,18},2.2) end end
local A={}
A[1]=function(item) -- taut line between two pegs
 peg(4,21,11) peg(31,21,11) line("cord","dry",4,11,31,11,5,{}) for i,x in ipairs({11,18,25}) do hang(item,x,11,i,2+(i%2)) end weeds({5,30}) end
A[2]=function(item) -- hung from a bent branch
 log("br","bark",4,23,7,10,1.8) log("br","bark",7,10,17,3,1.6) log("br","bark",17,3,31,6,1.1) leaf("l","plant",{30,6},{33,5},{35,9},3.5) leaf("l","olive",{10,7},{8,3},{5,3},3.5)
 for i,p in ipairs({{15,4,6},{22,4,8},{28,6,4}}) do hang(item,p[1],p[2],i,p[3]) end stone("s",4,22,3,2,701) end
A[3]=function(item) -- low along the ground between stones
 stone("s",5,18,5,4,711) stone("s",30,19,5,3.5,712) line("cord","dry",8,15,28,16,5,{}) for i,x in ipairs({12,18,24}) do item(x,15+((i+1)%2),i) end weeds({9,27}) end
A[4]=function(item) -- dangling from a root
 log("root","bark",0,6,13,3,3,{r1=2.4}) log("root","bark",13,3,26,8,2.4,{r1=1.6}) log("root","bark",26,8,33,19,1.6,{r1=0.8}) log("sub","bark",9,5,4,19,1.2,{r1=0.7}) dots("moss","plant",{{4,2,4},{5,2,5},{6,2,4},{7,2,3}})
 for i,p in ipairs({{11,6,4},{18,7,7},{25,10,5}}) do hang(item,p[1],p[2],i,p[3]) end end
A[5]=function(item) -- clumsy, crowded, too many knots
 log("stk","drift",5,23,2,6,1.6) log("stk","bark",30,23,34,9,2.1) rope("c",2,7,34,10,1,{sag=5}) rope("c",3,11,33,8,1,{sag=8}) for i,p in ipairs({{7,11},{12,14},{17,10},{22,15},{27,11}}) do hang(item,p[1],p[2],i,1+(i%3)) end
 for _,p in ipairs({{3,7},{3,11},{33,10},{12,13},{22,14},{17,11}}) do stone("knot",p[1],p[2],1.6,1.5,720+p[1],{ramp="sand",tone=4}) end line("tail","dry",3,8,1,16,5,{}) line("tail","dry",33,10,35,17,3,{}) end
A[6]=function(item) -- neat, carved pegs
 peg(5,21,15,true) peg(30,21,15,true) rope("c",5,7,30,7,1,{sag=1.5}) for i,x in ipairs({10,15,20,25}) do hang(item,x,8,i,3) end for _,x in ipairs({5,30}) do stone("s",x,21.5,3.2,1.6,730+x) end end
for n=1,6 do canvas(36,24) A[n](can) save("canalarm_"..n) canvas(36,24) A[n](shell) save("shellalarm_"..n) end

local N={}
local function loop(cx,cy,rx,ry) local px,py for i=0,14 do local a=i/14*6.283 local x,y=cx+math.cos(a)*rx,cy+math.sin(a)*ry if px then rope("loop",px,py,x,y,1) end px,py=x,y end end
local function grass(list) for _,x in ipairs(list) do leaf("grass","plant",{x,20},{x-1,16},{x-3,14},2.4) leaf("grass","plant",{x,20},{x+1,16},{x+2,15},2.2) end end
N[1]=function() loop(12,15,8,4) log("p","wood",25,19,25,8,1.4,{smooth=true}) cut("c",25,8,1.6,1.1) rope("l",19,13,25,9,1) log("p2","wood",4,19,5,13,1,{}) grass({3,21}) end
N[2]=function() log("b","bark",26,20,24,8,1.6) log("b","bark",24,8,16,2,1.3) log("b","bark",16,2,9,5,0.9) leaf("l","plant",{9,5},{6,4},{4,8},3.4) loop(10,15,6,4) rope("l",10,11,11,4,1) grass({3,18,27}) end
N[3]=function() stone("s",4,16,4,3.5,751) stone("s",25,16,4.5,3.5,752) loop(14.5,16,7,3.2) rope("l",8,16,4,14,1) rope("l",21,16,25,13,1) grass({10,20}) end
N[4]=function() log("root","bark",30,2,19,6,2.4,{r1=1.8}) log("root","bark",19,6,23,20,1.6,{r1=0.8}) log("r2","bark",25,4,29,19,1.2) rope("l",19,6,11,12,1,{sag=2}) loop(10,15,7,4) grass({4,27}) end
N[5]=function() loop(10,14,7,4) loop(15,16,6,3.4) log("p","drift",23,20,27,7,1.6) log("p","bark",4,20,2,11,1.1) rope("l",16,13,26,9,1,{sag=3}) rope("l",3,12,8,11,1) for _,p in ipairs({{26,8},{17,13},{3,12},{21,11}}) do stone("knot",p[1],p[2],1.6,1.5,760+p[1],{ramp="sand",tone=4}) end line("t","dry",27,9,29,16,5,{}) grass({8,20}) end
N[6]=function() loop(12,14,8,4.5) peg(24,19,11,true) peg(3,19,6,true) rope("l",20,14,24,9,1) rope("l",4,14,3,13,1) grass({18}) end
for n=1,6 do canvas(30,21) N[n]() save("snare_"..n) end
