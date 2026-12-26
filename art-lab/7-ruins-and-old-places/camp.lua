local function chair(x, y)
	-- seen from behind: it looks away, out to sea
	for _, q in ipairs{{-8,-7},{8,-7}} do cyl({x+q[1], y+q[2], 0}, {x+q[1], y+q[2]-2, 11}, 1.6, 1.6, wood("drift")) end
	plank({x-9, y-1, 12}, {x+9, y-1, 12}, 14, wood("dry"))
	for _, q in ipairs{{-8,6},{8,6}} do cyl({x+q[1], y+q[2], 0}, {x+q[1], y+q[2]+3, 31}, 1.9, 1.6, wood("drift"), {broken = q[1] > 0 and 3}) end
	for _, z in ipairs{18, 26} do plank({x-9, y+9, z}, {x+9, y+9, z + (z > 20 and 2 or 0)}, -4.6, wood("dry")) end
end
local function fallen_tent(x, y)
	line({x-34, y+2, 0}, {x-18, y-4, 22}, "dry", 2, 0, 1)
	cyl({x-18, y-6, 0}, {x-18, y-4, 30}, 1.8, 1.4, wood("wood"), {broken = 3})
	cyl({x+26, y-6, 3}, {x-2, y+8, 6}, 1.6, 1.4, wood("wood"))
	quad({x-18, y-4, 26}, {x+8, y-8, 9}, {x+22, y+17, 0}, {x-36, y+20, 1}, cloth("canvas", 0.3, 2), {sag = 4})
	quad({x+8, y-8, 9}, {x+34, y-12, 3}, {x+38, y+8, 0}, {x+22, y+17, 0}, cloth("canvas", 0.4, 9), {sag = 2})
	quad({x-18, y-4, 26}, {x+8, y-8, 9}, {x+4, y-26, 0}, {x-30, y-22, 0}, cloth("canvas", 0.34, 5))
	line({x-18, y-4, 29}, {x+30, y+22, 0}, "dry", 3, 2, 1)
end

