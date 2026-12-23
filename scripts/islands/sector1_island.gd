extends RefCounted
## Sector 1: the big island, closed along Biscu's red line. Everything outside the line is still drawn but can't be
## reached, and only the food, water, materials and bags inside it are filled. All numbers are in tune.gd.

const Big = preload("res://scripts/islands/big_island.gd")
const T = preload("res://scripts/tune.gd")


static func data() -> Dictionary:
	var d := Big.data()
	var s: float = d.scale
	var line := PackedVector2Array()
	for i in range(0, T.SECTOR_BORDER.size(), 2):
		line.append(Vector2(T.SECTOR_BORDER[i], T.SECTOR_BORDER[i + 1]) * s)
	d["title"] = "Sector 1"
	d["speed"] = T.SECTOR_SPEED
	d["smoke"] = true
	d["border"] = line
	# the sector is what lies south and west of the line
	var area := PackedVector2Array([Vector2(-3000.0, line[0].y)])
	area.append_array(line)
	area.append_array(PackedVector2Array([Vector2(line[-1].x, 18000.0 * s), Vector2(-3000.0, 18000.0 * s)]))
	d["sector"] = area

	# fords and bridges by the line are gone
	d["CROSSINGS"] = d.CROSSINGS.filter(func(c):
		var at := Vector2(c[2], c[3]) * s
		for i in line.size() - 1:
			if Geometry2D.get_closest_point_to_segment(at, line[i], line[i + 1]).distance_to(at) < T.SECTOR_CROSS_CLEAR * s:
				return false
		return true)

	# one start, on Crash Beach. No S1 -> S4 walk in here.
	var all: PackedFloat32Array = d.SPAWNS
	var start := Vector2(all[T.SECTOR_SPAWN * 2], all[T.SECTOR_SPAWN * 2 + 1])
	d["SPAWNS"] = PackedFloat32Array([start.x, start.y])
	d["ROUTE"] = PackedFloat32Array()
	d["spawn_spread"] = T.SECTOR_SPAWN_SPREAD

	var objects: Array = []
	var first := Vector2(all[0], all[1])
	for o in d.objects:
		if o.kind == "water_mark" and o.name == T.SECTOR_LAKE.name:
			continue   # the lake is drunk from anywhere along its shore
		if o.kind in ["loose_branch", "loose_stone"]:
			o.pos += (start - first) * s   # the loose weapons lie by this start instead
		elif o.kind == "fishing_mark" and o.name == "West river mouth spot 1":
			o.pos = T.SECTOR_WEST_FISH * s
		elif o.kind == "luggage" and T.SECTOR_BAGS.has(o.name):
			o.kind = "bag"
		objects.append(o)
	for kind in T.SECTOR_LANDMARKS:
		objects.append({"kind": kind, "pos": T.SECTOR_LANDMARKS[kind] * s, "name": kind})
	d["objects"] = objects
	d["lake_water"] = T.SECTOR_LAKE
	d["no_build_names"] = T.SECTOR_OPEN_SPOTS
	return d
