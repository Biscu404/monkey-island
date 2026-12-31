-- Aseprite helpers for the building pieces. Pictures are placed by hand as letter rows in walls.lua and roof.lua.
local K={}
K.C={K="2e1f16",D="5d3f29",M="8a623c",L="b48854",H="e6cc90",R="c8a768",r="a48452",o="5a442d",t="73664d",
 g="1c2818",G="35532f",n="56803a",N="82a54a",y="99b352",Y="c6d578",
 S="b4b4a4",s="8c8e85",u="62655f",v="464747",V="313233",C="d08a60",c="b26744",k="8a4a34",
 A="9ba9bb",a="6b7890",b="454e66",B="262c3c",W="dce6e2",w="a9bdbc",q="7f979c",Q="1f3344",Z="fff2b0",F="ffd66a",f="f09a38",e="c25a26",E="a8423a",T="dcb75e",j="6e5230",J="9a7444",["1"]="ece4cc",["2"]="b9ac8c"}
local rgba=app.pixelColor.rgba
function K.col(h,a) return rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5,6),16),a or 255) end
-- a piece is a list of parts {name, {rows,x,y,clip}...}; clip={x0,y0,x1,y1}
function K.stamp(im,g)
  local c=g[4] or {0,0,999,999}
  for j,r in ipairs(g[1]) do for i=1,#r do local h=K.C[r:sub(i,i)] local x,y=g[2]+i-1,g[3]+j-1
    if h and x>=c[1] and y>=c[2] and x<=c[3] and y<=c[4] and x>=0 and y>=0 and x<im.width and y<im.height then im:drawPixel(x,y,K.col(h)) end end end
end
function K.outline(im)
  local o=Image(im.width,im.height,ColorMode.RGB) local function a(x,y) return x>=0 and y>=0 and x<im.width and y<im.height and app.pixelColor.rgbaA(im:getPixel(x,y))>0 end
  for y=0,im.height-1 do for x=0,im.width-1 do if a(x,y) and not(a(x-1,y) and a(x+1,y) and a(x,y-1) and a(x,y+1)) then o:drawPixel(x,y,K.col("fff4be",170)) end end end
  return o
end
function K.build(name,w,h,parts,out)
  out=out or "out/"
  local s=Sprite(w,h,ColorMode.RGB) local all=Image(w,h,ColorMode.RGB)
  for i,p in ipairs(parts) do
    local l=i==1 and s.layers[1] or s:newLayer() l.name=p[1]
    local im=Image(w,h,ColorMode.RGB) for k=2,#p do K.stamp(im,p[k]) end
    if l:cel(1) then s:deleteCel(l:cel(1)) end s:newCel(l,1,im,Point(0,0)) all:drawImage(im,Point(0,0))
    im:saveAs(out..name.."_part_"..p[1]..".png")
  end
  local o=K.outline(all) local l=s:newLayer() l.name="outline" s:newCel(l,1,o,Point(0,0)) l.isVisible=false
  all:saveAs(out..name..".png") o:saveAs(out..name.."_outline.png") s:saveCopyAs(out..name..".aseprite") s:close()
end
return K
