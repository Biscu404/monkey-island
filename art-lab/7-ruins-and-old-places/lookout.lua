local function ladder(a, b, w, miss, rope)
	for _, s in ipairs{-1, 1} do
		if rope then line({a[1] + s*w/2, a[2], a[3]}, {b[1] + s*w/2, b[2], b[3]}, "dry", 4, 0, 1, 3)
		else cyl({a[1] + s*w/2, a[2], a[3]}, {b[1] + s*w/2, b[2], b[3]}, 1.5, 1.5, wood("wood")) end
	end
	local n = math.floor((b[3] - a[3]) / 7)
	for i = 1, n do
		local t = i / (n + 1)
		if not (miss and miss[i]) then
			local x, y, z = a[1] + (b[1]-a[1])*t, a[2] + (b[2]-a[2])*t, a[3] + (b[3]-a[3])*t
			cyl({x - w/2 - 1, y + 2, z + rnd(-0.8,0.8)}, {x + w/2 + 1, y + 2, z + rnd(-0.8,0.8)}, 1.3, 1.3, wood("dry"))
		end
	end
end
local function deck(x, y, z, w, d, holes)
	for i = 0, math.floor(w / 6) - 1 do
		local px = x - w/2 + i * 6 + 3
		if not (holes and holes[i]) then plank({px, y - d/2, z}, {px + rnd(-0.6,0.6), y + d/2 + rnd(-3,3), z}, 5.6, wood(i % 3 == 0 and "drift" or "wood", 0.12), 2.6) end
	end
	cyl({x - w/2, y + d/2 - 2, z - 3}, {x + w/2, y + d/2 - 2, z - 3}, 2.2, 2.2, wood("dwood"))
end
local function rail(x, y, z, w, h, gaps)
	local px = {}
	for i = 0, 4 do
		local xx = x - w/2 + i * w/4
		cyl({xx, y, z}, {xx + rnd(-1,1), y, z + h + rnd(-2,2)}, 1.3, 1.2, wood("wood"))
		if i > 0 and not (gaps and gaps[i]) then line({xx - w/4, y + 1, z + h - 1}, {xx, y + 1, z + h - 1}, "dry", 4, 1.5, 2, 3) end
	end
end
local function basket(x, y, z)
	for i = 0, 6 do local a = i / 7 * 6.283; line({x + math.cos(a)*5, y + math.sin(a)*4, z}, {x + math.cos(a)*9, y + math.sin(a)*7, z + 12}, "steel", 2, 0, 2, 2) end
	for _, q in ipairs{{z + 5, 7}, {z + 12, 9}} do
		for i = 0, 15 do local a, b = i / 16 * 6.283, (i+1) / 16 * 6.283; line({x + math.cos(a)*q[2], y + math.sin(a)*q[2]*0.75, q[1]}, {x + math.cos(b)*q[2], y + math.sin(b)*q[2]*0.75, q[1]}, "rust", 3, 0, 1, 2) end
	end
	cyl({x-6, y, z+7}, {x+5, y+2, z+14}, 2, 2, plain("soot")); cyl({x+5, y-2, z+6}, {x-4, y+1, z+13}, 1.8, 1.8, plain("soot"))
end
local function base(w) for i = 0, 7 do tuft(rnd(-w, w), rnd(4, 18), 8, "plant") end; fern(-w, 8, 0, 16); fern(w, -4, 0, 14) end

