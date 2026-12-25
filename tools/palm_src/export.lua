-- Takes the six coconut palms drawn in art-lab/2-beach-rocks-water (palm.lua) as they are, but with the
-- painted coconuts left out (the game hangs as many as can be picked). Writes trunk and crown apart.
-- Run: aseprite -b --script tools/palm_src/export.lua
local LAB="D:/Monkey Island/art-lab/2-beach-rocks-water/"
local OUT=app.fs.joinPath(app.fs.filePath(debug.getinfo(1,"S").source:sub(2)),"")
dofile(LAB.."lib.lua")
local src=io.open(LAB.."palm.lua"):read("a")
src=src:gsub("^dofile[^\n]*\n","")
local a=src:find("local function nut",1,true)
local b=src:find("local function sandfoot",1,true)
src=src:sub(1,a-1).."local function nut(c,x,y,r) if y<80 then NUTS[#NUTS+1]={x,y} end end\n"..src:sub(b)
NUTS={}
local nuts={}
L.run=function(spec)
 for i,fn in ipairs(spec.options) do
  NUTS={}
  local layers=fn()[1] and fn or fn
  NUTS={}
  local pieces=layers()
  local list=pieces[1][2] or pieces
  if pieces[1][1]=="trunk" then list=pieces end
  for _,l in ipairs(list) do l[2]:saveAs(OUT.."palm"..i.."_"..l[1]..".png") end
  local t={} for _,n in ipairs(NUTS) do t[#t+1]=n[1].." "..n[2] end
  nuts[#nuts+1]=table.concat(t,",")
 end
 io.open(OUT.."nuts.txt","w"):write(table.concat(nuts,"\n"))
end
assert(load(src))()
do   -- one coconut as the palms were painted with
 local c=L.canvas(11,11)
 local id=c:part()
 local r=3
 for j=-r,r do for i=-r,r do
  local d=math.sqrt(i*i+j*j)
  if d<=r+0.2 then local t=L.toneOf(i/(r+0.5),j/(r+0.5),math.sqrt(math.max(0,1-(d/(r+0.5))^2))) c:put(5+i,5+j,R.nut,t,false,id) end
 end end
 c:image():saveAs(OUT.."nut.png")
end
