local function post(x, y, h, n)
	cyl({x, y, 0}, {x + rnd(-1,1), y, h}, 2, 1.7, wood("dry"))
	box(x, y + 2, h - 6, 13, 2, 11, 0, plain("cream", 0), 0)
	for i = 1, n do stamp({x - 7 + i * 3, y + 3.6, h}, {{0,-2},{0,-1},{0,0},{0,1},{0,2}}, "soot", 1) end
end
local function jar(x, y, z, thing)
	cyl({x, y, z}, {x, y, z + 11}, 4.2, 4, plain("glass", 2))
	cyl({x, y, z + 11}, {x, y, z + 13}, 2.8, 2.8, plain("rust", 1))
	stamp({x, y + 5, z + 5}, {{0,0},{1,0},{0,1},{-1,1},{0,-1},{-1,0},{1,1},{0,2}}, thing or "plant", 3)
end
local function paper(x, y, z) flat(x, y, 4.5, 3.4, "cream", 3, {z = z, rough = 0.2, speck = 0.4}); line({x - 3, y - 1, z + 0.3}, {x + 3, y - 1, z + 0.3}, "soot", 3, 0, 1) end
local function green(w, f, b) for i = 1, 9 do tuft(rnd(-w, w), rnd(b or 12, f or 30), 9, "plant") end; fern(-w, 10, 0, 16); fern(w, -10, 0, 15) end

