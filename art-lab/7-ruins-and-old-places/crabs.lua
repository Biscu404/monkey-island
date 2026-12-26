local function wet(r, weedy) return function(p, n, lv, u, v)
	local m = noise(p.x, p.y, p.z, 4)
	if m > 0.68 then lv = lv - 1 elseif m < 0.25 then lv = lv + 1 end
	if weedy and p.z < 6 + noise(p.x, p.y, 0, 5) * 6 and noise(p.x, p.y, p.z, 3) > 0.45 then return R.leaf, math.max(1, lv) end
	if p.z < 3 then lv = lv - 1 end
	return R[r or "stone"], lv end end
local function foam(x, y, rx, ry) flat(x, y, rx, ry, "sand", 2, {thin = true, speck = 0.9});
	for i = 0, 36 do local a = i / 36 * 6.283; if noise(i, x, y, 3) > 0.45 then flat(x + math.cos(a)*rx*1.02, y + math.sin(a)*ry*1.02, 2.6, 1.2, "foam", 3, {z = 0.2}) end end end
local function hole(x, y, z) flat(x, y, 3, 1.8, "soot", 1, {z = z, rough = 0.3, speck = 2}); stamp({x - 2, y + 2, z}, {{0,0},{1,0},{2,0},{3,0}}, "stone", 4) end
local function pool(x, y, rx, ry, z)
	flat(x, y, rx, ry, "sea", 2, {z = z, rim = true, rough = 0.6, speck = 0.82})
	flat(x - rx*0.3, y - ry*0.25, rx*0.3, ry*0.2, "foam", 1, {z = z + 0.3, rough = 0.4})
end
local function shell(x, y, z) stamp({x, y, z}, {{0,0},{1,0},{2,0},{1,-1},{0,1},{2,1}}, "coral", 4); stamp({x, y, z}, {{1,1},{1,0}}, "coral", 3) end
local function crab(x, y, z)
	stamp({x, y, z}, {{0,0},{1,0},{2,0},{3,0},{1,-1},{2,-1},{1,1},{2,1}}, "red", 4)
	stamp({x, y, z}, {{-1,1},{-2,2},{4,1},{5,2},{-1,-1},{4,-1},{-2,-2},{5,-2}}, "red", 3)
	stamp({x, y, z}, {{1,-2},{2,-2}}, "soot", 1)
end
local function weed(x, y, z, n) for i = 1, n or 4 do
	local x0, y0 = x + rnd(-6, 6), y + rnd(-2, 2)
	line({x0, y0, z}, {x0 + rnd(-5,5), y0 + rnd(2,7), 0}, rnd() < 0.5 and "leaf" or "plant", rnd() < 0.5 and 3 or 4, -2, 2, 3) end end

