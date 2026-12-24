-- The last rough pictures of animal part 1 and the alarm ropes. Run from the repo root:
--   aseprite -b --script tools/finish_art.lua
-- Writes the PNGs under art/, their sources under art/source/, and the blueprint pictures made from them.
-- It OVERWRITES those files, so don't run it over art that was changed by hand.
--
-- 1 art pixel = 2 world units, like the other items. Colours and the rim match tools/draw_art.py.

local pc = app.pixelColor
local PAL = {
	["1"]="5d3f29", ["2"]="8a623c", ["3"]="b48854",   -- wood
	q="a48452", w="c8a768", e="e6cc90",               -- rope, cut wood
	z="485061", x="6a7589", c="9ba7b6",               -- metal
	r="35532f", t="56803a", y="82a54a", h="c6d578",   -- leaf
	j="7c3035", k="ac473c", l="d26f50",               -- red
	N="bab29a", v="dbd3bc", B="f4eeda",               -- white
	K="1c1a19", J="46413d",                           -- charcoal
}
local function rgb(h) return pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end
local function blank(w, h) local i = Image(w, h, ColorMode.RGB); i:clear(); return i end
local function solid(img, x, y)
	return x >= 0 and y >= 0 and x < img.width and y < img.height and pc.rgbaA(img:getPixel(x, y)) > 0
end
local SIDES = { {0,-1}, {-1,0}, {1,0}, {0,1} }

-- a one pixel rim, a darker shade of the pixel it touches
local function outline(img)
	local out = img:clone()
	for y = 0, img.height - 1 do
		for x = 0, img.width - 1 do
			if not solid(img, x, y) then
				for _, d in ipairs(SIDES) do
					if solid(img, x + d[1], y + d[2]) then
						local p = img:getPixel(x + d[1], y + d[2])
						out:drawPixel(x, y, pc.rgba(math.floor(pc.rgbaR(p) * 0.5), math.floor(pc.rgbaG(p) * 0.5), math.floor(pc.rgbaB(p) * 0.54), 255))
						break
					end
				end
			end
		end
	end
	return out
end

