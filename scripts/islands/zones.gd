extends RefCounted
## The eleven areas laid on the ground: what each place looks like and grows. Reads only the map and fixed numbers,
## so server and game get the same answers and any thread may ask.

const Areas := preload("res://scripts/islands/areas.gd")
const F := preload("res://scripts/islands/forest_data.gd")

## One line per area. ground: the colour under the daylight. trees: how many of each size grow on open ground,
## as a share of the island's usual. palms: the same for palms. tall: tall grass. low / groups: its plants
## ([] = the island's own). mats: how much of a material, against today. parts: see PARTS.
const AREAS := {
	"Broken Wood": {"ground": Color8(122, 124, 86), "trees": {"big": 1.2, "medium": 1.5, "small": 1.5, "fallen": 3.0}, "palms": 0.5, "tall": 0.6,
		"low": [], "groups": ["rocks", "bush", "leaves"], "mats": {}},
	"The Pines": {"ground": Color8(93, 117, 86), "trees": {"big": 2.0, "medium": 2.6, "small": 2.6, "fallen": 3.0}, "palms": 0.2, "tall": 0.4,
		"low": ["leaf_litter_1", "leaf_litter_2", "leaf_litter_1", "fern_1", "fern_2", "grass_low_3", "ground_leaf_1", "root_tangle"], "groups": ["grove", "logs"], "mats": {}},
	"Gold Plains": {"ground": Color8(194, 180, 104), "trees": {"big": 0.3, "medium": 0.15, "small": 0.1, "fallen": 0.3}, "palms": 0.3, "tall": 3.0,
		"low": ["grass_low_4", "grass_low_4", "grass_low_4", "grass_low_2", "grass_low_1", "pebbles"], "groups": ["dry", "dry", "rocks"], "mats": {"dry_grass": 3.0}},
	"Berry Meadow": {"ground": Color8(134, 168, 80), "trees": {"big": 0.05, "medium": 0.5, "small": 1.6, "fallen": 0.5}, "palms": 0.2, "tall": 0.8,
		"low": ["flowers_white", "flowers_yellow", "flowers_violet", "flowers_white", "flowers_yellow", "grass_low_1", "grass_low_2", "ground_leaf_1"], "groups": ["round_bush", "round_bush", "bush"], "mats": {}},
	"Old Forest": {"ground": Color8(76, 102, 64), "trees": {"big": 2.6, "medium": 1.6, "small": 1.0, "fallen": 1.5}, "palms": 0.1, "tall": 0.2,
		"low": ["big_leaf_1", "fern_1", "fern_2", "ground_leaf_2", "leaf_litter_1", "root_tangle", "ground_leaf_1", "grass_low_3"], "groups": ["leaves", "grove", "logs"], "mats": {"vine": 3.0}},
	"Pale Wood": {"ground": Color8(163, 178, 114), "trees": {"big": 1.3, "medium": 2.0, "small": 2.4, "fallen": 1.0}, "palms": 0.2, "tall": 0.6,
		"low": ["flowers_white", "flowers_white", "fern_1", "fern_2", "grass_low_1", "grass_low_2", "ground_leaf_1"], "groups": ["grove", "leaves"], "mats": {}},
	"Lakeside": {"ground": Color8(111, 154, 92), "trees": {"big": 1.0, "medium": 1.0, "small": 1.0, "fallen": 1.0}, "palms": 0.3, "tall": 0.8,
		"low": ["big_leaf_1", "fern_1", "flowers_violet", "flowers_violet", "grass_low_1", "grass_low_2", "ground_leaf_1", "pebbles"], "groups": ["leaves", "leaves", "rocks"], "mats": {}},
	"Boulder Fields": {"ground": Color8(143, 152, 146), "trees": {"big": 0.08, "medium": 0.1, "small": 0.15, "fallen": 0.3}, "palms": 0.1, "tall": 0.2,
		"low": ["pebbles", "pebbles", "pebbles", "grass_low_1", "grass_low_4"], "groups": ["rocks"], "mats": {"stone": 3.0, "flint": 3.0}},
	"Palm Coast": {"ground": Color8(214, 190, 138), "trees": {"big": 0.2, "medium": 0.3, "small": 0.3, "fallen": 0.6}, "palms": 1.6, "tall": 0.5,
		"low": ["beach_vine_1", "beach_vine_2", "shells", "shells", "grass_low_4", "pebbles"], "groups": ["beach_green", "beach_green", "shore"], "mats": {}},
	"White Sands": {"ground": Color8(234, 223, 180), "trees": {"big": 0.0, "medium": 0.0, "small": 0.0, "fallen": 0.0}, "palms": 0.0, "tall": 0.0,
		"low": ["sand_ripples", "sand_ripples", "pebbles", "shells"], "groups": ["shore"], "mats": {}},
	"Crab Rocks": {"ground": Color8(187, 167, 114), "trees": {"big": 0.0, "medium": 0.0, "small": 0.0, "fallen": 0.0}, "palms": 0.0, "tall": 0.0,
		"low": ["pebbles", "seaweed_1", "seaweed_1", "pebbles", "grass_low_4"], "groups": ["beach_rocks"], "cover": 0.8, "mats": {"stone": 1.5, "flint": 1.5}},
}

