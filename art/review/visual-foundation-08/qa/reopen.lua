local file=io.open("qa/reopen.txt","w")
local dirs={Classic={16,17},Hybrid={2,6,8,10,14},Cardinals={0,4,12},Transitions={1,3,5,7,9,11,13,15}}
local total=0
for _,id in ipairs({"TealB","TealC","ClayB","ClayC"}) do
 local atlas=Image{fromFile="sheets/"..id.."08.png"}
 for _,kind in ipairs({"Compass","Classic","Hybrid","Cardinals","Transitions"}) do
  local s=app.open("sources/"..id.."-"..kind..".aseprite")
  local indexes={}
  if kind=="Compass" then for n=1440,1461 do indexes[#indexes+1]=n end
  else for _,d in ipairs(dirs[kind]) do for f=0,79 do indexes[#indexes+1]=d*80+f end end end
  assert(#s.frames==#indexes and #s.layers==23)
  for f,idx in ipairs(indexes) do
   local im=Image(48,48,ColorMode.RGB); im:drawSprite(s,f)
   local expected=Image(atlas,Rectangle(idx%24*48,idx//24*48,48,48))
   assert(im:isEqual(expected),id.." "..kind.." "..f)
  end
  file:write(id," ",kind," ",#s.frames," cels match; 23 layers\n"); file:flush(); total=total+#s.frames; s:close()
 end
end
file:write("PASS: ",total," frames reopened and matched.\n");file:close()
