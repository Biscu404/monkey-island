local pc=app.pixelColor
local function crop(path,cx,cy,w,h)
 local source=Image{fromFile="qa/"..path..".png"}
 return Image(source,Rectangle(cx-w//2,cy-h//2,w,h))
end
for _,width in ipairs({1280,1920}) do
 local z=width==1280 and 2 or 3
 local w,h=102*z,66*z
 local board=Image(3*w,6*h,ColorMode.RGB)
 for row,scene in ipairs({376,346,252,365,393,540}) do
  for col=0,2 do
   local tile=crop(width.."-light"..scene.."-"..col,width//2,width*9//32,w,h)
   board:drawImage(tile,Point(col*w,(row-1)*h))
  end
 end
 board:saveAs("previews/Lighting-"..width..".png")
 local film=Image(3*118*z,4*56*z,ColorMode.RGB)
 for j,name in ipairs({"joints0","joints1","joints4","joints7"}) do
  local scale=z+4
  local tile=crop(width.."-"..name,width//2,width*9//32-40,94*scale,48*scale)
  local out=Image(tile.spec)
  out:drawImage(tile)
  out:saveAs("previews/Onion-"..name.."-"..width..".png")
 end
end
print("Lighting and onion strips PASS")