## Each area's parts, a few hundred steps across: light = ground lighter or darker (at most 8%), trees and tall
## multiply the area's, low and groups replace the area's when given.
const PARTS := {
	"Broken Wood": [{"light": 1.0}],
	"The Pines": [{"light": 0.93, "trees": 1.3}, {"light": 1.07, "trees": 0.2, "tall": 4.0}, {"light": 1.0, "trees": 1.2}, {"light": 1.03, "trees": 0.7, "groups": ["rocks", "grove"]}],
	"Gold Plains": [{"light": 1.04, "tall": 1.4}, {"light": 0.97, "tall": 0.2}, {"light": 1.0, "trees": 3.0}],
	"Berry Meadow": [{"light": 0.95, "groups": ["round_bush"]}, {"light": 1.07, "trees": 0.3, "low": ["flowers_white", "flowers_yellow", "flowers_violet", "grass_low_1"]}, {"light": 1.0, "groups": ["bush", "round_bush"]}],
	"Old Forest": [{"light": 0.93, "trees": 1.3}, {"light": 0.96}, {"light": 1.0, "low": ["root_tangle", "big_leaf_1", "fern_1", "ground_leaf_2"]}, {"light": 1.08, "trees": 0.2}],
	"Pale Wood": [{"light": 0.96, "trees": 1.4}, {"light": 1.07, "trees": 0.5, "low": ["flowers_white", "flowers_white", "flowers_white", "grass_low_1"]}, {"light": 1.0, "trees": 0.3}],
	"Lakeside": [{"light": 1.0}, {"light": 1.06, "trees": 0.4, "low": ["pebbles", "pebbles", "grass_low_1", "flowers_violet"], "groups": ["rocks"]}],
	"Boulder Fields": [{"light": 0.95, "groups": ["rocks"]}, {"light": 1.07, "low": ["pebbles"]}],
	"Palm Coast": [{"light": 0.97, "trees": 1.0}, {"light": 1.05, "trees": 0.2, "low": ["shells", "pebbles", "sand_ripples"]}, {"light": 0.93, "groups": ["beach_green"]}],
	"White Sands": [{"light": 1.0, "low": ["sand_ripples"]}, {"light": 0.95, "low": ["pebbles", "shells"], "groups": ["shore"]}, {"light": 1.05, "low": ["sand_ripples", "pebbles"]}],
	"Crab Rocks": [{"light": 0.94, "groups": ["beach_rocks"]}, {"light": 1.0, "low": ["seaweed_1", "shells", "pebbles"]}, {"light": 1.06, "low": ["pebbles"]}],
}

const WOODED := ["The Pines", "Old Forest", "Pale Wood", "Lakeside", "Berry Meadow"]
const AGES := [["clearing", 0.15], ["young", 0.25], ["old", 0.20], ["grown", 0.40]]
const AGE_CELL := 750.0       # world units across one patch of one age
const PART_CELL := 600.0      # plan units across one part
const AGE_TREES := {"clearing": {"big": 0.0, "medium": 0.0, "small": 0.0, "fallen": 0.6},
	"young": {"big": 0.0, "medium": 0.4, "small": 1.8, "fallen": 0.3},
	"grown": {"big": 1.0, "medium": 1.0, "small": 1.0, "fallen": 1.0},
	"old": {"big": 1.3, "medium": 0.6, "small": 0.4, "fallen": 1.8}}

