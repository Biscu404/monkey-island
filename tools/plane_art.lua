-- Crashed plane designs. Run: aseprite -b --script tools/plane_art.lua  (from the repo root)
-- Writes art/wreck/<design>/<piece>.png (and <piece>_smoulder.png), art/sources/wreck/*.aseprite
-- and scripts/plane_layout.gd (where each piece of design A lands). It overwrites those files.
-- Each piece is a small 3D shape seen from the game's angle, lit from the upper left,
-- and saved as its own layer and PNG. 1 art pixel = 2 screen pixels (a survivor is 26 tall).
local OUT = "art/wreck"
app.fs.makeAllDirectories("art/sources/wreck")

local pc = app.pixelColor
local CY, CZ = 0.72, 0.69                        -- camera tilt
local LX, LY, LZ = -0.55, 0.12, 0.82             -- light: upper left, a little in front
local W, H, OX, OY = 380, 280, 190, 150
local SCALE = 1.25                               -- size against the survivor          -- canvas and where ground (0,0) lands

local function ramp(t) local r = {} for i, h in ipairs(t) do r[i] = pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end return r end
local R = {
	cream  = ramp{"4a4a52","75736f","a29c8c","c9c0a6","e6dcbd"},
	red    = ramp{"3a2028","5e2a2a","873a30","a95238","c6724a"},
	mustard= ramp{"40302c","6b4a2c","97702f","bd9439","d9b955"},
	brown  = ramp{"2c2224","473230","654536","85603f","a37e50"},
	alu    = ramp{"363f4a","56626a","7d8a8c","a5b0aa","cbd0c2"},
	teal   = ramp{"15333c","1f4d55","2f6b6a","468a7e","66a892"},
	rust   = ramp{"3c2222","5c2f22","803f22","a2592a","bd7a3a"},
	glass  = ramp{"141c26","1d2c3a","2b4452","45697a","a8ccc8"},
	inside = ramp{"171319","231d22","33292b","4a3a34","6a5444"},
	steel  = ramp{"1c1c22","2e3036","464a4e","666b6c","8c9290"},
	rubber = ramp{"141216","201d21","2e2a2c","403a3a","55504c"},
	soot   = ramp{"141116","211b1e","302628","423432","57463e"},
	leaf   = ramp{"142a22","1f4228","2f5f2c","4a7f32","76a23c"},
	sand   = ramp{"6e5a44","8f7654","ae9468","c7ae7c","d9c48f"},
}
local OUTLINE = pc.rgba(30, 24, 30, 255)

-- ---------------------------------------------------------------- noise
local function hash(x, y, z)
	local n = (x * 374761393 + y * 668265263 + z * 1274126177) & 0x7fffffff
	n = ((n ~ (n >> 13)) * 1103515245) & 0x7fffffff
	return (n % 10007) / 10007
end
local function noise(x, y, z, s)
	x, y, z = x / s, y / s, z / s
	local ix, iy, iz = math.floor(x), math.floor(y), math.floor(z)
	local fx, fy, fz = x - ix, y - iy, z - iz
	local function l(a, b, t) return a + (b - a) * t end
	local function h(a, b, c) return hash(ix + a, iy + b, iz + c) end
	return l(l(l(h(0,0,0), h(1,0,0), fx), l(h(0,1,0), h(1,1,0), fx), fy),
	         l(l(h(0,0,1), h(1,0,1), fx), l(h(0,1,1), h(1,1,1), fx), fy), fz)
end

-- ---------------------------------------------------------------- piece
local function new_piece(name, gx, gy, yaw, lift, roll)
	local a, r = math.rad(yaw), math.rad(roll or 0)
	return { name = name, gx = gx, gy = gy, ca = math.cos(a), sa = math.sin(a), cr = math.cos(r), sr = math.sin(r),
		lift = lift or 0, px = {}, depth = {}, tag = {}, shadow = {} }
end

local function rot(p, x, y, z)   -- roll around the piece's length, then yaw on the ground
	local y2, z2 = y * p.cr - z * p.sr, y * p.sr + z * p.cr
	return x * p.ca - y2 * p.sa, x * p.sa + y2 * p.ca, z2
end

-- one surface sample: local point, local normal, material(front) -> ramp, shade shift, part id
local function plot(p, x, y, z, nx, ny, nz, mat)
	local X, Y, Z = rot(p, x, y, z)
	X, Y, Z = (X + p.gx) * SCALE, (Y + p.gy) * SCALE, (Z + p.lift) * SCALE
	if Z < 0 then return end                                   -- buried in the sand
	local Nx, Ny, Nz = rot(p, nx, ny, nz)
	local front = (Ny * CZ + Nz * CY) > -0.02
	local ix, iy = math.floor(OX + X + 0.5), math.floor(OY + Y * CY - Z * CZ + 0.5)
	local sx, sy = math.floor(OX + X + Z * 0.55 + 0.5), math.floor(OY + (Y + Z * 0.3) * CY + 0.5)
	if sx >= 0 and sx < W and sy >= 0 and sy < H then p.shadow[sy * W + sx] = true end
	if ix < 0 or ix >= W or iy < 0 or iy >= H then return end
	local k, d = iy * W + ix, Y * CZ + Z * CY
	if p.depth[k] and p.depth[k] >= d then return end
	local rmp, shift, part = mat(front, X, Y, Z)
	if not rmp then return end
	if not front then Nx, Ny, Nz = -Nx, -Ny, -Nz end
	local len = math.sqrt(Nx * Nx + Ny * Ny + Nz * Nz)
	local i = (Nx * LX + Ny * LY + Nz * LZ) / (len > 0 and len or 1)
	local lv = 2 + (i > 0.93 and 3 or i > 0.66 and 2 or i > 0.3 and 1 or i > -0.1 and 0 or -1)
	lv = math.max(1, math.min(5, lv + (shift or 0)))
	p.depth[k], p.px[k], p.tag[k] = d, rmp[lv], part or 1
end

-- weathering shared by all painted metal
local function weather(base, shift, part, X, Y, Z, rust_amount)
	local n = noise(X, Y, Z, 9) * 0.75 + noise(X + 40, Y, Z, 3) * 0.25
	local low = math.max(0, 7 - Z) * 0.022
	rust_amount = rust_amount + 0.05
	local streak = noise(X * 3, Y * 3, Z * 0.35, 8) > 0.77 and noise(X, Y, Z, 14) > 0.5
	if streak then return R.rust, 0, part end
	if n + low > 1 - rust_amount then return R.rust, (n + low > 1.06 - rust_amount) and -1 or 0, part end
	if noise(X + 90, Y + 20, Z, 5) > 0.74 then shift = shift - 1 end
	return base, shift, part
end

-- ---------------------------------------------------------------- shapes
local function sgnpow(v, e) return (v < 0 and -1 or 1) * math.abs(v) ^ e end

-- A lofted body along x. st = { {x, ry, rz, zc}, ... }. theta 0 = the near side (+y), 90 = the top.
local function loft(p, st, o)
	local x0, x1 = st[1][1], st[#st][1]
	local e = 2 / (o.boxy or 2)
	local function at(x)
		for i = 1, #st - 1 do
			local a, b = st[i], st[i + 1]
			if x <= b[1] then
				local t = (x - a[1]) / (b[1] - a[1])
				return a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t, a[4] + (b[4] - a[4]) * t
			end
		end
		local l = st[#st]
		return l[2], l[3], l[4]
	end
	local function jag(th, seed)   -- a torn edge: sharp teeth of uneven length
		local s = th / 17
		local i = math.floor(s)
		local f = s - i
		return (hash(i % 21, seed, 3) * (1 - f) + hash((i + 1) % 21, seed, 3) * f - 0.5) * 16
	end
	for th = 0, 359.9, 0.9 do
		local r = math.rad(th)
		local cy, cz = sgnpow(math.cos(r), e), sgnpow(math.sin(r), e)
		local a = x0 + (o.torn0 and jag(th, 5) or 0)
		local b = x1 + (o.torn1 and jag(th, 11) or 0)
		for x = a, b, 0.45 do
			local ry, rz, zc = at(math.max(x0, math.min(x1, x)))
			local edge = (o.torn0 and x - a < 1.3) or (o.torn1 and b - x < 1.3)
			plot(p, x, cy * ry, zc + cz * rz, 0, cy / math.max(ry, 1), cz / math.max(rz, 1), function(front, X, Y, Z)
				if not front then
					local rib = (math.floor(x - x0) % 13) < 2
					return R.inside, rib and 1 or 0, 9
				end
				if edge then return R.alu, 1, 8 end
				return o.paint(x, th, X, Y, Z)
			end)
		end
	end
	for _, cap in ipairs({ {x0, -1, o.cap0}, {x1, 1, o.cap1} }) do
		if cap[3] then
			local ry, rz, zc = at(cap[1])
			for dy = -ry, ry, 0.45 do
				for dz = -rz, rz, 0.45 do
					local d = math.sqrt((dy / ry) ^ 2 + (dz / rz) ^ 2)
					if d <= 1 then plot(p, cap[1], dy, zc + dz, cap[2], 0, 0, function(_, X, Y, Z) return cap[3](d, dy, dz, X, Y, Z) end) end
				end
			end
		end
	end
end

local function inpoly(x, y, poly)
	local inside, j = false, #poly
	for i = 1, #poly do
		local a, b = poly[i], poly[j]
		if (a[2] > y) ~= (b[2] > y) and x < (b[1] - a[1]) * (y - a[2]) / (b[2] - a[2]) + a[1] then inside = not inside end
		j = i
	end
	return inside
end

-- A flat plate. plane "xy" is a wing lying flat (z = z0 + sx*x + sy*y), "xz" a standing fin at y = z0.
local function slab(p, poly, plane, z0, sx, sy, thick, paint)
	local x0, x1, y0, y1 = 1e9, -1e9, 1e9, -1e9
	for _, q in ipairs(poly) do x0, x1, y0, y1 = math.min(x0, q[1]), math.max(x1, q[1]), math.min(y0, q[2]), math.max(y1, q[2]) end
	for u = x0, x1, 0.4 do
		for v = y0, y1, 0.4 do
			if inpoly(u, v, poly) then
				local edge = not (inpoly(u + 1.2, v, poly) and inpoly(u - 1.2, v, poly) and inpoly(u, v + 1.2, poly) and inpoly(u, v - 1.2, poly))
				for t = 0, (edge and thick or 0), 0.4 do
					local x, y, z, nx, ny, nz
					if plane == "xy" then x, y, z, nx, ny, nz = u, v, z0 + sx * u + sy * v + thick - t, -sx, -sy, 1
					else x, y, z, nx, ny, nz = u, z0 + thick / 2 - t, v, 0, 1, 0.12 end
					plot(p, x, y, z, nx, ny, nz, function(_, X, Y, Z)
						local r, s, part = paint(u, v, X, Y, Z)
						if r and t > 0.5 then s = (s or 0) - 1 end
						return r, s, part
					end)
				end
			end
		end
	end
end

local function rod(p, ax, ay, az, bx, by, bz, rad, rmp, part)
	local len = math.sqrt((bx-ax)^2 + (by-ay)^2 + (bz-az)^2)
	for s = 0, 1, 0.35 / len do
		for th = 0, 359, 20 do
			local r = math.rad(th)
			local ny, nz = math.cos(r), math.sin(r)
			plot(p, ax + (bx-ax)*s, ay + (by-ay)*s + ny*rad, az + (bz-az)*s + nz*rad, 0, ny, nz, function() return rmp, 0, part or 5 end)
		end
	end
end

local function wheel(p, cx, cy, cz, r)
	for dx = -r, r, 0.4 do
		for dz = -r, r, 0.4 do
			local d = math.sqrt(dx*dx + dz*dz)
			if d <= r then
				for t = -2.2, 2.2, 0.6 do
					plot(p, cx + dx, cy + t, cz + dz, t > 1.5 and 0 or dx, t > 1.5 and 1 or 0, t > 1.5 and 0.2 or dz, function()
						if d < r * 0.42 then return R.steel, 1, 6 end
						return R.rubber, 0, 7
					end)
				end
			end
		end
	end
end

local function blade(p, ax, ay, az, bx, by, bz)
	local mx, my, mz = ax + (bx-ax)*0.82, ay + (by-ay)*0.82, az + (bz-az)*0.82
	rod(p, ax, ay, az, mx, my, mz, 2.3, R.steel, 5)
	rod(p, mx, my, mz, bx, by, bz, 2.3, R.mustard, 5)
end

-- ---------------------------------------------------------------- finishing
local function grow(p, seed, strands, moss)
	math.randomseed(seed)
	local bottom = {}
	for x = 0, W - 1 do
		for y = H - 1, 0, -1 do
			if p.px[y * W + x] then bottom[#bottom + 1] = { x, y } break end
		end
	end
	if #bottom == 0 then return {} end
	local green = {}
	local function leaf(x, y, lv)
		for _, q in ipairs({ {0,0,0}, {1,0,0}, {0,-1,1}, {-1,0,-1}, {0,1,-1} }) do
			local X, Y = x + q[1], y + q[2]
			if X >= 0 and X < W and Y >= 0 and Y < H then green[Y * W + X] = R.leaf[math.max(1, math.min(5, lv + q[3]))] end
		end
	end
	for s = 1, strands do
		local b = bottom[math.random(#bottom)]
		local x, y = b[1], b[2]
		for step = 1, math.random(10, 30) do
			x = x + math.random(-1, 1)
			y = y - (math.random() < 0.7 and 1 or 0)
			if not p.px[y * W + x] then break end
			green[y * W + x] = R.leaf[2]
			if step % 3 == 0 then leaf(x + math.random(-1, 1), y, math.random(3, 4)) end
		end
		if s <= strands // 2 then for i = 1, 5 do leaf(b[1] + math.random(-4, 4), b[2] - math.random(0, 3), math.random(2, 4)) end end
	end
	for k in pairs(p.px) do                      -- moss on the tops
		local x, y = k % W, k // W
		if not p.px[k - 3 * W] and p.tag[k] ~= 9 and noise(x, y, seed, 6) > 1 - moss then green[k] = R.leaf[noise(x, y, 7, 2) > 0.5 and 4 or 3] end
	end
	for i, b in ipairs(bottom) do                -- tufts and drifted sand along the foot
		if noise(b[1], seed, 0, 7) > 0.62 then
			for h = 0, math.random(1, 4) do green[(b[2] + 1 - h) * W + b[1]] = R.leaf[h > 1 and 4 or 3] end
		elseif noise(b[1], seed, 4, 11) > 0.45 then
			green[b[2] * W + b[1]] = R.sand[4]
			green[(b[2] + 1) * W + b[1]] = R.sand[3]
			if noise(b[1], seed, 9, 5) > 0.55 then green[(b[2] - 1) * W + b[1]] = R.sand[5] end
		end
	end
	return green
end

local function image(p, green)
	local img = Image(W, H, ColorMode.RGB)
	for k, c in pairs(p.px) do
		local x, y = k % W, k // W
		local open = not (p.px[k-1] and p.px[k+1] and p.px[k-W] and p.px[k+W])
		if open then
			c = OUTLINE
		else      -- a darker line where one part stands in front of another
			for _, n in ipairs({ k - 1, k + 1, k - W, k + W }) do
				if p.depth[n] - p.depth[k] > 3.5 then c = OUTLINE break end
			end
		end
		img:drawPixel(x, y, c)
	end
	for k, c in pairs(green) do if k >= 0 and k < W * H then img:drawPixel(k % W, k // W, c) end end
	return img
end

-- the first day: soot blotches and a few embers along the torn insides
local function smoulder(p, img, seed)
	local out = img:clone()
	for k in pairs(p.px) do
		local x, y = k % W, k // W
		local c = out:getPixel(x, y)
		if c ~= OUTLINE then
			if p.tag[k] == 9 or p.tag[k] == 8 then
				if hash(x, y, seed) > 0.9 then out:drawPixel(x, y, pc.rgba(232, 120, 40, 255)) end
			else
				local n = noise(x, y, seed + 3, 9)
				if n > 0.68 then out:drawPixel(x, y, R.soot[n > 0.77 and 3 or 5]) end
			end
		end
	end
	return out
end

local layout = {}

local function save(design, pieces, seed)
	table.sort(pieces, function(a, b) return a.gy < b.gy end)
	local dir = OUT .. "/" .. design
	app.fs.makeAllDirectories(dir)
	local spr = Sprite(W, H, ColorMode.RGB)
	spr.layers[1].name = "shadow"
	local sh = Image(W, H, ColorMode.RGB)
	for _, p in ipairs(pieces) do
		for k in pairs(p.shadow) do sh:drawPixel(k % W, k // W, pc.rgba(20, 24, 34, 70)) end
	end
	spr:newCel(spr.layers[1], 1, sh, Point(0, 0))
	local function put(name, img, gy)
		local b = img:shrinkBounds()
		Image(img, b):saveAs(dir .. "/" .. name .. ".png")
		if design == "A_island_hopper" then
			layout[#layout + 1] = string.format('\t["%s", %d, %d, %d],', name, b.x + b.width // 2 - OX, b.y + b.height - OY, math.floor(gy * SCALE * CY + 0.5))
		end
	end
	put("shadow", sh, 0)
	for i, p in ipairs(pieces) do
		local img = image(p, grow(p, seed + i * 31, p.strands or 7, p.moss or 0.3))
		local layer = spr:newLayer()
		layer.name = p.name
		spr:newCel(layer, 1, img, Point(0, 0))
		put(p.name, img, p.gy)
		local hot = smoulder(p, img, seed + i)
		Image(hot, hot:shrinkBounds()):saveAs(dir .. "/" .. p.name .. "_smoulder.png")
	end
	spr:saveAs("art/sources/wreck/" .. design .. ".aseprite")
	spr:close()
end

-- ---------------------------------------------------------------- paints
local function windows(x, th, from, to, gap, wide, lo, hi, X, Y, Z, smashed)
	if x < from or x > to then return nil end
	local u = (x - from) % gap
	local t = th % 360
	if t > 90 then t = 180 - t end
	if u < wide and t >= lo and t <= hi then
		local i = math.floor((x - from) / gap)
		if hash(i, smashed, 1) < 0.3 then return R.inside, -1, 3 end
		return R.glass, (u < 2 and t > (lo + hi) / 2) and 2 or 0, 3
	end
end

local function seams(x, th, every)
	return ((x % every) < 0.7 or (th % 60) < 2.5) and -1 or 0
end

-- ================================================================ A: island hopper
local function design_a()
	local nose = new_piece("cockpit", -76, 22, -16, -3, 7)
	loft(nose, { {-24,17,17,16}, {0,17,17,16}, {13,14,13,15}, {23,9,8,13}, {28,2,2,12} }, { torn0 = true, paint = function(x, th, X, Y, Z)
		local t = th % 360
		if x > 4 and x < 17 and t > 38 and t < 142 then
			if math.abs(t - 90) < 4 or (x > 10 and x < 11.5) then return R.cream, -1, 1 end
			if noise(X, Y, Z, 4) > 0.66 then return R.inside, -1, 3 end
			return R.glass, (t > 95 and x < 9) and 2 or 0, 3
		end
		local w, s, pt = windows(x, th, -18, -2, 10, 6, 14, 34, X, Y, Z, 2)
		if w then return w, s, pt end
		if t < 8 or t > 352 or (t > 172 and t < 188) then return weather(R.red, 0, 2, X, Y, Z, 0.2) end
		return weather(R.cream, seams(x, th, 12), 1, X, Y, Z, 0.27)
	end })
	nose.strands = 6

	local body = new_piece("body", 6, -12, 14, -4, -5)
	loft(body, { {-38,16,16,15}, {0,18,18,17}, {38,18,18,17} }, { torn0 = true, torn1 = true, paint = function(x, th, X, Y, Z)
		local w, s, pt = windows(x, th, -28, 30, 11, 6, 16, 36, X, Y, Z, 7)
		if w then return w, s, pt end
		local t = th % 360
		if t < 9 or t > 351 or (t > 171 and t < 189) then return weather(R.red, 0, 2, X, Y, Z, 0.2) end
		if x > 8 and x < 22 and t < 6 then return R.inside, 0, 9 end
		return weather(R.cream, seams(x, th, 13), 1, X, Y, Z, 0.3)
	end })
	body.strands = 10

	local tail = new_piece("tail", 82, 24, -38, -2, 14)
	loft(tail, { {-22,13,13,12}, {4,8,8,13}, {24,2,3,16} }, { torn0 = true, paint = function(x, th, X, Y, Z)
		return weather(R.cream, seams(x, th, 11), 1, X, Y, Z, 0.3)
	end })
	slab(tail, { {-2,18}, {20,18}, {30,52}, {18,54} }, "xz", 0, 0, 0, 3, function(u, v, X, Y, Z)
		if v > 36 and v < 45 then return weather(R.cream, 0, 4, X, Y, Z, 0.25) end
		return weather(R.red, 0, 4, X, Y, Z, 0.28)
	end)
	slab(tail, { {0,0}, {16,0}, {20,22}, {10,24} }, "xy", 17, 0, -0.1, 2, function(u, v, X, Y, Z) return weather(R.cream, 0, 5, X, Y, Z, 0.3) end)

	local wing = new_piece("wing", -4, 42, -9, 0, 0)
	slab(wing, { {-12,-12}, {18,-12}, {66,-4}, {68,8}, {24,13}, {4,9}, {-6,15}, {-10,4}, {-16,0} }, "xy", 9, -0.02, 0, 3, function(u, v, X, Y, Z)
		if u > 26 and u < 62 and v > 5.5 and v < 7 then return R.steel, 0, 2 end
		local dot = (u - 32) ^ 2 + (v + 2) ^ 2
		if dot < 36 then return weather(dot < 10 and R.cream or R.red, 0, 2, X, Y, Z, 0.2) end
		if u > 46 and u < 56 then return weather(R.red, 0, 2, X, Y, Z, 0.22) end
		if math.abs(v - 4) < 0.6 or (u % 16) < 0.6 then return weather(R.cream, -1, 1, X, Y, Z, 0.25) end
		if u < -6 and noise(X, Y, Z, 3) > 0.5 then return R.inside, 1, 9 end
		return weather(R.cream, 0, 1, X, Y, Z, 0.3)
	end)
	wing.moss = 0.2

	local eng = new_piece("engine", -92, -32, 24, -2, 16)
	loft(eng, { {-14,7,7,9}, {-6,11,11,10}, {12,11,11,10} }, { paint = function(x, th, X, Y, Z)
		if x > 7 then return weather(R.red, 0, 2, X, Y, Z, 0.2) end
		return weather(R.cream, seams(x, th, 9), 1, X, Y, Z, 0.36)
	end, cap0 = function() return R.soot, 0, 6 end, cap1 = function(d)
		if d > 0.78 then return R.alu, 0, 5 end
		if d < 0.3 then return R.steel, 1, 6 end
		return R.soot, -1, 7
	end })
	blade(eng, 14, 0, 10, 15, -6, 34)
	blade(eng, 14, 0, 10, 20, 23, 3)
	blade(eng, 14, 0, 10, 13, -22, 6)
	rod(eng, 12, 0, 10, 17, 0, 10, 2.5, R.alu, 6)
	eng.strands = 5
	save("A_island_hopper", { nose, body, tail, wing, eng }, 100)
end

-- ================================================================ B: bush plane
local function design_b()
	local cab = new_piece("cockpit", -40, -2, 20, -3, -8)
	loft(cab, { {-30,13,17,17}, {-6,15,20,20}, {8,14,19,19}, {16,12,13,13}, {30,10,10,13} }, { boxy = 4.2, torn0 = true,
		cap1 = function(d, dy, dz, X, Y, Z)
			if d > 0.7 then return weather(R.brown, 0, 2, X, Y, Z, 0.3) end
			if (math.floor(math.atan(dz, dy) * 2.6) % 2) == 0 then return R.steel, 0, 6 end
			return R.soot, 0, 7
		end,
		paint = function(x, th, X, Y, Z)
		local t = th % 360
		if x > 6 and x < 14 and t > 30 and t < 150 then
			if math.abs(t - 90) < 5 then return R.brown, 0, 2 end
			return (noise(X, Y, Z, 4) > 0.68) and R.inside or R.glass, t > 100 and 2 or 0, 3
		end
		local s = t > 90 and 180 - t or t
		if s > 14 and s < 46 and ((x > -5 and x < 5) or (x > -17 and x < -8)) then
			if x < -8 then return R.inside, -1, 3 end
			return R.glass, (x < -1 and s > 30) and 2 or 0, 3
		end
		if t < 11 or t > 349 or (t > 169 and t < 191) then return weather(R.cream, 0, 2, X, Y, Z, 0.22) end
		return weather(R.mustard, seams(x, th, 14), 1, X, Y, Z, 0.25)
	end })
	slab(cab, { {-22,-18}, {-6,-18}, {-6,13}, {-11,18}, {-15,12}, {-22,15} }, "xy", 39, 0.02, 0.05, 3, function(u, v, X, Y, Z)
		if v > 17 then return R.inside, 1, 9 end
		return weather(R.mustard, (u % 9) < 0.7 and -1 or 0, 4, X, Y, Z, 0.26)
	end)
	wheel(cab, 14, 17, 2, 7)
	rod(cab, 14, 14, 3, 8, 11, 10, 1.3, R.steel)
	cab.strands = 8

	local boom = new_piece("body", 38, -30, 40, -2, 10)
	loft(boom, { {-28,12,14,14}, {0,8,10,13}, {30,3,5,14} }, { boxy = 3.6, torn0 = true, paint = function(x, th, X, Y, Z)
		if x > -8 and x < 0 then return weather(R.brown, 0, 2, X, Y, Z, 0.2) end
		return weather(R.mustard, seams(x, th, 10), 1, X, Y, Z, 0.32)
	end })
	slab(boom, { {10,14}, {32,14}, {34,36}, {28,42}, {21,40} }, "xz", 0, 0, 0, 3, function(u, v, X, Y, Z)
		if v > 31 then return weather(R.brown, 0, 2, X, Y, Z, 0.2) end
		return weather(R.mustard, 0, 4, X, Y, Z, 0.28)
	end)
	slab(boom, { {14,-18}, {26,-20}, {30,0}, {26,20}, {14,18}, {20,0} }, "xy", 14, 0, 0, 2, function(u, v, X, Y, Z) return weather(R.mustard, 0, 5, X, Y, Z, 0.35) end)

	local wing = new_piece("wing", 18, 34, -20, 0, 0)
	slab(wing, { {-40,-10}, {-33,-14}, {38,-13}, {46,-6}, {46,6}, {38,12}, {-30,12}, {-36,5}, {-44,1} }, "xy", 7, 0.05, 0, 3, function(u, v, X, Y, Z)
		if v > 6 and v < 7.5 and u > 2 then return R.steel, 0, 2 end
		local dot = (u - 16) ^ 2 + (v + 1) ^ 2
		if dot < 49 then return weather(dot < 14 and R.brown or R.cream, 0, 2, X, Y, Z, 0.22) end
		if u > 30 then return weather(R.brown, (u % 8) < 0.7 and -1 or 0, 2, X, Y, Z, 0.2) end
		if (u % 9) < 0.7 then return weather(R.mustard, -1, 1, X, Y, Z, 0.26) end
		if u > -14 and u < -2 and v > -6 and v < 5 and noise(X, Y, Z, 4) > 0.42 then return R.inside, (v % 4 < 1) and 2 or 0, 9 end
		return weather(R.mustard, 0, 1, X, Y, Z, 0.28)
	end)
	rod(wing, -20, 8, 9, -6, 24, 2, 1.4, R.steel)
	rod(wing, -30, 6, 9, -6, 24, 2, 1.4, R.steel)
	wing.moss = 0.2

	local eng = new_piece("engine", -92, 30, -24, -1, 0)
	loft(eng, { {-9,9,9,10}, {0,12,12,11}, {9,11,11,11} }, { paint = function(x, th, X, Y, Z)
		return weather(x > 4 and R.brown or R.steel, ((th % 30) < 9 and x <= 4) and -1 or 0, 1, X, Y, Z, 0.34)
	end, cap0 = function() return R.soot, 0, 6 end, cap1 = function(d, dy, dz)
		if d > 0.8 then return R.brown, 1, 2 end
		if d < 0.28 then return R.alu, 0, 5 end
		return (math.floor(math.atan(dz, dy) * 2.9) % 2 == 0) and R.steel or R.soot, 0, 7
	end })
	blade(eng, 12, 0, 11, 14, -6, 36)
	blade(eng, 12, 0, 11, 25, 19, 3)
	rod(eng, 9, 0, 11, 15, 0, 11, 2.6, R.alu, 6)
	eng.strands = 4
	save("B_bush_plane", { cab, boom, wing, eng }, 200)
end

-- ================================================================ C: old silver flyer
local function design_c()
	local nose = new_piece("cockpit", -72, 6, 8, -5, -6)
	loft(nose, { {-20,21,21,20}, {2,21,21,20}, {15,18,18,19}, {25,13,13,17}, {31,7,7,16}, {33,1,1,16} }, { torn0 = true, paint = function(x, th, X, Y, Z)
		local t = th % 360
		if x > 8 and x < 19 and t > 25 and t < 155 then
			if (t % 32) < 4 or (x > 13 and x < 14.4) then return R.alu, -1, 1 end
			if noise(X, Y, Z, 4) > 0.67 then return R.inside, -1, 3 end
			return R.glass, (t > 95 and x < 13) and 2 or 0, 3
		end
		local s = t > 90 and 180 - t or t
		if s < 7 and x < 26 then return weather(R.teal, 0, 2, X, Y, Z, 0.18) end
		if x > 27 then return weather(R.teal, 0, 2, X, Y, Z, 0.2) end
		if x > -12 and x < -2 and s > 12 and s < 36 then return R.glass, (x < -8 and s > 26) and 2 or 0, 3 end
		return weather(R.alu, seams(x, th, 10), 1, X, Y, Z, 0.24)
	end })
	nose.strands = 7

	local body = new_piece("body", 10, -22, -10, -6, 8)
	loft(body, { {-36,19,19,18}, {-10,22,22,21}, {34,21,21,20} }, { boxy = 2.3, torn0 = true, torn1 = true, paint = function(x, th, X, Y, Z)
		local t = th % 360
		local s = t > 90 and 180 - t or t
		local i = math.floor((x + 28) / 12)
		local u = (x + 28) % 12
		local d = ((u - 3.5) / 3.6) ^ 2 + ((s - 26) / 11) ^ 2
		if x > -28 and x < 30 and d <= 1 then
			if hash(i, 4, 1) < 0.3 then return R.inside, -1, 3 end
			return R.glass, (u < 3 and s > 27) and 2 or 0, 3
		end
		if s < 9 then return weather(R.teal, s > 6 and 1 or 0, 2, X, Y, Z, 0.2) end
		return weather(R.alu, seams(x, th, 12), 1, X, Y, Z, 0.27)
	end })
	body.strands = 11

	local tail = new_piece("tail", 80, 14, -30, -4, -12)
	loft(tail, { {-18,15,15,14}, {6,8,9,15}, {22,2,3,18} }, { torn0 = true, paint = function(x, th, X, Y, Z)
		return weather(R.alu, seams(x, th, 10), 1, X, Y, Z, 0.3)
	end })
	slab(tail, { {-8,21}, {20,21}, {26,30}, {27,48}, {22,57}, {13,56}, {6,46} }, "xz", 0, 0, 0, 3, function(u, v, X, Y, Z)
		if v > 41 then return weather(R.teal, 0, 2, X, Y, Z, 0.22) end
		return weather(R.alu, (u % 9) < 0.7 and -1 or 0, 4, X, Y, Z, 0.3)
	end)

	local wing = new_piece("wing", -14, 36, 6, 0, 0)
	slab(wing, { {-14,-13}, {10,-15}, {44,-10}, {62,-4}, {66,3}, {60,9}, {20,14}, {-4,12}, {-9,17}, {-13,7}, {-20,6} }, "xy", 10, -0.03, 0, 4, function(u, v, X, Y, Z)
		if u > 20 and u < 58 and v > 6 and v < 7.5 then return R.steel, 0, 2 end
		local dot = (u - 36) ^ 2 + (v + 3) ^ 2
		if dot < 42 then return weather(dot < 12 and R.alu or R.teal, 0, 2, X, Y, Z, 0.2) end
		if u > 52 then return weather(R.teal, 0, 2, X, Y, Z, 0.2) end
		if math.abs(v - 5) < 0.6 or (u % 13) < 0.6 then return weather(R.alu, -1, 1, X, Y, Z, 0.24) end
		if u < -10 and noise(X, Y, Z, 3) > 0.45 then return R.inside, 1, 9 end
		return weather(R.alu, 0, 1, X, Y, Z, 0.27)
	end)
	wing.moss = 0.22

	local eng = new_piece("engine", 76, 50, 150, -1, 8)
	loft(eng, { {-13,8,8,11}, {-4,13,13,12}, {10,13,13,12} }, { paint = function(x, th, X, Y, Z)
		if x > 5 then return weather(R.teal, 0, 2, X, Y, Z, 0.22) end
		return weather(R.alu, seams(x, th, 8), 1, X, Y, Z, 0.34)
	end, cap0 = function() return R.soot, 0, 6 end, cap1 = function(d, dy, dz)
		if d > 0.8 then return R.steel, 2, 5 end
		if d < 0.28 then return R.alu, 0, 6 end
		return (math.floor(math.atan(dz, dy) * 2.9) % 2 == 0) and R.steel or R.soot, 0, 7
	end })
	blade(eng, 12, 0, 12, 13, -10, 37)
	blade(eng, 12, 0, 12, 19, 25, 3)
	blade(eng, 12, 0, 12, 11, -18, 3)
	rod(eng, 10, 0, 12, 16, 0, 12, 3, R.alu, 6)
	eng.strands = 4
	save("C_silver_flyer", { nose, body, tail, wing, eng }, 300)
end

design_a()
design_b()
design_c()
local f = io.open("scripts/plane_layout.gd", "w")
f:write("extends RefCounted\n## Written by tools/plane_art.lua. Each piece of the plane: name, where the bottom middle of its\n## picture stands, and the ground line it is sorted by, in art pixels from the wreck spot.\n\n")
f:write("const PIECES := [\n" .. table.concat(layout, "\n") .. "\n]\n")
f:close()
print("done")
