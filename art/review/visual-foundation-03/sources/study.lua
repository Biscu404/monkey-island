-- Visual Foundation 01 | original pixel studies. Run in Aseprite batch mode.
-- The two resolutions are independently placed pixels. Feet meet (20,40).
local root=app.params.root
local C={k="24202a",h="392a2e",m="564044",v="8b5841",d="874737",s="bc6742",a="e59558",l="ffc47b",
  w="ffdb94",b="513230",o="8c5030",g="d18b43",y="ffc868",p="272634",n="3c3b4a",j="585560",i="777077",u="ebcda2"}
local shirts={{"173337","195055","237378","439591","8cc8ac"},{"592833","8e3831","be502f","ea7841","ffaf5e"}}
-- Visual Foundation 03. Leg-major order, three expressions per cut.
local legs={
{"...knnnppnnnp","...kjjjnnnnnp","..kjjnnppnnnp","..kjjnk.pnnpj","..knjnp.pnnp","..kjjip.pjjp","...nnnp.psdb","...dsab.dasb","...lab..bsbb","...sob..boob","...bgob.bgoob","...boook.kkkk","....kkkk"},
{"...knnnppnnnp","..kjjjnnnnnnp","..kijjnppnnnp",".kjjjnp..pnnp",".kjjnnp..pjnnp",".knnjnp..pnjnp","..kijjp..pjjnp","...dsab..dasb","...lab...bsbb","..boob...boob","..bgob...bgoob","..boook...kkkk","...kkkk"},
{"..knnnnppnnnnp",".kjjjjnnpnnnnp",".kijjjnppnnnnp","kjjjjnp..pnnnp","kjjnnnp..pnnnnp","knnjjnp..pnjnnp",".kijjjp..pjjjnp","..dsaab..dassb","..slaab..bsobb",".bgoob...bgoob",".booobk..boooob",".kbooook..kkkkk","..kkkkkk"},
{"..knnnnppnnnnp",".kjjjjnnpnnnnp","kjijjjnnppnnnnp","kjjjjnnppnnjjnp","knjjnnnp.pnjnnpp",".knnjjnp.pnnjjnp","kijjjjnp.pjjjnnp",".knnnjp..pnnnnp","..kijjp..pjjjp","..boob...boob","..bgob...bgoob","..boook...kkkk","...kkkk"}}
local eyes={{"ksaalala","hsakalks"},{"kdmaladm","hswklawk"},{"ksdalala","hskkalkk"}}
local function color(k)
 if k=="." then return 0 end
 local h=assert(C[k],k)
 return app.pixelColor.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5),16),255)
end
for n=1,15 do
 local S=app.open(root.."/sources/00.aseprite")
 local leg=(n-1)//3
 local eye=(n-1)%3+1
 for f=1,4 do
  local clay=f>2
  for i,h in ipairs(shirts[clay and 2 or 1]) do C[tostring(i-1)]=h end
  local function draw(layer,x,y,rows,keep)
   local cel=S.layers[layer]:cel(f)
   local im=Image(64,48,ColorMode.RGB)
   if keep then im:drawImage(cel.image,cel.position) end
   for j,row in ipairs(rows) do
    for i=1,#row do im:drawPixel(12+x+i,7+y+j,color(row:sub(i,i))) end
   end
   cel.position=Point(0,0)
   cel.image=im
  end
  if leg>0 then draw(1,0,19,legs[leg]) end
  draw(3,3,0,{"...vmhh","..mmhmhhk",".vmhhhmmhk","khhhmhhaak","kh"..eyes[eye][1],".s"..eyes[eye][2],".daksaalls","..k"..(clay and "saadss" or "dshddh"),clay and "....saas" or "...dhhmhk",clay and ".....sd" or "....dhkk"})
  if clay then draw(3,0,1,{"..mgk",".mhhk","mhhk","hhk","hk","k"},true) end
  draw(4,4,9,{".......go",".......go","......go",".....go","....go","...go","..go",".go","go","bgggob","oygggb","boobok","booybk","boooob",".bbbb"})
  if f%2==1 then
   draw(6,0,11,{"..43........11",".432........11",".332........21","3321........32","4431........43","lad.........as","asb.........as","asb.........ad","lsd.........as","las.........sd","sdb..........b",".b"})
  else
   draw(6,0,11,{"..43........11",".432........11",".332........21",".321........32","4431........43",".lad........asla","..laa........sasd","...salaaalalsbdb","....dssssssasb","...........db"})
  end
 end
 local name=string.format("%02d",n)
 local path=root.."/sources/"..name..".aseprite"
 S:saveAs(path)
 S:close()
 local t=app.open(path)
 assert(#t.frames==4 and #t.layers==6 and #t.tags==4)
 local sheet=Image(256,48,ColorMode.RGB)
 for f=1,4 do
  local im=Image(64,48,ColorMode.RGB)
  im:drawSprite(t,f)
  sheet:drawImage(im,Point(64*(f-1),0))
 end
 sheet:saveAs(root.."/sprites/"..name..".png")
 t:close()
end
