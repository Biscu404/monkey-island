for actor,who in ipairs({"Teal","Clay"}) do
 for _,z in ipairs({2,3}) do
  local width,height=210*z,44*z
  local sheet=Image{fromFile="qa/"..width.."-sheet"..(actor-1)..".png"}
  for gait,name in ipairs({"Walk","Run"}) do
   local gif=Sprite(width,height,ColorMode.RGB)
   for f=0,7 do
    local fr=f==0 and gif.frames[1] or gif:newEmptyFrame()
    fr.duration=gait==1 and .09 or .06
    gif:newCel(gif.layers[1],fr,Image(sheet,Rectangle(0,(f+8*(gait-1))*height,width,height)),Point(0,0))
   end
   gif:saveAs("previews/"..who.."-Beach-"..name.."-"..(360*z)..".gif")
   gif:close()
  end
 end
end
print("Release beach GIFs PASS")
