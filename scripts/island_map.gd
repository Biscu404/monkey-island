extends RefCounted
## An island as the game sees it. Which island comes from scripts/islands/: its shape (in plan units, turned into
## world units with its `scale`) and the list of what goes where (kinds from objects.gd). This answers three questions:
##   - where may a survivor stand?  (walkable / move: the server uses these for every step, knockback and dodge)
##   - what is this place called?   (area_at: the label in the test HUD)
##   - how is it drawn?             (draw: placeholder shapes, only what is near the screen)
## Mountains, volcano, lake, sea and rivers block walking. Crossings (fords, fallen-tree bridges) cut passable
## rectangles through the rivers. Islands the mainland does not touch are drawn but cannot be walked to.

const BRIDGE_POST := preload("res://art/things/post.png")
const BARK_MOSS := preload("res://art/things/bark_moss.png")
const MARK_ART := {   # planned places: a picture each, "ripples" stays moving rings on the water
	"berries": preload("res://art/spots/berry_bush.png"),
	"crabs": preload("res://art/things/mark_crabs.png"),
	"drop": preload("res://art/spots/water_pool.png"),
	"plane": preload("res://art/things/mark_plane.png"),
	"case": preload("res://art/debris/suitcase_shut.png"),
	"ruin": preload("res://art/things/mark_ruin.png"),
	"hull": preload("res://art/things/mark_hull.png"),
}
const O = preload("res://scripts/objects.gd")
const T = preload("res://scripts/tune.gd")
const ISLANDS := {"big": preload("res://scripts/islands/big_island.gd"), "small": preload("res://scripts/islands/small_island.gd"), "sector1": preload("res://scripts/islands/sector1_island.gd")}
const Decor = preload("res://scripts/island_decor.gd")
const Zones = preload("res://scripts/islands/zones.gd")
const DecorArt = preload("res://scripts/decor_art.gd")
const STONE := preload("res://art/ground/stepping_stone.png")

const CHUNK := 12288.0              # world units: terrain is cut into squares this big and only the ones near the screen are drawn
const STEP_MAX := 6.0               # a move is checked in steps this small, so nothing can be skipped through a wall
const TRAIL_WIDTH := 90.0
const CELL := 4096.0                # markers and trees are looked up in squares this big

const Shore = preload("res://scripts/shore.gd")
const SEA_COLOURS := [Color(0.392, 0.655, 0.624), Color(0.247, 0.502, 0.533), Color(0.133, 0.282, 0.376)]   # wade, swim, deep
const TILE := 512.0                 # one repeat of the ground grain (256 art px)
const WATER_TILE := 256.0

# muted colours taken from the game's own ground art
const SEA := Color8(42, 74, 88)
const GRAIN_MEAN := 0.924   # the average of art/grain.png
const C_HALO := Color8(121, 174, 162)
const C_SAND := Color8(224, 200, 146)
const C_EDGE := Color8(196, 230, 214)
const C_GRASS := Color8(112, 138, 68)
const C_MEADOW := Color8(134, 152, 72)
const C_FOREST := Color8(56, 76, 48)
const C_RIDGE := Color8(122, 118, 104)
const C_VOLCANO := Color8(128, 92, 72)
const C_WATER := Color8(76, 136, 134)
const C_TRAIL := Color8(178, 156, 112)
const C_REEF := Color8(156, 108, 98)

static var _made := {}              # id -> island, built once

var id := "big"
var D: Dictionary                   # the island's data (islands/*.gd)
var scale := 1.0
var land: Array = []                # [{poly, rect}] world units
var blocks: Array = []              # ridges, volcano, lake
var rivers: Array = []              # river bands (blocked except through a crossing)
var crossings: Array = []           # [{kind, name, pos, t, n, hw, hl, poly}]
var spawns: Array = []              # Vector2, S1..S8
var things: Array = []              # every placed object: [{kind, def, pos, stand, name, ...}]
var usable: Array = []              # those E works on, each with `use` and `id` (which one of its use)
var wreck := Vector2.ZERO
var spring := Vector2.ZERO
var fish_stand := Vector2.ZERO
var fish_water := Vector2.ZERO
var route := PackedVector2Array()
var route_len := 0.0
var test_ground := Vector2.ZERO     # an open meadow, used by the self-test
var areas: Array = []               # [{name, poly, rect, size}]
var area_points: Array = []         # [{name, pos}]
var rocks: Array = []              # flat rocks to draw on
var mark_cells := {}                # planned-spot markers by square
var bounds := Rect2()
var chunks := {}                    # Vector2i -> ArrayMesh (built when first needed)
var _overview: ArrayMesh = null    # the whole island in one mesh, for zoomed-out views
var zones                           # islands/zones.gd: the areas and burnt ground, null where there are none
var _ground_item := RID()
var _ground_material: ShaderMaterial
var decor                           # island_decor.gd: trees, palms, bushes, rocks, grass
var stocks := {}                    # "res:group" -> {res, portions}: what each food or water place holds when full
var border := PackedVector2Array()  # sector 1: the line nobody crosses
var sector := PackedVector2Array()  # sector 1: the ground inside the line. Empty = the whole island.
var shore                           # shore.gd: distance from the coast, or null on an island without one
var _sea_item := RID()
var _sea_mat: ShaderMaterial
var _grown: Array = []
var _mask_span := Vector2.ONE   # world size of the picture that says where the new water is
var _plain_sea: ImageTexture
var waves := true                   # the "moving waves" setting
var lake_key := ""                  # the water stock you drink from along the lake shore
var river_key := ""                 # the one stock for drinking along any river bank
var bags: Array = []                # wreck bags to search
var animal_homes: Array = []        # [{key, kind, pos, max}]: where flocks and crabs live (animals.gd)
var landmarks: Array = []           # places to find
var no_build: Array = []            # [[pos, radius]]: nothing can be built here
var walls := {}                     # square (Vector2i of T.WALL_SIZE) -> true: finished walls, set by the world
var _stones: Array = []             # middle of each stepping stone
var _layers: Array = []             # [{polys, color, edge}] in drawing order (built with the first chunk)


static func get_map(which := "big"):
	if not ISLANDS.has(which):
		which = "big"
	# the phone's forest switch makes a different island, and opening it again must find that one
	var key := which if Zones.thick_wanted() else which + " thin"
	if not _made.has(key):
		_made[key] = new(which)
	return _made[key]


const Bridge = preload("res://scripts/bridge.gd")
const Hills = preload("res://scripts/hills.gd")
var hills: Hills = null   # sector 1's hills, null elsewhere
var deck := {}      # square -> what is laid there (shared with the world: see bridge.gd)
var lake := {}
var islet := {}


