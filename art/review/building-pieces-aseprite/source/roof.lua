-- the leaf roof: palm-leaf tips laid by hand in four overlapping rows, two poles underneath
local K=dofile("kit.lua")
local T={
{"gGGnnGGg","GnnNynnG","GnnNYnnG","nnNNYNnG","nNnNYnNn","nNGNyGNn","NnGNyGnN","nGgnNgGn","G..nn..G"},
{"gGGGnGgg","GGnnNnGG","GnnnNynG","GnNnNynG","nnNnNynN","nNGnNyGN","NnGnNGgn","nG.GnG.G","....n..."},
{"ggGGnGGg","GnnynnGG","GnNYnnGG","nnNYnNnG","NnNYnNnG","NGnyNGNn","nGnyNGnn","Gg.nNg.G","...n...."},
{"gGGnnGgg","GnyYynGG","GnyYynnG","nyyYyNnG","nyNYyNyn","NGGyYGny","nGgyNGgn","G..yn..G","...n...."}} -- one older, yellower leaf
local rows={  -- {y, first x, leaf numbers across}
 {0,0,{1,2,3,1}},{8,-4,{3,1,2,2}},{16,0,{2,3,1,4}},{24,-4,{1,3,2,1}}}
local lift={{0,1,0,0},{0,0,1,0},{1,0,0,1},{0,0,0,1}}
-- how many pixels each edge row stays back, so the rim is ragged
local LE={3,2,2,1,2,3,3,2,2,1,1,2,3,2,2,3,2,1,2,2,3,3,2,1,2,2,3,2,1,2,3,3}
local RE={2,2,3,2,1,1,2,3,2,2,3,3,2,1,2,2,3,2,2,1,2,3,3,2,2,1,2,3,2,2,1,2}
local BE={3,2,2,3,4,3,2,1,2,3,3,2,1,2,2,3,4,3,2,2,1,2,3,2,2,3,3,2,1,2,3,3}
local function pole(y,h) -- a slightly bowed branch across the whole panel
  local o={} for i=1,7 do o[i]={} for x=1,32 do o[i][x]="." end end
  for x=0,31 do local d=h[x//4+1] local cs={"L","M","D","K"} if x==0 or x==31 then cs={"H","H","r","D"} end if (x*5)%13==3 then cs[2]="D" end
    for i=1,4 do o[d+i][x+1]=cs[i] end end
  local r={} for i=1,7 do r[i]=table.concat(o[i]) end return {r,0,y} end
local poles={pole(5,{1,1,0,0,0,0,1,1}),pole(20,{0,0,1,1,1,1,0,0})}
local function A(im,x,y) return app.pixelColor.rgbaA(im:getPixel(x,y)) end
local function save(name,w,h,ls)
  local s=Sprite(w,h,ColorMode.RGB) local all=Image(w,h,ColorMode.RGB)
  for i,p in ipairs(ls) do local l=i==1 and s.layers[1] or s:newLayer() l.name=p[1] if l:cel(1) then s:deleteCel(l:cel(1)) end
    s:newCel(l,1,p[2],Point(0,0)) all:drawImage(p[2],Point(0,0)) p[2]:saveAs("out/"..name.."_part_"..p[1]..".png") end
  local o=K.outline(all) local l=s:newLayer() l.name="outline" s:newCel(l,1,o,Point(0,0)) l.isVisible=false
  all:saveAs("out/"..name..".png") o:saveAs("out/"..name.."_outline.png") s:saveCopyAs("out/"..name..".aseprite") s:close() end
local function leaves(im,j,oy) local r=rows[(j-1)%4+1] for n=0,5 do local i=(n-1)%4+1
  K.stamp(im,{T[r[3][i]],r[2]+(n-1)*8,oy+r[1]-lift[(j-1)%4+1][i]}) end end
local function panel(name,l,r,b)
  local br={} for i=1,2 do br[i]=Image(32,32,ColorMode.RGB) K.stamp(br[i],poles[i]) end
  local lf={Image(32,32,ColorMode.RGB),Image(32,32,ColorMode.RGB)}
  local g=K.col(K.C.g) for y=0,31 do for x=0,31 do lf[y<17 and 1 or 2]:drawPixel(x,y,g) end end
  leaves(lf[2],1,32) leaves(lf[2],4,0) leaves(lf[2],3,0) leaves(lf[1],2,0) leaves(lf[1],1,0) leaves(lf[1],4,-32)
  for y=0,31 do for x=0,31 do local cut=(l and x<LE[y+1]) or (r and 31-x<RE[y+1]) or (b and y<BE[x+1])
    local rim=(l and x==LE[y+1]) or (r and 31-x==RE[y+1]) or (b and y==BE[x+1])
    for i=1,2 do if cut then lf[i]:drawPixel(x,y,0) elseif rim and A(lf[i],x,y)>0 then lf[i]:drawPixel(x,y,g) end end end end
  save(name,32,32,{{"branch_1",br[1]},{"branch_2",br[2]},{"palm_leaf_1",lf[1]},{"palm_leaf_2",lf[2]}})
end
for _,q in ipairs{{"",false,false,false},{"_edge_left",true,false,false},{"_edge_right",false,true,false},{"_edge_back",false,false,true},{"_corner_back_left",true,false,true},{"_corner_back_right",false,true,true},{"_narrow",true,true,false},{"_single",true,true,true}} do panel("leaf_roof"..q[1],q[2],q[3],q[4]) end
-- the front edge: the tips of the last row, then one more row hanging free
local FR={{"GnnNynnG","nnNNYNnn","nNnNYnNn","NnGnyGnN","NG.nN.GN","nG.nN.Gn","G..Gn..G","....G..."},{"GnnnNnnG","nnNnNynn","NnNnNynN","NGnGNyGN","nG.GnN.n","G...nn.G","....nG..",".....G.."}}
for _,q in ipairs{{"",false,false},{"_left",true,false},{"_right",false,true},{"_both",true,true}} do
  local a=Image(32,12,ColorMode.RGB) local seq={1,2,2,1,2}
  for n=0,4 do K.stamp(a,{FR[seq[(n%4)+1]],n*8-4+ (0),1+((n%4==1 or n%4==2) and 1 or 0)}) end
  for x=0,31 do a:drawPixel(x,0,K.col(K.C.g)) if (x*7)%5<3 then a:drawPixel(x,1,K.col(K.C.g)) end end
  local sh=Image(32,12,ColorMode.RGB) leaves(sh,4,-32) a:drawImage(sh,Point(0,0))
  for y=0,11 do for x=0,31 do if (q[2] and x<LE[y+1]) or (q[3] and 31-x<RE[y+1]) then a:drawPixel(x,y,0) elseif ((q[2] and x==LE[y+1]) or (q[3] and 31-x==RE[y+1])) and A(a,x,y)>0 then a:drawPixel(x,y,K.col(K.C.g)) end end end
  save("leaf_roof_front"..q[1],32,12,{{"palm_leaf_2",a}}) end
