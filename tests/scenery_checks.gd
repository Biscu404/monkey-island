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
			grass = grass and a.decor.ground_at(c) == "grass" and a.wild_ground(c) and not a.decor.is_burnt(c)   # nothing grows on burnt ground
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


## Tall grass, inside a hosted world `w` on the small test island.
static func grass(World, w, check: Callable) -> void:
	var g: Dictionary = {}
	for one in w.map.decor.grass.patches_in(Rect2(Vector2(2000, 2790), Vector2.ZERO)):
		g = one
	check.call(not g.is_empty() and w.map.decor.grass.covers(g.pos), "the test island has a patch of tall grass")
	var tg = w.map.decor.grass
	tg.watch("Zed", g.pos, false, 10.0)
	check.call(not tg.hides("Zed", g.pos, 10.5) and tg.hides("Zed", g.pos, 11.1), "standing still in it for a second hides you")
	tg.watch("Zed", g.pos, true, 12.0)
	check.call(not tg.hides("Zed", g.pos, 12.1), "hitting, talking or a lit torch gives you away")
	w.disp[w.my_name] = g.pos + Vector2(60, 0)
	var near: bool = w._concealed(g.pos)
	w.disp[w.my_name] = g.pos + Vector2(400, 0)
	check.call(not near and w._concealed(g.pos), "a stash in it is seen only up close")
	w.light_grass(g.key)
	check.call(w.S.burnt.has(g.key) and w.grass_view.get(g.key, false), "a patch catches fire")
	w._grass_tick(T.GRASS_BURN + 1.0)
	check.call(not w.grass_view.get(g.key, true) and not tg.covers(g.pos), "it burns out and hides nothing")
	w.S.time += (T.GRASS_REGROW + 0.1) * T.DAY
	w._grass_tick(0.1)
	check.call(not w.S.burnt.has(g.key) and tg.covers(g.pos), "it grows back after two days")
	var one := {"n": T.GRASS_FIRE_MOST}
	w.light_grass(g.key, one)
	check.call(not w.S.burnt.has(g.key), "one fire takes only so many patches")
	var bytes: PackedByteArray = w.snapshot()
	check.call(not bytes_to_var(bytes.decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE)).has("burnt"), "burnt grass is not in the 20 times a second state")


## Flat rocks, in the same hosted world.
static func rock(w, check: Callable) -> void:
	check.call(w.map.rocks.size() == 1, "the test island has a flat rock")
	var key := "rock:0"
	check.call(w.drawing._sign_of(key).get("pos") == w.map.rocks[0] and w.drawing.size_of(key) == T.SIGN_PIXELS, "it takes a drawing like a sign")
	var sector = load("res://scripts/island_map.gd").new("sector1")
	check.call(sector.rocks.size() == 6 and sector.rocks.all(func(p): return sector.walkable(p)), "sector 1 has six, all where you can stand")
