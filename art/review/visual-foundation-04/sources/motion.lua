local root=app.params.root
local src=app.open(root.."/sources/02.aseprite")
local dirs={"S","SW","W","NW","N","NE","E","SE"}
local clips={"Idle Subtle","Idle Natural","Idle Expressive","Walk Grounded","Walk Natural","Walk Purposeful","Run Jog","Run Urgent"}
local layers={"Ground shadow","Rear sleeve","Rear hand and arm","Rear satchel","Far trousers","Far shin","Far boot","Near trousers","Near shin","Near boot","Base anatomy","Shirt","Strap","Satchel","Left sleeve","Left arm and hand","Right sleeve","Right arm and hand","Ponytail","Head","Facial hair","Bright eyes","Hair","Accessories","Held equipment"}
local palette="24202a 3c3b4a 272634 585560 bc6742 874737 513230 e59558 ffc47b 8c5030 d18b43 237378 195055 8cc8ac 439591 173337 8b5841 564044 392a2e ffdb94 ffc868 be502f 8e3831 ffaf5e ea7841 592833"
local px=app.pixelColor
local colors,keys={},{}
for h in palette:gmatch("%x+") do
 local k=string.char(97+#colors)
 local p=px.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5),16),255)
 colors[#colors+1]=p colors[k]=p keys[p]=k
end
local function R(x) return math.floor(x+.5) end
local function seq(t,f) return t[f%#t+1] end
local function make(clay)
local id=clay and "Clay" or "Teal"
local base=clay and 3 or 1
local shirt=clay and {l="v",m="w",n="x",o="y",p="z"} or {}
local S=Sprite(48,48,ColorMode.RGB)
local L={}
for i,name in ipairs(layers) do L[i]=i==1 and S.layers[1] or S:newLayer() L[i].name=name end
local function sample(i,x,y)
 local c=src.layers[i]:cel(base)
 return keys[c.image:getPixel(x+20-c.position.x,y+40-c.position.y)]
end
local function pose(d,c,f,follow,frame)
 local ims={}
 local function dot(i,x,y,k)
  if not k or k=="." then return end
  if not ims[i] then ims[i]=Image(48,48,ColorMode.RGB) end
  ims[i]:drawPixel(24+R(x),40+R(y),type(k)=="number" and k or assert(colors[shirt[k] or k],k))
 end
 local function row(i,x,y,str,flip)
  for n=1,#str do dot(i,x+(flip and #str-n or n-1),y,str:sub(n,n)) end
 end
 local function stamp(i,x,y,rows,flip)
  for j,s in ipairs(rows) do row(i,x,y+j-1,s,flip) end
 end
 local function limb(i,x,y,X,Y,ramp)
  local steps=math.max(1,math.abs(X-x),math.abs(Y-y))
  for j=0,steps do row(i,x+(X-x)*j/steps-math.floor(#ramp/2),y+(Y-y)*j/steps,ramp) end
 end
 local dx=seq({0,-1,-1,-1,0,1,1,1},d)
 local dy=seq({1,1,0,-1,-1,-1,0,1},d)
 local back,side,diag=dy<0,dy==0,dx*dy~=0
 local idle,run=c<3,c>=6
 local v=run and c-6 or c%3
 local air=run and f%4==3
 local rise=idle and seq({0,0,1,1,1,0,0,0},f) or 0
 local sway=idle and (v>0 and seq({0,0,0,1,1,1,0,0},f) or 0) or seq({0,1,1,0,0,-1,-1,0},f)
 local bob=idle and 0 or (run and seq({0,1,-1,-2},f) or seq({0,1,0,v==0 and 0 or -1},f))
 local lean=run and 1+2*v or (not idle and v==2 and 1 or 0)
 local hip=side and 0 or sway
 local top=hip+dx*lean
 local chest=bob-(v>0 and rise or 0)
 local breath=idle and rise or 0
 local lag=follow and (idle and (v==2 and seq({0,0,0,0,1,1,0,0},f) or 0) or (run and seq({-1,0,1,0},f) or seq({0,-1,0,1},f))) or 0
 local blink=idle and (f==6 or f==7)
 for y=-2,1 do
  local w=(air and 6 or 9)-math.abs(y)*2
  for x=-w,w do dot(1,x,y,px.rgba(30,20,37,air and 35 or 61)) end
 end
 local near=dx==0 and (f<4 and 1 or -1) or -dx*(back and -1 or 1)
 local function leg(s,i)
  if idle and not side and not diag then
   for y=-13,-1 do for x=-6,6 do
    if (x<1)==(s==-1) then dot(i+(y>=-4 and 2 or y>=-6 and 1 or 0),x+(y<-9 and hip or 0),y,sample(1,x,y)) end
   end end
   return
  end
  local t=(f+(s==1 and 0 or 4))%8
  local reach=run and (5+v) or 3+v
  local stride=idle and s*.28 or (run and seq({1,.33,-.33,-1,-1,-.8,-.25,.48},t) or seq({1,.5,0,-.5,-1,-.75,-.3,.48},t))
  local lift=idle and 0 or (run and seq({0,0,0,2,3,4,4,3},t) or seq({0,0,0,0,0,2,3,1},t))
  local off=s*(side and 0 or (back and -1 or 1)*(diag and 2 or 3))
  local x=off+R(dx*stride*reach*(diag and .71 or 1))
  local y=-1+R(dy*stride*reach*(diag and .34 or .50)) - lift - (dx~=0 and s~=near and 1 or 0)
  local hx=hip+off
  local kx=R((hx+x)/2)+dx*(idle and 0 or (t>=5 and (run and 4 or 2) or t==1 and 1 or 0))
  local ky=math.min(-7+bob+R(dy*stride*reach*.39),y-4)
  local dark=dx~=0 and s~=near
  limb(i,hx,-13+bob,kx,ky,dark and "cbbc" or "adbbc")
  row(i,kx-2,ky,dark and "cbbc" or "abbdc")
  limb(i+1,kx,ky+1,x,y-3,dark and "feg" or "iheg")
  if not dark then row(i+1,kx-1,ky+1,"ehg") end
  local boot=(t==5 or t==6) and not idle and {"gjjg.","gkjg.","ajjg.",".aaa."} or {"gjjg.","gkjjg","aaaaa"}
  stamp(i+2,x-2,y-#boot+1,boot,dx<0)
 end
 leg(-near,5) leg(near,8)
 if not idle or dx~=0 then row(5,hip-3,-13+bob,"abbbbbc") end
 local bagx=hip+(side and -dx*6 or back and 0 or -3)
 local bagy=-23+bob+lag
 local baglayer=dx==-1 and 4 or 14
 if side and dx<0 then bagx=hip end
 for y=-24,-12 do
  local shift=hip+R(dx*lean*(-12-y)/12)
  local yy=y+(y< -19 and chest or bob)
  if y==-12 and follow then yy=yy+(run and -1 or 0) end
  for x=-6,6 do
   local k=sample(2,x,y)
   if k then
    if k=="j" or k=="k" or k=="g" then k=x<0 and "l" or "m" end
    if back and y<=-21 then k=y==-24 and "p" or (x<0 and "o" or "l") end
    if side and math.abs(x)>4 then k=nil end
    if follow and not idle and y==-14 and x==-2 and lag~=0 then k="o" end
    if rise==1 and (y==-20 or y==-19) and x<0 then k="o" end
    if rise==1 and y==-20 and x==-6 then dot(12,x+shift-1,yy,"o") end
    dot((k=="e" or k=="h" or k=="i" or k=="f") and 11 or 12,x+shift,yy,k)
    if chest<bob and y==-20 then dot(12,x+shift,yy+1,k) end
   end
  end
 end
 local strapx=top+(side and dx or back and -5 or 4)
 local by=bagy+8
 for y=-23+chest,by do
  local x=R(strapx+(bagx+1-strapx)*(y+23-chest)/(by+23-chest))
  row(13,x,y,"kj")
 end
 for y=0,6 do for x=0,5 do dot(baglayer,bagx+x,by+y,sample(4,x-3,y-15)) end end
 if d==0 and idle then
  ims[13]=nil
  for y=-24,-12 do for x=-6,6 do local k=sample(2,x,y)
   if k=="j" or k=="k" or k=="g" then dot(13,x+hip,y+(y< -20 and chest or 0),k) end end end
  for y=-23,-16 do for x=-4,6 do dot(13,x+hip,y+(y< -20 and chest or 0),sample(4,x,y)) end end
 end
 local function arm(s)
  local far=dx~=0 and s~=near
  local i=far and 2 or s==-1 and 15 or 17
  if idle and d==0 then
   for y=-21,-10 do for x=-8,7 do if (x<0)==(s==-1) then
    dot(y<-16 and i or i+1,x+hip+(s==-1 and v==2 and rise==1 and -1 or 0),y+chest+(y>=-16 and lag or 0),sample(6,x,y))
   end end end
   return
  end
  local swing=idle and 0 or s*seq({-1,-.72,0,.68,1,.72,0,-.68},f)
  local width=side and 1 or (diag and 4 or 6)
  local sign=s*(back and -1 or 1)
  local sx=top+sign*width
  local sy=-21+chest+(far and -1 or 0)-(v==0 and rise or 0)
  local ex=sx+R(dx*(swing*(run and 4 or 2+v)-lean))
  local ey=sy+4-R(swing*dy*(run and -2 or -1))
  local wx=ex+R(dx*(run and 4 or swing*(1+v)))+(side and 0 or sign)
  local wy=ey+(run and 2-R(swing*3) or 5-R(math.abs(swing)*v))
  if run and dx~=0 then
   ex=sx+dx*R(swing*(3+v)-2)
   ey=sy+4-R(math.abs(swing))
   wx=ex+dx*(swing<-.3 and 3 or 4)
   wy=ey+(swing<-.3 and 2 or -1-v)
  end
  if not side and not far and not diag and wx>=bagx-1 and wx<=bagx+6 then wx=sign<0 and bagx-2 or bagx+7 end
  limb(i,sx-sign*2,sy-1,sx,sy,far and "lmp" or "olm")
  limb(i,sx,sy,ex,ey,far and "mmp" or "oolm")
  row(i,ex-2,ey,far and "lmm" or "nnol")
  limb(i+1,ex,ey+1,wx,wy,far and "efg" or "ihf")
  stamp(i+1,wx-1,wy,far and {"efg","fg."} or {"ihe","efg",".g."})
 end
 arm(-1) arm(1)
 local X=top+(idle and v==2 and (f==3 or f==4) and 1 or 0)
 local Y=-32+bob+(run and 1 or 0)
 local flip=dx<0
 if follow and not idle and lag<0 then dot(23,X,Y-1,"r") end
 if back then
  local rows={"...qrss...","..rrsrssa.",".qrsssrrsa","asssrssrsa","asrssssssa",".esssrssfa",".fsssssrf.","..assssa..","...affg...","....ef...."}
  if diag then rows[5]="assssrssef" rows[6]=".sssrssfea" rows[7]=".assssafh." rows[8]="..assafeg." end
  for j,z in ipairs(rows) do row(j<9 and 23 or 20,X-5+dx,Y+j-1,z,flip) end
 elseif side then
  local rows={"..qrss...",".rrsrssa.","qrsssrrsa","asssrshha","asssfhihf","asfeshta.",".afeehiie","..asfeeh.", "...assrsa",".....fsa."}
  if clay then rows[8]="..aeehhe." rows[9]="....ehhe." rows[10]=".....ef.." end
  for j,z in ipairs(rows) do for n=1,9 do local k=z:sub(n,n)
   local eye=j==6 and n>=7 and n<=8
   dot(eye and 22 or (j>7 and not clay and 21 or (k=="s" or k=="r" or k=="q") and 23 or 20),X+dx*(n-5),Y+j-1,eye and blink and (f==6 and "f" or "h") or k)
  end end
 else
  for y=0,9 do for x=-4,5 do
   local k=sample(3,x,y-32)
   local eye=y==5 and (x==0 or x==1 or x==4 or x==5)
   if eye and blink then k=f==6 and "f" or "h" end
   local i=eye and 22 or y>=7 and not clay and 21 or (y<5 and (k=="q" or k=="r" or k=="s" or k=="a")) and 23 or 20
   dot(i,X+(flip and -x or x)+(diag and dx or 0),Y+y,k)
  end end
 end
 if clay then
  if d~=0 or not idle then
   local h=flip and 1 or -1
   local a=X+h*(back and not diag and 1 or 3)
   local b=Y+(back and 4 or 2)
   local w=follow and not idle and (run and 6+v or 5) or 4
   local drop=follow and not idle and (run and 1 or 3) or 4
   limb(19,a,b,a+h*2,b-1,"rsa")
   limb(19,a+h*2,b-1,a+h*w,b+drop+lag,"rsa")
   dot(19,a+h*w,b+drop+lag+1,"s")
   dot(19,a+h,b-1,"k")
  else
  for y=1,6 do for x=-7,-4 do
   local k=sample(3,x,y-32)
   if k and (x< -4 or y<4) then
    local tail=back and not diag and 3 or 0
    local flow=follow and not idle and R((y-1)*(run and .85 or .35)) or 0
    dot(19,X+(flip and -1 or 1)*(x+tail-flow),Y+y+(y>=4 and lag or 0)+(back and 2 or 0),k)
   end
  end end
 end
 end
 local out=Image(48,48,ColorMode.RGB)
 for i=1,#L do if ims[i] then
  out:drawImage(ims[i])
  if frame then S:newCel(L[i],frame,ims[i],Point(0,0)) end
 end end
 return out
end

local sheet=Image(384,3072,ColorMode.RGB)
local plain=Image(384,3072,ColorMode.RGB)
local count=0
for c=0,7 do for d=0,7 do
 local first=count+1
 for f=0,7 do
  count=count+1
  local fr=count==1 and S.frames[1] or S:newEmptyFrame()
  fr.duration=(c<3 and seq({800,420,460,580,480,750,85,65},f) or c<6 and 100 or c==6 and 80 or 64)/1000
  local pos=Point(f*48,(c*8+d)*48)
  sheet:drawImage(pose(d,c,f,true,fr),pos)
  plain:drawImage(pose(d,c,f,false),pos)
 end
 local tag=S:newTag(first,count) tag.name=clips[c+1].." "..dirs[d+1]
end end
local file=root.."/sources/"..id..".aseprite"
S:saveAs(file) S:close()
local T=app.open(file)
assert(#T.frames==512 and #T.tags==64 and #T.layers==#layers)
local proof=Image(384,3072,ColorMode.RGB)
local loops=Image(384,288,ColorMode.RGB)
local grid=Image(384,384,ColorMode.RGB)
for j=0,511 do
 local im=Image(48,48,ColorMode.RGB)
 im:drawSprite(T,j+1)
 for i,n in ipairs{8,32,38,47,51,62} do if j//8==n then loops:drawImage(im,Point(j%8*48,(i-1)*48)) end end
 local opaque=0
 for y=0,47 do for x=0,47 do
  if px.rgbaA(im:getPixel(x,y))==255 then
   assert(x>0 and x<47 and y>0 and y<47,"clipped "..j)
   opaque=opaque+1
  end
 end end
 assert(opaque>100)
 proof:drawImage(im,Point(j%8*48,j//8*48))
 do
  local c=j//64
  local f=seq({0,3,3,0,2,4,3,5},c)
  if j%8==f then grid:drawImage(im,Point((j//8%8)*48,c*48)) end
 end
end
assert(proof:isEqual(sheet),"reopen difference")
local baseim=Image(64,48,ColorMode.RGB) baseim:drawSprite(src,base)
local diff=0
for y=0,39 do for x=0,47 do
 local a=baseim:getPixel(x-4>=0 and x-4 or 0,y)
 if px.rgbaA(a)==255 and sheet:getPixel(x,y)~=a then diff=diff+1 print("delta",x,y) end
end end
assert(diff==0)
print(id,"reopen PASS",count,"base differences",diff)
T:close()
proof:saveAs(root.."/sheets/"..id..".png")
plain:saveAs(root.."/sheets/"..id.."-still.png")
loops:resize(1152,864)
loops:saveAs(root.."/qa/"..id.."-cycles.png")
grid:resize(1536,1536)
grid:saveAs(root.."/previews/"..id.."-directions.png")
for n,c in ipairs{0,1,2,3,4,5,6,7} do
 local gif=Sprite(384,48,ColorMode.RGB)
 for f=0,7 do
  local fr=f==0 and gif.frames[1] or gif:newEmptyFrame()
  fr.duration=(c<3 and seq({800,420,460,580,480,750,85,65},f) or c<6 and 100 or c==6 and 80 or 60)/1000
  local im=Image(384,48,ColorMode.RGB)
  im:clear(px.rgba(235,211,167,255))
  for d=0,7 do
   local tile=Image(sheet,Rectangle(f*48,(c*8+d)*48,48,48))
   im:drawImage(tile,Point(d*48,0))
  end
  gif:newCel(gif.layers[1],fr,im,Point(0,0))
 end
 gif:resize(1152,144)
 gif:saveAs(root.."/previews/"..id.."-"..clips[c+1]..".gif") gif:close()
end
end
make(false) make(true)

