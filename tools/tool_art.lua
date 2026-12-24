-- Better art for the tools, a few materials, builds and places. Run from the repo root, after finish_art.lua:
--   aseprite -b --script tools/tool_art.lua
-- Writes the PNGs under art/, their sources under art/source/ and the blueprint pictures.
-- It OVERWRITES those files, and tools/draw_art.py lists several of them too: don't run either over newer art.
-- The pictures from before are kept in art/previous/.
--
-- 1 art pixel = 2 world units. Colours and the rim match tools/draw_art.py. Light comes from the upper left.

local pc = app.pixelColor
local PAL = {
	["1"]="5d3f29", ["2"]="8a623c", ["3"]="b48854",   -- wood
	q="a48452", w="c8a768", e="e6cc90",               -- rope, cut wood
	a="62655f", s="8c8e85", d="b4b4a4",               -- stone
	z="485061", x="6a7589", c="9ba7b6",               -- flint, metal
	r="35532f", t="56803a", y="82a54a",               -- leaf
	f="6c8c3a", g="99b352", h="c6d578",               -- fibre
	j="7c3035", k="ac473c", l="d26f50",               -- red
	u="c45a2a", i="eb9638", o="ffd56c",               -- fire
	m="8c5c32", n="bd8c3e", b="e2bc62",               -- dry grass
	N="bab29a", v="dbd3bc", B="f4eeda",               -- white
	P="8a4a34", Q="b26744", R="d08a60",               -- clay
	K="1c1a19", J="46413d",                           -- charcoal
}
local function rgb(h, a) return pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), a or 255) end
local function col(c) if type(c) == "string" then return rgb(PAL[c]) end return c end
local function blank(w, h) local i = Image(w, h, ColorMode.RGB); i:clear(); return i end
local function alpha(img, x, y)
	if x < 0 or y < 0 or x >= img.width or y >= img.height then return 0 end
	return pc.rgbaA(img:getPixel(x, y))
end
local SIDES = { {0,-1}, {-1,0}, {1,0}, {0,1} }

local function outline(img, k)
	k = k or 0.5
	local out = img:clone()
	for y = 0, img.height - 1 do
		for x = 0, img.width - 1 do
			if alpha(img, x, y) == 0 then
				for _, d in ipairs(SIDES) do
					if alpha(img, x + d[1], y + d[2]) == 255 then
						local p = img:getPixel(x + d[1], y + d[2])
						out:drawPixel(x, y, pc.rgba(math.floor(pc.rgbaR(p) * k), math.floor(pc.rgbaG(p) * k), math.floor(pc.rgbaB(p) * k * 1.08), 255))
						break
					end
				end
			end
		end
	end
	return out
end

-- ------------------------------------------------------------ brushes
local function dot(img, x, y, c)
	x, y = math.floor(x + 0.5), math.floor(y + 0.5)
	if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, col(c)) end
end
local function rect(img, x0, y0, x1, y1, c)
	for y = y0, y1 do for x = x0, x1 do dot(img, x, y, c) end end
end
local function line(img, x0, y0, x1, y1, c)
	local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
	for i = 0, n do dot(img, x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n, c) end
end
local function oval(img, x0, y0, x1, y1, c)
	local cx, cy, rx, ry = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2 + 0.35, (y1 - y0) / 2 + 0.35
	for y = y0, y1 do for x = x0, x1 do
		if ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1 then dot(img, x, y, c) end
	end end
end
local function over(...)
	local list = { ... }
	local out = list[1]:clone()
	for i = 2, #list do out:drawImage(list[i], Point(0, 0)) end
	return out
end
-- a picture typed as text from the top left corner, one letter per pixel, no rim
local function text(rows, w, h)
	local img = blank(w or 16, h or 16)
	for y, row in ipairs(rows) do
		for x = 1, #row do
			local ch = row:sub(x, x)
			if ch ~= "." then assert(PAL[ch], "no colour " .. ch); dot(img, x - 1, y - 1, ch) end
		end
	end
	return img
end
local function lined(rows, w, h) return outline(text(rows, w, h)) end

-- ------------------------------------------------------------ saving
local function png(name) return "art/" .. name .. ".png" end
local function save(name, img)
	img:saveAs(png(name))
	local folder, file = name:match("(.+)/(.+)")
	local spr = Sprite(img.width, img.height, ColorMode.RGB)
	spr.cels[1].image = img
	spr:saveAs("art/source/" .. folder .. "_" .. file .. ".aseprite")
	spr:close()
