extends RefCounted
## Soft borders: the ground pictures fit the areas in the code, and "is this sand?" is right. The colours themselves
## are compared with what is drawn by tests/ground_look.gd, which needs a window.

const Plants = preload("res://scripts/plants.gd")
const Dump = preload("res://tools/dump_ground_ids.gd")


static func run(World, check: Callable) -> void:
	var map = World.IslandMap.new("sector1")
	var z = map.zones
	var raw: Image = Dump.raw(map)
	var kept: Image = (load("res://art/map/ground_ids.png") as Texture2D).get_image()
	var wrong := 0
	for y in raw.get_height():
		for x in raw.get_width():
			var c := raw.get_pixel(x, y)
			if c.r8 != 255:   # water takes its neighbour's ground, in the python step
				var k := kept.get_pixel(x, y)
				wrong += int(c.r8 != k.r8 or c.g8 != k.g8)
	check.call(raw.get_size() == kept.get_size() and wrong == 0,
		"art/map/ground_ids.png fits the areas (%d pixels differ: run tools/dump_ground_ids.gd, then tools/gen_ground_ids.py, see docs/islands.md)" % wrong)

	var other = World.IslandMap.new("sector1")   # the server's own map, against a player's
	var w = World.new()
	w.map = other
	var around: Image = (load("res://art/map/ground_around.png") as Texture2D).get_image()
	for want in [[0, true, "sand"], [4, false, "grass"], [8, false, "stone"]]:
		var seen := 0
		var right := 0
		var same := 0
		for y in range(3, around.get_height() - 3, 7):
			for x in range(3, around.get_width() - 3, 7):
				var a := around.get_pixel(x, y)
				if seen >= 60 or a.g8 <= 200 or a.r8 != want[0]:
					continue
				var p: Vector2 = (z.Areas.ORIGIN + Vector2(x + 0.5, y + 0.5) * z.TEX_PIXEL) * map.scale
				seen += 1
				right += int(z.shown_sand(p) == want[1])
				same += int((Plants.soil_at(w, p) == "sand") == z.shown_sand(p) or Plants.soil_at(w, p) == "wet")
		check.call(seen >= 20 and right == seen and same == seen, "deep in the %s, shown_sand is %s and the server agrees (%d of %d)" % [want[2], want[1], right, seen])
	w.free()
