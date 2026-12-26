-- The Pines, second drawing (photos: pine flatwoods, autumn bracken, needle floor, uprooted pines)
-- aseprite.exe -b --script src/pines.lua
local HERE = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE,"..","..","flora","flora_lib.lua"))
local DIR = app.fs.joinPath(HERE,"..","pines")
local R = L.ramp
local FOL = R"1f4542 2a574e 37685a 487a66 5c8c72 7ba585"
local COP = R"4a2a22 6b3a24 8d5029 a96c38 c4935a"
local TAN = R"5c4030 80603e a08352 bfa46c"
local BARK = R"3a2a24 4c372c 634735 7a5a42 937252"
local GREY = R"3f3b36 57524a 746e63 918a7c aea797"
local SOIL = R"33241d 46301f 5c402a 745437"
local MOSS = R"2f5136 44693c 5f8447 7d9d55"
local seed = 7
local function rnd() seed = (seed*1103515245+12345) % 2147483648; return seed/2147483648 end
local function rr(a,b) return a + math.floor(rnd()*(b-a+1)) end
local function save(c,n,o) L.save(c, DIR, n, o) end

---------------------------------------------------------------- fan palmetto: low fans of stiff blades, each fan edged by its own dark
local function fan(c, x0,y0, cx,cy, r, ramp, base, mid, spread)
  L.line(c, x0,y0, cx,cy, ramp==TAN and TAN or FOL, 1)
  local n = r>=8 and 9 or r>=6 and 7 or 5
  local function blades(rad, dark)
    for i=0,n-1 do
      local a = mid - spread/2 + spread*i/(n-1); local t = math.rad(a)
      local len = rad*(1-.18*math.abs(i/(n-1)-.5)*2)
      local dx,dy = math.cos(t)*len, -math.sin(t)*len*.78
      if dark then
        for ox=-1,1 do L.line(c,cx+ox,cy,cx+dx+ox,cy+dy+1,ramp,1) end
      else
        local light = math.sin(math.rad(a-45+0))   -- lit from upper left
        local lv = base + (light>.6 and 2 or light>0 and 1 or 0)
        L.line(c,cx,cy,cx+dx,cy+dy,ramp,lv)
        L.set(c,cx+dx*.6,cy+dy*.6,ramp,lv+1); L.set(c,cx+dx*.8,cy+dy*.8,ramp,lv+1)
      end
    end
  end
  blades(r,true); blades(r,false)
  L.set(c,cx,cy,ramp,base); L.set(c,cx,cy+1,ramp,1)
end
local function pal(w,h,list,name)
  local c = L.new(w,h)
  for _,f in ipairs(list) do fan(c, f[1],h-2, f[2],f[3], f[4], f[5] or FOL, f[6], f[7], f[8] or 210) end
  save(c,name)
end
pal(38,21,{ {19,19,10,9,nil,1,90}, {17,9,12,8,nil,1,125}, {21,29,12,8,nil,1,55}, {22,29,16,6,TAN,1,20,170},
            {17,9,16,7,nil,2,150,190}, {19,20,15,9,nil,2,95,200} },"fan_palmetto_1")
pal(27,16,{ {13,16,8,7,nil,1,75}, {12,8,10,7,nil,2,125}, {14,18,11,7,nil,2,65} },"fan_palmetto_2")
pal(18,11,{ {9,6,7,6,nil,1,120}, {9,11,8,6,nil,2,70} },"fan_palmetto_3")

