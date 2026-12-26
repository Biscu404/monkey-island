-- aseprite -b --script ase.lua   (run from this folder, after draw.py): layered .aseprite sources in source/
local dir = app.fs.currentPath
local function read(p) local f = assert(io.open(p)); local s = f:read("a"); f:close(); return s end
for _, name in ipairs({ "lizard", "lizard_notail", "turtle", "hatchling" }) do
	local meta = json.decode(read(name .. ".json"))
	local w, h = meta.frame[1], meta.frame[2]
	local order = {}
	for tag, t in pairs(meta.tags) do order[#order + 1] = { tag, t } end
	table.sort(order, function(a, b) return a[2].row < b[2].row end)
	local spr = Sprite(w, h, ColorMode.RGB)
	local layers = { animal = spr.layers[1] }
	layers.animal.name = "animal"
	if name == "lizard" or name == "lizard_notail" then layers.tail = spr:newLayer(); layers.tail.name = "tail" end
	layers.effects = spr:newLayer(); layers.effects.name = "effects"
	local sheets = {}
	for k in pairs(layers) do sheets[k] = Image{ fromFile = app.fs.joinPath(dir, "build", name .. "__" .. k .. ".png") } end
	local n, ranges = 0, {}
	for _, o in ipairs(order) do
		local first = n + 1
		for col, ms in ipairs(o[2].ms) do
			n = n + 1
			if n > 1 then spr:newEmptyFrame() end
			spr.frames[n].duration = ms / 1000
			for k, layer in pairs(layers) do
				local img = Image(w, h, ColorMode.RGB)
				img:drawImage(sheets[k], Point(-(col - 1) * w, -o[2].row * h))
				if not img:isEmpty() then spr:newCel(layer, n, img, Point(0, 0)) end
			end
		end
		ranges[#ranges + 1] = { o[1], first, n }
	end
	for _, r in ipairs(ranges) do local t = spr:newTag(r[2], r[3]); t.name = r[1] end
	spr:saveAs(app.fs.joinPath(dir, "source", name .. ".aseprite"))
	spr:close()
end
for _, p in ipairs({ "nest_closed", "nest_open", "items/lizard", "items/lizard_tail", "items/turtle_shell", "items/turtle_shell_water" }) do
	local spr = Sprite{ fromFile = app.fs.joinPath(dir, p .. ".png") }
	spr:saveAs(app.fs.joinPath(dir, "source", app.fs.fileName(p) == "lizard" and "item_lizard.aseprite" or app.fs.fileName(p) .. ".aseprite"))
	spr:close()
end