func _init(which := "big") -> void:
	id = which
	shore = Shore.open(which)
	D = ISLANDS[which].data()
	scale = D.scale
	border = D.get("border", PackedVector2Array())
	sector = D.get("sector", PackedVector2Array())
	for p in D.LAND:
		land.append(_entry(_poly(p)))
	for p in D.RIDGES:
		blocks.append(_entry(_poly(p)))
	for p in [D.VOLCANO, D.LAKE]:
		if not p.is_empty():
			blocks.append(_entry(_poly(p)))
	if not D.LAKE.is_empty():
		lake = _entry(_poly(D.LAKE))
	if not D.LAKE_ISLET.is_empty():
		islet = _entry(_poly(D.LAKE_ISLET))
	if D.get("hills", false):
		hills = Hills.new()
		blocks.append_array(hills.blocked)
	for line in D.RIVERS:
		var pts := PackedVector2Array()
		for i in range(0, line.size(), 2):
			pts.append(Vector2(line[i], line[i + 1]) * scale)
		for band in Geometry2D.offset_polyline(pts, D.RIVER_WIDTH * scale * 0.5, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
			rivers.append(_entry(band))
	for c in D.CROSSINGS:
		var pos := Vector2(c[2], c[3]) * scale
		var t := Vector2(c[4], c[5])
		var n := Vector2(-t.y, t.x)
		var hw: float = c[6]
		var hl: float = (D.RIVER_WIDTH * 0.5 + D.CROSS_REACH) * scale
		crossings.append({"kind": c[0], "name": c[1], "pos": pos, "t": t, "n": n, "hw": hw, "hl": hl,
			"poly": PackedVector2Array([pos - t * hw - n * hl, pos + t * hw - n * hl, pos + t * hw + n * hl, pos - t * hw + n * hl])})
	for i in range(0, D.SPAWNS.size(), 2):
		spawns.append(Vector2(D.SPAWNS[i], D.SPAWNS[i + 1]) * scale)
	_place(D.objects)
	if D.has("lake_water"):
		lake_key = "water:%s" % D.lake_water.name
		stocks[lake_key] = {"res": "water", "portions": float(D.lake_water.sips) * T.PORTIONS.water}
	if D.has("river_water"):   # one stock for every river bank
		river_key = "water:%s" % D.river_water.name
		stocks[river_key] = {"res": "water", "portions": float(D.river_water.sips) * T.PORTIONS.water}
	if D.has("no_build_keys"):
		for s in spawns:
			no_build.append([s, T.NO_BUILD_START])
		for th in usable:
			if th.get("key", "") in D.no_build_keys:
				no_build.append([th.pos, T.NO_BUILD_SPOT])
	for i in range(0, D.ROUTE.size(), 2):
		route.append(Vector2(D.ROUTE[i], D.ROUTE[i + 1]) * scale)
	for i in range(route.size() - 1):
		route_len += route[i].distance_to(route[i + 1])
	test_ground = D.test_ground * scale
	for i in D.AREA_POLYS.size():
		var poly := _poly(D.AREA_POLYS[i])
		var e := _entry(poly)
		e["name"] = D.AREA_POLY_NAMES[i]
		e["size"] = e.rect.get_area()
		areas.append(e)
	for a in D.AREA_POINTS:
		area_points.append({"name": a[0], "pos": Vector2(a[1], a[2]) * scale})
	bounds = Rect2(D.BOUNDS.position * scale, D.BOUNDS.size * scale)
	if D.get("zones", false) or D.has("burnt"):
		zones = Zones.new(self)
	decor = Decor.new(self)
	_place_animals()   # last: it looks for open ground, which needs the scenery


## Turns the island's object list into what the game looks things up in.
	for p in D.get("flat_rocks", []):
		rocks.append(near_walkable(p))


func _place(objects: Array) -> void:
	var counts := {}
	for o in objects:
		var th: Dictionary = o.duplicate()
		var def: Dictionary = O.KINDS[th.kind]
		th["def"] = def
		if not th.has("stand"):
			th["stand"] = th.pos
		things.append(th)
		if def.look == "landmark":
			landmarks.append(th)
		# outside the sector nothing is stocked, used or drawn as something to use
		if not inside(th.stand):
			if def.look == "marker":
				_cell_add(mark_cells, th.pos, th)
			continue
		if th.kind == "berry_bush":
			_ashore(th)
			th.pos = th.stand
		if def.look == "bag":
			bags.append(th)
		if def.has("res"):
			_stock(th, def.res)
		if def.has("use"):
			th["use"] = def.use
			th["id"] = counts.get(def.use, 0)
			th["reach"] = def.get("reach", 0.0)
			counts[def.use] = th.id + 1
			usable.append(th)
		match def.look:
			"wreck": wreck = th.pos
			"spring": spring = th.pos
			"fishing":
				if fish_stand == Vector2.ZERO:   # the first one (Central Lake); the others are found through `usable`
					fish_water = th.pos
					fish_stand = th.stand
			"marker": _cell_add(mark_cells, th.pos, th)


## Flocks of chickens and places full of crabs. Each is a food stock too, so they share the one food budget.
## An island lists them itself (small island), or they come from the plan: the flock points and the crab rocks.
func _place_animals() -> void:
	var homes: Array = []
	if D.has("animal_homes"):
		homes = D.animal_homes
	else:
		for h in T.CHICKEN_HOMES:
			homes.append(["chicken", h[0], Vector2(h[1], h[2]) * scale])
		for th in things:
			if th.kind == "crab_rocks" and T.CRAB_HOMES.has(th.name):
				homes.append(["crab", th.name, th.pos])
		for i in T.CRAB_BEACHES.size():
			homes.append(["crab", "Beach %d" % (i + 1), near_walkable(T.CRAB_BEACHES[i] * scale, 10.0)])
		for h in T.PARROT_HOMES:
			homes.append(["parrot_" + h[0], h[1], Vector2(h[2], h[3]) * scale])
		for i in T.LIZARD_HOMES.size():
			var h: Array = T.LIZARD_HOMES[i]
			var at := Vector2(h[1], h[2]) * scale
			if inside(at):
				homes.append(["lizard", "%s %d" % [h[0], i + 1], near_walkable(at, 10.0)])
	if zones != null and zones.sector:
		homes.append_array(_shore_crabs())
	for h in homes:
		if not inside(h[2]):
			continue
		var most: int = 1 if h.size() > 3 else T.FLOCK_SIZE if h[0] == "chicken" else (T.CRABS_AT_HOME if h[0] == "crab" else T.LIZARD_AT_HOME if h[0] == "lizard" else T.PARROTS_AT_HOME)
		var key := "%s:%s" % [h[0], h[1]]
		animal_homes.append({"key": key, "kind": h[0], "pos": h[2], "max": most})


## Single crabs along the whole coast, many more in Crab Rocks, none in Broken Wood.
func _shore_crabs() -> Array:
	var out: Array = []
	for poly in D.LAND:
		var shore := _poly(poly)
		var gone := T.SHORE_CRAB_EVERY * 0.5
		for i in shore.size():
			var a: Vector2 = shore[i - 1]
			var step: Vector2 = shore[i] - a
			var length := step.length()
			var at := 0.0
			while at < length:
				var p := a + step * (at / length)
				var area: String = zones.area(p)
				gone += 100.0
				at += 100.0
				if gone < T.SHORE_CRAB_EVERY / (T.CRAB_ROCKS_MORE if area == "Crab Rocks" else 1.0):
					continue
				gone = 0.0
				if area == "Broken Wood" or not inside(p):
					continue
				var spot := near_walkable(p, 10.0)
				if zones.area(spot) != "Broken Wood":
					out.append(["crab", "Shore %d" % out.size(), spot, true])
	return out


## Gives a food or water spot its stock key, and puts it where a survivor can use it.
func _stock(th: Dictionary, res: String) -> void:
	var key := "%s:%s" % [res, th.get("group", th.name)]
	th["key"] = key
	if not stocks.has(key):
		stocks[key] = {"res": res, "portions": 0.0}
	var plenty := T.FOOD_PLENTY if res in ["coconut", "berries", "fish"] else 1.0   # animals are counted as planned
	stocks[key].portions = maxf(stocks[key].portions, float(th.get("cap", "0")) * T.PORTIONS[res] * plenty)
	_ashore(th)


## A planned spot out on the water: you stand on the nearest shore, and the bubbles or the pool are just off it.
func _ashore(th: Dictionary) -> void:
	if open_ground(th.stand):
		return
	var shore := near_ground(th.stand)
	th.stand = shore + (shore - th.stand).normalized() * 12.0
	if not open_ground(th.stand):
		th.stand = shore
	th.pos = th.stand.move_toward(th.pos, 90.0)


## The nearest ground to `p` that a survivor can stand on (trees aside).
func near_ground(p: Vector2) -> Vector2:
	for ring in range(1, 400):
		var steps := mini(12 + ring, 180)
		for k in steps:
			var q := p + Vector2.from_angle(TAU * k / steps) * 30.0 * ring
			if open_ground(q):
				return q
	return p


## Is `p` on this side of the border? Everywhere is, on an island without one.
func inside(p: Vector2) -> bool:
	return sector.is_empty() or Geometry2D.is_point_in_polygon(p, sector)


## Ground you can stand on and get to: inside the border.
func open_ground(p: Vector2) -> bool:
	return walkable_ground(p) and inside(p)


## May something be built at `p`?
func build_banned(p: Vector2) -> bool:
	return no_build.any(func(a): return p.distance_to(a[0]) < a[1])


## Too steep to build, plant, dig or lay anything: a hill's slopes, their mouths and the slow strips.
func steep(p: Vector2) -> bool:
	return hills != null and hills.is_steep(p)


## The closest point of the lake's edge, and whether you can drink from there.
func lake_edge(p: Vector2) -> Vector2:
	var poly := _poly(D.LAKE)
	var best := Vector2.INF
	for i in poly.size():
		var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
		if p.distance_squared_to(q) < p.distance_squared_to(best):
			best = q
	return best


func at_lake(p: Vector2) -> bool:
	return lake_key != "" and inside(p) and p.distance_to(lake_edge(p)) <= T.LAKE_REACH


## The closest point of a river's edge that is fresh water (out past the land it is sea), or Vector2.INF
## when none is within reach.
func river_edge(p: Vector2) -> Vector2:
	var best := Vector2.INF
	for e in rivers:
		if not e.rect.grow(T.LAKE_REACH).has_point(p):
			continue
		var poly: PackedVector2Array = e.poly
		for i in poly.size():
			var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
			if p.distance_to(q) <= T.LAKE_REACH and p.distance_squared_to(q) < p.distance_squared_to(best) and not _is_sea(q):
				best = q
	return best


func at_river(p: Vector2) -> bool:
	if river_key == "" or not inside(p) or _is_sea(p):
		return false
	return river_edge(p) != Vector2.INF or rivers.any(func(e): return _in(e, p))


## The `n`th usable thing of a use ("wreck", "berries" ...), or {}.
func thing(use: String, n: int) -> Dictionary:
	for th in usable:
		if th.use == use and th.id == n:
			return th
	return {}


func _poly(flat: PackedFloat32Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, flat.size(), 2):
		out.append(Vector2(flat[i], flat[i + 1]) * scale)
	return out


func _entry(poly: PackedVector2Array) -> Dictionary:
	var r := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		r = r.expand(p)
	return {"poly": poly, "rect": r}


func _cell_add(cells: Dictionary, pos: Vector2, item) -> void:
	var k := Vector2i((pos / CELL).floor())
	if not cells.has(k):
		cells[k] = []
	cells[k].append(item)


func _in(e: Dictionary, p: Vector2) -> bool:
	return e.rect.has_point(p) and Geometry2D.is_point_in_polygon(p, e.poly)


# =====================================================================
#  Walking
# =====================================================================

func in_crossing(p: Vector2) -> bool:
	for c in crossings:
		var d: Vector2 = p - c.pos
		if absf(d.dot(c.t)) <= c.hw and absf(d.dot(c.n)) <= c.hl:
			return true
	return false


## May a survivor stand here? The ground must allow it and no tree trunk may be in the way.
## `from`: where the walker stands. A trunk they are already inside (they woke there, or it grew back around
## them) doesn't stop them, until they have walked out of it.
func walkable(p: Vector2, from := Vector2.INF) -> bool:
	return open_ground(p) and not decor.blocked(p, from) and not walled(p) and not _in_lone_tree(p)


## Sea, lake or river under the feet (not planks over it).
func in_water(p: Vector2) -> bool:
	return shore != null and not natural_ground(p) and (deck.is_empty() or not deck.has(Bridge.cell(p))) and is_water(p)


## Out at sea: water that is not the lake or a river.
func _is_sea(p: Vector2) -> bool:
	return not land.any(func(e): return _in(e, p))


func _bank(p: Vector2) -> float:
	var best := INF
	var banks: Array = rivers.filter(func(e): return e.rect.grow(T.BANK_WADE * 4.0).has_point(p))
	if not D.LAKE.is_empty() and lake.rect.grow(T.BANK_WADE * 4.0).has_point(p):
		banks = banks + [lake]
	for e in banks:
		var poly: PackedVector2Array = e.poly
		for i in poly.size():
			best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])))
	return best