---------------------------------------------------------------- bracken: broad feathered fronds spreading from one foot
local function frond(c, x0,y0, a, len, wide, ramp, base)
  local t = math.rad(a); local ux,uy = math.cos(t), -math.sin(t)*.72
  local lvb = base + ((a>75 and a<175) and 1 or 0)
  for pass=1,2 do for i=0,len do
    local k = i/len
    local droop = k*k*len*.28*math.abs(ux)
    local x,y = x0+ux*i, y0+uy*i+droop
    local w = k<.2 and 0 or wide*(1-(k-.2)/.85)
    if pass==1 then
      if i%2==0 and w>0 then
        for j=1,math.floor(w+.5) do
          -- leaflets sweep forward, near side darker
          L.set(c, x-uy*j+ux*j*.5, y+ux*j*.8*(ux<0 and -1 or 1)+j*.15, ramp, math.max(1,lvb-1+(j==math.floor(w+.5) and 1 or 0)))
          L.set(c, x+uy*j+ux*j*.5, y-math.abs(ux)*j*.8+j*.1, ramp, lvb+1)
        end
      end
    else L.set(c,x,y,ramp,k<.2 and 1 or lvb+(i%3==0 and 1 or 0)) end
  end end
end
local function brk(w,h,list,name)
  local c = L.new(w,h)
  for _,f in ipairs(list) do frond(c, w/2+(f[6] or 0), h-3, f[1],f[2],f[3],f[4],f[5]) end
  save(c,name)
end
brk(36,19,{ {118,14,4,FOL,1}, {58,15,4,COP,1}, {140,16,4,FOL,2}, {35,16,4,FOL,1}, {160,16,4,COP,2}, {12,16,4,FOL,2}, {130,9,3,FOL,3}, {48,9,3,COP,3} },"bracken_1")
brk(28,15,{ {128,13,4,FOL,2}, {42,13,4,COP,2}, {165,12,3,FOL,2}, {10,12,3,FOL,2} },"bracken_2")
brk(18,10,{ {150,8,3,COP,2}, {28,8,3,FOL,2} },"bracken_3")
brk(32,17,{ {120,13,4,COP,1}, {140,14,4,COP,2}, {45,14,4,COP,2}, {168,14,4,COP,3}, {10,14,4,FOL,2}, {55,8,3,COP,3} },"bracken_4")

---------------------------------------------------------------- pine seedlings: soft young tufts, one or two whorls
local function seedling(w,h,tiers,name)
  local c = L.new(w,h); local m = w//2
  L.line(c,m,h-2,m,2,BARK,2)
  for i,t in ipairs(tiers) do
    for d=-t[2],t[2] do
      local y = t[1] + math.floor(math.abs(d)*.55)
      L.set(c,m+d,y,FOL, d<0 and 5 or 4); L.set(c,m+d,y+1,FOL, d<0 and 3 or 2)
      if d%2==0 then L.set(c,m+d,y+2,FOL,1) end
    end
  end
  L.set(c,m,0,FOL,5); L.set(c,m,1,FOL,5); save(c,name)
end
seedling(13,16,{{10,5},{6,4},{2,2}},"seedling_1")
seedling(9,11,{{6,3},{2,2}},"seedling_2")

---------------------------------------------------------------- needle carpet: soft patch like the game's bare earth, made of needle strokes
local function carpet(w,h,name,holes)
  local img = Image(w,h,ColorMode.RGB)
  local B = {0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5}
  local function wob(a,s) return math.sin(a*2+s)*.10+math.sin(a*3+s*2.3)*.09+math.sin(a*5+s*1.7)*.05 end
  local s = rnd()*6
  local tone = {} -- needles laid over each other
  for i=0,w*h-1 do tone[i] = 2 end
  for i=1,w*h//9 do
    local x,y,l = rr(0,w-1), rr(0,h-1), rr(2,5)
    local dx = rnd()<.5 and 1 or -1; local dy = ({0,0,.5,-.5,1})[rr(1,5)]
    local t = ({1,2,3,3,3,4})[rr(1,6)]
    for k=0,l do local a,b = math.floor(x+dx*k), math.floor(y+dy*k)
      if a>=0 and b>=0 and a<w and b<h then tone[b*w+a] = t end end
  end
  for i=1,w*h//260 do tone[rr(0,h-1)*w+rr(0,w-1)] = 5 end
  local col = {"56412f","634530","734d33","83593a","9d7248"}
  for y=0,h-1 do for x=0,w-1 do
    local nx,ny = (x+.5-w/2)/(w/2), (y+.5-h/2)/(h/2)
    local d = math.sqrt(nx*nx+ny*ny) + wob(math.atan(ny,nx),s)
    local e = (0.86-d)/.30
    if e > (B[(y%4)*4+x%4+1]+.5)/16 then img:drawPixel(x,y,L.hex(col[tone[y*w+x]])) end
  end end
  local sp = Sprite(w,h,ColorMode.RGB); sp.cels[1].image = img
  sp:saveCopyAs(app.fs.joinPath(DIR,name..".aseprite")); sp:saveCopyAs(app.fs.joinPath(DIR,name..".png")); sp:close()
