local f=app.params.f
local im=Image{fromFile=f}
local k=tonumber(app.params.k or "3")
local o=Image(im.width*k,im.height*k,im.colorMode)
for y=0,o.height-1 do for x=0,o.width-1 do o:drawPixel(x,y,im:getPixel(x//k,y//k)) end end
o:saveAs(app.params.o or "sheets/zoom.png")
