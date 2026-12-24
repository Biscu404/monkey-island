-- Art for the objects that were still code-drawn or rough. Run from the repo root, after tool_art.lua:
--   aseprite -b --script tools/every_art.lua
-- Writes the PNGs under art/ and their sources under art/source/. It OVERWRITES those files (and the rock and
-- grass tuft cells of art/decor.png). The pictures from before are kept in art/previous/.
--
-- 1 art pixel = 2 world units. Colours and the rim match tools/tool_art.lua. Light comes from the upper left.

local pc = app.pixelColor
local PAL = {
	["1"]="5d3f29", ["2"]="8a623c", ["3"]="b48854",   -- wood
	q="a48452", w="c8a768", e="e6cc90",               -- rope, cut wood, straw
	a="62655f", s="8c8e85", d="b4b4a4",               -- stone
	z="485061", x="6a7589", c="9ba7b6", C="ccd6dc",   -- flint, metal
	r="35532f", t="56803a", y="82a54a",               -- leaf
	f="6c8c3a", g="99b352", h="c6d578",               -- fibre
	j="7c3035", k="ac473c", l="d26f50",               -- red
	u="c45a2a", i="eb9638", o="ffd56c",               -- fire
	m="8c5c32", n="bd8c3e", b="e2bc62",               -- dry grass
	N="bab29a", v="dbd3bc", B="f4eeda",               -- white
	P="8a4a34", Q="b26744", R="d08a60",               -- clay
	K="1c1a19", J="46413d",                           -- charcoal
	D="535148", E="68665c", F="7c796c", G="969282",   -- beach rock (matches art/rocks)
	H="3f2a1c",                                       -- deep shadow in wood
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
-- a filled polygon from {x,y, x,y, ...}
local function poly(img, pts, c)
	for y = 0, img.height - 1 do
		local xs = {}
		for i = 1, #pts, 2 do
			local x1, y1 = pts[i], pts[i + 1]
			local j = (i + 1) % #pts + 1
			local x2, y2 = pts[j], pts[j + 1]
			if (y1 <= y and y2 > y) or (y2 <= y and y1 > y) then xs[#xs + 1] = x1 + (y - y1) / (y2 - y1) * (x2 - x1) end
		end
		table.sort(xs)
		for i = 1, #xs - 1, 2 do
			for x = math.floor(xs[i] + 0.5), math.floor(xs[i + 1] + 0.5) do dot(img, x, y, c) end
		end
	end
end
local function stamp(img, top, x, y) img:drawImage(top, Point(x or 0, y or 0)) end
local function over(...)
	local list = { ... }
	local out = list[1]:clone()
	for i = 2, #list do out:drawImage(list[i], Point(0, 0)) end
	return out
end
-- a picture typed as text from the top left corner, one letter per pixel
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
-- a soft ground shadow, drawn under the thing
local function shadowed(img, x0, y0, x1, y1)
	local s = blank(img.width, img.height)
	oval(s, x0, y0, x1, y1, pc.rgba(10, 20, 12, 60))
	stamp(s, img)
	return s
end
-- a rock: a polygon lit on its upper left face
local function rock(w, h, pts, lit, top)
	local img = blank(w, h)
	poly(img, pts, "E")
	local face = blank(w, h)
	poly(face, lit, "F")
	poly(face, top, "G")
	for y = 0, h - 1 do for x = 0, w - 1 do
		if alpha(img, x, y) == 0 then face:drawPixel(x, y, 0)
		elseif y >= h - 4 and (x + y) % 2 == 0 then dot(img, x, y, "D") end
	end end
	stamp(img, face)
	return outline(img, 0.62)
end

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

-- ============================================================ MATERIALS AND FOOD (16x16, redrawn)
save("materials/flint", shadowed(lined({
	"................",
	"................",
	"................",
	"..........c.....",
	".........cxz....",
	"........cxxz....",
	".....c.cxzzz....",
	"....cxcxxzzz....",
	"...cxxzxzzzz....",
	"..NcxxzzzzzN....",
	"..NNxzzzzzN.....",
	"....NNzzzN......",
}), 3, 11, 13, 13))

save("materials/clay", shadowed(lined({
	"................",
	"................",
	"................",
	"................",
	"......RR........",
	"....RRRQQ..R....",
	"...RQQQQQQRQQ...",
	"..RQQQPPQQQQQQ..",
	"..QQQPQQQQQPQQ..",
	"..QQQQQQQPPQQP..",
	"...PQQQPPPPPPP..",
	"....PPPPPPPPP...",
}), 2, 11, 14, 13))

save("materials/moss", lined({
	"................",
	"................",
	"................",
	"................",
	"......hh........",
	"....gghyg.hg....",
	"...gyyyyyyghyg..",
	"..gyytyyhyyyytt.",
	"..yyyyyyyytyyyt.",
	"..tytttyyyyyttr.",
	"...rrttrtttrrr..",
	".....rr..rrr....",
}))

save("materials/husk", lined({
	"................",
	"................",
	"...........q....",
	"....q.....2w....",
	"....2q...2w.....",
	".....2q.2wq..q..",
	".q....2q2q..2w..",
	".2qq..12qqq2q...",
	"..122112q12q....",
	"....11221221qq..",
	"...qq122112.....",
	"..21...121......",
	".......1........",
}))

save("materials/rope", lined({
	"................",
	"................",
	".....wweww......",
	"...wwqqqqqew....",
	"..wq.wwwww.qw...",
	"..wqwqqqqqwqw...",
	"..qw.wwwww.wq...",
	"..qqwqqqqqwqq...",
	"...qqwwwwwqq....",
	".....qqqqq.qw...",
	"............qw..",
	".............q..",
}))

save("materials/hide", lined({
	"................",
	"..22........22..",
	"..2322....2232..",
	"...23322223322..",
	"....233333332...",
	"....23m3333m2...",
	"...2333333332...",
	"...23333m3332...",
	"....2333333322..",
	"...233m3333332..",
	"..2332222223322.",
	"..232.....1.232.",
	"..11.........11.",
}))

save("materials/leather", lined({   -- a tanned skin rolled up and tied
	"................",
	"................",
	"................",
	"................",
	"....33333333....",
	"...23333q3333...",
	"..1w2223q22222..",
	".1w1w222q22222..",
	".1w1e122q22222..",
	".1w11w22q22222..",
	"..1ww122q11111..",
	"...11111q111....",
	"................",
}))

save("items/meat", lined({
	"................",
	"................",
	"................",
	".....llllk......",
	"...llkkkkkkj....",
	"..lkkBBkkkkkj...",
	"..lkkkkBkkkkjv..",
	"..lkkkkkBBkkjvv.",
	"..kkkkkkkkBBjNv.",
	"...jkkkkkkkjj...",
	"....jjjjjjjj....",
}))

save("items/dried_meat", lined({
	"................",
	"................",
	".....22222222...",
	"..........1.....",
	"....jk....jk....",
	"....jPj...kPj...",
	"....kPj...jkj...",
	"....jkj..jkPj...",
	"...jkPj..jPj....",
	"...jPj...jkj....",
	"...kj.....jj....",
	"...j............",
}))

save("items/cooked_crab", lined({
	"................",
	"................",
	"...io......oi...",
	"..iii......iii..",
	"..iu........ui..",
	"...uu.K..K.uu...",
	"....uiioooiiu...",
	"..uuioiiioiiuu..",
	".u.uiiuiiuiiu.u.",
	"..u.uuiiiiuu.u..",
	".u..u.uuuu.u..u.",
}))

-- ============================================================ THINGS THAT WERE CODE-DRAWN
-- ---- luggage from the wreck: a canvas bag with leather straps (foot = bottom middle)
save("things/bag", shadowed(lined({
	"................",
	".....111111.....",
	".....1....1.....",
	"..3333333333333.",
	"..3322222222232.",
	"..321e2222e1221.",
	"..321e2222e1221.",
	"..2212222221221.",
	"..2212222221221.",
	"..2212222221221.",
	"..1111111111111.",
}, 18, 13), 0, 9, 17, 12))

save("things/bag_open", shadowed(lined({
	"..................",
	"...33333333333....",
	"...3HHHHHHHHH3....",
	"...2HHHHHHHHH2....",
	"..................",
	".333333333333333..",
	".3HHvvHHHHjjHHH2..",
	".2HHvvvHHjjjHxx2..",
	".222222222222221..",
	".212222222222121..",
	".111111111111111..",
}, 18, 13), 0, 9, 17, 12))

-- ---- a crate spilled from the plane
save("things/crate", shadowed(lined({
	"..........",
	".33333333.",
	".32222223.",
	".11111111.",
	".23222231.",
	".22322321.",
	".22233221.",
	".22322321.",
	".11111111.",
}, 10, 11), 0, 8, 9, 10))

-- ---- one coconut hanging in a palm
save("things/coconut_hang", lined({   -- lighter than a fallen one, so a bunch can be counted in the leaves
	"....",
	".w3.",
	".321",
	".21.",
}, 4, 5))

-- ---- the mound and cross over someone who died
save("things/grave", shadowed(lined({
	".....33.......",
	".....32.......",
	"..3333333.....",
	"..2222222.....",
	".....32.......",
	".....32.......",
	".....32..y....",
	"....m32mm.....",
	"..mmmmmmmmm...",
	".mPmmmmmPmmm..",
	".PPPPPPPPPPP..",
}, 14, 12), 0, 9, 12, 11))

-- ---- a bridge post, its foot at the bottom middle
save("things/post", shadowed(lined({
	"........",
	"..eeee..",
	".ewwwwe.",
	".3eeee1.",
	".332221.",
	".3qqqq1.",
	".qwwwwq.",
	".332221.",
	".332211.",
	".332221.",
	".322221.",
	".332221.",
	".332211.",
	".322221.",
	".222211.",
	".211111.",
}, 8, 17), 0, 14, 7, 16))

save("things/bark_moss", lined({
	".........",
	"...gg....",
	".ggyyyg..",
	".yyytyyt.",
	"..ttrtt..",
}, 9, 6))

-- ============================================================ PLANNED PLACES (were flat shapes)
do
	local img = blank(40, 30)
	stamp(img, rock(40, 30, {3,23, 6,13, 14,9, 22,13, 24,24, 14,27, 6,27}, {3,22, 6,13, 14,9, 15,18, 8,20}, {7,13, 13,10, 17,13, 10,16}))
	stamp(img, rock(40, 30, {19,25, 22,17, 30,14, 36,18, 37,25, 28,28}, {19,24, 22,17, 30,14, 28,21}, {24,17, 29,15, 32,18, 26,19}))
	stamp(img, lined({
		"..................",
		"..kk........kk....",
		"..kl........lk....",
		"...kk.K..K.kk.....",
		"....kllllllk......",
		"...kklkkkklkk.....",
		"..k.k.jjjj.k.k....",
	}, 18, 8), 6, 2)
	save("things/mark_crabs", shadowed(img, 2, 22, 38, 29))
end
do
	local img = blank(34, 34)
	poly(img, {5,30, 12,4, 21,3, 20,18, 30,22, 29,30}, "v")
	poly(img, {12,6, 14,5, 10,29, 6,29}, "B")
	poly(img, {20,18, 30,22, 29,30, 18,30}, "N")
	line(img, 11, 11, 20, 10, "k"); line(img, 10, 12, 20, 11, "k"); line(img, 10, 13, 20, 12, "j")
	for _, p in ipairs({ {9,20}, {11,16}, {8,25}, {23,24}, {26,27} }) do dot(img, p[1], p[2], "x") end
	line(img, 17, 30, 22, 25, "a")
	save("things/mark_plane", shadowed(outline(img), 1, 26, 33, 33))
end
do
	local img = blank(40, 36)
	local function block(x, y, w, h)
		rect(img, x, y, x + w - 1, y + h - 1, "E")
		rect(img, x, y, x + w - 1, y + 1, "G")
		line(img, x, y + 2, x, y + h - 1, "F")
		line(img, x + w - 1, y + 2, x + w - 1, y + h - 1, "D")
		line(img, x, y + h - 1, x + w - 1, y + h - 1, "D")
	end
	block(3, 3, 7, 12); block(11, 6, 8, 7); block(30, 4, 7, 9)
	block(3, 16, 7, 8); block(3, 24, 6, 9); block(30, 20, 7, 7)
	block(10, 27, 8, 6); block(23, 28, 7, 5); block(31, 27, 6, 6)
	for _, p in ipairs({ {4,3}, {5,3}, {13,6}, {32,4}, {33,4}, {33,5}, {4,24}, {12,27}, {25,28}, {26,28} }) do dot(img, p[1], p[2], "t") end
	for _, p in ipairs({ {16,19}, {24,16}, {21,22} }) do rect(img, p[1], p[2], p[1] + 2, p[2] + 1, "F") end
	save("things/mark_ruin", outline(img, 0.62))
end
do
	local img = blank(58, 34)
	poly(img, {3,20, 12,14, 46,16, 55,8, 52,23, 40,30, 14,29}, "2")
	poly(img, {5,20, 13,15, 45,17, 52,13, 45,21, 14,22}, "H")
	for x = 14, 44, 6 do line(img, x, 22, x + 2, 9 + (x % 4), "3"); line(img, x + 1, 22, x + 3, 9 + (x % 4), "1") end
	line(img, 4, 24, 48, 25, "1"); line(img, 8, 27, 45, 28, "1")
	line(img, 3, 21, 13, 23, "3"); line(img, 13, 23, 46, 23, "3")
	for _, p in ipairs({ {20,26}, {21,26}, {34,29}, {35,29}, {8,22} }) do dot(img, p[1], p[2], "t") end
	save("things/mark_hull", shadowed(outline(img), 1, 25, 57, 33))
end

-- ============================================================ ROCKS AND GRASS TUFTS (cells inside the decor atlas)
do
	local atlas = Image{ fromFile = "art/decor.png" }
	local function cell(x, y, img)
		for j = 0, img.height - 1 do for i = 0, img.width - 1 do atlas:drawPixel(x + i, y + j, img:getPixel(i, j)) end end
	end
	cell(434, 377, shadowed(rock(18, 14, {2,10, 4,5, 9,3, 13,5, 15,10, 11,12, 4,12}, {2,10, 4,5, 9,3, 9,7, 5,9}, {5,5, 8,4, 10,5, 7,7}), 1, 9, 17, 13))
	cell(454, 377, shadowed(rock(26, 20, {2,15, 4,8, 11,3, 17,5, 23,11, 22,17, 6,18}, {2,15, 4,8, 11,3, 13,10, 7,13}, {6,8, 11,4, 15,6, 9,10}), 1, 13, 25, 19))
	cell(482, 377, shadowed(rock(36, 26, {2,21, 5,11, 13,4, 23,3, 31,10, 34,21, 28,24, 8,24}, {2,20, 5,11, 13,4, 16,13, 9,17}, {7,11, 13,5, 21,4, 17,8, 10,12}), 1, 18, 35, 25))
	cell(520, 377, shadowed(rock(14, 12, {2,8, 3,5, 7,2, 11,5, 11,9, 4,10}, {2,8, 3,5, 7,2, 6,7}, {4,4, 7,3, 8,4, 5,6}), 0, 7, 13, 11))
	local blade = {
		{ "..............", "....y.........", ".y..y...y.....", ".ty.t..yt..y..", "..t.t..t..yt..", "..tt.ttt.tt...", "...tttttttt...", "....rtrrtr....", ".....rrrr....." },
		{ "..............", "......h....h..", "..h...g...hg..", "..gh..g..hg...", "...g.gg..g....", "...gggg.gg....", "....fgggff....", ".....ffff....." },
		{ "..............", "..y...........", "..ty....y...y.", "...t.y..t..yt.", ".y.t.t.yt.tt..", ".ty.tttt.tt...", "..ttttttttt...", "...rrtrrrtr...", "....rrrrrr...." },
		{ "..............", "..............", ".....h...h....", ".....g..hg....", "...h.g..g.....", "...ggg.gg.....", "....fgggf.....", ".....fff......" },
	}
	for i, rows in ipairs(blade) do cell(536 + (i - 1) * 16, 377, text(rows, 14, 10)) end
	atlas:saveAs("art/decor.png")
end

-- ============================================================ PLACES
do   -- where the boar rolls: churned wet mud with hoof marks
	local img = blank(44, 26)
	local function wet(x0, y0, x1, y1, c) oval(img, x0, y0, x1, y1, c) end
	wet(3, 7, 40, 20, "m"); wet(9, 5, 30, 17, "m"); wet(16, 10, 37, 21, "m")
	wet(6, 9, 36, 18, "1"); wet(12, 7, 27, 14, "1")
	wet(11, 11, 25, 16, "H"); wet(24, 12, 32, 16, "H")
	for _, p in ipairs({ {14,12}, {15,12}, {16,12}, {27,13}, {28,13}, {20,15} }) do dot(img, p[1], p[2], "q") end
	for _, p in ipairs({ {8,13}, {33,10}, {30,18}, {13,18} }) do dot(img, p[1], p[2], "H"); dot(img, p[1] + 2, p[2], "H"); dot(img, p[1] + 1, p[2] - 1, "m") end
	for _, p in ipairs({ {2,15}, {39,9}, {41,18}, {7,6} }) do rect(img, p[1], p[2], p[1] + 1, p[2], "m") end
	save("spots/mud_wallow", outline(img, 0.72))
end
do   -- the boar's run: a pair of split hoof prints
	save("spots/charge_path", text({
		".mm.....",
		".1m1m...",
		".1..1...",
		"........",
		"....mm..",
		"...m1m1.",
		"....1..1",
		"........",
	}, 8, 8))
end
