local DIR = app.params.dir or "."
local C = dofile(DIR.."/chars.lua")
local pc = app.pixelColor
local function hex(h) return pc.rgba(tonumber(h:sub(2,3),16),tonumber(h:sub(4,5),16),tonumber(h:sub(6,7),16),255) end
local BASE = {
 k="#5d3f29",s="#8c664e",S="#aa8062",L="#c4946e",
 h="#342820",H="#3e2c1d",J="#5d3f29",j="#8a623c",
 ["1"]="#f4f4f0",["2"]="#d2d2ce",["3"]="#a9a8ac",["4"]="#807d88",["5"]="#5b5664",
 p="#343a48",q="#4c5468",Q="#6a7589",
 c="#75736f",d="#a29c8c",e="#c9c0a6",f="#f4eeda",
 w="#2e1f16",W="#453120",x="#5d3f29",X="#8a623c",y="#b48854",Y="#e6cc90",
 r="#5c2f22",R="#803f22",o="#a2592a",O="#c45a2a",m="#3a2028",M="#5e2a2a",n="#873a30",N="#a95238",
 K="#171319",g="#453120",G="#2a4232",
}
local INK = hex("#1e181e")
local OX, OY, N = 14, 19, 48
local LAYERS = {"back_arm","legs","torso","head","front_arm"}

local function parse(txt)
 local t = {}
 for line in txt:gmatch("[^\n]+") do
  local r,c,s = line:match("^(-?%d+) (%d+) (.*)$")
  for i=1,#s do local ch=s:sub(i,i); if ch~=" " then t[#t+1]={tonumber(c)+i-1,tonumber(r),ch} end end
 end
 return t