end
local function load_art(name) return Image{ fromFile = png(name) } end
-- the blueprint: one picture per ingredient, and a thin pale line round the whole
local function blueprint(kind, parts)
	local union
	for _, p in ipairs(parts) do
		p[2]:saveAs(png("builds/" .. kind .. "_part_" .. p[1]))
		union = union and over(union, p[2]) or p[2]:clone()
	end
	local out = blank(union.width, union.height)
	for y = 0, union.height - 1 do
		for x = 0, union.width - 1 do
			if alpha(union, x, y) > 0 then
				for _, d in ipairs(SIDES) do
					if alpha(union, x + d[1], y + d[2]) == 0 then dot(out, x, y, pc.rgba(255, 244, 190, 170)); break end
				end
			end
		end
	end
	out:saveAs(png("builds/" .. kind .. "_outline"))
	return union
end

-- ============================================================ TOOLS
-- ---- fishing rod: a pole with a wound grip, a thin line, a red float and a small hook
local pole = lined({
	"................",
	"............33..",
	"...........32...",
	"..........32....",
	".........32.....",
	"........32......",
	".......32.......",
	"......32........",
	".....32.........",
	"....we..........",
	"...qwq..........",
	"..we1...........",
	"..11............",
})
local function tackle(hook)
	local img = blank(16, 16)
	line(img, 14, 2, 14, 6, "N")
	dot(img, 13, 1, "N")
	local float = lined({
		"................", "................", "................", "................",
		"................", "................", "................",
		".............ll.",
		".............kk.",
		".............BB.",
	})
	return over(img, float, hook)
end
local rod_line = tackle(text({
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................", "................",
	"................",
	"..............N.",
	"..............c.",
	"............c.c.",
	".............c..",
}))
local claw_line = tackle(lined({
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................", "................",
	"................",
	"..............l.",
	".........l....kk",
	".........lk..kkj",
	"..........lkkkj.",
}))
local rod = blueprint("fishing_rod", { { "branch_1", pole }, { "fibre_1", rod_line } })
save("items/fishing_rod", rod)
local hook_rod = over(pole, claw_line)
save("items/hook_rod", hook_rod)

-- ---- axes: a real axe head, edge to the left, the handle poking out behind it
local handle = lined({
	"................",
	"................",
	"............33..",
	"...........32...",
	"..........32....",
	".........32.....",
	"........32......",
	".......32.......",
	"......32........",
	".....32.........",
	"....32..........",
	"...32...........",
	"..qw............",
	"..1.............",
})
local stone_head = lined({
	"................",
	"........dd......",
	"......ddds......",
	".....ddssss.....",
	"....ddssssssss..",
	"....dssss..sssa.",
	"....ssa.....aaa.",
	".....a..........",
})
local flint_head = lined({
	".........c......",
	".......ccx......",
	".....cccxx......",
	"....ccxxxxx.....",
	"...cccxxxxxxxx..",
	"....cxxxz..xxxz.",
	"...ccxz.....zzz.",
	"....xz..........",
	".....z..........",
})
local function wrap(a, b, c)
	local img = blank(16, 16)
	line(img, 9, 4, 11, 6, a)
	line(img, 8, 5, 10, 7, b)
	dot(img, 8, 5, c); dot(img, 9, 4, c)
	return img
end
local fibre_wrap, rope_wrap = wrap("g", "f", "h"), wrap("e", "q", "w")
local flint_axe = blueprint("flint_axe", { { "branch_1", handle }, { "flint_1", flint_head }, { "fibre_1", fibre_wrap } })
save("items/flint_axe", flint_axe)
save("items/stone_axe", over(handle, stone_head, fibre_wrap))
blueprint("stone_axe", { { "branch_1", handle }, { "stone_1", stone_head }, { "rope_1", rope_wrap } })

-- ---- torch: a stick with a shaggy head of straw, so it cannot pass for a fruit
local stick = lined({
	"................", "................", "................", "................", "................",
	"................", "................",
	".......32.......",
	"......32........",
	".....32.........",
	"....32..........",
	"...32...........",
	"..32............",
	"..1.............",
})
local function straw(c1, c2, c3)
	local rows = {
		"................",
		"..........1.1...",
		"........2.12..1.",
		".......12121211.",
		".......2121212..",
		"......32121212..",
		"......3212121...",
		"......33322.....",
		".......33.......",
	}
	local img = blank(16, 16)
	local map = { ["1"] = c1, ["2"] = c2, ["3"] = c3 }
	for y, row in ipairs(rows) do
		for x = 1, #row do
			local m = map[row:sub(x, x)]
			if m then dot(img, x - 1, y - 1, m) end
		end
	end
	return outline(img)
