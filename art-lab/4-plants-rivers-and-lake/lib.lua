-- Shared pixel helpers for batch 4 (plants, rivers, lake). Run scripts with: aseprite -b --script <file>.lua
OUT = "D:/Monkey Island/art-lab/4-plants-rivers-and-lake/"
local pc = app.pixelColor
local cache = {}
function C(h) local c = cache[h]
  if not c then c = pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) cache[h] = c end
  return c end
function R(s) local r = {} for h in s:gmatch("%x%x%x%x%x%x") do r[#r+1] = C(h) end return r end

-- ramps, dark to light
OLIVE  = R"203426 2a4232 3c5634 526a3e 6c7e4a 8c9a58"
BLUEG  = R"121f1f 1f4542 2a574e 37685a 487a66 5c8c72"
GROUND = R"1f4228 2f5f2c 4a7f32 709552 8aab60 a3bd6e"
SAGE   = R"2f4238 4a5f4c 66785c 83906c a0a882 bcc09a"
DRY    = R"453120 5d3f29 8a623c b48854 cebd92 e6cc90"
GOLD   = R"453120 6a5a34 8a7c40 b09a4c cfb660 e6cc90"
BARK   = R"2e1f16 453120 5d3f29 8a623c b48854"
STONE  = R"292824 46453e 68665c 7c796c 8a8676 a4a090"
REDLF  = R"3a2028 5e2a2a 6a5a34 709552 8aab60 a3bd6e"
RED    = R"3a2028 5e2a2a 873a30 a95238 d26f50"
VIOLET = R"24162e 3e2450 5a3670 7a4e92 a27cb8"
ORANGE = R"5c2f22 803f22 a2592a c45a2a e87828 ffd56c"
CREAM  = R"75736f a29c8c c9c0a6 f4eeda"
PINK   = R"5e2a2a a95238 d26f50 e8a090 f4eeda"
YELLOW = R"803f22 c45a2a eb9638 ffd56c f4eeda"
INK = C"1e181e"

function hash(x, y, s)
  local n = (x * 374761393 + y * 668265263 + (s or 0) * 1274126177) & 0x7fffffff
  n = ((n ~ (n >> 13)) * 1103515245) & 0x7fffffff
  return ((n >> 7) % 10007) / 10007
end
function noise(x, y, size, s, wx, wy) -- value noise; wx,wy = wrap period in cells
  x, y = x / size, y / size
  local ix, iy = math.floor(x), math.floor(y)
  local fx, fy = x - ix, y - iy
  fx, fy = fx*fx*(3-2*fx), fy*fy*(3-2*fy)
  local function h(a, b) if wx then a = a % wx end if wy then b = b % wy end return hash(a, b, s) end
  local a = h(ix,iy)*(1-fx) + h(ix+1,iy)*fx
  local b = h(ix,iy+1)*(1-fx) + h(ix+1,iy+1)*fx
  return a*(1-fy) + b*fy
end
function rng(seed) local n = 0 return function(a, b) n = n + 1 local v = hash(n, seed*31+7, seed)
    if a then return a + v * (b - a) end return v end end

function new(w, h) local im = Image(w, h) im:clear() return im end
function put(im, x, y, c) x, y = math.floor(x+0.5), math.floor(y+0.5)
  if c and x >= 0 and y >= 0 and x < im.width and y < im.height then im:drawPixel(x, y, c) end end
function get(im, x, y) if x >= 0 and y >= 0 and x < im.width and y < im.height then return im:getPixel(x, y) end return 0 end
function solid(im, x, y) return pc.rgbaA(get(im, x, y)) > 0 end
local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
function tone(r, i) return r[clamp(math.floor(i+0.5), 1, #r)] end

-- stamp a small hand-drawn map: rows of characters, key gives colour per character
function stamp(im, x, y, rows, key, flip)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local c = key[row:sub(i,i)]
      if c then put(im, x + (flip and (#row - i) or (i - 1)), y + j - 1, c) end
    end
  end
end

-- a pointed leaf from its base: angle in degrees (0 right, 90 up), shaded half/half with a midrib
function leaf(im, x, y, ang, len, wid, r, t, vein, droop, holes)
  local a = math.rad(ang)
  local dx, dy = math.cos(a), -math.sin(a)
  local steps = math.floor(len * 2)
  for s = 0, steps do
    local u = s / steps
    local cx, cy = x + dx*len*u, y + dy*len*u + (droop or 0)*u*u
    local half = wid * 0.5 * math.sin(math.pi * math.min(1, u*0.86 + 0.07)) ^ 0.8
    for k = -math.floor(half*2+0.5), math.floor(half*2+0.5) do
      local o = k/2
      local px, py = cx - dy*o, cy + dx*o
      local upper = (dx*o) < 0 or (math.abs(dx) < 0.25 and -dy*o < 0)
      local v = t + (upper and 1 or -0.3) + (u > 0.65 and 0.5 or 0) - (u < 0.2 and 1 or 0)
      if math.abs(o) >= half - 0.5 and not upper then v = t - 1.4 end
      if vein and math.abs(o) < 0.4 and u > 0.08 and u < 0.85 then v = t + 2 end
      if not (holes and math.abs(o) > 0.8 and math.abs(o) < half-0.4 and hash(math.floor(u*9), k>0 and 1 or 2, holes) < 0.22) then
        put(im, px, py, tone(r, v))
      end
    end
  end
end

-- a curved tapering blade: base, height, sideways reach, bend; tones run dark at the foot to light at the tip
function blade(im, x, y, h, reach, bend, wid, r, t, tipc)
  local steps = math.floor((h + math.abs(reach)) * 1.6) + 2
  local tx, ty
  for s = 0, steps do
    local u = s / steps
    local px = x + reach * u ^ 1.7
    local py = y - h * (u * (1 + bend) - bend * u * u * u)
    local w = math.max(1, math.floor(wid * (1 - u*u) + 0.6))
    local v = t + (u < 0.25 and -1.6 or (u < 0.5 and -0.7 or (u > 0.75 and 0.8 or 0)))
    for k = 0, w - 1 do put(im, px + k, py, tone(r, v + (k == 0 and 0.6 or (k == w-1 and w > 2 and -1 or 0)))) end
    tx, ty = px, py
  end
  if tipc then put(im, tx, ty, tipc) end
  return tx, ty
end

-- leaf clumps built from many small leaves, lit from above-left, dark underside (the look of the new trees)
local LEAF = {
  {".aa.", "aaab", ".bbb"}, {"aa..", "aaab", ".abb", "..b."}, {"..aa", ".aaa", "abb.", "b..."},
  {".a.", "aab", "abb", ".b."}, {"a...", "aaa.", ".aab", "...b"},
}
function clump(im, cx, cy, rx, ry, r, seed, o)
  o = o or {}
  local rnd = rng(seed)
  local n = o.n or math.floor(rx * ry * 0.42) + 6
  local list = {}
  for i = 1, n do
    local a, d = rnd() * math.pi * 2, math.sqrt(rnd()) * (rnd() < 0.12 and 1.18 or 1)
    local x, y = math.cos(a)*d, math.sin(a)*d
    local lit = -y * 0.85 - x * 0.4 + (rnd() - 0.5) * 0.7
    list[#list+1] = {x = cx + x*rx, y = cy + y*ry, lit = lit, v = math.floor(rnd()*#LEAF)+1}
  end
  -- dark body first, so no holes show through the middle
  for y = math.floor(cy-ry*0.7), math.ceil(cy+ry*0.8) do
    for x = math.floor(cx-rx*0.8), math.ceil(cx+rx*0.8) do
      local e = ((x-cx)/(rx*0.8))^2 + ((y-cy)/(ry*0.8))^2
      if e < 1 and not (o.airy) then put(im, x, y, tone(r, (y < cy) and 3 or 2)) end
    end
  end
  table.sort(list, function(a, b) return a.lit < b.lit end)
  local mid = o.mid or 3.4
  for _, l in ipairs(list) do
    local t = mid + l.lit * (o.contrast or 1.7)
    local m = o.shape or LEAF[l.v]
    stamp(im, math.floor(l.x - #m[1]/2 + 0.5), math.floor(l.y - #m/2 + 0.5), m,
      {a = tone(r, t + 0.4), b = tone(r, t - 0.9), c = tone(r, t + 1.3)})
  end
end

-- ink outline for solid things, broken where light hits the top
function outline(im, col, breakTop)
  local add = {}
  for y = 0, im.height-1 do for x = 0, im.width-1 do
    if not solid(im, x, y) then
      local below = solid(im, x, y+1)
      if solid(im, x-1, y) or solid(im, x+1, y) or solid(im, x, y-1) or below then
        if not (breakTop and below and hash(x, y, 5) < 0.75) then add[#add+1] = {x, y} end
      end
    end
  end end
  for _, p in ipairs(add) do put(im, p[1], p[2], col or INK) end
end

function merge(...) local l = {...} local out = new(l[1].width, l[1].height)
  for _, im in ipairs(l) do out:drawImage(im) end return out end

-- frames = { {layer1, layer2, ...}, ... }. Writes name.aseprite, name.png (frame 1), name_f2.png ...
function save(name, frames, layers)
  if type(frames) ~= "table" then frames = {{frames}} end
  local w, h = frames[1][1].width, frames[1][1].height
  local spr = Sprite(w, h)
  local ls = {spr.layers[1]}
  for i = 2, #frames[1] do ls[i] = spr:newLayer() end
  for i = 1, #ls do ls[i].name = layers and layers[i] or ("layer" .. i) end
  for f = 2, #frames do spr:newEmptyFrame() end
  for f = 1, #frames do
    for i = 1, #ls do
      local cel = ls[i]:cel(f)
      if cel then spr:deleteCel(cel) end
      spr:newCel(ls[i], f, frames[f][i], Point(0, 0))
    end
    local flat = merge(table.unpack(frames[f]))
    flat:saveAs(OUT .. name .. (f == 1 and "" or ("_f" .. f)) .. ".png")
  end
  spr:saveAs(OUT .. name .. ".aseprite")
  spr:close()
end
