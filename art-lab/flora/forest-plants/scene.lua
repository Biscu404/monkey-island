-- lays the finished sprites out beside the game's own trees, inside Aseprite
local R="../ref/" local cache={}
local function im(p) if not cache[p] then cache[p]=Image{fromFile=p} end return cache[p] end
local function col(h,a) return app.pixelColor.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5,6),16),a or 255) end
local W,H=500,290
local T={ kapok={{0,0,166,146},{1503,0,92,132},112,46,119,83,73},fig={{1074,434,160,140},{0,651,92,130},110,46,117,80,70},
 pine={{2004,1317,102,174},{412,1559,92,138},118,46,125,51,87},ipine={{2383,2033,62,122},{378,2210,44,96},76,22,83,31,61},
 almond={{1800,1796,112,98},{226,2033,44,116},96,22,103,56,49}, young={{1080,2553,60,52},{1629,2553,36,71},51,18,58,30,26}}
local function scene(out,ground,spots,items,person)
  local base=Image(W,H,ColorMode.RGB) base:clear(col(ground))
  for _,q in ipairs(spots) do for y=-3,3 do for x=-q[3],q[3] do if (x/q[3])^2+(y/3.5)^2<=1 and not((x+y)%2==0 and (x/q[3])^2+(y/3.5)^2>.5) then
    local X,Y=q[1]+x,q[2]+y if X>=0 and Y>=0 and X<W and Y<H then base:drawPixel(X,Y,col(q[4])) end end end end end
  table.sort(items,function(a,b) return a[3]<b[3] end)
  local tr=im(R.."trees.png")
  local function put(it) local n,x,y=it[1],it[2],it[3]
    if T[n] then local t=T[n]; local function rc(r) return Image(tr,Rectangle(r[1],r[2],r[3],r[4])) end
      base:drawImage(rc(t[2]),Point(x-t[4],y-t[5])) base:drawImage(rc(t[1]),Point(x-t[6],y-t[3]-t[7]))
    else local i=im(n:find("/") and n or ("out/"..n..".png")); base:drawImage(i,Point(x-i.width//2,y-i.height+3)) end end
  local after={} for _,it in ipairs(items) do if it[3]<=person[2] then put(it) else after[#after+1]=it end end
  local function big(i) local c=i:clone() c:resize(i.width*3,i.height*3) return c end
  local full=big(base) local s=Image(im(R.."survivors-26.png"),Rectangle(table.unpack(person[3]))) local s2=s:clone() s2:resize(s.width*2,s.height*2)
  full:drawImage(s2,Point(person[1]*3-s.width,person[2]*3-s2.height))
  base=Image(W,H,ColorMode.RGB) for _,it in ipairs(after) do put(it) end
  full:drawImage(big(base),Point(0,0))
  local sp=Sprite(W*3,H*3,ColorMode.RGB) sp.cels[1].image=full sp:saveCopyAs(out) sp:close()
end
local P={12,12,18,29}
local r=R
scene("scene_old_forest.png","4c6640",{{150,120,14,"456039"},{260,110,10,"456039"},{330,190,13,"456039"},{120,250,12,"456039"},{400,260,15,"456039"},{230,270,10,"456039"}},{
 {"kapok",72,112},{"fig",190,92},{"kapok",352,86},{"fig",455,104},{"young",18,232},{"almond",478,262},
 {"stump_large",140,152},{"fern_large",242,134},{"fern_small",82,186},{"ear_large",318,168},{"ear_small",170,208},{"stump_small",392,196},{"fern_small",382,142},{"stump_large",300,254},{"fern_large",92,262},{"ear_small",418,262},
 {"branch_leaves",212,232},{"branch_leaves_picked",356,232},{r.."fallen_log_1.png",288,122},{r.."leaf_litter_1.png",250,198},{r.."fern_1.png",128,226},{r.."grass_low_3.png",330,206},{r.."ground_leaf_1.png",202,160},{r.."big_leaf_1.png",44,150},{r.."leaf_litter_2.png",180,266}},{252,176,P})
scene("scene_pines.png","5c7456",{{150,120,14,"556d50"},{260,110,10,"556d50"},{330,200,13,"556d50"},{120,250,12,"556d50"},{420,250,15,"556d50"}},{
 {"pine",66,110},{"ipine",152,86},{"pine",345,96},{"ipine",420,128},{"ipine",32,226},{"pine",468,222},
 {"snapped_large",190,142},{"palm_large",262,128},{"seedling_large",104,168},{"seedling_small",318,152},{"snapped_small",380,184},{"palm_small",160,226},{"seedling_large",334,262},{"palm_small",412,250},{"seedling_small",90,264},
 {"branch_pine",222,218},{"branch_pine_picked",296,212},{r.."leaf_litter_1.png",142,190},{r.."leaf_litter_2.png",262,254},{r.."grass_low_3.png",206,262},{r.."fern_2.png",340,208}},{252,176,P})
-- labelled line-ups
local function lineup(out,ground,list,h)
  local w=8 for _,n in ipairs(list) do w=w+im("out/"..n..".png").width+8 end
  local b=Image(w,h,ColorMode.RGB) b:clear(col(ground)) local x=8 for _,n in ipairs(list) do local i=im("out/"..n..".png") b:drawImage(i,Point(x,h-4-i.height)) x=x+i.width+8 end
  b:resize(w*4,h*4) local sp=Sprite(w*4,h*4,ColorMode.RGB) sp.cels[1].image=b sp:saveCopyAs(out) sp:close() end
lineup("lineup_old_forest.png","4c6640",{"stump_large","stump_small","fern_large","fern_small","ear_large","ear_small"},60)
lineup("lineup_pines.png","5c7456",{"snapped_large","snapped_small","seedling_large","seedling_small","palm_large","palm_small"},64)
lineup("lineup_branches.png","547048",{"branch_leaves","branch_leaves_picked","branch_pine","branch_pine_picked"},38)
