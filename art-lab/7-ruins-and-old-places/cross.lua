-- every crossing runs left to right over a river that flows down the picture
local function bank(x, side)
	for y = -48, 48, 6 do
		local e = x + side * (noise(y, x, 0, 13) * 10 - 5)
		flat(e + side * 9, y, 11, 6, "earth", 2, {rough = 0.3, speck = 0.8})
		flat(e + side * 15, y, 9, 6, "plant", 3, {rough = 0.6, z = 0.2, speck = 0.6})
		flat(e - side * 1, y, 3, 4, "foam", 1, {thin = true, z = 0.3})
	end
	for i = 0, 5 do tuft(x + side * rnd(8, 22), rnd(-44, 46), 8, "plant") end
end
local function river()
	for y = -54, 54, 4 do flat(0, y, 66 + noise(1, y, 0, 9) * 6, 4, "sea", 3, {rough = 0.2, speck = 0.9, z = -0.2}) end
	for i = 0, 38 do
		local x, y = rnd(-56, 52), rnd(-52, 52)
		line({x, y, 0.1}, {x + rnd(-1,1), y + rnd(5, 11), 0.1}, "sea", rnd() < 0.7 and 4 or 2, 0, 1)
	end
	bank(-66, -1); bank(66, 1)
end
local function foam(x, y, r)
	flat(x, y + r * 0.45, r * 1.15, r * 0.6, "foam", 2, {thin = true, rough = 1.2, z = 0.3, speck = 0.6})
	for i = 1, 5 do line({x + rnd(-r, r), y + r*0.8 + rnd(0,4), 0.4}, {x + rnd(-r, r), y + r*0.8 + rnd(8,14), 0.4}, "foam", 3, 0, 1) end
end
local function mossbark(p, n, lv, u, v)
	local m = noise(p.x, p.y, p.z, 9) * 0.7 + noise(p.x, p.y, p.z, 3) * 0.3
	if n.z > 0.5 and m > 0.46 and math.abs(p.y + 2) > 4 + noise(p.x, 0, 0, 5) * 5 then return R.plant, lv - 1 + (noise(p.x,p.y,p.z,2) > 0.6 and 1 or 0) end
	local f = math.sin(v * 0.8 + noise(u, v, 2, 11) * 5)
	if f > 0.8 then lv = lv - 1 elseif f < -0.86 then lv = lv + 1 end
	return R.wood, lv end
local function roots(x, y, z, side, n)
	for i = 1, n do
		local ex, ey = x + side * rnd(10, 24), y + rnd(-24, 24)
		cyl({x, y + rnd(-5,5), z + rnd(-4,6)}, {(x+ex)/2, (y+ey)/2, z + rnd(-2,10)}, 4, 2.4, wood("wood", 0.2))
		cyl({(x+ex)/2, (y+ey)/2, z + rnd(-2,10)}, {ex, ey, 1}, 2.4, 1, wood("wood"))
	end
end
local function driftwood(a, b, r) cyl(a, b, r, r * 0.6, wood("drift"), {broken = 5}) end

