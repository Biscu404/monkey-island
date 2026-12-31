local G="../ref/" local R="ref/art/ground/" local cache={}
local function im(p) if not cache[p] then local i=Image{fromFile=p} if i.colorMode~=ColorMode.RGB then local s=Sprite{fromFile=p} app.command.ChangePixelFormat{format="rgb"} i=s.cels[1].image:clone() s:close() end cache[p]=i end return cache[p] end
local function big(i,n) local c=i:clone() c:resize(i.width*n,i.height*n) return c end
local col=function(h) return app.pixelColor.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5,6),16),255) end
local W,H=1200,760
local b=Image(W,H,ColorMode.RGB) b:clear(col("4c6640"))
local function put(i,x,y,n) b:drawImage(big(i,n),Point(x,y)) end
for _,q in ipairs{{"dark_grass_1",60,480},{"dark_grass_2",820,20},{"dark_grass_2",330,30},{"dark_grass_1",1010,470},{"bare_earth_1",400,470},{"grass_edge_1",90,690},{"grass_edge_3",930,700},{"grass_edge_2",20,390},{"grass_edge_4",1080,380},{"grass_edge_3",560,120}} do put(im(R..q[1]..".png"),q[2],q[3],3) end
local tr=im(G.."trees.png")
local T={kapok={{0,0,166,146},{1503,0,92,132},112,46,119,83,73},fig={{1074,434,160,140},{0,651,92,130},110,46,117,80,70},young={{1080,2553,60,52},{1629,2553,36,71},51,18,58,30,26}}
local D={}  -- everything standing, sorted by its foot
local function tree(n,x,y) local t=T[n] D[#D+1]={y,function() local function rc(r) return Image(tr,Rectangle(r[1],r[2],r[3],r[4])) end
  put(rc(t[2]),x-t[4]*3,y-t[5]*3,3) put(rc(t[1]),x-t[6]*3,y-(t[3]+t[7])*3,3) end} end
