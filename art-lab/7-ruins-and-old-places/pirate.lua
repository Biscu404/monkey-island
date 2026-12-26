local function stakes(x0, y0, x1, y1, h, miss, lean)
	local n = math.floor(math.sqrt((x1-x0)^2 + (y1-y0)^2) / 8.4)
	for i = 0, n do
		local t = i / math.max(1, n)
		local x, y = x0 + (x1-x0)*t, y0 + (y1-y0)*t
		local q = rnd()
		if q > (miss or 0.12) then
			local hh = h * rnd(0.72, 1.12) * (q < 0.25 and 0.5 or 1)
			cyl({x, y, 0}, {x + rnd(-2,2) + (lean or 0), y + rnd(-2,2), hh}, 4.3, 3.4, wood(i % 3 == 0 and "dwood" or "wood", y > 20 and 0.12 or 0.08), {broken = 6})
		end
	end
end
local function wall(x0, y, x1, h, jag, moss, z0)
	local z = z0 or 0
	local row = 0
	while z < h do
		local x = x0 + (row % 2) * 6
		local bh = rnd(8, 11)
		while x < x1 - 4 do
			local bw = rnd(11, 19)
			local top = h - (jag or 0) * noise(x, y, 0, 17) * 2
			if z < top then box(x + bw/2, y, z, math.min(bw, x1 - x) - 0.8, 13, bh - 0.6, rnd(-4,4), stone("stone", moss or 0.25), 0.9) end
			x = x + bw
		end
		z = z + bh; row = row + 1
	end
end
local function side(x, y0, y1, h, jag)
	local y = y0
	while y < y1 do
		local z = 0
		local top = h - (jag or 0) * noise(x, y, 0, 15) * 2
		while z < top do box(x, y + 6, z, 13, 11, 8.6, rnd(-4,4), stone("stone", 0.25), 0.9); z = z + 9 end
		y = y + 11.6
	end
end
local function door(x, y, w, h)
	quad({x-w/2, y, h}, {x+w/2, y, h}, {x+w/2, y, 0}, {x-w/2, y, 0}, plain("soot", -2))
end
local function tower(x, y, h, broken)
	for _, q in ipairs{{-20,-14},{20,-14},{-20,14},{20,14}} do
		cyl({x+q[1]*1.15, y+q[2]*1.15, 0}, {x+q[1]*0.85, y+q[2]*0.85, h}, 3.6, 3, wood("dwood", 0.12))
	end
	line({x-22, y+16, 8}, {x+19, y+13, h-10}, "wood", 3, 0, 2, 4)
	line({x+22, y+16, 8}, {x-19, y+13, h-10}, "wood", 3, 0, 2, 4)
	box(x, y, h, 48, 36, 4, 0, wood("wood", 0.15), 0.6)
	for i = 0, 6 do
		if not (broken and (i == 2 or i == 3)) then
			local px = x - 21 + i * 7
			plank({px, y+17, h+4}, {px + rnd(-1,1), y+17, h+17 + rnd(-3,3)}, 5.6, wood(i % 2 == 0 and "dry" or "wood"))
		end
	end
	cyl({x-22, y-16, h}, {x-22, y-16, h+36}, 2, 1.8, wood("dwood")); cyl({x+22, y-16, h}, {x+22, y-16, h+31}, 2, 1.8, wood("dwood"), {broken = 4})
	quad({x-26, y-20, h+38}, {x+6, y-20, h+43}, {x+4, y+2, h+34}, {x-28, y+2, h+28}, cloth("canvas", 0.3, 4), {sag = 3})
end
local function rags(x, y, z, w, h, r, s)
	quad({x, y, z}, {x+w, y, z-2}, {x+w-2, y+2, z-h}, {x, y+1, z-h+3}, cloth(r, 0.36, s))
end
local function cannon(x, y, dx, dy)
	local m = rusty("steel", 0.42)
	for _, s in ipairs{-1, 1} do
		local ox, oy = -dy * s * 9, dx * s * 9
		cyl({x + ox - 1.5*-dy*s, y + oy, 7}, {x + ox + 2.5*-dy*s, y + oy, 7}, 7, 7, wood("dwood"))
	end
	box(x - dx*4, y - dy*4, 5, 17, 12, 7, math.deg(math.atan(dy, dx)), wood("wood"), 0.6)
	cyl({x - dx*14, y - dy*14, 13}, {x + dx*20, y + dy*20, 18}, 6, 4.4, m)
	cyl({x + dx*18, y + dy*18, 17.8}, {x + dx*21, y + dy*21, 18.2}, 5.6, 5.6, m, {cap = function() return R.soot, 1 end})
