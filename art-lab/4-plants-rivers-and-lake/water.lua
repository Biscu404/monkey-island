-- lake_1..6 (3 frames) and river_1..6 (4 frames), 320x180. The lake repeats up/down (period 180).
dofile("D:/Monkey Island/art-lab/4-plants-rivers-and-lake/lib.lua")
local W, H = 320, 180
local GRASS = C"667f3e"
local GTUFT = R"4a6432 5a7338 75904a 87a052"
local function chk(x, y) return (x + y) % 2 == 0 end

-- zone colours from the bank outwards: mud dark, mud, edge line, shallow, shallow2, middle, deeper, deep, deepest, glint
local LAKES = {
 {mud="453120",wet="735738",edge="a8ccc8",z={"8a9a78","64a79f","4f918d","3f8088","34707c","2a6070"},soft="2f6a76",glint="c4e0d4",feat="stones",show="9a8d6c"},
 {mud="2e1f16",wet="453120",edge="6a8a7a",z={"4a5a40","35584e","264a4c","1c3c46","143040","10222e"},soft="0d1c26",glint="8bc3b0",feat="mirror",show="5d3f29"},
 {mud="2e1f16",wet="5d3f29",edge="b0b47c",z={"8a623c","7a6a3c","5c6c44","46705a","386456","2c544e"},soft="264a46",glint="a8c49a",feat="green",show="453120"},
 {mud="453120",wet="735738",edge="dbe6cc",z={"c7ae7c","a8a880","74a494","4a8a8a","3a7480","2e6474"},soft="356c78",glint="c4e0d4",feat="bays",show="ae9468"},
 {mud="3a342c",wet="5f574a",edge="b8d4cc",z={"7c8a7c","5e9290","447e86","346a78","2a586a","22485c"},soft="274f62",glint="b8dcd2",feat="rocks",show="68665c"},
 {mud="5f5446",wet="7a7060",edge="d4e4dc",z={"a0b0a0","92b4ac","86aaa8","7ca0a2","72969c","6a8c96"},soft="66888f",glint="dce8e2",feat="mist",show="8a8676"},
}

local function shoreX(y, o)
  local p = math.floor(H/45)
  local x = 232 + (noise(0, y, 45, 11 + (o.i or 0)*7, nil, p) - 0.5) * 34 + (noise(0, y, 12, 12 + (o.i or 0)*7, nil, 15) - 0.5) * 9
  if o.feat == "bays" then x = x + math.sin(y / H * math.pi * 4) * 24 end
  if o.feat == "rocks" then x = x + (noise(0, y, 9, 13, nil, 20) - 0.5) * 8 end
  return x
end

local function rock(im, cx, cy, rx, ry, seed, wetline)
  for y = math.floor(cy-ry-1), math.ceil(cy+ry+1) do for x = math.floor(cx-rx-1), math.ceil(cx+rx+1) do
    local e = ((x-cx)/rx)^2 + ((y-cy)/ry)^2 + (noise(x, y, 4, seed) - 0.5) * 0.7
    if e < 1 then
      local l = -(y-cy)/ry*1.3 - (x-cx)/rx*0.6
      local t = 3.4 + l * 1.5
      if y > cy + ry*0.35 then t = 2.2 - (x-cx)/rx end
      if noise(x, y, 3, seed+1) > 0.72 then t = t - 1 end
      put(im, x, y, tone(STONE, t))
    end
  end end
  if wetline then for x = math.floor(cx-rx), math.ceil(cx+rx) do
      local y = math.floor(cy + ry * math.sqrt(math.max(0, 1 - ((x-cx)/rx)^2)))
      if hash(x, y, seed) < 0.7 then put(im, x, y+1, wetline) end
  end end
end

local function grass(im, inGrass)
  for i = 1, 300 do
    local x, y = math.floor(hash(i,1,77)*W), math.floor(hash(i,2,77)*H)
    if inGrass(x, y) then
      local m = hash(i,3,77) < 0.6 and {"a..a", ".aa."} or {".b.", "b.b"}
      stamp(im, x, y, m, {a = GTUFT[1], b = GTUFT[3]})
    end
  end
end

