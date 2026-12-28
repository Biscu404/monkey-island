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
	d["washup"] = true   # pieces of the plane wash up on its sea beaches (washup.gd)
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

	# seven starts, Crash Beach first. No S1 -> S4 walk in here.
	var all: PackedFloat32Array = d.SPAWNS
	var start: Vector2 = T.SECTOR_SPAWNS[0]
	var spawns := PackedFloat32Array()
	for p in T.SECTOR_SPAWNS:
		spawns.append_array(PackedFloat32Array([p.x, p.y]))
	d["SPAWNS"] = spawns
	d["starts_apart"] = true   # first survivors are spread over them (world.gd)
	d["ROUTE"] = PackedFloat32Array()
	d["spawn_spread"] = T.SECTOR_SPAWN_SPREAD
	d["zones"] = true   # the eleven areas (islands/zones.gd)
	d["FORESTS"] = [d.FORESTS[2]]   # Small Grove stays; the area plan's patches are the rest
	var points := []
	for e in AREA_LABELS:
		points.append([e[0], e[1], e[2]])
	d["AREA_POINTS"] = points
	d["AREA_POLYS"] = []
	d["AREA_POLY_NAMES"] = []

	var objects: Array = []
	var first := Vector2(all[0], all[1])
	for o in d.objects:
		if o.kind == "water_mark" and o.name == T.SECTOR_LAKE.name:
			continue   # the lake is drunk from anywhere along its shore
		if o.kind in ["loose_branch", "loose_stone"]:
			o.pos += (start - first) * s   # the loose weapons lie by this start instead
		elif o.kind == "fishing_mark" and o.name == "West river mouth spot 1":
			o.pos = T.SECTOR_WEST_FISH * s
		elif o.kind == "water_mark" and T.SECTOR_WATER.has(o.name):
			o.pos = T.SECTOR_WATER[o.name] * s
		elif o.kind == "luggage" and T.SECTOR_BAGS.has(o.name):
			o.kind = "bag"
		objects.append(o)
	# every other start gets a loose branch and stone too
	for i in range(1, T.SECTOR_SPAWNS.size()):
		var at: Vector2 = T.SECTOR_SPAWNS[i] * s
		objects.append({"kind": "loose_branch", "pos": at + Vector2(170, -60), "extra_start": true})
		objects.append({"kind": "loose_stone", "pos": at + Vector2(148, -10), "extra_start": true})
	var pool: Dictionary = T.SECTOR_RAIN_POOL
	objects.append({"kind": "water_mark", "pos": pool.pos * s, "name": pool.name, "cap": pool.sips, "unit": "sips"})
	for kind in T.SECTOR_LANDMARKS:
		objects.append({"kind": kind, "pos": T.SECTOR_LANDMARKS[kind] * s, "name": kind})
	d["objects"] = objects
	d["lake_water"] = T.SECTOR_LAKE
	d["river_water"] = T.SECTOR_RIVERS
	d["no_build_keys"] = T.SECTOR_OPEN_SPOTS
	d["hills"] = true
	_scenery(d)
	d.objects.append({"kind": "fallen_tree", "pos": d.old_camp_log, "species": 0})   # someone's fallen tree at the old camp
	d.erase("old_camp_log")
	return d


## Where each area's name stands on the whole-island view (plan units).
const AREA_LABELS := [["Broken Wood", 11850, 14660], ["The Pines", 12130, 12610], ["Gold Plains", 10380, 12770], ["Berry Meadow", 8400, 10840],
	["Old Forest", 8000, 12790], ["Pale Wood", 7230, 9400], ["Lakeside", 11360, 10010], ["Boulder Fields", 5760, 11630],
	["Palm Coast", 7740, 14470], ["White Sands", 3870, 12330], ["Crab Rocks", 3850, 14110]]


## Each area's own mix of plants ([x, y, radius, mix in groups.gd], plan units) and the small scenes placed by hand.
static func _scenery(d: Dictionary) -> void:
	d["scenery_areas"] = [
		[10827, 15189, 1400, "crash_beach"], [8409, 11303, 1300, "berry_meadow"], [7253, 12878, 1200, "small_grove"],
		[11835, 8700, 1400, "lake_shore"], [3400, 9900, 1600, "west_bay"], [3000, 14400, 1500, "southwest_hook"],
		[12193, 11723, 1900, "south_meadows"], [11088, 12600, 1900, "wreck_trail"]]
	d["hide_marks"] = true
	d["old_camp_log"] = T.SECTOR_LANDMARKS.old_camp * d.scale + Vector2(-120, -30)
	d["flat_rocks"] = []   # to draw on, or to crack and grind against
	for p in [Vector2(10760, 15040), Vector2(8520, 11430), Vector2(7320, 12760), Vector2(11880, 8930), Vector2(4420, 10960), Vector2(12150, 11660)]:
		d.flat_rocks.append(p * d.scale)
	d["wreck_parts"] = {"Fuselage": "body", "Engine": "engine"}
	d["scrap_trail"] = ["Cockpit (Crash Beach)", "Fuselage", "Engine"]
	var s: float = d.scale
	var at := {}
	for o in d.objects:
		at[o.get("name", o.kind)] = o.pos
	var out := []
	for scene in [
			[at["Cockpit (Crash Beach)"], [["burn_mark", -190, 40], ["burn_mark", 150, 90], ["seats", -230, -30],
				["seats", 210, 140], ["suitcase_open", -150, 110], ["suitcase_shut", 240, 10], ["suitcase_shut", -80, 170],
				["wing_sheet", 180, -110], ["scraps", -260, 80], ["scraps", 90, 190], ["scraps", 300, 80]]],
			[at["old_camp"], [["leaf_litter_1", -90, 20], ["leaf_litter_2", 80, 40],
				["pebbles", 40, 70], ["scraps", 110, -20], ["leaf_litter_1", 30, 90]]],
			[T.SECTOR_LANDMARKS.whale_bones * s, [["shells", 170, 40], ["scraps", -20, 120], ["pebbles", 260, -30],
				["shells", 330, 20], ["pebbles", 430, -60], ["shells", -190, 60], ["driftwood_2", -240, -20], ["pebbles", 120, 90]]],
			[T.SECTOR_LANDMARKS.lone_tree * s, [["flowers_white", -150, 20], ["flowers_violet", -110, 60],
				["flowers_yellow", 120, 50], ["flowers_white", 160, 0], ["flowers_violet", 60, 90], ["root_tangle", -80, 40],
				["root_tangle", 90, 24], ["flowers_yellow", -40, 100]]]]:
		for e in scene[1]:
			out.append([e[0], scene[0] + Vector2(e[1], e[2])])
	d["scenery_scenes"] = out
