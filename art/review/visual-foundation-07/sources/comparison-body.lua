local px=app.pixelColor
local dir="sheets/"
for _,who in ipairs({"Teal","Clay"}) do
 local cache={}
 local function draw(where,col,row,name,idx,arm)
  local key=who..name
  if not cache[key] then cache[key]=Image{fromFile=dir..key..".png"} end
  local pic=cache[key]
  local big=pic.width==1152
  local tile=Image(pic,Rectangle(idx%24*(big and 48 or 32)+(big and 8 or 0),idx//24*(big and 48 or 40)+(big and 4 or 0),32,40))
  where:drawImage(tile,Point(col*32,row*40))
 end
 for _,topic in ipairs({"Fists","Posture","Clothing","Torso","Detail"}) do
  local out=Image(256,240,ColorMode.RGB)
  for y=0,5 do
   local n=y%3
   local prefix=at({"A_","B_","C_"},n)
   for x=0,7 do
    local d=y<3 and 14 or 10
    local idx=d*80+44+x
    if topic=="Clothing" then idx=d*80+(x<2 and x or x<5 and 8+x or 44+x) end
    if topic=="Detail" then idx=1440+x+(y<3 and 0 or 8) end
    if topic=="Torso" then draw(out,x,y,prefix.."body",idx)
    elseif topic=="Fists" then
     for _,name in ipairs({"far","near"}) do
      draw(out,x,y,at({"A_","B_restore","B_"},n)..name,idx)
     end
    elseif topic=="Posture" and n==2 then
     for _,name in ipairs({"shadow","back","uprightfar","legs","body","bag","uprightnear","uprighthead"}) do draw(out,x,y,"B_"..name,idx) end
    else draw(out,x,y,at({"A06","B07","C07"},n),idx) end
   end
  end
  local card=Image(out.spec)
  card:clear(px.rgba(235,220,193,255))
  for j=3,5 do for k=0,39 do for x=0,255 do card:drawPixel(x,j*40+k,px.rgba(182,204,194,255)) end end end
  card:drawImage(out)
  card:resize(1024,960)
  card:saveAs("previews/"..who.."-"..topic..".png")
 end
 local clay=who=="Clay"
 local s=Sprite(48,48,ColorMode.RGB)
 local layers={}
 for _,i in ipairs(order) do
  layers[i]=i==1 and s.layers[1] or s:newLayer()
  layers[i].name=names[i]
 end
 local guide=s:newLayer()
 guide.name="Joint guides (hidden)" guide.isVisible=false
 local ref={}
 local function add(d,k,f,study,eye)
  local ims,g=pose(clay,d,k,f,8,true,eye,false,false,study)
  local fr=#ref==0 and s.frames[1] or s:newEmptyFrame()
  fr.duration=k==2 and .06 or k==1 and .09 or .24
  for i,im in pairs(ims) do
   local r=im:shrinkBounds()
   s:newCel(layers[i],fr,Image(im,r),Point(r.x,r.y))
  end
  s:newCel(guide,fr,g,Point(0,0))
  ref[#ref+1]=flat(ims)
 end
 for _,d in ipairs({2,6,8,10,14,12}) do
  for study,name in ipairs({"Restored","Upright","Balanced"}) do
   for f=0,7 do add(d,2,f,study,0) end
   s:newTag(#ref-7,#ref).name=dirs[d+1].." Run "..name
  end
 end
 for e,name in ipairs({"Split","Bridge","Early fade"}) do
  for d=0,15 do add(d,0,0,0,e-1) end
  s:newTag(#ref-15,#ref).name=name
 end
 local path="sources/"..who.."-Comparisons.aseprite"
 s:saveAs(path) s:close()
 s=app.open(path)
 for j,im in ipairs(ref) do
  local result=Image(48,48,ColorMode.RGB)
  result:drawSprite(s,j)
  assert(result:isEqual(im))
 end
 print(who,"study reopen PASS",#ref,#s.layers,#s.tags)
 s:close()
end
