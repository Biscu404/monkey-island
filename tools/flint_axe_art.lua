-- The flint axe: a first tool knocked together by hand. A crooked branch with its bark knot, a small chipped
-- flint pushed through the split top, and fibre wound round it anyhow. Run from the repo root:
--   aseprite -b --script tools/flint_axe_art.lua
-- The proper-looking axe it had before is kept in art/previous/items/flint_axe_proper.png.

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

-- a crooked branch: kinked in the middle, a broken twig on its side, pale split wood sticking out past the head
local branch = lined({
	"................",
	"................",
	"............3...",
	"..........3.2...",
	"..........32....",
	".........32.....",
	"........32......",
	"........32......",
	".......32.......",
	".....332........",
	"....32.21.......",
	"...32...........",
	"...2............",
	"..21............",
})
-- the flint: a rough pointed chip, much smaller than a made axe head, its edge broken into teeth
local chip = lined({
	"................",
	"................",
	"................",
	"......cc........",
	".....cccx.......",
	"....ccxxxxx.....",
	"......cxxxxxxz..",
	"....cxxz..zz....",
	".....z..........",
})
-- the binding: two turns that do not sit straight, and one loose end
local binding = blank(16, 16)
line(binding, 9, 4, 11, 7, "g")
line(binding, 7, 5, 10, 8, "f")
dot(binding, 9, 4, "h"); dot(binding, 7, 5, "g")
line(binding, 11, 9, 11, 10, "f")

local axe = blueprint("flint_axe", { { "branch_1", branch }, { "flint_1", chip }, { "fibre_1", binding } })
save("items/flint_axe", axe)