## How deep the water is at `p`: "land", "wade", "swim" or "deep". The same on the server and for players.
func depth(p: Vector2) -> String:
	if not in_water(p):
		return "land"
	if not _is_sea(p):
		return "wade" if _bank(p) <= T.BANK_WADE else "swim"
	var d: float = shore.coast(p)
	return "wade" if d <= T.WADE_DEPTH else ("swim" if d <= T.SWIM_DEPTH else "deep")


## Units from dry ground, for a wader's speed and how deep they stand. 0 out of the water.
func water_dist(p: Vector2) -> float:
	if shore == null or (not deck.is_empty() and deck.has(Bridge.cell(p))):
		return 0.0
	var d: float = maxf(0.0, shore.coast(p) - T.SEA_EDGE)   # one lookup, on land too: it is 0 there
	if d == 0.0 and (not rivers.is_empty() or not D.LAKE.is_empty()) and not _is_sea(p) and in_water(p):
		d = _bank(p)
	return d


## How much of their speed a survivor keeps at `p`. Falls smoothly with the distance from the water's edge.
func wade_mult(p: Vector2) -> float:
	var d := water_dist(p)
	return 1.0 if d <= 0.0 else T.WADE_SLOW_LEAST + (1.0 - T.WADE_SLOW_LEAST) * exp(-d / T.WADE_SLOW_OVER)


