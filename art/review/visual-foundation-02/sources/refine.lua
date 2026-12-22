-- Visual Foundation 01 | original pixel studies. Run in Aseprite batch mode.
-- The two resolutions are independently placed pixels. Feet meet (20,40).
local root=app.params.root
local C={k="24202a",h="392a2e",m="564044",v="8b5841",d="874737",s="bc6742",a="e59558",l="ffc47b",
  w="ffdb94",b="513230",o="8c5030",g="d18b43",y="ffc868",p="272634",n="3c3b4a",j="585560",i="777077",u="ebcda2"}
C.t="38313b" C.r="604047" C.e="95604b" C.q="cb8b5a"
local legs={
 {".knnnpnnnp",".kjjnkpnnp",".knnnkpnnp","kjjnpp.pnp",".jjnp..pnp",".knnp..dap","..sa...sd","..ab...bo","..ob...bgo","..bgo..kkkb","..kkkb"},
 {".knnnpnnnp",".kjjnkpnnp","kjjnnppnnp","kjjnp..pnp","kjin...jnp",".nnp...np",".da....sa","..sa...db","..ob...bgo","..bgo..kkkb","..kkkb"}}
local function color(k)
 if k=="." then return 0 end
 local h=assert(C[k],k)
 return app.pixelColor.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5),16),255)
end
for v=1,11 do
 local S=app.open(root.."/sources/00.aseprite")
 local name=string.format("%02d",v)
 for f=1,4 do
  local function rows(layer,x,y,data)
   local cel=S.layers[layer]:cel(f)
   local im=cel.image:clone()
   for j,row in ipairs(data) do
    for i=1,#row do
     im:drawPixel(13+x+i-cel.position.x,13+y+j-cel.position.y,color(row:sub(i,i)))
    end
   end
   cel.image=im
  end
  if v<=2 or v>=9 then
   local lines={}
   for i,r in ipairs(legs[math.min(v,2)]) do lines[i]=r..string.rep(".",11-#r) end
   rows(1,2,15,lines)
  end
  local bag=v>=9 and 5 or v
  if bag>=3 and bag<=5 then
   if bag==3 then rows(4,1,15,{".qert",".rert",".rrt.",".tt.."})
   else
    rows(4,0,15,bag==4 and {"..ygob","..boob","..bogb","..bbb."} or {"..tqee","..teer","..trqt","..trrt","...tt."})
    if f%2==1 then rows(6,0,13,{"as.","as.","ls.","ad.","d..","..."}) end
   end
  end
  if v>=6 then
   local eye=(v-6)%3
   if eye==0 then rows(3,7,3,{"aaal","akak"})
   elseif eye==1 then rows(3,7,3,{"daas","aklk"})
   else rows(3,7,3,{"daal","smav"}) end
  end
 end
  local path=root.."/sources/"..name..".aseprite"
  S:saveAs(path)
  S:close()
  local opened=app.open(path)
  assert(#opened.frames==4 and #opened.layers==6 and #opened.tags==4)
  local sheet=Image(256,48,ColorMode.RGB)
  for n=1,4 do
    local flat=Image(64,48,ColorMode.RGB)
    flat:drawSprite(opened,n)
    sheet:drawImage(flat,Point(64*(n-1),0))
    local top,bottom=48,-1
    for pixel in flat:pixels() do
      if app.pixelColor.rgbaA(pixel())>0 then top=math.min(top,pixel.y) bottom=math.max(bottom,pixel.y) end
    end
    assert(bottom==39 and (n%2==0 or top==14),name.." height "..top.." "..bottom)
  end
  sheet:saveAs(root.."/sprites/"..name..".png")
  print(name.." verified 4 poses, 6 layers, 4 tags, anchor 20 40")
  opened:close()
end