return { w = 300, h = 250, foot = 110, d = {
function() -- huge mossy log with worn footholds
	river()
	foam(-30, 8, 14); foam(34, 8, 12)
	cyl({-94, 2, 12}, {92, -6, 15}, 17, 15, mossbark, {rough = 0.12, broken = 8})
	for i = 0, 8 do local x = -56 + i * 14; flat(x, -3 + (i % 2) * 6, 4, 2.6, "dry", 4, {z = 30, rough = 0.2, speck = 2}); line({x - 3, -1 + (i%2)*6, 30}, {x + 4, -1 + (i%2)*6, 30}, "dwood", 3, 0, 2) end
	cyl({38, 6, 22}, {48, 22, 38}, 5, 3, wood("wood"), {broken = 6})
	roots(-90, 2, 14, -1, 5)
	vine({{-20,14,16},{-22,17,4}}, "plant", 0.9); vine({{14,13,18},{16,18,3}}, "plant", 0.9)
	fern(-84, 30, 0, 17); fern(82, -28, 0, 15); fern(16, -6, 28, 8)
end,
function() -- rock steps with foam between them
	river()
	local xs = {{-58,6,14,13},{-34,-8,12,11},{-10,7,14,9},{14,-6,11,12},{36,8,13,10},{59,-4,13,14}}
	for i, q in ipairs(xs) do
		foam(q[1], q[2], q[3] + 2)
		rock(q[1], q[2], -2, q[3], q[3] * 0.85, q[4], stone(i % 2 == 0 and "pale" or "stone", i % 3 == 0 and 0.45 or 0.2), i * 9 + 1, 9)
	end
	rock(-26, 30, -3, 7, 6, 6, stone("stone"), 3, 8); rock(28, -28, -3, 8, 7, 7, stone("stone"), 14, 8); foam(-26, 30, 8); foam(28, -28, 9)
	driftwood({-4, -30, 2}, {30, -18, 4}, 3.4)
	fern(-80, 24, 0, 16); fern(82, -24, 0, 17); leaves(-86, -34, 8, 16, 10, 10, 0, "leaf", 4)
end,
function() -- two trunks fallen together with roots at the end
	river()
	foam(-6, 12, 14)
	cyl({-86, -14, 9}, {84, 10, 12}, 10.5, 9, mossbark, {rough = 0.14, broken = 8})
	cyl({82, -18, 14}, {-80, 14, 9}, 9.5, 8, wood("drift", 0.12), {rough = 0.14, broken = 10})
	roots(80, -16, 14, 1, 8); rock(80, -14, 8, 12, 14, 16, function(p, n, lv) return R.earth, lv - 1 end, 8, 14)
	for _, x in ipairs{-44, -36, 40} do line({x, -12, 20}, {x + 3, 12, 19}, "dry", 4, -1, 2, 6) end
	driftwood({-30, 16, 4}, {-12, 44, 1}, 3); vine({{6,6,22},{8,14,10},{6,18,1}}, "plant", 0.9)
	fern(-84, 22, 0, 16); fern(-76, -30, 0, 13); fern(84, 24, 0, 16)
end,
function() -- living roots grown across the water
	river()
	foam(0, 16, 20)
	local function strand(y0, y1, z, r, wob, m)
		local prev = {-82, y0, 2}
		for i = 1, 9 do
			local t = i / 9
			local p = {-82 + 166 * t, y0 + (y1 - y0) * t + math.sin(t * 9 + wob) * 7, 2 + math.sin(t * math.pi) ^ 0.6 * z + rnd(-2,2)}
			if i == 9 then p[3] = 2 end
			cyl(prev, p, r * (1.25 - t * 0.5), r * (1.19 - t * 0.5), wood(m or "wood", 0.28), {open = true, rough = 0.3})
			prev = p
		end
	end
	strand(-18, 2, 13, 5.5, 0); strand(8, -14, 15, 6.5, 2); strand(-2, 16, 12, 6, 4, "dwood"); strand(16, 6, 9, 4, 1); strand(-12, -6, 11, 4.4, 3); strand(2, 0, 14, 3.4, 5, "drift")
	-- one crooked handhold root on the far side
	local prev = {-76, -18, 16}
	for i = 1, 8 do
		local p = {-76 + i * 19, -20 + rnd(-4,3), 30 + rnd(-6,6)}
		if i == 8 then p[3] = 10 end
		cyl(prev, p, 2.2, 1.8, wood("wood", 0.35), {open = true})
		if i % 3 ~= 0 then cyl({p[1], -14, 8}, p, 1.6, 1.1, wood("dwood")) end
		prev = p
	end
	for i = 0, 8 do local x = -48 + i * 12 + rnd(-4,4); vine({{x, 14, 10}, {x + rnd(-5,5), 19, 4}, {x + rnd(-5,5), 22, -0}}, "plant", i % 2 == 0 and 0.7 or 0.2) end
	cyl({-94, -30, 0}, {-82, -12, 44}, 11, 7, wood("wood", 0.35), {rough = 0.3}); roots(-84, -8, 8, -1, 5); roots(82, 4, 6, 1, 4)
	leaves(-80, -16, 56, 24, 14, 16, 0, "leaf", 4)
	fern(84, -22, 0, 18); fern(-84, 30, 0, 15)
end,
function() -- a split log, the middle under water
	river()
	local function half(a, b)
		cyl(a, b, 16, 13, mossbark, {rough = 0.16, broken = 16})
	end
	half({-94, 4, 13}, {-25, 0, -5})
	half({94, -8, 14}, {27, 2, -6})
	-- sunken middle showing through, pale water over it
	for i = -25, 27, 3 do
		flat(i, 1, 2.6, 10, "wood", 2, {z = 0.6, rough = 0.6, thin = true})
		flat(i + 1, -3 + (i % 9) - 4, 2.4, 4, "sea", 4, {z = 0.8, thin = true, rough = 1})
	end
	foam(1, 9, 24); foam(-28, 8, 12); foam(31, 7, 12)
	driftwood({-4, -34, 2}, {22, -8, 6}, 3.4)
	for i = 0, 5 do cyl({-14 + i*0.4, -8 + i*3.4, 6}, {-2 + rnd(-3,5), -9 + i*3.6, 5 + rnd(-3,5)}, 1.6, 0.6, wood("cut")) end
	fern(-70, -4, 24, 8); fern(-84, 28, 0, 16); fern(82, 26, 0, 14); vine({{38,10,18},{40,16,4}}, "plant", 0.9)
end,
function() -- a flat boulder jam with driftwood caught in it
	river()
	foam(-20, 18, 22); foam(30, 16, 20)
	local r = {{-60,0,18,17,12},{-32,-10,20,16,10},{-6,6,19,18,13},{20,-6,18,15,9},{44,6,21,17,12},{66,-8,14,13,10},{-30,16,13,11,7},{16,18,12,10,6},{4,-22,11,10,7}}
	for i, q in ipairs(r) do rock(q[1], q[2], -3, q[3], q[4], q[5], stone(i % 4 == 0 and "pale" or "stone", i % 3 == 0 and 0.4 or 0.15), i * 17, 8) end
	driftwood({-42, -34, 8}, {8, -14, 13}, 4.6); driftwood({-18, -36, 7}, {-6, -6, 16}, 3); driftwood({52, -32, 5}, {20, -14, 12}, 3.6); driftwood({-56, -28, 4}, {-20, -24, 12}, 2.6)
	driftwood({26, 24, 3}, {58, 30, 5}, 3)
	for i = 0, 7 do line({rnd(-30, 20), rnd(-30,-18), rnd(8,14)}, {rnd(-30, 30), rnd(-22,-6), rnd(8,16)}, "dry", rnd() < 0.5 and 3 or 4, 0, 1, 4) end
	leaves(-14, -26, 14, 10, 6, 6, 0, "leaf", 3); fern(-82, 26, 0, 16); fern(84, -26, 0, 16); tufts({{-6,8},{44,8}}, 6)
end,
}}