## The burnt part of Broken Wood: an uneven patch round the wreck and its scar (plan units).
const BURNT := Vector2(11350, 14480)
const BURNT_HALF := Vector2(720, 450)
const REGROWTH := 0.0         # 0 burnt ... 1 grown back; nothing moves it yet
const ASH := Color8(160, 150, 134)
const START_CLEAR := 800.0      # world units of open ground round a start
const TEX_PIXEL := 40.0       # plan units per pixel of the ground colour picture

var scale := 1.0
var sector := false           # false: only `ovals` are burnt (the small test island)
var ovals: Array = []         # [world middle, world half] burnt places
var forests: Array = []       # [number, PackedVector2Array in world units, Rect2]
var groves: Array = []        # the same for palm groves (no number)
var spawns := PackedVector2Array()
var _near := PackedByteArray()   # the area map with every gap given its nearest area
var _ages := {}               # age cell -> age, worked out for the forest patches at the start
var _part_seeds := {}         # part cell -> its seed; both seed tables are only read after the start, by the
var _age_seeds := {}          # threads that build map squares, to whom hashing nine cells a call is slow
var _texture: ImageTexture


func _init(map) -> void:
	scale = map.scale
	sector = map.D.get("zones", false)
	for p in map.spawns:
		spawns.append(p)
	for o in map.D.get("burnt", []):
		ovals.append([o[0], o[1]])
	if not sector:
		return
	ovals.append([BURNT * scale, BURNT_HALF * scale])
	for e in F.FORESTS:
		var poly := _clear_of_spawns(map._poly(e[2]))
		forests.append([e[0], poly, _rect(poly)])
	for flat in F.PALM_GROVES:
		var poly: PackedVector2Array = map._poly(flat)
		groves.append([0, poly, _rect(poly)])
	_fill_near()
	_keep_seeds(map.bounds)
	_plan_ages()


## No forest may cover a start: a round bite is cut out of a patch that comes too near one.
func _clear_of_spawns(poly: PackedVector2Array) -> PackedVector2Array:
	for s in spawns:
		var ring := PackedVector2Array()
		for i in 16:
			ring.append(s + Vector2.from_angle(TAU * i / 16.0) * START_CLEAR)
		var best := PackedVector2Array()
		var size := 0.0
		for part in Geometry2D.clip_polygons(poly, ring):
			var r := _rect(part)
			if not Geometry2D.is_polygon_clockwise(part) and r.get_area() > size:
				size = r.get_area()
				best = part
		if not best.is_empty():
			poly = best
	return poly


func _keep_seeds(bounds: Rect2) -> void:
	for pair in [[_part_seeds, PART_CELL * scale], [_age_seeds, AGE_CELL]]:
		var from := Vector2i((bounds.position / pair[1]).floor()) - Vector2i(3, 3)
		var to := Vector2i((bounds.end / pair[1]).floor()) + Vector2i(3, 3)
		for y in range(from.y, to.y + 1):
			for x in range(from.x, to.x + 1):
				var c := Vector2i(x, y)
				pair[0][c] = _part_seed(c) if pair[0] == _part_seeds else _age_seed_of(c)


func _part_seed(c: Vector2i) -> Vector2:
	return Vector2(c) + Vector2(_hash(c.x, c.y, 401), _hash(c.x, c.y, 402))


func _rect(poly: PackedVector2Array) -> Rect2:
	var r := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		r = r.expand(p)
	return r


static func _hash(x: int, y: int, salt: int) -> float:
	var h := (x * 374761393 + y * 668265263 + salt * 1274126177) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1103515245) & 0xffffffff
	return float(h ^ (h >> 16)) / 4294967296.0


func _fill_near() -> void:
	var w: int = Areas.ROWS[0].length()
	var h: int = Areas.ROWS.size()
	_near.resize(w * h)
	var queue := PackedInt32Array()
	for y in h:
		for x in w:
			var i: int = Areas.ROWS[y].unicode_at(x) - 97
			_near[y * w + x] = i if i >= 0 else 255
			if i >= 0:
				queue.append(y * w + x)
	var n := 0
	while n < queue.size():
		var at := queue[n]
		n += 1
		for o in [-1, 1, -w, w]:
			var to: int = at + o
			if to >= 0 and to < _near.size() and _near[to] == 255 and absi((to % w) - (at % w)) <= 1:
				_near[to] = _near[at]
				queue.append(to)


