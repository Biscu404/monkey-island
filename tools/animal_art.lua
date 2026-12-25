-- The five animals and their drops. Run from the repo root:
--   aseprite -b --script tools/animal_art.lua
-- Writes art/animals/<name>.png + .json, art/source/animals_<name>.aseprite, and the drop icons.
-- It OVERWRITES those files, so don't run it over art that was changed by hand.
--
-- 1 art pixel = 4/3 world units (the plane's grid: a survivor is 26 tall, 2 screen pixels per art
-- pixel at normal zoom). Every animal faces RIGHT; the game mirrors it to face left.
-- The bottom middle of a frame is where the animal stands. No ground shadow: the game draws it.

local pc = app.pixelColor
local PAL = {
	-- shared with tools/draw_art.py
	["1"]="5d3f29", ["2"]="8a623c", ["3"]="b48854", w="c8a768", e="e6cc90",
	a="62655f", s="8c8e85", d="b4b4a4",
	j="7c3035", k="ac473c", l="d26f50", i="eb9638", o="ffd56c",
	N="bab29a", v="dbd3bc", B="f4eeda",
	P="8a4a34", Q="b26744", R="d08a60",
	K="1c1a19", J="3a2c2c",
	Z="2a4a58", X="386572", C="4c8886",
	-- boar
	D="47322c", M="644636", L="7f5c43", S="a8705e", T="835247",
	-- blue parrot
	b="33507e", n="4a6fa8", m="6f97c4",
	-- tongue and hearts
	p="ee8490", q="b9505f", u="d8f2ea",
}
local function rgb(h) return pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end

