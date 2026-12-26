local function sandfoot(list) for i, q in ipairs(list) do
	flat(q[1], q[2], q[3], q[4] or q[3]*0.45, "sand", 4, {thin = true, speck = 0.72})
end end
local function weed(x, y) tuft(x, y, 7, "dry"); line({x-3, y+2, 0}, {x+6, y+4, 0}, "plant", 2, 0, 1) end
-- hull shape: half width and height along the length, t = 0 stern .. 1 bow
local function hw(t) return 17 * math.sin(math.pi * (0.16 + t * 0.84)) ^ 0.8 end
local function sheer(t) return 17 + 9 * t ^ 3 + 3 * (1 - t) ^ 3 end
local function paint(band, moss)
	local w = wood("wood", moss)
	return function(p, n, lv, u, v)
		if math.floor(v) % 5 == 0 then return R.dwood, lv end
		if v < 6 and band and noise(u, v, 2, 7) < 0.62 then return R[band], lv end
		return w(p, n, lv, u, v) end
end
-- planked side between stations; side = 1 near, -1 far; inside = plain dark wood
local function strake(x0, x1, len, side, mat, o)
	o = o or {}
	local n = 10
	for i = 0, n - 1 do
		local a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
		local ta, tb = (a + len/2) / len, (b + len/2) / len
		local y, z = o.y or 0, o.z or 0
		quad({a, y + side*hw(ta), z + sheer(ta)}, {b, y + side*hw(tb), z + sheer(tb)}, {b, y + side*hw(tb)*0.45, z}, {a, y + side*hw(ta)*0.45, z}, function(p, nn, lv, u, v) return mat(p, nn, lv, u + a, v) end)
	end
end
local function gunwale(x0, x1, len, side, y, z)
	for i = 0, 9 do
		local a, b = x0 + (x1 - x0) * i / 10, x0 + (x1 - x0) * (i + 1) / 10
		local ta, tb = (a + len/2) / len, (b + len/2) / len
		cyl({a, (y or 0) + side*hw(ta), (z or 0) + sheer(ta)}, {b, (y or 0) + side*hw(tb), (z or 0) + sheer(tb)}, 2, 2, wood("drift"), {open = true})
	end
end
local inside = function(p, n, lv, u, v) if math.floor(v) % 5 == 0 then return R.dwood, 1 end return R.wood, math.max(1, lv - 1) end

