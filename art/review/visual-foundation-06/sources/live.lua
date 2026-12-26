for _,z in ipairs({2,3}) do
 for actor=0,1 do
  local id=actor==0 and "Teal" or "Clay"
  local w,h=156*z,48*z
  local sheet=Image{fromFile="qa/"..(6*w).."-beach-abc"..actor..".png"}
  local gif=Sprite(w,h,ColorMode.RGB)
  local contact=Image(w*2,h*6,ColorMode.RGB)
  for j=0,71 do
   local fr=j==0 and gif.frames[1] or gif:newEmptyFrame()
   fr.duration=j<36 and .06 or .04
   local tile=Image(sheet,Rectangle(j%6*w,j//6*h,w,h))
   gif:newCel(gif.layers[1],fr,tile,Point(0,0))
   if j%6==4 then contact:drawImage(tile,Point(j//6%2*w,j//12*h)) end
  end
  gif:saveAs("previews/"..id.."-Live-"..(z*360)..".gif")
  gif:close()
  contact:saveAs("previews/"..id.."-Live-"..(z*360)..".png")
 end
end
