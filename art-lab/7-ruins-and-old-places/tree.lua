-- COARSE: 1 art pixel = 2 world units, survivor 17 tall
local BARK = wood("wood", 0.1)
local function bark(p, n, lv, u, v)
	local f = math.sin(v * 0.75 + noise(u, v, 2, 11) * 5)
	if f > 0.8 then lv = lv - 1 elseif f < -0.86 then lv = lv + 1 end
	return BARK(p, n, lv, u, v) end
local function limb(a, b, r1, r2, o) o = o or {}; o.rough = o.rough or 0.14; cyl(a, b, r1, r2, bark, o) end
local function path(pts, r1, r2)
	for i = 1, #pts - 1 do
		local a, b = r1 + (r2 - r1) * (i-1)/(#pts-1), r1 + (r2 - r1) * i/(#pts-1)
		limb(pts[i], pts[i+1], a, b, {open = i < #pts - 1})
	end
end
local function roots(x, y, r, n, len)
	for i = 0, n - 1 do
		local a = i / n * 6.283 + rnd(-0.2, 0.2)
		local ex, ey = x + math.cos(a) * len * rnd(0.7, 1.15), y + math.sin(a) * len * 0.7 * rnd(0.7, 1.15)
		path({{x + math.cos(a)*r*0.5, y + math.sin(a)*r*0.5, r * 1.3}, {(x+ex)/2, (y+ey)/2, r*0.35}, {ex, ey, 0}}, r * 0.5, 1.2)
	end
end
local function crown(x, y, z, rx, ry, rz, r) leaves(x, y, z, rx, ry, rz, 0, r or "leaf", 5) end
local function foot(w) for i = 0, 9 do tuft(rnd(-w, w), rnd(2, 14), 5, "plant") end; fern(-w, 4, 0, 11); fern(w - 3, 10, 0, 9) end

return { w = 320, h = 320, foot = 50, d = {
function() -- leaning over, wide flat crown
	roots(-46, 0, 17, 7, 36)
	path({{-46, 0, 0}, {-36, 0, 46}, {-14, 0, 86}, {22, 0, 114}}, 18, 9)
	path({{-20, 0, 80}, {-40, -4, 112}, {-52, -4, 130}}, 8, 4)
	crown(22, -10, 134, 66, 26, 20); crown(-48, -12, 140, 36, 20, 15); crown(70, -4, 122, 34, 18, 13); crown(-6, 8, 122, 40, 16, 12); crown(30, -18, 150, 44, 20, 12)
	vine({{40,6,118},{42,8,86},{40,9,70}}, "plant", 0.6); vine({{74,8,116},{76,8,94}}, "plant", 0.6)
	foot(70)
end,
function() -- lightning split, half alive
	roots(0, 0, 21, 8, 46)
	limb({0, 0, 0}, {0, 0, 52}, 23, 17, {open = true})
	path({{-7, 0, 48}, {-24, 0, 88}, {-36, 0, 122}}, 13, 7)
	limb({8, 0, 48}, {22, 0, 112}, 11, 5, {broken = 22})
	limb({26, 0, 80}, {50, 0, 102}, 4, 1.5, {broken = 7})
	quad({2, 17, 56}, {9, 17, 62}, {4, 20, 8}, {-3, 20, 12}, plain("soot"))
	quad({9, 12, 100}, {20, 10, 108}, {17, 16, 55}, {9, 17, 58}, plain("soot", 1))
	quad({11, 16, 92}, {14, 16, 94}, {12, 18, 62}, {10, 18, 64}, plain("cut", -2))
	crown(-44, -6, 136, 40, 24, 26); crown(-66, -4, 110, 26, 18, 18); crown(-20, -10, 158, 32, 20, 20); crown(-18, 4, 118, 20, 14, 13)
	vine({{-56,10,104},{-54,12,70},{-58,13,56}}, "plant", 0.6)
	foot(60)
end,
function() -- strangler fig with hanging roots
	for i, q in ipairs{{-24,6},{-12,14},{2,12},{15,16},{26,4},{-6,-4},{12,-2}} do
		path({{q[1]*1.7, q[2]+4, 0}, {q[1]*0.9, q[2]*0.6, 30}, {q[1]*0.55 + (i%2)*9 - 4, q[2]*0.4, 74}, {q[1]*1.15, 0, 116}}, 5.6, 4.4)
	end
	roots(0, 2, 12, 6, 42)
	crown(0, -12, 146, 62, 34, 34); crown(-52, -6, 122, 40, 24, 24); crown(54, -8, 126, 40, 24, 22); crown(8, -16, 172, 42, 26, 18)
	for _, x in ipairs{-70, -56, -40, 38, 52, 66, 78} do
		local z = 104 + rnd(-6, 12)
		local low = rnd() < 0.5 and 0 or rnd(20, 60)
		line({x, 6, z}, {x + rnd(-5,5), 8, low}, "wood", 3, 0, 2, 2)
		line({x + 3, 5, z}, {x + rnd(-2,8), 6, low + rnd(16, 40)}, "dwood", 4, 0, 1, 1)
	end
	foot(66)
end,
function() -- hollow trunk big enough to stand in
	roots(0, 0, 32, 9, 56)
	limb({0, 0, 0}, {-2, 0, 60}, 36, 27, {open = true})
	limb({-2, 0, 60}, {2, -2, 100}, 27, 20, {open = true})
	-- the hollow: a ragged dark mouth a survivor fits in
	for i = 0, 34 do
		local t = i / 34
		local half = 19 * math.sqrt(math.max(0, 1 - (t*t))) + noise(i, 1, 1, 2) * 9 - 4
		line({-half, 40 - t * 6, t * 44}, {half, 40 - t * 6, t * 44}, "soot", 1, 0, 2, 4)
	end
	for _, s in ipairs{-1, 1} do path({{s*23, 39, 0}, {s*20, 40, 26}, {s*10, 38, 45}, {0, 36, 48}}, 4.5, 3) end
	path({{-10, 0, 90}, {-34, 0, 116}, {-50, 0, 126}}, 11, 5); path({{8, 0, 92}, {32, -4, 120}, {44, -4, 134}}, 11, 5)
	crown(0, -14, 148, 56, 30, 32); crown(-54, -10, 134, 36, 22, 22); crown(52, -10, 140, 36, 22, 22); crown(-10, -18, 176, 36, 22, 16)
	stamp({-24, 34, 30}, {{0,0},{0,1},{0,2},{2,0},{2,1},{2,2},{4,0},{4,1},{4,2}}, "cut", 3)
	vine({{-28,28,82},{-32,32,56},{-30,36,40}}, "plant", 0.6)
	foot(64)
end,
function() -- very old and wide, roots like walls
	for i, q in ipairs{{-84,8},{-56,34},{-12,46},{34,38},{80,16},{58,-22},{-62,-20}} do
		local x0, y0 = q[1]*0.2, q[2]*0.2
		local nx, ny = -q[2], q[1]; local l = math.sqrt(nx*nx+ny*ny); nx, ny = nx/l*3, ny/l*3
		local m = {q[1]*0.55, q[2]*0.55}
		-- a thin tall buttress, like a wall you can hide behind
		for _, s in ipairs{-1, 1} do
			quad({x0+nx*s, y0+ny*s, 68}, {m[1]+nx*s, m[2]+ny*s, 24}, {m[1]+nx*s, m[2]+ny*s, 0}, {x0+nx*s, y0+ny*s, 0}, bark)
			quad({m[1]+nx*s, m[2]+ny*s, 24}, {q[1], q[2], 2}, {q[1], q[2], 0}, {m[1]+nx*s, m[2]+ny*s, 0}, bark)
		end
		path({{x0, y0, 68}, {m[1], m[2], 24}, {q[1], q[2], 2}}, 4.6, 2.4)
	end
	limb({0, 0, 0}, {0, 0, 112}, 27, 22, {open = true})
	path({{-10,0,104},{-44,0,128},{-72,0,134}}, 12, 6); path({{10,0,104},{40,0,130},{70,0,136}}, 12, 6)
	crown(0, -16, 156, 66, 36, 30, "bleaf"); crown(-66, -10, 144, 44, 26, 22, "bleaf"); crown(68, -10, 146, 44, 26, 22, "bleaf"); crown(4, -20, 182, 40, 24, 16, "bleaf"); crown(-26, 2, 132, 28, 16, 14, "bleaf")
	vine({{-60,10,130},{-58,12,96},{-62,13,78}}, "plant", 0.6); vine({{50,10,128},{52,12,100}}, "plant", 0.6)
	foot(80)
end,
function() -- bent by the wind like a wave
	roots(-52, 0, 18, 7, 38)
	path({{-52, 0, 0}, {-48, 0, 40}, {-32, 0, 72}, {-4, 0, 92}, {30, 0, 94}, {54, 0, 82}, {62, 0, 68}}, 18, 4)
	path({{-36, 0, 66}, {-20, -8, 100}, {10, -8, 116}, {40, -8, 114}}, 8, 3)
	crown(-18, -10, 118, 36, 22, 18); crown(20, -8, 126, 48, 24, 18); crown(62, -6, 112, 40, 20, 15); crown(90, -4, 94, 28, 16, 11); crown(108, -2, 80, 16, 10, 8); crown(32, 4, 104, 26, 14, 9)
	foot(70)
end,
}}