end
local head = straw("b", "n", "m")
local resin = blank(16, 16)
line(resin, 8, 4, 11, 7, "u")
dot(resin, 8, 4, "i"); dot(resin, 9, 5, "i")
local tie = blank(16, 16)
line(tie, 6, 6, 9, 9, "g")
line(tie, 7, 6, 9, 8, "f")
local torch = blueprint("torch", { { "branch_1", stick }, { "dry_grass_1", head }, { "resin_1", resin }, { "fibre_1", tie } })
save("items/torch", torch)
local flame = lined({
	"...........u....",
	"........u.uu..u.",
	".......uu.uiu.u.",
	".......uiuuiiuu.",
	"......uuiiioiuu.",
	"......uiiooiiu..",
	".......uiooiu...",
	"........uiiu....",
})
save("items/torch_lit", over(torch, flame))
local burnt = over(stick, straw("J", "K", "K"), tie)
dot(burnt, 10, 4, "u"); dot(burnt, 12, 2, "a"); dot(burnt, 13, 0, "s")
save("items/torch_burnt", burnt)

-- ============================================================ MATERIALS
save("materials/log", lined({
	"................",
	"................",
	".........eee....",
	".......33ewwwe..",
	".....3333ewqwe..",
	"...333322ewqwe..",
	"..33222222ewwe..",
	".3322212222ee...",
	".22212222211....",
	".2122222111.....",
	".2222111........",
	"..111...........",
}))
save("materials/leather", lined({
	"................",
	"................",
	"................",
	"..3333333333....",
	".3wwwwwwwwwwe...",
	".3w1w1w1w1wwee..",
	".3wwwwwwwwweeee.",
	".3w333333333333.",
	".3w322222222222.",
	".33333333333333.",
	".1222222222222..",
	"..11111111111...",
}))
save("materials/fat", lined({
	"................",
	"................",
	"................",
	"......BBB.......",
	"....BBBBBBBv....",
	"..BBBBvvBBBBv...",
	".BBllBBBBBvBvv..",
	".BBBBBllBBBvvN..",
	".vBBBBBBBllvvN..",
	"..vvvvBBBvvvNN..",
	"...NNvvvvNNN....",
}))
save("items/cooked_meat", lined({
	"................",
	"................",
	"................",
	".....wwwwww.....",
	"...ww32213322...",
	"..w3221332213...",
	".w322133221332..",
	".22133221332212.",
	".13322133221221.",
	"..1221332212211.",
	"....11111111....",
}))
save("materials/vine", lined({
	"................",
	"...........hy...",
	"..........yyyt..",
	"..........ytt...",
	"...hy....r......",
	"..yyyt..r.......",
	"..ytt..r..hy....",
	"....rrr..yyyt...",
	".......rrytt....",
	"......r.........",
	"..hy.r..........",
	".yyytr..........",
	".ytt.r..........",
	"....r...........",
	"....r.r.........",
}))

local charcoal = blank(16, 16)
for _, lump in ipairs({ {4,7,8,10}, {8,8,12,11}, {2,10,6,13}, {10,10,13,13}, {6,10,10,13} }) do
	local q = blank(16, 16)
	oval(q, lump[1], lump[2], lump[3], lump[4], "K")
	line(q, lump[1] + 1, lump[2] + 1, lump[1] + 2, lump[2], "J")
	dot(q, lump[1] + 1, lump[2], "a")
	charcoal = over(charcoal, outline(q, 0.55))
end
dot(charcoal, 8, 11, "u")
save("builds/charcoal_pile", charcoal)

-- blueprints elsewhere that show the rod
local function corner(name)
	local img = load_art(name)
	local b = img:shrinkBounds()
	local small = Image(img, b)
	local k = math.min(1, 7 / math.max(b.width, b.height))
	small:resize{ width = math.max(1, math.floor(b.width * k + 0.5)), height = math.max(1, math.floor(b.height * k + 0.5)) }
	local out = blank(16, 16)
	out:drawImage(small, Point(16 - small.width, 16 - small.height))
	return out
end
local function pale(img)   -- the outline of a tool that is made from other tools: round the outside
	local out = blank(img.width, img.height)
	for y = 0, img.height - 1 do
		for x = 0, img.width - 1 do
			if alpha(img, x, y) == 0 then
				for _, d in ipairs(SIDES) do
					if alpha(img, x + d[1], y + d[2]) > 0 then dot(out, x, y, pc.rgba(255, 244, 190, 170)); break end
				end
			end
		end
	end
	return out