-- a picture typed as text, one letter per pixel; centred unless a place is given; rimmed
local function grid(w, h, rows, ox, oy)
	local img, rw = blank(w, h), 0
	for _, row in ipairs(rows) do rw = math.max(rw, #row) end
	ox, oy = ox or (w - rw) // 2, oy or (h - #rows) // 2
	for r, row in ipairs(rows) do
		for c = 1, #row do
			local ch = row:sub(c, c)
			if ch ~= "." then
				assert(PAL[ch], "no colour " .. ch)
				img:drawPixel(ox + c - 1, oy + r - 1, rgb(PAL[ch]))
			end
		end
	end
	return outline(img)
end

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

-- ------------------------------------------------------------ blueprints: the pale outline and one picture per part
local function rim(img)
	local out = blank(img.width, img.height)
	for y = 0, img.height - 1 do
		for x = 0, img.width - 1 do
			if not solid(img, x, y) then
				for _, d in ipairs(SIDES) do
					if solid(img, x + d[1], y + d[2]) then out:drawPixel(x, y, pc.rgba(255, 244, 190, 170)); break end
				end
			end
		end
	end
	return out
end
-- a tool that only gets used: small, in the bottom right corner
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
local function blueprint(kind, item, parts)
	rim(item):saveAs(png("builds/" .. kind .. "_outline"))
	for _, p in ipairs(parts) do p[2]:saveAs(png("builds/" .. kind .. "_part_" .. p[1] .. "_1")) end
end

-- ------------------------------------------------------------ the tools and pens
-- snips: two crab claws riveted together, fibre wound round the handles
local snips = grid(16, 16, {
	".ll........ll.",
	"lkk........kkl",
	"lk..........kj",
	"lkk........kkj",
	".lkk......kkj.",
	"..lkk....kkj..",
	"...lkkllkkj...",
	"....jkBBkj....",
	".....qwwq.....",
	"...wwq..qww...",
	"..wq.e..e.qw..",
	"..we.w..w.ew..",
	"..qwwq..qwwq..",
})
-- the same pole as the fishing rod, with a red claw for a hook
local hook_rod = grid(16, 16, {
	"..........33q...",
	".........332.q..",
	".........32...e.",
	"........332...e.",
	"........32....e.",
	".......332....e.",
	".......32.....k.",
	"......332.....lk",
	"......qw.......k",
	".....32........k",
	"....qw....l...kj",
	"....32....kl..kj",
	"...211.....kkkj.",
	"..211...........",
}, 0, 1)
-- a white feather cut to a nib, fibre where the fingers go
local pen_quill = grid(16, 16, {
	".........vBBB",
	".......vBBBBN",
	"......vBBNBBv",
	".....vBBNBBv.",
	"....vBBNBB...",
	"....BBNBBvBv.",
	"...vBNBBv....",
	"...BNBBv.....",
	"..vNvv.......",
	"..qwq........",
	"..wq.........",
	".ve..........",
	"KN...........",
	"KK...........",
}, 1, 1)
-- the wooden pen with a claw tip, red with ink
local pen_red = grid(16, 16, {
	"............lk",
	"..........llkj",
	".........lkkj.",
	".........kkj..",
	"........Bkj...",
	".......qwq....",
	"......2qwq..l.",
	".....232q...k.",
	"..1.232.......",
	"..1232........",
	"...321........",
	"..321.........",
	".321..........",
	".21...........",
}, 1, 1)
save("items/snips", snips)
save("items/hook_rod", hook_rod)
save("items/pen_quill", pen_quill)
save("items/pen_red", pen_red)

local can = grid(16, 16, {
	".......vvv.",
	"......vBBvc",
	".......vcc.",
	"..vvvvcc...",
	".vKKKKKKc..",
	".cJJJJJJx..",
	".Bvvccccx..",
	".xxxxxxxx..",
	".Bvvvcccx..",
	".Bvvcccxx..",
	".xxxxxxxx..",
	"..cccxxx...",
})
save("items/empty_can", can)

-- ------------------------------------------------------------ the snare: a stake and a loop, drawn apart for the blueprint
local stake = grid(20, 14, {
	"ee",
	"321",
	"321",
	"qwq",
	"321",
	"321",
	"321",
	"321",
	"321",
	".21",
}, 1, 2)
local loop_set = grid(20, 14, {
	"q.....eeeeee..",
	".q..ee......ee",
	"..qwe........we",
	"...w..........w",
	"...q..........q",
	"....qq......qq",
	"......qqqqqq..",
}, 4, 5)
local loop_sprung = grid(20, 14, {
	"ee.............",
	"..eee..........",
	".....eee.eee...",
	"........e...w..",
	"........q.B.q..",
	".........qqq...",
}, 4, 4)
local function over(a, b) local out = a:clone(); out:drawImage(b, Point(0, 0)); return out end
local snare = over(loop_set, stake)
save("builds/snare", snare)
save("builds/snare_sprung", over(loop_sprung, stake))

-- ------------------------------------------------------------ on the alarm ropes
save("builds/alarm_post", grid(8, 12, {
	".ee.",
	"3ee2",
	"3321",
	"qwwq",
	"wqqw",
	"3321",
	"3221",
	"3221",
	".21.",
}, 2, 2))
save("builds/alarm_shell", grid(8, 8, {
	"..w...",
	"..q...",
	"wwwwwq",
	"322221",
	"322211",
	".2111.",
}, 1, 1))
save("builds/alarm_can", grid(8, 10, {
	"..w...",
	"..q...",
	"cBBccx",
	"zzzzzz",
	"Bccxxz",
	"llkkkj",
	"Bccxxz",
	"cxxxzz",
}, 1, 1))
save("builds/alarm_moss", grid(8, 8, {
	"..w...",
	".hhy..",
	"hyyyyt",
	"yytyyt",
	"tyyttr",
	".tr.r.",
}, 1, 1))

-- ------------------------------------------------------------ blueprints made from the pictures above
local function reds(img, want)
	local set = { [rgb(PAL.j)] = true, [rgb(PAL.k)] = true, [rgb(PAL.l)] = true }
	local bare = blank(img.width, img.height)
	for y = 0, img.height - 1 do
		for x = 0, img.width - 1 do
			local p = img:getPixel(x, y)
			local red = pc.rgbaA(p) > 0 and pc.rgbaR(p) > pc.rgbaG(p) * 1.7 and pc.rgbaR(p) > pc.rgbaB(p) * 1.5
			if (set[p] or red) == want and pc.rgbaA(p) > 0 then bare:drawPixel(x, y, p) end
		end
	end
	return bare
end
blueprint("snare", snare, { { "rope", loop_set }, { "branch", stake } })
blueprint("quill_pen", pen_quill, { { "feather_white", pen_quill }, { "charcoal", corner("materials/charcoal") } })
blueprint("snips", snips, { { "red_claw", reds(snips, true) }, { "fibre", reds(snips, false) } })
blueprint("hook_rod", hook_rod, { { "fishing_rod", load_art("items/fishing_rod") }, { "red_claw", corner("materials/red_claw") } })
blueprint("pen_red", pen_red, { { "pen", load_art("items/pen") }, { "red_claw", corner("materials/red_claw") } })
