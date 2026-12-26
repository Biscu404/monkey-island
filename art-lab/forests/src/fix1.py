import re
p='src/pines.lua';s=open(p).read()
a=s.index('-'*64+' fan palmetto');b=s.index('-'*64+' pine seedlings')
new='''---------------------------------------------------------------- fan palmetto: low fans of stiff blades, each fan edged by its own dark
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
brk(36,19,{ {100,15,4,FOL,1}, {62,15,4,COP,1}, {135,16,4,FOL,2}, {35,16,4,FOL,1}, {160,16,4,COP,2}, {12,16,4,FOL,2}, {112,9,3,FOL,3}, {60,9,3,COP,3} },"bracken_1")
brk(28,15,{ {85,12,3,FOL,1}, {128,13,4,FOL,2}, {42,13,4,COP,2}, {165,12,3,FOL,2}, {10,12,3,FOL,2} },"bracken_2")
brk(18,10,{ {90,8,2,FOL,2}, {150,8,3,COP,2}, {28,8,3,FOL,2} },"bracken_3")
brk(32,17,{ {95,14,4,COP,1}, {135,14,4,COP,2}, {45,14,4,COP,2}, {168,14,4,COP,3}, {10,14,4,FOL,2}, {70,8,3,COP,3} },"bracken_4")

'''
s=s[:a]+new+s[b:]
s=s.replace("if t<.35 and (k+y//6)%3~=0 then L.set(c,m+k,y,BARK,lv-1)","if t<.30+.05*math.sin(k*1.9) then L.set(c,m+k,y,BARK,math.max(1,lv-1-(((y+k*0)%6==0 and (y//6+k)%3~=0) and 1 or 0)))")
s=s.replace("if (k*5+math.floor(y/9)*3)%7==0 then lv=lv-1 end","if (k*5+math.floor((y+k*4)/11)*3)%9==0 then lv=lv-1 end")
s=s.replace("local r=rr(20,26)","local r=rr(25,31)")
open(p,'w').write(s)
