extends RefCounted
## The small test island: about 30 seconds to walk across, with one of every kind of object close to the spawn.
## All positions are world units (scale 1), so changing T.MAP_SCALE never changes its size.
## North: lake and stream (ford + fallen tree). West: forest. East: ridge and flat building ground. South: beach.

const Rules = preload("res://scripts/islands/rules.gd")

const SPAWN := Vector2(2300, 2350)
const BUILD_GROUND := Vector2(3100, 2300)


static func data() -> Dictionary:
	var land := PackedFloat32Array([520,1900, 640,1250, 1100,760, 1800,520, 2600,480, 3350,620, 3900,1100, 4120,1800,
		4000,2500, 3600,2990, 2900,3280, 2100,3330, 1300,3180, 750,2700])
	var grass := PackedFloat32Array([820,1900, 920,1370, 1280,1000, 1880,780, 2600,750, 3250,860, 3680,1250, 3840,1820,
		3720,2420, 3400,2760, 2820,2940, 2120,2980, 1400,2860, 1000,2500])
	var halo := PackedFloat32Array([280,1900, 420,1120, 970,560, 1750,280, 2620,240, 3460,400, 4110,960, 4370,1800,
		4230,2620, 3750,3180, 2950,3520, 2100,3580, 1200,3420, 540,2830])
	var d := {
		"scale": 1.0, "rules": Rules.RULES,
		"bare": [[SPAWN, 520.0], [BUILD_GROUND, 420.0]],    # nothing grows here: the object row and the building ground
		"test_ground": BUILD_GROUND,
		"flat_rocks": [Vector2(2150, 2790)],
		"grass_patches": [[Vector2(2000, 2790), 90.0, 52.0]],
		"burnt": [[Vector2(2750, 2900), Vector2(220, 160)]],   # a few charred trees to look at
		# extra dry grass along the top of the south beach: the random rule alone leaves this small beach nearly bare
		"mat_spots": [["dry_grass", Vector2(1950, 3012)], ["dry_grass", Vector2(2170, 3020)], ["dry_grass", Vector2(2205, 3072)],
			["dry_grass", Vector2(2392, 3018)], ["dry_grass", Vector2(2610, 3032)], ["dry_grass", Vector2(2690, 2998)],
			["flint", Vector2(1860, 3060)], ["flint", Vector2(2520, 3070)],
			["carrot", Vector2(1900, 2400)], ["pumpkin", Vector2(2900, 2300)]],
		"HALO": [halo], "LAND": [land], "ISLETS": [], "GRASS": [grass],
		"MEADOW": [PackedFloat32Array([2780,2030, 3080,1920, 3420,2020, 3520,2320, 3400,2620, 3080,2720, 2780,2580, 2680,2300])],
		"FORESTS": [PackedFloat32Array([900,1500, 1350,1150, 1800,1300, 1850,1900, 1750,2600, 1250,2700, 900,2250])],
		"RIDGES": [PackedFloat32Array([3400,1300, 3640,1420, 3720,1720, 3560,1800, 3340,1580])],
		"VOLCANO": PackedFloat32Array(), "REEF": [],
		"LAKE_ISLET": PackedFloat32Array([2620,1500, 2700,1470, 2770,1520, 2750,1600, 2690,1625, 2630,1590]),
		"LAKE": PackedFloat32Array([2300,1550, 2450,1380, 2750,1330, 3000,1440, 3050,1640, 2880,1820, 2560,1860, 2340,1760]),
		"RIVERS": [PackedFloat32Array([2700,1370, 2660,1000, 2700,700, 2680,380])],
		"RIVER_WIDTH": 110.0, "CROSS_REACH": 70.0,
		"CROSSINGS": [["ford", "Test ford", 2668, 1040, 0.0, 1.0, 110], ["bridge", "Test log", 2695, 720, 0.0, 1.0, 70]],
		"TRAILS": [PackedFloat32Array([2300,2350, 2300,3100]), PackedFloat32Array([2300,2350, 2230,1700, 2300,1150, 2550,1040, 2850,1040])],
		"ROUTE": PackedFloat32Array(), "CRASH_PATH": PackedFloat32Array(),
		"SPAWNS": PackedFloat32Array([SPAWN.x, SPAWN.y]),
		"BOUNDS": Rect2(280, 240, 4090, 3340),
		"AREA_POLYS": [PackedFloat32Array([900,1500, 1350,1150, 1800,1300, 1850,1900, 1750,2600, 1250,2700, 900,2250]),
			PackedFloat32Array([2680,2000, 3520,2000, 3520,2720, 2680,2720])],
		"AREA_POLY_NAMES": ["Test forest", "Building ground"],
		"AREA_POINTS": [["Spawn clearing", SPAWN.x, SPAWN.y], ["Test lake", 2650, 1900], ["Test beach", 2300, 3150], ["North shore", 2300, 700], ["East ridge", 3700, 1800]],
	}
	d["objects"] = [
		# food: three big palms and the wreck on the south beach
		{"kind": "palm", "pos": Vector2(1750, 3050), "species": 4},
		{"kind": "palm", "pos": Vector2(2080, 3130), "species": 5},
		{"kind": "palm", "pos": Vector2(2800, 3060), "species": 4},
		{"kind": "wreck", "pos": Vector2(2450, 3090), "name": "Test wreck"},
		{"kind": "spring", "pos": Vector2(1930, 2180), "name": "Test spring", "cap": "5"},
		{"kind": "fishing_spot", "pos": Vector2(2580, 1800), "stand": Vector2(2580, 1915), "name": "Test lake", "cap": "8"},
		# the other food and water spots
		{"kind": "berry_bush", "pos": Vector2(2060, 2360), "name": "Test berries", "cap": "4"},
		{"kind": "water_mark", "pos": Vector2(2130, 2470), "name": "Test pool", "cap": "6"},
		{"kind": "fishing_mark", "pos": Vector2(2800, 1800), "stand": Vector2(2810, 1910), "name": "Test far shore", "cap": "3"},
		{"kind": "loose_branch", "pos": SPAWN + Vector2(120, -50)},
		{"kind": "loose_stone", "pos": SPAWN + Vector2(170, -20)},
		{"kind": "loose_knife", "pos": SPAWN + Vector2(220, -50)},
		{"kind": "loose_spear", "pos": SPAWN + Vector2(270, -20)},
		# one of each piece of scenery, in a row just north of the spawn
		# one of each tree on open ground, with room to fall both ways
		{"kind": "giant_tree", "pos": Vector2(1960, 2000), "species": 0},   # kapok
		{"kind": "giant_tree", "pos": Vector2(2470, 2030), "species": 1},   # strangler fig
		{"kind": "medium_tree", "pos": Vector2(2930, 1970), "species": 0},  # sea almond
		{"kind": "medium_tree", "pos": Vector2(3120, 2090), "species": 1},  # island pine
		{"kind": "medium_tree", "pos": Vector2(1720, 2110), "species": 2},  # pale tree
		{"kind": "giant_tree", "pos": Vector2(1520, 2030), "species": 2},   # great pale tree
		{"kind": "giant_tree", "pos": Vector2(3380, 2030), "species": 3},   # great pine
		{"kind": "palm", "pos": Vector2(2760, 2130)},
		{"kind": "leaf_roof", "pos": Vector2(1780, 2420)},
		{"kind": "bush", "pos": Vector2(2180, 2220)},
		{"kind": "rock", "pos": Vector2(2250, 2220)},
		{"kind": "grass_tuft", "pos": Vector2(2420, 2220)},
		# the three small trees and two fallen ones to try an axe on, right by the spawn
		{"kind": "small_tree", "pos": Vector2(2560, 2330), "species": 0},
		{"kind": "small_tree", "pos": Vector2(2660, 2420), "species": 1},
		{"kind": "small_tree", "pos": Vector2(2740, 2300), "species": 2},
		{"kind": "small_tree", "pos": Vector2(2860, 2390), "species": 3},
		{"kind": "fallen_tree", "pos": Vector2(2420, 2470), "species": 0},
		{"kind": "fallen_tree", "pos": Vector2(2850, 2460), "species": 2},
	]
	# every planned-spot mark, in two rows south of the spawn
	var marks := [["crab_rocks", "Crab rocks"],
		["aircraft_part", "Plane part"], ["luggage", "Luggage"], ["ruins", "Ruins"], ["wreck_piece", "Wreck piece"],
		["cover_rock", "Cover rock"], ["debris", "Debris"], ["palm_mark", "Palm mark"], ["islet_mark", "Islet mark"],
		["pass_mark", "Pass mark"], ["coconut_mark", "Coconut note"], ["area_mark", "Area note"]]
	for i in marks.size():
		var at := Vector2(1900 + (i % 7) * 140 + (i / 7) * 60, 2540 + (i / 7) * 160)
		d.objects.append({"kind": marks[i][0], "pos": at, "name": marks[i][1], "cap": "", "unit": ""})
	# a small flock by the building ground and crabs at the crab rocks, so both can be tried in seconds
	d["animal_homes"] = [["chicken", "Test flock", Vector2(2950, 2420)], ["crab", "Crab rocks", Vector2(1900, 2540)], ["parrot_red", "Test parrots", Vector2(2500, 2150)], ["parrot_blue", "Test blue parrots", Vector2(3400, 2950)], ["lizard", "Test lizards 1", Vector2(2500, 2700)]]
	return d