return { w = 330, h = 280, foot = 90, d = {
function() -- fallen tent, cold fire, a chair facing the sea
	flat(4, 18, 62, 34, "earth", 3, {thin = true})
	fallen_tent(-28, -12)
	firering(28, 24, 13, true)
	chair(48, -2)
	crate(-58, 26, 15, 20, true)
	barrel(-42, 34, 0, 6, 16, 3)
	line({-10, 38, 1}, {6, 42, 1}, "rust", 3, 0, 2)
	tufts({{-66,4},{-40,14},{4,-2},{60,6},{42,40},{-20,36},{66,20}}, 7)
	fern(68, -14, 0, 17); fern(-64, -18, 0, 20)
end,
function() -- lean-to with hundreds of tally marks
	flat(0, 16, 66, 34, "earth", 3, {thin = true})
	for _, q in ipairs{{-52,-30,15},{-52,-4,13},{6,-30,48},{8,-4,44}} do cyl({q[1], q[2], 0}, {q[1], q[2], q[3]}, 2.6, 2.2, wood("wood")) end
	cyl({-54, -4, 14}, {14, -4, 46}, 2.4, 2, wood("wood", 0.3))
	for i = 0, 7 do
		local y = -34 + i * 3.9
		if i ~= 5 then
			local x1 = 12 + rnd(-7, 5)
			quad({-58 + rnd(-4, 3), y, 14}, {x1, y, 46}, {x1 + rnd(-3, 3), y + 3.6, 46}, {-58 + rnd(-3, 3), y + 3.6, 14},
				wood(i % 3 == 0 and "drift" or "dry", 0.28), {bevel = true})
		end
	end
	cyl({36, 4, 0}, {35, 3, 46}, 8.5, 7.5, wood("wood", 0.15), {rough = 0.06})
	tally({30.5, 11, 37}, 6, 6)
	plank({-44, -18, 8}, {-2, -18, 8}, 14, wood("drift"))
	for _, x in ipairs{-40, -6} do box(x, -18, 0, 5, 12, 7, 0, wood("dwood"), 0.5) end
	quad({-40, -24, 11}, {-22, -24, 11}, {-22, -12, 10}, {-40, -12, 10}, cloth("red", 0.2, 3))
	firering(2, 22, 11)
	for i = 0, 4 do rock(52 + i % 2 * 4, 22 + i * 3, 2, 3, 3, 2.6, stone("coral"), i + 3, 8) end
	tufts({{-56,-22},{-50,-2},{20,-22},{46,12},{26,20},{-30,30},{58,36}}, 7)
	fern(-60, 8, 0, 19); fern(56, -10, 0, 16)
	vine({{14,-4,47},{-10,-3,35},{-12,-2,20}}, "plant", 0.6)
end,
function() -- a raft that was never finished
	flat(6, 20, 70, 36, "earth", 3, {thin = true})
	for i = 0, 5 do
		local y = -14 + i * 9
		local x0, x1 = -48 + rnd(-6, 6), 34 + rnd(-8, 8)
		if i == 5 then x1 = 6 end
		cyl({x0, y, 9}, {x1, y - 1, 9}, 4.6, 4.2, wood(i % 2 == 0 and "drift" or "wood", i < 2 and 0.3 or 0.12))
	end
	for _, x in ipairs{-34, 16} do
		cyl({x, -18, 14}, {x + 3, 36, 13}, 2.4, 2.4, wood("dwood"))
		for y = -12, 24, 12 do line({x-2, y, 16}, {x+3, y+3, 15}, "cream", 4, -1, 2, 3) end
	end
	for _, x in ipairs{-38, 22} do cyl({x, 6, 0}, {x, 6, 6}, 5, 5, wood("wood")) end
	cyl({-10, 6, 12}, {-12, 4, 52}, 2.8, 2, wood("wood"), {broken = 4})
	quad({-11, 6, 40}, {14, 4, 34}, {10, 8, 16}, {-11, 8, 19}, cloth("canvas", 0.36, 11), {sag = 3})
	cyl({46, 34, 3}, {76, 8, 3}, 4, 3.6, wood("drift", 0.2))
	cyl({48, 42, 3}, {70, 34, 3}, 3.6, 3.4, wood("wood"))
	box(58, -14, 0, 12, 10, 9, 15, wood("dwood"), 0.7)
	line({58, -14, 13}, {70, -6, 11}, "rust", 4, 0, 2)
	line({52, -12, 10}, {62, -15, 14}, "wood", 4, 0, 2)
	for i = 0, 2 do line({28 - i, 30 + i * 3, 1}, {44, 34 + i * 4, 1}, "dry", 4, 0, 1) end
	firering(-58, 26, 9, true)
	tufts({{-56,-4},{-44,18},{-4,38},{30,40},{64,0},{40,-20},{-20,-20}}, 8)
	fern(-60, -12, 0, 18); vine({{-40,-14,13},{-20,-16,15},{-14,0,14}}, "plant", 0.7)
end,
function() -- a camp dragged apart, things in a line toward the trees
	flat(-52, -26, 26, 12, "earth", 2, {thin = true})
	for i = 0, 9 do flat(26 - i * 9, 20 - i * 5.2, 9, 5, "earth", 2, {thin = true}) end
	quad({18, 12, 16}, {52, 6, 10}, {62, 30, 0}, {14, 34, 0}, cloth("canvas", 0.34, 21), {sag = 5})
	cyl({22, 14, 0}, {18, 10, 24}, 1.7, 1.4, wood("wood"))
	line({18, 10, 23}, {-6, 14, 0}, "dry", 3, 4, 1)
	firering(46, -6, 10)
	for i = 0, 5 do line({42 - i * 3, -4 + i * 2.5, 1}, {30 - i * 4, -1 + i * 2, 1}, "soot", 3, 0, 1) end
	crate(8, 12, 14, -30)
	box(-8, 6, 0, 16, 11, 3, 40, wood("wood"), 1.4)
	quad({-24, -4, 4}, {-12, -10, 3}, {-10, 2, 0}, {-28, 4, 0}, cloth("red", 0.28, 4), {sag = -2})
	rock(-32, -10, 3, 5, 4, 3.5, plain("rust"), 5, 10)
	line({-35, -10, 7}, {-28, -11, 8}, "rust", 4, -2, 1, 2)
	cyl({-48, -18, 3}, {-42, -12, 3}, 3.4, 3.4, wood("dwood"))
	box(-56, -24, 0, 9, 7, 4, 10, plain("steel"), 0.8)
	cyl({-66, -30, 0}, {-64, -30, 30}, 3.2, 2.2, wood("dwood"), {broken = 5})
	for _, q in ipairs{{-76,-30,22},{-62,-42,26},{-82,-18,16}} do fern(q[1], q[2], 0, q[3], "plant", 9) end
	leaves(-74, -40, 16, 18, 12, 16, 120, "leaf", 4)
	tufts({{-20,14},{32,36},{66,18},{58,-16},{-40,0},{0,-8}}, 7)
end,
function() -- a neat camp, everything in place, under moss
	flat(0, 16, 66, 34, "earth", 3, {thin = true})
	local m = cloth("army", nil, 7)
	local function mossy(p, n, lv, u, v)
		if noise(p.x, p.y, p.z, 8) > 0.56 then return R.plant, lv - 1 + (noise(p.x, p.y, p.z, 2) > 0.6 and 1 or 0) end
		return R.canvas, lv end
	quad({-42, -34, 36}, {-42, 4, 36}, {-60, 6, 0}, {-60, -34, 0}, mossy, {sag = 2})
	quad({-42, 4, 36}, {-42, -34, 36}, {-22, -34, 0}, {-22, 6, 0}, mossy, {sag = 2})
	tri({-42, 5, 35}, {-24, 6, 0}, {-58, 6, 0}, plain("soot"))
	quad({-42, 7, 35}, {-42, 7, 35}, {-45, 10, 0}, {-60, 8, 0}, mossy)
	cyl({-42, 7, 0}, {-42, 6, 39}, 1.5, 1.3, wood("wood"))
	line({-42, 6, 38}, {-42, 30, 0}, "dry", 3, 1, 1)
	plank({4, -12, 14}, {40, -12, 14}, 16, wood("wood", 0.45))
	for _, q in ipairs{{6,-18},{38,-18},{6,-6},{38,-6}} do cyl({q[1], q[2], 0}, {q[1], q[2], 13}, 1.8, 1.8, wood("dwood")) end
	for i, x in ipairs{12, 22, 33} do cyl({x, -12, 15}, {x, -12, 19 + i % 2 * 2}, 3, 2.6, plain(i == 2 and "rust" or "steel")) end
	for _, x in ipairs{10, 30} do cyl({x, 4, 0}, {x, 4, 9}, 5.5, 5, wood("wood", 0.5)) end
	firering(-6, 28, 11)
	line({-18, 28, 0}, {-18, 28, 20}, "dwood", 4, 0, 2); line({6, 28, 0}, {6, 28, 20}, "dwood", 4, 0, 2)
	line({-19, 28, 20}, {7, 28, 20}, "wood", 4, 0, 1)
	cyl({-6, 28, 10}, {-6, 28, 18}, 4.5, 3.8, rusty("steel", 0.5))
	crate(52, -6, 15, -8); crate(52, 12, 12, 6)
	for i = 0, 3 do cyl({48, 26 + i * 4, 3}, {70, 24 + i * 4, 3}, 2.6, 2.6, wood("wood", 0.4)) end
	tufts({{-66,8},{-20,10},{2,-2},{44,0},{64,20},{36,36},{-30,38},{-56,26}}, 8)
	fern(66, -20, 0, 18); vine({{-42,7,38},{-50,8,22},{-58,9,4}}, "plant", 0.7)
end,
function() -- a shelter in the ribs of an old boat
	flat(0, 6, 52, 48, "earth", 3, {thin = true})
	local m = wood("drift", 0.14)
	plank({0, -36, 4}, {0, 22, 4}, 9, wood("dwood", 0.2))
	local function arch(y, w, h, lbreak, rbreak)
		local function half(sx, brk)
			local pts = {{sx*9, y, 2}, {sx*w*0.86, y, h*0.2}, {sx*w, y, h*0.52}, {sx*w*0.8, y, h*0.82}, {sx*w*0.45, y, h*0.97}, {sx*2, y, h*0.9}}
			for i = 1, (brk or #pts) - 1 do
				cyl(pts[i], pts[i+1], 3.3 - i*0.25, 3.1 - i*0.25, m, {broken = (i == (brk or #pts) - 1) and 4})
			end
		end
		half(-1, lbreak); half(1, rbreak)
	end
	arch(-34, 30, 46); arch(-16, 34, 52); arch(2, 35, 50, nil, 4); arch(20, 33, 46, 4, 3)
	quad({-28, -34, 40}, {-2, -34, 47}, {-2, -8, 51}, {-33, -8, 34}, cloth("canvas", 0.3, 31), {sag = 4})
	quad({-2, -34, 47}, {20, -34, 43}, {24, -18, 46}, {-2, -14, 51}, cloth("canvas", 0.38, 8), {sag = 3})
	box(-10, -10, 0, 22, 26, 5, 0, cloth("red", nil, 1), 0.8)
	crate(14, -18, 13, 15)
	cyl({38, 30, 0}, {50, 22, 30}, 3.4, 2.4, wood("drift"), {broken = 4})
	firering(2, 44, 10)
	barrel(-46, 24, 0, 6.5, 17)
	tufts({{-34,-22},{-36,4},{-28,24},{28,22},{36,2},{32,-24},{-12,36},{18,32}}, 8)
	fern(-44, -10, 0, 17); fern(46, -14, 0, 15); vine({{-22,2,45},{-32,2,28},{-30,6,6}}, "plant", 0.7)
end,
}}