## May a survivor's own legs (or a blow) take them here? Dry ground, or water shallow enough to stand in.
## Everything else (spawns, building, animals, materials) keeps asking walkable.
func wadeable(p: Vector2, from := Vector2.INF) -> bool:
	if walkable(p, from):
		return true
	var d := depth(p)
	return (d == "wade" or d != "land" and _is_sea(p)) and inside(p) and not decor.blocked(p, from) and not walled(p)


## Past the shallows of the sea, where you can't stand. Lakes and rivers are not swum.
func swimming(p: Vector2) -> bool:
	if shore == null or shore.coast(p) <= T.WADE_DEPTH:
		return false
	return in_water(p) and _is_sea(p)


## The nearest dry ground to a body in the water. Always inside the sector's line.
func ashore(p: Vector2) -> Vector2:
	if walkable(p):
		return p
	if shore != null and _is_sea(p):
		var q := p
		for i in 220:
			var g := Vector2(shore.look(q + Vector2(32, 0)) - shore.look(q - Vector2(32, 0)), shore.look(q + Vector2(0, 32)) - shore.look(q - Vector2(0, 32)))
			if g == Vector2.ZERO:
				break
			q -= g.normalized() * 24.0
			if walkable(q) and shore.look(q) < -24.0:
				return q
		# the way in led over the line or into something solid: the nearest open sand in rings
		for ring in range(1, 80):
			for k in 48:
				var r := p + Vector2.from_angle(TAU * k / 48.0) * ring * 64.0
				if walkable(r) and shore.look(r) < -24.0:
					return r
	return near_walkable(p, 16.0)


func _in_lone_tree(p: Vector2) -> bool:
	for th in landmarks:
		if th.def.get("block", 0.0) > 0.0 and p.distance_to(th.pos) < th.def.block:
			return true
	return false


## Is a finished wall in the way?
func walled(p: Vector2) -> bool:
	if walls.is_empty():
		return false
	var k := Vector2i((p / T.WALL_SIZE).floor())
	for y in range(-1, 2):
		for x in range(-1, 2):
			var c := k + Vector2i(x, y)
			if walls.has(c):
				var d: Vector2 = (p - (Vector2(c) + Vector2(0.5, 0.5)) * T.WALL_SIZE).abs()
				if d.x < T.WALL_BLOCK and d.y < T.WALL_BLOCK:
					return true
	return false


## Where things may appear: the island's own ground, inside the border.
func wild_ground(p: Vector2) -> bool:
	return natural_ground(p) and inside(p)


## Ground you can stand on: the island's own, or something laid over it (bridge.gd).
func walkable_ground(p: Vector2) -> bool:
	return (not deck.is_empty() and deck.has(Bridge.cell(p))) or natural_ground(p)


func on_islet(p: Vector2) -> bool:
	return not islet.is_empty() and _in(islet, p)


## Sea, lake or river (what a plank tile turns into a bridge over). Mountains are not water.
func is_water(p: Vector2) -> bool:
	if on_islet(p):
		return false
	if not land.any(func(e): return _in(e, p)):
		return true
	if not D.LAKE.is_empty() and _in(lake, p):
		return true
	return rivers.any(func(e): return _in(e, p)) and not in_crossing(p)


## Between dry ground and a bridge over water you can only step where the bank's square holds a support.
func _no_step(a: Vector2, b: Vector2) -> bool:
	if deck.is_empty():
		return false
	var ka := _footing(a)
	var kb := _footing(b)
	if ka == kb or ka + kb == 2:   # the same kind, or between dry ground and water
		return false
	if ka + kb == 1:   # dry ground and planks: the support has to be on the bank
		return deck.get(Bridge.cell(a if ka == 0 else b), 0) != Bridge.SUPPORT
	return deck.get(Bridge.cell(a if ka == 1 else b), 0) != Bridge.SUPPORT   # planks and water: only at a support


## 0 dry ground, 1 planks over water, 2 water.
func _footing(p: Vector2) -> int:
	if natural_ground(p):
		return 0
	return 1 if deck.has(Bridge.cell(p)) else 2


## On land, not on a mountain, the volcano or the lake (its islet is land), and not in a river unless on a ford
## or bridge (trees aside).
func natural_ground(p: Vector2) -> bool:
	if on_islet(p):
		return true
	var on_land := false
	for e in land:
		if _in(e, p):
			on_land = true
			break
	if not on_land:
		return false
	for e in blocks:
		if _in(e, p):
			return false
	for e in rivers:
		if _in(e, p):
			return in_crossing(p)
	return true