return { w = 200, h = 180, foot = 60, d = {
function() -- flat shelf full of holes
	foam(0, 6, 52, 24)
	rock(-6, 0, 0, 40, 22, 15, wet("stone", true), 11, 18)
	rock(24, 6, 0, 24, 17, 10, wet("stone", true), 4, 14)
	for _, q in ipairs{{-28,4,13},{-12,-6,15},{-6,10,14},{10,0,13},{20,12,9},{32,2,9},{-20,14,11}} do hole(q[1], q[2], q[3]) end
	pool(-18, 2, 8, 4, 16)
	crab(-20, -2, 16); crab(16, 18, 9); shell(34, 22, 1); shell(-40, 22, 1)
	weed(-30, 18, 9); weed(20, 18, 7, 3)
end,
function() -- boulders around one tide pool
	foam(0, 6, 50, 28)
	rock(-28, -12, 0, 19, 14, 23, wet("stone"), 3, 14); rock(4, -20, 0, 17, 12, 18, wet("stone"), 8, 13); rock(30, -10, 0, 17, 13, 27, wet("wet"), 21, 14)
	rock(-38, 8, 0, 13, 11, 13, wet("stone", true), 6, 11); rock(38, 12, 0, 13, 11, 11, wet("stone", true), 16, 11)
	pool(0, 6, 26, 15, 1)
	rock(-22, 24, 0, 13, 8, 8, wet("stone", true), 31, 10); rock(2, 28, 0, 11, 7, 6, wet("stone", true), 2, 10); rock(24, 26, 0, 14, 8, 8, wet("stone", true), 12, 10)
	shell(-8, 10, 2); shell(12, 2, 2); crab(8, 12, 2); crab(-30, -2, 20)
	stamp({-4, 2, 2}, {{0,0},{1,0},{2,0},{3,0},{4,-1},{4,1},{-1,0}}, "cream", 3)
	weed(-38, 16, 10, 3); weed(30, 30, 6, 3)
end,
function() -- a ridge like a spine
	yaw(14)
	foam(0, 4, 58, 16)
	local hs = {9, 16, 26, 34, 29, 23, 15, 8}
	for i, h in ipairs(hs) do
		local x = -49 + i * 11
		rock(x + 3, rnd(-3,3), -2, 7.5, 9, h, wet(i % 3 == 0 and "wet" or "stone", true), i * 5 + 2, 9)
		rock(x, 6, 0, 8, 8, h * 0.35, wet("stone", true), i + 40, 9)
	end
	hole(-14, 11, 11); hole(16, 13, 8); pool(-32, 15, 8, 4, 0.8)
	crab(-2, 14, 9); crab(30, 18, 1); shell(40, 15, 1)
	weed(-10, 12, 10); weed(22, 10, 8, 3)
end,
function() -- stacked slabs with dark gaps
	foam(0, 8, 48, 22)
	local function slab(x, y, z, w, d, h, a, r, weedy) box(x, y, z, w, d, h, a, wet(r, weedy), 2.6) end
	quad({-30, 4, 34}, {24, 4, 34}, {24, 6, 0}, {-30, 6, 0}, plain("soot", -2))
	slab(-4, -2, 0, 72, 34, 8, 3, "stone", true)
	slab(-30, 0, 9, 18, 24, 7, -8, "wet"); slab(22, -2, 9, 20, 24, 7, 10, "wet")
	slab(-6, -3, 16, 62, 30, 7, -6, "stone")
	slab(-18, -6, 23, 14, 18, 6, 14, "wet"); slab(14, -6, 23, 16, 18, 6, -10, "wet")
	slab(0, -8, 29, 46, 24, 6, 8, "stone")
	slab(36, 12, 0, 22, 18, 7, 28, "stone", true); slab(-40, 14, 0, 16, 14, 6, -20, "stone", true)
	crab(-14, 14, 10); crab(6, 12, 24); crab(34, 18, 8); pool(-4, -8, 9, 5, 36)
	weed(-24, 16, 8); weed(16, 16, 9, 3); shell(20, 30, 1)
end,
function() -- coral rock, pale and sharp
	foam(0, 6, 46, 22)
	rock(0, 0, 0, 34, 20, 14, stone("coral"), 7, 22)
	for i, q in ipairs{{-26,-4,24},{-14,-10,34},{0,-6,27},{13,-12,39},{26,-2,22},{-6,6,19},{18,8,17},{-22,10,14},{32,10,12}} do
		cyl({q[1], q[2], 4}, {q[1] + rnd(-7,7), q[2] + rnd(-4,4), q[3]}, rnd(5,7), 0.8, function(p, n, lv, u, v)
			if noise(p.x, p.y, p.z, 2.2) > 0.68 then lv = lv - 2 end
			if p.z < 9 then return R.sand, lv - 1 end
			return R.coral, lv end, {rough = 0.45})
	end
	for i = 0, 7 do
		local x, y = rnd(-30, 30), rnd(8, 18)
		rock(x, y, 1, rnd(4,7), 4, rnd(3,6), stone("coral"), i + 90, 12)
		hole(x, y + 3, 4)
	end
	pool(-30, 18, 9, 4, 0.8); crab(4, 22, 6); crab(-18, 16, 9); shell(36, 20, 1); shell(14, 26, 1)
	weed(28, 14, 6, 3)
end,
function() -- a rock with an arch and seaweed
	foam(0, 6, 50, 22)
	rock(-30, -2, 0, 11, 13, 36, wet("stone", true), 5, 12)
	rock(29, 0, 0, 10, 12, 33, wet("stone", true), 18, 12)
	cyl({-32, -2, 30}, {-10, -3, 46}, 9, 7, wet("stone"), {rough = 0.35})
	cyl({-10, -3, 46}, {14, -3, 45}, 7, 7, wet("stone"), {rough = 0.35})
	cyl({14, -3, 45}, {31, -1, 27}, 7, 9, wet("stone"), {rough = 0.35})
	rock(-8, -4, 50, 11, 8, 7, wet("wet"), 9, 10)
	rock(38, 14, 0, 12, 9, 9, wet("stone", true), 2, 10); rock(-40, 14, 0, 10, 8, 7, wet("stone", true), 44, 10)
	pool(2, 14, 14, 7, 0.6)
	for _, x in ipairs{-16, -9, 8, 15} do
		local z = 42 - math.abs(x) * 0.2
		line({x, 9, z}, {x + rnd(-3,3), 10, z - rnd(7, 17)}, rnd() < 0.5 and "leaf" or "plant", 3, 0, 2, 3)
	end
	weed(-30, 12, 14); weed(26, 12, 12, 3)
	crab(-28, 14, 14); crab(10, 18, 1); shell(-10, 24, 1); hole(26, 12, 14)
end,
}}
