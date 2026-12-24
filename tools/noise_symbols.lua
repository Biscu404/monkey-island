-- The symbols for sounds you can see (scripts/noise.gd). Run from the repo root:
--   aseprite -b --script tools/noise_symbols.lua
-- Writes art/ui/noise_<shape>.png and art/source/ui_noise_<shape>.aseprite, one per shape in T.NOISE.
-- It OVERWRITES those files, so don't run it over art that was changed by hand.
--
-- 16 x 16, drawn twice as big on screen. They are told apart by shape; the main colour of each follows the
-- colour of its ripples in tune.gd. The rim is a darker shade of the colour beside it, as for the items.

local pc = app.pixelColor
local PAL = {
	-- hand
	A="eab39c", a="d98470", b="a85a4e",
	-- leaves and wood
	G="b4cf7c", g="7ba862", f="4c7a48",
	E="e6cc90", W="c9a46b", w="a57c4c", d="6e4c30",
	-- tin, steel
	B="eef0e6", C="bfd2d4", c="93b3b6", x="5f7b86",
	-- shell
	S="f7e8cd", s="e3c9a8", t="b3906e",
	-- red label
	l="d26f50", k="ac473c",
	-- speech
	P="fbf6e6", p="e9e0c6", q="bdb093",
	-- blows
	O="ffd56c", o="f0bd7c", n="d9a066", m="9c6c40",
	-- footprint
	F="e6d0b2", h="c6ab8c", j="92775c",
}
local function rgb(h) return pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end

local function outline(img)
	local out = img:clone()
	for y = 0, 15 do
		for x = 0, 15 do
			if pc.rgbaA(img:getPixel(x, y)) == 0 then
				for _, d in ipairs({ {0,-1}, {-1,0}, {1,0}, {0,1} }) do
					local a, b = x + d[1], y + d[2]
					if a >= 0 and b >= 0 and a < 16 and b < 16 and pc.rgbaA(img:getPixel(a, b)) > 0 then
						local p = img:getPixel(a, b)
						out:drawPixel(x, y, pc.rgba(math.floor(pc.rgbaR(p) * 0.45), math.floor(pc.rgbaG(p) * 0.45), math.floor(pc.rgbaB(p) * 0.49), 255))
						break
					end
				end
			end
		end
	end
	return out
end