## Walk from `from` by `delta`, stopping at (or sliding along) anything you can't cross. On clear ground the
## result is exactly from + delta, so a straight and a diagonal step cover the same distance.
func move(from: Vector2, delta: Vector2, wade := false) -> Vector2:
	if delta == Vector2.ZERO:
		return from
	var can := wadeable if wade else walkable
	if not can.call(from, from):    # stuck somewhere odd (a teleport, an old save): let them walk out
		var out := from + delta   # even then, never over the border
		if wade and shore != null and depth(from) != "land" and shore.coast(out) > shore.coast(from):
			return from   # out of their depth: only back toward the shore
		return from if inside(from) and not inside(out) else out
	var steps := maxi(1, ceili(delta.length() / STEP_MAX))
	var step := delta / steps
	var pos := from
	for i in steps:
		var nxt := pos + step
		if can.call(nxt, pos) and not _no_step(pos, nxt):
			pos = nxt
			continue
		var along_x := Vector2(nxt.x, pos.y)
		var along_y := Vector2(pos.x, nxt.y)
		var first := along_x if absf(step.x) >= absf(step.y) else along_y
		var second := along_y if absf(step.x) >= absf(step.y) else along_x
		if first != pos and can.call(first, pos) and not _no_step(pos, first):
			pos = first
		elif second != pos and can.call(second, pos) and not _no_step(pos, second):
			pos = second
		else:
			break
	return pos


func nearest_spawn(p: Vector2) -> int:
	var best := 0
	for i in spawns.size():
		if p.distance_to(spawns[i]) < p.distance_to(spawns[best]):
			best = i
	return best


## A walkable spot near `p` (p itself if it already is one): spirals out.
func near_walkable(p: Vector2, step := 40.0) -> Vector2:
	if walkable(p):
		return p
	for ring in range(1, 40):
		for k in 12:
			var q := p + Vector2.from_angle(TAU * k / 12.0) * step * ring
			if walkable(q):
				return q
	return p


func area_at(p: Vector2) -> String:
	if zones != null and zones.sector:
		return zones.area(p)
	var best := ""
	var best_size := INF
	for a in areas:
		if a.size < best_size and _in(a, p):
			best = a.name
			best_size = a.size
	if best != "":
		return best
	var bd := INF
	for a in area_points:
		var d: float = p.distance_squared_to(a.pos)
		if d < bd:
			bd = d
			best = a.name
	return best


# =====================================================================
#  Drawing: placeholder shapes, only what is near the screen
# =====================================================================

## Everything that is the ground, bottom to top, as world-unit polygons.
func _build_layers() -> void:
	var halo := []
	for p in D.HALO:
		halo.append(_poly(p))
	var sand := []
	for p in D.LAND:
		sand.append(_poly(p))
	for p in D.ISLETS:
		sand.append(_poly(p))
	var sand_edge := C_EDGE
	if shore != null:   # no pale band or hard line: the sea shader draws the coast
		halo = []
		sand_edge = Color(0, 0, 0, 0)
	var grass := []
	for p in D.GRASS:
		grass.append(_poly(p))
	var meadow := []
	for p in D.MEADOW:
		meadow.append(_poly(p))
	var forest := []
	for p in D.FORESTS:
		forest.append(_poly(p))
	if zones != null and zones.sector:   # the area plan's patches, cut to the land
		for e in zones.forests:
			for land in sand:
				forest.append_array(Geometry2D.intersect_polygons(e[1], land))
	var ridge := []
	for p in D.RIDGES:
		ridge.append(_poly(p))
	var volcano := []
	var crater := []
	var crater_in := []
	if not D.VOLCANO.is_empty():
		volcano = [_poly(D.VOLCANO)]
		var cr: Rect2 = _entry(volcano[0]).rect
		crater = [_circle(cr.get_center() + Vector2(0, cr.size.y * 0.02), cr.size.x * 0.11, 20)]
		crater_in = [_circle(cr.get_center() + Vector2(0, cr.size.y * 0.02), cr.size.x * 0.05, 16)]
	var trails := []
	for t in D.TRAILS:
		var pts := PackedVector2Array()
		for i in range(0, t.size(), 2):
			pts.append(Vector2(t[i], t[i + 1]) * scale)
		for band in Geometry2D.offset_polyline(pts, TRAIL_WIDTH * 0.5, Geometry2D.JOIN_ROUND, Geometry2D.END_BUTT):
			trails.append(band)
	var river_polys := []
	for e in rivers:
		river_polys.append(e.poly)
	var reef := []
	for p in D.REEF:
		reef.append(_poly(p))
	var deck := []
	var shallow := []
	_stones.clear()
	for c in crossings:
		if c.kind == "bridge":
			# a fallen tree: a long deck across the river, wider than a person, with a rail line down the middle
			var span: float = c.hl
			deck.append(PackedVector2Array([c.pos - c.t * c.hw * 0.55 - c.n * span, c.pos + c.t * c.hw * 0.55 - c.n * span, c.pos + c.t * c.hw * 0.55 + c.n * span, c.pos - c.t * c.hw * 0.55 + c.n * span]))
		else:
			shallow.append(c.poly)
			for k in range(-4, 5):
				for side in [-1.0, 1.0]:
					_stones.append(c.pos + c.n * (k * c.hl / 5.0) + c.t * c.hw * 0.55 * side)
	var draw_grass := grass
	var draw_meadow := meadow
	var draw_forest := forest
	if zones != null and zones.sector:   # the ground pictures colour the sand under them: draw only what sticks out of it
		draw_grass = _outside(grass, sand)
		draw_meadow = _outside(meadow, sand)
		draw_forest = _outside(forest, sand)
	_layers = [
		{"polys": halo, "color": C_HALO, "edge": Color(0, 0, 0, 0)},
		{"polys": sand, "color": _marked(C_SAND, 254), "edge": sand_edge},
		{"polys": grass, "draw": draw_grass, "color": _marked(C_GRASS, 254), "edge": Color(0, 0, 0, 0)},
		{"polys": meadow, "draw": draw_meadow, "color": _marked(C_MEADOW, 254), "edge": Color(0, 0, 0, 0)},
		{"polys": forest, "draw": draw_forest, "color": _marked(C_FOREST, 252), "edge": Color(0, 0, 0, 0)},
		{"polys": trails, "color": C_TRAIL, "edge": Color(0, 0, 0, 0)},
		{"polys": ridge, "color": C_RIDGE, "edge": Color8(78, 76, 68)},
		{"polys": volcano, "color": C_VOLCANO, "edge": Color8(90, 62, 50)},
		{"polys": crater, "color": Color8(96, 52, 40), "edge": Color(0, 0, 0, 0)},
		{"polys": crater_in, "color": Color8(176, 120, 76), "edge": Color(0, 0, 0, 0)},
		{"polys": river_polys, "color": C_WATER, "edge": Color8(121, 174, 162)},
		{"polys": _one(D.LAKE), "color": C_WATER, "edge": Color8(121, 174, 162)},
		{"polys": _one(D.LAKE_ISLET), "color": C_SAND, "edge": Color8(52, 90, 94)},
		{"polys": reef, "color": C_REEF, "edge": Color8(112, 74, 70)},
		{"polys": shallow, "color": Color8(112, 150, 140), "edge": Color(0, 0, 0, 0)},
		{"polys": deck, "color": Color8(112, 88, 60), "edge": Color8(66, 48, 32)},
	]