end
carpet(104,60,"needle_bed_1"); carpet(76,44,"needle_bed_2"); carpet(46,28,"needle_bed_3"); carpet(120,52,"needle_bed_4")

---------------------------------------------------------------- old pine torn out of the ground: trunk, root plate, broken branches
do
  local w,h = 138,52; local c = L.new(w,h)
  local ax,ay,bx,by = 26,31, 126,19
  -- branches on the far side first
  for _,b in ipairs{{70,-9,6},{88,-12,7},{101,-8,5},{114,-10,8}} do
    local t=(b[1]-ax)/(bx-ax); local y=ay+(by-ay)*t-5
    L.line(c,b[1],y,b[1]+b[3],y+b[2],BARK,2); L.line(c,b[1]+1,y,b[1]+b[3]+1,y+b[2]+1,BARK,3)
    L.line(c,b[1]+b[3]//2,y+b[2]//2,b[1]+b[3]//2+5,y+b[2]//2-1,BARK,2) end
  for x=ax,bx do
    local t=(x-ax)/(bx-ax); local y=ay+(by-ay)*t; local r=9-4.5*t
    for k=-math.floor(r),math.floor(r) do
      local v=k/r
      local lv = v<-.75 and 4 or v<-.25 and 5 or v<.2 and 4 or v<.6 and 3 or v<.85 and 2 or 1
      local yy=math.floor(y+k+.5)
      -- bark plates: long cracks along the trunk, broken across
      local row=math.floor((k+20)/3); local plate=(x+row*7)%13
      if (k+20)%3==0 and (x*3+row*11)%17>4 then lv=lv-1 end
      if plate==0 and (k+20)%3~=0 then lv=lv-1 end
      L.set(c,x,yy,BARK,lv)
    end
  end
  -- broken end, pale splinters
  for k=-4,3 do local o=({3,1,5,2,6,3,1,4})[k+5]
    for i=0,o do L.set(c,bx+i,by+k,TAN, k<0 and 4 or 3) end end
  -- moss lies on top in two long runs
  for _,m in ipairs{{44,66},{80,93}} do for x=m[1],m[2] do
    local t=(x-ax)/(bx-ax); local y=ay+(by-ay)*t; local r=9-4.5*t
    local e=math.min(x-m[1],m[2]-x); local d=math.min(4,1+e//2)+((x*5)%3==0 and 1 or 0)
    for k=0,d-1 do L.set(c,x,math.floor(y-r+k+.5),MOSS,k==0 and 4 or k<d-1 and 3 or 2) end end end
  -- stubs on the near side
  for _,b in ipairs{{60,5,5},{84,6,6},{106,5,4}} do
    local t=(b[1]-ax)/(bx-ax); local y=ay+(by-ay)*t+2
    L.line(c,b[1],y,b[1]+b[3],y+b[2],BARK,4); L.line(c,b[1],y+1,b[1]+b[3],y+b[2]+1,BARK,2); L.set(c,b[1]+b[3],y+b[2],TAN,3) end
  -- the root plate: a standing disc of earth and roots, seen half from the side
  for y=8,47 do for x=4,30 do
    local nx,ny=(x-17)/11,(y-28)/19
    local d=nx*nx+ny*ny+math.sin(math.atan(ny,nx)*7)*.09
    if d<1 then
      local lv = 2+((nx+ny)<-.55 and 1 or 0)+((x*7+y*13)%11==0 and 1 or 0)-((nx+ny)>.6 and 1 or 0)
      L.set(c,x,y,SOIL,lv) end end end
  for i,a in ipairs{200,172,146,120,96,232,258,284,312,60,30} do
    local t=math.rad(a); local r=rr(25,31)
    local x,y,x1,y1=17,28,17+math.cos(t)*r*.62,28-math.sin(t)*r*.92
    y1=math.min(48,math.max(2,y1)); x1=math.max(1,x1)
    local mx,my=(x+x1)/2+rr(-2,2),(y+y1)/2+rr(-2,2)
    L.line(c,x,y,mx,my,BARK,3); L.line(c,x+1,y,mx+1,my,BARK,2); L.line(c,x,y-1,mx,my-1,BARK,4); L.line(c,mx,my,x1,y1,BARK,a>90 and a<250 and 4 or 3)
  end
  save(c,"torn_pine")
  -- the hole it left
end
---------------------------------------------------------------- dead standing pine: grey, top broken off, branch stubs
local function snag(w,h,r0,r1,stubs,name)
  local c=L.new(w,h); local m=w//2
  for _,s in ipairs(stubs) do local y,dx,dy=s[1],s[2],s[3]
    L.line(c,m,y,m+dx,y+dy,GREY,dx<0 and 4 or 2); L.line(c,m,y+1,m+dx*.7,y+1+dy*.7,GREY,2) end
  for y=4,h-3 do
    local t=(h-3-y)/(h-7); local r=r0+(r1-r0)*t+(t<.09 and (.09-t)*30 or 0)
    for k=-math.floor(r+.5),math.floor(r+.5) do
      local v=k/r; local lv=v<-.6 and 4 or v<-.1 and 5 or v<.3 and 4 or v<.7 and 3 or 2
      if (k*5+math.floor((y+k*4)/11)*3)%9==0 then lv=lv-1 end
      if t>.35 and t<.62 and k>=0 and k<=1 then lv=2 end  -- bark gone, long split
      if t<.30+.05*math.sin(k*1.9) then L.set(c,m+k,y,BARK,math.max(1,lv-1-(((y+k*0)%6==0 and (y//6+k)%3~=0) and 1 or 0))) else L.set(c,m+k,y,GREY,lv) end
    end end
  local r=math.floor(r1+.5) for k=-r,r do for i=0,({3,1,4,0,2,1,3})[(k+r)%7+1] do L.set(c,m+k,4-i,GREY,k<0 and 5 or 3) end end
  save(c,name)
end
snag(40,92,5,3,{{26,-12,-5},{34,11,-6},{46,-9,-2},{18,8,-5},{57,7,-1}},"snag_1")
snag(26,58,3.4,2,{{18,-8,-4},{25,8,-4},{36,-6,-1}},"snag_2")
---------------------------------------------------------------- pine cones and a fallen branch
do local C={O={COP,2},o={COP,3},l={COP,4},d={COP,1}}
  save(L.ascii({"..lo.....",".looO....",".oOoOd.lo","..OdO.oOd",".........  "},C),"pine_cones_1")
  save(L.ascii({".lo..",".oOd.","..d.."},C),"pine_cones_2")
end
do local c=L.new(34,14)
  L.line(c,2,11,28,5,BARK,3); L.line(c,2,12,26,6,BARK,1); L.line(c,2,10,12,8,BARK,4)
  for _,b in ipairs{{12,9,5,-6},{17,8,7,4},{21,7,5,-6},{25,6,7,4},{28,5,4,-4}} do L.line(c,b[1],b[2],b[1]+b[3],b[2]+b[4],BARK,2)
    for k=1,4 do local x,y=b[1]+b[3]*k/4,b[2]+b[4]*k/4; L.line(c,x-1,y,x+3,y-1,COP,3); L.set(c,x+2,y+1,COP,2); L.set(c,x+3,y-1,COP,4) end end
  save(c,"dead_branch") end
