local S = stone("stone", 0.28)
local function block(x, y, z, w, d, h, yaw, moss) box(x, y, z, w, d, h, yaw or rnd(-3,3), stone("stone", moss or 0.28), 1.1) end
local function carve(x, y, z)  -- worn marks: a hooked spiral and dots, not from any real people
	local q = {}
	for _, p in ipairs{{0,0},{1,0},{2,0},{3,1},{3,2},{2,3},{1,3},{0,2},{1,1},{-2,0},{-2,4},{5,0},{5,2},{5,4}} do q[#q+1] = p end
	stamp({x, y, z}, q, "stone", 2)
end
local function courses(x0, x1, y, d, z0, rows, bh, gaps)
	for r = 0, rows - 1 do
		local x = x0 + (r % 2) * 5
		while x < x1 - 6 do
			local w = rnd(15, 26)
			w = math.min(w, x1 - x)
			if not (gaps and rnd() < gaps * (r + 1) / rows) then block(x + w/2, y, z0 + r * bh, w - 0.9, d, bh - 0.7) end
			x = x + w
		end
	end
end
local function rubble(list, s)
	for i, q in ipairs(list) do block(q[1], q[2], 0, rnd(10,18) * (s or 1), rnd(8,12) * (s or 1), rnd(6,10) * (s or 1), rnd(-45,45), 0.45) end
end
local function root(pts, r)
	for i = 1, #pts - 1 do cyl(pts[i], pts[i+1], r * (1 - (i-1)/#pts), r * (1 - i/#pts), wood("wood", 0.3), {open = i > 1}) end
end

return { w = 340, h = 320, foot = 90, d = {
function() -- stairs that end in the air
	flat(0, 16, 66, 30, "earth", 3, {thin = true})
	for i = 0, 10 do
		local x, top = -62 + i * 11, 7 + i * 7
		local z = 0
		while z < top - 7 do
			if not (i > 5 and i < 10 and z < (i == 7 and 36 or i == 8 and 36 or 22) and z >= 0 and i ~= 9) then block(x, -8, z, 12, 18, 9, 0, 0.2) end
			z = z + 9
		end
		box(x, -8, top - 7, 12.4, 21, 7, rnd(-2,2), stone("pale", 0.2), 0.7)
	end
	block(56, -8, 60, 14, 18, 8, 8)
	rubble{{66,14},{76,26},{56,30},{44,14}}
	carve(-20, 10, 14)
	root({{30,-2,58},{36,14,34},{28,18,16},{34,24,0}}, 4)
	vine({{-6,11,44},{0,13,26},{-4,14,6}}, "plant", 0.8)
	tufts({{-70,14},{-40,16},{-10,18},{20,24},{60,36},{84,28}}, 9); fern(-74, 0, 0, 18); fern(38, 26, 0, 14)
end,
function() -- a doorway with nothing behind it
	flat(0, 10, 56, 30, "earth", 3, {thin = true})
	box(0, 2, 0, 92, 34, 6, 0, S, 1.2); box(0, 22, 0, 58, 12, 3.4, 0, S, 1)
	for _, sx in ipairs{-1, 1} do
		local z = 6
		for i, h in ipairs{19, 14, 17, 13} do block(sx * (28 - i * 0.5), -4, z, 21 - i, 19, h - 0.8, rnd(-4,4), 0.24); z = z + h end
	end
	box(1, -4, 69, 82, 22, 15, 1, stone("stone", 0.4), 1.6); block(-4, -4, 84, 34, 18, 9, -4, 0.5)
	for i, x in ipairs{-24, -8, 8, 24} do carve(x, 7.5, 79) end
	carve(-28, 7, 46); carve(24, 7, 34)
	root({{-34,-4,84},{-38,6,60},{-34,8,34},{-44,14,4}}, 4.5); root({{-36,4,66},{-24,8,50},{-28,9,30}}, 2.4)
	vine({{18,7,70},{14,8,52},{17,8,40}}, "plant", 0.8); vine({{36,7,83},{40,8,64}}, "plant", 0.8)
	leaves(-30, -6, 92, 17, 11, 9, 0, "leaf", 4)
	rubble{{52,14},{62,0},{-52,26}}
	tufts({{-48,18},{-30,26},{34,28},{48,20},{-10,32},{66,10}}, 9); fern(-56, 2, 0, 19); fern(54, -14, 0, 18)
end,
function() -- a low stepped platform with an altar
	flat(0, 14, 76, 40, "earth", 3, {thin = true})
	courses(-72, 72, 22, 14, 0, 1, 11)
	for _, x in ipairs{-66, 66} do courses(x - 8, x + 8, -6, 40, 0, 1, 11) end
	box(0, -10, 0, 126, 52, 10.5, 0, stone("stone", 0.3), 1.2)
	courses(-48, 48, 6, 13, 10, 1, 11)
	box(0, -18, 10, 90, 38, 10.5, 0, stone("stone", 0.3), 1.2)
	for i = 0, 2 do box(0, 34 - i * 8, 0, 30, 9, 7 + i * 7, 0, stone("stone", 0.15), 0.9) end
	for _, x in ipairs{-18, 18} do block(x, -18, 20, 10, 18, 13) end
	box(1, -18, 33, 56, 26, 8, -3, stone("stone", 0.34), 1.2)
	flat(1, -18, 9, 6, "soot", 4, {z = 41.5, speck = 0.8})
	carve(-18, -8, 30); carve(16, -8, 30)
	for _, x in ipairs{-54, 52} do block(x, -20, 10, 13, 13, 22, 8, 0.4); block(x, -20, 32, 16, 16, 7, -10, 0.55) end
	rubble{{-82,34},{78,32},{58,42}}
	vine({{-48,16,22},{-52,26,12},{-50,32,1}}, "plant", 0.8); vine({{36,2,21},{44,18,10},{40,30,2}}, "plant", 0.8)
	tufts({{-76,30},{-40,32},{30,34},{68,32},{-20,44},{88,14},{-88,4}}, 9); fern(-84, -20, 0, 20); fern(82, -10, 0, 18)
end,
function() -- a row of leaning pillars, two fallen
	flat(0, 8, 80, 30, "earth", 3, {thin = true})
	local function pillar(x, y, h, lean, cap)
		local z, k = 0, 0
		while z < h do
			local bh = math.min(rnd(13, 20), h - z)
			box(x + lean * z, y, z, 17 - k, 16 - k, bh - 0.8, rnd(-7,7), stone("stone", 0.22), 1, {tilt = lean})
			z = z + bh; k = k + 0.7
		end
		if cap then box(x + lean * h, y, h, 24, 20, 8, rnd(-9,9), stone("stone", 0.5), 1.2) end
		block(x, y + 2, 0, 24, 22, 6, rnd(-8,8), 0.4)
		return x + lean * h
	end
	pillar(-66, -6, 74, 0.06, true); pillar(-33, -12, 86, -0.03, true); pillar(1, -10, 40, 0.02); pillar(36, -8, 78, -0.16, true); pillar(70, -4, 24, 0.05)
	cyl({-10, 26, 8}, {40, 20, 9}, 9, 8, stone("stone", 0.34), {rough = 0.04, cap = function(p, n, lv, u) return R.stone, lv - (u % 4 < 1 and 1 or 0) end})
	cyl({47, 22, 7}, {66, 32, 7}, 7.6, 7.4, stone("stone", 0.34), {rough = 0.04})
	box(-44, 26, 0, 24, 20, 8, 28, stone("stone", 0.55), 1.3)
	carve(-68, 3, 46); carve(-35, -3, 52); carve(-34, -3, 30)
	root({{36,-2,60},{22,6,30},{30,12,14},{20,20,0}}, 3.6)
	vine({{-62,3,72},{-70,5,50},{-64,6,30}}, "plant", 0.8); vine({{-30,-3,84},{-24,-1,60}}, "plant", 0.8)
	tufts({{-80,6},{-48,8},{-14,6},{14,30},{52,12},{80,8},{-30,34},{70,42}}, 9); fern(-84, -14, 0, 18); fern(14, -18, 0, 19); fern(84, 22, 0, 15)
end,
function() -- a sunken round court
	-- paved floor below the rim, rings of seats, the far wall showing
	flat(0, 0, 72, 46, "stone", 2, {rough = 0.1, speck = 0.8})
	for i = -3, 3 do line({i*19 - 4, -40, 0.5}, {i*21, 42, 0.5}, "stone", 1, 0, 1) end
	for j = -2, 2 do line({-66 + j*j*3, j*17, 0.5}, {66 - j*j*3, j*17 + 2, 0.5}, "stone", 1, 0, 1) end
	flat(-2, 0, 20, 14, "sea", 2, {rough = 0.3, rim = true, speck = 0.86, z = 0.8})
	local function ring(rx, ry, z, h, from, to, n, d, moss)
		for i = 0, n do
			local a = math.rad(from + (to - from) * i / n)
			local hh = h * rnd(0.85, 1.1)
			box(math.cos(a) * rx, math.sin(a) * ry, z, 2 * math.pi * rx * (to-from)/360 / n * 0.96, d, hh, math.deg(math.atan(math.cos(a) * rx, -math.sin(a) * ry)) + 180, stone("stone", moss), 0.8)
		end
	end
	ring(72, 48, 0, 11, 185, 355, 11, 12, 0.3)
	ring(86, 60, 0, 24, 188, 352, 13, 13, 0.4)
	for i = 0, 6 do if i % 2 == 0 then local a = math.rad(200 + i * 23); block(math.cos(a) * 94, math.sin(a) * 66, 0, 14, 13, 42 + rnd(-10,8), 0, 0.3) end end
	ring(82, 54, 0, 8, -10, 68, 6, 14, 0.4); ring(82, 54, 0, 8, 112, 190, 6, 14, 0.4)
	for i = 0, 2 do box(0, 46 + i * 7, 0, 30 + i * 3, 8, 3 + i * 1.6, 0, S, 0.8) end
	block(34, 8, 0, 18, 13, 9, 30, 0.5)
	root({{-72,-44,30},{-66,-34,14},{-52,-20,4},{-40,-10,1}}, 4.5)
	carve(-12, -54, 20); carve(12, -54, 20)
	leaves(-80, -54, 36, 20, 12, 14, 0, "leaf", 4); leaves(76, -52, 34, 16, 10, 12, 0, "bleaf", 4)
	tufts({{-90,20},{-58,44},{56,44},{90,18},{-44,12},{52,-22},{26,56},{-28,58}}, 8); fern(-96, -14, 0, 19); fern(96, -10, 0, 19)
end,
function() -- a wall with a huge half buried face
	flat(0, 22, 76, 30, "earth", 3, {thin = true})
	courses(-82, -38, -16, 20, 0, 6, 13, 0.35); courses(38, 84, -16, 20, 0, 5, 13, 0.45)
	courses(-40, 40, -30, 14, 0, 7, 13, 0.06)
	local m = stone("pale", 0.12)
	-- brow, nose, closed eyes, mouth sunk in the ground; the right cheek is broken off
	box(0, -10, 56, 74, 20, 13, -2, stone("pale", 0.45), 1.4)
	box(-20, -13, 30, 30, 15, 26, 1, m, 1.2); box(22, -13, 36, 25, 15, 20, -3, m, 1.5)
	for _, sx in ipairs{-1, 1} do
		quad({sx*31, 0, 55}, {sx*7, 0, 57}, {sx*10, 0, 40}, {sx*28, 0, 39}, plain("soot"))
		cyl({sx*29, 2, 46}, {sx*9, 2, 45}, 3.4, 3.4, m, {bend = {0, 2, 3}})
	end
	quad({-6, -2, 58}, {6, -2, 58}, {12, 12, 22}, {-12, 12, 22}, m, {bevel = true})
	tri({-6, -2, 58}, {-12, 12, 22}, {-13, -5, 22}, m); tri({6, -2, 58}, {13, -5, 22}, {12, 12, 22}, plain("pale", -2))
	quad({-12, 12, 22}, {12, 12, 22}, {11, -2, 17}, {-11, -2, 17}, plain("stone", -2))
	box(-2, -9, 0, 50, 16, 9, 0, m, 1)
	cyl({-21, 3, 17}, {19, 3, 15}, 3.4, 3.4, m); quad({-19, 2, 14}, {17, 2, 13}, {13, 2, 5}, {-15, 2, 6}, plain("soot")); cyl({-15, 4, 5}, {13, 4, 4}, 2.6, 2.6, m)
	root({{34,-14,82},{40,-4,60},{46,2,44},{44,8,20},{52,16,0}}, 4.6); root({{46,2,44},{36,4,36},{38,8,22}}, 2.4)
	for i = 0, 5 do rock(-40 + i * 17 + rnd(-6,6), 20 + rnd(-3,8), -1, rnd(9,14), 8, rnd(3,6), stone("stone", 0.6), i + 3, 9) end
	leaves(-52, -20, 86, 20, 10, 9, 0, "leaf", 4)
	vine({{-40,-8,70},{-44,-6,48},{-42,-4,30}}, "plant", 0.8)
	rubble{{58,24},{70,12},{-66,26}}
	tufts({{-78,6},{-54,18},{-24,20},{4,24},{28,26},{52,30},{80,4}}, 10); fern(-88, 8, 0, 19); fern(86, 20, 0, 17)
end,
}}