return { w = 300, h = 280, foot = 80, d = {
function() -- weather station with a turning vane
	for _, q in ipairs{{-52,-14},{-20,-14},{-52,8},{-20,8}} do cyl({q[1], q[2], 0}, {q[1], q[2], 22}, 2.4, 2, wood("dwood")) end
	box(-36, -3, 22, 38, 26, 28, 0, function(p, n, lv, u, v) if n.z < 0.5 and math.floor(p.z / 4) % 2 == 0 then lv = lv - 1 end if noise(p.x,p.y,p.z,4) > 0.66 then return R.drift, lv end return R.cream, math.max(lv, 3) end, 0.4)
	for z = 26, 46, 5 do line({-53, 10.8, z}, {-19, 10.8, z}, "drift", 2, 0, 1, 6) end
	quad({-19, 11, 49}, {-6, 22, 46}, {-6, 22, 24}, {-19, 11, 24}, wood("drift"), {bevel = true})
	box(-36, -3, 50, 44, 30, 4, 0, plain("steel", 1), 0.5)
	cyl({24, -6, 0}, {26, -6, 104}, 3.2, 2.2, plain("steel"))
	for _, q in ipairs{{-4, 20}, {56, 18}, {30, -36}} do line({26, -6, 86}, {q[1], q[2], 1}, "steel", 3, 1.5, 1); cyl({q[1], q[2], 0}, {q[1], q[2], 6}, 1.4, 1.4, wood("dwood")) end
	-- arrow vane and three cups
	line({4, -6, 106}, {50, -6, 106}, "rust", 3, 0, 3, 4)
	tri({50, -6, 114}, {66, -6, 106}, {50, -6, 98}, rusty("rust", 0.8)); quad({-2, -6, 116}, {12, -6, 108}, {12, -6, 104}, {-2, -6, 96}, rusty("red", 0.5))
	for i = 0, 2 do local a = i * 2.094 + 0.4; local x, y = 26 + math.cos(a) * 15, -6 + math.sin(a) * 11
		line({26, -6, 92}, {x, y, 92}, "steel", 3, 0, 2, 3); rock(x, y, 89, 4.6, 4, 4, plain("steel", 1), i + 3, 10) end
	cyl({-2, 22, 0}, {-2, 22, 16}, 7, 7, plain("steel")); cyl({-2, 22, 16}, {-2, 22, 18}, 9, 9, rusty("steel", 0.6))
	cyl({40, 26, 4}, {56, 30, 4}, 4, 4, plain("steel")); paper(10, 34, 0.5); paper(-22, 26, 0.5); crate(-54, 24, 14, -12, true)
	vine({{24,-2,4},{29,-1,28},{23,-2,50},{27,-3,62}}, "plant", 0.9)
	green(62)
end,
function() -- canvas laboratory with specimen jars
	local c = cloth("canvas", 0.03, 8)
	quad({-52, -30, 40}, {-20, -30, 66}, {-20, 6, 66}, {-52, 6, 40}, c, {sag = 4})
	quad({-20, -30, 66}, {34, -30, 56}, {34, 6, 56}, {-20, 6, 66}, c, {sag = 4})
	tri({-52, -30, 40}, {-20, -30, 66}, {-20, -30, 0}, cloth("army", 0.1, 3)); quad({-52, -30, 0}, {-20, -30, 0}, {-20, -30, 66}, {-52, -30, 40}, cloth("army", 0.14, 3))
	quad({-20, -30, 0}, {34, -30, 0}, {34, -30, 56}, {-20, -30, 66}, cloth("army", 0.18, 11))
	quad({-52, -30, 40}, {-52, 6, 40}, {-52, 10, 0}, {-52, -30, 0}, cloth("canvas", 0.2, 6))
	for _, q in ipairs{{-52,6,40},{34,6,56},{-20,6,66}} do cyl({q[1], q[2], 0}, {q[1], q[2], q[3] + 4}, 2.2, 1.8, wood("dwood")) end
	-- shelf and table of jars
	for _, q in ipairs{{-8,-22},{28,-22}} do cyl({q[1], q[2], 0}, {q[1], q[2], 42}, 1.6, 1.6, wood("wood")) end
	box(10, -21, 30, 40, 10, 3, 0, wood("dry"), 0.3); box(10, -21, 14, 40, 10, 3, 0, wood("wood"), 0.3)
	for i = 0, 3 do jar(-4 + i * 10, -20, 33, ({"plant","red","dry","soot"})[i+1]) end
	for i = 0, 2 do jar(-1 + i * 12, -20, 17, ({"sea","plant","red"})[i+1]) end
	for _, q in ipairs{{8,10},{46,10},{8,24},{46,24}} do cyl({q[1], q[2], 0}, {q[1], q[2], 17}, 1.8, 1.8, wood("dwood")) end
	box(27, 17, 16, 44, 20, 4, 0, wood("wood"), 0.3)
	jar(12, 14, 20, "red"); jar(22, 20, 20, "plant"); paper(38, 18, 20.5)
	cyl({34, 14, 20}, {34, 14, 28}, 1.6, 1.6, plain("steel")); cyl({34, 14, 28}, {40, 18, 34}, 2.2, 1.8, plain("soot"))
	-- broken jar and spilled papers
	jar(58, 34, 0, "soot"); flat(46, 37, 8, 4, "glass", 4, {z = 0.4, rough = 1.2, speck = 1.4}); paper(-8, 30, 0.5); paper(-22, 38, 0.5); paper(4, 40, 0.5)
	crate(-40, 24, 15, 14, true); barrel(-58, 14, 0, 7, 18, 4)
	green(64, 38, 22)
end,
function() -- radio mast fallen across a hut
	local w = wood("wood", 0.18)
	box(-14, -10, 0, 62, 36, 38, 0, function(p, n, lv, u, v) if math.floor(p.x / 7) % 2 == 0 then lv = lv - 1 end return (noise(p.x,p.y,p.z,8) > 0.6 and R.rust or R.army), lv end, 0.5)
	box(-28, 8.6, 1, 14, 1.5, 30, 0, plain("soot"), 0); box(2, 8.6, 17, 15, 1.5, 13, 0, plain("glass", -1), 0); line({2, 10, 17}, {2, 10, 30}, "soot", 2, 0, 1)
	quad({-50, -34, 34}, {24, -34, 34}, {24, -10, 56}, {-50, -10, 56}, rusty("steel", 0.55), {bevel = true})
	quad({-50, -10, 56}, {-8, -10, 55}, {-12, 2, 42}, {-50, 2, 44}, rusty("steel", 0.45))
	quad({4, -10, 50}, {24, -10, 54}, {24, 6, 40}, {0, 6, 32}, rusty("rust", 0.7))
	-- lattice mast, from the ground on the right, across the roof
	local function S(t, dy, dz) return {84 - 150 * t, 26 - 44 * t + dy, 4 + 74 * math.min(t * 1.7, 1) - 10 * math.max(t - 0.6, 0) + dz} end
	for _, q in ipairs{{-5, 0}, {5, 0}, {0, 9}} do
		for i = 0, 9 do line(S(i/10, q[1], q[2]), S((i+1)/10, q[1], q[2]), "steel", q[2] > 0 and 4 or 3, 0, 2, 5) end
	end
	for i = 0, 11 do local t = i / 12; line(S(t, -5, 0), S(t + 1/12, 5, 0), "steel", 2, 0, 1, 4); line(S(t, 5, 0), S(t, 0, 9), "rust", 3, 0, 1, 5); line(S(t, -5, 0), S(t + 1/12, 0, 9), "steel", 3, 0, 1, 4) end
	line(S(1, 0, 4), {-86, 16, 1}, "soot", 3, 3, 1); line(S(0.7, 0, 4), {-60, 30, 1}, "soot", 3, 6, 1); line(S(0.45, 0, 4), {20, -40, 1}, "soot", 3, 2, 1)
	cyl({-74, -20, 0}, {-70, -18, 14}, 9, 2, plain("steel")); cyl({78, 24, 0}, {86, 27, 8}, 5, 4, rusty("rust", 0.6))
	-- the radio that still crackles
	box(40, 36, 0, 16, 9, 11, -10, plain("army", 1), 0.3); stamp({37, 41, 6}, {{-1,0},{0,0},{1,0},{-1,-1},{0,-1},{1,-1}}, "soot", 2); stamp({44, 41, 6}, {{0,0},{1,0}}, "red", 4); line({46, 36, 11}, {52, 34, 30}, "steel", 4, 0, 1)
	paper(20, 38, 0.5); crate(-48, 24, 14, 24, true)
	vine({{-44,10,34},{-46,13,16},{-48,15,2}}, "plant", 1); vine({{20,12,38},{24,14,20}}, "plant", 0.8)
	green(72, 44, 26)
end,
function() -- field camp with numbered posts leading away
	local c = cloth("army", 0.06, 2)
	quad({-78, -18, 0}, {-56, -18, 40}, {-30, -22, 36}, {-40, -22, 0}, c, {sag = 2})
	quad({-56, -18, 40}, {-34, -18, 0}, {-12, -22, 0}, {-30, -22, 36}, c, {sag = 2})
	tri({-78, -18, 0}, {-56, -18, 40}, {-34, -18, 0}, cloth("canvas", 0.08, 4))
	tri({-62, -17, 0}, {-56, -17, 28}, {-48, -17, 0}, plain("soot"))
	firering(-24, 14, 10)
	for _, q in ipairs{{-6,-6},{16,-6},{-6,6},{16,6}} do cyl({q[1], q[2], 0}, {q[1], q[2], 14}, 1.6, 1.6, wood("dwood")) end
	box(5, 0, 14, 28, 17, 3, 0, wood("wood"), 0.3)
	-- the map with one place scratched out
	flat(3, 0, 10, 7, "cream", 3, {z = 17.5, rough = 0.15}); flat(0, -1, 4, 3, "plant", 3, {z = 17.8, rough = 0.8, thin = true}); line({4, -2, 18}, {10, 3, 18}, "red", 3, 0, 1); line({10, -2, 18}, {4, 3, 18}, "red", 3, 0, 1)
	crate(-66, 16, 16, -8, true); crate(-66, 14, 11, 20, false); barrel(-10, -22, 0, 7, 18, 4)
	post(28, 20, 24, 1); post(50, 8, 22, 2); post(68, -8, 20, 3); post(82, -28, 17, 4)
	for i = 0, 5 do flat(28 + i * 11, 26 - i * 10, 5, 3, "earth", 3, {rough = 0.8, speck = 1, z = 0.2}) end
	cyl({26, 34, 2}, {46, 36, 2}, 1.4, 1.4, wood("dwood")); box(47, 36, 0, 6, 8, 4, 0, rusty("steel", 0.6), 0.3)
	green(76, 34, 24)
end,
function() -- a metal container with its door bent open from inside
	yaw(-16)
	local function body(p, n, lv, u, v)
		if math.floor(p.x / 6) % 2 == 0 then lv = lv - 1 end
		local m = noise(p.x, p.y, p.z, 7) * 0.7 + noise(p.x, p.y, p.z, 2) * 0.3
		if m > 0.62 or p.z < 7 and m > 0.4 then return R.rust, lv end
		return R.army, lv end
	box(-12, -6, 3, 92, 40, 48, 0, body, 0.4)
	for i = -52, 28, 13 do line({i, -24, 51.5}, {i, 12, 51.5}, "army", 2, 0, 1) end
	-- dark mouth and the two doors
	quad({34.6, -22, 6}, {34.6, 12, 6}, {34.6, 12, 48}, {34.6, -22, 48}, plain("soot"))
	quad({10, 14.6, 8}, {33, 14.6, 8}, {33, 14.6, 46}, {10, 14.6, 46}, plain("soot"))
	quad({33, 15, 46}, {46, 34, 49}, {52, 40, 30}, {34, 16, 30}, rusty("army", 0.35), {bevel = true})
	quad({34, 16, 30}, {52, 40, 30}, {44, 30, 8}, {33, 15, 8}, rusty("army", 0.55), {bevel = true})
	quad({10, 15, 8}, {10, 15, 46}, {-10, 30, 42}, {-12, 32, 10}, rusty("army", 0.3), {bevel = true})
	for i = 0, 2 do line({14 + i * 2, 16, 40 - i * 9}, {26 + i * 3, 17, 30 - i * 9}, "steel", 4, 0, 1) end
	line({44, 33, 40}, {56, 44, 36}, "steel", 3, 0, 2, 4)
	for i = 0, 8 do flat(26 + i * 6 + rnd(-3,3), 30 + i * 2 + rnd(-6,6), 4, 2.4, "earth", 2, {rough = 1, speck = 1, z = 0.3}) end
	crate(56, 14, 13, 30, true); barrel(64, 40, 0, 7, 17, 5); paper(40, 44, 0.5); paper(22, 38, 0.5)
	stamp({-30, 15, 30}, {{-4,-3},{-3,-3},{-2,-3},{2,-3},{3,-3},{4,-3},{-4,0},{-3,0},{-1,0},{0,0},{1,0},{3,0},{4,0}}, "cream", 2)
	vine({{-44,15,50},{-46,17,28},{-50,18,3}}, "plant", 1); vine({{-8,15,50},{-4,16,36}}, "plant", 0.9)
	leaves(-52, -10, 54, 14, 12, 8, 0, "leaf", 4)
	green(70, 40, 26)
end,
function() -- a small jeep swallowed by vines
	yaw(10)
	local paint = function(p, n, lv, u, v)
		local m = noise(p.x, p.y, p.z, 6) * 0.7 + noise(p.x, p.y, p.z, 2) * 0.3
		if m > 0.66 then return R.rust, lv end return R.army, math.min(lv + 1, 5) end
	local function wheel(x, y, z, r)
		cyl({x, y - 4, z}, {x, y + 4, z}, r, r, plain("soot", 1), {cap = plain("soot", 1)})
		cyl({x, y + 4, z}, {x, y + 5, z}, r * 0.45, r * 0.45, plain("steel"), {cap = plain("steel")})
		cyl({x, y + 5, z}, {x, y + 6, z}, 2, 2, plain("soot"), {cap = plain("soot")})
	end
	wheel(-32, -18, 14, 14); wheel(34, -18, 14, 14)
	-- tub, seats, flat bonnet
	box(-28, 0, 14, 38, 34, 20, 0, paint, 0.3)
	box(2, -15, 14, 24, 4, 14, 0, paint, 0.2); box(2, 15, 14, 24, 4, 11, 0, paint, 0.2)
	box(32, 0, 14, 36, 30, 17, 0, paint, 0.3)
	box(2, 0, 14, 24, 28, 3, 0, plain("soot"), 0)
	box(-8, -6, 17, 7, 10, 24, 0, plain("wood"), 0.3); box(-8, 9, 17, 7, 10, 20, 0, plain("wood"), 0.3)
	for _, y in ipairs{-16, 16} do cyl({15, y, 30}, {11, y, 56}, 2.2, 2.2, paint) end
	cyl({11, -17, 56}, {11, 17, 56}, 2.2, 2.2, paint); cyl({13, -16, 40}, {13, 16, 40}, 1.4, 1.4, paint)
	line({12, -13, 42}, {11, -3, 53}, "glass", 4, 0, 1); line({12, -5, 42}, {11, 2, 49}, "glass", 3, 0, 1)
	for i = -9, 9, 4.5 do line({50.6, i, 18}, {50.6, i, 28}, "soot", 3, 0, 2, 3) end
	stamp({51, -12, 27}, {{0,0},{1,0},{0,1},{1,1},{-1,0},{-1,1}}, "cream", 3); stamp({51, 12, 27}, {{0,0},{1,0},{0,1},{1,1}}, "soot", 3)
	cyl({52, -16, 14}, {52, 17, 12}, 2.6, 2.6, plain("steel"))
	cyl({-49, -2, 26}, {-55, -2, 26}, 12, 12, plain("soot", 1), {cap = plain("soot", 1)})
	for _, x in ipairs{-32, 34} do quad({x - 17, 17, 24}, {x - 9, 17, 32}, {x - 9, 25, 32}, {x - 17, 25, 24}, paint); quad({x - 9, 17, 32}, {x + 9, 17, 32}, {x + 9, 25, 32}, {x - 9, 25, 32}, paint); quad({x + 9, 17, 32}, {x + 17, 17, 24}, {x + 17, 25, 24}, {x + 9, 25, 32}, paint) end
	wheel(-32, 20, 14, 14); wheel(34, 20, 12, 13)
	-- swallowed: from the back and the ground up
	for _, v in ipairs{{{-60,12,0},{-50,20,30},{-36,18,36},{-20,19,34},{-12,21,8}}, {{-48,-18,0},{-44,-17,34},{-28,-16,36},{-14,-8,40}}, {{56,20,0},{50,16,31},{36,4,32},{20,-12,34},{12,-8,57},{10,10,56},{4,19,30},{0,24,2}}} do vine(v, "plant", 0.9) end
	leaves(-48, -12, 40, 15, 11, 9, 0, "leaf", 4); leaves(-58, 10, 16, 13, 11, 8, 0, "leaf", 4); leaves(52, -22, 22, 10, 8, 6, 0, "leaf", 3)
	yaw(0)
	green(70, 40, 28); fern(10, 34, 0, 12)
end,
}}
