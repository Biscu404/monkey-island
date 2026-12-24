-- Art for planting: the plants in their looks, the new things to carry, the two new wild spots and the leaf shade.
-- Run from the repo root:
--   aseprite -b --script tools/plant_art.lua
-- Writes the PNGs under art/ and their sources under art/source/. It OVERWRITES those files.
-- 1 art pixel = 2 world units, survivor 26 px tall. Colours and rim as tools/every_art.lua, light from the upper left.

local pc = app.pixelColor
local PAL = {
	["1"]="5d3f29", ["2"]="8a623c", ["3"]="b48854",   -- wood, soil
	q="a48452", w="c8a768", e="e6cc90",               -- rope, pale bark, straw
	r="35532f", t="56803a", y="82a54a",               -- leaf
	f="6c8c3a", g="99b352", h="c6d578",               -- young leaf
	j="7c3035", k="ac473c", l="d26f50",               -- red
	u="c45a2a", i="eb9638", o="ffd56c",               -- orange
	m="8c5c32", n="bd8c3e", b="e2bc62",               -- yellowed leaf
	v="dbd3bc", B="f4eeda", N="bab29a",               -- white
	P="8a4a34", Q="b26744", R="d08a60",               -- sweet potato
	V="5f4a63", W="8b6f8e", X="b59ab2",               -- taro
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
	k = k or 0.55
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
local function dot(img, x, y, c)
	x, y = math.floor(x + 0.5), math.floor(y + 0.5)
	if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, col(c)) end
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
-- a leaf or a fruit: dark below right, mid, a lit patch up left
local function blob(img, cx, cy, rx, ry, dark, mid, lit)
	oval(img, cx - rx, cy - ry, cx + rx, cy + ry, dark)
	oval(img, cx - rx, cy - ry, cx + rx - 1, cy + ry - 1, mid)
	if rx >= 2 then oval(img, cx - rx + 1, cy - ry + 1, cx, cy - (ry > 1 and 1 or 0), lit) end
end
local function text(rows)
	local img = blank(16, 16)
	for y, row in ipairs(rows) do
		for x = 1, #row do
			local ch = row:sub(x, x)
			if ch ~= "." then assert(PAL[ch], "no colour " .. ch); dot(img, x - 1, y - 1, ch) end
		end
	end
	return img
end
local function save(name, img)
	app.fs.makeAllDirectories("art/plants")
	img:saveAs("art/" .. name .. ".png")
	local folder, file = name:match("(.+)/(.+)")
	local spr = Sprite(img.width, img.height, ColorMode.RGB)
	spr.cels[1].image = img
	spr:saveAs("art/source/" .. folder .. "_" .. file .. ".aseprite")
	spr:close()
end

-- ------------------------------------------------------------ things to carry (16x16)
local function item(name, rows) save("items/" .. name, outline(text(rows))) end
item("sweet_potato", {"","","","","","..........RR....","........RRQQP...",".....RRRQQQPP...","...RRQQQQQPPP...","..RQQQQQPPPP....",".PQQQQPPPP......",".PPPPPPP........","..PP............"})
item("cooked_sweet_potato", {"","","..........v.....",".........v......","..........v.....","........PP......",".....PPPooP1....","...PPooooi11....","..PooooiiP1.....",".1PiiiPP11......",".11PPP111.......","..1111.........."})
item("carrot", {"","..........g.g...",".........gyg.g..","..........yyyg..",".........iiyy...","........oiiu....",".......oiiuu....","......iiiuu.....",".....oiiuu......","....iiiuu.......","...iuuu.........","..uu............",".u.............."})
item("pumpkin", {"","","........22......",".......2f.......","....ooi2iiu.....","..ooiiuoiiuiu...",".oiiiuoiiiuiiu..",".oiiuoiiiiuiiu..",".oiiuoiiiiuiiu..",".iiiuoiiiiuiuu..","..iiiuiiiuuuu...","....uuuuuuu....."})
item("cooked_pumpkin", {"","","","......v.....v...",".......v...v....","................","....22222222....","...ooooooooo2...","...iiiooooii2...","....uiiiiiiu....",".....uuiiuu.....","......1111......"})
item("pumpkin_seed", {"","","","",".....Bv.........","....BvvN........","....vvvN....Bv..",".....NN....BvvN.","...........vvvN.",".......Bv...NN..","......BvvN......","......vvNN......",".......NN......."})
item("taro", {"","","","......ff........",".......f........",".....WWfWW......","....XWWWWWV.....","...XWVWWVWWV....","...WWWWWWWVV....","...VWVWWVWVV....","....VWWWVVV.....",".....VVVVV......"})
item("cooked_taro", {"","","..........v.....",".........v......","..........v.....","......XXXX......","....XBBXXXXW....","...XBXXWXXXWV...","...XXXXXXWXVV...","....WXXXXWVV....",".....VVVVVV....."})
item("rope_cutting", {"","...........hg...","..........hgf...",".........2gf....","....hg..2.......",".....gf2........","......2.hg......",".....2hgf.......","....2...........","...2w...........","..ew............",".e.............."})
item("strange_seed", {"","","","","......XXX.......",".....XWWWV......","....XWoWWWV.....","....WWWWoWV.....","....WoWWWVV.....",".....WWVVV......","......VVV......."})

