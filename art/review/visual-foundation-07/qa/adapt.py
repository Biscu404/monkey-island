from pathlib import Path
src=Path('sources/VF06/studio.lua').read_text()
a=src[:src.index('local function pose')]
s=src[len(a):]
def cut(x,y,new):
 global s
 i=s.index(x);j=s.index(y,i)
 s=s[:i]+new+s[j:]
s=s.replace('rough,direct)','rough,direct,study)',1).replace('headX=lean+(run and not classic and R(dx*.85) or 0)','''-- Pelvis stays where it was. Bring the neckline over it.
  headX=study==2 and 0 or lean
  lean=0''')
cut(' -- Resculpt',' local anchor=',""" -- One stepped fold, a continuous waistband, and a shaded side panel.
 local w=at({6,6,5,5,4,5,5,6,6},a)
 for yy=-23,-12 do
  local r=w-(yy==-23 and 2 or yy==-22 and 1 or yy>=-14 and 1 or 0)
  for xx=-r,r do
   local k=xx< -1 and yy<=-19 and "o" or xx>=r-2 and "m" or "l"
   if yy==-23 then k=math.abs(xx)<3 and (back and "p" or "f") or "o" end
   if yy==-22 and math.abs(xx-R(dx))<2 then k=back and "m" or "h" end
   if yy==-21 and math.abs(xx-R(dx))<2 then k="m" end
   if yy==-18 and xx< -3 then k="o" end
   if yy==-16 and xx>=1 or yy==-15 and xx>=-1 or yy==-13 then k="m" end
   if yy==-12 then k="p" end
   dot(yy==-12 and 12 or 11,xx,yy+bob,k)
  end
 end
 row(11,-w+1,-22+bob,"noo")
 row(11,-w+1,-14+bob,"ool")
 if rough then
  -- Faded yoke, sailcloth mend, long split shirttail with two depths.
  local salt=clay and "V" or "U"
  row(11,-w+1,-22+bob,salt..salt..salt.."o")
  stamp(11,w-4,-18+bob,{"pmmm","mRSk","mRRk","mppp"})
  stamp(12,-w,-13+bob,{"mlllm","molmm","mlmp.","mlp..","pp..."})
  stamp(12,w-3,-13+bob,{"mlmm","mlmp",".mlp",".pp."})
 end
""")
cut(' if fx and not idle and pulse>.5',' local function arm(s)',""" -- Authored contact, load, pass and lift keys. Columns are elbow and wrist.
 local walkKeys={{-2,5,-3,9},{-2,5,-2,9},{0,5,1,10},{1,5,3,9},{2,5,4,8},{2,5,3,9},{0,5,0,10},{-1,5,-2,10}}
 local runKeys={{-5,4,-2,7},{-4,5,-1,8},{-2,5,2,7},{1,5,5,4},{2,4,5,2},{2,5,5,3},{0,5,4,6},{-3,5,1,8}}
""")
s=s.replace('local x=side*spread+lean','local x=side*spread-(study==2 and not idle and R(drive) or 0)').replace('key(1)*.16','key(1)*.12')
cut('    -- The trailing','  joint(x,y,near)',"""    if run and key(3)>4 then wy=math.max(y+2,wy) end
    if not near and key(3)*side*drive>0 then wx=wx+side end
    -- The trailing far hand recedes behind the rib cage in a front three-quarter view.
    if not near and not back and run and (q<=.13 or q>=.94) then
     ex=sign*math.min(2,sign*ex)
     wx=sign*math.min(3,sign*wx)
     wy=y+6
    end
    if near and back and run and (q<.25 or q>.76) then
     wx=sign*math.max(4,sign*wx)
     wy=math.min(wy,y+6)
    end
    if run and near and not back then
     -- On the catch keep the thumb clear of the strap. On recovery clear the pouch.
     wx=sign*math.min(-1,sign*wx)
     if q<.24 or q>.8 then wy=math.min(wy,y+7) end
    end
   end
  end
""")
cut('  if rough then\n   local salt','  local len=',"""  if rough then
   local salt=clay and "V" or "U"
   row(i,x-1,y+1,lit and salt..salt.."o" or "olp",side>0)
   if side*sign<0 then
    -- Short, torn sleeve. Retain the upper arm under the cut.
    for yy=y+2,ey do
     for xx=-15,15 do im[i]:drawPixel(24+xx,40+yy,0) end
     local cx=R(x+(ex-x)*(yy-y)/(ey-y))
     row(i,cx-1,yy,lit and "hef" or "efg")
     if yy==y+2 then row(i,cx-2,yy,lit and "omhep" or "mlefp",flip) end
    end
   else
    row(i,ex-3,ey-1,lit and "moonlmp" or "mmlmmpp")
    row(i,ex-2,ey,lit and "oomlp" or "mlmpp",flip)
    row(i,ex-1,ey+1,"mppl",flip)
   end
  end
""")
cut('  if rough and near then',' end\n arm(-1)',"""  local hx,hy=wx,wy+1
  local hand=near and 23 or 22
  local pattern=lit and {"ihe","efg",".g."} or {"hef","efg",".g."}
  if run and study~=1 then
   local dir=wx>ex and 1 or wx<ex and -1 or 0
   if math.abs(wx-ex)>=2 then
    hx=wx+dir
    hy=wy+(wy>ey+2 and 1 or wy<ey-1 and -1 or 0)
    pattern=lit and {"ihf","heg","fgg"} or {"hef","efg","fgg"}
    if wy<ey then pattern=lit and {".ih","hhe","fgf"} or {".he","hef","gff"} end
   else
    hy=wy+(wy<ey and -1 or 1)
    pattern=lit and {"ihf","heg","fg."} or {"hef","efg","fg."}
   end
   if spread==4 and not back and near and q>=.32 and q<=.66 then
    hx=sign*math.min(0,hx*sign)
    hy=math.max(y+2,hy)
    -- Separate the curled knuckles from the leather at the apex.
    if q>=.43 and q<=.57 then
     pattern={".ii","hhe","fga"}
     dot(hand,hx+2*sign,hy,"p")
     dot(hand,hx+sign,hy-2,"p")
    else
     pattern={"ihf","heg","gga"}
    end
   end
   stamp(hand,hx-1,hy-1,pattern,dir<0)
  else
   stamp(hand,hx-1,hy-1,pattern)
  end
  if near and hx>=bx-1 and hx<=bx+6 and hy>=by-1 and hy<=by+6 then
   row(hand,hx-1,hy+1,"gaa")
   dot(hand,hx-1,hy,"f")
  end
  guides:drawPixel(24+wx,40+wy,px.rgba(244,245,251,255))
  guides:drawPixel(24+hx,40+hy,px.rgba(255,191,35,255))
""")
s=s.replace('local crown=rough and','local crown=false and').replace('if rough and not clay','if false and not clay').replace('elseif rough then','elseif false then')
a=a.replace('Far hand','Far forearm').replace('Near hand','Near forearm').replace('"Tie and ponytail"}','"Tie and ponytail","Far fist","Near fist"}\nlocal order={1,2,3,4,22,5,6,7,8,9,10,11,12,13,14,15,16,23,17,18,19,20,21}')
s=s.replace('for i=1,#names do','for _,i in ipairs(order) do').replace('for i,name in ipairs(names) do','for _,i in ipairs(order) do local name=names[i]').replace('  local r=im:shrinkBounds()', '''  if hi==4 and ims[22] then im:drawImage(ims[22]) end
  if hi==16 and ims[23] then im:drawImage(ims[23]) end
  local r=im:shrinkBounds()''')
