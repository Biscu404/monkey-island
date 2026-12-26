-- Drafts for a new young palm, drawn with the same trunk and fronds as the grown ones.
-- Run: aseprite -b --script tools/palm_src/young_options.lua   (writes art/review/soft-outlines/young_N.png)
local LAB="D:/Monkey Island/art-lab/2-beach-rocks-water/"
local OUT=app.fs.joinPath(app.fs.filePath(debug.getinfo(1,"S").source:sub(2)),"../../art/review/soft-outlines/")
dofile(LAB.."lib.lua")
local src=io.open(LAB.."palm.lua"):read("a")
local a=src:find("-- a ringed trunk",1,true)
local b=src:find("local function sandfoot",1,true)
local trunk,frond,crown,nut=load("local W,H=...\n"..src:sub(a,b-1).."return trunk,frond,crown,nut")(58,49)
local opts={
 function(t,cr) -- 1 a small copy of the grown palm
  trunk(t,{29,45},{28,32},{30,19},2.6,1.7,1)
  crown(cr,30,18,{{68,13,3,-1},{112,13,3,-1},{30,17,5,-1},{150,17,5,-1},{2,19,8},{178,19,8},{-38,15,7},{222,15,7},{92,12,1,-1}},{leaf=7,seed=20})
  nut(cr,28,20,2) nut(cr,33,20,2) nut(cr,30,23,2)
 end,
 function(t,cr) -- 2 short thick trunk, wide low crown
  trunk(t,{29,45},{29,37},{29,28},3.8,2.8,4)
  crown(cr,29,26,{{62,20,2,-1},{118,20,2,-1},{32,23,6,-1},{148,23,6,-1},{8,24,9},{172,24,9},{-22,20,9},{202,20,9},{90,19,1}},{leaf=8,seed=40})
  nut(cr,26,29,2) nut(cr,32,29,2)
 end,
 function(t,cr) -- 3 sapling: hardly any trunk, fronds going up
  trunk(t,{29,45},{29,42},{29,37},3.2,2.4,7)
  crown(cr,29,37,{{78,30,3,-1},{104,27,3,-1},{52,29,5},{130,30,6},{28,25,9},{154,24,9},{8,19,8},{172,20,8}},{leaf=7,seed=60})
  nut(cr,27,40,2) nut(cr,32,40,2)
 end,
}
for i,f in ipairs(opts) do
 local t,cr=L.canvas(58,49),L.canvas(58,49)
 f(t,cr)
 local im=t:image()
 im:drawImage(cr:image({nooutline=true}))
 im:saveAs(OUT.."young_"..i..".png")
end