end

return { w = 400, h = 340, foot = 100, d = {
function() -- broken palisade ring with one standing tower
	flat(0, 4, 92, 52, "earth", 3, {thin = true})
	stakes(-96, -44, 40, -56, 40, 0.14)
	stakes(-112, 8, -96, -40, 38, 0.1)
	stakes(96, -44, 112, 10, 34, 0.3)
	tower(54, -34, 62, true)
	stakes(-110, 16, -74, 52, 34, 0.15)
	stakes(-72, 54, -20, 62, 30, 0.2)
	stakes(34, 62, 76, 50, 28, 0.3)
	stakes(84, 46, 110, 20, 30, 0.2)
	for i = 0, 3 do cyl({14 + i * 7, 48 + i * 7, 3}, {44 + i * 9, 58 + i * 3, 3}, 3.6, 3.2, wood("wood", 0.3)) end
	crate(-58, -16, 17, 10); barrel(-36, -24, 0, 8, 21); barrel(-70, 8, 0, 8, 20, 4)
	firering(-8, 8, 13)
	tufts({{-104,22},{-70,62},{-30,68},{40,68},{82,54},{104,26},{-90,-34},{30,-40},{74,-14}}, 9)
	fern(-106, 34, 0, 20); fern(104, 40, 0, 18); vine({{34,-20,62},{38,-18,40},{36,-16,18}}, "plant", 0.8)
end,
function() -- stone walls and a gate hanging from one hinge
	flat(0, 30, 70, 34, "earth", 3, {thin = true})
	wall(-112, -40, 112, 30, 12, 0.3)
	side(-108, -36, 22, 40, 12); side(108, -36, 22, 34, 13)
	wall(-114, 26, -30, 50, 9, 0.3); wall(30, 26, 114, 46, 14, 0.35)
	for _, x in ipairs{-28, 28} do box(x, 27, 0, 15, 17, 62, 0, stone("stone", 0.15), 1.2); box(x, 27, 62, 19, 20, 7, 0, stone("stone", 0.4), 1.2) end
	cyl({-30, 30, 61}, {30, 28, 63}, 4.5, 4.5, wood("dwood", 0.3))
	for i = 0, 4 do
		local x = -20 + i * 6.3
		plank({x, 36, 52 - i * 7}, {x + 7, 38, 6 - i * 1.4}, 5.8, wood(i % 2 == 0 and "wood" or "dry"))
	end
	line({-22, 39, 42}, {8, 41, 18}, "steel", 3, 0, 2, 3); line({-19, 40, 17}, {12, 42, 2}, "rust", 3, 0, 2, 3)
	rags(-94, 33, 44, 16, 24, "red", 3)
	for i = 0, 7 do rock(rnd(36, 90), rnd(40, 58), 2, rnd(4,8), rnd(4,6), rnd(3,6), stone("stone", 0.3), i + 60, 9) end
	tufts({{-100,36},{-70,38},{-36,40},{34,42},{100,36},{64,62},{-58,54},{20,50}}, 9)
	fern(-112, 40, 0, 20); leaves(-104, 30, 42, 12, 6, 13, 70, "leaf", 4); vine({{60,34,42},{54,34,22},{62,36,4}}, "plant", 0.8)
end,
function() -- huts around a burnt mast used as a flag pole
	flat(0, 8, 90, 50, "earth", 3, {thin = true})
	local function hut(x, y, w, h, s, fallen)
		for i = 0, math.floor(w / 7) do
			local px = x - w/2 + i * 7
			plank({px, y, 0}, {px + rnd(-1,1), y, h + rnd(-3,2)}, 6.4, wood(i % 3 == 0 and "drift" or "wood"), 2)
		end
		door(x + s * 8, y + 1, 17, h - 7)
		quad({x-w/2-6, y-32, h+24}, {x+w/2+4, y-32, h+22}, {x+w/2+8, y+6, h - (fallen and 18 or 1)}, {x-w/2-8, y+6, h-2}, function(p, n, lv, u, v)
			if noise(u, v, s, 7) > 0.73 then return nil end
			if math.floor(v + noise(u, 0, s, 3) * 3) % 7 == 0 then lv = lv - 1 end
			if noise(u * 3, v * 0.4, s, 2) > 0.66 then lv = lv - 1 elseif noise(u * 3, v * 0.4, s + 1, 2) > 0.68 then lv = lv + 1 end
			return R.dry, lv end, {sag = 5})
	end
	hut(-70, -16, 54, 34, 1); hut(68, -24, 46, 32, -1, true)
	cyl({0, -14, 0}, {3, -14, 112}, 6, 3.4, function(p, n, lv) if p.z > 62 or noise(p.x, p.y, p.z, 7) > 0.62 then return R.soot, lv end return R.wood, lv - 1 end, {broken = 9})
	cyl({-32, -12, 90}, {34, -14, 82}, 2.6, 2.2, wood("dwood"), {broken = 4})
	quad({4, -10, 102}, {40, -8, 96}, {34, -8, 76}, {4, -9, 80}, cloth("red", 0.4, 12), {sag = -3})
	line({2, -12, 106}, {-52, 20, 0}, "dry", 3, 4, 1); line({2, -12, 108}, {60, 16, 0}, "dry", 3, 4, 1)
	rags(-30, -10, 89, 12, 22, "canvas", 5)
	for i = 0, 6 do local a = i * 0.9; rock(math.cos(a) * 12, -14 + math.sin(a) * 9, 2, 5, 4, 4, stone("stone"), i + 9, 8) end
	hut(-44, 34, 40, 22, -1, true)
	firering(22, 30, 14); barrel(52, 24, 0, 8, 21); crate(70, 40, 16, -15, true); crate(-4, 46, 13, 30)
	tufts({{-98,-8},{-70,40},{-20,42},{44,-18},{94,-14},{84,44},{8,60},{-90,22}}, 9)
	fern(-104, 12, 0, 20); fern(96, 16, 0, 19); vine({{-96,-12,34},{-88,-10,16},{-92,-6,2}}, "plant", 0.8)
end,
function() -- cannons pointing inland, behind an earth bank
	flat(0, 10, 96, 48, "earth", 3, {thin = true})
	for i = 0, 11 do
		local x = -104 + i * 19
		rock(x, 38 + math.sin(i * 1.7) * 6 - (x / 40)^2, 0, rnd(14,18), rnd(10,13), rnd(12,19), function(p, n, lv)
			if noise(p.x, p.y, p.z, 6) > 0.52 then return R.plant, lv - 1 + (noise(p.x,p.y,p.z,2) > 0.6 and 1 or 0) end
			return R.earth, lv end, i + 70, 14)
	end
	stakes(-106, -46, -40, -56, 44, 0.35, -5); stakes(30, -54, 100, -44, 36, 0.45, 6)
	cannon(-64, -2, -0.35, -0.94); cannon(2, -8, 0.1, -1); cannon(64, 0, 0.5, -0.86)
	for _, q in ipairs{{-34,8},{-26,10},{-30,3},{34,6},{40,12}} do rock(q[1], q[2], 3, 3.6, 3.6, 3.6, plain("steel", -1), 2, 30) end
	barrel(-88, 14, 0, 8, 21); barrel(94, 14, 0, 8, 21, 3); crate(24, 22, 15, 12)
	cyl({-6, -56, 0}, {-10, -58, 82}, 3, 2.2, wood("dwood"))
	quad({-10, -57, 80}, {24, -55, 72}, {18, -55, 56}, {-9, -56, 60}, cloth("red", 0.4, 2), {sag = -3})
	tufts({{-96,56},{-50,58},{-10,60},{30,56},{76,54},{102,34},{-80,-20},{46,-26}}, 10)
	fern(-112, 22, 0, 20); fern(112, 8, 0, 17); vine({{58,6,22},{72,12,10},{80,22,2}}, "plant", 0.8)
end,
function() -- a fort eaten by one giant tree
	flat(0, 14, 96, 46, "earth", 3, {thin = true})
	wall(-108, -12, -34, 54, 15, 0.45); wall(40, -16, 110, 42, 18, 0.45)
	side(-104, -8, 34, 34, 12)
	local bark = wood("wood", 0.22)
	cyl({2, -18, 0}, {-4, -28, 120}, 30, 21, function(p, n, lv, u, v)
		local r, l = bark(p, n, lv, u, v)
		if math.sin(v * 0.42 + noise(u, v, 1, 14) * 5) > 0.72 then l = l - 1 end
		return r, l end, {rough = 0.18, broken = 26})
	for i, q in ipairs{{-76,14,0},{-58,40,0},{-18,44,0},{26,42,0},{66,30,0},{86,2,0},{-34,26,0}} do
		cyl({q[1]*0.18, -12, 48 - i % 3 * 8}, {q[1]*0.55, q[2]*0.5-4, 20}, 10, 7, bark)
		cyl({q[1]*0.55, q[2]*0.5-4, 20}, {q[1], q[2], 1}, 7, 3, bark)
	end
	for i = 0, 7 do box(rnd(-80, -36), rnd(2, 30), 0, rnd(10,17), 11, rnd(7,10), rnd(-40,40), stone("stone", 0.5), 1.4) end
	box(50, 4, 16, 16, 13, 10, 24, stone("stone", 0.3), 1); box(-28, -2, 44, 15, 13, 9, -20, stone("stone", 0.3), 1)
	quad({-9, 10, 36}, {10, 12, 34}, {13, 16, 0}, {-11, 15, 0}, plain("soot", -2))
	cannon(76, 24, 0.9, 0.4)
	leaves(-4, -34, 140, 58, 28, 34, 620, "leaf", 5); leaves(-48, -24, 112, 26, 16, 18, 180, "leaf", 5); leaves(46, -28, 118, 30, 18, 20, 220, "bleaf", 5)
	vine({{-40,-10,110},{-36,4,70},{-38,8,44}}, "plant", 0.6); vine({{38,-12,112},{34,6,66}}, "plant", 0.6); vine({{-100,-4,50},{-90,-2,30},{-94,0,8}}, "plant", 0.8)
	tufts({{-92,42},{-50,50},{-4,56},{48,50},{96,28},{-110,10},{70,-4}}, 10)
	fern(-106, 34, 0, 21); fern(104, -8, 0, 20); fern(16, 48, 0, 13)
end,
function() -- half dug into the hillside, dark doorway with beams
	flat(0, 36, 60, 30, "earth", 3, {thin = true})
	local function hill(p, n, lv)
		local m = noise(p.x, p.y, p.z, 9) * 0.7 + noise(p.x, p.y, p.z, 3) * 0.3
		if n.z > 0.2 and m > 0.34 or m > 0.64 then return R.leaf, lv + (noise(p.x,p.y,p.z,2) > 0.6 and 1 or 0) end
		return R.earth, lv - 1 end
	rock(0, -44, 0, 104, 48, 82, hill, 5, 30)
	rock(-72, -14, 0, 42, 30, 40, hill, 8, 20); rock(74, -18, 0, 38, 28, 46, hill, 9, 20)
	quad({-24, 8, 52}, {24, 8, 52}, {26, 12, 0}, {-26, 12, 0}, plain("soot", -3))
	for _, x in ipairs{-27, 27} do cyl({x, 14, 0}, {x*0.94, 11, 54}, 5.5, 4.8, wood("wood", 0.15)) end
	cyl({-36, 13, 55}, {35, 12, 58}, 6, 5.6, wood("wood", 0.3))
	cyl({-27, 15, 34}, {-14, 14, 53}, 2.8, 2.8, wood("dwood")); cyl({27, 15, 34}, {14, 14, 53}, 2.8, 2.8, wood("dwood"))
	for i = 0, 5 do plank({-38 + i*13, 16, 61}, {-40 + i*14, 9, 74 + rnd(-5,4)}, 10, wood(i % 2 == 0 and "drift" or "wood", 0.3)) end
	for i = 0, 2 do box(0, 22 + i*9, 0, 46 - i*3, 8, 7 - i*2.6, rnd(-3,3), stone("stone", 0.25), 1) end
	wall(-90, 16, -36, 26, 10, 0.4); wall(36, 14, 82, 20, 9, 0.4)
	cyl({-42, 20, 0}, {-42, 20, 34}, 1.8, 1.6, wood("dwood")); rock(-42, 20, 38, 3.4, 3, 4, plain("fire"), 3, 8)
	barrel(48, 34, 0, 8, 21); crate(66, 26, 15, -18); cannon(-70, 40, -0.4, 0.92)
	vine({{-18,10,82},{-20,16,54},{-18,16,36}}, "plant", 0.7); vine({{14,10,78},{18,15,56},{16,15,44}}, "plant", 0.7); vine({{52,-4,60},{62,8,30}}, "plant", 0.7)
	leaves(-58, -34, 70, 26, 18, 18, 190, "leaf", 5); leaves(56, -36, 66, 24, 16, 16, 150, "bleaf", 5)
	tufts({{-96,32},{-54,36},{-30,30},{32,34},{88,22},{58,48},{-6,52}}, 10)
	fern(-98, 14, 0, 20); fern(96, 6, 0, 20)
end,
}}