s=s.replace('eye or 1','eye or 0').replace('e==1 and idx','e==0 and idx').replace('   for i,im in pairs(ims) do','''   if not rough then
    for study,key in ipairs({"restore","upright"}) do
     for _,suffix in ipairs({"","q"}) do
      local test,marks=pose(clay,d,k,f,count,suffix=="",0,false,false,study)
      part(key.."near"..suffix,idx,test,15,16)
      part(key.."far"..suffix,idx,test,3,4)
      part(key.."guide"..suffix,idx,{marks},1,1)
      if study==2 then
       part(key.."head"..suffix,idx,test,17,21)
      end
     end
    end
   end
   for i,im in pairs(ims) do''')
s=s.replace('{2,6,10,14}','{2,6,8,10,14}').replace('{0,4,8,12}','{0,4,12}').replace('"06','"07').replace('or 10\n  local gif','or 5\n  local gif').replace('or k==5 and 8 or 12','or 8').replace('110 or k==3 and 60 or k==4 and 40','240 or k==3 and 90 or k==4 and 60').replace('{16,17,0,2,4,6,8,10,12,14}','{2,14,6,10,8}').replace('k==3 and 16 or k==4 and 52','k==3 and 8 or k==4 and 44').replace('{0,16,55}','{0,8,47}')
Path('sources/studio.lua').write_text(a+s)