## The parts of `polys` that lie outside every one of `under`.
func _outside(polys: Array, under: Array) -> Array:
	var out := []
	for poly in polys:
		var rest: Array = [poly]
		for u in under:
			var next: Array = []
			for r in rest:
				if not _entry(r).rect.intersects(_entry(u).rect):
					next.append(r)
					continue
				for piece in Geometry2D.clip_polygons(r, u):
					if not Geometry2D.is_polygon_clockwise(piece):
						next.append(piece)
			rest = next
		out.append_array(rest)
	return out


## The flat colour of the ground at `p` as it is drawn: the top layer there, under the grain.
func ground_colour(p: Vector2) -> Color:
	var c := _plain_colour(p)
	return c if hills == null else hills.hill_light(p, c, _plain_colour)


func _plain_colour(p: Vector2) -> Color:
	if _layers.is_empty():
		_build_layers()
	for i in range(_layers.size() - 1, -1, -1):
		for poly in _layers[i].polys:
			if _in(_entry(poly), p):
				var c: Color = _layers[i].color
				if c.a < 1.0:
					c = zones.ground(p)
				return Color(c.r * GRAIN_MEAN, c.g * GRAIN_MEAN, c.b * GRAIN_MEAN)
	return SEA


## On the sector, all land is coloured by area, with soft borders (ground.gdshader reads the mark in the alpha).
func _marked(c: Color, mark: int) -> Color:
	return Color(c.r, c.g, c.b, mark / 255.0) if zones != null and zones.sector else c


