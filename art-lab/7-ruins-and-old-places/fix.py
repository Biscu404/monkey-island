s = open('expedition.lua').read()
a = s.index('function() -- a small jeep'); 
new = '''function() -- a small jeep swallowed by vines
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
'''
open('expedition.lua', 'w').write(s[:a] + new)
