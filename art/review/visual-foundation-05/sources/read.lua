local s=app.open('sources/02.aseprite')
for i,l in ipairs(s.layers) do print(i,l.name) end
for f=1,3,2 do local im=Image(s.spec) im:drawSprite(s,f) im:saveAs('qa/base'..f..'.png') end
