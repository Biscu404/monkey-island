local function strip(files,path,view)
 local out=Image(8*32,#files*38,ColorMode.RGB)
 out:clear(app.pixelColor.rgba(220,207,179,255))
 for j,item in ipairs(files) do
  local pic=Image{fromFile=item[1]}
  local w=item[3] or 48
  local h=w==48 and 48 or 40
  for k=0,7 do
   local idx=item[2]*80+(item[4] or 44)+k
   local tile=Image(pic,Rectangle(idx%24*w+w//2-16,idx//24*h+(w==48 and 5 or 1),32,38))
   out:drawImage(tile,Point(k*32,(j-1)*38))
  end
 end
 out:resize(out.width*view,out.height*view)
 out:saveAs(path)
end
local v="../visual-foundation-06/sheets/TealB"
if not app.params.new then
 strip({{"sources/VF05/Teal05.png",14},{v.."06.png",14},{v.."_near.png",14,32},{v.."_body.png",14,32},{v.."06.png",10},{v.."06.png",8}},"qa/before.png",4)
else
 for _,who in ipairs({"Teal","Clay"}) do
  local b="sheets/"..who.."B07.png"
  local c="sheets/"..who.."C07.png"
  for _,g in ipairs({0,8,44}) do
   local list={}
   for _,d in ipairs({14,2,6,10,8,12,16}) do table.insert(list,{b,d,48,g}) end
   table.insert(list,{c,14,48,g}) table.insert(list,{c,10,48,g})
   strip(list,"qa/"..who..g..".png",3)
  end
 end
end