## The area at a world place; gaps in the plan (black land) take the nearest one. "" off the sector.
func area(p: Vector2) -> String:
	if not sector:
		return ""
	var w: int = Areas.ROWS[0].length()
	var c := ((p / scale - Areas.ORIGIN) / Areas.PIXEL).floor()
	var x := clampi(int(c.x), 0, w - 1)
	var y := clampi(int(c.y), 0, Areas.ROWS.size() - 1)
	return Areas.NAMES[_near[y * w + x]]


func table(p: Vector2) -> Dictionary:
	return AREAS.get(area(p), {})


## The part of its area a place is in.
func part(p: Vector2) -> Dictionary:
	var name := area(p)
	if name == "":
		return {}
	var q := p / scale / PART_CELL
	var best := INF
	var seed_cell := Vector2i.ZERO
	for j in range(-1, 2):
		for i in range(-1, 2):
			var c := Vector2i(floori(q.x) + i, floori(q.y) + j)
			var at: Variant = _part_seeds.get(c)
			var d := q.distance_squared_to(at if at != null else _part_seed(c))
			if d < best:
				best = d
				seed_cell = c
	var list: Array = PARTS[name]
	return list[posmod(seed_cell.x + seed_cell.y * 2, list.size())]


## Inside the burnt patch, its edge ragged by a couple of hundred units.
func burnt(p: Vector2) -> bool:
	for o in ovals:
		var v: Vector2 = (p - o[0]) / o[1]
		if absf(v.x) > 1.5 or absf(v.y) > 1.5:
			continue
		var a := v.angle()
		var edge := 1.0 + 0.16 * sin(3.0 * a + 0.6) + 0.09 * sin(7.0 * a + 2.0)
		edge += (_hash(floori(p.x / 90.0), floori(p.y / 90.0), 403) - 0.5) * 200.0 / minf(o[1].x, o[1].y)
		if v.length() < edge and (not sector or area(p) == "Broken Wood"):
			return true
	return false


## The number of the forest patch `p` is in, 0 for none.
func forest_at(p: Vector2) -> int:
	for e in forests:
		if e[2].has_point(p) and Geometry2D.is_point_in_polygon(p, e[1]):
			return e[0]
	return 0


func in_grove(p: Vector2) -> bool:
	for e in groves:
		if e[2].has_point(p) and Geometry2D.is_point_in_polygon(p, e[1]):
			return true
	return false


## How far inside its forest patch's edge a place is; INF outside every patch.
func depth(p: Vector2) -> float:
	for e in forests:
		if e[2].has_point(p) and Geometry2D.is_point_in_polygon(p, e[1]):
			var best := INF
			var poly: PackedVector2Array = e[1]
			for i in poly.size():
				best = minf(best, Geometry2D.get_closest_point_to_segment(p, poly[i - 1], poly[i]).distance_squared_to(p))
			return sqrt(best)
	return INF


## Where trunks stand closer: well inside one of the four chosen patches.
func heart(p: Vector2) -> bool:
	return forest_at(p) in F.HEARTS and depth(p) > 200.0


func _age_cell(p: Vector2) -> Vector2i:
	# the lines between ages wander instead of running straight
	var q := p + Vector2(sin(p.y / 210.0) + sin(p.y / 67.0) * 0.5, sin(p.x / 190.0) + sin(p.x / 73.0) * 0.5) * 60.0
	var best := INF
	var out := Vector2i.ZERO
	for j in range(-1, 2):
		for i in range(-1, 2):
			var c := Vector2i(floori(q.x / AGE_CELL) + i, floori(q.y / AGE_CELL) + j)
			var d := q.distance_squared_to(_age_seed(c))
			if d < best:
				best = d
				out = c
	return out


func _age_seed(c: Vector2i) -> Vector2:
	var at: Variant = _age_seeds.get(c)
	return at if at != null else _age_seed_of(c)


func _age_seed_of(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.2, 0.2) + Vector2(_hash(c.x, c.y, 404), _hash(c.x, c.y, 405)) * 0.6) * AGE_CELL


## The age patches that show in a forest patch.
func ages_in(e: Array) -> Array:
	var found := {}
	var r: Rect2 = e[2]
	for y in range(int(r.position.y), int(r.end.y), 160):
		for x in range(int(r.position.x), int(r.end.x), 160):
			if Geometry2D.is_point_in_polygon(Vector2(x, y), e[1]):
				found[_age_cell(Vector2(x, y))] = true
	return found.keys()


