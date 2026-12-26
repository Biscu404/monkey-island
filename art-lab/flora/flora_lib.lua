-- Shared drawing helpers for the flora drafts (batch scripts dofile this).
-- A canvas holds tone ramps per pixel, so light and shade are one step up or down.
local L = {}
local function hex(h, a)
  return app.pixelColor.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), a or 255)
end
L.hex = hex
function L.ramp(s) local t = {} for h in s:gmatch("%x+") do t[#t+1] = h end return t end
L.SHADOW = hex("0a140c", 60)

function L.new(w, h) return {w=w, h=h, px={}} end
function L.set(c, x, y, ramp, lv)
  x, y = math.floor(x+0.5), math.floor(y+0.5)
  if x<0 or y<0 or x>=c.w or y>=c.h then return end
  lv = math.max(1, math.min(#ramp, lv))
  c.px[y*c.w+x] = {r=ramp, l=lv}
end
function L.get(c, x, y)
  if x<0 or y<0 or x>=c.w or y>=c.h then return nil end
  return c.px[y*c.w+x]
end
function L.line(c, x0, y0, x1, y1, ramp, lv)
  local n = math.max(1, math.ceil(math.max(math.abs(x1-x0), math.abs(y1-y0))))
  for i=0,n do L.set(c, x0+(x1-x0)*i/n, y0+(y1-y0)*i/n, ramp, lv) end
end
-- the edge is the plant's own darker tone, on the sides away from the light
function L.shade(c, keep)
  local add = {}
  for k,p in pairs(c.px) do
    local x, y = k % c.w, k // c.w
    local below, right = L.get(c,x,y+1), L.get(c,x+1,y)
    local above, left = L.get(c,x,y-1), L.get(c,x-1,y)
    local d = 0
    if not below then d = -1 elseif not right and (x+y)%2==0 then d = -1 end
    if d==0 and not above and not left then d = 1 end
    add[k] = d
  end
  for k,d in pairs(add) do local p=c.px[k]; c.px[k] = {r=p.r, l=math.max(1, math.min(#p.r - (keep or 0), p.l+d))} end
end
-- ASCII picture: map char -> {ramp, level}
function L.ascii(rows, map)
  local w = 0 for _,r in ipairs(rows) do w = math.max(w, #r) end
  local c = L.new(w, #rows)
  for y,r in ipairs(rows) do for x=1,#r do
    local m = map[r:sub(x,x)]
    if m then L.set(c, x-1, y-1, m[1], m[2]) end
  end end
  return c
end
-- contact shadow 1 to 2 px under the foot, then save .png and .aseprite
function L.save(c, dir, name, opt)
  opt = opt or {}
  local img = Image(c.w, c.h, ColorMode.RGB)
  if not opt.noshadow then
    local lo, hi = c.w, -1
    for x=0,c.w-1 do for y=c.h-3,c.h-1 do if L.get(c,x,y) then lo=math.min(lo,x); hi=math.max(hi,x) end end end
    if hi >= 0 then
      for x=math.max(0,lo-2), math.min(c.w-1,hi+2) do
        img:drawPixel(x, c.h-1, L.SHADOW)
        if x>lo and x<hi then img:drawPixel(x, c.h-2, L.SHADOW) end
      end
    end
  end
  for k,p in pairs(c.px) do img:drawPixel(k % c.w, k // c.w, hex(p.r[p.l])) end
  local s = Sprite(c.w, c.h, ColorMode.RGB)
  s.cels[1].image = img
  s:saveCopyAs(dir .. "\\" .. name .. ".aseprite")
  s:saveCopyAs(dir .. "\\" .. name .. ".png")
  s:close()
end
return L