end
rod:saveAs(png("builds/rod_lure_part_fishing_rod_1"))
pale(rod):saveAs(png("builds/rod_lure_outline"))
rod:saveAs(png("builds/hook_rod_part_fishing_rod_1"))
corner("materials/red_claw"):saveAs(png("builds/hook_rod_part_red_claw_1"))
pale(hook_rod):saveAs(png("builds/hook_rod_outline"))

-- ============================================================ BUILDS (bottom middle = where it stands)
local function seeded(n) local s = n; return function() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end end

-- ---- leaf stash: fronds thrown over a shallow hollow, dull enough to walk past
local function frond(img, x0, y0, x1, y1, dark, light, rib)
	local q = blank(img.width, img.height)
	local n = 9
	for i = 0, n do
		local k = i / n
		local x, y = x0 + (x1 - x0) * k, y0 + (y1 - y0) * k - math.sin(k * math.pi) * 3
		local len = math.floor(3.5 * (1 - k * 0.6) + 0.5)
		local side = (x1 > x0) and 1 or -1
		line(q, x, y, x + side, y + len, dark)
		line(q, x, y, x + side * 2, y - len + 1, light)
		dot(q, x, y, rib)
		dot(q, x + side, y, rib)
	end
	return over(img, outline(q, 0.6))
end
local hollow = blank(24, 20)
oval(hollow, 3, 12, 21, 18, "1")
local left = hollow:clone()
left = frond(left, 12, 9, 1, 14, "r", "t", "q")
left = frond(left, 14, 8, 3, 8, "r", "t", "m")
left = frond(left, 13, 14, 2, 17, "r", "f", "q")
local right = blank(24, 20)
right = frond(right, 11, 7, 22, 10, "r", "t", "m")
right = frond(right, 9, 11, 22, 15, "r", "f", "q")
right = frond(right, 8, 15, 19, 17, "r", "t", "q")
local stash = blueprint("leaf_stash", { { "palm_leaf_1", left }, { "palm_leaf_2", right } })
save("builds/leaf_stash", stash)

-- ---- crafting table: thick log legs, a plank top with the day's work left on it
local legs = blank(24, 24)
for _, x in ipairs({ 3, 17 }) do
	local q = blank(24, 24)
	rect(q, x, 13, x + 3, 21, "2"); line(q, x, 13, x, 21, "3"); line(q, x + 3, 13, x + 3, 21, "1")
	legs = over(legs, outline(q))
end
local brace = blank(24, 24)
rect(brace, 7, 17, 16, 18, "1"); line(brace, 7, 17, 16, 17, "2")
legs = over(legs, outline(brace))
local top = blank(24, 24)
rect(top, 1, 8, 22, 13, "3"); line(top, 1, 8, 22, 8, "w"); line(top, 1, 11, 22, 11, "2")
rect(top, 1, 13, 22, 15, "2"); line(top, 1, 15, 22, 15, "1")
for _, x in ipairs({ 6, 15 }) do line(top, x, 9, x, 10, "2") end
top = outline(top)
local bits = blank(24, 24)
oval(bits, 3, 5, 7, 9, "s"); line(bits, 4, 5, 6, 5, "d")                       -- a stone
line(bits, 10, 10, 16, 6, "2"); line(bits, 15, 5, 17, 7, "x"); dot(bits, 15, 5, "c")   -- a chisel
oval(bits, 17, 7, 21, 10, "w"); dot(bits, 19, 8, "q"); line(bits, 18, 9, 20, 9, "q")   -- a coil of rope
top = over(top, outline(bits))
local lash = blank(24, 24)
for _, x in ipairs({ 3, 17 }) do line(lash, x, 16, x + 3, 17, "g"); line(lash, x, 17, x + 3, 18, "f") end
local table_ = blueprint("crafting_table", { { "log_1", legs }, { "log_2", top }, { "fibre_1", lash } })
save("builds/crafting_table", table_)

-- ---- chest: four boards, two rope bands, a resin seal on the seam
local function board(y0, y1, base, light, dark, curve)
	local q = blank(24, 20)
	rect(q, 3, y0, 20, y1, base); line(q, 3, y0, 20, y0, light); line(q, 3, y1, 20, y1, dark)
	if curve then dot(q, 3, y0, pc.rgba(0,0,0,0)); dot(q, 20, y0, pc.rgba(0,0,0,0)) end
	dot(q, 8, y0 + 2, dark); dot(q, 9, y0 + 2, dark); dot(q, 14, y0 + 1, dark)
	return outline(q)