end
local function shift(t,dx,dy,shear)
 local o={}
 for _,v in ipairs(t) do
  local sx = dx
  if shear and shear~=0 then sx = dx + math.floor(shear*(15-v[2])/8 + 0.5) end
  o[#o+1]={v[1]+sx,v[2]+dy,v[3]}
 end
 return o
end
-- a limb from a to b: w pixels wide, lit on the left, col(t,i) gives the letter
local function limb(out,ax,ay,bx,by,w,col,t0,t1)
 local n = math.max(math.abs(math.floor(bx-ax+0.5)), math.abs(math.floor(by-ay+0.5)),1)
 local flat = math.abs(bx-ax) > math.abs(by-ay)
 for i=0,n do
  local t=i/n
  local x,y = math.floor(ax+(bx-ax)*t+0.5), math.floor(ay+(by-ay)*t+0.5)
  local g = t0+(t1-t0)*t
  for k=0,w-1 do
   if flat then out[#out+1]={x,y+k,col(g,k)} else out[#out+1]={x+k,y,col(g,k)} end
  end
 end
end
local function arm(ch,sh,hand,elbow,front,dark)
 local a=ch.rig.arm; local out={}
 local sleeve = (front and a.sleevef or a.sleeve)/7
 local function col(t,k)
  if a.backshirt and dark and t<0.86 then return k==0 and "3" or "4" end
  if a.c then
   if a.cuff and t>0.85 then return k==0 and "S" or "s" end
   return k==0 and (dark and a.c[2] or a.c[1]) or a.c[2] end
  if t < sleeve-0.01 then
   if dark then return k==0 and "3" or "4" end
   return k==0 and (front and "4" or "2") or "3" end
  if a.wrap and t>0.6 and t<0.9 then return k==0 and "e" or "c" end
  if dark then return k==0 and "s" or "k" end
  if front and k==0 and a.w>2 then return "k" end
  return k==0 and "L" or (k==a.w-1 and a.w>2 and "s" or "S")
 end
 local w=a.w
 local up = (a.thin) and 2 or w
 limb(out,sh[1],sh[2],elbow[1],elbow[2],up,col,0,0.5)
 limb(out,elbow[1],elbow[2],hand[1],hand[2],w,col,0.5,1)
 return out
end
local function leg(out,ch,hx,hy,fx,fy,dark)
 local l=ch.rig.leg; local w=ch.rig.w
 local kx = (hx+fx)/2 + 0.8 + math.max(0,(23-fy))*0.5
 local ky = math.floor((hy+fy)/2+0.5)
 local function col(t,k)
  if l[4]=="wrap" and t>0.62 then return (math.floor(t*14)%2==0) and (k==0 and "f" or "e") or "d" end
  if dark then return k==0 and l[2] or l[3] end
  return k==0 and l[1] or (k==w-1 and l[3] or l[2])
 end
 limb(out,hx,hy,kx,ky,w,col,0,0.5)
 limb(out,kx,ky,fx,fy,math.max(2,w-1),col,0.5,1)
 local x,y=math.floor(fx+0.5),math.floor(fy+0.5)
 for k=0,w do out[#out+1]={x+k-(w>2 and 1 or 0),y+1,l[5]} end
 for k=0,w do out[#out+1]={x+k-(w>2 and 1 or 0),y+2,l[6]} end
end

local function frames(ch)
 local r=ch.rig
 local P={back=parse(ch.back),legs=parse(ch.legs),torso=parse(ch.torso),head=parse(ch.head),front=parse(ch.front)}
 local hdx,hdy=r.hdx or 0, r.hdy or 0
 local lean=r.lean or 0
 local F={}
 local function handOf(list)  -- lowest, rightmost pixel of the front arm
  local bx,by=-1,-1
  for _,v in ipairs(list) do if v[2]>by or (v[2]==by and v[1]>bx) then bx,by=v[1],v[2] end end
  return {bx,by-1}
 end
 local function add(tag,ms,l,hand,axe)
  F[#F+1]={tag=tag,ms=ms,back_arm=l[1],legs=l[2],torso=l[3],head=l[4],front_arm=l[5],hand=hand or handOf(l[5]),axe=axe}
 end
 local head=shift(P.head,lean,0)
 local torso=shift(P.torso,0,0,lean)
 local back=shift(P.back,lean,0)
 local front=shift(P.front,lean,0)
 add("idle",600,{back,P.legs,torso,head,front})
 -- breathing: chest, shoulders, arms and head rise a pixel, the waist stays
 local chest={}
 for _,v in ipairs(torso) do
  if v[2]<=11 then chest[#chest+1]={v[1],v[2]-1,v[3]}; if v[2]==11 then chest[#chest+1]=v end
  else chest[#chest+1]=v end
 end
 add("idle",600,{shift(back,0,-1),P.legs,chest,shift(head,0,-1),shift(front,0,-1)})
 local X={4,2,-1,-4,-1,2}; local LIFT={0,0,0,0,3,1}
 local bob={0,1,0,0,1,0}
 local mid=(r.hipb+r.hipf)/2 - 1
 for i=1,6 do
  local j=(i+2)%6+1
  local d=bob[i]
  local legs={}
  local s=(r.lean and 1.34 or 1)
  local function fx(k) return math.floor(mid + X[k]*s + 0.5) end
  leg(legs,ch,r.hipb,15+d,fx(j),22-LIFT[j],true)
  leg(legs,ch,r.hipf-1,15+d,fx(i),22-LIFT[i],false)
  for x=r.hipb,r.hipf+1 do legs[#legs+1]={x,15+d,r.leg[2]} end
  local l=lean+1
  local swingF=-math.floor(X[i]*0.6+0.5); local swingB=-math.floor(X[j]*0.6+0.5)
  local function harm(sh,sw,front_)
   local sx,sy=sh[1]+l,sh[2]+d
   local hx,hy=sx+sw, sy+6-(math.abs(sw)>2 and 1 or 0)
   return arm(ch,{sx,sy},{hx,hy},{sx+math.floor(sw/3),sy+3},front_,not front_), {hx+1,hy}
  end
  local fa,hand=harm({r.shf[1],r.shf[2]},swingF,true)
  local ba=harm({r.shb[1],r.shb[2]},swingB,false)
  add("walk",100,{ba,legs,shift(torso,0,d,1),shift(head,1,d),fa},hand)
 end
 local function pose(tag,ms,dx,dy,fr,bk,legsdef,axe,headx,heady)
  local legs={}
  leg(legs,ch,r.hipb+math.floor(dx/2),15+dy,legsdef[1],legsdef[2],true)
  leg(legs,ch,r.hipf-1+math.floor(dx/2),15+dy,legsdef[3],legsdef[4],false)
  for x=r.hipb,r.hipf+1 do legs[#legs+1]={x+math.floor(dx/2),15+dy,r.leg[2]} end
  local sf={r.shf[1]+dx+lean,r.shf[2]+dy}; local sb={r.shb[1]+dx+lean,r.shb[2]+dy}
  local fa=arm(ch,sf,fr[2],fr[1],true,false)
  local ba=arm(ch,sb,bk[2],bk[1],false,true)
  add(tag,ms,{ba,legs,shift(torso,dx,dy,dx>0 and 1 or (dx<0 and -1 or 0)),shift(head,dx+(headx or 0),dy+(heady or 0)),fa},
   {fr[2][1],fr[2][2]},axe)
 end
 local function ax(hx,hy,ex,ey,dx,dy) -- handle from the hand to the head, flint head
  local o={}
  limb(o,hx,hy,ex,ey,1,function() return "X" end,0,1)
  for _,v in ipairs({{0,0,"Q"},{1,0,"e"},{0,1,"q"},{1,1,"Q"},{2,0,"Q"},{2,1,"q"},{1,2,"p"}}) do o[#o+1]={ex+dx*v[1],ey+dy*v[2],v[3]} end
  return o
 end
 local F_back={5,22,13,22}
 pose("swing",220,-2,0,{{9,6},{6,3}},{{6,13},{10,13}},F_back,ax(6,3,2,0,-1,1),0,0)
 pose("swing",70,3,1,{{18,12},{21,13}},{{6,12},{4,14}},{4,22,15,22},ax(21,13,26,14,-1,1),1,0)
 pose("swing",160,3,2,{{17,15},{18,19}},{{6,13},{4,15}},{5,22,15,22},ax(18,19,22,22,-1,1),1,1)
 pose("crouch",400,2,6,{{18,19},{19,23}},{{6,20},{8,22}},{6,22,14,22},nil,1,1)
 return F
end

local function image(list,pal,only)
 local im=Image(N,N,ColorMode.RGB)
 for _,v in ipairs(list) do
  local x,y=v[1]+OX,v[2]+OY
  local digit=v[3]:match("%d")~=nil
  if x>=0 and x<N and y>=0 and y<N and (only==nil or digit==only) then
   im:drawPixel(x,y,hex(pal[v[3]] or error("no colour "..v[3])))
  end
 end
 return im
end

local hands={}
for n,ch in ipairs(C) do
 local pal={}
 for k,v in pairs(BASE) do pal[k]=v end
 for k,v in pairs(ch.skin or {}) do pal[k]=v end
 for k,v in pairs(ch.map or {}) do pal[k]=v end
 local F=frames(ch)
 local spr=Sprite(N,N,ColorMode.RGB)
 local lay={}
 spr.layers[1].name="outline"; lay.outline=spr.layers[1]
 for _,name in ipairs({"back_arm","legs","torso","head","front_arm","shirt","axe_preview"}) do
  local l=spr:newLayer(); l.name=name; lay[name]=l end
 local body=Image(N*#F,N,ColorMode.RGB); local shirt=body:clone(); local axes=body:clone()
 local hs={}
 for i,f in ipairs(F) do
  if i>1 then spr:newEmptyFrame(i) end
  spr.frames[i].duration=f.ms/1000
  -- who is on top at each pixel
  local top={}
  for _,name in ipairs(LAYERS) do
   for _,v in ipairs(f[name]) do
    local x,y=v[1]+OX,v[2]+OY
    if x>=0 and x<N and y>=0 and y<N then top[y*N+x]={name,v[3]} end
   end
  end
  local imgs={}
  for _,name in ipairs(LAYERS) do imgs[name]=Image(N,N,ColorMode.RGB) end
  imgs.shirt=Image(N,N,ColorMode.RGB); imgs.outline=Image(N,N,ColorMode.RGB)
  for k,v in pairs(top) do
   local x,y=k%N,k//N
   local name=v[2]:match("%d") and "shirt" or v[1]
   local c=v[2]
   if ch.rim and not v[2]:match("%d") and (not top[k-N] or (not top[k-1] and y<34)) then c="t" end
   if ch.rim and v[2]:match("%d") and (not top[k-N] or not top[k-1]) then c="1" end
   imgs[name]:drawPixel(x,y,hex(pal[c] or error("no colour "..c)))
  end
  -- outline: broken (default), full ink, coloured edge (selout) or none
  local mode=ch.outline or "broken"
  for y=0,N-1 do for x=0,N-1 do
   local k=y*N+x
   if not top[k] and mode~="none" then
    local below,above=top[k+N],top[k-N]
    local l,r=x>0 and top[k-1], x<N-1 and top[k+1]
    if below or above or l or r then
     if mode=="selout" then
      local v=below or r or l or above
      local c=hex(pal[v[2]])
      imgs.outline:drawPixel(x,y,pc.rgba(math.floor(pc.rgbaR(c)*0.5),math.floor(pc.rgbaG(c)*0.42),math.floor(pc.rgbaB(c)*0.48),255))
     else
      local lit = mode=="broken" and below and not above and not r and ("1Lfe2jyY"):find(below[2],1,true)
      if not lit then imgs.outline:drawPixel(x,y,INK) end
     end
    end
   end
  end end
  for name,im in pairs(imgs) do
   spr:newCel(lay[name],i,im)
   if name=="shirt" then shirt:drawImage(im,Point((i-1)*N,0)) end
  end
  for _,name in ipairs({"outline","back_arm","legs","torso","head","front_arm"}) do body:drawImage(imgs[name],Point((i-1)*N,0)) end
  if f.axe then local a=image(f.axe,pal); spr:newCel(lay.axe_preview,i,a); axes:drawImage(a,Point((i-1)*N,0)) end
  hs[#hs+1]={f.tag,f.hand[1]+OX,f.hand[2]+OY}
 end
 local from=1
 for i=1,#F do
  if i==#F or F[i+1].tag~=F[i].tag then local t=spr:newTag(from,i); t.name=F[i].tag; from=i+1 end
 end
 spr:saveAs(DIR.."/survivor_"..n..".aseprite")
 body:saveAs(DIR.."/sheet_"..n..".png"); shirt:saveAs(DIR.."/sheetshirt_"..n..".png"); axes:saveAs(DIR.."/sheetaxe_"..n..".png")
 local one=Image(N,N,ColorMode.RGB); one:drawImage(body,Point(0,0)); one:saveAs(DIR.."/survivor_"..n..".png")
 local s1=Image(N,N,ColorMode.RGB); s1:drawImage(shirt,Point(0,0)); s1:saveAs(DIR.."/survivor_"..n.."_shirt.png")
 hands[#hands+1]={n,hs}
 spr:close()
end
local out={}
for _,h in ipairs(hands) do
 local tags,order={},{}
 for _,v in ipairs(h[2]) do if not tags[v[1]] then tags[v[1]]={}; order[#order+1]=v[1] end; table.insert(tags[v[1]],"["..v[2]..","..v[3].."]") end
 local fr={}
 for _,t in ipairs(order) do for i,p in ipairs(tags[t]) do fr[#fr+1]='"'..t..'_'..i..'": '..p end end
 out[#out+1]='"'..h[1]..'": {'..table.concat(fr,", ")..'}'
end
local fh=io.open(DIR.."/hands.json","w"); fh:write("{\n "..table.concat(out,",\n ").."\n}\n"); fh:close()
