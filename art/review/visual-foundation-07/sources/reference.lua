local src=app.open("sources/02.aseprite")
print("VF03",#src.frames,#src.layers)
src:close()
for _,who in ipairs({"Teal","Clay"}) do
 local im=Image{fromFile="sources/VF05/"..who.."05.png"}
 local n=0
 local groups={Classic={16,17},Hybrid={2,6,10,14},Cardinals={0,4,8,12},Transitions={1,3,5,7,9,11,13,15},Compass={}}
 for name,dirs in pairs(groups) do
  local s=app.open("sources/VF05/"..who.."-"..name..".aseprite")
  for j,fr in ipairs(s.frames) do
   local idx=1440+j-1
   if name~="Compass" then idx=dirs[(j-1)//80+1]*80+(j-1)%80 end
   local ref=Image(im,Rectangle(idx%24*48,idx//24*48,48,48))
   local test=Image(48,48,ColorMode.RGB)
   test:drawSprite(s,j)
   assert(test:isEqual(ref),name.." "..idx)
   n=n+1
  end
  s:close()
 end
 assert(n==1459)
 print("VF05 control",who,n,"PASS")
end
