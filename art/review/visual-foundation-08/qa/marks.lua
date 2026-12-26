local src=app.open("sources/02.aseprite")
local px=app.pixelColor
local pal,keys={},{}
local n=0
for h in ("24202a 3c3b4a 272634 585560 bc6742 874737 513230 e59558 ffc47b 8c5030 d18b43 237378 195055 8cc8ac 439591 173337 8b5841 564044 392a2e ffdb94 ffc868 be502f 8e3831 ffaf5e ea7841 592833 fff0cd 1a7579 132e39 64c8c0"):gmatch("%x+") do
 local k=string.char(97+n) n=n+1
 pal[k]=px.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5),16),255)
 keys[pal[k]]=k
end
pal.W=pal[string.char(123)] pal.I=pal[string.char(124)] pal.P=pal[string.char(125)] pal.L=pal[string.char(126)]
local names={"Ground","Far bag","Far sleeve","Far forearm","Far thigh","Far calf","Far boot","Near thigh","Near calf","Near boot","Linen","Hem","Leather strap","Hip pouch","Near sleeve","Near forearm","Neck and face","Beard","Bright eyes","Hair","Tie and ponytail","Far fist","Near fist"}
local order={1,2,3,4,22,5,6,7,8,9,10,11,12,13,14,15,16,23,17,18,19,20,21}
local dirs={"S","SSW","SW","WSW","W","WNW","NW","NNW","N","NNE","NE","ENE","E","ESE","SE","SSE","Classic R","Classic L"}
local function R(x) return math.floor(x+.5) end
local function at(t,i) return t[1+i%#t] end
-- Rightward templates. Eye marks replaced separately, in viewing order.
local heads={
{"....qrss","...rrsrssa","..qrsssrrsa",".asssrsssha",".asfihihifa",".aeWPhhPWfa","..feehhhef","..afseesfa","...fssrsf","....fssf"},
{"....qrss","...rrsrssa","..qrsssrrsa",".asssrsshha",".asafrhihfr","..esWPhhWPa","..fhaehhiie","...afesffs","....fssrsa","....ffsaa"},
{"....qrss","...rrsrssa","..qrsssrrsa",".asssrsshha",".assfrhihfr",".asfeWIPhWa","..afehhhiie","...afesffs","....fssrsa",".....fsaa"},
{"....qrss","...rrsrssa","..qrsssrrsa",".asssrsshha",".asssrhihfa",".asfefWIPa","..asfehhfe.","...afesffg","....assrsa",".....ffaa"},
{"....qrss","...rrsrssa","..qrsssrrsa",".asssrsshha",".assssrhifa",".asfefWIPa",".asefeehhie","..asfesffg","...afssrsa","....efaaa"},
{"....qrss","...rrsrssa","..qrsssrrsa",".asssrsssha",".assssrrhfa",".asssfefWIa",".asssefehi","..asssfeff","...afssrsa","....efaa"},
{"....qrss","...rrsrssa","..qrsssrrsa",".asssrssrsa",".assssrrssa",".asssssefea",".asssssefh","..assssafe","...afssfg","....efga"},
{"....qrss","...rrsrssa","..qrsssrrsa",".asssrssrsa",".assssrrssa",".assssssefa",".assssssee","..asssssa","...afffg","....efg"},
{"....qrss","...rrsrssa","..qrsssrrsa",".asssrssrsa",".assssrrssa",".assssssssa","..sssssssa","..asssssa","...afffg","....efg"}}
pal.U=px.rgba(96,164,151,255)
pal.V=px.rgba(240,150,86,255)
pal.R=px.rgba(111,71,55,255)
pal.S=px.rgba(224,167,95,255)
pal.D=px.rgba(104,79,79,255)
local function reference(clay,d,kind,f,count,fx,eye)
 local im={}
 local function dot(i,x,y,k)
  if not k or k=="." or k==" " then return end
  if clay and type(k)=="string" then k=({l="v",m="w",n="x",o="y",p="z"})[k] or k end
  if not im[i] then im[i]=Image(48,48,ColorMode.RGB) end
  im[i]:drawPixel(24+R(x),40+R(y),type(k)=="number" and k or assert(pal[k],k))
 end
 local function row(i,x,y,s,flip)
  for j=1,#s do dot(i,x+(flip and #s-j or j-1),y,s:sub(j,j)) end
 end
 local function stamp(i,x,y,t,flip)
  for j,s in ipairs(t) do row(i,x,y+j-1,s,flip) end
 end
 local function sample(i,x,y)
  local c=src.layers[i]:cel(clay and 3 or 1)
  local u,v=x+20-c.position.x,y+40-c.position.y
  if u>=0 and v>=0 and u<c.image.width and v<c.image.height then return keys[c.image:getPixel(u,v)] end
 end
 local classic=d>=16
 local flip=d>0 and d<8 or d==17
 local sign=flip and -1 or 1
 local front=d==0 or d==1 or d==15
 local torsoSign=front and 1 or sign
 local a=classic and 1 or math.min(d,16-d)
 local dx=sign*math.sin(a*math.pi/8)
 local dy=math.cos(a*math.pi/8)
 local back=a>4
 local idle=kind==0
 local run=kind==2
 local p=f/count
 local t=math.floor(p*48+.5)%48
 local breath=idle and fx and f>=2 and f<=5
 local blink=idle and f==7
 local bob=0
 local lean=0
 local lag=0
 local hip=0
 local headX=0
 local air=false
 local function curve(values,q)
  local z=q*#values
  local m=math.floor(z)
  return at(values,m)+(at(values,m+1)-at(values,m))*(z-m)
 end
 local travelX=classic and sign*.68 or dx
 local travelY=classic and .6 or dy
 local pulse=p*2%1
 if not idle then
  bob=R(curve(run and {0,1,1,0,-1,-1,-1,0} or {0,1,1,0,0,0,0,0},pulse))
  air=run and pulse>=.66
  lean=run and R(dx*1.35) or 0
  if classic and run then lean=sign end
  headX=lean+(run and not classic and R(dx*.85) or 0)
  lag=fx and R(curve({0,-1,0,0,0,1,0,0},pulse)) or 0
 elseif fx then
  lag=f==4 and 1 or 0
 end
 local function band(i,x,y,X,Y,r)
  for yy=y,Y do
   local xx=R(x+(X-x)*(yy-y)/math.max(1,Y-y))
   row(i,xx-#r//2,yy,r)
  end
 end
 local function cycle(s)
  local nearSide=sign*(back and -1 or 1)
  return (p+(s==nearSide and 0 or .5))%1
 end
 for y=-2,1 do
  local w=(air and 6 or 8)-math.abs(y)*2
  for x=-w,w do dot(1,x,y,px.rgba(30,20,37,air and 36 or 59)) end
 end
 local width=at({3,3,2,1,1,1,2,3,3},a)
 local armwidth=at({6,6,5,3,1,3,5,6,6},a)
 local function leg(s)
  local i=s==1 and 8 or 5
  local x=-sign*s*width
  local y=s==-1 and -2 or -1
  local far=s==-1 and a>=2 and a<=6
  if not idle then
   local q=cycle(s)
   local reach=run and 5 or 4
   local stride=curve(run and {5,3.125,1.25,-.625,-2.5,-4.375,-6,-6,-6,-5,-4,-2,0,2,4,5} or {4,3,2,1,0,-1,-2,-3,-4,-4,-3,-2,0,2,3,4},q)
   local lift=R(curve(run and {0,0,0,0,0,0,1,2,3,4,5,5,4,3,2,1} or {0,0,0,0,0,0,0,0,0,1,2,2,2,2,1,1},q))
   local bend=curve(run and {0,1,1,0,0,2,4,3} or {0,1,0,0,0,1,2,1},q)
   local foot=x+R(travelX*stride)
   local sole=y+R(travelY*.5*stride)-lift
   local knee=x+R(travelX*(stride*.46+bend))
   if classic then
    local lane=x<0 and -1 or 1
    foot=lane*math.max(2,math.abs(x)+lane*R(travelX*stride))
    knee=lane*math.max(2,lane*knee)
   end
   local ky=math.min(-8+bob+R(travelY*stride*.23),sole-4)
   band(i,x,-13+bob,knee,ky,far and "acbbc" or "adbbc")
   row(i,knee-2,ky,far and "acbbc" or "abbcc")
   band(i+1,knee,ky+1,foot,sole-2,far and "feg" or "ehfg")
   if not far then row(i+1,knee-1,ky+1,"ihf") end
   local shape=back and {"gjjjg","gkkjg","aaaaa"} or {"gjjg.","gkjjg","aaaaa"}
   if lift>=2 then shape={"gjjg.","gkjg.","ajjg.",".aaa."}
   elseif q>.38 and q<.6 then shape={"gjjg.","akjjg",".aaaa"}
   elseif q<.08 then shape={"gjj.g","gkjja","aaaa."} end
   stamp(i+2,foot-2,sole-#shape+1,shape,flip)
   return
  end
  if a<=1 then
   for yy=-13,-1 do for xx=-6,6 do
    if (xx<1)==(s==1) then dot(i+(yy>=-4 and 2 or yy>=-6 and 1 or 0),torsoSign*xx,yy,sample(1,xx,yy)) end
   end end
  else
   stamp(i,x-2,-13,far and {"acbbc","acbbc","acbbc","acbbc",".cbbc",".cbbc",".cefg"} or {"addbc","adbbc","adbbc","abbbc","abbbc",".abbc",".afeg"})
   stamp(i+1,x-1,-7,far and {"efg","feg","feg","gjg"} or {"ehg","ihg","ehg","ejg"})
   stamp(i+2,x-2,y-2,back and {"gjjjg","gkkjg","aaaaa"} or {"gjjg.","gkjjg","aaaaa"},flip)
  end
 end
 leg(-1) leg(1)
 local bx=at({-3,-3,-4,-5,-6,-5,-3,-2,-1},a)
 if flip and not classic then bx=at({-3,-4,-6,-7,-7,-6,-5,-3,-1},a) end
 local hidden=flip and not classic and a>=3 and a<=5
 local by=-15+bob+lag
 local function bag()
  for y=0,6 do for x=0,5 do dot(hidden and 2 or 14,classic and sign*(bx+x) or bx+x,by+y,sample(4,x-3,y-15)) end end
 end
 bag()
 if a<=1 then
  for y=-24,-12 do for x=-7,6 do
   local k=(y< -15 and sample(4,x,y)) or sample(2,x,y)
   if k then
    local strap=k=="k" or k=="j" or k=="g"
    local xx=torsoSign*x
    if flip and not classic and not front and strap then k="l" end
    dot(strap and 13 or y==-12 and 12 or 11,xx+lean,y+bob,k)
   end
  end end
 else
  local w=at({6,6,5,5,4,5,5,6,6},a)
  for y=-23,-12 do
   local r=w-(y==-23 and 2 or y==-22 and 1 or 0)
   for x=-r,r do
    local k=x< -1 and "o" or x>=r-2 and "m" or "l"
    if y>-19 and x<0 then k=x< -r+2 and "m" or "l" end
    if y==-12 then k=x<=-r+1 and "p" or "m" end
    if y==-23 and math.abs(x)<3 then k=back and "p" or "f" end
    if y==-22 and math.abs(x-dx)<2 and not back then k="h" end
    dot(y==-12 and 12 or 11,x+lean,y+bob,k)
   end
  end
 end
 if a<=1 and lag==1 then row(13,classic and flip and 1 or -3,-15+bob,"kj") end
 if a>=2 then
  local anchor=at({4,4,4,3,2,0,-2,-4,-5},a)
  if flip then anchor=at({4,4,2,0,-3,-4,-5,-5,-5},a) end
  for y=-23+bob,by do
   local u=(y+23-bob)/(by+23-bob)
   row(13,R((anchor+lean)*(1-u)+(bx+2)*u),y,"kj")
  end
 end
 if fx and not idle and pulse>.5 then row(12,-2+lean,-13+bob,"mllm") end
 if breath then row(11,-4+lean,-20,"ool") row(11,-4+lean,-19,"oll") end
 local function arm(s)
  local near=s==1
  local i=(near or a<=1 or a>=7) and 15 or 3
  local side=(near and -1 or 1)*sign
  local x=side*armwidth+lean
  if near and a>=3 and a<=5 then x=x+sign*2 end
  local y=-22+bob-(breath and near and 1 or 0)
  if not idle then
   local q=cycle(s)
   local swing=curve({-1,-.85,-.35,.2,.65,.9,1,1,1,.85,.35,-.2,-.65,-.9,-1,-1},q)
   local sx=x
   local drive=classic and sign*.44 or travelX
   local ex=sx+R(drive*(swing*(run and 4 or 2)-(run and 2 or 0)))
   local ey=y+5-(run and R(math.abs(swing)) or 0)
   local wx=ex+R(drive*(run and 4 or swing*2))
   local wy=ey+(run and R(2-3*swing) or 5-R(math.abs(swing)))+R(travelY*swing)
   if a<=1 or a>=7 then
    wx=side*math.max(5,side*wx)
    if run then wy=ey+R(2-3*swing) end
   end
   local bright=side<0
   band(i,sx,y+1,ex,ey,bright and "oollm" or "ollmm")
   row(i,sx-1,y,bright and "nol" or "oll")
   row(i,ex-2,ey,bright and "nnolm" or "oolmm")
   if run then
    local h=math.max(1,math.abs(wx-ex),math.abs(wy-ey))
    for j=0,h do
     local xx=R(ex+(wx-ex)*j/h)
     local yy=R(ey+1+(wy-ey-1)*j/h)
     stamp(i+1,xx-1,yy-1,{"hef","efg","fg."})
    end
   else
    band(i+1,ex,ey+1,wx,wy,bright and "ihf" or "hef")
   end
   stamp(i+1,wx-1,wy,bright and {"ihe","efg",".g."} or {"hef","efg",".g."})
   return
  end
  if a<=1 then
   for yy=-22,-10 do for xx=-7,6 do
    if (xx<0)==near then dot(yy<-16 and i or i+1,torsoSign*xx,yy+bob-(breath and near and 1 or 0),sample(6,xx,yy)) end
   end end
  else
   stamp(i,x-2,y,side<0 and {"..oo.",".nool","noolm","oollm","oollm","nnolm"} or {".oll.",".ollm","ollmm","ollmm","llmmm","ollmm"},side>0)
   stamp(i+1,x-1,y+6,side<0 and {"ihf","heg","heg","ief","ihe","efg",".g."} or {"hef","efg","efg","hef","hef","efg",".g."})
  end
 end
 arm(-1) arm(1)
 local function face(x,y,k,i)
  dot(i,(y<=3 and x or sign*x)+headX,y-32+bob,k)
 end
 if classic then
  for y=0,9 do for x=-5,5 do
   local k=sample(3,x,y-32)
   local eyeMark=y==5 and (x==0 or x==1 or x==4 or x==5)
   face(x,y,eyeMark and blink and "f" or k,eyeMark and 19 or y<4 and 20 or y>6 and not clay and 18 or 17)
  end end
 else
  for j,line in ipairs(heads[a+1]) do
   if clay and j>=8 and a<=5 then line=at({"...aehhfee","....eehhe","....feeg"},j-8) end
   if a>=3 and a<=4 and j==6 then line=line:gsub("WIP",at({"WIP","WLP","WWP"},eye)) end
   for u=1,#line do
    local k=line:sub(u,u)
    local isEye=k:match("[WIPL]")
    face(u-6,j-1,isEye and blink and "f" or k,isEye and 19 or j<=4 and 20 or j>7 and not clay and a<=5 and 18 or 17)
   end
  end
 end
 if clay then
  local tail=at({-4,-6,-8,-8,-8,-7,-6,-5,-4},a)
  if classic then tail=-7 end
  local yy=-31+bob+(fx and not idle and pulse>.28 and pulse<.6 and 1 or 0)
  local rows={"..rka",".rssa","rssa.","ssa..","sa...","a...."}
  for j,line in ipairs(rows) do for u=1,#line do
   local x=tail+u-1+(j>3 and lag or 0)
   local tx=sign*x
   if a==0 then tx=math.max(-4,x) end
   if a>=7 then tx=x+(flip and a==7 and 2 or 0) end
   dot(21,tx+headX,yy+j-1,line:sub(u,u))
  end end
 end
 return im
end

local points
local function mark(x,y)
 table.insert(points,x) table.insert(points,y)
end
local function old(clay,d,kind,f,count,fx,eye,rough,direct,study)
 local im={}
 local function dot(i,x,y,k)
  if not k or k=="." or k==" " then return end
  if clay and type(k)=="string" then k=({l="v",m="w",n="x",o="y",p="z"})[k] or k end
  if not im[i] then im[i]=Image(48,48,ColorMode.RGB) end
  im[i]:drawPixel(24+R(x),40+R(y),type(k)=="number" and k or assert(pal[k],k))
 end
 local function row(i,x,y,s,flip)
  for j=1,#s do dot(i,x+(flip and #s-j or j-1),y,s:sub(j,j)) end
 end
 local function stamp(i,x,y,t,flip)
  for j,s in ipairs(t) do row(i,x,y+j-1,s,flip) end
 end
 local function sample(i,x,y)
  local c=src.layers[i]:cel(clay and 3 or 1)
  local u,v=x+20-c.position.x,y+40-c.position.y
  if u>=0 and v>=0 and u<c.image.width and v<c.image.height then return keys[c.image:getPixel(u,v)] end
 end
 local guides=Image(48,48,ColorMode.RGB)
 local function joint(x,y,near)
  mark(x,y)
  local c=near and px.rgba(53,255,235,255) or px.rgba(255,66,133,255)
  guides:drawPixel(24+x,40+y,c)
 end
 local classic=d>=16
 local flip=d>0 and d<8 or d==17
 local sign=flip and -1 or 1
 local front=d==0 or d==1 or d==15
 local torsoSign=front and 1 or sign
 local a=classic and 1 or math.min(d,16-d)
 local dx=sign*math.sin(a*math.pi/8)
 local dy=math.cos(a*math.pi/8)
 local back=a>4
 local idle=kind==0
 local run=kind==2
 local p=f/count
 local t=math.floor(p*48+.5)%48
 local breath=idle and fx and f>=2 and f<=5
 local blink=idle and f==7
 local bob=0
 local lean=0
 local lag=0
 local hip=0
 local headX=0
 local air=false
 local function curve(values,q)
  local z=q*#values
  local m=math.floor(z)
  return at(values,m)+(at(values,m+1)-at(values,m))*(z-m)
 end
 local travelX=classic and sign*.68 or dx
 local travelY=classic and .6 or dy
 local pulse=p*2%1
 if not idle then
  bob=R(curve(run and {0,1,1,0,-1,-1,-1,0} or {0,1,1,0,0,0,0,0},pulse))
  air=run and pulse>=.66
  lean=run and R(dx*1.35) or 0
  if classic and run then lean=sign end
  -- Pelvis stays where it was. Bring the neckline over it.
  headX=study==2 and 0 or lean
  lean=0
  lag=fx and R(curve({0,-1,0,0,0,1,0,0},pulse)) or 0
 elseif fx then
  lag=f==4 and 1 or 0
 end
 local function band(i,x,y,X,Y,r)
  for yy=y,Y do
   local xx=R(x+(X-x)*(yy-y)/math.max(1,Y-y))
   row(i,xx-#r//2,yy,r)
  end
 end
 local function cycle(s)
  local nearSide=sign*(back and -1 or 1)
  return (p+(s==nearSide and 0 or .5))%1
 end
 for y=-2,1 do
  local w=(air and 6 or 8)-math.abs(y)*2
  for x=-w,w do dot(1,x,y,px.rgba(30,20,37,air and 36 or 59)) end
 end
 local width=at({3,3,3,1,1,1,3,3,3},a)
 local armwidth=at({6,6,5,3,1,3,5,6,6},a)
 local function leg(s)
  local i=s==1 and 8 or 5
  local x=-sign*s*width*(back and -1 or 1)
  if front then x=-s*width end
  joint(x,-13+bob,s==1)
  local y=s==-1 and -2 or -1
  local far=s==-1 and a>=2 and a<=6
  if idle then joint(x,-8,s==1) end
  if not idle then
   local q=cycle(s)
   local reach=run and 5 or 4
   local stride=curve(run and {5,3.125,1.25,-.625,-2.5,-4.375,-6,-6,-6,-5,-4,-2,0,2,4,5} or {4,3,2,1,0,-1,-2,-3,-4,-4,-3,-2,0,2,3,4},q)
   local lift=R(curve(run and {0,0,0,0,0,0,1,2,3,4,5,5,4,3,2,1} or {0,0,0,0,0,0,0,0,0,1,2,2,2,2,1,1},q))
   local bend=curve(run and {0,1,1,0,0,2,4,3} or {0,1,0,0,0,1,2,1},q)
   local foot=x+R(travelX*stride)
   local sole=y+R(travelY*.5*stride)-lift
   local knee=x+R(travelX*(stride*.46+bend))
   if a==0 or a==8 then
    -- Vertical legs stay on their own tracks, with a shorter raised calf.
    foot=x
    sole=-1+R(travelY*stride*.34)-R(lift*.62)
    knee=x
   elseif direct and (a==2 or a==6) then
    foot=x+R(travelX*stride*.52)
    knee=x+R(travelX*(stride*.25+bend*.55))
    sole=y+R(travelY*.59*stride)-R(lift*.8)
   elseif a==2 or a==6 then
    foot=x+R(travelX*stride*.80)
    knee=x+R(travelX*(stride*.42+bend*.66))
    if math.abs(knee)<2 then knee=x>0 and 2 or -2 end
    if math.abs(foot)<1 then foot=x>0 and 1 or -1 end
    sole=y+R(travelY*.47*stride)-R(lift*.82)
   end
   if classic then
    local lane=x<0 and -1 or 1
    foot=lane*math.max(2,math.abs(x)+lane*R(travelX*stride))
    knee=lane*math.max(2,lane*knee)
   end
   local ky=math.min(-8+bob+R(travelY*stride*.23),sole-4)
   if a==0 or a==8 then ky=-8+bob+R(travelY*stride*.18)-R(lift*.28) end
   joint(knee,ky,s==1)
   band(i,x,-13+bob,knee,ky,far and "acbbc" or "adbbc")
   row(i,knee-2,ky,far and "acbbc" or "abbcc")
   -- A compressed leg has more horizontal than vertical travel.
   -- Paint the heel back toward the knee instead of jumping a scanline.
   local calf=far and "feg" or "ehfg"
   band(i+1,knee,ky+1,foot,sole-2,calf)
   if math.abs(foot-knee)>sole-ky-2 then
    local steps=math.abs(foot-knee)
    for j=0,steps do
     local xx=R(knee+(foot-knee)*j/steps)
     local yy=R(ky+1+(sole-ky-3)*j/steps)
     if j>=1 and j<steps then
      stamp(i+1,xx,yy-1,far and {"f","e","g"} or {"h","e","g"})
      dot(i+1,xx,yy+1,"g")
     end
    end
   end
   if not far then row(i+1,knee-1,ky+1,"ihf") end
   local shape=back and {"gjjjg","gkkjg","aaaaa"} or {"gjjg.","gkjjg","aaaaa"}
   if lift>=2 then shape={"gjjg.","gkjg.","ajjg.",".aaa."}
   elseif q>.38 and q<.6 then shape={"gjjg.","akjjg",".aaaa"}
   elseif q<.08 then shape={"gjj.g","gkjja","aaaa."} end
   if a==0 then
    shape=lift>=2 and {"gjjjg","gkkjg",".aaa."} or {"gjjjg","gkkjg","ajjja"} 
    shape[3]=lift>=2 and ".aaa." or "aaaaa"
   elseif a==8 then
    shape=lift>=2 and {"gjjjg","ajjja","accca",".aaa."} or {"gkjjg","gjjjg","aaaaa"}
    if lift>=2 then shape[2]="ajjja" end
   end
   stamp(i+2,foot-2,sole-#shape+1,shape,flip)
   return
  end
  if a<=1 then
   for yy=-13,-1 do for xx=-6,6 do
    if (xx<1)==(s==1) then dot(i+(yy>=-4 and 2 or yy>=-6 and 1 or 0),torsoSign*xx,yy,sample(1,xx,yy)) end
   end end
  else
   stamp(i,x-2,-13,far and {"acbbc","acbbc","acbbc","acbbc",".cbbc",".cbbc",".cefg"} or {"addbc","adbbc","adbbc","abbbc","abbbc",".abbc",".afeg"})
   stamp(i+1,x-1,-7,far and {"efg","feg","feg","gjg"} or {"ehg","ihg","ehg","ejg"})
   stamp(i+2,x-2,y-2,back and {"gjjjg","gkkjg","aaaaa"} or {"gjjg.","gkjjg","aaaaa"},flip)
  end
 end
 leg(-1) leg(1)
 local bx=at({-4,-4,-4,-5,-6,-5,-3,-2,-2},a)
 if flip and not classic then bx=at({-4,-4,-5,-6,-7,-6,-5,-3,-2},a) end
 if classic and flip then bx=-1 end
 local hidden=flip and not classic and a>=3 and a<=5
 local by=-15+bob+lag
 stamp(hidden and 2 or 14,bx,by,rough and {"agggga","gSSkjg","gkkjjg","gRgtgg","gRRkjg","gkjjRg","aaggaa"} or {"gjjjgg","kkkkjg","jkkjjg","gggtjg","gjjkjg","gjjjfg","agggga"})
 -- One stepped fold, a continuous waistband, and a shaded side panel.
 local w=at({6,6,5,5,4,5,5,6,6},a)
 for yy=-23,-12 do
  local r=w-(yy==-23 and 2 or yy==-22 and 1 or yy>=-14 and 1 or 0)
  for xx=-r,r do
   local k=xx< -1 and yy<=-19 and "o" or xx>=r-2 and "m" or "l"
   if yy==-23 then k=math.abs(xx)<3 and (back and "p" or "f") or "o" end
   if yy==-22 and math.abs(xx-R(dx))<2 then k=back and "m" or "h" end
   if yy==-21 and math.abs(xx-R(dx))<2 then k="m" end
   if yy==-18 and xx< -3 then k="o" end
   if yy==-16 and xx>=1 or yy==-15 and xx>=-1 or yy==-13 then k="m" end
   if yy==-12 then k="p" end
   dot(yy==-12 and 12 or 11,xx,yy+bob,k)
  end
 end
 row(11,-w+1,-22+bob,"noo")
 row(11,-w+1,-14+bob,"ool")
 if rough then
  -- Faded yoke, sailcloth mend, long split shirttail with two depths.
  local salt=clay and "V" or "U"
  row(11,-w+1,-22+bob,salt..salt..salt.."o")
  stamp(11,w-4,-18+bob,{"pmmm","mRSk","mRRk","mppp"})
  stamp(12,-w,-13+bob,{"mlllm","molmm","mlmp.","mlp..","pp..."})
  stamp(12,w-3,-13+bob,{"mlmm","mlmp",".mlp",".pp."})
 end
 local anchor=at({4,4,4,3,2,0,-2,-4,-5},a)
 if flip and not classic then anchor=at({4,4,2,0,-3,-4,-5,-5,-5},a) end
 if classic then anchor=4*sign end
 for y=-23+bob,by+1 do
  local u=(y+23-bob)/(by+24-bob)
  row(13,R((anchor+lean)*(1-u)+(bx+2)*u),y,y==-20+bob and "tg" or "kjg")
 end

 -- Authored contact, load, pass and lift keys. Columns are elbow and wrist.
 local walkKeys={{-2,5,-3,9},{-2,5,-2,9},{0,5,1,10},{1,5,3,9},{2,5,4,8},{2,5,3,9},{0,5,0,10},{-1,5,-2,10}}
 local runKeys={{-5,4,-2,7},{-4,5,-1,8},{-2,5,2,7},{1,5,5,4},{2,4,5,2},{2,5,5,3},{0,5,4,6},{-3,5,1,8}}
 local function arm(s)
  local near=s==1
  local i=near and 15 or 3
  local side=-s*sign*(back and -1 or 1)
  if front then side=-s end
  local spread=at({6,6,4,2,0,2,4,6,6},a)
  local q=cycle(s)
  local function key(col)
   local vals={}
   for j,v in ipairs(run and runKeys or walkKeys) do vals[j]=v[col] end
   return curve(vals,q)
  end
  local drive=classic and .42*sign or dx
  local x=side*spread-(study==2 and not idle and R(drive) or 0)
  if not near and spread>=4 then x=x+side end
  if not near and spread==4 then x=x+side end
  if not idle and spread<=4 then x=x+R(drive*key(1)*.12) end
  local y=-22+bob-(breath and near and 1 or 0)
  if spread<=4 and not near then y=y-1 end
  local ex,ey,wx,wy=x,y+5,x,y+10
  if not idle then
   ex=x+R(drive*key(1))
   ey=y+R(key(2))
   wx=x+R(drive*key(3))
   wy=y+R(key(4)+dy*math.min(1,math.max(-1,key(3)*.25)))
   if spread==6 then
    ex=side*math.max(6,side*ex)
    wx=side*math.max(5,side*wx)
    if run then wx=side*(key(3)>2 and 5 or 7) end
   elseif spread==4 then
    if run and key(3)>4 then wy=math.max(y+2,wy) end
    if not near and key(3)*side*drive>0 then wx=wx+side end
    -- The trailing far hand recedes behind the rib cage in a front three-quarter view.
    if not near and not back and run and (q<=.13 or q>=.94) then
     ex=sign*math.min(2,sign*ex)
     wx=sign*math.min(3,sign*wx)
     wy=y+6
    end
    if near and back and run and (q<.25 or q>.76) then
     wx=sign*math.max(4,sign*wx)
     wy=math.min(wy,y+6)
    end
    if run and near and not back then
     -- On the catch keep the thumb clear of the strap. On recovery clear the pouch.
     wx=sign*math.min(-1,sign*wx)
     if q<.24 or q>.8 then wy=math.min(wy,y+7) end
    end
   end
  end
  joint(x,y,near) joint(ex,ey,near)
  if not near and spread==6 and idle then wx=x+side end
  local lit=near or spread==6 and side<0
  local cap=lit and {"..no.",".nool","oollm"} or {".olm.","olmmm","llmmp"}
  band(i,x,y+1,ex,ey,lit and "oollm" or "ollmp")
  stamp(i,x-2,y,cap,side>0)
  row(i,ex-2,ey-1,lit and "ollmm" or "lmmmp")
  row(i,ex-2,ey,lit and "nnolp" or "oolmp")
  if near and spread<6 then
   -- Avoid a straight dark edge protruding past a bent elbow.
   local edge=R((2*x+ex)/3)
   dot(i,edge+2*sign,y+2,"m")
   dot(i,R((x+ex)/2)+2*sign,y+3,"p")
  end
  if rough then
   local salt=clay and "V" or "U"
   row(i,x-1,y+1,lit and salt..salt.."o" or "olp",side>0)
   if side*sign<0 then
    -- Short, torn sleeve. Retain the upper arm under the cut.
    for yy=y+2,ey do
     for xx=-15,15 do im[i]:drawPixel(24+xx,40+yy,0) end
     local cx=R(x+(ex-x)*(yy-y)/(ey-y))
     row(i,cx-1,yy,lit and "hef" or "efg")
     if yy==y+2 then row(i,cx-2,yy,lit and "omhep" or "mlefp",flip) end
    end
   else
    row(i,ex-3,ey-1,lit and "moonlmp" or "mmlmmpp")
    row(i,ex-2,ey,lit and "oomlp" or "mlmpp",flip)
    row(i,ex-1,ey+1,"mppl",flip)
   end
  end
  local len=math.max(1,math.abs(wx-ex),math.abs(wy-ey-1))
  for j=0,len do
   local u=j/len
   local xx=R(ex+(wx-ex)*u)
   local yy=R(ey+1+(wy-ey-1)*u)
   if math.abs(wx-ex)>math.abs(wy-ey) then
    stamp(i+1,xx,yy-1,lit and {"h","e","g"} or {"e","f","g"})
   else
    row(i+1,xx-1,yy,lit and "ihg" or "efg")
   end
  end
  local hx,hy=wx,wy+1
  local hand=near and 23 or 22
  local pattern=lit and {"ihe","efg",".g."} or {"hef","efg",".g."}
  if run and study~=1 then
   local dir=wx>ex and 1 or wx<ex and -1 or 0
   if math.abs(wx-ex)>=2 then
    hx=wx+dir
    hy=wy+(wy>ey+2 and 1 or wy<ey-1 and -1 or 0)
    pattern=lit and {"ihf","heg","fgg"} or {"hef","efg","fgg"}
    if wy<ey then pattern=lit and {".ih","hhe","fgf"} or {".he","hef","gff"} end
   else
    hy=wy+(wy<ey and -1 or 1)
    pattern=lit and {"ihf","heg","fg."} or {"hef","efg","fg."}
   end
   if spread==4 and not back and near and q>=.32 and q<=.66 then
    hx=sign*math.min(0,hx*sign)
    hy=math.max(y+2,hy)
    -- Separate the curled knuckles from the leather at the apex.
    if q>=.43 and q<=.57 then
     pattern={".ii","hhe","fga"}
     dot(hand,hx+2*sign,hy,"p")
     dot(hand,hx+sign,hy-2,"p")
    else
     pattern={"ihf","heg","gga"}
    end
   end
   stamp(hand,hx-1,hy-1,pattern,dir<0)
  else
   stamp(hand,hx-1,hy-1,pattern)
  end
  if near and hx>=bx-1 and hx<=bx+6 and hy>=by-1 and hy<=by+6 then
   row(hand,hx-1,hy+1,"gaa")
   dot(hand,hx-1,hy,"f")
  end
  mark(wx,wy) mark(hx,hy)
  guides:drawPixel(24+wx,40+wy,px.rgba(244,245,251,255))
  guides:drawPixel(24+hx,40+hy,px.rgba(255,191,35,255))
 end
 arm(-1) arm(1)
 local function face(x,y,k,i)
  dot(i,(front and y<=2 and x or sign*x)+headX,y-32+bob,k)
 end
 -- Hair has no warm scalp key. Use a dark aubergine crown and a broken lit ridge.
 local crown=false and {"...rrsss","..Drrssrsa",".Drrssrsrsa",".rssrrssrsa"} or {"....rrss","..Drrssrsa",".rrssrrsrsa",".assrrssssa"}
 local locks={".assfrhhisa",".asssrhiifa",".asssrhihfa",".asssrhhifa",".assssrhifa",".assssrrhfa",".assssrrssa",".assssrrssa",".assssrsssa"}
 local cheeks={".afehhihefa",".afehhhiife",".asfeehhehe",".asfeehhiie",".asfeehhhie",".asssefehi",".asssseefh",".assssssee","..sssssssa"}
 local brows={
  {".aeWPihWPfa",".afeWPhhWPa",".asfWPhhWPa",".asfefWIPfa",".asfefWIPfa",".asssfefWPa"},
  {".aeWPeiPWfa",".afeWPeiPWa",".asfeWPehPa",".asfefWLPfa",".asfefWLPfa",".asssfefWPa"},
  {".aeWPihPWfa",".afeWPeiPfa",".asfeWIPefa",".asfefWIPfa",".asfefWIPfa",".asssfefWPa"}}
 local jaw={
  {"..afseeesfa","...srrsrs","....assa"},
  {"..afseesffa","...srrsrsaa","....assra"},
  {"..assfseefa","...asrrsrsa",".....assaa"},
  {"..assfseefa","...assrrsa",".....assa"},
  {"..assfseefa","...assrrsa",".....assa"},
  {"...assfeff","....ssrsfa","....efaa"}}
 for j,line in ipairs(heads[a+1]) do
  if j<=4 then line=crown[j]
  elseif j==5 then line=locks[a+1]
  elseif j==6 and a<=5 then line=brows[eye+1][a+1]
  elseif j==7 then line=cheeks[a+1]
   if false and not clay and a<=4 then line=line:gsub("fe","ss",1) end
  elseif j>=8 and a<=5 then
   line=jaw[a+1][j-7]
   if clay then
    line=at({"...fehhhee","....eehhe","....feeg"},j-8)
    if a==0 then line=at({"..afehhhef","...feeeef","....fggf"},j-8) end
   elseif false then
    if j==8 then line=line:gsub("ee","sr") end
    if j==10 then line=at({"...asrsra","....asrsaa","....asrsaa","....asrsa","....asrsa","....efaa"},a) end
   end
  end
  for u=1,#line do
   local k=line:sub(u,u)
   local isEye=k:match("[WIPL]")
   local layer=isEye and 19 or (j<=4 or j<=7 and k=="s") and 20 or j>7 and not clay and a<=5 and 18 or 17
   face(u-6,j-1,isEye and blink and "f" or k,layer)
  end
 end
 if clay then
  local tail=at({-4,-6,-8,-8,-8,-7,-6,-5,-4},a)
  if classic then tail=-7 end
  local yy=-31+bob+(fx and not idle and pulse>.28 and pulse<.6 and 1 or 0)
  local rows={"..rDa",".rssa","rssa.","ssa..","sa...","a...."}
  for j,line in ipairs(rows) do for u=1,#line do
   local x=tail+u-1+(j>3 and lag or 0)
   local tx=sign*x
   if a==0 then tx=math.max(-4,x) end
   if a>=7 then tx=x+(flip and a==7 and 2 or 0) end
   dot(21,tx+headX,yy+j-1,line:sub(u,u))
  end end
 end
 return im,guides
end
local function pose(clay,d,kind,f,count,fx,eye,rough,direct,study)
 local im={}
 local function dot(i,x,y,k)
  if not k or k=="." or k==" " then return end
  if clay and type(k)=="string" then k=({l="v",m="w",n="x",o="y",p="z"})[k] or k end
  if not im[i] then im[i]=Image(48,48,ColorMode.RGB) end
  im[i]:drawPixel(24+R(x),40+R(y),type(k)=="number" and k or assert(pal[k],k))
 end
 local function row(i,x,y,s,flip)
  for j=1,#s do dot(i,x+(flip and #s-j or j-1),y,s:sub(j,j)) end
 end
 local function stamp(i,x,y,t,flip)
  for j,s in ipairs(t) do row(i,x,y+j-1,s,flip) end
 end
 local function sample(i,x,y)
  local c=src.layers[i]:cel(clay and 3 or 1)
  local u,v=x+20-c.position.x,y+40-c.position.y
  if u>=0 and v>=0 and u<c.image.width and v<c.image.height then return keys[c.image:getPixel(u,v)] end
 end
 local guides=Image(48,48,ColorMode.RGB)
 local function joint(x,y,near)
  mark(x,y)
  local c=near and px.rgba(53,255,235,255) or px.rgba(255,66,133,255)
  guides:drawPixel(24+x,40+y,c)
 end
 local classic=d>=16
 local flip=d>0 and d<8 or d==17
 local sign=flip and -1 or 1
 local front=d==0 or d==1 or d==15
 local torsoSign=front and 1 or sign
 local a=classic and 1 or math.min(d,16-d)
 local dx=sign*math.sin(a*math.pi/8)
 local dy=math.cos(a*math.pi/8)
 local back=a>4
 local idle=kind==0
 local run=kind==2
 local p=f/count
 local t=math.floor(p*48+.5)%48
 local breath=idle and fx and f>=2 and f<=5
 local blink=idle and f==7
 local bob=0
 local lean=0
 local lag=0
 local hip=0
 local headX=0
 local air=false
 local function curve(values,q)
  local z=q*#values
  local m=math.floor(z)
  return at(values,m)+(at(values,m+1)-at(values,m))*(z-m)
 end
 local travelX=classic and sign*.68 or dx
 local travelY=classic and .6 or dy
 local pulse=p*2%1
 if not idle then
  bob=R(curve(run and {0,1,1,0,-1,-1,-1,0} or {0,1,1,0,0,0,0,0},pulse))
  air=run and pulse>=.66
  lean=run and R(dx*1.35) or 0
  if classic and run then lean=sign end
  -- Pelvis stays where it was. Bring the neckline over it.
  headX=0 -- keep the head above the hips across instant reversals
  lean=0
  lag=fx and R(curve({0,-1,0,0,0,1,0,0},pulse)) or 0
 elseif fx then
  lag=f==4 and 1 or 0
 end
 local function band(i,x,y,X,Y,r)
  for yy=y,Y do
   local xx=R(x+(X-x)*(yy-y)/math.max(1,Y-y))
   row(i,xx-#r//2,yy,r)
  end
 end
 local function cycle(s)
  local nearSide=sign*(back and -1 or 1)
  return (p+(s==nearSide and 0 or .5))%1
 end
 for y=-2,1 do
  local w=(air and 6 or 8)-math.abs(y)*2
  for x=-w,w do dot(1,x,y,px.rgba(30,20,37,air and 36 or 59)) end
 end
 local width=at({3,3,3,1,1,1,3,3,3},a)
 local armwidth=at({6,6,5,3,1,3,5,6,6},a)
 local function leg(s)
  local i=s==1 and 8 or 5
  local x=-sign*s*width*(back and -1 or 1)
  if front then x=-s*width end
  joint(x,-13+bob,s==1)
  local y=s==-1 and -2 or -1
  local far=s==-1 and a>=2 and a<=6
  if idle then joint(x,-8,s==1) end
  if not idle then
   local q=cycle(s)
   local reach=run and 5 or 4
   local stride=curve(run and {5,3.125,1.25,-.625,-2.5,-4.375,-6,-6,-6,-5,-4,-2,0,2,4,5} or {4,3,2,1,0,-1,-2,-3,-4,-4,-3,-2,0,2,3,4},q)
   local lift=R(curve(run and {0,0,0,0,0,0,1,2,3,4,5,5,4,3,2,1} or {0,0,0,0,0,0,0,0,0,1,2,2,2,2,1,1},q))
   local bend=curve(run and {0,1,1,0,0,2,4,3} or {0,1,0,0,0,1,2,1},q)
   local foot=x+R(travelX*stride)
   local sole=y+R(travelY*.5*stride)-lift
   local knee=x+R(travelX*(stride*.46+bend))
   if a==0 or a==8 then
    -- Vertical legs stay on their own tracks, with a shorter raised calf.
    foot=x
    sole=-1+R(travelY*stride*(a==8 and .45 or .34))-R(lift*.62)
    knee=x
   elseif direct and (a==2 or a==6) then
    foot=x+R(travelX*stride*.52)
    knee=x+R(travelX*(stride*.25+bend*.55))
    sole=y+R(travelY*.59*stride)-R(lift*.8)
   elseif a==2 or a==6 then
    foot=x+R(travelX*stride*.80)
    knee=x+R(travelX*(stride*.42+bend*.66))
    if math.abs(knee)<2 then knee=x>0 and 2 or -2 end
    if math.abs(foot)<1 then foot=x>0 and 1 or -1 end
    sole=y+R(travelY*.47*stride)-R(lift*.82)
   end
   if classic then
    local lane=x<0 and -1 or 1
    foot=lane*math.max(2,math.abs(x)+lane*R(travelX*stride))
    knee=lane*math.max(2,lane*knee)
   end
   local ky=math.min(-8+bob+R(travelY*stride*.23),sole-4)
   if a==0 or a==8 then ky=math.min(sole-4,-8+bob+R(travelY*stride*.18)-R(lift*.28)) end
   joint(knee,ky,s==1)
   band(i,x,-13+bob,knee,ky,far and "acbbc" or "adbbc")
   row(i,knee-2,ky,far and "acbbc" or "abbcc")
   -- A compressed leg has more horizontal than vertical travel.
   -- Paint the heel back toward the knee instead of jumping a scanline.
   local calf=far and "feg" or "ehfg"
   band(i+1,knee,ky+1,foot,sole-2,calf)
   if math.abs(foot-knee)>sole-ky-2 then
    local steps=math.abs(foot-knee)
    for j=0,steps do
     local xx=R(knee+(foot-knee)*j/steps)
     local yy=R(ky+1+(sole-ky-3)*j/steps)
     if j>=1 and j<steps then
      stamp(i+1,xx,yy-1,far and {"f","e","g"} or {"h","e","g"})
      dot(i+1,xx,yy+1,"g")
     end
    end
   end
   if not far then row(i+1,knee-1,ky+1,"ihf") end
   local shape=back and {"gjjjg","gkkjg","aaaaa"} or {"gjjg.","gkjjg","aaaaa"}
   if lift>=2 then shape={"gjjg.","gkjg.","ajjg.",".aaa."}
   elseif q>.38 and q<.6 then shape={"gjjg.","akjjg",".aaaa"}
   elseif q<.08 then shape={"gjj.g","gkjja","aaaa."} end
   if a==0 then
    shape=lift>=2 and {"gjjjg","gkkjg",".aaa."} or {"gjjjg","gkkjg","ajjja"} 
    shape[3]=lift>=2 and ".aaa." or "aaaaa"
   elseif a==8 then
    shape=lift>=2 and {"gjjjg","ajjja","accca",".aaa."} or {"gjkjg","gjjjg","aaaaa"}
    if lift>=2 then shape[2]="ajjja" end
   end
   stamp(i+2,foot-2,sole-#shape+1,shape,a~=8 and flip)
   return
  end
  if a<=1 then
   for yy=-13,-1 do for xx=-6,6 do
    if (xx<1)==(s==1) then dot(i+(yy>=-4 and 2 or yy>=-6 and 1 or 0),torsoSign*xx,yy,sample(1,xx,yy)) end
   end end
  else
   stamp(i,x-2,-13,far and {"acbbc","acbbc","acbbc","acbbc",".cbbc",".cbbc",".cefg"} or {"addbc","adbbc","adbbc","abbbc","abbbc",".abbc",".afeg"})
   stamp(i+1,x-1,-7,far and {"efg","feg","feg","gjg"} or {"ehg","ihg","ehg","ejg"})
   stamp(i+2,x-2,y-2,back and {"gjjjg","gkkjg","aaaaa"} or {"gjjg.","gkjjg","aaaaa"},flip)
  end
 end
 leg(-1) leg(1)
 local bx=at({-4,-4,-4,-5,-6,-5,-3,-2,-2},a)
 if flip and not classic then bx=at({-4,-4,-5,-6,-7,-6,-5,-3,-2},a) end
 if classic and flip then bx=-1 end
 local hidden=flip and not classic and a>=3 and a<=5
 local by=-15+bob+lag
 stamp(hidden and 2 or 14,bx,by,rough and {"agggga","gSSkjg","gkkjjg","gRgtgg","gRRkjg","gkjjRg","aaggaa"} or {"gjjjgg","kkkkjg","jkkjjg","gggtjg","gjjkjg","gjjjfg","agggga"})
 -- One stepped fold, a continuous waistband, and a shaded side panel.
 local w=at({6,6,5,5,4,5,5,6,6},a)
 for yy=-23,-12 do
  local r=w-(yy==-23 and 2 or yy==-22 and 1 or yy>=-14 and 1 or 0)
  for xx=-r,r do
   local k=xx< -1 and yy<=-19 and "o" or xx>=r-2 and "m" or "l"
   if yy==-23 then k=math.abs(xx)<3 and (back and "p" or "f") or "o" end
   if yy==-22 and math.abs(xx-R(dx))<2 then k=back and "m" or "h" end
   if yy==-21 and math.abs(xx-R(dx))<2 then k="m" end
   if yy==-18 and xx< -3 then k="o" end
   if yy==-16 and xx>=1 or yy==-15 and xx>=-1 or yy==-13 then k="m" end
   if yy==-12 then k="p" end
   dot(yy==-12 and 12 or 11,xx,yy+bob,k)
  end
 end
 row(11,-w+1,-22+bob,"noo")
 row(11,-w+1,-14+bob,"ool")
 if rough then
  -- Faded yoke, sailcloth mend, long split shirttail with two depths.
  local salt=clay and "V" or "U"
  row(11,-w+1,-22+bob,salt..salt..salt.."o")
  stamp(11,w-4,-18+bob,{"pmmm","mRSk","mRRk","mppp"})
  stamp(12,-w,-13+bob,{"mlllm","molmm","mlmp.","mlp..","pp..."})
  stamp(12,w-3,-13+bob,{"mlmm","mlmp",".mlp",".pp."})
 end
 local anchor=at({4,4,4,3,2,0,-2,-4,-5},a)
 if flip and not classic then anchor=at({4,4,2,0,-3,-4,-5,-5,-5},a) end
 if classic then anchor=4*sign end
 for y=-23+bob,by+1 do
  local u=(y+23-bob)/(by+24-bob)
  row(13,R((anchor+lean)*(1-u)+(bx+2)*u),y,y==-20+bob and "tg" or "kjg")
 end

 -- Authored contact, load, pass and lift keys. Columns are elbow and wrist.
 local walkKeys={{-2,5,-3,9},{-2,5,-2,9},{-1,5,0,10},{1,5,2,9},{2,5,4,8},{1,5,3,9},{0,5,1,10},{-1,5,-1,10}}
 local runKeys={{-4,4,-1,7},{-3,5,0,7},{-2,5,2,6},{0,5,4,4},{1,4,5,2},{1,5,5,3},{0,5,3,5},{-2,5,1,7}}
 local function arm(s)
  local near=s==1
  local i=near and 15 or 3
  local side=-s*sign*(back and -1 or 1)
  if front then side=-s end
  local spread=at({6,6,4,2,0,2,4,6,6},a)
  local q=cycle(s)
  local function key(col)
   local vals={}
   for j,v in ipairs(run and runKeys or walkKeys) do vals[j]=v[col] end
   return curve(vals,q)
  end
  local drive=classic and .42*sign or dx
  local x=side*spread-(not idle and run and R(drive) or 0)-(study==2 and not idle and R(drive) or 0)
  if not near and spread>=4 then x=x+side end
  if not near and spread==4 then x=x+side end
  -- No per-frame shoulder translation: the socket remains on the torso.
  local y=-22+bob-(breath and near and 1 or 0)
  if spread<=4 and not near then y=y-1 end
  local ex,ey,wx,wy=x,y+5,x,y+10
  if not idle then
   ex=x+R(drive*key(1))
   ey=y+R(key(2))
   wx=x+R(drive*key(3))
   wy=y+R(key(4)+dy*math.min(1,math.max(-1,key(3)*.25)))
   if a==8 then
    -- North gait: both arms stay in parallel lanes; the hand rises with the catch.
    ex=x; wx=x; ey=y+R(key(2)); wy=y+R(key(4)-key(3)*.35)
   elseif spread==6 then
    ex=side*math.max(6,side*ex)
    wx=side*math.max(5,side*wx)
    if run then wx=side*math.max(5,math.min(8,side*wx)) end
   elseif spread==4 then
    if run and key(3)>4 then wy=math.max(y+2,wy) end
    if not near and key(3)*side*drive>0 then wx=wx+side end
    -- The trailing far hand recedes behind the rib cage in a front three-quarter view.
    if not near and not back and run and (q<=.13 or q>=.94) then
     ex=sign*math.min(2,sign*ex)
     wx=sign*math.min(3,sign*wx)
     wy=y+6
    end
    if near and back and run and (q<.25 or q>.76) then
     wx=sign*math.max(4,sign*wx)
     wy=math.min(wy,y+6)
    end
    if run and near and not back then
     -- On the catch keep the thumb clear of the strap. On recovery clear the pouch.
     wx=sign*math.min(-1,sign*wx)
     if q<.24 or q>.8 then wy=math.min(wy,y+7) end
    end
   end
  end
  joint(x,y,near) joint(ex,ey,near)
  if not near and spread==6 and idle then wx=x+side end
  local lit=near or spread==6 and side<0
  local cap=lit and {"..no.",".nool","oollm"} or {".olm.","olmmm","llmmp"}
  band(i,x,y+1,ex,ey,lit and "oollm" or "ollmp")
  stamp(i,x-2,y,cap,side>0)
  row(i,ex-2,ey-1,lit and "ollmm" or "lmmmp")
  row(i,ex-2,ey,lit and "nnolp" or "oolmp")
  if near and spread<6 then
   -- Avoid a straight dark edge protruding past a bent elbow.
   local edge=R((2*x+ex)/3)
   dot(i,edge+2*sign,y+2,"m")
   dot(i,R((x+ex)/2)+2*sign,y+3,"p")
  end
  if rough then
   local salt=clay and "V" or "U"
   row(i,x-1,y+1,lit and salt..salt.."o" or "olp",side>0)
   if side*sign<0 then
    -- Short, torn sleeve. Retain the upper arm under the cut.
    for yy=y+2,ey do
     for xx=-15,15 do im[i]:drawPixel(24+xx,40+yy,0) end
     local cx=R(x+(ex-x)*(yy-y)/(ey-y))
     row(i,cx-1,yy,lit and "hef" or "efg")
     if yy==y+2 then row(i,cx-2,yy,lit and "omhep" or "mlefp",flip) end
    end
   else
    row(i,ex-3,ey-1,lit and "moonlmp" or "mmlmmpp")
    row(i,ex-2,ey,lit and "oomlp" or "mlmpp",flip)
    row(i,ex-1,ey+1,"mppl",flip)
   end
  end
  local len=math.max(1,math.abs(wx-ex),math.abs(wy-ey-1))
  for j=0,len do
   local u=j/len
   local xx=R(ex+(wx-ex)*u)
   local yy=R(ey+1+(wy-ey-1)*u)
   if math.abs(wx-ex)>math.abs(wy-ey) then
    stamp(i+1,xx,yy-1,lit and {"h","e","g"} or {"e","f","g"})
   else
    row(i+1,xx-1,yy,lit and "ihg" or "efg")
   end
  end
  local hand=near and 23 or 22
  local vx,vy=wx-ex,wy-ey
  -- A single small VF05-inspired hand cluster, oriented with the forearm.
  -- The closed fist is centered at the wrist endpoint, with one leading knuckle.
  local hx,hy=wx,wy
  if math.abs(vx)>math.abs(vy) then hx=wx+(vx>0 and 1 or -1)
  else hy=wy+(vy<0 and -1 or 1) end
  local pattern
  if run and study~=1 then
   pattern=lit and {".ih","hhe","fgg"} or {".he","hee","fgg"}
   if math.abs(vx)<=math.abs(vy) then pattern=lit and {".i.","hhe","fgg"} or {".h.","hee","fgg"} end
  else
   pattern=lit and {".h.","hef",".g."} or {".e.","efg",".g."}
  end
  stamp(hand,hx-1,hy-1,pattern,vx<0)
  -- Keep wrist and fist continuous even when rounded endpoints lie diagonally.
  dot(i+1,wx,wy,lit and "h" or "e")
  dot(hand,hx,hy,lit and "h" or "e")
  mark(wx,wy) mark(hx,hy)
  guides:drawPixel(24+wx,40+wy,px.rgba(244,245,251,255))
  guides:drawPixel(24+hx,40+hy,px.rgba(255,191,35,255))
 end
 arm(-1) arm(1)
 local function face(x,y,k,i)
  dot(i,(front and y<=2 and x or sign*x)+headX,y-32+bob,k)
 end
 -- Hair has no warm scalp key. Use a dark aubergine crown and a broken lit ridge.
 local crown={"...rrssr...","..Drrssrs..",".rrssrrsra.",".assrrsssa."}
 local locks={".assfrhhisa",".asssrhiifa",".asssrhihfa",".asssrhhifa",".assssrhifa",".assssrrhfa",".assssrrssa",".assssrrssa",".assssrsssa"}
 local cheeks={".afehhihefa",".afehhhiife",".asfeehhehe",".asfeehhiie",".asfeehhhie",".asssefehi",".asssseefh",".assssssee","..sssssssa"}
 local brows={
  {".aeWPihWPfa",".afeWPhhWPa",".asfWPhhWPa",".asfefWIPfa",".asfefWIPfa",".asssfefWPa"},
  {".aeWPeiPWfa",".afeWPeiPWa",".asfeWPehPa",".asfefWLPfa",".asfefWLPfa",".asssfefWPa"},
  {".aeWPihPWfa",".afeWPeiPfa",".asfeWIPefa",".asfefWIPfa",".asfefWIPfa",".asssfefWPa"}}
 local jaw={
  {"..afseeesfa","...srrsrs","....assa"},
  {"..afseesffa","...srrsrsaa","....assra"},
  {"..assfseefa","...asrrsrsa",".....assaa"},
  {"..assfseefa","...assrrsa",".....assa"},
  {"..assfseefa","...assrrsa",".....assa"},
  {"...assfeff","....ssrsfa","....efaa"}}
 for j,line in ipairs(heads[a+1]) do
  if j<=4 then line=crown[j]
  elseif j==5 then line=locks[a+1]
  elseif j==6 and a<=5 then line=brows[eye+1][a+1]
  elseif j==7 then line=cheeks[a+1]
   if false and not clay and a<=4 then line=line:gsub("fe","ss",1) end
  elseif j>=8 and a<=5 then
   line=jaw[a+1][j-7]
   if clay then
    line=at({"...fehhhee","....eehhe","....feeg"},j-8)
    if a==0 then line=at({"..afehhhef","...feeeef","....fggf"},j-8) end
   elseif false then
    if j==8 then line=line:gsub("ee","sr") end
    if j==10 then line=at({"...asrsra","....asrsaa","....asrsaa","....asrsa","....asrsa","....efaa"},a) end
   end
  end
  for u=1,#line do
   local k=line:sub(u,u)
   local isEye=k:match("[WIPL]")
   local layer=isEye and 19 or (j<=4 or j<=7 and k=="s") and 20 or j>7 and not clay and a<=5 and 18 or 17
   face(u-6,j-1,isEye and blink and "f" or k,layer)
  end
 end
 if clay then
  local tail=at({-4,-6,-8,-8,-8,-7,-6,-5,-4},a)
  if classic then tail=-7 end
  local yy=-31+bob+(fx and not idle and pulse>.28 and pulse<.6 and 1 or 0)
  local rows={"..rDa",".rssa","rssa.","ssa..","sa...","a...."}
  for j,line in ipairs(rows) do for u=1,#line do
   local x=tail+u-1+(j>3 and lag or 0)
   local tx=sign*x
   if a==0 then tx=math.max(-4,x) end
   if a>=7 then tx=x+(flip and a==7 and 2 or 0) end
   dot(21,tx+headX,yy+j-1,line:sub(u,u))
  end end
 end
 return im,guides
end

local dest=io.open("qa/marks.json","w")
dest:write("{")
for mode,key in ipairs({"A","B","restore","upright","direct"}) do
 for _,fx in ipairs({true,false}) do
  if mode~=1 or not fx then dest:write(",") end
  dest:write('"',key,fx and "" or "q",'":[')
  local total=0
  local function add(d,k,f,count)
   points={}
   local fn=mode==1 and old or pose
   fn(false,d,k,f,count,fx,0,false,mode==5,mode==3 and 1 or mode==4 and 2 or 0)
   assert(#points==(24))
   if total>0 then dest:write(",") end
   dest:write("[",table.concat(points,","),"]")
   total=total+1
  end
  for d=0,17 do
   for j,count in ipairs({8,8,12,16,8,12,16}) do
    for f=0,count-1 do add(d,j==1 and 0 or j<=4 and 1 or 2,f,count) end
   end
  end
  for i=0,21 do add(i<16 and i or i<19 and 14 or 12,0,0,8) end
  assert(total==1462)
  dest:write("]")
  print(key,fx,total)
 end
end
dest:write("}") dest:close()
