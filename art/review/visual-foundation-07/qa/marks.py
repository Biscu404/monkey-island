from pathlib import Path
src=Path('sources/studio.lua').read_text()
control=Path('sources/VF06/studio.lua').read_text()
def code(s):
 return s[s.index('local function pose'):s.index('local function flat')].replace('local function joint(x,y,near)','local function joint(x,y,near)\n  mark(x,y)').replace('  guides:drawPixel(24+wx','  mark(wx,wy) mark(hx,hy)\n  guides:drawPixel(24+wx')
base=src[:src.index('local function pose')]+"""
local points
local function mark(x,y)
 table.insert(points,x) table.insert(points,y)
end
"""
Path('qa/marks.lua').write_text(base+code(control).replace('function pose','function old')+code(src)+"""
local dest=io.open("qa/marks.json","w")
dest:write("{")
for mode,key in ipairs({"A","B","restore","upright","direct"}) do
 for _,fx in ipairs({true,false}) do
  if mode~=1 or not fx then dest:write(",") end
  dest:write('"',key,fx and "" or "q",'":[')
  local total=0
  local function add(d,k,f,count)
   points={}
   local fn=mode==1 and old or pose
   fn(false,d,k,f,count,fx,0,false,mode==5,mode==3 and 1 or mode==4 and 2 or 0)
   assert(#points==(mode==1 and 16 or 24))
   if total>0 then dest:write(",") end
   dest:write("[",table.concat(points,","),"]")
   total=total+1
  end
  for d=0,17 do
   for j,count in ipairs({8,8,12,16,8,12,16}) do
    for f=0,count-1 do add(d,j==1 and 0 or j<=4 and 1 or 2,f,count) end
   end
  end
  for i=0,21 do add(i<16 and i or i<19 and 14 or 12,0,0,8) end
  assert(total==1462)
  dest:write("]")
  print(key,fx,total)
 end
end
dest:write("}") dest:close()
""")