return { w = 240, h = 220, foot = 70, d = {
function() -- ribs standing in the sand
	yaw(38)
	sandfoot{{-4, 6, 56, 18}}
	plank({-50, 0, 5}, {44, 0, 5}, 8, wood("dwood"))
	for i = 0, 6 do
		local x = -40 + i * 13
		local h = ({22, 34, 40, 42, 36, 28, 18})[i+1]
		local m = wood(i % 3 == 0 and "drift" or "wood", 0.1)
		for _, s in ipairs{-1, 1} do
			local brk = (s == 1 and h * 0.6 or h) * rnd(0.7, 1.05)
			cyl({x, s * 4, 3}, {x, s * 17, brk * 0.35}, 2.8, 2.5, m)
			cyl({x, s * 17, brk * 0.35}, {x + rnd(-2,2), s * 20, brk}, 2.5, 1.6, m, {broken = 6})
		end
	end
	cyl({46, 0, 3}, {60, 0, 36}, 4, 2.6, wood("drift"), {broken = 5})
	plank({-46, 26, 1}, {-8, 32, 1}, 6, wood("wood"))
	sandfoot{{-34, 17, 13, 6}, {8, 20, 16, 6}, {42, 3, 12, 6}}
	weed(-48, 14); weed(34, 20); weed(12, -20)
end,
function() -- upside down, propped up as a roof
	sandfoot{{0, 10, 56, 24}}
	quad({-36, -18, 0}, {36, -18, 0}, {36, -18, 26}, {-36, -18, 26}, plain("soot", -1))
	for _, x in ipairs{-34, 0, 36} do cyl({x, 14, 0}, {x + rnd(-2,2), 12, 27}, 2.8, 2.4, wood("drift", 0.1)) end
	local L = 96
	for i = 0, 11 do
		local a, b = -48 + i * 8, -40 + i * 8
		local ta, tb = i / 12, (i + 1) / 12
		local za, zb = 24 + i * 0.5, 24.5 + i * 0.5
		local ka, kb = za + 17 - 6 * ta ^ 3, zb + 17 - 6 * tb ^ 3
		for _, s in ipairs{-1, 1} do
			if not (s == 1 and (i == 4 or i == 5)) then
				quad({a, 0, ka}, {b, 0, kb}, {b, s * hw(tb) * 1.15, zb}, {a, s * hw(ta) * 1.15, za}, function(p, n, lv, u, v) return paint("cream", 0.3)(p, n, lv, u + a, v) end)
			end
		end
		cyl({a, 0, ka + 1}, {b, 0, kb + 1}, 2, 2, wood("dwood", 0.3), {open = true})
	end
	line({-6, 10, 34}, {-4, 17, 26}, "dwood", 2, 0, 3)
	box(-16, 6, 0, 24, 10, 6, 4, wood("wood"), 0.7); quad({-28, 2, 7}, {-4, 2, 7}, {-4, 12, 6}, {-28, 12, 6}, cloth("red", 0.25, 6))
	barrel(22, 8, 0, 6, 15); firering(16, 30, 8)
	weed(-48, 12); weed(46, 6); weed(-30, 30); fern(-56, -4, 0, 14, "plant", 6)
end,
function() -- bow sticking up out of a dune
	sandfoot{{-6, 8, 56, 22}}
	local function side(s, mat)
		local pts = {{-14, s*19, 0}, {0, s*18, 22}, {14, s*13, 40}, {26, s*5, 53}, {31, 0, 60}}
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i+1]
			quad(a, b, {b[1] + 12 - i*1.5, b[2]*0.35, b[3] - 12 + i}, {a[1] + 14, a[2]*0.35, math.max(0, a[3] - 14)}, function(p, n, lv, u, v) return mat(p, n, lv, u + i*16, v) end)
			cyl(a, b, 2.2, 2, wood("drift"), {open = true})
		end
	end
	side(-1, inside)
	quad({-10, -10, 0}, {24, -5, 40}, {24, 5, 40}, {-10, 10, 0}, plain("soot"))
	side(1, paint("red", 0.12))
	cyl({28, 0, 56}, {38, 0, 70}, 3, 2, wood("drift"), {broken = 4})
	cyl({30, 2, 56}, {42, 8, 44}, 1, 1, plain("steel"))
	stamp({16, 14, 30}, {{0,0},{1,0},{2,0},{-1,1},{3,1},{-1,2},{3,2},{0,3},{1,3},{2,3},{1,1},{1,2}}, "cream", 4)
	local function dune(p, n, lv, u, v) return R.sand, 4 + (noise(p.x, p.y, p.z, 2.5) > 0.7 and 1 or 0) - (n.x > 0.25 and 1 or 0) - (p.z < 2 and 0 or 0) end
	rock(-14, 6, -2, 30, 24, 11, dune, 3, 14, {f = 3}); rock(12, 12, -2, 22, 14, 9, dune, 9, 14, {f = 3})
	plank({-44, 24, 2}, {-22, 30, 3}, 5, wood("wood")); weed(-30, 14); weed(-6, 24); weed(30, 16); weed(-42, -2)
end,
function() -- split in half, the halves apart
	yaw(16)
	sandfoot{{-34, 4, 30, 16}, {36, 16, 30, 16}}
	local L = 100
	strake(-52, -10, L, -1, inside, {y = -6})
	strake(-52, -10, L, 1, paint("sea", 0.06), {y = -6})
	gunwale(-52, -10, L, -1, -6); gunwale(-52, -10, L, 1, -6)
	quad({-51, -12, 18}, {-51, 0, 18}, {-51, -2, 2}, {-51, -10, 2}, wood("wood"))
	plank({-32, -22, 14}, {-32, 10, 14}, 6, wood("dry"))
	strake(14, 50, L, -1, inside, {y = 10, z = -2})
	strake(14, 50, L, 1, paint("sea", 0.06), {y = 10, z = -2})
	gunwale(14, 50, L, -1, 10, -2); gunwale(14, 50, L, 1, 10, -2)
	cyl({50, 10, 0}, {56, 10, 32}, 3, 2, wood("drift"))
	for i = 0, 4 do
		cyl({-10, -6 - 16 + i * 8, 3 + rnd(0,14)}, {-3 + rnd(-3,5), -6 - 16 + i * 8 + rnd(-3,3), rnd(2,18)}, 1.6, 0.8, wood("dry"))
		cyl({14, -6 + i * 8, 3 + rnd(0,13)}, {5 + rnd(-4,4), -6 + i * 8 + rnd(-3,3), rnd(2,16)}, 1.6, 0.8, wood("dry"))
	end
	plank({-12, 16, 1}, {8, 24, 1}, 5, wood("wood")); plank({-4, 8, 1}, {6, -6, 3}, 4, wood("dry"))
	barrel(-2, 30, 0, 5.5, 13, 3)
	weed(-44, 16); weed(30, 32); weed(52, 22); weed(-8, -20)
end,
function() -- burnt
	yaw(-26)
	flat(0, 6, 56, 24, "soot", 3, {thin = true, speck = 0.6})
	local function char(p, n, lv, u, v)
		if math.floor(v) % 5 == 0 then return R.soot, 1 end
		if noise(u, v, 4, 9) > 0.72 then return R.drift, lv - 1 end
		if noise(u, v, 8, 3) > 0.83 then return R.wood, lv - 1 end
		return R.soot, lv end
	local function burnt(s, mat)
		for i = 0, 11 do
			local a, b = -48 + i * 8, -40 + i * 8
			local function top(x) local t = (x + 48) / 96; return t, sheer(t) * math.min(1, 0.25 + noise(x, s * 9, 1, 13) * 1.15) end
			local ta, za = top(a); local tb, zb = top(b)
			quad({a, s*hw(ta), za}, {b, s*hw(tb), zb}, {b, s*hw(tb)*0.45, 0}, {a, s*hw(ta)*0.45, 0}, function(p, n, lv, u, v) return mat(p, n, lv, u + a, v) end)
		end
	end
	burnt(-1, char); burnt(1, char)
	for i, x in ipairs{-36, -20, -4, 12, 28} do
		for _, s in ipairs{-1, 1} do cyl({x, s*6, 2}, {x, s*18, 14 + rnd(0, 16)}, 2.2, 1, plain("soot"), {broken = 5}) end
	end
	cyl({46, 0, 0}, {54, 0, 34}, 3.4, 2, plain("soot"), {broken = 6})
	plank({-28, 4, 4}, {14, -10, 9}, 5, char)
	flat(-4, 2, 22, 9, "cream", 2, {z = 1, thin = true})
	for _, q in ipairs{{-18,2},{8,-4},{22,4}} do stamp({q[1], q[2], 4}, {{0,0},{1,0}}, "fire", 2) end
	cyl({-52, 22, 2}, {-28, 28, 2}, 2.4, 2, plain("soot"))
	weed(-46, 14); weed(36, 24); fern(52, -8, 0, 12, "plant", 5)
end,
function() -- an overgrown dugout canoe
	yaw(-20)
	sandfoot{{0, 6, 58, 16}}
	local function body(p, n, lv, u, v)
		if noise(p.x, p.y, p.z, 8) * 0.7 + noise(p.x, p.y, p.z, 3) * 0.3 > 0.6 and n.z > -0.2 then return R.plant, lv - 1 + (noise(p.x,p.y,p.z,2) > 0.6 and 1 or 0) end
		return wood("wood")(p, n, lv, u, v) end
	local prof = {{-54, 4, 12}, {-44, 10, 14}, {-22, 13, 15}, {6, 13, 15}, {30, 11, 16}, {46, 7, 19}, {58, 2, 23}}
	local function lerp(i, f) local a, b = prof[i], prof[i+1]; return a[1]+(b[1]-a[1])*f, a[2]+(b[2]-a[2])*f, a[3]+(b[3]-a[3])*f end
	for i = 1, #prof - 1 do
		for k = 0, 5 do
			local x0, w0, h0 = lerp(i, k/6); local x1, w1, h1 = lerp(i, (k+1)/6)
			-- hollow inside, then the rounded outside
			quad({x0, -w0, h0}, {x1, -w1, h1}, {x1, 0, h1*0.3}, {x0, 0, h0*0.3}, plain("dwood"))
			for _, s in ipairs{-1, 1} do
				if s == 1 then
					quad({x0, w0, h0}, {x1, w1, h1}, {x1, w1*1.04, h1*0.5}, {x0, w0*1.04, h0*0.5}, body)
					quad({x0, w0*1.04, h0*0.5}, {x1, w1*1.04, h1*0.5}, {x1, w1*0.55, 0}, {x0, w0*0.55, 0}, body)
				end
				cyl({x0, s*w0, h0}, {x1, s*w1, h1}, 2.1, 2.1, wood("cut"), {open = true})
			end
		end
	end
	fern(-12, -2, 8, 17); fern(18, 0, 7, 11)
	cyl({-30, 8, 18}, {20, 26, 2}, 1.3, 1.3, wood("drift")); box(22, 27, 0, 12, 6, 2, 25, wood("drift"), 0.5)
	vine({{-22,13,16},{-18,18,6},{-24,22,1}}, "plant", 0.9); vine({{34,11,17},{38,16,8},{34,20,1}}, "plant", 0.9)
	leaves(-52, -6, 10, 14, 9, 10, 0, "leaf", 3)
	weed(-40, 16); weed(10, 20); weed(48, 14); tufts({{-56,8},{56,6},{30,18},{-10,18}}, 8)
end,
}}
