for _,p in ipairs({"sources/02.aseprite","sources/VF04/Teal.aseprite","sources/VF05/Teal-Hybrid.aseprite","sources/VF06/TealB-Hybrid.aseprite"}) do
 local s=app.open(p)
 print(p,#s.frames,#s.layers)
 local im=Image(s.width,s.height,ColorMode.RGB)
 im:drawSprite(s,1)
 im:resize(s.width*5,s.height*5)
 im:saveAs("qa/"..app.fs.fileTitle(p)..".png")
 s:close()
end
dofile("sources/reference.lua")

