extends RefCounted
## The big island: the Reef Gulf level design. Shape, lakes, rivers, mountains, landmarks and spawns are
## map_data.gd (made by tools/gen_island_map.py); this adds WHAT goes where, as a list of kinds from objects.gd.
## Trees, bushes and rocks are not listed: they grow from rules.gd.

const M = preload("res://scripts/map_data.gd")
const T = preload("res://scripts/tune.gd")
const Rules = preload("res://scripts/islands/rules.gd")

# the planned-spot types in docs/maps/island-sites.csv -> the kind that marks them
const SITE_KINDS := {
	"Berries": "berry_bush", "Crab rocks": "crab_rocks", "Fishing": "fishing_mark", "Drinking water": "water_mark",
	"Aircraft": "aircraft_part", "Luggage": "luggage", "Ruins": "ruins", "Wreck": "wreck_piece",
	"Cover rock": "cover_rock", "Debris": "debris", "Palm": "palm_mark", "Island": "islet_mark", "Pass": "pass_mark",
	"Coconuts": "coconut_mark", "Area reference": "area_mark", "Beach spawn": "area_mark",
}
const NOT_DRAWN := ["Cockpit", "Great Forest spring", "Central Lake spot 4"]   # the real thing stands there


static func data() -> Dictionary:
	var s := T.MAP_SCALE
	var d := {
		"scale": s, "rules": Rules.RULES, "bare": [],
		"test_ground": Vector2(15137.0, 7941.0),   # an open meadow, used by the self-test
		"HALO": M.HALO, "LAND": M.LAND, "ISLETS": M.ISLETS, "GRASS": M.GRASS, "MEADOW": M.MEADOW, "FORESTS": M.FORESTS,
		"RIDGES": M.RIDGES, "VOLCANO": M.VOLCANO, "LAKE": M.LAKE, "LAKE_ISLET": M.LAKE_ISLET, "REEF": M.REEF,
		"RIVERS": M.RIVERS, "RIVER_WIDTH": M.RIVER_WIDTH, "CROSS_REACH": M.CROSS_REACH, "CROSSINGS": M.CROSSINGS,
		"TRAILS": [], "ROUTE": M.ROUTE, "CRASH_PATH": M.CRASH_PATH, "SPAWNS": M.SPAWNS, "BOUNDS": M.BOUNDS,
		"AREA_POLYS": M.AREA_POLYS, "AREA_POLY_NAMES": M.AREA_POLY_NAMES, "AREA_POINTS": M.AREA_POINTS,
		"RECOMMENDED_SCALE": M.RECOMMENDED_SCALE,
	}
	# positions below are WORLD units. Order matters where two things are in reach: palms, wreck, spring, fishing.
	var objects: Array = []
	var planned := {}   # "Type/name" -> the planned number of palms, sips ...
	for e in M.SITES:
		planned["%s/%s" % [e[0], e[1]]] = e[4]
	for i in range(0, M.PALMS.size(), 2):   # the five big palms of the plan
		objects.append({"kind": "palm", "pos": Vector2(M.PALMS[i], M.PALMS[i + 1]) * s, "species": 4 + (i / 2) % 2})
	objects.append({"kind": "wreck", "pos": M.WRECK * s, "name": "Cockpit (Crash Beach)"})
	objects.append({"kind": "spring", "pos": M.SPRING * s, "name": "Great Forest spring", "cap": planned["Drinking water/Great Forest spring"]})
	objects.append({"kind": "fishing_spot", "pos": M.FISH_SHORE * s - M.FISH_OUT * 95.0, "stand": M.FISH_SHORE * s + M.FISH_OUT * 50.0, "name": "Central Lake", "cap": planned["Fishing/Central Lake spot 1"]})
	var s1 := Vector2(M.SPAWNS[0], M.SPAWNS[1]) * s      # loose weapons beside the first beach
	for w in [["loose_branch", Vector2(170, -60)], ["loose_branch", Vector2(235, -20)], ["loose_stone", Vector2(212, -80)], ["loose_stone", Vector2(148, -10)]]:
		objects.append({"kind": w[0], "pos": s1 + w[1]})
	for e in M.SITES:
		var o := {"kind": SITE_KINDS[e[0]], "pos": Vector2(e[2], e[3]) * s, "name": e[1], "cap": e[4], "unit": e[5], "hidden": e[1] in NOT_DRAWN}
		if o.hidden:
			o.kind = "area_mark"   # the real spring, fishing spot or wreck stands there
		elif e[0] == "Fishing":
			o["group"] = e[1].get_slice(" spot", 0)   # one stock of fish per place, shared by its spots
		objects.append(o)
	# food beside every start. Kept at the end: things before them keep their numbers in old saves.
	for i in range(0, M.SPAWNS.size(), 2):
		var at := Vector2(M.SPAWNS[i], M.SPAWNS[i + 1]) * s
		var inland := (M.BOUNDS.get_center() * s - at).normalized()
		for e in T.NEAR_START:
			var o := {"kind": e[0], "pos": at + inland.rotated(e[1]) * e[2], "name": "%s S%d" % [e[3], i / 2 + 1], "cap": e[4]}
			if e[0] == "palm":
				o["species"] = 4   # a big one: it always has coconuts
			objects.append(o)
	d["objects"] = objects
	return d
