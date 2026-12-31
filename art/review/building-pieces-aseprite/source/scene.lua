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
tree("kapok",110,240) tree("fig",1110,250) tree("young",1130,650) tree("fig",590,70) tree("young",60,650)
for _,q in ipairs{{"fern_large",130,400},{"stump_large",905,190},{"ear_small",300,140}} do local i=im("../plants/out/"..q[1]..".png") D[#D+1]={q[3],function() put(i,q[2]-i.width*3//2,q[3]-i.height*3+9,3) end} end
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
house(220,190,{"sssssllllll","s.........l","s.........l","s.........w","s.........w","s.........w","ssssg.gwwww"},{["7,7"]="_open"})
house(700,240,{"ffffff","f....f","f....f","f....f","ffffff"})
person(500,360,12) person(800,470,12) person(420,520,140) person(560,650,12)
-- builds on their way: outline, then the parts going in
local function step(x,y,k,ps) D[#D+1]={y,function() put(im("out/"..k.."_outline.png"),x,y-48,2) for _,p in ipairs(ps) do put(im("out/"..k.."_part_"..p..".png"),x,y-48,2) end end} end
step(610,650,"stone_wall",{}) step(660,650,"stone_wall",{"stone_1"}) step(710,650,"stone_wall",{"stone_1","stone_2"}) step(760,650,"stone_wall",{"stone_1","stone_2","stone_3"}) step(810,650,"stone_wall",{"clay_1","stone_1","stone_2","stone_3"})
step(300,650,"gate",{"branch_1","branch_2"}) step(350,650,"gate",{"branch_1","branch_2","plank_1"}) step(400,650,"gate",{"branch_1","branch_2","plank_1","plank_2"}) step(450,650,"gate",{"branch_1","branch_2","plank_1","plank_2","rope_1"})
table.sort(D,function(a,c) return a[1]<c[1] end) for _,d in ipairs(D) do d[2]() end
-- the roof lies over everything: over the back left of the hut and half of the frame hut
local function roof(x,y,cw,ch) for j=0,ch-1 do for i=0,cw-1 do local l,r,bk=i==0,i==cw-1,j==0
  local n=bk and (l and "_corner_back_left" or r and "_corner_back_right" or "_edge_back") or (l and "_edge_left" or r and "_edge_right" or "")
  put(im("out/leaf_roof"..n..".png"),x+i*64,y+j*64,2) if j==ch-1 then put(im("out/leaf_roof_front"..(l and "_left" or r and "_right" or "")..".png"),x+i*64,y+j*64+64,2) end end end end
roof(700,206,3,2)
local s=Sprite(W,H,ColorMode.RGB) s.cels[1].image=b s:saveCopyAs("scene_building.png") s:close()
-- step sheet at 4x: one row per build, outline first, then each part added, then the ways it turns
local P={frame={"branch_1","branch_2"},leaf_wall={"palm_leaf_1","branch_1","branch_2","vine_1","moss_1"},log_wall={"log_1","log_2","log_3","rope_1"},stone_wall={"clay_1","stone_1","stone_2","stone_3"},gate={"branch_1","branch_2","plank_1","plank_2","rope_1"}}
local add={frame={1,2},leaf_wall={2,3,1,4},log_wall={1,2,3,4},stone_wall={2,3,4,1},gate={1,2,3,4,5}}
local S=Image(15*20+8,5*28+50,ColorMode.RGB) S:clear(col("4c6640"))
for j,k in ipairs{"frame","leaf_wall","log_wall","stone_wall","gate"} do local x,y=6,(j-1)*28+4
  S:drawImage(im("out/"..k.."_outline.png"),Point(x,y)) x=x+20
  for n=1,#add[k]-1 do S:drawImage(im("out/"..k.."_outline.png"),Point(x,y)) for q=1,#P[k] do for m=1,n do if add[k][m]==q then S:drawImage(im("out/"..k.."_part_"..P[k][q]..".png"),Point(x,y)) end end end x=x+20 end
  x=6+5*20+6 S:drawImage(im("out/"..k..".png"),Point(x,y)) x=x+26
  for _,t in ipairs{"_side","_end","_corner_back_left","_corner_back_right","_corner_front_left","_corner_front_right"} do S:drawImage(im("out/"..k..t..".png"),Point(x,y)) x=x+20 end
  if k=="gate" then x=x+6 for _,t in ipairs{"_untied","_open"} do S:drawImage(im("out/gate"..t..".png"),Point(x,y)) x=x+20 end end end
local x,y=6,5*28+4 local R1="out/leaf_roof_single" local RP={"branch_1","branch_2","palm_leaf_1","palm_leaf_2"}
for n=0,4 do S:drawImage(im(R1.."_outline.png"),Point(x,y)) for m=1,n do S:drawImage(im(R1.."_part_"..RP[m]..".png"),Point(x,y)) end if n==4 then S:drawImage(im("out/leaf_roof_front_both.png"),Point(x,y+32)) end x=x+38 end
S=big(S,4) local s=Sprite(S.width,S.height,ColorMode.RGB) s.cels[1].image=S s:saveCopyAs("steps_building.png") s:close()
