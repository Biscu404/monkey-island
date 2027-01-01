-- Every tree on the island (four sizes) and everything that happens when one is cut down.
-- Run from the project folder:  aseprite -b --script tools/big_trees.lua
-- Writes art/source/tree_<name>.aseprite (+ tree_effects), art/trees/trees.png and scripts/tree_art.gd.
-- It overwrites those files. 1 art pixel = 2 world units; the game never scales or rotates them.
-- A tree is described as round leaf clumps and a trunk, so every pose of the fall is drawn afresh
-- (light always from the upper left), never turned as a picture.
-- The width of the stem alone says the size: half widths small 3, medium 6 to 8, big 16 to 17.

local pc = app.pixelColor
app.fs.makeAllDirectories("art/trees")
app.fs.makeAllDirectories("art/source")

local function hex(h, a) return pc.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a or 255) end
local function ramp(t) local r = {} for i, h in ipairs(t) do r[i] = hex(h) end return r end

-- leaf greens, 1 (deep shade) .. 7 (brightest), and barks, 1 (dark) .. 5 (light)
local DARK = ramp{"121f1f", "16241e", "203426", "2a4232", "385238", "4c6442", "62764c"}
local MID = ramp{"16241e", "203426", "2c442c", "3c5634", "526a3e", "6c7e4a", "7c8a4c"}
local OLIVE = ramp{"203426", "2c442c", "3c5634", "526a3e", "6c7e4a", "7e8e52", "8c9a58"}
local FRESH = ramp{"1f3a2a", "2e5034", "42683e", "587f48", "709552", "8aab60", "a3bd6e"}
local PINE = ramp{"10242a", "173436", "1f4542", "2a574e", "37685a", "487a66", "5c8c72"}
local BROWN = ramp{"2e241e", "403226", "544230", "66523c", "7a6448"}
local BIRCH = ramp{"5f5a50", "837c6e", "a8a08f", "c8c0ae", "ded7c5"}
local BLEACHED = ramp{"4a463f", "69645a", "878174", "a39d8e", "c0baa9"}

