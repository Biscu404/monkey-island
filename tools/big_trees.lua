-- The three giant trees and everything that happens when one is cut down.
-- Run from the project folder:  aseprite -b --script tools/big_trees.lua
-- Writes art/source/tree_<kind>.aseprite (+ tree_effects), art/trees/trees.png and scripts/tree_art.gd.
-- It overwrites those files. 1 art pixel = 2 world units; the game never scales or rotates them.
-- A tree is described as round leaf clumps and a trunk, so every pose of the fall is drawn afresh
-- (light always from the upper left), never turned as a picture.

local pc = app.pixelColor
app.fs.makeAllDirectories("art/trees")
app.fs.makeAllDirectories("art/source")

local function hex(h, a) return pc.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a or 255) end
local function ramp(t) local r = {} for i, h in ipairs(t) do r[i] = hex(h) end return r end

-- six shared leaf greens, two extra per tree: index 1 (deep shade) .. 8 (brightest)
local KINDS = {
	{ name = "kapok", label = "Kapok", seed = 11,
		leaves = ramp{"16241e", "203426", "2c442c", "3c5634", "526a3e", "6c7e4a", "7c8a4c"},
		w = 122, h = 110, clump = {13, 19}, edge = 5, layers = nil, trunk = "buttress", girth = 10 },
	{ name = "fig", label = "Strangler fig", seed = 29,
		leaves = ramp{"121f1f", "16241e", "203426", "2a4232", "385238", "4c6442", "62764c"},
		w = 118, h = 106, clump = {9, 13}, edge = 8, layers = nil, trunk = "twist", girth = 10 },
	{ name = "almond", label = "Sea almond", seed = 47,
		leaves = ramp{"203426", "2c442c", "3c5634", "526a3e", "6c7e4a", "7e8e52", "8c9a58"},
		w = 114, h = 104, clump = {11, 16}, edge = 5, layers = 3, trunk = "straight", girth = 8 },
}
-- five browns, shared
local BARK = ramp{"2e241e", "403226", "544230", "66523c", "7a6448"}

local BAYER = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5}
local function bayer(x, y) return (BAYER[(y % 4) * 4 + (x % 4) + 1] + 0.5) / 16 end

local function hash(x, y, s)
	local n = (x * 374761393 + y * 668265263 + s * 1274126177) & 0x7fffffff
	n = ((n ~ (n >> 13)) * 1103515245) & 0x7fffffff
	return (n % 10007) / 10007
end
local function noise(x, y, size, s)
	x, y = x / size, y / size
	local ix, iy = math.floor(x), math.floor(y)
	local fx, fy = x - ix, y - iy
	fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
	local a = hash(ix, iy, s) * (1 - fx) + hash(ix + 1, iy, s) * fx
	local b = hash(ix, iy + 1, s) * (1 - fx) + hash(ix + 1, iy + 1, s) * fx
	return a * (1 - fy) + b * fy
end

local function rng(seed)
	local n = 0
	return function() n = n + 1 return hash(n, seed * 7 + 3, seed) end
end

local function new(w, h) local im = Image(w, h) im:clear() return im end
local function put(im, x, y, c)
	if x >= 0 and y >= 0 and x < im.width and y < im.height then im:drawPixel(x, y, c) end
end
local function get(im, x, y)
	if x >= 0 and y >= 0 and x < im.width and y < im.height then return im:getPixel(x, y) end
	return 0
end

