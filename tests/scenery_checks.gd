extends RefCounted
## Scenery: the same everywhere, full enough, and never changing what you can pick up or walk on.

const T = preload("res://scripts/tune.gd")


static func run(World, check: Callable) -> void:
	var a = World.IslandMap.new("sector1")
	var b = World.IslandMap.new("sector1")
	var k := Vector2i((Vector2(8685, 11355) * a.scale / a.decor.CELL).floor())
	var one: Dictionary = a.decor.cell(k).scenery
	check.call(str(one) == str(b.decor.cell(k).scenery), "scenery comes out the same on two PCs")
	check.call(one.pieces > 150, "the Berry Meadow is full: %d pieces in one square" % one.pieces)
	check.call(not one.sway.is_empty(), "some plants sway")
	var low := 100000
	var seen := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	while seen < 100:
		var p: Vector2 = a.spawns[0] + Vector2(rng.randf_range(-9000, 9000), rng.randf_range(-20000, 2000))
		var view := Rect2(p - Vector2(426, 240), Vector2(853, 480))
		var grass := true
		for c in [view.position, view.end, p, Vector2(view.end.x, view.position.y), Vector2(view.position.x, view.end.y)]:
			grass = grass and a.decor.ground_at(c) == "grass" and a.wild_ground(c)
		if not grass:
			continue
		seen += 1
		var n := 0
		var c0 := Vector2i((view.position / a.decor.CELL).floor())
		var c1 := Vector2i((view.end / a.decor.CELL).floor())
		for y in range(c0.y, c1.y + 1):
			for x in range(c0.x, c1.x + 1):
				var s: Dictionary = a.decor.cell(Vector2i(x, y)).scenery
				for i in range(0, s.pos.size(), 4):
					n += int(view.has_point(s.pos[i + 3]))
		low = mini(low, n)
	check.call(low >= 60, "no grassland view is empty: the barest of 100 has %d pieces" % low)