-- w, h: the crown in art pixels. up: foot to the middle of the crown. half: the stem, above the roots.
local KINDS = {
	big = {
		{ name = "kapok", label = "Kapok", seed = 11, leaves = MID, bark = BROWN, w = 152, h = 132, up = 112, half = 17,
			clump = {15, 22}, edge = 6, shape = "dome", trunk = "buttress" },
		{ name = "fig", label = "Strangler fig", seed = 29, leaves = DARK, bark = BROWN, w = 146, h = 126, up = 110, half = 16,
			clump = {11, 16}, edge = 9, shape = "dome", trunk = "twist" },
		{ name = "great_pale", label = "Great pale tree", seed = 211, leaves = FRESH, bark = BIRCH, w = 100, h = 142, up = 132, half = 16,
			clump = {12, 17}, edge = 5, shape = "flame", cols = 2, trunk = "birch" },
		{ name = "great_pine", label = "Great pine", seed = 72, leaves = PINE, bark = BROWN, w = 88, h = 160, up = 118, half = 16,
			clump = {6, 9}, edge = 5, shape = "spire", trunk = "straight" },
	},
	medium = {
		{ name = "almond", label = "Sea almond", seed = 47, leaves = OLIVE, bark = BROWN, w = 98, h = 84, up = 96, half = 8,
			clump = {10, 14}, edge = 5, shape = "layers", trunk = "straight" },
		{ name = "pine", label = "Island pine", seed = 61, leaves = PINE, bark = BROWN, w = 48, h = 108, up = 76, half = 7,
			clump = {6, 9}, edge = 4, shape = "spire", trunk = "straight", lean = 0.045 },
		{ name = "pale", label = "Pale tree", seed = 201, leaves = FRESH, bark = BIRCH, w = 56, h = 94, up = 88, half = 7,
			clump = {8, 12}, edge = 5, shape = "flame", cols = 1, trunk = "birch" },
	},
	small = {
		{ name = "twin", label = "Twin stem", seed = 83, leaves = OLIVE, bark = BROWN, w = 58, h = 38, up = 41, half = 3,
			clump = {7, 10}, edge = 4, shape = "twin", trunk = "twin" },
		{ name = "young", label = "Young round", seed = 97, leaves = OLIVE, bark = BROWN, w = 46, h = 38, up = 51, half = 3,
			clump = {7, 10}, edge = 4, shape = "dome", trunk = "thin" },
		{ name = "tall", label = "Tall narrow", seed = 101, leaves = FRESH, bark = BIRCH, w = 30, h = 52, up = 52, half = 3,
			clump = {6, 9}, edge = 3, shape = "stack", trunk = "birch" },
		{ name = "young_pine", label = "Young pine", seed = 71, leaves = PINE, bark = BROWN, w = 26, h = 48, up = 37, half = 3,
			clump = {4, 6}, edge = 3, shape = "spire", trunk = "thin" },
	},
}
local ORDER = { "big", "medium", "small" }
local CUT = { big = 15, medium = 12, small = 9 }      -- where the trunk breaks, above the foot: the top of the stump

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
-- Clumps of one tree, offsets from the middle of the crown: {x, y, r, tone, z}. `v` = which of the crowns.
local function crown(k, v)
	local r = rng(k.seed + v * 131)
	local out = {}
	local rx, ry = k.w / 2, k.h / 2
	local function add(x, y, rad, z, tone, squash)
		out[#out + 1] = { x = x, y = y, r = rad, z = z, tone = tone, squash = squash }
	end
	local lo, hi = k.clump[1], k.clump[2]
	local function dome(ox, oy, drx, dry, base)
		local mean = (lo + hi) / 2
		local ring = math.floor(2 * math.pi * ((drx + dry) / 2 - mean) / (mean * 1.02))
		for i = 0, ring - 1 do
			local a = i / ring * 2 * math.pi + r() * 0.3
			local rad = lo + r() * (hi - lo)
			local pull = 0.99 - r() * 0.14
			add(ox + math.cos(a) * (drx - rad) * pull, oy + math.sin(a) * (dry - rad) * pull, rad, base, (r() - 0.5) * 0.3)
		end
		local step = mean * 1.15
		for gy = -dry + hi * 0.8, dry - hi * 0.8, step do
			for gx = -drx + hi * 0.8, drx - hi * 0.8, step do
				local x, y = gx + (r() - 0.5) * step * 0.8, gy + (r() - 0.5) * step * 0.8
				if (x / (drx - mean * 0.7)) ^ 2 + (y / (dry - mean * 0.7)) ^ 2 < 1 then
					add(ox + x, oy + y, lo + r() * (hi - lo), base + 1, (r() - 0.5) * 0.3)
				end
			end
		end
	end
	if k.shape == "layers" then
		-- flat rows of clumps, lit on top, shaded where the next begins
		local rows = { { -ry * 0.55, rx * 0.6, 0.35 }, { -ry * 0.05, rx * (0.86 + v * 0.03), 0.1 }, { ry * 0.48, rx, -0.15 } }
		for li, row in ipairs(rows) do
			local y0, half, tone = row[1], row[2], row[3]
			local x = -half + hi
			while x <= half - lo do
				local rad = lo + r() * (hi - lo)
				add(x, y0 + (r() - 0.5) * 7, rad, li * 100 + r() * 10, tone + (r() - 0.5) * 0.25)
				x = x + rad * 1.05
			end
			for i = 1, 4 do add((r() - 0.5) * half * 1.3, y0 - 8 - r() * 5, lo * 0.9, li * 100 - 20 + r(), tone + 0.1) end
		end
	elseif k.shape == "spire" then
		-- a Cook pine: a narrow, dense column that tapers slowly, with short whorls close together.
		-- The young and the great one are the island pine at another age: rows and clumps of their own size.
		local own = k.name ~= "pine"
		local z = own and k.w / 48 or 1
		local tiers = own and math.max(6, math.floor(k.h / 6.4 + 0.5)) or 17 + v % 2
		for i = 0, tiers - 1 do
			local t = i / (tiers - 1)
			local y = -ry + 5 * z + t * (k.h - 12 * z)
			local half = (own and 3 * z or 4) + math.min(1, t * 1.7) ^ 0.8 * (rx - (own and 6 * z or 7)) * (0.86 + r() * 0.28)
			if i % 2 == 1 then half = half * 0.86 end
			local n = math.max(1, math.floor(half / (5 * z)))
			for j = -n, n do
				local x = (j / math.max(n, 1)) * (half - 4 * z) + (r() - 0.5) * 2.5 * z
				add(x, y + math.abs(j) * 1.1 * z + (r() - 0.5) * 2, (4.4 + t * 1.4 + r()) * z, i * 100 + r(), 0.2 - x / rx * 0.34 - t * 0.14 + (i % 2) * 0.08, 0.8)
			end
		end
		add(0, -ry + 2 * z, 3.0 * z, -1, 0.3)
	elseif k.shape == "flame" then
		-- the pale tree: tall, widest in the middle, narrow at the top
		local prof = { 0.42, 0.74, 0.92, 1, 1, 0.97, 0.8 }
		local step = (lo + hi) / 2 * 0.92
		local n = math.floor((k.h - 2 * lo) / step) + 1
		for i = 0, n - 1 do
			local t = i / (n - 1)
			local y = -ry + lo + t * (k.h - 2 * lo - 2)
			local q = t * 6
			local j = math.min(math.floor(q), 5)
			local half = rx * (prof[j + 1] * (1 - q + j) + prof[j + 2] * (q - j))
			for _, side in ipairs({ -1, 1 }) do
				local rad = (lo + r() * (hi - lo)) * (t < 0.15 and 0.8 or 1)
				add(side * math.max(0, half - rad) * (0.86 + r() * 0.16), y + (r() - 0.5) * step * 0.7, rad, (n - i) + r(), (side < 0 and 0.2 or -0.13) - t * 0.12)
			end
			local cols = t > 0.12 and k.cols or 1
			for c = 0, cols - 1 do
				local f = ((c + 0.5) / cols - 0.5) * 2
				add(f * half * 0.55 + (r() - 0.5) * 5, y - 2 + (r() - 0.5) * 4, lo + r() * (hi - lo), (n - i) + r() * 1.6, 0.1 - f * 0.14 - t * 0.2)
			end
		end
	elseif k.shape == "twin" then
		local s = (v == 2) and -1 or 1
		dome(-s * rx * 0.24, -ry * 0.06, rx * 0.68, ry * 0.94, 0)
		dome(s * rx * 0.48, ry * 0.18, rx * 0.5, ry * 0.72, 4)
	elseif k.shape == "stack" then
		for i = 0, 4 do
			local t = i / 4
			local y = -ry + 9 + t * (k.h - 19)
			local half = rx * ({ 0.66, 0.9, 1.0, 1.0, 0.86 })[i + 1]
			for _, side in ipairs({ -1, 1 }) do
				add(side * (half - 8) * (0.7 + r() * 0.3), y + (r() - 0.5) * 5, lo + r() * (hi - lo), (4 - i) + r(), (side < 0 and 0.18 or -0.12) - t * 0.12)
			end
			add((r() - 0.5) * 6, y - 3, hi * 0.9, (4 - i) + 1.5, 0.12 - t * 0.2)
		end
	else
		dome(0, 0, rx, ry, 0)
		for _, c in ipairs(out) do c.z = c.z * 3 + c.y end
	end
	table.sort(out, function(a, b) return a.z < b.z end)
	return out
end

local function paint(im, k, x, y, v)
	local n = #k.leaves
	local i = math.floor(v * (n - 1) + (bayer(x, y) - 0.5) * 0.55 + 0.5) + 1
	put(im, x, y, k.leaves[math.max(1, math.min(n, i))])
end

-- One clump, a leafy ball lit from the upper left. `squash` flattens it.
local function clump(im, k, cx, cy, rad, tone, squash, id)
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
				paint(im, k, x, y, v)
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
		local px, py = cx + x * spread + ox, cy + y * spread * squash + oy
		clump(im, k, px, py, c.r, c.tone, squash * (c.squash or 1), id)
	end
end

-- ------------------------------------------------------------------ the trunk
-- The stems at height u (0 = foot): a list of {half width, sideways offset of its middle}
local function stems(k, u)
	-- soft folds: the trunk widens gently over the last bit, about a third of its half width on each side
	local e = math.max(0, 1 - math.max(u, 0) / (k.half * 1.25 + 3))
	local foot = k.half * 0.34 * e ^ 2.4 + (k.half < 5 and 0.7 * e or 0)
	if k.trunk == "twist" then
		return { { k.half + foot, math.sin(u / 19) * 1.5 } }
	elseif k.trunk == "twin" then
		if u < 6 then return { { k.half + 1 + foot, 0 } } end
		return { { k.half, -(u - 4) * 0.24 - 1.2 }, { k.half, (u - 4) * 0.2 + 1.2 } }
	end
	return { { k.half + foot, (k.lean or 0) * u } }
end

local function shape(k, u)
	local s = stems(k, u)[1]
	return s[1], s[2]
end

-- the bottom of the trunk is slightly round, seen from above, dipping a little at the folds
local function low_edge(k, v)
	local w = stems(k, 0)[1][1]
	local q = math.max(-1, math.min(1, v / w))
	return -(k.half * 0.30) * math.sqrt(1 - q * q) - (math.cos(q * math.pi * 2.6 + 0.6) * k.half * 0.08 + 0.3)
end

-- bark colour at (v across, u up); nil = nothing there
local function bark(k, v, u, x, y)
	local w, m, dv
	for _, s in ipairs(stems(k, u)) do
		if math.abs(v - s[2]) <= s[1] then w, m, dv = s[1], s[2], v - s[2] end
	end
	if not w then return nil end
	local low = low_edge(k, v)
	if u < low then return nil end
	local side = dv / math.max(w, 1)
	local t = 2.6 - side * 1.5 + (noise(v * 2.3, u * 0.35, 3.0, k.seed + 9) - 0.5) * 1.3
	local mark = false
	if k.trunk == "birch" then
		-- light grey-cream with short dark marks across it
		t = 2.75 - side * 1.45 + (noise(v * 2.1 + 300, u * 0.33 + 50, 3.0, k.seed + 9) - 0.5) * 1.1
		local n = noise(v * (k.half > 10 and 0.3 or 0.42) + 40, u * 0.95, k.half > 4 and 2.6 or 2.0, k.seed + 4)
		mark = n > (k.half > 4 and 0.74 or 0.7)
	elseif k.trunk == "twist" then
		-- roots wound round each other: dark seams that climb as they go
		local s = math.sin((dv * 0.42 + u * 0.15) * 1.35)
		t = t + s * 0.7
		if math.abs(s) < 0.2 then t = 0.9 end
	elseif k.trunk == "buttress" then
		if u < 30 and (math.abs(dv - 6) < 0.9 or math.abs(dv + 8) < 0.9) then t = t - 0.9 end
		if u >= 24 and (math.floor(u + noise(v, u, 5.0, 5) * 4) % 13) == 0 then t = t - 0.8 end
	elseif k.half < 5 then
		if (math.floor(u + noise(v, u, 4.0, 5) * 3) % 11) == 0 then t = t - 0.7 end
	elseif (math.floor(u + noise(v, u, 4.0, 5) * 3) % 9) == 0 then
		t = t - 0.9
	end
	if side < -0.72 then t = t + 0.6 end
	if side > 0.7 then t = t - 0.8 end
	-- two or three shallow folds of light and shade running up into the bark
	if k.half >= 5 then
		local h = k.half * (1.05 + 0.45 * math.sin(v * 1.7 + k.seed))
		if u < h then
			local g = math.cos(side * math.pi * 2.6 + 0.6 + u * 0.02)
			t = t + (g * 0.95 - 0.25) * (1 - math.max(u, 0) / h) ^ 0.7
		end
	end
	if u < low + 2.2 then t = t - 0.7 end
	local i = math.floor(t + (bayer(x, y) - 0.5) * 0.6 + 0.5) + 1
	i = math.max(2, math.min(#k.bark, i))          -- the darkest bark is for marks only: no dark outline
	if mark then i = math.max(1, i - 2) end
	return k.bark[i]
end

-- trunk standing with its foot at (fx, fy), `len` long
local function draw_trunk(im, k, fx, fy, len, fade)
	for y = 0, im.height - 1 do
		for x = 0, im.width - 1 do
			local u = fy - (y + 0.5)
			local v = x + 0.5 - fx
			if u >= -k.half * 0.45 - 2 and u <= len then
				local c = bark(k, v, u, x, y)
				if c and (not fade or u < len - 14 or bayer(x, y) < (len - u) / 14) then put(im, x, y, c) end
			end
		end
	end
end


-- Sets a standing trunk into the ground: a soft shade lies on the ground and a few blades of grass lap over
-- the foot, so it grows out of the island instead of standing on it.
local GRASS_BLADES = ramp{"35532f", "56803a", "6c8c3a", "82a54a"}
local function bed(im, k, fx, fy)
	local low, left, right = {}, im.width, 0
	for x = 0, im.width - 1 do
		for y = math.min(im.height - 1, fy + k.half // 2 + 3), fy - 12, -1 do
			if pc.rgbaA(get(im, x, y)) == 255 then
				low[x] = y
				left, right = math.min(left, x), math.max(right, x)
				break
			end
		end
	end
	if right < left then return end
	-- the shade, a little to the right and down (the light is from the top left), thinning at its edge
	local rw, rh = (right - left) / 2 + k.half * 0.35 + 2, k.half * 0.42 + 2.2
	local mid = (left + right) / 2 + 1.5
	for y = math.floor(fy - rh), math.ceil(fy + rh) do
		for x = math.floor(mid - rw), math.ceil(mid + rw) do
			local d = ((x - mid) / rw) ^ 2 + ((y - fy) / rh) ^ 2
			if d < 1 and (d < 0.62 or (x + y) % 2 == 0) and pc.rgbaA(get(im, x, y)) == 0 then put(im, x, y, pc.rgba(38, 56, 28, 88)) end
		end
	end
	for x = left, right, 2 do
		local base = low[x] or low[x + 1] or low[x - 1]
		if base and hash(x, 7, k.seed) < 0.65 then
			local tall = 1 + math.floor(hash(x, 8, k.seed) * (k.half > 10 and 4 or 3))
			local shade = 1 + math.floor(hash(x, 9, k.seed) * 3)
			for i = 0, tall - 1 do put(im, x, base + 1 - i, GRASS_BLADES[math.min(4, shade + (i == tall - 1 and 1 or 0))]) end
			if tall > 2 then put(im, x + 1, base + 1, GRASS_BLADES[shade]) end
		end
	end
end

-- ------------------------------------------------------------------ the pictures of one kind
local function measures(k)
	local g = {}
	local top = k.up + math.floor(k.h / 2)
	g.leaf_w, g.leaf_h = k.w + 14, k.h + 14
	local wide = k.half >= 14 and 92 or (k.half >= 6 and 44 or 36)
	g.trunk_w, g.trunk_h = wide, k.up + 20
	g.foot_x, g.foot_y = wide // 2, k.up + 7
	g.pose_fx = k.w // 2 + 12
	g.pose_w = g.pose_fx + math.floor(k.up * 1.55 + k.w * 0.55) + 12
	g.pose_h = top + 38
	g.pose_fy = top + 14
	return g
end

local function leaves_frame(k, g, list, sway)
	local im = new(g.leaf_w, g.leaf_h)
	draw_crown(im, k, list, g.leaf_w / 2, g.leaf_h / 2, 0, 1, 1, sway)
	tidy(im)
	return im
end

local function trunk_frame(k, g)
	local im = new(g.trunk_w, g.trunk_h)
	draw_trunk(im, k, g.foot_x, g.foot_y, k.up + 4, true)
	bed(im, k, g.foot_x, g.foot_y)
	return im
end

-- a notch in the right side of each stem, `depth` 1..3, drawn over the trunk. It reaches this many half widths
-- in from the bark. A giant is cut from two sides, so each side stops at the middle.
local DEEP = { big = { 0.4, 0.7, 1.0 }, medium = { 0.55, 1.1, 1.75 }, small = { 0.55, 1.1, 1.75 } }
local function cut_frame(k, g, size, depth)
	local im = new(g.trunk_w, g.trunk_h)
	local at = CUT[size] + 1
	local high = math.max(2, math.floor(({ 4, 6, 8 })[depth] * (k.half >= 6 and 1 or 0.6)))
	for u = at - high, at + high do
		for _, s in ipairs(stems(k, u)) do
			local half, mid = s[1], s[2]
			local deep = half * DEEP[size][depth]
			local open = deep * (1 - math.abs(u - at) / (high + 0.5))
			for v = math.floor(mid + half - open), math.ceil(mid + half) do
				if v <= mid + half and v >= mid + half - open then
					local x, y = math.floor(g.foot_x + v), g.foot_y - u - 1
					local lip = v < mid + half - open + 1.2
					local wood = u > at and "8a6a42" or "c09a62"       -- the roof of the notch is in shade
					if (u - at) % 3 == 0 and u <= at then wood = "a98450" end
					put(im, x, y, lip and hex("e0c088") or hex(wood))
					if math.abs(u - at) >= high - 0.5 then put(im, x, y, k.bark[1]) end
				end
			end
		end
	end
	return im
end

local function stump_frame(k, g, size)
	local im = new(g.trunk_w, g.trunk_h)
	local cut = CUT[size]
	draw_trunk(im, k, g.foot_x, g.foot_y, cut, false)
	for _, s in ipairs(stems(k, cut)) do
		local w, mid = s[1], s[2]
		local ry = math.max(1.6, w * 0.34)
		local cy = g.foot_y - cut
		for y = -7, 7 do
			for x = -math.ceil(w), math.ceil(w) do
				local d = math.sqrt((x / (w + 0.4)) ^ 2 + (y / ry) ^ 2)
				if d <= 1 then
					local c = "b8945e"
					if d > 0.82 then c = y < 0 and "7a5a38" or "d2ae74"
					elseif w > 5 and ((d > 0.56 and d < 0.68) or (d > 0.22 and d < 0.34)) then c = "96743f" end
					if x + y * 0.6 < -w * 0.45 and d < 0.82 then c = "caa66e" end
					put(im, math.floor(g.foot_x + mid + x), cy + y, hex(c))
				end
			end
		end
	end
	bed(im, k, g.foot_x, g.foot_y)
	return im
end

-- The part above the break, its broken end resting on the pivot (px, py), tipped by `a`. It never has roots.
local function draw_piece(im, k, cut, px, py, a, len, torn)
	local ca, sa = math.cos(a), math.sin(a)
	local w = shape(k, 20)
	for y = 0, im.height - 1 do
		for x = 0, im.width - 1 do
			local dx, dy = x + 0.5 - px, y + 0.5 - py
			local u = cut + dx * sa - dy * ca
			local v = dx * ca + dy * sa
			-- the end is rounded like the stump's top, so standing it sits on the stump with no gap
			local low = cut - math.max(1, w * 0.34) * math.sqrt(math.max(0, 1 - (v / (w + 0.5)) ^ 2))
			if u >= low and u <= len and math.abs(v) < 40 then
				local c = bark(k, v, math.max(u, cut) + 16, x, y)   -- from high enough to have no roots
				if c then
					if torn and u < low + 2 + hash(math.floor(v), 3, k.seed) * 2 then c = hex(u < low + 1.2 and "96743f" or "caa66e") end
					put(im, x, y, c)
				end
			end
		end
	end
end

-- the falling part tipped by `deg` to the right: the trunk breaks at the cut, the stump stays. 90 = lying.
local function pose_frame(k, g, size, list, deg)
	local im = new(g.pose_w, g.pose_h)
	local cut = CUT[size]
	local a = math.rad(deg)
	local t = deg / 90
	local w = shape(k, 20)
	-- the broken end slips off the stump and comes down beside it
	local px = g.pose_fx + t * t * (w + 5)
	local py = g.pose_fy - 1 - cut + t * t * (cut - w * 0.7)
	-- as it goes over, the crown draws away (and pulls in a little), so the trunk shows
	local far = (k.up - cut) * (1 + 0.45 * t * t)
	local cx = px + math.sin(a) * far
	local cy = py - math.cos(a) * far
	draw_piece(im, k, cut, px, py, a * (deg >= 90 and 0.985 or 1), cut + far + 6, deg > 12)
	local squash = deg >= 90 and 0.66 or 1 - 0.14 * t
	draw_crown(im, k, list, cx, cy, a * (k.shape == "spire" and 1 or 0.55), 1 - 0.14 * t * t, squash, 0)
	tidy(im)
	return im
end

local function leaf_mark(im, x, y, c, flip)
	put(im, x, y, c) put(im, x + 1, y, c) put(im, x + 2, y, c)
	put(im, x + 1, y - (flip and -1 or 1), c)
end

-- leaves thrown out as a big crown hits the ground: 3 frames, flying outwards and settling
local function burst_frame(k, g, n)
	local im = new(g.pose_w, g.pose_h)
	local r = rng(k.seed * 13)
	local cx, cy = g.pose_fx + k.up * 1.25, g.pose_fy - 10
	for i = 1, 150 do
		local a = r() * 2 * math.pi
		local reach = 36 + r() * 46
		local d = reach * ({ 0.72, 1.0, 1.14 })[n]
		local x = math.floor(cx + math.cos(a) * d)
		local y = math.floor(cy + math.sin(a) * d * 0.55 - ({ 16, 10, 1 })[n] * r())
		local c = k.leaves[3 + math.floor(r() * (#k.leaves - 2))]
		if n < 3 or r() < 0.6 then leaf_mark(im, x, y, c, r() > 0.5) end
	end
	for i = 1, 30 do
		local x = math.floor(cx - 68 + r() * 136)
		local y = math.floor(cy + 4 + r() * 12 - n * 2)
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

-- the soft shadow of the lying tree: its shape in black, thinning out at the edges
local function shadow_frame(g, land)
	local im = new(g.pose_w, g.pose_h)
	for y = 0, g.pose_h - 1 do
		for x = 0, g.pose_w - 1 do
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

-- ------------------------------------------------------------------ fallen dry trees
-- len and thick in art pixels, ang in degrees (screen), ends: "roots", "rings" or "break"
local LOGS = {
	{ len = 72, thick = 13, ang = -4, ends = { "roots", "break" }, seed = 201 },
	{ len = 58, thick = 11, ang = 27, ends = { "rings", "break" }, seed = 211 },
	{ len = 66, thick = 15, ang = -29, ends = { "roots", "rings" }, seed = 223 },
	{ len = 56, thick = 12, ang = 52, ends = { "break", "rings" }, seed = 227 },
}
local MOSS = ramp{"2c442c", "3c5634", "526a3e", "6c7e4a"}

-- `stage` 0 whole, 1 notched, 2 deeper, 3 cut through: one shorter piece left
local function log_frame(l, moss, stage)
	local a = math.rad(l.ang)
	local ca, sa = math.cos(a), math.sin(a)
	local half = l.len / 2
	local rad = l.thick / 2
	local W = math.ceil(math.abs(ca) * l.len + l.thick * 2.4) + 8
	local H = math.ceil(math.abs(sa) * l.len + l.thick * 2.4) + 8
	local cx, cy = W / 2, H / 2
	local im = new(W, H)
	local from, to = -half, half
	if stage == 3 then to = half * 0.25 end
	for y = 0, H - 1 do
		for x = 0, W - 1 do
			local dx, dy = x + 0.5 - cx, y + 0.5 - cy
			local s = dx * ca + dy * sa
			local v = -dx * sa + dy * ca
			local r = rad * (1 - 0.12 * (s + half) / l.len)
			local lo, hi = from, to
			local jag = hash(math.floor(v * 0.8), 7, l.seed) * 6 - 2
			if l.ends[1] == "break" then lo = lo + jag end
			if l.ends[2] == "break" or stage == 3 then hi = hi - jag end
			if s >= lo and s <= hi and math.abs(v) <= r then
				local side = v / r
				local t = 2.5 - side * 1.7 + (noise(s * 0.35, v * 1.9, 3.0, l.seed) - 0.5) * 1.6
				if side < -0.5 then t = t + 0.4 end
				if side > 0.72 then t = t - 0.8 end
				-- the long crack, and a second short one
				local crack = -rad * 0.15 + (noise(s, 0, 7.0, l.seed + 3) - 0.5) * 3.4
				if s > -half * 0.7 and s < half * 0.55 and math.abs(v - crack) < 0.75 then t = 0 end
				if s > half * 0.3 and s < half * 0.75 and math.abs(v - rad * 0.45) < 0.6 then t = t - 1.6 end
				local c = BLEACHED[math.max(1, math.min(#BLEACHED, math.floor(t + (bayer(x, y) - 0.5) * 0.6 + 0.5) + 1))]
				if (l.ends[2] == "break" or stage == 3) and s > hi - 3 then c = hex(side < 0 and "c9ac7c" or "8f7450") end
				if l.ends[1] == "break" and s < lo + 3 then c = hex(side < 0 and "b99c6e" or "7c6444") end
				if moss and side < 0.15 and noise(s, v, 5.0, l.seed + 11) > 0.56 then
					local m = math.floor(noise(s, v, 2.0, l.seed + 12) * 2 + (side < -0.45 and 2 or 1))
					c = MOSS[math.max(1, math.min(4, m + 1))]
				end
				put(im, x, y, c)
			end
		end
	end
	-- the ends
	local function rings(s)
		local ex, ey = cx + ca * s, cy + sa * s
		local r = rad * (1 - 0.12 * (s + half) / l.len)
		for y = math.floor(ey - r - 1), math.ceil(ey + r + 1) do
			for x = math.floor(ex - r - 1), math.ceil(ex + r + 1) do
				local dx, dy = x + 0.5 - ex, y + 0.5 - ey
				local u = (dx * ca + dy * sa) / (r * 0.55)
				local v = (-dx * sa + dy * ca) / r
				local d = math.sqrt(u * u + v * v)
				if d <= 1 then
					local c = "b7a684"
					if d > 0.8 then c = "6e6150" elseif (d > 0.45 and d < 0.6) or d < 0.18 then c = "8f7d5e" end
					put(im, x, y, hex(c))
				end
			end
		end
	end
	local function roots(s, out)
		local ex, ey = cx + ca * s, cy + sa * s
		local r = rng(l.seed + 40)
		local base = a + (out < 0 and math.pi or 0)
		for i = 1, 6 do
			local dir = base + ((i - 3.5) / 3.5) * 1.9 + (r() - 0.5) * 0.4
			local length = rad * (0.8 + r() * 0.7)
			local start = (r() - 0.5) * rad * 1.2
			local sx, sy = ex - sa * start, ey + ca * start
			for n = 0, math.floor(length) do
				local thick = 2.2 * (1 - n / (length + 1))
				local px, py = sx + math.cos(dir) * n, sy + math.sin(dir) * n
				for yy = -2, 2 do
					for xx = -2, 2 do
						if xx * xx + yy * yy <= thick * thick then
							put(im, math.floor(px + xx), math.floor(py + yy), BLEACHED[yy < 0 and 4 or (yy == 0 and 3 or 2)])
						end
					end
				end
			end
		end
	end
	if l.ends[1] == "rings" then rings(-half + 2) elseif l.ends[1] == "roots" then roots(-half + 2, -1) end
	if stage < 3 then
		if l.ends[2] == "rings" then rings(half - 2) elseif l.ends[2] == "roots" then roots(half - 2, 1) end
	else
		-- chips and splinters where the rest of it was
		local r = rng(l.seed + 77)
		for i = 1, 9 do
			local s = half * (0.3 + r() * 0.6)
			local v = (r() - 0.5) * l.thick
			local x, y = math.floor(cx + ca * s - sa * v), math.floor(cy + sa * s + ca * v)
			put(im, x, y, hex("c9ac7c")) put(im, x + 1, y, hex("a98a5c")) put(im, x, y + 1, hex("8f7450"))
		end
	end
	if stage == 1 or stage == 2 then
		local deep = ({ 0.45, 1.0 })[stage] * rad
		local wide = ({ 4, 6 })[stage]
		for s = -wide, wide do
			local open = deep * (1 - math.abs(s) / (wide + 0.5))
			for v = math.floor(-rad), math.floor(-rad + open + 0.5) do
				local at = s + half * 0.25
				local x, y = math.floor(cx + ca * at - sa * v), math.floor(cy + sa * at + ca * v)
				if pc.rgbaA(get(im, x, y)) > 0 then put(im, x, y, hex(v > -rad + open - 1.2 and "e0c088" or (s < 0 and "a98450" or "8a6a42"))) end
			end
		end
	end
	tidy(im)
	-- its shadow on the ground, down and to the right
	local under = new(W, H)
	for y = 0, H - 1 do
		for x = 0, W - 1 do
			if pc.rgbaA(get(im, x, y)) == 0 and (pc.rgbaA(get(im, x - 2, y - 3)) > 0 or pc.rgbaA(get(im, x - 1, y - 2)) > 0) then
				put(under, x, y, pc.rgba(8, 16, 10, 70))
			end
		end
	end
	for y = 0, H - 1 do
		for x = 0, W - 1 do
			if pc.rgbaA(get(under, x, y)) > 0 then put(im, x, y, get(under, x, y)) end
		end
	end
	return im
end

-- ------------------------------------------------------------------ small effects
local function sun_frame()
	local w, h = 140, 104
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
		local tag = spr:newTag(t[2], t[3])
		tag.name = t[1]
	end
	spr:saveAs("art/source/" .. name .. ".aseprite")
	spr:close()
end

local ATLAS_W = 2600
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
local function color(c) return string.format('Color("%02x%02x%02x")', pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c)) end

local gd = {}
for _, size in ipairs(ORDER) do
	local rows = {}
	for _, k in ipairs(KINDS[size]) do
		local g = measures(k)
		local frames = {}
		local function add(im) frames[#frames + 1] = im return pack(im) end
		local crowns, first = {}, nil
		for v = 0, 2 do
			local c = crown(k, v)
			first = first or c
			crowns[#crowns + 1] = list({ add(leaves_frame(k, g, c, 0)), add(leaves_frame(k, g, c, 1)), add(leaves_frame(k, g, c, 2)) })
		end
		local trunk = add(trunk_frame(k, g))
		local cuts = { add(cut_frame(k, g, size, 1)), add(cut_frame(k, g, size, 2)), add(cut_frame(k, g, size, 3)) }
		local stump = add(stump_frame(k, g, size))
		local poses, land = {}, nil
		for i, deg in ipairs({ 4, 10, 20, 35, 55, 75, 90 }) do      -- lean, lean, fall x4, landing
			local im = pose_frame(k, g, size, first, deg)
			poses[i] = add(im)
			if deg == 90 then land = im end
		end
		local burst, shadow = {}, "Rect2()"
		if size == "big" then
			burst = { add(burst_frame(k, g, 1)), add(burst_frame(k, g, 2)), add(burst_frame(k, g, 3)) }
			shadow = add(shadow_frame(g, land))
		end
		local n = #frames
		local tags = { { "crowns", 1, 9 }, { "trunk", 10, 10 }, { "cut", 11, 13 }, { "stump", 14, 14 }, { "fall", 15, 21 } }
		if n > 21 then tags[#tags + 1] = { "crash", 22, n } end
		save_source("tree_" .. k.name, frames, tags)
		rows[#rows + 1] = string.format('\t\t{"name": "%s", "half": %d, "up": %d, "crown": Vector2(%d, %d), "foot": Vector2(%d, %d), "pose_foot": Vector2(%d, %d),\n\t\t\t"crowns": %s,\n\t\t\t"trunk": %s, "cuts": %s, "stump": %s,\n\t\t\t"poses": %s,\n\t\t\t"burst": %s, "shadow": %s,\n\t\t\t"colors": [%s, %s, %s]},',
			k.label, k.half, k.up, k.w, k.h, g.foot_x, g.foot_y, g.pose_fx, g.pose_fy, list(crowns), trunk, list(cuts), stump, list(poses), list(burst), shadow,
			color(k.leaves[3]), color(k.leaves[5]), color(k.leaves[6]))
	end
	gd[#gd + 1] = string.format('\t"%s": [\n%s\n\t],', size, table.concat(rows, "\n"))
end

local logs, frames = {}, {}
for _, l in ipairs(LOGS) do
	local pics = {}
	for i, spec in ipairs({ { false, 0 }, { false, 1 }, { false, 2 }, { false, 3 }, { true, 0 }, { true, 1 }, { true, 2 }, { true, 3 } }) do
		local im = log_frame(l, spec[1], spec[2])
		frames[#frames + 1] = im
		pics[i] = pack(im)
	end
	local a = math.rad(l.ang)
	local first = frames[#frames - 7]
	-- the foot: the middle of the log, where it touches the ground. The ends are offsets from it.
	local fx, fy = first.width // 2, first.height // 2 + l.thick // 2
	local ex, ey = math.cos(a) * l.len / 2, math.sin(a) * l.len / 2
	logs[#logs + 1] = string.format('\t{"thick": %d, "foot": Vector2(%d, %d), "a": Vector2(%.1f, %.1f), "b": Vector2(%.1f, %.1f),\n\t\t"dry": %s,\n\t\t"moss": %s},',
		l.thick, fx, fy, -ex, -ey - l.thick / 2, ex, ey - l.thick / 2,
		list({ pics[1], pics[2], pics[3], pics[4] }), list({ pics[5], pics[6], pics[7], pics[8] }))
end
save_source("tree_fallen", frames, { { "dry", 1, 4 } })

local fx = {}
local function fxadd(im) fx[#fx + 1] = im return pack(im) end
local sun = fxadd(sun_frame())
local chips = { fxadd(chip_frame(1)), fxadd(chip_frame(2)), fxadd(chip_frame(3)), fxadd(chip_frame(4)) }
local leaf = { fxadd(falling_leaf(1)), fxadd(falling_leaf(2)), fxadd(falling_leaf(3)) }
save_source("tree_effects", fx, { { "sun", 1, 1 }, { "chips", 2, 5 }, { "leaves", 6, 8 } })

local atlas = new(ATLAS_W, cur_y + row_h)
for _, it in ipairs(atlas_items) do atlas:drawImage(it[1], Point(it[2], it[3])) end
atlas:saveAs("art/trees/trees.png")

local f = io.open("scripts/tree_art.gd", "w")
f:write("extends RefCounted\n## Made by tools/big_trees.lua. Do not edit by hand: change the script and run it again.\n")
f:write("## Sizes are in art pixels. `half` = half the stem's width, `up` = foot to the middle of the crown.\n\n")
f:write('const ATLAS := preload("res://art/trees/trees.png")\n')
f:write("# big: kapok, strangler fig, great pale, great pine. medium: sea almond, island pine, pale.\n# small: twin stem, young round, tall narrow (the small pale tree), young pine.\n")
f:write("const TREES := {\n" .. table.concat(gd, "\n") .. "\n}\n")
f:write("# fallen dry trees: the pictures are whole, notched, notched deeper, cut through\n")
f:write("const FALLEN := [\n" .. table.concat(logs, "\n") .. "\n]\n")
f:write("const SUN := " .. sun .. "\n")
f:write("const CHIPS := " .. list(chips) .. "\n")
f:write("const LEAVES := " .. list(leaf) .. "\n")
f:close()
print("ok: atlas " .. atlas.width .. "x" .. atlas.height)