-- ------------------------------------------------------------------ the crown
-- Clumps of one tree, offsets from the middle of the crown: {x, y, r, tone, z}
local function crown(k)
	local r = rng(k.seed)
	local out = {}
	local rx, ry = k.w / 2, k.h / 2
	local function add(x, y, rad, z, tone)
		out[#out + 1] = { x = x, y = y, r = rad, z = z, tone = tone }
	end
	local lo, hi = k.clump[1], k.clump[2]
	if k.layers then
		-- two or three soft layers: each a flat row of clumps, lit on top, shaded where the next begins
		local rows = { { -ry * 0.55, rx * 0.66, 0.35 }, { -ry * 0.05, rx * 0.92, 0.1 }, { ry * 0.48, rx * 1.0, -0.15 } }
		for li, row in ipairs(rows) do
			local y0, half, tone = row[1], row[2], row[3]
			local x = -half + hi
			while x <= half - lo do
				local rad = lo + r() * (hi - lo)
				add(x, y0 + (r() - 0.5) * 7, rad, li * 100 + r() * 10, tone + (r() - 0.5) * 0.25)
				x = x + rad * 1.05
			end
			for i = 1, 5 do
				add((r() - 0.5) * half * 1.3, y0 - 9 - r() * 5, lo * 0.9, li * 100 - 20 + r(), tone + 0.1)
			end
		end
	else
		-- one dome: a ring of clumps round the edge and more inside, front ones drawn last
		local mean = (lo + hi) / 2
		local ring = math.floor(2 * math.pi * ((rx + ry) / 2 - mean) / (mean * 1.05))
		for i = 0, ring - 1 do
			local a = i / ring * 2 * math.pi + r() * 0.25
			local rad = lo + r() * (hi - lo)
			local pull = 0.97 - r() * 0.1
			add(math.cos(a) * (rx - rad) * pull, math.sin(a) * (ry - rad) * pull, rad, 0, (r() - 0.5) * 0.3)
		end
		local step = mean * 1.15
		for gy = -ry + hi, ry - hi, step do
			for gx = -rx + hi, rx - hi, step do
				local x, y = gx + (r() - 0.5) * step * 0.8, gy + (r() - 0.5) * step * 0.8
				if (x / (rx - mean)) ^ 2 + (y / (ry - mean)) ^ 2 < 1 then
					add(x, y, lo + r() * (hi - lo), 1, (r() - 0.5) * 0.3)
				end
			end
		end
		for _, c in ipairs(out) do c.z = c.z * 3 + c.y end
	end
	table.sort(out, function(a, b) return a.z < b.z end)
	return out
end

-- One clump, a leafy ball lit from the upper left. `squash` flattens it (a crown lying on the ground).
local function clump(im, k, cx, cy, rad, tone, squash, id)
	local n = #k.leaves
	local ry = rad * squash
	for y = math.floor(cy - ry - 3), math.ceil(cy + ry + 3) do
		for x = math.floor(cx - rad - 3), math.ceil(cx + rad + 3) do
			local dx, dy = (x + 0.5 - cx) / rad, (y + 0.5 - cy) / ry
			local d = math.sqrt(dx * dx + dy * dy)
			-- the edge is broken into leaf tips: coarse bumps plus single leaves
			local a = math.atan(dy, dx)
			local bump = (noise(a * rad, id * 9.0, 4.2, k.seed) - 0.5) * (k.edge / rad) * 1.6
				+ (noise(x, y, 2.0, k.seed + id) - 0.5) * 0.22
			if d < 1 + bump then
				local light = -(dx * 0.55 + dy * 0.78)      -- upper left
				local v = 0.52 + light * 0.36 + tone * 0.42
				v = v + (noise(x, y, 3.0, k.seed * 3 + id) - 0.5) * 0.34
				if dy > 0.45 and d > 0.66 then v = v - 0.24 end   -- the shaded skirt that parts one clump from the next
				if light > 0.35 and noise(x, y, 2.0, k.seed * 5 + id) > 0.74 then v = v + 0.2 end   -- leaf flecks
				local i = math.floor(v * (n - 1) + (bayer(x, y) - 0.5) * 0.55 + 0.5) + 1
				put(im, x, y, k.leaves[math.max(1, math.min(n, i))])
			end
		end
	end
end

-- Single stray pixels and pin holes are noise: take the neighbours' colour.
local function tidy(im)
	local copy = im:clone()
	for y = 1, im.height - 2 do
		for x = 1, im.width - 2 do
			local c = get(copy, x, y)
			local nb = { get(copy, x - 1, y), get(copy, x + 1, y), get(copy, x, y - 1), get(copy, x, y + 1) }
			local same, solid = 0, 0
			for _, q in ipairs(nb) do
				if q == c then same = same + 1 end
				if pc.rgbaA(q) > 0 then solid = solid + 1 end
			end
			if pc.rgbaA(c) == 0 then
				if solid == 4 then put(im, x, y, nb[1]) end
			elseif solid == 0 then put(im, x, y, 0)
			elseif same == 0 and nb[1] == nb[2] and pc.rgbaA(nb[1]) > 0 then put(im, x, y, nb[1]) end
		end
	end
end

-- Draws the crown with its middle at (cx, cy), turned by `ang` (radians, the fall to the right) about that middle.
local function draw_crown(im, k, list, cx, cy, ang, spread, squash, sway)
	local ca, sa = math.cos(ang), math.sin(ang)
	for id, c in ipairs(list) do
		local x, y = c.x * ca - c.y * sa, c.x * sa + c.y * ca
		local ox, oy = 0, 0
		if sway ~= 0 and hash(id, sway, k.seed) > 0.45 then
			ox = sway == 1 and 1 or -1
			oy = hash(id, sway + 5, k.seed) > 0.7 and 1 or 0
		end
		clump(im, k, cx + x * spread + ox, cy + y * spread * squash + oy, c.r, c.tone, squash, id)
	end
end

-- ------------------------------------------------------------------ the trunk
local TRUNK_LEN = 62      -- from the foot up to where it is lost in the leaves

-- half width of the trunk at height u (0 = foot), and its middle's sideways offset
local function shape(k, u)
	local w = k.girth + math.max(0, 8 - u) ^ 2 * 0.06
	local m = 0
	if k.trunk == "straight" then
		w = k.girth - u * 0.02 + math.max(0, 7 - u) ^ 2 * 0.1
	elseif k.trunk == "twist" then
		m = math.sin(u / 17) * 1.5
		w = k.girth + math.max(0, 9 - u) ^ 2 * 0.07
	end
	return w, m
end

-- bark colour at (v across, u up); nil = nothing there
local function bark(k, v, u, x, y)
	local w, m = shape(k, u)
	local dv = v - m
	local inside = math.abs(dv) <= w
	-- roots at the foot
	local root = false
	if u < 16 and u >= -3 then
		if k.trunk == "buttress" then
			-- thin fins that stand out from the foot and run down into the ground
			for _, f in ipairs({ { -1, 19, 16 }, { 1, 20, 14 }, { -0.4, 8, 10 }, { 0.5, 9, 9 } }) do
				local side, reach, high = f[1], f[2], f[3]
				local edge = side * (w - 2 + (reach - w + 2) * math.max(0, 1 - math.max(u, 0) / high) ^ 1.6)
				if (side < 0 and dv < 0 and dv >= edge) or (side > 0 and dv > 0 and dv <= edge) then
					root = math.abs(dv) > w - 2
					inside = true
				end
			end
		elseif u < 7 then
			for _, f in ipairs({ -15, -8, 7, 16 }) do
				local at = f * (1 - math.max(u, 0) / 9)
				if math.abs(dv - at) < 2.2 - math.max(u, 0) * 0.12 then inside = true root = true end
			end
		end
	end
	if not inside or u < -3 then return nil end
	if u < 0 and not root and math.abs(dv) > w - 3 - u then return nil end
	local side = dv / math.max(w, 1)
	local t = 2.6 - side * 1.5 + (noise(v * 2.3, u * 0.35, 3.0, k.seed + 9) - 0.5) * 1.5
	if k.trunk == "twist" then
		-- three roots wound round each other: dark seams that climb as they go
		local s = math.sin((dv * 0.55 + u * 0.19) * 1.35)
		t = t + s * 0.7
		if math.abs(s) < 0.22 then t = 0.9 end
	elseif k.trunk == "buttress" then
		if u < 18 and (math.abs(dv - 4) < 0.8 or math.abs(dv + 5) < 0.8) then t = t - 1.4 end
		if root then t = side < 0 and 3.2 or 1.4 end
		if u < 14 and math.abs(math.abs(dv) - (w - 1)) < 0.9 then t = 0.4 end   -- the hollow behind each fin
	elseif (math.floor(u + noise(v, u, 4.0, 5) * 3) % 9) == 0 then
		t = t - 0.9
	end
	if side < -0.82 then t = t + 0.6 end
	if side > 0.8 then t = t - 0.8 end
	if u > 40 then t = t - (u - 40) * 0.03 end
	local i = math.floor(t + (bayer(x, y) - 0.5) * 0.6 + 0.5) + 1
	return BARK[math.max(1, math.min(#BARK, i))]
end

-- trunk standing with its foot at (fx, fy), tipped by `ang` to the right, `len` long
local function draw_trunk(im, k, fx, fy, ang, len, from, fade)
	local ca, sa = math.cos(ang), math.sin(ang)
	for y = 0, im.height - 1 do
		for x = 0, im.width - 1 do
			local dx, dy = x + 0.5 - fx, y + 0.5 - fy
			local u = dx * sa - dy * ca
			local v = dx * ca + dy * sa
			if u >= from and u <= len and math.abs(v) < 26 then
				local c = bark(k, v, u, x, y)
				if c and (not fade or u < len - 16 or bayer(x, y) < (len - u) / 16) then put(im, x, y, c) end
			end
		end
	end
end

-- ------------------------------------------------------------------ the pictures
local LEAF_W, LEAF_H = 134, 122
local TRUNK_W, TRUNK_H, TRUNK_FOOT = 48, 70, 66
local POSE_W, POSE_H, POSE_FX, POSE_FY = 214, 188, 66, 138
local UP = 59                       -- art pixels from the foot to the middle of the leaves (CANOPY_UP)

-- Sets a standing trunk into the ground: the flat foot is broken into uneven root tips, a soft shadow lies round
-- it, and soil and grass lap over it, so it grows out of the island instead of standing on it.
local GRASS_BLADES = ramp{"35532f", "56803a", "6c8c3a", "82a54a"}
local function bed(im, k, fx)
	local low, left, right = {}, im.width, 0
	for x = 0, im.width - 1 do
		for y = TRUNK_FOOT + 3, TRUNK_FOOT - 12, -1 do
			if pc.rgbaA(get(im, x, y)) == 255 then
				low[x] = y
				left, right = math.min(left, x), math.max(right, x)
				break
			end
		end
	end
	if right < left then return end
	for x = left, right do
		if low[x] then
			-- the edge: some columns give up a pixel or two, others run one further down
			local r = hash(x, 3, k.seed)
			if r < 0.3 then
				put(im, x, low[x], 0); low[x] = low[x] - 1
				if r < 0.1 then put(im, x, low[x], 0); low[x] = low[x] - 1 end
			elseif r > 0.78 then
				put(im, x, low[x] + 1, BARK[2]); low[x] = low[x] + 1
			end
		end
	end
	-- shadow where the wood meets the earth
	local mid, half = (left + right) / 2, (right - left) / 2 + 3
	for y = TRUNK_FOOT - 3, TRUNK_FOOT + 3 do
		for x = left - 3, right + 3 do
			local d = ((x - mid) / half) ^ 2 + ((y - TRUNK_FOOT) / 3.6) ^ 2
			if d <= 1 and pc.rgbaA(get(im, x, y)) == 0 then put(im, x, y, pc.rgba(16, 24, 14, d < 0.6 and 105 or 60)) end
		end
	end
	-- grass grown up against it
	for x = left - 2, right + 2, 2 do
		local base = low[x] or low[x + 1] or low[x - 1]
		if base and hash(x, 7, k.seed) < 0.6 then
			local tall = 1 + math.floor(hash(x, 8, k.seed) * 4)
			local shade = 1 + math.floor(hash(x, 9, k.seed) * 3)
			for i = 0, tall - 1 do put(im, x, base + 1 - i, GRASS_BLADES[math.min(4, shade + (i == tall - 1 and 1 or 0))]) end
			put(im, x + 1, base + 1, GRASS_BLADES[shade])
			if tall > 2 then put(im, x + 1, base, GRASS_BLADES[shade]) end
		end
	end
end

local function leaves_frame(k, list, sway)
	local im = new(LEAF_W, LEAF_H)
	draw_crown(im, k, list, LEAF_W / 2, LEAF_H / 2, 0, 1, 1, sway)
	tidy(im)
	return im
end

local function trunk_frame(k)
	local im = new(TRUNK_W, TRUNK_H)
	draw_trunk(im, k, TRUNK_W / 2, TRUNK_FOOT, 0, TRUNK_LEN, -3, true)
	bed(im, k, TRUNK_W / 2)
	return im
end

-- a notch in the right side of the trunk, `depth` 1..3, drawn over the trunk
local function cut_frame(k, depth)
	local im = new(TRUNK_W, TRUNK_H)
	local fx, at = TRUNK_W / 2, 15
	local w, m = shape(k, at)
	local deep = ({ 4, 7, w })[depth]
	local high = ({ 4, 6, 8 })[depth]
	for u = at - high, at + high do
		local half, mid = shape(k, u)
		local open = deep * (1 - math.abs(u - at) / (high + 0.5))
		for v = math.floor(mid + half - open), math.ceil(mid + half) do
			if v <= mid + half and v >= mid + half - open then
				local x, y = math.floor(fx + v), TRUNK_FOOT - u - 1
				local lip = v < mid + half - open + 1.2
				local wood = u > at and "8a6a42" or "c09a62"       -- the roof of the notch is in shade
				if (u - at) % 3 == 0 and u <= at then wood = "a98450" end
				put(im, x, y, lip and hex("e0c088") or hex(wood))
				if math.abs(u - at) >= high - 0.5 then put(im, x, y, BARK[1]) end
			end
		end
	end
	return im
end

-- Where the trunk breaks, in art pixels above the foot: the top of the stump. Below it nothing ever moves.
local CUT = 13

-- The part above the break, its broken end resting on the pivot (px, py), tipped by `a`. It never has roots.
local function draw_piece(im, k, px, py, a, len, torn)
	local ca, sa = math.cos(a), math.sin(a)
	local w = shape(k, CUT)
	for y = 0, im.height - 1 do
		for x = 0, im.width - 1 do
			local dx, dy = x + 0.5 - px, y + 0.5 - py
			local u = CUT + dx * sa - dy * ca
			local v = dx * ca + dy * sa
			-- the end is rounded like the stump's top, so standing it sits on the stump with no gap
			local low = CUT - 4.5 * math.sqrt(math.max(0, 1 - (v / (w + 0.5)) ^ 2))
			if u >= low and u <= len and math.abs(v) < 26 then
				local c = bark(k, v, u + 8, x, y)
				if c then
					if torn and u < low + 2 + hash(math.floor(v), 3, k.seed) * 2 then c = hex(u < low + 1.2 and "96743f" or "caa66e") end
					put(im, x, y, c)
				end
			end
		end
	end
end

-- the falling part tipped by `deg` to the right: the trunk breaks at the cut, the stump stays. 90 = lying.
local function pose_frame(k, list, deg)
	local im = new(POSE_W, POSE_H)
	local a = math.rad(deg)
	local t = deg / 90
	local w = shape(k, CUT)
	-- the broken end slips off the stump and comes down beside it
	local px = POSE_FX + t * t * (w + 5)
	local py = POSE_FY - 1 - CUT + t * t * (CUT - w * 0.7)
	-- as it goes over, the crown draws away (and pulls in a little), so the trunk shows
	local far = (UP - CUT) * (1 + 0.5 * t * t)
	local cx = px + math.sin(a) * far
	local cy = py - math.cos(a) * far
	draw_piece(im, k, px, py, a * (deg >= 90 and 0.985 or 1), CUT + far + TRUNK_LEN - UP, deg > 12)
	local squash = deg >= 90 and 0.66 or 1 - 0.14 * t
	draw_crown(im, k, list, cx, cy, a * 0.55, 1 - 0.16 * t * t, squash, 0)
	tidy(im)
	return im, cx, cy
end

local function leaf_mark(im, x, y, c, flip)
	put(im, x, y, c) put(im, x + 1, y, c) put(im, x + 2, y, c)
	put(im, x + 1, y - (flip and -1 or 1), c)
end

-- leaves thrown out as the crown hits the ground: 3 frames, flying outwards and settling
local function burst_frame(k, n)
	local im = new(POSE_W, POSE_H)
	local r = rng(k.seed * 13)
	local cx, cy = POSE_FX + UP * 1.3, POSE_FY - 8
	for i = 1, 120 do
		local a = r() * 2 * math.pi
		local reach = 30 + r() * 38
		local d = reach * ({ 0.72, 1.0, 1.14 })[n]
		local x = math.floor(cx + math.cos(a) * d)
		local y = math.floor(cy + math.sin(a) * d * 0.55 - ({ 14, 9, 1 })[n] * r())
		local c = k.leaves[3 + math.floor(r() * (#k.leaves - 2))]
		if n < 3 or r() < 0.6 then leaf_mark(im, x, y, c, r() > 0.5) end
	end
	-- dust along the ground
	for i = 1, 26 do
		local x = math.floor(cx - 55 + r() * 110)
		local y = math.floor(cy + 12 + r() * 16 - n * 2)
		local rad = ({ 3, 5, 6 })[n] * (0.6 + r() * 0.6)
		for yy = -6, 6 do
			for xx = -8, 8 do
				if (xx / (rad * 1.3)) ^ 2 + (yy / rad) ^ 2 < 1 and bayer(x + xx, y + yy) < ({ 0.55, 0.38, 0.2 })[n] then
					put(im, x + xx, y + yy, hex(yy < 0 and "c8b894" or "a8987a"))
				end
			end
		end
	end
	return im
end

local function stump_frame(k)
	local im = new(TRUNK_W, TRUNK_H)
	local fx = TRUNK_W / 2
	draw_trunk(im, k, fx, TRUNK_FOOT, 0, 13, -3, false)
	local w = shape(k, 13)
	local cy = TRUNK_FOOT - 13
	for y = -6, 6 do
		for x = -math.ceil(w), math.ceil(w) do
			local d = math.sqrt((x / (w + 0.3)) ^ 2 + (y / 5.2) ^ 2)
			if d <= 1 then
				local c = "b8945e"
				if d > 0.84 then c = y < 0 and "7a5a38" or "d2ae74"
				elseif (d > 0.56 and d < 0.68) or (d > 0.22 and d < 0.34) then c = "96743f" end
				if x + y * 0.6 < -w * 0.45 and d < 0.82 then c = "caa66e" end
				put(im, math.floor(fx + x), cy + y, hex(c))
			end
		end
	end
	for i = -2, 3 do put(im, math.floor(fx + i), cy - 1 + math.floor(i / 2), hex("7a5a38")) end   -- the splinter that held
	bed(im, k, fx)
	return im
end

-- the soft shadow of the lying tree: its shape in black, thinning out at the edges
local function shadow_frame(land)
	local im = new(POSE_W, POSE_H)
	for y = 0, POSE_H - 1 do
		for x = 0, POSE_W - 1 do
			local near = 0
			for dy = -4, 4, 2 do
				for dx = -4, 4, 2 do
					if pc.rgbaA(get(land, x + dx, y + dy)) > 0 then near = near + 1 end
				end
			end
			local f = near / 25
			if f > 0.85 or bayer(x, y) < f then put(im, x, y, pc.rgba(8, 14, 10, 255)) end
		end
	end
	return im
end

-- ------------------------------------------------------------------ small effects
local function sun_frame()
	local w, h = 112, 84
	local im = new(w, h)
	for y = 0, h - 1 do
		for x = 0, w - 1 do
			local d = math.sqrt(((x - w / 2) / (w / 2)) ^ 2 + ((y - h / 2) / (h / 2)) ^ 2)
			d = d + (noise(x, y, 9.0, 3) - 0.5) * 0.55
			local spot = noise(x, y, 6.0, 8)
			if d < 0.95 and bayer(x, y) < (0.98 - d) * 2.2 then
				put(im, x, y, spot > 0.58 and hex("fff2b8", 70) or hex("f2e49a", 38))
			end
		end
	end
	return im
end

local function chip_frame(n)
	local im = new(6, 6)
	local shapes = { { {1, 2}, {2, 2}, {3, 2}, {2, 3}, {3, 3} }, { {2, 1}, {2, 2}, {3, 3}, {3, 2} }, { {1, 3}, {2, 3}, {3, 2} }, { {2, 2}, {3, 2}, {2, 3} } }
	for i, p in ipairs(shapes[n]) do put(im, p[1], p[2], hex(i == 1 and "e8cc94" or (i == 2 and "c9a46b" or "9a764a"))) end
	return im
end

local function falling_leaf(n)
	local im = new(6, 6)
	local shapes = { { {1, 2}, {2, 2}, {3, 2}, {2, 1}, {4, 3} }, { {2, 1}, {2, 2}, {3, 3}, {2, 3} }, { {1, 3}, {2, 3}, {3, 2}, {4, 2} } }
	for i, p in ipairs(shapes[n]) do put(im, p[1], p[2], hex(i < 3 and "6c7e4a" or "3c5634")) end
	return im
end

-- ------------------------------------------------------------------ the small tree: a short fall
local function small_frames()
	local src = Image{ fromFile = "art/spots/small_tree.png" }
	local W, H, FX, FY = 104, 56, 36, 48
	local foot_x, foot_y = src.width / 2, src.height - 2
	local cut_y = src.height - 10      -- rows above this break off; the stump picture stays where it is
	local function turn(deg, dx)
		local im = new(W, H)
		local a = math.rad(deg)
		local ca, sa = math.cos(a), math.sin(a)
		local t = deg / 90
		local rise = foot_y - cut_y          -- how high the break is above the foot
		local px0, py0 = FX + dx + t * t * 11, FY - rise + t * t * (rise - 9)   -- the pivot: the broken end
		for y = 0, H - 1 do
			for x = 0, W - 1 do
				-- sixteen looks into the pixel, the commonest colour wins: edges stay clean
				local votes, clear = {}, 0
				for sy = 0, 3 do
					for sx = 0, 3 do
						local px, py = x + (sx + 0.5) / 4 - px0, y + (sy + 0.5) / 4 - py0
						local ox, oy = px * ca + py * sa + foot_x, -px * sa + py * ca + cut_y
						local c = oy < cut_y and get(src, math.floor(ox), math.floor(oy)) or 0
						if pc.rgbaA(c) == 0 then clear = clear + 1 else votes[c] = (votes[c] or 0) + 1 end
					end
				end
				if clear <= 8 then
					local best, most = 0, 0
					for c, n in pairs(votes) do if n > most or (n == most and c < best) then best, most = c, n end end
					put(im, x, y, best)
				end
			end
		end
		return im
	end
	-- the shake of a hit: the top jolts, the foot does not
	local shake = turn(0, 1)
	for y = cut_y, src.height - 1 do
		for x = 0, src.width - 1 do
			local c = get(src, x, y)
			if pc.rgbaA(c) > 0 then put(shake, FX - foot_x + x, FY - foot_y + y, c) end
		end
	end
	-- shake, three of the fall, the landing
	return { shake, turn(18, 0), turn(42, 0), turn(70, 0), turn(90, 0) }, W, H, FX, FY
end

-- ------------------------------------------------------------------ sources and the atlas
local function save_source(name, frames, tags)
	local w, h = 0, 0
	for _, f in ipairs(frames) do w, h = math.max(w, f.width), math.max(h, f.height) end
	local spr = Sprite(w, h, ColorMode.RGB)
	for i, f in ipairs(frames) do
		if i > 1 then spr:newEmptyFrame(i) end
		spr:newCel(spr.layers[1], i, f, Point((w - f.width) // 2, h - f.height))
	end
	for _, t in ipairs(tags) do
		local tag = spr:newTag(t[1], t[2])
		tag.name = t[1]
		if t[4] then for i = t[2], t[3] do spr.frames[i].duration = t[4][i - t[2] + 1] / 1000 end end
		tag.toFrame = spr.frames[t[3]]
	end
	spr:saveAs("art/source/" .. name .. ".aseprite")
	spr:close()
end

local ATLAS_W = 1290                 -- six poses wide
local atlas_items = {}               -- { image, x, y }
local cur_x, cur_y, row_h = 0, 0, 0
local function pack(im)
	if cur_x + im.width > ATLAS_W then cur_x, cur_y, row_h = 0, cur_y + row_h + 1, 0 end
	local rect = string.format("Rect2(%d, %d, %d, %d)", cur_x, cur_y, im.width, im.height)
	atlas_items[#atlas_items + 1] = { im, cur_x, cur_y }
	cur_x = cur_x + im.width + 1
	row_h = math.max(row_h, im.height)
	return rect
end
local function list(t) return "[" .. table.concat(t, ", ") .. "]" end

local gd = {}
for _, k in ipairs(KINDS) do
	local c = crown(k)
	local frames = {}
	local function add(im) frames[#frames + 1] = im return pack(im) end
	local leaves = { add(leaves_frame(k, c, 0)), add(leaves_frame(k, c, 1)), add(leaves_frame(k, c, 2)) }
	local trunk = add(trunk_frame(k))
	local cuts = { add(cut_frame(k, 1)), add(cut_frame(k, 2)), add(cut_frame(k, 3)) }
	local stump = add(stump_frame(k))
	local poses = {}
	local land
	for i, deg in ipairs({ 4, 10, 20, 35, 55, 75, 90 }) do      -- lean, lean, fall x4, landing
		local im = pose_frame(k, c, deg)
		poses[i] = add(im)
		if deg == 90 then land = im end
	end
	local burst = { add(burst_frame(k, 1)), add(burst_frame(k, 2)), add(burst_frame(k, 3)) }
	local shadow = add(shadow_frame(land))
	save_source("tree_" .. k.name, frames, {
		{ "rest", 1, 1 }, { "shake", 2, 3, { 60, 60 } }, { "trunk", 4, 4 }, { "cut", 5, 7 }, { "stump", 8, 8 },
		{ "lean", 9, 10, { 1000, 1000 } }, { "fall", 11, 14, { 350, 250, 180, 120 } }, { "land", 15, 15, { 80 } },
		{ "burst", 16, 18, { 100, 100, 100 } }, { "shadow", 19, 19 } })
	gd[#gd + 1] = string.format('\t{"name": "%s", "leaves": %s,\n\t\t"trunk": %s, "cuts": %s, "stump": %s,\n\t\t"poses": %s,\n\t\t"burst": %s, "shadow": %s,\n\t\t"colors": [Color("%02x%02x%02x"), Color("%02x%02x%02x"), Color("%02x%02x%02x")]},',
		k.label, list(leaves), trunk, list(cuts), stump, list(poses), list(burst), shadow,
		pc.rgbaR(k.leaves[3]), pc.rgbaG(k.leaves[3]), pc.rgbaB(k.leaves[3]),
		pc.rgbaR(k.leaves[5]), pc.rgbaG(k.leaves[5]), pc.rgbaB(k.leaves[5]),
		pc.rgbaR(k.leaves[6]), pc.rgbaG(k.leaves[6]), pc.rgbaB(k.leaves[6]))
end

local fx = {}
local function fxadd(im) fx[#fx + 1] = im return pack(im) end
local sun = fxadd(sun_frame())
local chips = { fxadd(chip_frame(1)), fxadd(chip_frame(2)), fxadd(chip_frame(3)), fxadd(chip_frame(4)) }
local leaf = { fxadd(falling_leaf(1)), fxadd(falling_leaf(2)), fxadd(falling_leaf(3)) }
save_source("tree_effects", fx, { { "sun", 1, 1 }, { "chips", 2, 5 }, { "leaves", 6, 8 } })

local small, SW, SH, SFX, SFY = small_frames()
local small_rects = {}
for i, im in ipairs(small) do small_rects[i] = pack(im) end
save_source("tree_small_fall", small, { { "shake", 1, 1, { 60 } }, { "fall", 2, 4, { 150, 120, 90 } }, { "land", 5, 5, { 80 } } })

local atlas = new(ATLAS_W, cur_y + row_h)
for _, it in ipairs(atlas_items) do atlas:drawImage(it[1], Point(it[2], it[3])) end
atlas:saveAs("art/trees/trees.png")

local f = io.open("scripts/tree_art.gd", "w")
f:write("extends RefCounted\n## Made by tools/big_trees.lua. Do not edit by hand: change the script and run it again.\n\n")
f:write('const ATLAS := preload("res://art/trees/trees.png")\n')
f:write(string.format("const TRUNK_FOOT := Vector2(%d, %d)     # where the foot is inside a trunk, cut or stump picture\n", TRUNK_W // 2, TRUNK_FOOT))
f:write(string.format("const POSE_FOOT := Vector2(%d, %d)     # the same inside a lean, fall, burst or shadow picture\n", POSE_FX, POSE_FY))
f:write("# the three giant trees, in the order objects.gd and the island use: kapok, strangler fig, sea almond\n")
f:write("const TREES := [\n" .. table.concat(gd, "\n") .. "\n]\n")
f:write("const SUN := " .. sun .. "\n")
f:write("const CHIPS := " .. list(chips) .. "\n")
f:write("const LEAVES := " .. list(leaf) .. "\n")
f:write("const SMALL := " .. list(small_rects) .. "      # shake, three of the fall, landing\n")
f:write(string.format("const SMALL_FOOT := Vector2(%d, %d)\n", SFX, SFY))
f:close()
print("ok: atlas " .. atlas.width .. "x" .. atlas.height)
