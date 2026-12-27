extends RefCounted
## The eleven areas of sector 1: starts, forests, ages, families, materials, animals, burnt ground. Run by selftest.gd.

const IslandMap = preload("res://scripts/island_map.gd")
const Decor = preload("res://scripts/island_decor.gd")
const Areas = preload("res://scripts/islands/areas.gd")
const Zones = preload("res://scripts/islands/zones.gd")
const O = preload("res://scripts/objects.gd")

const SQUARES := 14   # map squares looked at in each area
const FAMILY_OF_SPECIES := {"big": ["leafy", "leafy", "pale", "pine"], "medium": ["leafy", "pine", "pale"], "small": ["leafy", "leafy", "pale", "pine"]}


func run(t) -> void:
	var map = IslandMap.new("sector1")
	var other = IslandMap.new("sector1")
	var seen := {}
	for s in map.spawns:
		seen[map.area_at(s)] = true
		t.check(map.zones.forest_at(s) == 0, "no forest covers the start in %s" % map.area_at(s))
	t.check(seen.size() == 7, "the seven starts are in seven areas")

	for e in map.zones.forests:
		var ages := {}
		var clearings := 0
		for c in map.zones.ages_in(e):
			if map.zones._ages.has(c):
				ages[map.zones._ages[c]] = true
				clearings += int(map.zones._ages[c] == "clearing")
		t.check(ages.size() == 4 and clearings >= 2, "forest %d has %d ages and %d clearings" % [e[0], ages.size(), clearings])

	# squares spread over each area
	var w: int = Areas.ROWS[0].length()
	var squares := {}
	for i in Areas.NAMES.size():
		var cells: Array = []
		for y in Areas.ROWS.size():
			for x in w:
				if Areas.ROWS[y].unicode_at(x) - 97 == i:
					cells.append((Areas.ORIGIN + Vector2(x + 0.5, y + 0.5) * Areas.PIXEL) * map.scale)
		var keys := {}
		for n in SQUARES:
			var at: Vector2 = cells[cells.size() * (2 * n + 1) / (2 * SQUARES)]
			keys[Vector2i((at / Decor.CELL).floor())] = true
		squares[Areas.NAMES[i]] = keys.keys()

	var same := true
	var same_area := true
	var burnt_plants := 0
	for name in Areas.NAMES:
		var have := {}
		var trees := 0
		var own := 0
		var family: String = Areas.FAMILY.get(name, "leafy")
		for k in squares[name]:
			var rect := Rect2(Vector2(k) * Decor.CELL, Vector2.ONE * Decor.CELL).grow(-1.0)
			for d in map.decor._cells_in(rect):
				for m in d.mats:
					if map.area_at(m[0]) == name:
						have[m[1]] = true
					if m[1] in Decor.PLANT_ITEMS and map.zones.burnt(m[0]):
						burnt_plants += 1
				for r in d.young + d.solids:
					if map.area_at(r[0]) != name or r[1] == "fallen_tree" or O.KINDS[r[1]].look != "tree":
						continue
					var size: String = Decor.TREE_SIZE[r[1]]
					trees += 1
					own += int(FAMILY_OF_SPECIES[size][r[2]] == family)
					have["resin"] = true
					have["branch"] = true
			if name in ["The Pines", "Broken Wood"]:
				same = same and str(map.decor.mats_in(rect)) == str(other.decor.mats_in(rect))
				same_area = same_area and map.area_at(rect.get_center()) == other.area_at(rect.get_center())
		if trees >= 30:
			t.check(own >= trees * 0.8, "%s: %d of %d trees are its own family" % [name, own, trees])
		var missing: Array = ["branch", "stone", "flint", "vine", "resin"].filter(func(m): return not have.has(m))
		if not (have.has("dry_grass") or have.has("palm_leaf")):
			missing.append("fibre")
		t.check(missing.is_empty(), "%s has every basic material (missing %s)" % [name, str(missing)])
	t.check(same and same_area, "the same island comes out the same twice")
	t.check(burnt_plants == 0, "no plant material on burnt ground (%d)" % burnt_plants)

	var broken := 0
	var flocks: Array = []
	for h in map.animal_homes:
		var area: String = map.area_at(h.pos)
		broken += int(area == "Broken Wood")
		if h.kind == "chicken":
			flocks.append(area)
	t.check(broken == 0, "no animal lives in Broken Wood")
	t.check(flocks.size() == 10 and flocks.all(func(a): return a in ["Gold Plains", "Berry Meadow"]), "ten flocks, on Gold Plains and in Berry Meadow")