## Every forest patch gets all four ages in their shares, two clearings at the least.
func _plan_ages() -> void:
	for e in forests:
		var r: Rect2 = e[2]
		var cells: Array = []
		for c in ages_in(e):
			if not _ages.has(c):
				cells.append(c)
		cells.sort_custom(func(a, b): return _hash(a.x, a.y, 406) < _hash(b.x, b.y, 406))
		var n := 0
		var dense: bool = e[0] in F.HEARTS
		var order: Array = ["clearing", "clearing", "young", "old", "grown"]
		for c in cells:
			var age: String = order[n] if n < order.size() else _age_roll(_hash(c.x, c.y, 407))
			if dense and n >= order.size() and age != "clearing":
				age = "old" if _hash(c.x, c.y, 408) < 0.4 else "grown"
			_ages[c] = age
			n += 1


func _age_roll(r: float) -> String:
	for a in AGES:
		if r < a[1]:
			return a[0]
		r -= a[1]
	return "grown"


## "young", "grown", "old" or "clearing" in woods, "" elsewhere and in the burnt part.
func age(p: Vector2) -> String:
	if not sector or burnt(p) or not (area(p) in WOODED or forest_at(p) > 0 or in_grove(p)):
		return ""
	var c := _age_cell(p)
	return _ages[c] if _ages.has(c) else _age_roll(_hash(c.x, c.y, 407))


## The middle of a clearing, where no rock or trunk stands.
func mid_clearing(p: Vector2) -> bool:
	return age(p) == "clearing" and p.distance_to(_age_seed(_age_cell(p))) < 170.0


## How many of a tree size grow at `p`, against the island's usual (open ground; a forest only takes its age).
func tree_share(p: Vector2, size: String, in_forest: bool) -> float:
	if not sector:
		return 1.0
	var out := 1.0
	var a := age(p)
	if a != "":
		out = AGE_TREES[a][size]
	if in_forest:
		return out * (3.0 if size == "fallen" and area(p) in ["Broken Wood", "The Pines"] else 1.0)
	var t := table(p)
	out *= t.trees[size] * part(p).get("trees", 1.0)
	return out


## May a trunk or a rock to mine stand here? Not where a hill, a pond or Table Rock is to come.
func reserved(p: Vector2) -> bool:
	if not sector:
		return false
	var q := p / scale
	for e in F.RESERVED:
		if Vector2((q.x - e[0]) / e[2], (q.y - e[1]) / e[3]).length_squared() < 1.0:
			return true
	for e in F.HILL_RIMS:
		var v := Vector2(q.x - e[0], q.y - e[1])
		var d := Vector2(v.x / e[2], v.y / e[3]).length()
		if absf(d - 1.0) * minf(e[2], e[3]) < 40.0 / scale * 2.0:
			return true
	var table_front: Array = F.RESERVED[0]     # nothing tall just in front of Table Rock's cliffs
	return absf(q.x - table_front[0]) < table_front[2] and q.y > table_front[1] and q.y < table_front[1] + table_front[3] + 100.0 / scale


func material(p: Vector2, item: String) -> float:
	return table(p).get("mats", {}).get(item, 1.0) if sector else 1.0


## The ground's own colour at `p`, for what has to blend into it (tree feet).
func ground(p: Vector2) -> Color:
	var sum := Color(0, 0, 0, 0)
	for off in [Vector2(-110, -40), Vector2(110, 40), Vector2(-40, 110), Vector2(40, -110)]:
		sum += _paint(p + off)
	return sum / 4.0


func _paint(p: Vector2) -> Color:
	if burnt(p):
		return ASH
	var t := table(p)
	var light: float = part(p).get("light", 1.0)
	var c: Color = t.ground
	return Color(c.r * light, c.g * light, c.b * light)


## The island's ground colours as one small picture, for ground.gdshader. [texture, world origin, world size]
func picture() -> Array:
	var size := Vector2(Areas.ROWS[0].length(), Areas.ROWS.size()) * Areas.PIXEL
	if _texture == null:
		var w := int(size.x / TEX_PIXEL)
		var h := int(size.y / TEX_PIXEL)
		var img := Image.create(w, h, false, Image.FORMAT_RGB8)
		for y in h:
			for x in w:
				img.set_pixel(x, y, _paint((Areas.ORIGIN + Vector2(x + 0.5, y + 0.5) * TEX_PIXEL) * scale))
		_texture = ImageTexture.create_from_image(img)
	return [_texture, Areas.ORIGIN * scale, size * scale]