return { w = 240, h = 340, foot = 60, d = {
function() -- rope ladder to a platform on a trunk
	cyl({0, -8, 0}, {2, -10, 118}, 12, 8, wood("wood", 0.2), {rough = 0.14, broken = 10})
	for i = 0, 5 do local a = i * 1.1; cyl({math.cos(a)*8, -8 + math.sin(a)*6, 12}, {math.cos(a)*24, -8 + math.sin(a)*16, 0}, 5, 2, wood("wood", 0.3)) end
	for _, s in ipairs{-1, 1} do cyl({s*3, 0, 60}, {s*26, 8, 90}, 2.6, 2.4, wood("dwood")) end
	deck(0, 4, 92, 62, 36, {[7] = true})
	rail(0, -13, 93, 58, 16); rail(0, 22, 93, 58, 13, {[3] = true})
	quad({-30, -18, 136}, {8, -20, 144}, {4, 0, 126}, {-34, 2, 118}, cloth("canvas", 0.3, 5), {sag = 3})
	cyl({-27, -14, 93}, {-29, -16, 137}, 1.6, 1.4, wood("dwood"))
	ladder({15, 40, 0}, {15, 23, 90}, 14, {[4] = true}, true)
	cyl({24, 30, 2}, {34, 36, 3}, 3, 3, wood("dry"))
	vine({{-10,4,88},{-8,6,60},{-11,8,36}}, "plant", 0.8); vine({{-28,20,90},{-31,21,70}}, "plant", 0.8)
	leaves(14, -14, 126, 17, 10, 12, 0, "leaf", 4)
	base(30)
end,
function() -- leaning tower of driftwood and ship planks
	local lean = 0.14
	local function at(x, y, z) return {x + lean * z, y, z} end
	for _, q in ipairs{{-26,-16},{24,-16},{-26,16},{24,16}} do cyl(at(q[1], q[2], 0), at(q[1]*0.62, q[2]*0.7, 100), 3.6, 2.8, wood("drift", 0.1)) end
	for i, z in ipairs{14, 40, 68} do
		local w = 26 - z * 0.1
		line(at(-w, 16, z), at(w - 4, 15, z + 24), "drift", 3, 0, 2, 5); line(at(w - 4, 16, z), at(-w, 15, z + 22), "wood", 3, 0, 2, 5)
		plank(at(-w - 2, 17, z), at(w, 17, z + rnd(-4,4)), -5, wood(i == 2 and "wood" or "drift", 0.1))
	end
	for i = 0, 3 do plank(at(-20, -15, 46 + i*7), at(16 - i*4, -14, 46 + i*7), -6, wood(i % 2 == 0 and "dry" or "wood")) end
	local w = wood("wood", 0.1)
	deck(lean*100, 0, 101, 54, 36, {[5] = true})
	rail(lean*100, -16, 102, 50, 14, {[2] = true}); rail(lean*100, 17, 102, 50, 10, {[1] = true, [4] = true})
	cyl(at(16, -12, 100), at(20, -12, 140), 1.8, 1.4, wood("dwood"))
	quad(at(20, -11, 140), at(46, -10, 133), at(40, -10, 119), at(20, -11, 124), cloth("red", 0.36, 7), {sag = -3})
	ladder({-10, 36, 0}, at(-6, 18, 98), 12, {[5] = true, [6] = true})
	plank({30, 26, 2}, {52, 36, 3}, 7, wood("drift", 0.2)); plank({34, 36, 1}, {50, 24, 6}, 6, wood("wood"))
	vine({at(-22,17,68), at(-20,19,44), at(-24,20,20)}, "plant", 0.8)
	base(34)
end,
function() -- stone cairn tower with an iron fire basket
	local m = stone("stone", 0.25)
	local z, ring = 0, 0
	while z < 82 do
		local r = 27 - z * 0.17
		local n = math.floor(r * 0.36)
		for i = 0, n - 1 do
			local a = i / n * 6.283 + ring * 0.45
			rock(math.cos(a) * r * 0.72, math.sin(a) * r * 0.55, z + 4, rnd(8,11), rnd(7,9), rnd(5.5,7), stone(ring % 3 == 1 and "pale" or "stone", 0.22), ring * 13 + i, 11)
		end
		z = z + 9.6; ring = ring + 1
	end
	rock(0, 0, z + 1, 19, 14, 6, m, 77, 10)
	yaw(0); basket(0, 0, z + 9)
	for i = 0, 5 do rock(rnd(-44, 44), rnd(14, 30), 2, rnd(5,9), rnd(4,7), rnd(3,6), stone("stone", 0.4), i + 50, 9) end
	for i = 0, 2 do cyl({30, 12 + i*5, 3}, {50, 16 + i*4, 3}, 2.8, 2.8, wood("wood")) end
	vine({{-16,18,56},{-20,20,30},{-24,22,8}}, "plant", 0.8)
	base(36)
end,
function() -- a ship's crow's nest set on land
	cyl({0, 0, 0}, {-3, 0, 126}, 7, 4.6, wood("wood", 0.1), {rough = 0.05})
	for i = 0, 4 do rock(math.cos(i*1.4)*11, math.sin(i*1.4)*8, 3, 8, 6, 6, stone("stone", 0.3), i + 4, 9) end
	for _, s in ipairs{-1, 1} do
		line({-2, 2, 90}, {s*44, 24, 0}, "dry", 3, 2, 2, 2); line({-2, -2, 90}, {s*36, -24, 0}, "dry", 2, 2, 1)
		cyl({s*44, 24, 0}, {s*47, 26, 9}, 2.4, 2, wood("dwood"))
	end
	for i = 1, 11 do local t = i / 13; line({-2 - 42*t*0.0, 2 + 22*t, 90*(1-t)}, {-2 - 42*t, 2 + 22*t, 90*(1-t)}, "wood", 3, 0, 1, 3) end
	local function stave(p, n, lv, u, v)
		if math.floor(v / 5.5) % 2 == 0 then lv = lv - 1 end
		if u < 2.6 or (u > 12 and u < 15) then return R.rust, lv end
		if noise(u * 0.2, v, 3, 2) > 0.7 then return R.drift, lv end
		return R.wood, lv end
	cyl({-2, 0, 90}, {-3, 0, 112}, 18, 23, stave, {open = true, rough = 0.02})
	flat(-3, 0, 21, 19, "soot", 3, {z = 110, rough = 0.1})
	for i = 0, 29 do local a, b = i/30*6.283, (i+1)/30*6.283; cyl({-3 + math.cos(a)*23, math.sin(a)*21, 112}, {-3 + math.cos(b)*23, math.sin(b)*21, 112}, 2, 2, wood("wood"), {open = true}) end
	cyl({-3, 0, 111}, {-4, 0, 146}, 3, 1.8, wood("dwood"), {broken = 6})
	cyl({-34, 0, 134}, {26, 0, 138}, 2.4, 2, wood("wood"))
	quad({-32, 1, 133}, {-6, 1, 135}, {-10, 4, 108}, {-28, 4, 112}, cloth("canvas", 0.42, 14), {sag = -4})
	line({-34, 0, 134}, {-44, 24, 8}, "dry", 2, 3, 1); line({26, 0, 138}, {44, 24, 8}, "dry", 2, 3, 1)
	base(40)
end,
function() -- platform on a rock needle with a rope
	rock(0, -4, 0, 30, 22, 34, stone("stone", 0.4), 3, 16)
	rock(-4, -6, 34, 19, 16, 32, stone("stone", 0.2), 12, 14)
	rock(1, -8, 68, 15, 13, 28, stone("stone", 0.2), 8, 14)
	rock(-2, -8, 98, 18, 14, 17, stone("stone", 0.35), 21, 12)
	rock(26, 10, 0, 13, 11, 16, stone("stone", 0.5), 5, 11); rock(-28, 8, 0, 12, 10, 12, stone("stone", 0.5), 15, 11)
	for _, s in ipairs{-1, 1} do cyl({s*10, -2, 94}, {s*24, 6, 115}, 2.4, 2.4, wood("dwood")) end
	deck(0, 0, 118, 52, 34)
	rail(0, -15, 119, 48, 12); rail(-14, 15, 119, 20, 10)
	cyl({16, -6, 119}, {17, -6, 147}, 1.8, 1.6, wood("wood")); cyl({17, -6, 144}, {32, 6, 140}, 1.5, 1.4, wood("wood"))
	line({31, 6, 140}, {24, 20, 4}, "dry", 4, 1, 2, 6)
	for i = 1, 9 do local t = i / 10; stamp({31 - 7*t, 6 + 14*t, 140 - 136*t}, {{-1,0},{0,0},{1,0},{2,0},{-1,1},{2,1},{0,1}}, "dry", 3) end
	cyl({-14, 0, 120}, {-16, 2, 126}, 5, 5.5, wood("wood"))
	vine({{-16,8,96},{-18,12,66},{-22,14,40}}, "plant", 0.8); vine({{14,4,76},{18,12,48}}, "plant", 0.8)
	leaves(-24, 4, 40, 12, 8, 9, 0, "leaf", 4)
	base(38)
end,
function() -- a fallen tower you can walk along
	yaw(14)
	local function P(t, y, up) return {-76 + t * 124, y, 4 + t * 24 + up} end
	for _, y in ipairs{-16, 12} do
		cyl(P(0, y, 0), P(1, y * 0.8, 0), 4.2, 3.6, wood("dwood", 0.15), {broken = 5})
		cyl(P(0.04, y, 24), P(1, y * 0.8, 22), 3.8, 3.2, wood("drift", 0.2), {broken = 7})
		for i = 0, 5 do
			local t = 0.06 + i * 0.18
			cyl(P(t, y, 0), P(t, y, 23), 2.4, 2.4, wood("wood"))
			if i < 5 and not (y > 0 and i == 2) then line(P(t, y + 2, i % 2 == 0 and 1 or 22), P(t + 0.18, y + 2, i % 2 == 0 and 22 or 1), "wood", 4, 0, 2, 4) end
		end
	end
	for i = 0, 16 do
		local t = 0.05 + i * 0.056
		if i ~= 4 and i ~= 11 then plank(P(t, -18, 25), P(t + rnd(-0.01,0.01), 12 + rnd(-3,4), 25), 6.6, wood(i % 4 == 0 and "dry" or "wood", 0.18), 2.6) end
	end
	deck(66, -2, 30, 30, 34, {[2] = true}); rail(66, -18, 31, 28, 15, {[3] = true})
	cyl({60, 0, 0}, {62, 0, 30}, 5, 4.4, wood("dwood")); cyl({78, 10, 0}, {76, 8, 30}, 4, 3.6, wood("dwood"))
	cyl({70, -6, 30}, {76, -6, 70}, 1.8, 1.4, wood("dwood"), {broken = 4}); quad({76, -5, 68}, {99, -4, 60}, {90, -4, 50}, {75, -5, 57}, cloth("red", 0.4, 3), {sag = -2})
	rock(-70, 8, 0, 18, 15, 9, stone("stone", 0.5), 6, 11); rock(-84, -8, 0, 10, 9, 7, stone("stone", 0.4), 9, 9)
	crate(44, 36, 13, 20, true); barrel(14, 40, 0, 6, 15, 5)
	vine({{-6,14,34},{-8,17,18},{-10,19,2}}, "plant", 0.9); vine({{34,11,42},{37,14,22},{35,17,4}}, "plant", 0.9)
	for i = 0, 8 do tuft(rnd(-80, 70), rnd(16, 30), 9, "plant") end; fern(-88, 14, 0, 16); fern(10, 24, 0, 14); fern(86, 16, 0, 13)
end,
}}