-- ------------------------------------------------------------ the plants
local W, H = 28, 28
local G = H - 3   -- the ground row
local function soil(img, half)
	oval(img, 14 - half, G - 1, 14 + half, G + 1, "1")
	oval(img, 14 - half + 1, G - 1, 14 + half - 2, G, "2")
end
local function stem(img, x, y, c) line(img, 14, G - 1, x, y, c or "f") end

local plants = {}
plants.berry = { young = function(img)
	soil(img, 5); stem(img, 11, G - 6); stem(img, 17, G - 6); stem(img, 14, G - 8)
	blob(img, 11, G - 5, 3, 3, "r", "t", "y"); blob(img, 17, G - 5, 3, 3, "r", "t", "y"); blob(img, 14, G - 8, 3, 3, "r", "t", "y")
end }
plants.palm = { young = function(img)   -- a coconut split open with its first fronds
	soil(img, 6); blob(img, 14, G - 2, 3, 2, "1", "2", "3")
	for _, f in ipairs({ {-10,-8}, {-6,-13}, {0,-16}, {6,-13}, {10,-8} }) do
		local x, y = 14 + f[1], G - 3 + f[2]
		line(img, 14, G - 4, 14 + f[1] // 2, y - 1, "t"); line(img, 14 + f[1] // 2, y - 1, x, y + 3, "t")
		line(img, 14, G - 5, 14 + f[1] // 2, y - 2, "y"); line(img, 14 + f[1] // 2, y - 2, x, y + 2, "y")
	end
end }
plants.palm.full = plants.palm.young
plants.palm.ripe = plants.palm.young   -- full and ripe are drawn with the island's own palm
plants.sweet_potato = {
	young = function(img)
		soil(img, 6)
		blob(img, 11, G - 3, 3, 2, "r", "t", "y"); blob(img, 17, G - 3, 3, 2, "r", "t", "y"); blob(img, 14, G - 6, 3, 2, "r", "t", "y")
	end,
	full = function(img)
		soil(img, 10)
		line(img, 4, G - 2, 24, G - 2, "f")
		for _, l in ipairs({ {6,-4}, {11,-8}, {17,-9}, {22,-4}, {9,-3}, {19,-3}, {14,-5} }) do blob(img, l[1], G + l[2], 4, 2, "r", "t", "y") end
	end,
	ripe = function(img)
		soil(img, 11)
		line(img, 4, G - 2, 24, G - 2, "m")
		for _, l in ipairs({ {6,-5}, {11,-8}, {17,-9}, {22,-5}, {14,-6} }) do blob(img, l[1], G + l[2], 4, 2, "m", "n", "b") end
		blob(img, 8, G, 4, 2, "P", "Q", "R"); blob(img, 18, G, 4, 2, "P", "Q", "R")
	end,
}
local function frond(img, x, y, c, d)
	line(img, 14, G - 2, x, y, c)
	for k = 1, 3 do
		local px, py = 14 + (x - 14) * k / 4, G - 2 + (y - G + 2) * k / 4
		dot(img, px - 1, py - 1, d); dot(img, px + 1, py - 1, d); dot(img, px - 2, py - 2, d)
	end
	dot(img, x, y - 1, d)
end
plants.carrot = {
	young = function(img)
		soil(img, 5); frond(img, 11, G - 8, "t", "y"); frond(img, 17, G - 8, "t", "y"); frond(img, 14, G - 10, "t", "y")
	end,
	full = function(img)
		soil(img, 8)
		for _, f in ipairs({ {6,-10}, {10,-15}, {15,-17}, {19,-14}, {23,-9} }) do frond(img, f[1], G + f[2], "t", "g") end
	end,
	ripe = function(img)
		soil(img, 9)
		for _, f in ipairs({ {6,-11}, {10,-16}, {15,-18}, {19,-15}, {23,-10} }) do frond(img, f[1], G + f[2], "t", "g") end
		blob(img, 9, G - 2, 2, 3, "u", "i", "o"); blob(img, 14, G - 2, 3, 3, "u", "i", "o"); blob(img, 20, G - 2, 2, 3, "u", "i", "o")
	end,
}
local function broad(img, x, y, rx, ry) blob(img, x, y, rx, ry, "r", "t", "y"); line(img, x, y - ry + 1, x, y + ry - 1, "r") end
plants.pumpkin = {
	young = function(img)
		soil(img, 6); stem(img, 10, G - 5); stem(img, 18, G - 5)
		broad(img, 10, G - 5, 4, 3); broad(img, 18, G - 5, 4, 3)
	end,
	full = function(img)
		soil(img, 11); line(img, 3, G - 1, 25, G - 2, "f")
		broad(img, 6, G - 5, 4, 3); broad(img, 13, G - 8, 5, 4); broad(img, 21, G - 6, 5, 3)
		blob(img, 17, G - 2, 3, 3, "r", "f", "g")
	end,
	ripe = function(img)
		soil(img, 11); line(img, 3, G - 1, 25, G - 2, "f")
		broad(img, 6, G - 9, 4, 3); broad(img, 22, G - 10, 4, 3)
		blob(img, 14, G - 6, 9, 7, "u", "i", "o")
		for _, x in ipairs({ 10, 14, 18 }) do line(img, x, G - 11, x, G - 1, "u") end
		line(img, 14, G - 13, 15, G - 16, "2")
	end,
}
local function ear(img, x, y, s)   -- a big taro leaf, point down
	stem(img, x, y)
	blob(img, x, y, s, s - 1, "r", "t", "y")
	for k = 0, s - 1 do line(img, x - (s - 1 - k) + 1, y + s - 2 + k, x + (s - 1 - k) - 1, y + s - 2 + k, "t") end
	line(img, x, y - s + 2, x, y + s, "f")
end
plants.taro = {
	young = function(img) soil(img, 5); ear(img, 11, G - 9, 3); ear(img, 18, G - 8, 3) end,
	full = function(img) soil(img, 7); ear(img, 8, G - 12, 4); ear(img, 20, G - 13, 4); ear(img, 14, G - 17, 5) end,
	ripe = function(img)
		soil(img, 9); ear(img, 7, G - 12, 4); ear(img, 21, G - 13, 4); ear(img, 14, G - 17, 5)
		blob(img, 14, G - 2, 5, 3, "V", "W", "X"); blob(img, 7, G - 1, 2, 1, "V", "W", "X")
	end,
}
local function cane(img, x, y)
	line(img, 14, G - 1, x, y, "2")
	for k = 0, 3 do
		local px, py = 14 + (x - 14) * (k + 1) / 4, G - 1 + (y - G + 1) * (k + 1) / 4
		line(img, px, py, px - 3, py - 2, "t"); line(img, px, py, px + 3, py - 2, "y")
	end
end
plants.rope_bush = {
	young = function(img) soil(img, 5); cane(img, 11, G - 9); cane(img, 17, G - 9) end,
	full = function(img) soil(img, 7); cane(img, 6, G - 14); cane(img, 11, G - 19); cane(img, 18, G - 18); cane(img, 22, G - 12) end,
	ripe = function(img)
		soil(img, 8); cane(img, 6, G - 14); cane(img, 11, G - 19); cane(img, 18, G - 18); cane(img, 22, G - 12)
		for _, s in ipairs({ {9,-9,8}, {12,-12,9}, {17,-11,9}, {20,-7,6} }) do
			line(img, s[1], G + s[2], s[1], G + s[2] + s[3], "e"); line(img, s[1] + 1, G + s[2] + 1, s[1] + 1, G + s[2] + s[3] - 2, "w")
		end
	end,
}

-- a sad one hangs (the further from its stalk, the lower) and is paler
local function sad(img)
	local out = blank(img.width, img.height)
	for x = 0, img.width - 1 do
		local drop = math.floor(((x - 14) / 7) ^ 2 * 2.5 + 0.5)
		for y = img.height - 1, 0, -1 do
			if alpha(img, x, y) > 0 then
				local p = img:getPixel(x, y)
				local r, g, b = pc.rgbaR(p), pc.rgbaG(p), pc.rgbaB(p)
				local function pale(v, to) return math.floor(v + (to - v) * 0.4) end
				local lift = math.min(1.0, (G - y) / 10)   -- the foot stays on the ground
				local ny = math.min(G + 1, y + math.floor(math.max(0, lift) * (drop + 2)))
				out:drawPixel(x, ny, pc.rgba(pale(r, 182), pale(g, 170), pale(b, 122), 255))
			end
		end
	end
	return out
end

local sprout = blank(W, H)
soil(sprout, 4); line(sprout, 14, G - 1, 14, G - 4, "f"); blob(sprout, 12, G - 5, 2, 1, "f", "g", "h"); blob(sprout, 16, G - 5, 2, 1, "f", "g", "h")
save("plants/sprout", outline(sprout))

local bush_full, bush_ripe = Image{ fromFile = "art/spots/berry_bush_empty.png" }, Image{ fromFile = "art/spots/berry_bush.png" }
for kind, looks in pairs(plants) do
	for look, draw in pairs(looks) do
		local img = blank(W, H); draw(img)
		save("plants/" .. kind .. "_" .. look, outline(img))
		save("plants/" .. kind .. "_" .. look .. "_sad", outline(sad(img)))
	end
end
-- the grown berry bush is the island's own bush
for look, img in pairs({ full = bush_full, ripe = bush_ripe }) do
	save("plants/berry_" .. look, img)
	local c = blank(img.width, img.height)
	for y = 0, img.height - 1 do for x = 0, img.width - 1 do
		local p = img:getPixel(x, y)
		if pc.rgbaA(p) > 0 then
			local function pale(v, to) return math.floor(v + (to - v) * 0.4) end
			local drop = math.floor(((x - img.width / 2) / (img.width / 4)) ^ 2 + 0.5)
			local ny = math.min(img.height - 1, y + (y < img.height - 5 and drop + 1 or 0))
			c:drawPixel(x, ny, pc.rgba(pale(pc.rgbaR(p), 182), pale(pc.rgbaG(p), 170), pale(pc.rgbaB(p), 122), pc.rgbaA(p)))
		end
	end end
	save("plants/berry_" .. look .. "_sad", c)
end

-- ------------------------------------------------------------ the wild ones, lying where they grew
local wc = blank(16, 16)
for _, f in ipairs({ {3,4}, {7,1}, {11,3} }) do line(wc, 8, 11, f[1], f[2], "t"); dot(wc, f[1] - 1, f[2] + 1, "g"); dot(wc, f[1] + 1, f[2] + 1, "g"); dot(wc, f[1], f[2], "g") end
blob(wc, 8, 12, 2, 2, "u", "i", "o")
save("spots/wild_carrot", outline(wc))
local wp = blank(16, 16)
blob(wp, 4, 6, 3, 2, "r", "t", "y"); blob(wp, 8, 11, 5, 4, "u", "i", "o"); line(wp, 8, 8, 8, 14, "u"); line(wp, 8, 6, 9, 4, "2")
save("spots/wild_pumpkin", outline(wp))

-- ------------------------------------------------------------ the leaf shade: two posts and a low leaf roof
local SW, SH = 46, 36
local function post(img, x)
	line(img, x, SH - 2, x, 13, "2"); line(img, x + 1, SH - 2, x + 1, 13, "1"); line(img, x - 1, SH - 4, x - 1, 16, "3")
end
local b1, b2, l1, l2 = blank(SW, SH), blank(SW, SH), blank(SW, SH), blank(SW, SH)
post(b1, 7)
post(b2, 37); line(b2, 4, 14, 41, 14, "2"); line(b2, 4, 15, 41, 15, "1")
local function leaves(img, row, shift, dark, mid, lit)
	for x = 4 + shift, 40, 8 do
		blob(img, x, row, 5, 4, dark, mid, lit)
		line(img, x - 3, row + 3, x - 4, row + 6, mid); line(img, x + 3, row + 3, x + 4, row + 6, dark); line(img, x, row + 4, x, row + 6, mid)
		line(img, x, row - 3, x, row + 2, dark)
	end
end
leaves(l1, 6, 4, "r", "r", "t")
leaves(l2, 11, 0, "r", "t", "y")
local parts = { {"branch_1", b1}, {"branch_2", b2}, {"palm_leaf_1", l1}, {"palm_leaf_2", l2} }
local whole = blank(SW, SH)
for _, p in ipairs(parts) do
	local o = outline(p[2])
	save("builds/leaf_shade_part_" .. p[1], o)
	whole:drawImage(o, Point(0, 0))
end
save("builds/leaf_shade", whole)
local rim = blank(SW, SH)
for y = 0, SH - 1 do for x = 0, SW - 1 do
	if alpha(whole, x, y) > 0 then
		for _, d in ipairs(SIDES) do
			if alpha(whole, x + d[1], y + d[2]) == 0 then rim:drawPixel(x, y, rgb("f4eeda", 200)); break end
		end
	end
end end
save("builds/leaf_shade_outline", rim)
