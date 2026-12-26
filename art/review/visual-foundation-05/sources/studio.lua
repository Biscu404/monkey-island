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
local names={"Ground","Far bag","Far sleeve","Far hand","Far thigh","Far calf","Far boot","Near thigh","Near calf","Near boot","Linen","Hem","Leather strap","Hip pouch","Near sleeve","Near hand","Neck and face","Beard","Bright eyes","Hair","Tie and ponytail"}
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
local function pose(clay,d,kind,f,count,fx,eye)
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
  dot(i,(front and y<=2 and x or sign*x)+headX,y-32+bob,k)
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
local function flat(ims)
 local out=Image(48,48,ColorMode.RGB)
 for i=1,#names do if ims[i] then out:drawImage(ims[i]) end end
 return out
end
local page=Image(48*8,48*4,ColorMode.RGB)
for j=0,1 do for d=0,15 do page:drawImage(flat(pose(j==1,d,0,0,8,true,0)),Point(d%8*48,(j*2+d//8)*48)) end end
page:resize{width=1536,height=768}
page:saveAs("qa/angles.png")
local sheet=Image(48*8,48*8,ColorMode.RGB)
for j,d in ipairs({16,12,2,8}) do for k=1,2 do for f=0,7 do
 sheet:drawImage(flat(pose(false,d,k,f,8,true,1)),Point(f*48,((j-1)*2+k-1)*48))
end end end
sheet:resize{width=1152,height=1152}
sheet:saveAs("qa/gait.png")
local function produce(clay)
 local id=clay and "Clay" or "Teal"
 local sheet=Image(24*48,61*48,ColorMode.RGB)
 local plain=Image(sheet.spec)
 local function put(idx,img,target)
  target:drawImage(img,Point(idx%24*48,idx//24*48))
 end
 local function get(idx)
  return Image(sheet,Rectangle(idx%24*48,idx//24*48,48,48))
 end
 local function doc(title,content)
  local s=Sprite(48,48,ColorMode.RGB)
  local layers={}
  for i,name in ipairs(names) do layers[i]=i==1 and s.layers[1] or s:newLayer() layers[i].name=name end
  local index={}
  local function add(idx,d,k,f,count,ms,eye)
   local frame=#index==0 and s.frames[1] or s:newEmptyFrame()
   frame.duration=ms/1000
   local ims=pose(clay,d,k,f,count,true,eye or 1)
   for i,im in pairs(ims) do
    local bounds=im:shrinkBounds()
    assert(bounds.x>0 and bounds.y>0 and bounds.x+bounds.width<48 and bounds.y+bounds.height<48)
    s:newCel(layers[i],frame,Image(im,bounds),Point(bounds.x,bounds.y))
   end
   put(idx,flat(ims),sheet)
   put(idx,flat(pose(clay,d,k,f,count,false,eye or 1)),plain)
   index[#index+1]=idx
  end
  local function tag(n,label)
   local g=s:newTag(#index-n+1,#index) g.name=label
  end
  content(add,tag)
  local path="sources/"..id.."-"..title..".aseprite"
  s:saveAs(path) s:close()
  local opened=app.open(path)
  assert(#opened.frames==#index)
  for j,idx in ipairs(index) do
   local im=Image(48,48,ColorMode.RGB)
   im:drawSprite(opened,j)
   assert(im:isEqual(get(idx)),title.." "..j)
  end
  print(id,title,"reopen PASS",#index,#opened.layers,#opened.tags)
  opened:close()
 end
 doc("Compass",function(add,tag)
  for i=0,15 do add(1440+i,i,0,0,8,105) end tag(16,"Clockwise incl. pivots")
  for i=0,2 do add(1456+i,12,0,0,8,600,i) end tag(3,"Iris tests")
 end)
 local function cycles(title,list)
  doc(title,function(add,tag)
   for _,d in ipairs(list) do
    local idx=d*80
    for j,count in ipairs({8,8,12,16,8,12,16}) do
     local k=j==1 and 0 or j<=4 and 1 or 2
     for f=0,count-1 do
      add(idx,d,k,f,count,k==0 and at({800,420,460,580,480,750,250,90},f) or R((k==1 and 720 or 480)/count))
      idx=idx+1
     end
     tag(count,dirs[d+1].." "..at({"Rest","Walk","Run"},k).." "..count)
    end
   end
  end)
 end
 cycles("Classic",{16,17})
 cycles("Hybrid",{2,6,10,14})
 cycles("Cardinals",{0,4,8,12})
 cycles("Transitions",{1,3,5,7,9,11,13,15})
 sheet:saveAs("sheets/"..id.."05.png")
 plain:saveAs("sheets/"..id.."05quiet.png")
 local function grid(title,w,h,scale,fn)
  local image=Image(w*48,h*48,ColorMode.RGB)
  if scale>1 then image:clear(px.rgba(234,215,179,255)) end
  for y=0,h-1 do for x=0,w-1 do image:drawImage(get(fn(x,y)),Point(48*x,48*y)) end end
  if scale>1 then image:resize(w*48*scale,h*48*scale) end
  image:saveAs((scale>1 and "previews/" or "sheets/")..id..title..".png")
 end
 grid("-turn",16,1,1,function(x) return 1440+x end)
 grid("-angles",8,2,4,function(x,y) return 1440+x+8*y end)
 grid("-eyes",3,1,8,function(x) return 1456+x end)
 grid("-directions",8,3,3,function(x,y) return 160*x+at({0,16,55},y) end)
 for k,clip in ipairs({"clockwise","counter","walk","run","idle"}) do
  local w=k<=2 and 1 or 10
  local gif=Sprite(48*w,48,ColorMode.RGB)
  local total=k<=2 and 16 or k==5 and 8 or 12
  for f=0,total-1 do
   local fr=f==0 and gif.frames[1] or gif:newEmptyFrame()
   fr.duration=(k<=2 and 110 or k==3 and 60 or k==4 and 40 or at({800,420,460,580,480,750,250,90},f))/1000
   local im=Image(48*w,48,ColorMode.RGB)
   im:clear(px.rgba(234,215,179,255))
   for j=0,w-1 do
    local idx=k<=2 and 1440+(k==1 and f or -f)%16 or at({16,17,0,2,4,6,8,10,12,14},j)*80+(k==3 and 16 or k==4 and 52 or 0)+f
    im:drawImage(get(idx),Point(j*48,0))
   end
   gif:newCel(gif.layers[1],fr,im,Point(0,0))
  end
  local zoom=k<=2 and 8 or 3
  gif:resize(48*w*zoom,48*zoom)
  gif:saveAs("previews/"..id.."-"..clip..".gif") gif:close()
 end
end
produce(false) produce(true)