end
local b4, b3 = board(3, 6, "3", "w", "2", true), board(7, 9, "3", "w", "1")
local b2, b1 = board(10, 13, "2", "3", "1"), board(14, 17, "2", "3", "1")
local bands = blank(24, 20)
for _, x in ipairs({ 5, 17 }) do
	for y = 3, 17 do
		dot(bands, x, y, (y % 3 == 0) and "q" or "w")
		dot(bands, x + 1, y, (y % 3 == 0) and "1" or "q")
	end
end
local seal = blank(24, 20)
oval(seal, 10, 9, 13, 10, "u"); dot(seal, 10, 9, "i"); dot(seal, 11, 9, "i"); dot(seal, 12, 11, "u")
seal = outline(seal)
local chest = blueprint("chest", { { "plank_1", b1 }, { "plank_2", b2 }, { "plank_3", b3 }, { "plank_4", b4 }, { "rope_1", bands }, { "resin_1", seal } })
save("builds/chest", chest)

-- ---- sign: two weathered boards nailed to a post
local function post_()
	local q = blank(20, 22)
	rect(q, 9, 11, 11, 20, "2"); line(q, 9, 11, 9, 20, "3"); line(q, 11, 11, 11, 20, "1")
	local g_ = blank(20, 22)
	for _, p in ipairs({ {7,21,7,19}, {8,21,8,20}, {12,21,12,20}, {13,21,14,19} }) do line(g_, p[1], p[2], p[3], p[4], "y") end
	return over(outline(q), g_)
end
local function plank(y0, y1, notch)
	local q = blank(20, 22)
	rect(q, 2, y0, 17, y1, "w"); line(q, 2, y0, 17, y0, "e"); line(q, 2, y1, 17, y1, "3")
	line(q, 4, y0 + 2, 8, y0 + 2, "q"); line(q, 11, y1 - 1, 14, y1 - 1, "q")
	dot(q, 3, y0 + 2, "1"); dot(q, 16, y0 + 2, "1")
	dot(q, notch, y0, pc.rgba(0,0,0,0))
	return outline(q)
end
local upper, lower = plank(3, 7, 2), plank(8, 12, 17)
local post = post_()
blueprint("sign", { { "plank_1", over(post, upper) }, { "plank_2", lower } })
local sign = over(post, upper, lower)
save("builds/sign", sign)
local written = sign:clone()
for _, row in ipairs({ {5,5,14}, {7,4,11}, {10,6,15} }) do
	for x = row[2], row[3] - 1 do
		if (x * 7 + row[1]) % 4 ~= 0 then dot(written, x, row[1] + ((x % 3 == 0) and 1 or 0), "z") end
	end
end
save("builds/sign_written", written)

-- ---- clay and resin smeared on a wall (see-through between)
local clay = blank(16, 16)
for _, s_ in ipairs({ {1,3,7,7}, {8,8,14,12}, {3,11,8,14}, {10,2,14,5} }) do
	local q = blank(16, 16)
	oval(q, s_[1], s_[2], s_[3], s_[4], "Q")
	line(q, s_[1] + 1, s_[2] + 1, s_[3] - 2, s_[2] + 1, "R")
	line(q, s_[1] + 2, s_[4], s_[3] - 1, s_[4] - 1, "P")
	line(q, s_[1] + 2, s_[2] + 2, s_[3] - 1, s_[2] + 2, "R")
	clay = over(clay, q)
end
save("builds/wall_clay", clay)
local drips = blank(16, 16)
for _, d_ in ipairs({ {3,2,7}, {8,4,12}, {12,1,5}, {13,9,13}, {5,10,13} }) do
	line(drips, d_[1], d_[2], d_[1], d_[3], "u")
	oval(drips, d_[1] - 1, d_[3] - 1, d_[1] + 1, d_[3] + 1, "i")
	dot(drips, d_[1] - 1, d_[3] - 1, "o")
	dot(drips, d_[1] + 1, d_[3] + 1, "u")
	line(drips, d_[1] - 1, d_[2], d_[1] + 1, d_[2], "u")
end
save("builds/wall_resin", drips)

-- ============================================================ PLACES
-- ---- a fished-out spot: still water, a few dull glints, nothing moving underneath
local still = blank(48, 24)
oval(still, 3, 3, 44, 21, rgb("386572", 150))
oval(still, 8, 6, 39, 18, rgb("4c8886", 90))
local glint = rgb("79aea2", 190)
line(still, 12, 9, 19, 9, glint); line(still, 15, 10, 17, 10, glint)
line(still, 27, 15, 36, 15, glint); line(still, 30, 16, 33, 16, glint)
line(still, 29, 8, 32, 8, glint); line(still, 16, 16, 18, 16, glint)
save("spots/fish_empty", still)