## The item the terrain is drawn into: behind the world, with the areas' colours. Elsewhere, the world itself.
func _terrain(ci: CanvasItem) -> RID:
	if zones == null or not zones.sector:
		return ci.get_canvas_item()
	if not _ground_item.is_valid():
		var mat := ShaderMaterial.new()
		mat.shader = load("res://scripts/ground.gdshader")
		for pic in ["ids", "around", "noise", "shapes", "marks"]:
			mat.set_shader_parameter(pic, load("res://art/map/ground_%s.png" % pic))
		mat.set_shader_parameter("origin", zones.Areas.ORIGIN * scale)
		mat.set_shader_parameter("texel", zones.TEX_PIXEL * scale)
		_ground_material = mat
		_ground_item = RenderingServer.canvas_item_create()
		RenderingServer.canvas_item_set_material(_ground_item, mat.get_rid())
		RenderingServer.canvas_item_set_draw_behind_parent(_ground_item, true)
		RenderingServer.canvas_item_set_default_texture_repeat(_ground_item, RenderingServer.CANVAS_ITEM_TEXTURE_REPEAT_ENABLED)
		RenderingServer.canvas_item_set_default_texture_filter(_ground_item, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
	RenderingServer.canvas_item_set_parent(_ground_item, ci.get_canvas_item())
	RenderingServer.canvas_item_clear(_ground_item)
	return _ground_item


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and hills != null and hills.has_method("free_items"):   # gone already when the game closes
		hills.free_items()
	if what == NOTIFICATION_PREDELETE and _ground_item.is_valid():
		RenderingServer.free_rid(_ground_item)
	if what == NOTIFICATION_PREDELETE and _sea_item.is_valid():
		RenderingServer.free_rid(_sea_item)


## The sea: its own item over the ground and under everything else, hidden when no water is near.
func _draw_sea(ci: CanvasItem, view: Rect2, t: float) -> void:
	if shore == null:
		return
	if not _sea_item.is_valid():
		_sea_mat = ShaderMaterial.new()
		_sea_mat.shader = load("res://scripts/sea.gdshader")
		var noise := ImageTexture.create_from_image(shore.noise)
		var params := {"field": ImageTexture.create_from_image(shore.img), "noise": noise, "tile": DecorArt.WATER,
			"field_from": shore.from, "field_size": Vector2(shore.w, shore.h) * shore.cell, "wade": T.WADE_DEPTH, "deep": T.SWIM_DEPTH,
			"period": T.WAVE_PERIOD, "noise_size": T.WAVE_NOISE, "sand_part": T.WAVE_SAND_PART, "run_up": T.WAVE_REACH, "sand": C_SAND,
			"near_mask": _near_mask()}
		for key in params:
			_sea_mat.set_shader_parameter(key, params[key])
		_sea_mat.set_shader_parameter("mask_span", _mask_span)
		_sea_item = RenderingServer.canvas_item_create()
		RenderingServer.canvas_item_set_material(_sea_item, _sea_mat.get_rid())
		RenderingServer.canvas_item_set_draw_behind_parent(_sea_item, true)
	RenderingServer.canvas_item_set_parent(_sea_item, ci.get_canvas_item())   # after the ground's, so drawn over it
	RenderingServer.canvas_item_clear(_sea_item)
	if not sea_near(view):
		return
	_sea_mat.set_shader_parameter("t", floorf(t * T.WAVE_FPS) / T.WAVE_FPS if waves else 1.9)
	RenderingServer.canvas_item_add_rect(_sea_item, view, Color.WHITE)


## Where the new water is drawn: the sector and one screen past its line. White = drawn. Elsewhere the sea stays as it was.
func _near_mask() -> ImageTexture:
	var cell := 256.0
	var size: Vector2 = (Vector2(shore.w, shore.h) * shore.cell / cell).ceil()
	var img := Image.create_empty(int(size.x), int(size.y), false, Image.FORMAT_R8)
	if sector.is_empty():
		img.fill(Color.WHITE)
	else:
		_grown = Geometry2D.offset_polygon(sector, T.SEA_SCREEN)
		for y in int(size.y):
			for x in int(size.x):
				var p: Vector2 = shore.from + (Vector2(x, y) + Vector2(0.5, 0.5)) * cell
				if new_water(p):
					img.set_pixel(x, y, Color.WHITE)
	_mask_span = size * cell
	return ImageTexture.create_from_image(img)


## The swirls on this screen, for the sea shader.
func set_swirls(list: Array) -> void:
	if _sea_mat == null:
		return
	var sw := PackedVector4Array()
	var si := PackedVector4Array()
	for s in list.slice(0, 24):
		sw.append(Vector4(s.x, s.y, s.R, s.s * s.turn))
		si.append(Vector4(s.id, 0, 0, 0))
	_sea_mat.set_shader_parameter("swn", sw.size())
	if not sw.is_empty():
		_sea_mat.set_shader_parameter("sw", sw)
		_sea_mat.set_shader_parameter("si", si)


## Is `p` where the new water is drawn: in the sector or one screen past its line?
func new_water(p: Vector2) -> bool:
	return sector.is_empty() or _grown.any(func(poly): return Geometry2D.is_point_in_polygon(p, poly))


## Is any sea (or wet sand) inside `view`? Looked at every 256 units, which is close enough.
func sea_near(view: Rect2) -> bool:
	var nx := mini(24, ceili(view.size.x / 256.0))
	var ny := mini(24, ceili(view.size.y / 256.0))
	var spare: float = 180.0 + maxf(view.size.x / nx, view.size.y / ny)
	for y in ny + 1:
		for x in nx + 1:
			if shore.coast(view.position + view.size * Vector2(float(x) / nx, float(y) / ny)) > -spare:
				return true
	return false


## The three depths as plain colours, for the zoomed-out map.
func _plain_sea_picture() -> ImageTexture:
	if _plain_sea == null:
		var img := Image.create_empty(shore.w, shore.h, false, Image.FORMAT_RGBA8)
		for y in shore.h:
			for x in shore.w:
				var d: float = shore.v.decode_half((y * shore.w + x) * 6 + 4)
				if d > 0.0:
					img.set_pixel(x, y, SEA_COLOURS[0 if d <= T.WADE_DEPTH else (1 if d <= T.SWIM_DEPTH else 2)])
				else:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
		_plain_sea = ImageTexture.create_from_image(img)
	return _plain_sea


## A shape the island may not have: [] or [it].
func _one(flat: PackedFloat32Array) -> Array:
	return [] if flat.is_empty() else [_poly(flat)]


## Made while the game loads, so the first zoom out does not stutter.
func build_overview() -> void:
	if _overview == null:
		_overview = _mesh(bounds.grow(2000.0), Vector2.ZERO, false)


## The whole island seen from far away: plain shapes, trails and names, no trees. `zoom` is the camera's, so that
## lines and text keep the same size on screen however far out you are.
func draw_overview(ci: CanvasItem, view: Rect2, zoom: float) -> void:
	build_overview()
	var item := _terrain(ci)
	RenderingServer.canvas_item_add_rect(item, view.grow(64.0), SEA)
	if shore != null:
		RenderingServer.canvas_item_add_texture_rect(item, Rect2(shore.from, Vector2(shore.w, shore.h) * shore.cell), _plain_sea_picture().get_rid())
	if _sea_item.is_valid():
		RenderingServer.canvas_item_clear(_sea_item)
	RenderingServer.canvas_item_add_mesh(item, _overview.get_rid())
	if hills != null:
		hills.draw_overview(ci)
	for t in D.TRAILS:
		var pts := PackedVector2Array()
		for i in range(0, t.size(), 2):
			pts.append(Vector2(t[i], t[i + 1]) * scale)
		ci.draw_polyline(pts, C_TRAIL, maxf(TRAIL_WIDTH, 1.5 / zoom))
	if not border.is_empty():
		ci.draw_polyline(border, Color("e5322d"), 3.0 / zoom)
	for a in area_points:
		_map_text(ci, a.pos, a.name, zoom, 11, Color(1, 1, 1, 0.85))
	for i in spawns.size():
		_map_text(ci, spawns[i], "S%d" % (i + 1), zoom, 15, Color("fff3c4"))
	ci.draw_set_transform(Vector2.ZERO)


func _map_text(ci: CanvasItem, at: Vector2, s: String, zoom: float, size: int, col: Color) -> void:
	var f := ThemeDB.fallback_font
	ci.draw_set_transform(at, 0.0, Vector2.ONE / zoom)
	ci.draw_string_outline(f, Vector2(-150, 0), s, HORIZONTAL_ALIGNMENT_CENTER, 300.0, size, 4, Color(0, 0, 0, 0.7))
	ci.draw_string(f, Vector2(-150, 0), s, HORIZONTAL_ALIGNMENT_CENTER, 300.0, size, col)


func _circle(c: Vector2, r: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		out.append(c + Vector2.from_angle(TAU * i / n) * r)
	return out


func _chunk_mesh(k: Vector2i) -> ArrayMesh:
	return _mesh(Rect2(Vector2(k) * CHUNK, Vector2(CHUNK, CHUNK)).grow(2.0), Vector2(k) * CHUNK, true)


func _mesh(rect: Rect2, origin: Vector2, edges: bool) -> ArrayMesh:
	if _layers.is_empty():
		_build_layers()
	var clip := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
	var verts := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	for layer in _layers:
		for poly in layer.get("draw", layer.polys):
			var pr: Rect2 = _entry(poly).rect
			if not pr.intersects(rect):
				continue
			var whole: bool = rect.encloses(pr)
			if edges and layer.edge.a > 0.0:   # the thin dark edge: the whole shape a touch bigger, underneath (cut to the chunk afterwards,
				# so the chunk border itself never gets an outline)
				for big in Geometry2D.offset_polygon(poly, 2.5, Geometry2D.JOIN_MITER):
					var bigs: Array = [big] if whole else Geometry2D.intersect_polygons(big, clip)
					for bp in bigs:
						_add_tris(bp, layer.edge, verts, cols, idx)
			var pieces: Array = [poly] if whole else Geometry2D.intersect_polygons(poly, clip)
			for piece in pieces:
				_add_tris(piece, layer.color, verts, cols, idx)
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	var uvs := PackedVector2Array()
	uvs.resize(verts.size())
	for i in verts.size():
		uvs[i] = (verts[i] - origin) / TILE
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _add_tris(poly: PackedVector2Array, color: Color, verts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array) -> void:
	var tri := Geometry2D.triangulate_polygon(poly)
	if tri.is_empty():
		return
	var base := verts.size()
	verts.append_array(poly)
	for i in poly.size():
		cols.append(color)
	for t in tri:
		idx.append(base + t)


## Draws the ground, the flat decoration and planned-spot markers that are inside `view` (world units). Cheap when you stand still
## and when you walk: at most a few chunks of terrain and a few dozen markers are touched per frame.
func draw(ci: CanvasItem, view: Rect2, t: float, sea := Rect2()) -> void:
	var w := view.grow(64.0)
	var wet := (sea if sea.has_area() else view).grow(64.0)
	var from := (wet.position / WATER_TILE).floor() * WATER_TILE
	var item := _terrain(ci)
	RenderingServer.canvas_item_add_set_transform(item, Transform2D(Vector2(2, 0), Vector2(0, 2), from))     # one art pixel = 2 world units
	RenderingServer.canvas_item_add_texture_rect(item, Rect2(Vector2.ZERO, ((wet.end - from) / WATER_TILE).ceil() * WATER_TILE * 0.5), DecorArt.WATER.get_rid(), true)
	RenderingServer.canvas_item_add_set_transform(item, Transform2D())
	_draw_sea(ci, wet, t)
	var c0 := Vector2i((view.position / CHUNK).floor())
	var c1 := Vector2i((view.end / CHUNK).floor())
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var k := Vector2i(cx, cy)
			if not Rect2(Vector2(k) * CHUNK, Vector2(CHUNK, CHUNK)).intersects(bounds):
				continue
			if not chunks.has(k):
				chunks[k] = _chunk_mesh(k)
			RenderingServer.canvas_item_add_mesh(item, chunks[k].get_rid(), Transform2D(), Color.WHITE, DecorArt.GRAIN.get_rid())
	if hills != null:
		hills.draw(ci, view, _plain_colour)
	decor.draw_ground(ci, view)
	for at in _stones:
		if w.has_point(at):
			ci.draw_texture_rect(STONE, Rect2((at - STONE.get_size()).round(), STONE.get_size() * 2.0), false)
	# markers, from the small squares around the screen
	var g0 := Vector2i((view.position / CELL).floor())
	var g1 := Vector2i((view.end / CELL).floor())
	var fv := view.grow(160.0)
	for gy in range(g0.y, g1.y + 1):
		for gx in range(g0.x, g1.x + 1):
			for s in mark_cells.get(Vector2i(gx, gy), []):
				if fv.has_point(s.pos):
					_mark(ci, s, t)
	for c in crossings:
		if c.kind == "bridge":
			_bark(ci, c, view)
	_fence(ci, view.grow(64.0))
	for c in crossings:
		if fv.has_point(c.pos):
			_label(ci, c.pos + Vector2(0, -34), "%s (%s)" % [c.name, "fallen tree" if c.kind == "bridge" else "ford"], Color("fff3c4"))


## The border: a plain post-and-rail barrier, only the stretch near the screen.
## All rails go in one call and the posts after them, so it stays cheap to draw.
func _fence(ci: CanvasItem, view: Rect2) -> void:
	if border.is_empty():
		return
	var box := PackedVector2Array([view.position, Vector2(view.end.x, view.position.y), view.end, Vector2(view.position.x, view.end.y)])
	const GAP := 48.0
	var rails := PackedVector2Array()
	var posts := PackedVector2Array()
	for i in border.size() - 1:
		var a := border[i]
		var b := border[i + 1]
		var dir := (b - a).normalized()
		# side by side where the fence runs up the screen, so both rails show
		var steep := absf(dir.y) > absf(dir.x)
		var r1 := Vector2(-4, -18) if steep else Vector2(0, -20)
		var r2 := Vector2(4, -18) if steep else Vector2(0, -10)
		for part in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([a, b]), box):
			var t0: float = floorf((part[0] - a).dot(dir) / GAP) * GAP
			var t1: float = (part[-1] - a).dot(dir)
			if t0 > t1:
				var swap := t0
				t0 = floorf(t1 / GAP) * GAP
				t1 = swap
			var t := maxf(0.0, t0)
			while t <= t1:
				var p := (a + dir * t).round()
				var q := (a + dir * minf(t + GAP, a.distance_to(b))).round()
				rails.append_array(PackedVector2Array([p + r1, q + r1, p + r2, q + r2]))
				posts.append(p)
				t += GAP
	if posts.is_empty():
		return
	ci.draw_multiline(rails, Color8(150, 116, 76), 3.0)
	for p in posts:
		ci.draw_texture_rect(BRIDGE_POST, Rect2(p + Vector2(-8, -30), Vector2(16, 34)), false)


## Bark streaks and moss on a fallen-tree bridge, only the stretch near the screen.
func _bark(ci: CanvasItem, c: Dictionary, view: Rect2) -> void:
	var half: float = c.hw * 0.55
	var n := int(c.hl / 45.0)
	for i in range(-n, n):
		var h := absi(i * 7919 + 13)
		var at: Vector2 = c.pos + c.n * (i * 45.0) + c.t * (float(h % 101) / 50.0 - 1.0) * (half - 8.0)
		if not view.has_point(at):
			continue
		var along: Vector2 = c.n * (24.0 + h % 50)
		ci.draw_line(at, at + along, Color8(84, 64, 42) if h % 3 else Color8(132, 106, 74), 4.0)
		if h % 11 == 0:
			ci.draw_texture_rect(BARK_MOSS, Rect2(at - Vector2(2, 2), Vector2(18, 12)), false)


func _label(ci: CanvasItem, p: Vector2, s: String, col := Color.WHITE) -> void:
	var f := ThemeDB.fallback_font
	ci.draw_string_outline(f, p - Vector2(150, 0), s, HORIZONTAL_ALIGNMENT_CENTER, 300.0, 9, 3, Color(0, 0, 0, 0.6))
	ci.draw_string(f, p - Vector2(150, 0), s, HORIZONTAL_ALIGNMENT_CENTER, 300.0, 9, col)


## Planned spots are markers only: nothing happens when you stand on one yet.
func _mark(ci: CanvasItem, s: Dictionary, t: float) -> void:
	if s.get("hidden", false) or D.get("hide_marks", false):
		return
	var p: Vector2 = s.pos
	var label: String = s.name
	if s.cap != "":
		label += " · %s %s" % [s.cap, s.unit]
	if s.def.shape == "ripples":
		for i in 3:
			var k := fmod(t * 0.4 + i / 3.0, 1.0)
			ci.draw_arc(p, 10.0 + k * 44.0, 0.0, TAU, 24, Color(1, 1, 1, 0.55 * (1.0 - k)), 2.0)
	elif MARK_ART.has(s.def.shape):
		var tex: Texture2D = MARK_ART[s.def.shape]
		var size := tex.get_size() * 2.0
		ci.draw_texture_rect(tex, Rect2((p + Vector2(-size.x / 2.0, 30.0 - size.y)).round(), size), false)
	_label(ci, p + Vector2(0, 52), label, Color("fff3c4"))