tree("kapok",110,240) tree("fig",1110,250) tree("young",1130,650) tree("fig",690,70) tree("young",60,650)
for _,q in ipairs{{"fern_large",130,430},{"stump_large",1090,560},{"ear_small",700,130}} do local i=im("../plants/out/"..q[1]..".png") D[#D+1]={q[3],function() put(i,q[2]-i.width*3//2,q[3]-i.height*3+9,3) end} end
local pr={26,38} local function person(x,y,sx) D[#D+1]={y,function() put(Image(im(G.."survivors-26.png"),Rectangle(sx,12,18,29)),x-18,y-56,2) end} end
-- walls: a map of letters; f l s g = frame leaf stone gate, w = log
local names={f="frame",l="leaf_wall",w="log_wall",s="stone_wall",g="gate"}
local function house(ox,oy,map,states)
  local function at(r,c) local s=map[r] if not s then return nil end local ch=s:sub(c,c) if ch=="" or ch=="." then return nil end return ch end
  for r=1,#map do for c=1,#map[r] do local k=at(r,c) if k then
    local n,s,e,w=at(r-1,c),at(r+1,c),at(r,c+1),at(r,c-1) local sh
    if e and w then sh=s and "_tee_down" or n and "_tee_up" or ""
    elseif s and e then sh="_corner_back_left" elseif s and w then sh="_corner_back_right"
    elseif n and e then sh="_corner_front_left" elseif n and w then sh="_corner_front_right"
    elseif s then sh="_side" elseif n then sh="_end" else sh="" end
    if s and n and (e or w) then sh="_side" end
    local st=states and states[r..","..c] local file="out/"..names[k]..(st or sh)..".png"
    D[#D+1]={oy+r*32,function() put(im(file),ox+(c-1)*32,oy+r*32-48,2) end} end end end end

local function over(x,y,f,dy) D[#D+1]={y+(dy or 0.1),function() put(im("out/"..f..".png"),x,y-48,2) end} end
local OX,OY=250,150
house(OX,OY,{"sssslllwwww","s.........w","s.........w","s.........w","s.........w","s.........w","l.........w","l.........w","llllg.gwwww"},{["9,7"]="_open"})
local function on(r,c,f,d) over(OX+(c-1)*32,OY+r*32,f,d) end
on(1,2,"shelf") on(1,3,"lamp_burning_1") on(1,6,"leaf_wall_damage_1") on(1,9,"shelf") on(1,10,"lamp_burning_2")
for c=8,10 do on(9,c,"daub_log_wall") end on(9,11,"daub_log_wall_corner_front_right") for c=8,10 do on(9,c,"stone_foot",0.2) end on(9,11,"stone_foot_corner_front_right",0.2)
for c=2,4 do on(9,c,"spikes") end on(9,1,"spikes_corner_front_left") on(7,1,"leaf_wall_side_damage_2") on(4,1,"stone_wall_side_damage_2") on(9,3,"leaf_wall_damage_2")
on(9,5,"bell_shell") on(9,7,"lamp_burning_3",0.3)
local function thing(p,x,y,foot,n) local i=im(p) D[#D+1]={y,function() put(i,x-i.width,y+foot-i.height*2,2) end} end
local function item(n,x,y,f) D[#D+1]={f,function() local c=im("ref/art/items/"..n..".png"):clone() c:resize(12,12) b:drawImage(c,Point(x-6,y-6)) end} end
local function mat(n) local p="ref/art/materials/"..n..".png" local f=io.open(p) if f then f:close() return p end return "ref/art/items/"..n..".png" end
local function small(n,x,y,f) D[#D+1]={f,function() local c=im(mat(n)):clone() c:resize(12,12) b:drawImage(c,Point(x-6,y-6)) end} end
for i,n in ipairs{"coconut","bottle","berries"} do small(n,OX+32+16+(i-2)*12-0,OY+32-31,OY+32.5) end
for i,n in ipairs{"stone_axe","egg"} do small(n,OX+8*32+16+(i-2)*12,OY+32-31,OY+32.5) end
thing("out/bed_dry_grass.png",OX+78,OY+92,22) thing("out/mat.png",OX+262,OY+190,18) thing("out/seat.png",OX+90,OY+210,10)
local FX,FY=OX+176,OY+165
D[#D+1]={FY-1,function() put(im("out/hearth.png"),FX-36,FY-48,2) end} thing("ref/art/builds/campfire_lit.png",FX,FY,10) D[#D+1]={FY+1,function() put(im("out/spit.png"),FX-36,FY-48,2) end}
small("cooked_meat",FX,FY-32,FY+2) small("cooked_fish",FX-14,FY-33,FY+2)
thing("ref/art/builds/crafting_table.png",OX+280,OY+100,10) D[#D+1]={OY+100.5,function() for _,n in ipairs{"whetstone","saw_edge"} do put(im("out/"..n..".png"),OX+256,OY+62,2) end end}
person(OX+250,OY+262,12) person(OX+122,OY+232,140) person(560,560,12) person(912,390,140)
local function pile(x,y,n,k) D[#D+1]={y,function() put(im("out/stockpile.png"),x-40,y-20,2) end} for i=0,k-1 do small(n,x+(i%4-1.5)*12//1,y-10+(i//4)*10,y+1+i/100) end end
pile(730,430,"log",12) pile(730,490,"stone",7) pile(730,550,"palm_leaf",9)
house(800,170,{"wwwwww","w....w","w....w","w....w","wwg.gw"},{["5,5"]="_open"})
for _,q in ipairs{{1,""},{2,""}} do over(800+(q[1]-1)*32,170+160,q[1]==1 and "daub_log_wall_corner_front_left" or "daub_log_wall") end
over(800+64,170+160,"bell_empty_can") over(800+5*32,170+160,"log_wall_corner_front_right_damage_2")
table.sort(D,function(a,c) return a[1]<c[1] end) for _,d in ipairs(D) do d[2]() end
-- the roof lies over everything: over the back left of the hut and half of the frame hut
local function roof(x,y,cw,ch) for j=0,ch-1 do for i=0,cw-1 do local l,r,bk=i==0,i==cw-1,j==0
  local n=bk and (l and "_corner_back_left" or r and "_corner_back_right" or "_edge_back") or (l and "_edge_left" or r and "_edge_right" or "")
  put(im("out/leaf_roof"..n..".png"),x+i*64,y+j*64,2) if j==ch-1 then put(im("out/leaf_roof_front"..(l and "_left" or r and "_right" or "")..".png"),x+i*64,y+j*64+64,2) end end end end
roof(800,136,3,2)
for q,n in ipairs{"_corner_back_left","_edge_back"} do put(im("out/daub_leaf_roof"..n..".png"),800+(q-1)*64,136,2) end put(im("out/daub_leaf_roof_edge_left.png"),800,200,2) put(im("out/daub_leaf_roof_front_left.png"),800,264,2)
put(im("out/leaf_roof_damage_2.png"),864,200,2) put(im("out/leaf_roof_damage_1.png"),928,136,2)
b=big(Image(b,Rectangle(236,100,790,490)),2) local s=Sprite(b.width,b.height,ColorMode.RGB) s.cels[1].image=b s:saveCopyAs("scene_home.png") s:close()