-- ------------------------------------------------------------ pictures typed as text
local function at(part, x, y, swap) return { part, x, y, swap = swap } end
local function mirror(part)
	local w, out = 0, {}
	for _, row in ipairs(part) do w = math.max(w, #row) end
	for i, row in ipairs(part) do out[i] = (row .. string.rep(".", w - #row)):reverse() end
	return out
end
-- little extras that float beside an animal (on the effects layer, no outline)
local HEART = { ".p.p.", "ppppp", ".ppp.", "..p.." }
local NOTE = { ".BB", ".B.", "BB.", "BB." }
local function with(frame, ...) frame.fx = { ... }; return frame end

local function paint(img, part, ox, oy, swap)
	for r, row in ipairs(part) do
		for c = 1, #row do
			local ch = row:sub(c, c)
			if ch ~= "." then
				if swap and swap[ch] then ch = swap[ch] end
				local x, y = ox + c - 1, oy + r - 1
				assert(PAL[ch], "no colour " .. ch)
				if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, rgb(PAL[ch])) end
			end
		end
	end
end

-- a one pixel rim, a darker shade of the pixel it touches
local function outline(img)
	local src = img:clone()
	for y = 0, img.height - 1 do
		for x = 0, img.width - 1 do
			if pc.rgbaA(src:getPixel(x, y)) == 0 then
				for _, d in ipairs({{0,-1},{-1,0},{1,0},{0,1}}) do
					local a, b = x + d[1], y + d[2]
					if a >= 0 and b >= 0 and a < img.width and b < img.height then
						local p = src:getPixel(a, b)
						if pc.rgbaA(p) == 255 then
							img:drawPixel(x, y, pc.rgba(math.floor(pc.rgbaR(p) * 0.45), math.floor(pc.rgbaG(p) * 0.45), math.floor(pc.rgbaB(p) * 0.49), 255))
							break
						end
					end
				end
			end
		end
	end
end

-- ------------------------------------------------------------ CHICKEN
local hen = {
	head = { ".kk..", "BBBk.", "BKBio", "BBBk.", "vBB.." },
	shut = { ".kk..", "BBBk.", "BJJio", "BBBk.", "vBB.." },
	body = {
		"Nv........",
		"BvN...BB..",
		"BBvNBBBBB.",
		".BBBvvvBBB",
		".vBvNNNvBB",
		"..vBBBBBv.",
		"...vvvvv.." },
	neck = { "BB", "BB" },
	up = { "vBB...", ".vBBB.", "..NvBB", "....vB" },     -- wing raised
	down = { "..vvBB", ".NvBBv", "NvB...", "v....." },   -- wing swung down
	stand = { ".i...i..", ".ii..ii." },
	stepA = { "i.....i.", "ii....ii" },
	stepB = { "...ii...", "...iii.." },
	stepC = { "..i..i..", "..ii.ii." },
	tuck = { ".ii.ii.." },
}
local function hf(bx, by, hx, hy, legs, extra, shut, lx)
	local f = { at(hen.body, bx, by), at(shut and hen.shut or hen.head, hx, hy) }
	if legs then table.insert(f, 1, at(legs, lx or 6, 13)) end
	for _, e in ipairs(extra or {}) do f[#f+1] = e end
	return f
end

local chicken = { name = "chicken", w = 20, h = 16, tags = {
	{ name = "idle", loop = true, frames = { {700, hf(3,6, 11,3, hen.stand)}, {250, hf(3,6, 11,4, hen.stand)} } },
	{ name = "walk", loop = true, frames = {
		{120, hf(3,6, 12,3, hen.stepA)}, {120, hf(3,5, 11,2, hen.stand)},
		{120, hf(3,6, 12,3, hen.stepC)}, {120, hf(3,5, 11,2, hen.stepB)} } },
	{ name = "peck", loop = true, frames = {
		{300, hf(3,6, 11,4, hen.stand)},
		{120, hf(3,6, 13,8, hen.stand, { at(hen.neck, 12, 8) })},
		{100, hf(3,6, 13,10, hen.stand, { at(hen.neck, 12, 9) })},
		{120, hf(3,6, 13,8, hen.stand, { at(hen.neck, 12, 8) })},
		{100, hf(3,6, 13,10, hen.stand, { at(hen.neck, 12, 9) })} } },
	{ name = "flap", loop = true, frames = {
		{80, hf(3,5, 13,3, hen.stepA, { at(hen.up, 4, 3), at(hen.neck, 12, 7) })},
		{80, hf(3,4, 13,2, hen.tuck,  { at(hen.neck, 12, 6), at(hen.up, 6, 3) })},
		{80, hf(3,5, 13,3, hen.stepC, { at(hen.neck, 12, 7), at(hen.down, 4, 8) })},
		{80, hf(3,4, 13,2, hen.tuck,  { at(hen.neck, 12, 6), at(hen.down, 4, 7) })} } },
	{ name = "sleep", loop = true, frames = {
		{900, hf(3,8, 9,6, nil, nil, true)}, {900, hf(3,8, 9,7, nil, nil, true)} } },
	{ name = "dead", loop = false, frames = {
		{600, { at(hen.body, 3, 7), at({ "BBBk.", "BJBio", "BBBk." }, 12, 11), at({ "i.i", ".i.i" }, 7, 5) }} } },
}}

-- ------------------------------------------------------------ CRAB (walks sideways; its eyes lean to the way it faces)
local cr = {
	shell = { "..RRRR..", ".RRRRQQ.", "QRRQQQQQ", "QQQQQQQQ", ".PPQQPP." },
	-- eyes: looking out at the screen (a short moment at rest, and hiding)
	-- two looks, and each crab keeps one: B with pupils turned in, D tall with them low
	eyes = { "BB....BB", "BK....KB", ".Q....Q.", "..Q..Q.." },
	eyesD = { "BB....BB", "BB....BB", "BK....KB", ".Q....Q.", "..Q..Q.." },
	-- leaning to the side it faces, so its front and its behind are plain
	side = { "..BB.BB", "..BK.BK", ".Q..Q..", "Q..Q..." },
	-- the same, drawn in closer so a raised claw has room
	up = { ".BB.BB", ".BK.BK", ".Q..Q.", ".Q..Q." },
	clawL = { "R..R.", "RR.RR", "RRRRQ", ".QQQ." },
	clawR = { ".R..R", "RR.RR", "QRRRR", ".QQQ." },
	shutL = { ".RRR.", "RRRRR", ".RRRQ", "..QQ." },
	shutR = { ".RRR.", "RRRRR", "QRRR.", ".QQ.." },
	legs1 = { "PP......PP", "P.P....P.P" },
	legs2 = { ".PP....PP.", "..P....P.." },
	legs3 = { "PPP....PPP", "P........P" },
}
local function cf(dy, cl, cr_, legs, lx, ly, cy, eyes)
	local f = {}
	local left, right = cy or 5, ly or cy or 5
	if math.min(left, right) <= 4 then   -- a claw is up: hold both out, clear of the eyes
		lx, eyes = -1, eyes or cr.up
	end
	eyes = eyes or cr.side
	if legs then f[#f+1] = at(legs, 4, 11 + dy) end
	f[#f+1] = at(cr.shell, 5, 7 + dy)
	f[#f+1] = at(eyes, eyes == cr.side and 7 or (eyes == cr.eyes and 5 or 6), 3 + dy)
	f[#f+1] = at(cl, 1 + lx, left + dy)
	f[#f+1] = at(cr_, 12 - lx, right + dy)
	return f
end

local crab = { name = "crab", w = 20, h = 14, tags = {
	{ name = "idle", loop = true, frames = {
		{900, cf(0, cr.clawL, cr.clawR, cr.legs1, 0)}, {500, cf(0, cr.clawL, cr.clawR, cr.legs1, 0, nil, nil, cr.eyes)},
		{900, cf(0, cr.clawL, cr.clawR, cr.legs1, 0)}, {200, cf(0, cr.clawL, cr.shutR, cr.legs1, 0, 4)} } },
	{ name = "walk", loop = true, frames = {
		{90, cf(0, cr.clawL, cr.clawR, cr.legs1, 0)}, {90, cf(-1, cr.clawL, cr.clawR, cr.legs2, 0)},
		{90, cf(0, cr.clawL, cr.clawR, cr.legs3, 0)}, {90, cf(-1, cr.clawL, cr.clawR, cr.legs2, 0)} } },
	{ name = "eat", loop = true, frames = {
		{200, cf(0, cr.shutL, cr.clawR, cr.legs1, 3, 5, 7)}, {200, cf(0, cr.clawL, cr.shutR, cr.legs1, 0, 7, 5)} } },
	{ name = "pinch", loop = false, frames = {
		{150, cf(0, cr.clawL, cr.clawR, cr.legs3, 0, 2, 2)},
		{80,  cf(-1, cr.shutL, cr.shutR, cr.legs3, 1, 2, 2)},
		{250, cf(-1, cr.clawL, cr.clawR, cr.legs3, 0, 3, 3)} } },
	{ name = "hide", loop = false, frames = {
		{120, cf(1, cr.shutL, cr.shutR, cr.legs2, 2, 6, 6)},
		{120, { at(cr.eyes, 5, 8), at({ ".RRRRRR.", "RRRRQQQQ", "PPQQQQPP" }, 5, 10), at({ "RR" }, 3, 12), at({ "RR" }, 13, 12) }},
		{600, { at(cr.eyes, 5, 10), at({ "PPPPPP" }, 6, 13) }} } },
	{ name = "held", loop = true, frames = {
		{250, cf(0, cr.clawL, cr.clawR, cr.legs2, 0, 4, 4)}, {250, cf(0, cr.shutL, cr.shutR, cr.legs1, 0, 5, 5)} } },
}}

-- ------------------------------------------------------------ WILD BOAR
local bo = {
	body = {
		"...........J.J.J....",
		".........JJJJJJJJ...",
		".....DDMMMMMMJJJJJ..",
		"...DMMLLLLMMMMMMJJ..",
		"..DMLLLMMMMMMLLMMJ..",
		".JMMMMMMMMMMMMLMMMM.",
		"J.MMMMMMMMMMMMMMMMM.",
		"J.DMMMMMMMMMMMMMMMM.",
		"...DMMMMMMMMMMMMMD..",
		"....DDDDDMMMMDDDD..." },
	head = {
		"..J........",
		".JTJ.......",
		".DTDJ......",
		"DMMMMM.....",
		"MMMMMKMM...",
		"MMMMMMMMMT.",
		"DMMMMMMMMSS",
		".DMMMMMBSKS",
		"..DDMMBBSSS",
		"....DDDD..." },
	shutHead = {
		"..J........",
		".JTJ.......",
		".DTDJ......",
		"DMMMMM.....",
		"MMMMJJJM...",
		"MMMMMMMMMT.",
		"DMMMMMMMMSS",
		".DMMMMMBSKS",
		"..DDMMBBSSS",
		"....DDDD..." },
	stand = { "DD.JJ....DD.JJ", "DD.JJ....DD.JJ", "DD.JJ....DD.JJ", "KK.KK....KK.KK" },
	stepA = { "DD..JJ..DD..JJ", "DD...JJ.DD...J", "D.....J.D....J", "K.....KKK....K" },
	stepB = { "..DJJ.....DJJ.", "..DJJ.....DJJ.", "...DD......DD.", "...KK......KK." },
	stepC = { "DD.JJ....DD.JJ", ".DDJJ.....DDJJ", "..DDJ......DDJ", "..KKK......KKK" },
	gallopOut = { ".DDJJ.....DDJJ....", "DD..JJ.....DD.JJ..", "K....KK.....KK..KK" },
	gallopIn = { "....DDJJ..DDJJ....", ".....DDJJDDJJ.....", "......KKKKKK......" },
	paw = { "DD.JJ....DD...", "DD.JJ....DD.JJ.", "DD.JJ....DD...JJ", "KK.KK....KK....K" },
	paw2 = { "DD.JJ....DD.JJ", "DD.JJ....DDJJ.", "DD.JJ....DDJ..", "KK.KK....KKK.." },
}
local FAT = { rows = { 6, 7, 7 }, cols = { 8, 9, 11 } }
local function fatten(part)
	local rows = {}
	for r, row in ipairs(part) do
		local s = ""
		for c = 1, #row do
			s = s .. row:sub(c, c)
			for _, fc in ipairs(FAT.cols) do if fc == c then s = s .. row:sub(c, c) end end
		end
		rows[#rows+1] = s
		for _, fr in ipairs(FAT.rows) do if fr == r then rows[#rows+1] = s end end
	end
	return rows
end

local function boar_tags(fat)
	local body = fat and fatten(bo.body) or bo.body
	local dw, dh = fat and #FAT.cols or 0, fat and #FAT.rows or 0
	local BX, BY = 4 - (fat and 1 or 0), 8 - dh
	local HX, HY = 19 + dw - (fat and 1 or 0), 8
	-- bob moves the body, head = how far the head sits from its usual place
	local function f(legs, bob, hx, hy, opt)
		opt = opt or {}
		local out = { at(legs, (opt.lx or 7) + (fat and 1 or 0), opt.ly or 18),
			at(body, BX, BY + bob), at(opt.shut and bo.shutHead or bo.head, HX + hx, HY + hy + bob) }
		out.fx = opt.fx
		return out
	end
	local function dust(x, y) return at({ ".ww..", "wwww.", ".wwww" }, x, y) end
	local function puff(x, y) return at({ ".BB", "BBB", "BB." }, x, y) end
	local star = { ".o.", "ooo", ".o." }
	local function stars(k)
		local spots = { { {22,3}, {31,6} }, { {26,2}, {28,7} }, { {30,3}, {21,6} } }
		return { at(star, spots[k][1][1] + dw, spots[k][1][2]), at(star, spots[k][2][1] + dw, spots[k][2][2]) }
	end
	local mud = { "..1111..", "11111111", ".111111." }
	local function upside_down(part)
		local out = {}
		for r = #part, 1, -1 do out[#out+1] = part[r] end
		return out
	end
	local function roll(tilt, legs_up)
		return { at(legs_up, 8 + tilt, BY - 1), at(upside_down(body), BX, BY + 3), at(bo.head, HX - 1, HY + 4 - tilt),
			at({ "11....111......11", ".1111111111111111111." }, 5 + tilt, 20) }
	end
	local up = { "KK.KK....KK.KK", "DD.JJ....DD.JJ", "DD.JJ....DD.JJ", "DD.JJ....DD.JJ" }
	local upB = { "KK..KK..KK..KK", "DD..JJ..DD..JJ", ".DD.JJ...DD.JJ", ".DD.JJ...DD.JJ" }
	return {
		{ name = "idle", loop = true, frames = { {900, f(bo.stand, 0, 0, 0)}, {350, f(bo.stand, 0, 0, 1)} } },
		{ name = "walk", loop = true, frames = {
			{150, f(bo.stepA, 0, 0, 0)}, {150, f(bo.stepB, -1, 0, 0)}, {150, f(bo.stepC, 0, 0, 1)}, {150, f(bo.stand, -1, 0, 0)} } },
		{ name = "graze", loop = true, frames = {
			{400, f(bo.stand, 0, 1, 4)}, {200, f(bo.stand, 0, 2, 4)}, {400, f(bo.stand, 0, 1, 5, {shut=true})}, {200, f(bo.stand, 0, 2, 4)} } },
		{ name = "mud_roll", loop = true, frames = {
			{300, roll(0, up)}, {200, roll(1, upB)}, {300, roll(0, up)}, {200, roll(-1, upB)} } },
		-- one second in all: the warning before a charge
		{ name = "warn", loop = false, frames = {
			{200, f(bo.stand, 0, 0, 1)},
			{200, f(bo.paw,  0, 0, 3, { fx = { puff(HX + 11, HY + 8) } })},
			{200, f(bo.paw2, 0, -1, 3, { fx = { dust(6, 19) } })},
			{200, f(bo.paw,  0, 0, 3, { fx = { puff(HX + 11, HY + 7), dust(2, 18) } })},
			{200, f(bo.paw2, 1, -1, 3, { fx = { dust(5, 19), dust(1, 16) } })} } },
		{ name = "charge", loop = true, frames = {
			{90, f(bo.gallopOut, -1, 1, 2, { lx = 5, ly = 18, fx = { dust(1, 19) } })},
			{90, f(bo.stand, -1, 1, 2, { fx = { dust(3, 17) } })},
			{90, f(bo.gallopIn, -1, 1, 3, { lx = 5, ly = 18, fx = { dust(2, 20), dust(0, 15) } })},
			{90, f(bo.stand, 0, 1, 3, { fx = { dust(5, 19) } })} } },
		{ name = "stunned", loop = true, frames = {
			{180, f(bo.stepC, 1, -2, 2, { shut = true, fx = stars(1) })},
			{180, f(bo.stepC, 1, -2, 3, { shut = true, fx = stars(2) })},
			{180, f(bo.stepC, 1, -2, 2, { shut = true, fx = stars(3) })} } },
		{ name = "dead", loop = false, frames = {
			{600, { at(up, 8, BY - 1), at(upside_down(body), BX, BY + 3), at(bo.shutHead, HX - 1, HY + 4) }} } },
	}
end

local boar = { name = "boar", w = 34, h = 24, tags = boar_tags(false) }
local boar_fat = { name = "boar_fat", w = 38, h = 24, tags = boar_tags(true) }

-- ------------------------------------------------------------ PARROT
local pa = {
	head = { ".lll..", "lkkkk.", "kkBBkN", "kBKBNNN", "kkBBkKK", ".kkkk.K" },
	talk = { ".lll..", "lkkkk.", "kkBBkN", "kBKBNNN", "kkBBkK.", ".kkkk..", "....KK." },
	body = { ".kkkk.", "XXkkkl", "ZXXkkl", "ZXXXkk", "ZZXXkk", ".ZZXk.", ".kZZ.." },
	tail = { "..kj", "..kj", ".kj.", ".kj.", "jj.." },
	feet = { "a..a", "aa.aa" },
	wingUp = { "o.......", "iXX.....", ".XXX....", "..XXXX..", "...XXXXk" },
	wingMid = { "iiXXXXXk", ".ZXXXX.." },
	wingDown = { "...XXXXk", "..XXXX..", ".XXX....", "iXX.....", "i......." },
	fly = { "........lll.", "......kkkBBk", "jjkkkkkkkBKBNN", "..jjkkkkkkkk.K", "....kkkkkk..." },
}
local RED = nil
local BLUE = { k = "n", j = "b", l = "m", X = "i", Z = "Q", i = "o", o = "B" }
local function parrot_tags(swap)
	local function perch(hx, hy, head, extra)
		local f = { at(pa.tail, 5, 15, swap), at(pa.body, 7, 9, swap), at(pa.feet, 9, 16, swap), at(head, 8 + hx, 4 + hy, swap) }
		for _, e in ipairs(extra or {}) do f[#f+1] = e end
		return f
	end
	local function fly(dy, wing, wy)
		local f = { at(pa.fly, 3, 8 + dy, swap), at(wing, 6, wy + dy, swap) }
		return f
	end
	local front = { "..llll..", ".lkkkkl.", "kBBkkBBk", "kBKkkKBk", "kkkNNkkk", ".kkNNkk.", "..kKKk.." }
	local frontShut = { "..llll..", ".lkkkkl.", "kkkkkkkk", "kJJkkJJk", "kkkNNkkk", ".kkNNkk.", "..kKKk.." }
	local tiltL = { ".llll...", "lkkkkl..", "kBBkkBBk", "kBKkkkBk", ".kkNNKBk", "..kNNkkk", "...kKKk." }
	local tiltR = mirror(tiltL)
	local puff = { "..kkkkkk..", ".XXkkkkll.", "XXXXkkkkll", "ZXXXXkkkkl", "ZZXXXXkkkk", ".ZZXXXkkk.", "..kkZZkk.." }
	local function face(head, dx, dy, extra)
		local f = { at(pa.tail, 5, 15, swap), at(pa.body, 7, 9, swap), at(pa.feet, 9, 16, swap), at(head, 7 + dx, 3 + dy, swap) }
		for _, e in ipairs(extra or {}) do f[#f+1] = e end
		return f
	end
	local function ball(dx, shut)
		return { at(pa.tail, 5, 15, swap), at(puff, 5 + dx, 9, swap), at(pa.feet, 9, 16, swap), at(shut and frontShut or front, 6 + dx, 4, swap) }
	end
	local back = mirror(pa.head)
	local cute = {
		-- looks straight at you and tips its head one way, then the other
		{ name = "tilt", loop = false, frames = {
			{250, face(front, 0, 0)}, {600, face(tiltL, -1, 0)}, {150, face(front, 0, 0)}, {600, face(tiltR, 1, 0)}, {200, face(frontShut, 0, 0)}, {300, face(front, 0, 0)} } },
		{ name = "dance", loop = true, frames = {
			{140, with(perch(2, -2, pa.head, { at(pa.wingUp, 4, 5, swap) }), at(NOTE, 18, 2))},
			{140, perch(0, 2, pa.head)},
			{140, with(perch(-1, -2, pa.talk, { at(pa.wingUp, 4, 5, swap) }), at(NOTE, 1, 1))},
			{140, perch(0, 2, pa.head)} } },
		{ name = "preen", loop = true, frames = {
			{220, perch(-2, 2, back)}, {140, perch(-2, 4, back)}, {140, perch(-2, 3, back)}, {140, perch(-2, 4, back)}, {500, perch(0, 0, pa.head)} } },
		-- puffs up into a ball, shakes, settles with a happy blink
		{ name = "fluff", loop = false, frames = {
			{200, perch(0, 1, pa.head)}, {90, ball(-1, true)}, {90, ball(1, true)}, {90, ball(-1, true)}, {90, ball(1, true)},
			{700, with(ball(0, true), at(HEART, 17, 2))}, {300, face(front, 0, 0)} } },
	}
	local tags = {
		{ name = "perch", loop = true, frames = { {900, perch(0, 0, pa.head)}, {200, perch(0, 1, pa.head)} } },
		{ name = "look", loop = false, frames = {
			{300, perch(0, 0, pa.head)}, {500, perch(1, -1, pa.head)}, {200, perch(-1, 0, pa.head)}, {300, perch(0, 0, pa.head)} } },
		{ name = "talk", loop = true, frames = {
			{130, perch(1, 0, pa.talk)}, {130, perch(1, -1, pa.head)}, {130, perch(1, 1, pa.talk)}, {130, perch(0, 0, pa.head)} } },
		{ name = "screech", loop = false, frames = {
			{120, perch(1, -1, pa.talk)},
			{120, perch(1, -1, pa.talk, { at(pa.wingUp, 4, 5, swap) })},
			{120, { at(pa.tail, 5, 13, swap), at(pa.body, 7, 7, swap), at(pa.talk, 9, 2, swap), at(pa.wingDown, 4, 10, swap) }} } },
		{ name = "fly", loop = true, frames = {
			{90, fly(1, pa.wingUp, 5)}, {90, fly(0, pa.wingMid, 9)}, {90, fly(-1, pa.wingDown, 11)}, {90, fly(0, pa.wingMid, 9)} } },
	}
	for _, c in ipairs(cute) do tags[#tags+1] = c end
	return tags
end
local parrot_red = { name = "parrot_red", w = 22, h = 20, tags = parrot_tags(RED) }
local parrot_blue = { name = "parrot_blue", w = 22, h = 20, tags = parrot_tags(BLUE) }

-- ------------------------------------------------------------ MONKEY
local mo = {
	head = { "..1222...", ".1222222.", "e12222ee.", "ee22eKeeK", "e122eeeee", ".12eeeeee", "..12ee1K.", "...111..." },
	shut = { "..1222...", ".1222222.", "e12222ee.", "ee22e1ee1", "e122eeeee", ".12eeeeee", "..12ee1K.", "...111..." },
	open = { "..1222...", ".1222222.", "e12222ee.", "ee22eKeeK", "e122eeeee", ".12eeKKKe", "..12eKjK.", "...111..." },
	sit = { "..222..", ".22222.", "122233.", "1222331", "1222231", "1222222", ".11.111" },
	armRest = { "22..", ".22.", ".22.", "..ee" },
	armMouth = { "..ee", ".22.", "22..", "2..." },
	armOut = { "222ee", "22.ee" },
	feet = { ".ee.ee", },
	tailSit = { ".11...", "1..1..", "1.....", "1.....", ".1....", "..1111" },
	back = { "...222222...", ".2222222222.", "122222222233", "12222222233.", ".1222223333." },
	walkA = { "12......12..", "12.......12.", "1.........2.", "ee........ee" },
	walkB = { "..12..12....", "..12..12....", "...1...2....", "...ee..ee..." },
	walkC = { "..12.....12.", ".12.....12..", ".1......2...", "ee.....ee..." },
	runOut = { ".12.....12...", "12.......22..", "ee........ee." },
	runIn = { "...12..12....", "....12212....", ".....eeee...." },
	tailUp = { ".11..", "1..1.", "1....", "1....", ".1...", "..1..", "...11" },
}
local function mf(head, hx, hy, extra)
	local f = { at(mo.tailSit, 3, 13), at(mo.sit, 7, 12), at(head, 8 + hx, 5 + hy), at(mo.feet, 9, 19) }
	for _, e in ipairs(extra or {}) do f[#f+1] = e end
	return f
end
local function mw(legs, bob, head, hx, hy, extra)
	local f = { at(mo.tailUp, 2, 6 + bob), at(legs, 6, 16), at(mo.back, 5, 11 + bob), at(head or mo.head, 13 + (hx or 0), 6 + bob + (hy or 0)) }
	for _, e in ipairs(extra or {}) do f[#f+1] = e end
	return f
end

local monkey = { name = "monkey", w = 26, h = 21, tags = {
	{ name = "sit", loop = true, frames = {
		{900, mf(mo.head, 0, 0, { at(mo.armRest, 11, 14) })}, {200, mf(mo.shut, 0, 0, { at(mo.armRest, 11, 14) })},
		{700, mf(mo.head, 0, 1, { at(mo.armRest, 11, 14) })} } },
	{ name = "walk", loop = true, frames = {
		{140, mw(mo.walkA, 0)}, {140, mw(mo.walkB, -1)}, {140, mw(mo.walkC, 0)}, {140, mw(mo.walkB, -1)} } },
	{ name = "run", loop = true, frames = {
		{90, mw(mo.runOut, 0, nil, 1, 1)}, {90, mw(mo.walkB, -2)}, {90, mw(mo.runIn, -1, nil, 0, 1)}, {90, mw(mo.walkB, 0)} } },
	{ name = "grab", loop = false, frames = {
		{150, mw(mo.walkB, 0, nil, 0, 1)},
		{120, mw(mo.walkC, 1, nil, 0, 3, { at({ "22..", ".22.", "..ee" }, 18, 16) })},
		{220, mw(mo.walkC, 1, nil, 0, 3, { at({ "22...", ".222.", "...ee" }, 18, 17) })},
		{150, mw(mo.walkB, 0, nil, 0, 1, { at(mo.armOut, 18, 13) })} } },
	-- it holds the thing at pixel (21, 12) of the frame: draw the item there
	{ name = "carry", loop = true, frames = {
		{120, mw(mo.walkA, 0, nil, -1, -1, { at(mo.armOut, 17, 12) })}, {120, mw(mo.walkB, -1, nil, -1, -1, { at(mo.armOut, 17, 12) })},
		{120, mw(mo.walkC, 0, nil, -1, -1, { at(mo.armOut, 17, 12) })}, {120, mw(mo.walkB, -1, nil, -1, -1, { at(mo.armOut, 17, 12) })} } },
	{ name = "eat", loop = true, frames = {
		{220, mf(mo.head, 0, 1, { at(mo.armMouth, 12, 12), at({ "kk", "kj" }, 15, 11) })},
		{220, mf(mo.shut, 0, 0, { at(mo.armMouth, 12, 13), at({ "kk" }, 15, 12) })} } },
	{ name = "hit", loop = false, frames = {
		{100, mf(mo.open, -2, -1, { at(mo.armOut, 12, 10) })}, {250, mw(mo.walkB, -1, mo.open, -1, -1)} } },
}}

-- ------------------------------------------------------------ cute extras (new rows go last, so older rows keep their place)
local function add(a, name, loop, frames) a.tags[#a.tags+1] = { name = name, loop = loop, frames = frames } end

local back = mirror(hen.head)
local function preen(dy, hx)
	return { at(hen.stand, 6, 13), at(hen.body, 3, 6), at(back, hx, dy), at(hen.neck, 11, 8) }
end
local function ruffle(dx)
	local f = hf(3 + dx, 6, 11 + dx, 4, hen.stand, { at(hen.up, 4 + dx, 5), at(hen.down, 5 + dx, 8) }, true)
	return f
end
add(chicken, "preen", true, {
	{200, preen(5, 8)}, {140, preen(7, 6)}, {140, preen(6, 7)}, {140, preen(7, 6)}, {500, hf(3,6, 11,3, hen.stand)} })
add(chicken, "shake", false, {
	{150, hf(3,7, 11,5, hen.stand, nil, true)}, {70, ruffle(-1)}, {70, ruffle(1)}, {70, ruffle(-1)}, {70, ruffle(1)},
	{600, hf(3,7, 11,4, hen.stand, nil, true)} })
add(chicken, "happy_hop", false, {
	{120, hf(3,7, 11,5, hen.stand)},
	{120, hf(3,4, 11,1, hen.tuck, { at(hen.up, 5, 2) })},
	{120, with(hf(3,3, 11,1, hen.tuck, { at(hen.down, 5, 5) }, true), at(HEART, 1, 1))},
	{120, hf(3,6, 11,4, hen.stand)},
	{500, with(hf(3,6, 11,3, hen.stand, nil, true), at(HEART, 1, 0))} })

local function moved(frame, dx, dy)
	local out = {}
	for _, p in ipairs(frame) do out[#out+1] = at(p[1], p[2] + dx, p[3] + (dy or 0), p.swap) end
	return out
end
-- one claw up high, rocking side to side
local function hello(x, open) return cf(0, cr.clawL, open and cr.clawR or cr.shutR, cr.legs1, 0, x, 1) end
local function helloAt(x, open)
	local f = hello(0, open)
	f[#f][2] = math.min(x + 1, 13); f[#f][3] = 1; f[#f-1][3] = 5
	return f
end
add(crab, "wave", false, {
	{150, cf(0, cr.clawL, cr.clawR, cr.legs1, 0)}, {160, helloAt(12, true)}, {160, helloAt(13, true)},
	{160, helloAt(12, true)}, {160, helloAt(13, true)}, {300, helloAt(12, false)} })
add(crab, "dance", true, {
	{160, with(moved(cf(0, cr.clawL, cr.clawR, cr.legs2, 0, 7, 1), -1, 0), at(NOTE, 15, 0))},
	{160, cf(-1, cr.shutL, cr.shutR, cr.legs1, 0, 3, 3)},
	{160, with(moved(cf(0, cr.clawL, cr.clawR, cr.legs2, 0, 1, 7), 1, 0), at(NOTE, 0, 0))},
	{160, cf(-1, cr.shutL, cr.shutR, cr.legs1, 0, 3, 3)} })
local bubble = { ".uu.", "u..u", "u..u", ".uu." }
local dot = { "uu", "uu" }
local function blow(...) return with(cf(0, cr.shutL, cr.shutR, cr.legs1, 2, 7, 7), ...) end
add(crab, "bubbles", true, {
	{250, blow(at(dot, 8, 7))}, {250, blow(at(bubble, 8, 3), at(dot, 10, 7))},
	{250, blow(at(bubble, 7, 1), at(bubble, 10, 4))}, {350, blow(at(dot, 6, 0), at(bubble, 11, 1), at(dot, 8, 6))} })

-- the second look: the same animations wherever it looks out, a pixel taller
for _, name in ipairs({ "idle", "hide" }) do
	for _, t in ipairs(crab.tags) do
		if t.name == name then
			local frames = {}
			for _, fr in ipairs(t.frames) do
				local f = {}
				for i, p in ipairs(fr[2]) do f[i] = p[1] == cr.eyes and at(cr.eyesD, p[2], p[3] - 1) or p end
				frames[#frames+1] = { fr[1], f }
			end
			add(crab, name .. "_d", t.loop, frames)
			break
		end
	end
end
-- a pixel of room at each side, for claws held out
for _, t in ipairs(crab.tags) do
	for _, fr in ipairs(t.frames) do
		local f = moved(fr[2], 1, 0)
		if fr[2].fx then f.fx = moved(fr[2].fx, 1, 0) end
		fr[2] = f
	end
end

-- the monkey turns to look at you
mo.front = { "...12221...", "..1222221..", ".12ee2ee21.", "ee2eKeKe2ee", "ee2eeeee2ee", ".12ee1ee21.", ".12eeeee21.", "..12KKK21..", "...11111..." }
local function face(rows)
	local out = {}
	for i = 1, 12 do out[i] = rows[i] or mo.front[i] or "" end
	return out
end
-- the tongue hangs over the chest, so it carries its own darker edge
local tongue = face({ [7] = "..12KKK21..", [8] = "..12pqp21..", [9] = "...1pqp1...", [10] = "....ppp....", [11] = "" })
local tongueSide = face({ [4] = "ee2e1eKe2ee", [7] = "..12eKKK1..", [8] = "..122pqp1..", [9] = ".....ppqp..", [10] = "......ppp..", [11] = "" })
local smile = face({ [4] = "ee2e1e1e2ee" })
local function look(head, dy, extra)
	local f = { at(mo.tailSit, 3, 13), at(mo.sit, 7, 12), at(head, 5, 5 + (dy or 0)), at(mo.feet, 9, 19) }
	for _, e in ipairs(extra or {}) do f[#f+1] = e end
	return f
end
add(monkey, "tongue", false, {
	{250, mf(mo.head, 0, 0, { at(mo.armRest, 11, 14) })}, {300, look(mo.front)},
	{350, look(tongue)}, {140, look(tongueSide, -1)}, {140, look(tongue)}, {140, look(tongueSide, -1)},
	{500, look(tongue)}, {350, with(look(smile), at(HEART, 19, 4))} })
local hand = { "ee", "e2", ".2", ".2", ".2" }
add(monkey, "scratch", true, {
	{120, mf(mo.shut, 0, 1, { at(hand, 7, 6) })}, {120, mf(mo.shut, 0, 1, { at(hand, 9, 5) })},
	{120, mf(mo.shut, 0, 1, { at(hand, 7, 6) })}, {120, mf(mo.shut, 0, 1, { at(hand, 9, 5) })},
	{500, mf(mo.head, 0, 0, { at(mo.armRest, 11, 14) })} })
add(monkey, "clap", true, {
	{130, look(smile, 0, { at({ "22ee" }, 4, 14), at({ "ee22" }, 15, 14) })},
	{130, with(look(smile, -1, { at({ "22ee..ee22" }, 6, 15) }), at(HEART, 20, 3))},
	{130, look(smile, 0, { at({ "22ee" }, 4, 14), at({ "ee22" }, 15, 14) })},
	{130, look(smile, -1, { at({ "22eeee22" }, 6, 15) })} })

-- ------------------------------------------------------------ writing files
local function render(a, frame)
	local img = Image(a.w, a.h)
	for _, p in ipairs(frame) do paint(img, p[1], p[2], p[3], p.swap) end
	outline(img)
	local fx = Image(a.w, a.h)
	for _, p in ipairs(frame.fx or {}) do paint(fx, p[1], p[2], p[3], p.swap) end
	return img, fx
end

local function export(a)
	local spr = Sprite(a.w, a.h, ColorMode.RGB)
	spr.layers[1].name = "animal"
	local fxl = spr:newLayer(); fxl.name = "effects"
	local n, cols = 0, 0
	for _, t in ipairs(a.tags) do cols = math.max(cols, #t.frames) end
	local sheet = Image(a.w * cols, a.h * #a.tags)
	local ranges, meta = {}, {}
	for row, t in ipairs(a.tags) do
		local first = n + 1
		local ms = {}
		for i, fr in ipairs(t.frames) do
			n = n + 1
			if n > 1 then spr:newEmptyFrame(n) end
			local img, fx = render(a, fr[2])
			spr:newCel(spr.layers[1], n, img, Point(0, 0))
			spr:newCel(fxl, n, fx, Point(0, 0))
			spr.frames[n].duration = fr[1] / 1000
			ms[#ms+1] = fr[1]
			sheet:drawImage(img, Point((i - 1) * a.w, (row - 1) * a.h))
			sheet:drawImage(fx, Point((i - 1) * a.w, (row - 1) * a.h))
		end
		ranges[#ranges+1] = { first, n, t.name }
		meta[#meta+1] = string.format('    "%s": {"row": %d, "loop": %s, "ms": [%s]}', t.name, row - 1, tostring(t.loop), table.concat(ms, ", "))
	end
	for _, r in ipairs(ranges) do local tag = spr:newTag(r[1], r[2]); tag.name = r[3] end
	spr:saveAs("art/source/animals_" .. a.name .. ".aseprite")
	sheet:saveAs("art/animals/" .. a.name .. ".png")
	local f = assert(io.open("art/animals/" .. a.name .. ".json", "w"))
	f:write(string.format('{\n  "frame": [%d, %d],\n  "foot": [%d, %d],\n  "tags": {\n%s\n  }\n}\n', a.w, a.h, a.w // 2, a.h - 1, table.concat(meta, ",\n")))
	f:close()
	spr:close()
end

app.fs.makeAllDirectories("art/animals")
for _, a in ipairs({ chicken, crab, boar, boar_fat, parrot_red, parrot_blue, monkey }) do export(a) end

-- ------------------------------------------------------------ drops, mud wallow, charge path
local function still(folder, name, w, h, rows, line)
	local img = Image(w, h)
	local wide = 0
	for _, r in ipairs(rows) do wide = math.max(wide, #r) end
	paint(img, rows, (w - wide) // 2, (h - #rows) // 2)
	if line ~= false then outline(img) end
	local spr = Sprite(w, h, ColorMode.RGB)
	spr:newCel(spr.layers[1], 1, img, Point(0, 0))
	spr:saveAs("art/source/" .. folder .. "_" .. name .. ".aseprite")
	img:saveAs("art/" .. folder .. "/" .. name .. ".png")
	spr:close()
end

local feather = {
	"..........BB", "........BBBv", ".......BBvv.", "......BBwvv.", ".....BvwBv..", "....BvwBvv..",
	"...BvwBvv...", "...vwBvv....", "...wvv......", "..w.........", ".w.........." }
local function recolour(rows, m)
	local out = {}
	for _, r in ipairs(rows) do out[#out+1] = (r:gsub(".", m)) end
	return out
end
still("materials", "feather_white", 16, 16, feather)
still("materials", "feather_red", 16, 16, recolour(feather, { B = "l", v = "k", w = "o" }))
still("materials", "feather_blue", 16, 16, recolour(feather, { B = "m", v = "n", w = "o" }))
still("materials", "hide", 16, 16, {
	".2........2.", "22M2....2M22", ".2MMMMMMMM2.", "..MLLLLLLM..", "..MLMLLMLM..", "..MLLLLLLM..",
	".2MLLMLLLM2.", "22MMMMMMMM22", ".2........2." })
still("materials", "leather", 16, 16, {
	"..333333333.", ".33w33333332", ".3w333333332", ".33333333322", ".33333333222", ".22222222...", "..2222222..." })
still("materials", "fat", 16, 16, { "...BBBv...", "..BBBBBvv.", ".BBvBBBBvv", "BBBBBBvvBv", "vBBvBBBBvN", ".vvvBBvvN.", "...NNNN..." })
still("materials", "bone", 16, 16, {
	".........BB.", "........BBBB", "........vBBv", ".......vBv..", "......vBv...", ".....vBv....",
	"....vBv.....", "..vvBv......", ".BBBv.......", ".BBBB.......", "..BB........" })
still("materials", "tusk", 16, 16, {
	"...........B", "..........BB", "..........Bv", ".........BBv", "........BBv.", "......BBBv..",
	"...BBBBvv...", ".eeBBvv.....", ".3e........." })
still("materials", "red_claw", 16, 16, {
	"....lll.....", "..llkkk.....", ".llk........", ".lkk.....l..", ".lkk....lk..", ".lkkkk.lkk..",
	"..kkkkkkkj..", "...kkkkkj...", ".....jjj....", ".....vv....." })
still("items", "meat", 16, 16, {
	"....lllll...", "..llkkkkll..", ".lkkBkkkkkl.", "lkkBkkkkkkkj", "lkkkkkkBkkkj", ".kkkkkBkkkj.",
	"..jkkkkkkj..", "....jjjj...." })
still("items", "cooked_meat", 16, 16, {
	"....33333...", "..33222233..", ".322122222..", "32221222122j", "322222122122", ".222221221..",
	"..11222221..", "....1111...." })
still("items", "dried_meat", 16, 16, {
	"..........11", "........11PP", "......11PPP1", ".....1PPQP1.", "...11PQPP1..", "..1PPQPP1...",
	".1PPPPP1....", "1PPP11......", ".11........." })
-- the crab's icon is the crab itself, so the two never differ
for _, c in ipairs({ { "crab" }, { "cooked_crab", { R = "l", Q = "k", P = "j" } } }) do
	local frame = {}
	for _, p in ipairs(crab.tags[1].frames[1][2]) do frame[#frame+1] = at(p[1], p[2] - 2, p[3], c[2]) end
	local img = render({ w = 16, h = 16 }, frame)
	local spr = Sprite(16, 16, ColorMode.RGB)
	spr:newCel(spr.layers[1], 1, img, Point(0, 0))
	spr:saveAs("art/source/items_" .. c[1] .. ".aseprite")
	img:saveAs("art/items/" .. c[1] .. ".png")
	spr:close()
end

still("spots", "mud_wallow", 44, 26, {
	"..............111111111.............",
	".........11111222222222111111.......",
	".....1111222221111111222222221111...",
	"...11222111111111111111111112222111.",
	".112211111JJJJJ1111111111111111112211",
	"1221111JJJ111111111111333111111111221",
	"12111JJJ11111111111133111111111111121",
	"121111111111333111111111111JJJJ111121",
	"1221111133311111111111111JJJ111111221",
	".11221111111111111JJJJ11111111112211.",
	"...112222111111111111111111112221....",
	"......11112222221111112222222111.....",
	"..........111111222222111111.........",
	"................111111..............." }, false)
-- one tile of the reddish strip that shows where a boar will charge; repeat it along the path
still("spots", "charge_path", 8, 8, {
	"..k.....", "......l.", ".l...k..", "....kk..", "k...k...", "......k.", "..kl....", ".....l.." }, false)