local function symbol(shape, rows)
	assert(#rows == 16, shape)
	local img = Image(16, 16, ColorMode.RGB)
	img:clear()
	for y, row in ipairs(rows) do
		assert(#row == 16, shape .. " row " .. y)
		for x = 1, 16 do
			local ch = row:sub(x, x)
			if ch ~= "." then
				assert(PAL[ch], "no colour " .. ch)
				img:drawPixel(x - 1, y - 1, rgb(PAL[ch]))
			end
		end
	end
	img = outline(img)
	img:saveAs("art/ui/noise_" .. shape .. ".png")
	local spr = Sprite(16, 16, ColorMode.RGB)
	spr.cels[1].image = img
	spr:saveAs("art/source/ui_noise_" .. shape .. ".aseprite")
	spr:close()
end

-- help: an open hand
symbol("help", {
	"................",
	".......AA.......",
	"....AA.Aa.AA....",
	"....Aa.Aa.Aa....",
	"....Aa.Aa.Aa.AA.",
	"....Aa.Aa.Aa.Aa.",
	"....Aa.Aa.Aa.Aa.",
	"....Aaaaaaaaaaa.",
	".AA.Aaaaaaaaaab.",
	".Aaa.aaaaaaaaab.",
	"..Aaaaaaaaaaaab.",
	"...Aaaaaaaaaab..",
	"....Aaaaaaaabb..",
	".....aaaaaabb...",
	".....abbbbbb....",
	"................",
})
-- a tree on its way down: the leaning trunk, the crown, the broken stump and the air it pushes
symbol("fall", {
	"................",
	"..........GGg...",
	"....E...GGGgggg.",
	"..EE...GGggggggf",
	".E.....GgggggfgG",
	"E......ggggggfff",
	"........Wgggfff.",
	".......Wwd.ff...",
	"......Wwd.......",
	".....Wwd........",
	"....Wwd.........",
	"................",
	"..E.E...........",
	"..WEWE..........",
	"..Wwwd..........",
	"..Wwwd..........",
})
-- a plank snapped in two, splinters flying
symbol("plank", {
	"................",
	"................",
	".....E......E...",
	"......E....W....",
	"................",
	"EEEEEE...EEEEEEE",
	"WWWWW...EWWWWWWW",
	"WwwWWWW...WWwwWW",
	"WWWWWW...EWWWWWW",
	"WWWWWWWW...WWWWW",
	"wwwww...wwwwwwww",
	"dddddd...ddddddd",
	"................",
	"................",
	"................",
	"................",
})
-- a tin can, rattling
symbol("can", {
	"................",
	"......BBBB......",
	"....BBxxxxCC....",
	".x..CBBBBBCc..x.",
	"x...xxxxxxxx...x",
	"x...CBccccxx...x",
	"....lllllkkk....",
	"....lBllkkkk....",
	"....lllllkkk....",
	"....CBccccxx....",
	"....CBccccxx....",
	"....xxxxxxxx....",
	".....CCcccx.....",
	"................",
	"................",
	"................",
})
-- a scallop shell
symbol("shell", {
	"................",
	"................",
	"....SS.SS.SS....",
	"..SStSStSStSSs..",
	".SSstSStSStSsts.",
	".StsstsStSsstss.",
	".sstsstsstsstst.",
	"..stsststsstst..",
	"...tststststt...",
	"....tstststt....",
	".....tttttt.....",
	"...SSsssssstt...",
	"...Stt....stt...",
	"................",
	"................",
	"................",
})
-- an axe
symbol("axe", {
	"................",
	"........BB......",
	".......BCCc.....",
	"......BCcccx....",
	".....BCccccxw...",
	".....BccccxWwd..",
	"......ccxxWwdc..",
	".......xxWwdcx..",
	"........Wwd.x...",
	".......Wwd......",
	"......Wwd.......",
	".....Wwd........",
	"....Wwd.........",
	"...Wwd..........",
	"..Edd...........",
	"................",
})
-- a fight: two crossed lines
symbol("fight", {
	"................",
	".oo..........oo.",
	".onn........onm.",
	"..onn......onm..",
	"...onn....onm...",
	"....onn..onm....",
	".....onnonm.....",
	"......oOOm......",
	"......oOOm......",
	".....onmnnm.....",
	"....onm..nnm....",
	"...onm....nnm...",
	"..onm......nnm..",
	".onm........nnm.",
	".mm..........mm.",
	"................",
})
-- talk: a speech bubble with no words
symbol("talk", {
	"................",
	"................",
	"...PPPPPPPPPP...",
	"..PPppppppppp...",
	".PPppppppppppp..",
	".Pppppppppppppq.",
	".Pppppppppppppq.",
	".Ppppppppppppqq.",
	".ppppppppppppqq.",
	"..ppppppppppqq..",
	"...qqqpqqqqqq...",
	"....ppq.........",
	"....pq..........",
	"....q...........",
	"................",
	"................",
})
-- one bare footprint
symbol("step", {
	"................",
	".........FF.....",
	"....F.FF.Fh.....",
	"..F.h.hh.hj.....",
	"..h.............",
	"................",
	"...FFFFFhhhh....",
	"...Fhhhhhhhhj...",
	"...Fhhhhhhhhj...",
	"....Fhhhhhhj....",
	".....Fhhhhj.....",
	".....Fhhhj......",
	".....Fhhhhj.....",
	".....Fhhhhj.....",
	"......hhjj......",
	"................",
})
