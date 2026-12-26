from pathlib import Path
p=Path('art/review/visual-foundation-08/sources/studio.lua')
s=p.read_text(); start=s.index('local function pose'); pre=s[:start]; s=s[start:]
s=s.replace('headX=study==2 and 0 or lean','headX=0 -- keep the head above the hips across instant reversals')
s=s.replace('sole=-1+R(travelY*stride*.34)-R(lift*.62)','sole=-1+R(travelY*stride*(a==8 and .45 or .34))-R(lift*.62)')
s=s.replace('if a==0 or a==8 then ky=-8+bob+R(travelY*stride*.18)-R(lift*.28) end','if a==0 or a==8 then ky=math.min(sole-4,-8+bob+R(travelY*stride*.18)-R(lift*.28)) end')
s=s.replace('shape=lift>=2 and {"gjjjg","ajjja","accca",".aaa."} or {"gkjjg","gjjjg","aaaaa"}','shape=lift>=2 and {"gjjjg","ajjja","accca",".aaa."} or {"gjkjg","gjjjg","aaaaa"}')
s=s.replace('stamp(i+2,foot-2,sole-#shape+1,shape,flip)','stamp(i+2,foot-2,sole-#shape+1,shape,a~=8 and flip)')
s=s.replace('local walkKeys={{-2,5,-3,9},{-2,5,-2,9},{0,5,1,10},{1,5,3,9},{2,5,4,8},{2,5,3,9},{0,5,0,10},{-1,5,-2,10}}','local walkKeys={{-2,5,-3,9},{-2,5,-2,9},{-1,5,0,10},{1,5,2,9},{2,5,4,8},{1,5,3,9},{0,5,1,10},{-1,5,-1,10}}')
s=s.replace('local runKeys={{-5,4,-2,7},{-4,5,-1,8},{-2,5,2,7},{1,5,5,4},{2,4,5,2},{2,5,5,3},{0,5,4,6},{-3,5,1,8}}','local runKeys={{-4,4,-1,7},{-3,5,0,7},{-2,5,2,6},{0,5,4,4},{1,4,5,2},{1,5,5,3},{0,5,3,5},{-2,5,1,7}}')
s=s.replace('local x=side*spread-(study==2 and not idle and R(drive) or 0)','local x=side*spread-(not idle and run and R(drive) or 0)-(study==2 and not idle and R(drive) or 0)')
s=s.replace('if not idle and spread<=4 then x=x+R(drive*key(1)*.12) end','-- No per-frame shoulder translation: the socket remains on the torso.')
s=s.replace('if spread==6 then\n    ex=side*math.max(6,side*ex)','if a==8 then\n    -- North gait: both arms stay in parallel lanes; the hand rises with the catch.\n    ex=x; wx=x; ey=y+R(key(2)); wy=y+R(key(4)-key(3)*.35)\n   elseif spread==6 then\n    ex=side*math.max(6,side*ex)')
s=s.replace('if run then wx=side*(key(3)>2 and 5 or 7) end','if run then wx=side*math.max(5,math.min(8,side*wx)) end')
# Replace special-case shifting wrist/fist independently with a compact hand tracking the forearm.
a=s.index('  local hx,hy=wx,wy+1'); b=s.index('  guides:drawPixel(24+wx',a)
s=s[:a]+'''  local hand=near and 23 or 22
  local vx,vy=wx-ex,wy-ey
  -- A single small VF05-inspired hand cluster, oriented with the forearm.
  -- The closed fist is centered at the wrist endpoint, with one leading knuckle.
  local hx,hy=wx,wy
  if math.abs(vx)>math.abs(vy) then hx=wx+(vx>0 and 1 or -1)
  else hy=wy+(vy<0 and -1 or 1) end
  local pattern
  if run and study~=1 then
   pattern=lit and {".ih","hhe","fgg"} or {".he","hee","fgg"}
   if math.abs(vx)<=math.abs(vy) then pattern=lit and {".i.","hhe","fgg"} or {".h.","hee","fgg"} end
  else
   pattern=lit and {".h.","hef",".g."} or {".e.","efg",".g."}
  end
  stamp(hand,hx-1,hy-1,pattern,vx<0)
  -- Keep wrist and fist continuous even when rounded endpoints lie diagonally.
  dot(i+1,wx,wy,lit and "h" or "e")
  dot(hand,hx,hy,lit and "h" or "e")
''' +s[b:]
s=s.replace('local crown=false and {"...rrsss","..Drrssrsa",".Drrssrsrsa",".rssrrssrsa"} or {"....rrss","..Drrssrsa",".rrssrrsrsa",".assrrssssa"}','local crown={"...rrssr...","..Drrssrs..",".rrssrrsra.",".assrrsssa."}')
s=s.replace('id.."07.png"','id.."08.png"').replace('id.."07quiet.png"','id.."08quiet.png"')
p.write_text(pre+s)