local function lake(i)
  local o = LAKES[i]
  o.i = i
  local frames = {}
  local z = R(table.concat(o.z, " "))
  local mud, wet, edge, soft, glint, show = C(o.mud), C(o.wet), C(o.edge), C(o.soft), C(o.glint), C(o.show)
  for f = 0, 2 do
    local im = new(W, H)
    for y = 0, H-1 do
      local sx = shoreX(y, o)
      local mw = 5 + noise(0, y, 18, 21, nil, 10) * 8
      if o.feat == "bays" then mw = 3 + math.max(0, math.sin(y/H*math.pi*4)) * 22 end
      for x = 0, W-1 do
        local d = sx - x
        local c
        if d < -mw - 4 then c = GRASS
        elseif d < -mw then c = (noise(x, y, 3, 22, nil, 60) > 0.5) and GRASS or (chk(x,y) and C"56682f" or C"4a5a2c")
        elseif d < -3 then
          c = (noise(x, y, 5, 23, nil, 36) > 0.56) and mud or wet
          if o.feat == "bays" and mw > 9 then
            c = noise(x,y,4,24,nil,45) > 0.6 and C"ae9468" or C"c7ae7c" end
        elseif d < 0 then c = (d < -1.5 and chk(x,y)) and wet or mud
        elseif d < 1.6 then
          c = (noise(x, y + f*3, 6, 25, nil, 30) > 0.34) and edge or z[1]
        else
          local dd = d + (noise(x, y, 14, 26, nil, nil) - 0.5) * 16
          if y < 14 then local t = y/14 dd = dd*t + (d + (noise(x, y+H, 14, 26) - 0.5)*16)*(1-t) end
          local lim = {10, 24, 52, 86, 130}
          local k = 1
          while k <= 5 and dd > lim[k] do k = k + 1 end
          c = z[k]
          if k > 1 and dd - lim[k-1] < 4.5 and chk(x,y) then c = z[k-1] end
          -- mud or sand showing through the shallows
          if k <= 2 and noise(x, y, 6, 27, nil, 30) > (k == 1 and 0.58 or 0.7) and (k == 1 or chk(x,y)) then c = show end
          -- soft shapes in the deep
          if k >= 4 then local n = noise(x*0.6 + f*0.7, y, 11, 28 + i*3, nil, 16) + (noise(x, y, 4, 90+i, nil, 45) - 0.5)*0.12
            if n > 0.67 then c = soft elseif n > 0.62 and chk(x,y) then c = soft end end
        end
        put(im, x, y, c)
      end
    end
    local function inWater(x, y, a, b) local d = shoreX(y % H, o) - x return d > a and d < (b or 999) end
    -- surface glints: short lines that breathe over three frames
    local count = ({36, 26, 22, 34, 30, 12})[i]
    for g = 1, count do
      local x, y = math.floor(hash(g,4,i)*W), math.floor(hash(g,5,i)*H)
      local ph = (g + f) % 3
      local len = math.floor(2 + hash(g,6,i)*7) - (ph == 2 and 2 or 0)
      if inWater(x + len, y, 14) then
        for k = 0, len do put(im, x + k + ph, y, (k > 1 and k < len-1) and glint or C(o.z[3])) end
      end
    end
    if o.feat == "stones" then
      for g = 1, 90 do local y = math.floor(hash(g,7,3)*H) local x = math.floor(shoreX(y,o) - 4 - hash(g,8,3)^1.6*44)
        local s = hash(g,9,3) < 0.3
        stamp(im, x, y, s and {".aaa.", "aabbb", ".ccc."} or {"ab", "cc"},
          {a = C(x > shoreX(y,o)-18 and "b0b8a0" or "7ea69c"), b = C(x > shoreX(y,o)-18 and "8a9880" or "5f8c8c"), c = C"3f6a6c"})
      end
    elseif o.feat == "mirror" then
      for g = 1, 30 do local x, y = math.floor(20 + hash(g,10,4)*150), math.floor(hash(g,11,4)*H)
        if inWater(x+6, y, 45) then local len = 3 + math.floor(hash(g,12,4)*14)
          for k = 0, len do if (k + g) % 7 ~= 0 then put(im, x+k+(f==1 and 1 or 0), y, k > len*0.3 and k < len*0.7 and C"a8ccc8" or C"45697a") end end
          if g % 4 == 0 then for k = 3, len-2 do put(im, x+k, y+2, C"35586a") end end
        end end
    elseif o.feat == "green" then
      for y = 0, H-1 do for x = 120, W-1 do
        local d = shoreX(y,o) - x
        if d > 1 and d < 62 then
          local n = noise(x, y, 9, 31, nil, 20) - d/150
          if n > 0.45 and hash(x, y, 32) < (n - 0.4)*2.4 then
            put(im, x, y, hash(x,y,33) < 0.3 and C"a3bd6e" or (hash(x,y,34) < 0.5 and C"709552" or C"4a7f32")) end
        end
      end end
    elseif o.feat == "rocks" then
      for _, s in ipairs({{0,28,6,5},{14,31,8,6},{33,34,9,7},{52,37,7,5},{2,112,9,7},{22,108,6,5},{38,104,8,6},{-4,150,11,8},{-2,70,7,5},{6,170,6,4}}) do
        local y = s[2] local x = shoreX(y,o) - s[1]
        rock(im, x, y, s[3], s[4], math.floor(s[1]+s[2]), C(f == 1 and "64a79f" or "b8d4cc"))
      end
    elseif o.feat == "mist" then
      for y = 0, H-1 do for x = 0, W-1 do
        local d = shoreX(y,o) - x
        local n = noise(x*0.16 + f*0.8, y, 6, 35, nil, 30) + (hash(x//3, y, 36) - 0.5)*0.08
        if d > 6 and n > 0.66 and (chk(x,y) or (n > 0.78 and y % 2 == 0)) then put(im, x, y, C(n > 0.76 and "b4cac4" or "9cb8b4")) end
      end end
    elseif o.feat == "bays" then
      for g = 1, 60 do local y = math.floor(hash(g,13,5)*H) local x = math.floor(shoreX(y,o) + 4 + hash(g,14,5)*16)
        if math.sin(y/H*math.pi*4) > 0.2 then put(im, x, y, C(g%3==0 and "f4eeda" or "9a8d6c")) put(im, x+1, y+1, C"9a8d6c") end end
    end
    -- bank plants and pebbles
    grass(im, function(x, y) return x > shoreX(y,o) + 16 end)
    for g = 1, 26 do local y = math.floor(hash(g,15,i)*H) local x = math.floor(shoreX(y,o) + hash(g,16,i)*9)
      if o.feat == "rocks" and g % 3 == 0 then rock(im, x+4, y, 4 + g%3, 3, g)
      else stamp(im, x, y, g%2==0 and {".a", "bb"} or {"a"}, {a = C"9a8d6c", b = C"5f574a"}) end end
    frames[#frames+1] = {im}
  end
  save("lake_" .. i, frames, {"water and bank"})
end

local RIVERS = {
 {w=30, z={"9ab89c","6aa89c","4a8e90","3a7a84"}, flow="dbf0e6", flow2="8bc3b0", bank="b48854", mud="735738", feat="pebbles"},
 {w=34, z={"35584e","264a4c","1c3c46","143040"}, flow="6a9a94", flow2="35606a", bank="453120", mud="2e1f16", feat="roots"},
 {w=30, z={"8bc3b0","54989c","38768a","2a607a"}, flow="edf7ed", flow2="a8ccc8", bank="68665c", mud="46453e", feat="fast"},
 {w=54, z={"c7ae7c","8aac94","5a9690","45828a"}, flow="dbf0e6", flow2="8bc3b0", bank="cebd92", mud="9a8d6c", feat="braid"},
 {w=32, z={"8a7c4c","66683c","4c5a38","3a4c34"}, flow="b0b47c", flow2="7a8450", bank="5d3f29", mud="453120", feat="jungle"},
 {w=24, z={"7aacaa","4a8490","346478","244c64"}, flow="dbf0e6", flow2="7aacaa", bank="7c796c", mud="46453e", feat="steps"},
}
local function river(i)
  local o = RIVERS[i]
  local frames = {}
  local z = R(table.concat(o.z, " "))
  local amp = ({30, 36, 24, 20, 40, 28})[i]
  local function cl(x) return 92 + math.sin(x / W * math.pi * 1.6 + 0.3 + i*0.9) * amp end
  local function half(x, side) local h = o.w + (noise(x, side*40, 22, 40+i) - 0.5) * 14 + (noise(x, side*9, 6, 41+i) - 0.5) * 4
    if i == 6 then h = o.w + math.floor(noise(x, side*40, 24, 46) * 5) * 3 - 7 + math.floor(noise(x, side*9, 5, 47)*3) end return h end
  local ford = 205
  local stones = {}
  local nst = ({5, 0, 14, 4, 2, 6})[i]
  for s = 1, nst do local x = 20 + (s - 0.6) * (280 / math.max(1,nst)) + (hash(s,1,i)-0.5)*14
    stones[s] = {x = x, y = cl(x) + (hash(s,2,i)-0.5) * o.w * 1.3, rx = 3 + hash(s,3,i)*5, ry = 2.5 + hash(s,4,i)*3} end
  local bars = {{70,-14,30,8},{150,12,36,10},{250,-10,28,9},{115,26,18,5}}
  for f = 0, 3 do
    local im = new(W, H)
    for x = 0, W-1 do
      local c0, hu, hd = cl(x), half(x, 1), half(x, 2)
      for y = 0, H-1 do
        local t = y - c0
        local d = t < 0 and (hu + t) or (hd - t) -- pixels inside the water from the nearer bank
        local c
        local under = (i == 2 or i == 5) and t > 0 and 5 or 0
        if d < -10 then c = GRASS
        elseif d < -6 then c = chk(x,y) and GRASS or C"56682f"
        elseif d < 0 then c = noise(x, y, 4, 50) > 0.55 and C(o.mud) or C(o.bank)
          if (i == 2) and d > -4 then c = C"2e1f16" end
        elseif d < 1.4 then c = t < 0 and C(o.mud) or C(o.flow2)
        else
          local dd = d - under + (noise(x, y, 9, 51) - 0.5) * 6
          local k = 1
          while k < 4 and dd > ({6, 13, 22})[k] do k = k + 1 end
          c = z[k]
          if k > 1 and dd - ({6,13,22})[k-1] < 3 and chk(x,y) then c = z[k-1] end
          if t < 0 and d < 5 and i ~= 4 then c = (d < 3 or chk(x,y)) and C(o.z[4]) or c end -- shade under the far bank
          local fd = math.abs(x - ford + t*0.35 + (noise(x, y, 8, 54) - 0.5)*14)
          if fd < 17 then
            local p = noise(x, y, 3, 52)
            local pale = i == 2 and {"5e7a60","4a6656","8a8676"} or (i == 5 and {"a29a64","8a8450","c7ae7c"} or {"a8bc98","8aaa94","d9c48f"})
            if fd < 12 or chk(x,y) then c = C(p > 0.62 and pale[3] or (p > 0.4 and pale[1] or pale[2])) end
          end
          if o.feat == "pebbles" and k <= 2 and noise(x, y, 4, 53) > 0.66 then c = C(noise(x,y-2,4,53) > 0.66 and "5c7a70" or "8aa48c") end
        end
        put(im, x, y, c)
      end
    end
    -- flow lines that follow the bend; period 24 so four frames loop, bright end downstream (to the right)
    local lanes = math.floor(o.w * 2 / 5)
    local speed = ({1, 0.55, 1.3, 1, 0.8, 1.2})[i]
    for lane = 0, lanes-1 do
      for x = 0, W-1 do
        local q = x - f*6 + math.floor(hash(lane,1,60+i)*24)
        local cell, u = math.floor(q/24), q % 24
        local len = math.floor((6 + hash(cell % 13, lane, 61)*12) * speed)
        if hash(cell % 13, lane, 62) < (i == 2 and 0.3 or 0.55) and u < len then
          local yy = cl(x) - o.w + 4 + lane*5 + math.floor(noise(x, lane, 11, 63)*2)
          local t = yy - cl(x)
          local inside = (t < 0 and half(x,1)+t or half(x,2)-t)
          if inside > 4 then put(im, x, yy, C((u > len-5) and o.flow or o.flow2)) end
        end
      end
    end
    if o.feat == "braid" then
      for b, s in ipairs(bars) do
        for x = s[1]-s[3]-3, s[1]+s[3]+3 do for y = math.floor(cl(x)+s[2]-s[4]-6), math.floor(cl(x)+s[2]+s[4]+6) do
          local e = ((x-s[1])/s[3])^2 + ((y-cl(x)-s[2])/s[4])^2 + (noise(x,y,5,70+b)-0.5)*0.5
          if e < 1 then put(im, x, y, C(e < 0.35 and noise(x,y,3,71) > 0.5 and "d9c48f" or (e < 0.75 and "cebd92" or "ae9468")))
          elseif e < 1.35 then put(im, x, y, C(chk(x,y) and "a8bc98" or (e < 1.15 and "c7ae7c" or "8aac94"))) end
        end end
      end
    end
    for si, s in ipairs(stones) do
      -- white break on the upstream face, wake trailing downstream
      for k = 1, math.floor(s.rx*3) do
        local spread = s.ry*0.5 + k*0.25
        for _, side in ipairs({-1, 1}) do
          if (k + f*2 + si) % 7 < 4 then put(im, s.x + s.rx*0.5 + k, s.y + side*spread + 1, C(k < s.rx*1.5 and o.flow or o.flow2)) end
        end
      end
      for a = 100, 260, 9 do local rad = math.rad(a)
        local ex, ey = s.x + math.cos(rad)*(s.rx+1.5), s.y + math.sin(rad)*(s.ry+1.5)
        if hash(a, f, si) < (i == 3 and 0.85 or 0.5) then put(im, ex, ey, C"edf7ed") if i == 3 then put(im, ex-1, ey, C(o.flow2)) end end end
      rock(im, s.x, s.y, s.rx, s.ry, si*7+i, C(o.flow2))
    end
    if o.feat == "roots" then
      for g = 1, 16 do local x = 8 + (g-1)*20 + math.floor(hash(g,1,8)*10)
        local y = cl(x) - half(x,1) - 3
        local len = 8 + math.floor(hash(g,2,8)*13)
        for k = 0, len do local px = x + math.floor(math.sin(k*0.35+g)*2.5) + k*(g%3-1)*0.3
          put(im, px, y+k, C(k < len-4 and "8a623c" or "45503c")) put(im, px+1, y+k, C(k < len-4 and "453120" or "1c3c46")) end
      end
      for x = 0, W-1 do local y = math.floor(cl(x) - half(x,1)) - 4
        put(im, x, y, C"526a3e") if hash(x,0,9) < 0.6 then put(im, x, y+1, C"3c5634") end put(im,x,y-1,C"6c7e4a") end
    elseif o.feat == "jungle" then
      for g = 1, 22 do local x = (math.floor(hash(g,1,12)*W) + f*6*(g%3==0 and 0 or 1)) % W
        local y = cl(x) + (hash(g,2,12)-0.5)*o.w*1.6
        local key = {a = tone(GROUND, 3 + g%3), b = tone(GROUND, 2)}
        if g % 5 == 0 then key = {a = C"b48854", b = C"5d3f29"} end
        stamp(im, x, y, g%2==0 and {".aa.", "aaab", ".bb."} or {"aa.", ".ab"}, key) end
      for g = 1, 46 do local x = math.floor(hash(g,3,12)*W) local side = g%2+1
        clump(im, x, cl(x) + (side == 1 and -half(x,1)-6 or half(x,2)+8), 7, 4, OLIVE, 200+g, {mid = 3.2}) end
    elseif o.feat == "steps" then
      for x = 0, W-1 do
        for side = 1, 2 do
          local h = half(x, side)
          local edge = cl(x) + (side == 1 and -h or h)
          local tall = side == 1 and 9 or 5
          for k = 0, tall do local y = edge - (side == 1 and k or -k)
            local v = side == 1 and (2 + k*0.35) or (5 - k*0.6)
            if noise(x, y, 4, 80) > 0.62 then v = v - 1 end
            if (x + math.floor(noise(x,side,7,81)*20)) % 17 == 0 then v = 1.5 end
            put(im, x, y, tone(STONE, v)) end
        end
      end
      for _, sx in ipairs({62, 140, 270}) do
        for y = math.floor(cl(sx) - half(sx,1))+2, math.floor(cl(sx) + half(sx,2))-2 do
          local x = sx + math.floor(noise(0, y, 6, 82+sx)*7)
          put(im, x-2, y, C"a8ccc8") put(im, x-1, y, C"dbf0e6")
          put(im, x, y, C"45697a") put(im, x+1, y, C"224860")
          for k = 2, 8 do if hash(y, k+f*3, sx) < 0.55 - k*0.05 then put(im, x+k, y, C(k < 5 and "edf7ed" or "a8ccc8")) end end
        end
      end
    elseif o.feat == "pebbles" or o.feat == "fast" then
      for g = 1, 40 do local x = math.floor(hash(g,3,i)*W) local side = g%2+1
        local y = cl(x) + (side == 1 and -half(x,1)-3 or half(x,2)+2)
        rock(im, x, y, 2 + g%3, 2, g+i) end
    end
    grass(im, function(x, y) local t = y - cl(x) return (t < 0 and -t - half(x,1) or t - half(x,2)) > 14 end)
    frames[#frames+1] = {im}
  end
  save("river_" .. i, frames, {"water and bank"})
end

for i = 1, 6 do lake(i) river(i) end
print("water done")
