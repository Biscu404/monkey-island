for _,w in ipairs({1280,1920}) do
 local z=w//640
 local h=z*360
 local function shot(name)
  return Image{fromFile="qa/"..w.."-"..name..".png"}
 end
 local function crop(src,x,y)
  return Image(src,Rectangle(x-16*z,y-20*z,32*z,40*z))
 end
 local eye=Image(32*z*8,40*z*6,ColorMode.RGB)
 for d=0,15 do
  local im=shot("eye"..d)
  for j=-1,1 do
   eye:drawImage(crop(im,w//2+304*j,h//2-2*z-14),Point(d%8*32*z,(d//8*3+j+1)*40*z))
  end
 end
 eye:saveAs("qa/"..w.."-eye-sequence.png")
 local movement=Image(32*z*4,40*z*3,ColorMode.RGB)
 for j,d in ipairs({14,10,6,2}) do for v=0,2 do
  local im=shot("compare"..d.."-"..v)
  movement:drawImage(crop(im,w//2,h//2-z),Point((j-1)*32*z,v*40*z))
 end end
 movement:saveAs("qa/"..w.."-running.png")
end
