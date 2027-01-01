extends RefCounted
## Trees, palms, bushes, rocks and grass on an island. Nothing is stored: each CELL square is worked out from the
## island's area rules (islands/rules.gd) and one fixed seed when it is first needed, plus the pieces the island
## places by hand, so the server and every player get the same island, and a new T.MAP_SCALE still works.
## Trunks, fallen logs, palm trunks, boulders and rock groups block walking (`blocked`); everything else is only looks. Trunks keep their
## distance from each other (T.TREE_APART), across square edges too, so you can always walk round them.
##
## Trees come in four sizes (T.TREE_SIZES). Big ones are in `solids` with their crowns in the leaf roof; medium and
## small ones and fallen dry trees are in `young`: [foot, kind, which look, mossy (fallen only)].

const A = preload("res://scripts/decor_art.gd")
const ROCK_PICS := preload("res://art/rocks.png")   # tools/rock_art.py: look across, box down, then rubble
const ROCK_CELL := Vector2(40, 28)
const NO_ROCK := Vector2i(-999999, -999999)   # scenery boulders: they block, but are never mined
const O = preload("res://scripts/objects.gd")
const Scenery = preload("res://scripts/scenery.gd")
const TallGrass = preload("res://scripts/tall_grass.gd")
const T = preload("res://scripts/tune.gd")
const Trees = preload("res://scripts/tree_art.gd")
const Areas := preload("res://scripts/islands/areas.gd")
const FAMILIES := ["leafy", "pale", "pine"]
const TreeGrass = preload("res://scripts/tree_grass.gd")


const SEED := 20261222
const CELL := 1024.0
const SHADE := 0.24                  # how dark the ground is under a big crown
const Vines := preload("res://scripts/vines.gd")
const PLANT_ITEMS := ["vine", "moss", "palm_leaf", "dry_grass", "carrot", "pumpkin"]   # never on burnt ground
const U := 2.0                      # world units per art pixel

const BIG_UP := Vector2(0, -222)    # about the middle of a big tree's leaves, from the foot of its trunk
const ROOF_UP := Vector2(0, -118)   # ...and of the extra leaves that have no trunk
const CROWN_REACH := 160.0          # further than this from the middle of any crown, sideways or up, is not under it
const LEAN_SHIFT := 8.0             # how far the leaves of a leaning tree hang over
const BLOCK_REACH := 100.0           # no trunk or log reaches further than this from its foot
const PalmArt := preload("res://scripts/palm_art.gd")
const TREE_SIZE := {"giant_tree": "big", "medium_tree": "medium", "small_tree": "small", "fallen_tree": "fallen", "snapped_tree": "small"}
const SNAPPED := [preload("res://art/plants/snapped_large.png"), preload("res://art/plants/snapped_small.png")]

const TRAIL_CLEAR := 110.0          # no trunk or palm closer than this to the middle of a trail
const SPAWN_CLEAR := 230.0
const MAT_STRAY := 96.0               # a material spot can lie this far outside the square that grew it

var map                             # island_map.gd
var rules: Dictionary               # islands/rules.gd, or the island's own
var solid := true                   # off only in the self-test, to time walking in a straight line
var _grass_tints := {}               # Vector2i(foot) -> the colour of the ground there
var _tints_at := Vector2i.ZERO       # how many trees were down or away when the colours were read
const STANDING := ["tree", "palm", "young", "fallen"]
var _cands := {}                     # Vector3i -> _candidate()
var _cands_lock := Mutex.new()
var _standing_kept := {}             # Vector2i -> _standing(), for the neighbours
var _standing_lock := Mutex.new()
var _spawn_shapes_kept: Array = []
var cells := {}                     # Vector2i -> {solids, roof, bits, mats, young, scenery}
var vine_frame := Callable()        # (tree, its vine spots) -> the frame to show, -1 bare. Set by fall_view.gd.
var cut := {}                       # trees felled: Vector2i(foot) -> world time. Set by the world.
var gone := {}                      # trees kept away because something of a survivor's is there: Vector2i(foot) -> true
var _spawn_logs: Array = []         # [pos, look]: fallen dry trees by every start point, worked out when first needed
var _logs_lock := Mutex.new()
var big := {}                       # ...the giants among them: Vector2i(foot) -> true
var broken := {}                    # rocks mined away: Vector2i(foot) -> world time. Set by the world.
var cracks := {}                    # drawing only: rock -> [[side, step]], set each frame by the world
var now := {}                       # drawing only, set each frame by fall_view.gd: foot -> {gone, lean, shake, cuts, small}
var scenery                         # scenery.gd: ground patches, carpet, groups
var grass                           # tall_grass.gd: patches to hide in
var _tasks := {}                    # Vector2i -> task id: squares being worked out in the background
var _done := {}                     # their results, until the game takes them
var waited := 0                     # squares the game had to stand still for: each one is a visible hitch
var _lock := Mutex.new()
var _flint_lock := Mutex.new()
var _trail_segs := {}               # Vector2i -> [[a, b]]
var _features := {}                 # Vector2i -> [[kind, pos, variant]]
var _placed := {}                   # Vector2i -> the island's hand-placed scenery
var _keep_clear: Array = []         # [[pos, radius]]: no trunks or roof
var _bare: Array = []               # [[pos, radius]]: nothing grows at all
var _forest: Array = []
var _water: Array = []              # lake and rivers, for material spots
var _volcano: Array = []
var _mountains: Array = []          # ridges and the volcano
var _use_at: Array = []             # where you use a placed thing: material spots keep away
var _bush_spots: Array = []         # where the hand-placed berry spots were
var _old_made: Array = []           # ...and the four bushes each has now
var _old_lock := Mutex.new()
var _grass: Array = []
var _ridge: Array = []
var _land: Array = []
var _noise := {"mood": FastNoiseLite.new(), "group": FastNoiseLite.new()}   # mood: thick / open / clear; group: palms in groups
var _scatter_most := {}             # ground -> highest roll that grows anything
var _mat_spots: Array = []          # [item, pos] material spots this island places by hand
var _flint_spots: Array = []         # flint by the spawns, worked out when first needed


const BurntArt := preload("res://scripts/burnt_art.gd")
static var _shade: Texture2D
var burnt_art   # burnt_art.gd, null without zones
var zones   # map.zones: areas, forest patches, ages and burnt ground (null on islands without)


func _init(m) -> void:
	map = m
	rules = map.D.rules
	_noise.mood.seed = SEED
	_noise.mood.frequency = 1.0 / 1500.0
	_noise.group.seed = SEED + 1
	_noise.group.frequency = 1.0 / 520.0
	zones = map.zones
	for p in map.D.FORESTS:
		_forest.append(map._entry(map._poly(p)))
	if zones != null:
		for e in zones.forests:
			_forest.append(map._entry(e[1]))
	for set_of in [map.D.GRASS, map.D.MEADOW]:
		for p in set_of:
			_grass.append(map._entry(map._poly(p)))
	for p in map.D.RIDGES:
		_ridge.append(map._entry(map._poly(p)))
	_mountains = _ridge + _volcano
	_land = map.land
	_water = map.rivers.duplicate()
	if not map.D.LAKE.is_empty():
		_water.append(map._entry(map._poly(map.D.LAKE)))
	if not map.D.VOLCANO.is_empty():
		_volcano.append(map._entry(map._poly(map.D.VOLCANO)))
	for th in map.usable:
		_use_at.append(th.stand)
	for th in map.things:
		if th.kind == "berry_bush" and map.inside(th.stand):
			_bush_spots.append(th.stand)
			_use_at.append(th.stand)
	_bare = map.D.bare
	_mat_spots = map.D.get("mat_spots", [])
	for s in map.spawns:
		_keep_clear.append([s, SPAWN_CLEAR])
	if map.test_ground != Vector2.ZERO:
		_keep_clear.append([map.test_ground, 320.0])
	for th in map.things:
		var def: Dictionary = th.def
		if def.get("clear", 0.0) > 0.0:
			_keep_clear.append([th.pos, def.clear])
		if def.has("res") and th.stand != th.pos:
			_keep_clear.append([th.stand, def.clear])
		if def.look in O.SCENERY:
			var k := _cell_of(th.pos)
			if not _placed.has(k):
				_placed[k] = []
			_placed[k].append(th)
	for g in rules.scatter.ground:
		var most := 0.0
		for row in rules.scatter.ground[g].mix:
			most = maxf(most, row[1][-1][1])
		_scatter_most[g] = most
	for t in map.D.TRAILS:
		_add_trail(t)
	_add_trail(map.D.ROUTE)
	_add_trail(map.D.CRASH_PATH)
	_plan_features()
	grass = TallGrass.new(self)
	scenery = Scenery.new(self)
	TreeGrass.build()
	if zones != null:
		burnt_art = BurntArt.new(self)


func _add_trail(flat: PackedFloat32Array) -> void:
	for i in range(0, flat.size() - 2, 2):
		var a: Vector2 = Vector2(flat[i], flat[i + 1]) * map.scale
		var b: Vector2 = Vector2(flat[i + 2], flat[i + 3]) * map.scale
		var r := Rect2(a, Vector2.ZERO).expand(b).grow(TRAIL_CLEAR)
		for y in range(floori(r.position.y / CELL), floori(r.end.y / CELL) + 1):
			for x in range(floori(r.position.x / CELL), floori(r.end.x / CELL) + 1):
				var k := Vector2i(x, y)
				if not _trail_segs.has(k):
					_trail_segs[k] = []
				_trail_segs[k].append([a, b])


## Points of interest beside the main route, alternating sides at uneven distances.
func _plan_features() -> void:
	var every: float = rules.features.every
	var gone := 0.0
	var next := every * 0.5
	var n := 0
	var route: PackedVector2Array = map.route
	for i in range(route.size() - 1):
		var a: Vector2 = route[i]
		var b: Vector2 = route[i + 1]
		var length := a.distance_to(b)
		var dir := (b - a) / maxf(length, 1.0)
		while next < gone + length:
			var side := 1.0 if _rand(n, 0, 90) < 0.5 else -1.0
			var pos := a + dir * (next - gone) + dir.orthogonal() * side * (150.0 + 70.0 * _rand(n, 1, 90))
			var k := _cell_of(pos)
			if not _features.has(k):
				_features[k] = []
			_features[k].append([int(_rand(n, 2, 90) * 4.0), pos, n])
			n += 1
			next += every * (0.75 + 0.5 * _rand(n, 3, 90))
		gone += length


# --- the same "random" numbers everywhere ------------------------------------

func _rand(x: int, y: int, salt: int) -> float:
	var h := (x * 374761393 + y * 668265263 + (salt + SEED) * 1274126177) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1103515245) & 0xffffffff
	return float(h ^ (h >> 16)) / 4294967296.0


func _cell_of(p: Vector2) -> Vector2i:
	return Vector2i((p / CELL).floor())


func _in_any(set_of: Array, p: Vector2) -> bool:
	for e in set_of:
		if map._in(e, p):
			return true
	return false


## "forest", "grass", "sand" or "" (water, mountain). `thickened` false: as the forest outlines alone have it.
func ground_at(p: Vector2, thickened := true) -> String:
	if not _in_any(_land, p):
		return ""
	if _in_any(_ridge, p):
		return "ridge"
	if (thickened and zones != null and zones.thick(p)) or _in_any(_forest, p):
		return "forest"
	return "grass" if _in_any(_grass, p) else "sand"


## On or beside a ford or bridge (they stay clear).
func near_crossing(p: Vector2, margin: float) -> bool:
	for c in map.crossings:
		var d: Vector2 = p - c.pos
		if absf(d.dot(c.t)) <= c.hw + margin and absf(d.dot(c.n)) <= c.hl + margin:
			return true
	return false


func trail_distance(p: Vector2) -> float:
	var best := INF
	for s in _trail_segs.get(_cell_of(p), []):
		best = minf(best, Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_squared_to(p))
	return sqrt(best)


## May a trunk stand here? Away from trails, crossings, spawns and marked places, and on dry ground all round.
func _trunk_ok(p: Vector2) -> bool:
	if trail_distance(p) < TRAIL_CLEAR:
		return false
	for k in _keep_clear:
		if p.distance_squared_to(k[0]) < k[1] * k[1]:
			return false
	if near_crossing(p, 130.0):
		return false
	if zones != null and (zones.reserved(p) or zones.mid_clearing(p)):
		return false
	for off in [Vector2.ZERO, Vector2(52, 0), Vector2(-52, 0), Vector2(0, 52), Vector2(0, -52)]:
		if not map.natural_ground(p + off):
			return false
	return true


## Which look grows here: big 0 kapok, 1 strangler fig, 2 great pale, 3 great pine; medium 0 sea almond,
## 1 island pine, 2 pale; small 0 twin stem, 1 young round, 2 tall narrow (pale), 3 young pine. Fallen logs have no
## family. Deep forest has darker big trees. It comes from the place alone, so server and game agree.
func _species(size: String, p: Vector2) -> int:
	var h := Vector2i(p)
	var r := _rand(h.x, h.y, 140)
	if size == "fallen":
		return mini(int(r * Trees.FALLEN.size()), Trees.FALLEN.size() - 1)
	var family := family_of(p)
	if _rand(h.x, h.y, 141) >= T.TREE_OWN_FAMILY:
		var others := FAMILIES.duplicate()
		others.erase(family)
		family = others[0 if _rand(h.x, h.y, 142) < 0.5 else 1]
	match [size, family]:
		["big", "pale"]:
			return 2
		["big", "pine"]:
			return 3
		["big", _]:
			return 0 if r < (0.45 if ground_at(p) == "forest" else 0.65) else 1
		["medium", "pale"]:
			return 2
		["medium", "pine"]:
			return 1
		["small", "pale"]:
			return 2
		["small", "pine"]:
			return 3
		["small", _]:
			return 0 if r < 0.5 else 1
	return 0


## How much bigger than its picture the standing tree at `p` is. Where trees grow never depends on it.
func tree_scale(p: Vector2) -> float:
	if zones == null or zones.area(p) != "Old Forest" or zones.burnt(p):
		return 1.0
	return T.OLD_FOREST_TREE_SIZE


## The tree family of the area a place is in (world units).
func family_of(p: Vector2) -> String:
	return Areas.family_at(p / map.scale)


## Which of its three crowns a standing tree has.
func _crown_of(p: Vector2) -> int:
	return int(_rand(int(p.x), int(p.y), 145) * 3.0) % 3


# --- building one square -------------------------------------------------------

## The first [above, value] line the noise beats at `p`, or `none`.
func _pick(rows: Array, noise: String, p: Vector2, none):
	for row in rows:
		if row[0] == -INF or _noise[noise].get_noise_2dv(p) > row[0]:
			return row[1]
	return none


## Possible trunk in grid square (x, y): [wanted, pos, priority]. Wanted depends on what the ground is there.
func _candidate(x: int, y: int, rule: Dictionary, memo: Dictionary) -> Array:
	var salt: int = rule.salt
	var key := Vector3i(x, y, salt)
	if memo.has(key):
		return memo[key]
	_cands_lock.lock()   # kept for the whole game: neighbouring squares ask for the same ones over and over
	var had: Variant = _cands.get(key)
	_cands_lock.unlock()
	if had != null:
		memo[key] = had
		return had
	var p: Vector2 = (Vector2(x, y) + Vector2(_rand(x, y, salt), _rand(x, y, salt + 1))) * rule.grid
	var g := ground_at(p)
	var chance: float = _pick(rule.chance.get(g, []), rule.noise, p, 0.0)
	var roll := _rand(x, y, salt + 2)
	# the area table is only asked where it can still matter: a tree never grows where the ground gives it none
	if zones != null and zones.sector and (O.KINDS[rule.kind].look == "palm" or (chance > 0.0 and roll < 0.95)):
		chance = _area_chance(rule.kind, p, g, chance)
	var out := [chance > 0.0 and roll < chance, p, _rand(x, y, salt + 3)]
	memo[key] = out
	_cands_lock.lock()
	_cands[key] = out
	_cands_lock.unlock()
	return out


## A tree rule's chance as the area, its part and the patch's age have it. Palms stay by every start.
func _area_chance(kind: String, p: Vector2, g: String, chance: float) -> float:
	if O.KINDS[kind].look == "palm":
		if zones.burnt(p):
			return 0.0
		if zones.in_grove(p):
			return 0.0 if zones.age(p) == "clearing" else T.GROVE_PALMS
		if g != "sand":
			return chance
		for s in map.spawns:
			if p.distance_squared_to(s) < 700.0 * 700.0:
				return chance
		return chance * zones.table(p).palms * T.PALM_ELSEWHERE
	var size: String = TREE_SIZE[kind]
	return minf(0.95, chance * zones.tree_share(p, size, g == "forest"))


## Spread without rows or clumps: a candidate stays only if no wanted one within `gap` has a higher priority.
func _spread(rect: Rect2, rule: Dictionary, memo: Dictionary) -> Array:
	var out: Array = []
	var grid: float = rule.grid
	var gap: float = rule.gap
	var reach := ceili(gap / grid)
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var c := _candidate(x, y, rule, memo)
			if not c[0] or not rect.has_point(c[1]):
				continue
			var keep := true
			var room := gap
			if zones != null and rule.has("margin") and zones.heart(c[1]):
				room = maxf(gap * T.HEART_GAP, 90.0)
			for j in range(-reach, reach + 1):
				for i in range(-reach, reach + 1):
					if i == 0 and j == 0:
						continue
					var o := _candidate(x + i, y + j, rule, memo)
					if o[0] and o[2] > c[2] and c[1].distance_squared_to(o[1]) < room * room:
						keep = false
			if keep:
				out.append(c[1])
	return out


## The square at `k`, from the background work if it was asked for early, else worked out now.
func cell(k: Vector2i) -> Dictionary:
	if cells.has(k):
		return cells[k]
	if not _tasks.has(k):
		waited += 1
		cells[k] = _build(k)
	else:
		waited += int(not WorkerThreadPool.is_task_completed(_tasks[k]))
		_take(k)
	return cells[k]


## Work out the squares just beyond the screen on other threads, so walking never waits for them.
func prefetch(view: Rect2) -> void:
	collect()
	ask(view.grow(CELL))


## Take in the squares the other threads have finished.
func collect() -> void:
	for k in _tasks.keys():
		if WorkerThreadPool.is_task_completed(_tasks[k]):
			_take(k)


## Have the squares `area` touches worked out on other threads, if they aren't yet.
func ask(area: Rect2) -> void:
	var c0 := _cell_of(area.position)
	var c1 := _cell_of(area.end)
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			var k := Vector2i(x, y)
			if not cells.has(k) and not _tasks.has(k):
				_tasks[k] = WorkerThreadPool.add_task(_build_task.bind(k))


## Wait for any background work (before the game closes).
func finish() -> void:
	for k in _tasks.keys():
		_take(k)


func _take(k: Vector2i) -> void:
	WorkerThreadPool.wait_for_task_completion(_tasks[k])
	_tasks.erase(k)
	_lock.lock()
	cells[k] = _done[k]
	_done.erase(k)
	_lock.unlock()


func _build_task(k: Vector2i) -> void:
	var d := _build(k)
	_lock.lock()
	_done[k] = d
	_lock.unlock()


## The trunks, palms and fallen trees of a square as the rules grow them, before anything gives way: {solids, young,
## bits (what grows round them)}. Kept, because every square looks at its neighbours'.
func _standing(k: Vector2i) -> Dictionary:
	_standing_lock.lock()
	var had: Variant = _standing_kept.get(k)
	_standing_lock.unlock()
	if had != null:
		return had
	var rect := Rect2(Vector2(k) * CELL, Vector2(CELL, CELL))
	var d := {"solids": [], "roof": [], "bits": [], "mats": [], "young": []}
	if rect.intersects(map.bounds):
		var memo := {}
		var field := _tree_field(rect, memo)
		for e in field:
			if rect.has_point(e[0]):
				_add_tree(d, e[1], e[0])
		for rule in rules.spread:
			for p in _spread(rect, rule, memo):
				if _trunk_ok(p) and not _is_bare(p) and not _near_tree(field, p, rule.get("avoid", {})) and _stays(rule.kind, p):
					_add_solid(d, rule.kind, p)
		for f in _features.get(k, []):
			_add_feature(d, field, f)
		for th in _placed.get(k, []):
			if th.def.look in STANDING:
				_add_placed(d, th)
	d["shapes"] = (d.solids + d.young).map(trunk_shape)
	_standing_lock.lock()
	_standing_kept[k] = d
	_standing_lock.unlock()
	return d


func _spawn_log_record(e: Array) -> Array:
	return [e[0], "fallen_tree", e[1], ground_at(e[0]) != "sand"]


## The trunk and log footprints that could reach into `box`, a list per square: only the squares near it are grown.
func _trunks_reaching(box: Rect2) -> Array:
	var out: Array = []
	var from := _cell_of(box.position - Vector2(80, 40))
	var to := _cell_of(box.end + Vector2(80, TRUNK_UP + 40.0))
	for y in range(from.y, to.y + 1):
		for x in range(from.x, to.x + 1):
			out.append(_standing(Vector2i(x, y)).shapes)
	return out


func _spawn_shapes() -> Array:
	if _spawn_shapes_kept.is_empty():
		_spawn_shapes_kept = spawn_logs().map(func(e): return trunk_shape(_spawn_log_record(e)))
	return _spawn_shapes_kept


## Does a trunk or a log lie across this footprint?
func crosses_trunk(mine: Dictionary) -> bool:
	for shapes in _trunks_reaching(mine.box):
		for o in shapes:
			if conflict(mine, o):
				return true
	return _spawn_shapes().any(func(o): return conflict(mine, o))


## What would lie across something gives way: a fallen tree to any trunk (and to a log that comes first), a boulder
## to a trunk or a log. The big bushes and leaves do the same in scenery.gd. What an island places by hand stays.
func _unclutter(d: Dictionary, k: Vector2i) -> void:
	var spawn := spawn_logs().map(func(e): return e[0])
	var hand: Array = _placed.get(k, []).map(func(th): return th.pos.round())
	d.young = d.young.filter(func(t):
		if t[1] != "fallen_tree" or t[0] in spawn or t[0] in hand:
			return true
		var mine := trunk_shape(t)
		if _spawn_shapes().any(func(o): return conflict(mine, o)):
			return false
		for shapes in _trunks_reaching(mine.box):
			for o in shapes:
				if o.kind == "log" and (o.a == mine.a or o.a.y > mine.a.y or (o.a.y == mine.a.y and o.a.x > mine.a.x)):
					continue   # of two logs, the one further up the island stays
				if conflict(mine, o):
					return false
		return true)
	d.bits = d.bits.filter(func(b):
		if b[2] != "rock" or b.size() > 3:
			return true
		var mine := piece_shape("rock", b[0], b[1].size)
		return not crosses_trunk(mine))


## Reads the map and nothing that changes, so it is safe on any thread.
func _build(k: Vector2i) -> Dictionary:
	var rect := Rect2(Vector2(k) * CELL, Vector2(CELL, CELL))
	var d := {"solids": [], "roof": [], "bits": [], "mats": [], "young": []}
	if not rect.intersects(map.bounds):
		return d
	var st := _standing(k)
	for key in ["solids", "young", "bits"]:
		d[key] = st[key].duplicate()
	for rule in rules.roof:
		_fill_roof(d, rect, rule)
	for e in spawn_logs():
		if rect.has_point(e[0]):
			d.young.append(_spawn_log_record(e))
	_scatter(d, rect)
	for th in _placed.get(k, []):
		if not th.def.look in STANDING:
			_add_placed(d, th)
	_unclutter(d, k)
	_materials(d, rect, T.MAT_RULES)
	_materials(d, rect, T.MAT_EXTRA_RULES, true)
	_spawn_flint_in(d, rect)
	d.bits.sort_custom(func(a, b): return a[0].y < b[0].y)
	d["snapped"] = _snapped_pines(d, rect)   # the big plants keep off them
	scenery.fill(d, rect)
	d["rocks"] = _solid_rocks(d)
	d["bushes"] = _bushes(d, rect)   # last: nothing else moves for them
	for t in d.snapped:              # after even them: they came later, and move no bush or spot
		if not d.bushes.any(func(b): return t[0].distance_to(b[0]) < T.SNAPPED_ROOM):
			d.young.append(t)
	return d


## Snapped pines stand where there is room left: [foot, "snapped_tree", 0 large or 1 small].
func _snapped_pines(d: Dictionary, rect: Rect2) -> Array:
	var out: Array = []
	if zones == null or not zones.sector:
		return out
	var grid := T.SNAPPED_GRID
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var p := ((Vector2(x, y) + Vector2(0.2, 0.2) + Vector2(_rand(x, y, 620), _rand(x, y, 621)) * 0.6) * grid).round()
			if not rect.has_point(p) or _rand(x, y, 622) >= T.SNAPPED_CHANCE or zones.area(p) != "The Pines" or zones.burnt(p):
				continue
			if not _trunk_ok(p) or _is_bare(p) or not _snapped_room(d, p):
				continue
			out.append([p, "snapped_tree", int(_rand(x, y, 623) * 2.0) % 2])
	return out


func _snapped_room(d: Dictionary, p: Vector2) -> bool:
	var room := T.SNAPPED_ROOM * T.SNAPPED_ROOM
	var taken: Array = _use_at.duplicate()
	for m in d.mats:
		taken.append(m[0])
	for b in d.bits:
		if b[2] == "rock":
			taken.append(b[0])
	var k := _cell_of(p)
	for j in range(-1, 2):   # trunks across the square's edge too
		for i in range(-1, 2):
			for t in _standing(k + Vector2i(i, j)).solids + _standing(k + Vector2i(i, j)).young:
				taken.append(t[0])
	if taken.any(func(at): return p.distance_squared_to(at) < room):
		return false
	return not crosses_trunk(_shape("tree", p, p - Vector2(0, TRUNK_UP), 24.0))


# --- berry bushes ------------------------------------------------------------
# Scenery by the same fixed dice as the rest, so every screen has them; only the picked ones are remembered (world.gd).

## The four feet where each old berry spot was. A spot that now looks like sand (or sea, or slope) moves to the
## nearest ground that doesn't. Worked out once, when first needed.
func _old_clumps() -> Array:
	_old_lock.lock()
	if _old_made.is_empty():
		for at in _bush_spots:
			for k in 600:
				var c: Vector2 = at + Vector2.from_angle(TAU * (k % 12) / 12.0) * 40.0 * (k / 12)
				var made: Array = []
				for i in 4:
					var p := (c + Vector2.from_angle(TAU * i / 4.0 + 0.4) * 44.0).round()
					if _old_can_grow(p):
						made.append(p)
				if made.size() == 4:
					_old_made.append(made)
					break
	_old_lock.unlock()
	return _old_made


func _old_can_grow(p: Vector2) -> bool:
	if not map.wild_ground(p) or map.is_water(p) or _is_bare(p):
		return false
	if zones != null and zones.sector and (zones.shown_sand(p) or zones.burnt(p)):
		return false
	return not _in_tree(_standing(_cell_of(p)), p, T.BUSH_ROOM)


## [foot, handfuls when full] of every bush in this square.
func _bushes(d: Dictionary, rect: Rect2) -> Array:
	var out: Array = []
	var old := _old_clumps()
	for made in old:   # four where each old berry spot was
		for p in made:
			if rect.has_point(p):
				out.append([p, T.BUSH_OLD])
	var shapes := shapes_in(d)
	var reach := 150.0
	var salt := 500
	for kind in T.BUSH_CLUMPS:
		var row: Array = T.BUSH_CLUMPS[kind]
		var grid: float = row[0]
		salt += 10
		for y in range(floori((rect.position.y - reach) / grid), ceili((rect.end.y + reach) / grid)):
			for x in range(floori((rect.position.x - reach) / grid), ceili((rect.end.x + reach) / grid)):
				var c := (Vector2(x, y) + Vector2(_rand(x, y, salt), _rand(x, y, salt + 1))) * grid
				if not rect.grow(reach).has_point(c) or _bush_ground(c) != kind:
					continue
				var area: String = zones.area(c) if zones != null else ""
				if _rand(x, y, salt + 2) >= row[1] * T.BUSH_AREA.get(area, 1.0):
					continue
				var n: int = row[2] + mini(int(_rand(x, y, salt + 3) * (row[3] - row[2] + 1)), row[3] - row[2])
				if T.BUSH_LOOSE.has(area):
					n = mini(n, 2)
				var ring: float = [0.0, 30.0, 36.0, 44.0][n - 1] * T.BUSH_LOOSE.get(area, 1.0)
				for i in n:
					var p := (c + Vector2.from_angle(TAU * (float(i) / n + _rand(x, y, salt + 4))) * ring).round()
					if rect.has_point(p) and _bush_can_grow(d, shapes, p) and not out.any(func(b): return p.distance_to(b[0]) < 45.0):
						var h := Vector2i(p)
						var least: int = T.BUSH_HANDFULS[0]
						var most: int = T.BUSH_HANDFULS[1]
						out.append([p, least + mini(int(_rand(h.x, h.y, 160) * (most - least + 1)), most - least)])
	return out


## Which clump rule a place falls under: "meadow", "forest", "grass", or "" where no berries grow.
func _bush_ground(p: Vector2) -> String:
	var g := ground_at(p)
	if g == "" or g == "ridge":
		return ""
	var big: bool = zones != null and zones.sector
	if g == "sand" and not big:   # on the big island's areas what is drawn decides (zones.shown_sand)
		return ""
	if big and zones.area(p) == "Berry Meadow":
		return "meadow"
	if not big:
		for poly in map.D.MEADOW:
			if Geometry2D.is_point_in_polygon(p, map._poly(poly)):
				return "meadow"
	return "forest" if g == "forest" else "grass"


func _bush_can_grow(d: Dictionary, shapes: Array, p: Vector2) -> bool:
	if _bush_ground(p) == "" or not map.wild_ground(p) or near_crossing(p, 40.0) or _is_bare(p):
		return false
	if map.test_ground != Vector2.ZERO and p.distance_to(map.test_ground) < 320.0:
		return false
	if zones != null and (zones.burnt(p) or (zones.sector and zones.shown_sand(p))):
		return false
	if map.shore != null and map.shore.coast(p) > -T.BUSH_SHORE:
		return false
	for side in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		if map.is_water(p + side * 30.0):
			return false
	for at in _use_at:
		if p.distance_squared_to(at) < T.MAT_CLEAR * T.MAT_CLEAR:
			return false
	for made in _old_clumps():
		if made.any(func(q): return p.distance_to(q) < 110.0):
			return false
	if _in_tree(d, p, T.BUSH_ROOM) or d.mats.any(func(m): return p.distance_to(m[0]) < 40.0):
		return false
	for s in shapes:
		if Geometry2D.get_closest_point_to_segment(p, s.a, s.b).distance_to(p) < s.r + T.BUSH_ROOM:
			return false
	return true


## Handfuls the bush at `key` holds when full, 0 where there is none.
func bush_cap(key: Vector2i) -> int:
	for b in cell(_cell_of(Vector2(key))).get("bushes", []):
		if Vector2i(b[0]) == key:
			return b[1]
	return 0


## The bushes within `radius` of `p`: {pos, key, cap}.
func bushes_near(p: Vector2, radius: float) -> Array:
	var out: Array = []
	for d in _cells_in(Rect2(p, Vector2.ZERO).grow(radius)):
		for b in d.get("bushes", []):
			if p.distance_squared_to(b[0]) < radius * radius:
				out.append({"pos": b[0], "key": Vector2i(b[0]), "cap": b[1]})
	return out


# --- what may not lie across what ---------------------------------------------
# Every prop's footprint is a thick line: a trunk up its lower part, a log end to end, a rock or bush across.

const TRUNK_UP := 60.0              # how much of a standing trunk counts


func _shape(kind: String, a: Vector2, b: Vector2, r: float) -> Dictionary:
	return {"kind": kind, "a": a, "b": b, "r": r, "box": Rect2(a, Vector2.ZERO).expand(b).grow(r)}


func trunk_shape(t: Array) -> Dictionary:
	if t[1] == "fallen_tree":
		var rec: Dictionary = Trees.FALLEN[t[2]]
		return _shape("log", t[0] + rec.a * U, t[0] + rec.b * U, rec.thick)
	var r := float(O.KINDS[t[1]].block)
	return _shape("tree" if O.KINDS[t[1]].look != "palm" else "palm", t[0], t[0] - Vector2(0, TRUNK_UP), r)


## A rock or a big piece of scenery whose picture is `size` art pixels, standing at `foot`.
func piece_shape(kind: String, foot: Vector2, size: Vector2) -> Dictionary:
	var half := size.x * U * 0.35
	var up := Vector2(0, -size.y * U * 0.3)
	return _shape(kind, foot + Vector2(-half * 0.6, 0) + up, foot + Vector2(half * 0.6, 0) + up, minf(half * 0.7, size.y * U * 0.3))


func conflict(a: Dictionary, b: Dictionary) -> bool:
	if not a.box.intersects(b.box):
		return false
	var soft := ["plant", "rock"]      # boulders and bushes may lie against each other
	if a.kind in soft and b.kind in soft:
		return false
	var upright := ["tree", "palm"]    # one trunk behind another is only depth: the feet must not share ground
	if a.kind in upright and b.kind in upright:
		return a.a.distance_to(b.a) < a.r + b.r
	var near := Geometry2D.get_closest_points_between_segments(a.a, a.b, b.a, b.b)
	return near[0].distance_to(near[1]) < a.r + b.r


## The footprints of everything solid or big in a square.
func shapes_in(d: Dictionary) -> Array:
	var out: Array = []
	for t in d.solids + d.young:
		out.append(trunk_shape(t))
	for b in d.bits:
		if b[2] == "rock":
			out.append(piece_shape("rock", b[0], b[1].size))
	for e in d.get("big_pieces", []):
		out.append(piece_shape("rock" if e[0].begins_with("rock_group") else "plant", e[1], Scenery.regions[e[0]].size))
	return out


## What of the boulders and rock groups in a square blocks walking: [middle, half width, half height], the lower
## part of each picture. One beside a trunk, a spawn or a place you use stays walk-through, so nothing is shut in.
func _solid_rocks(d: Dictionary) -> Array:
	var all: Array = []   # [foot, picture size in art pixels]
	for b in d.bits:
		if b[2] == "rock":
			all.append([b[0], b[1].size, Vector2i(b[0])])
	for e in d.get("big_rocks", []):
		all.append([e[1], Scenery.regions[e[0]].size, NO_ROCK])
	var out: Array = []
	for e in all:
		var foot: Vector2 = e[0]
		var rx: float = e[1].x * U * T.ROCK_BLOCK_WIDTH
		var ry: float = e[1].y * U * T.ROCK_BLOCK_HEIGHT
		var room := rx + T.ROCK_ROOM
		if _keep_clear.any(func(k): return foot.distance_squared_to(k[0]) < pow(rx + T.ROCK_ROOM * 2.0, 2)):
			continue
		if zones != null and (zones.reserved(foot) or zones.mid_clearing(foot)):
			continue
		if d.solids.any(func(t): return foot.distance_squared_to(t[0]) < room * room):
			continue
		if trail_distance(foot - Vector2(0, ry)) < rx + 70.0 or near_crossing(foot - Vector2(0, ry), rx):
			continue   # a path, bridge or ford stays open
		out.append([foot - Vector2(0, ry), rx, ry, e[2]])
	return out


func _in_rock(p: Vector2, rock: Array) -> bool:
	if broken.has(rock[3]):
		return false
	var off: Vector2 = p - rock[0]
	return off.x * off.x / (rock[1] * rock[1]) + off.y * off.y / (rock[2] * rock[2]) < 1.0


## A grown rock as mining sees it: {key, foot, size, mid, rx, ry}.
func _rock_of(b: Array) -> Dictionary:
	var r: Rect2 = b[1]
	var rx: float = r.size.x * U * T.ROCK_BLOCK_WIDTH
	var ry: float = r.size.y * U * T.ROCK_BLOCK_HEIGHT
	var size := "big" if r.size.x >= 36.0 else ("medium" if r.size.x >= 26.0 else "small")
	return {"key": Vector2i(b[0]), "foot": b[0], "size": size, "mid": b[0] - Vector2(0, ry), "rx": rx, "ry": ry}


## The rocks still standing within `radius` of `p`.
func rocks_near(p: Vector2, radius: float) -> Array:
	var out: Array = []
	var c0 := _cell_of(p - Vector2(radius, radius))
	var c1 := _cell_of(p + Vector2(radius, radius))
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			for b in cell(Vector2i(x, y)).bits:
				if b[2] == "rock" and p.distance_squared_to(b[0]) < radius * radius and not broken.has(Vector2i(b[0])):
					out.append(_rock_of(b))
	return out


## The rock whose foot is `key`, broken or not; {} if none grows there.
func rock_at(key: Vector2i) -> Dictionary:
	var c := _cell_of(Vector2(key))
	for y in range(c.y - 1, c.y + 2):
		for x in range(c.x - 1, c.x + 2):
			for b in cell(Vector2i(x, y)).bits:
				if b[2] == "rock" and Vector2i(b[0]) == key:
					return _rock_of(b)
	return {}


## Which of its size's three looks a rock has: from its place alone.
func rock_look(foot: Vector2) -> int:
	return int(_rand(int(foot.x), int(foot.y), 146) * 3.0) % 3


func _draw_rock(ci: CanvasItem, b: Array) -> void:
	var r: Rect2 = b[1]
	var key := Vector2i(b[0])
	var box := maxi(0, A.ROCKS.find(r))
	var look := 3 if broken.has(key) else rock_look(b[0])   # 3: what is left of it
	var dst := Rect2((b[0] - Vector2(r.size.x * 0.5, r.size.y) * U).round(), r.size * U)
	ci.draw_texture_rect_region(ROCK_PICS, dst, Rect2(Vector2(look, box) * ROCK_CELL, r.size))
	if broken.has(key):
		return
	for c in cracks.get(key, []):   # they run in from the miner's side, longer each step
		var side: float = c[0]
		var at := Vector2(dst.get_center().x + side * dst.size.x * 0.36, dst.position.y + dst.size.y * 0.5).round()
		var step := Vector2(-side * dst.size.x * 0.13, dst.size.y * 0.1)
		for i in int(c[1]) * 2:
			var to := (at + Vector2(step.x, step.y * (1.0 if i % 2 == 0 else -0.6))).round()
			ci.draw_line(at, to, Color("2b2a28"), U)
			if i % 2 == 1:
				ci.draw_line(at, at + Vector2(0, dst.size.y * 0.16).round(), Color("2b2a28"), U)
			at = to


## Is `p` inside a boulder? (A survivor saved there before boulders blocked is moved out.)
func in_rock(p: Vector2) -> bool:
	var reach := Vector2(T.ROCK_REACH, T.ROCK_REACH)
	var c0 := _cell_of(p - reach)
	var c1 := _cell_of(p + reach)
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			if cell(Vector2i(x, y)).get("rocks", []).any(func(r): return _in_rock(p, r)):
				return true
	return false


func _is_bare(p: Vector2) -> bool:
	if map.hills != null and map.hills.keeps_off(p):
		return true
	for b in _bare:
		if p.distance_squared_to(b[0]) < b[1] * b[1]:
			return true
	return false


## Is something of a kind in `avoid` {kind: distance} too close?
func _crowds(d: Dictionary, p: Vector2, avoid: Dictionary) -> bool:
	for t in d.solids:
		if avoid.has(t[1]) and p.distance_to(t[0]) < avoid[t[1]]:
			return true
	return false


## A tree or palm in `solids`: [foot, kind, which big tree] or [foot, kind, palm sprite, gust phase].
func _add_solid(d: Dictionary, kind: String, p: Vector2, species := -1) -> void:
	var def: Dictionary = O.KINDS[kind]
	var h := Vector2i(p)
	if def.look == "tree":
		d.solids.append([p, kind, species if species >= 0 else _species("big", p)])
		return
	var r := _rand(h.x, h.y, 42)
	if species >= 0:   # an island that says which picture
		d.solids.append([p, kind, species, _rand(h.x, h.y, 44) * TAU])
		return
	var size := 0
	while size < def.sizes.size() - 1 and r >= def.sizes[size][0]:
		size += 1
	var sprites: Array = def.sizes[size][1]
	d.solids.append([p, kind, sprites[int(_rand(h.x, h.y, 43) * sprites.size())], _rand(h.x, h.y, 44) * TAU])


## Most palms the rules would grow are left out (T.PALM_THINNED); which ones stay is fixed by the spot.
func _stays(kind: String, p: Vector2) -> bool:
	return O.KINDS[kind].look != "palm" or _rand(int(p.x), int(p.y), 45) >= T.PALM_THINNED


## Any tree, into the list its kind belongs to.
func _add_tree(d: Dictionary, kind: String, p: Vector2, species := -1) -> void:
	if kind == "giant_tree":
		_add_solid(d, kind, p, species)
		return
	var size: String = TREE_SIZE[kind]
	var look := species if species >= 0 else _species(size, p)
	if size == "fallen":
		d.young.append([p.round(), kind, look, ground_at(p) != "sand"])   # beach wood is bleached bare
	else:
		d.young.append([p.round(), kind, look])


## Every tree the rules grow in `rect` and a little beyond: [pos, kind]. Bigger sizes go first and smaller ones keep
## away from them, and each size is worked out further out than the next needs, so the distances hold across squares.
func _tree_field(rect: Rect2, memo: Dictionary) -> Array:
	var out: Array = []
	for rule in rules.get("trees", []):
		var size: String = TREE_SIZE[rule.kind]
		var apart: Dictionary = T.TREE_APART[size]
		for p in _spread(rect.grow(rule.margin), rule, memo):
			p = p.round()
			if not _trunk_ok(p) or _is_bare(p) or (size == "fallen" and not _log_room(p, _species(size, p))):
				continue
			var here := apart
			if zones != null:
				if size == "big" and zones.depth(p) < T.FOREST_RIM:
					continue   # a forest's outer rim is small and medium trees only
				if zones.heart(p):
					here = {}
					for k in apart:
						here[k] = apart[k] * T.HEART_GAP
			if not _near_tree(out, p, here):
				out.append([p, rule.kind])
	return out


## Is a tree of `apart` {size: distance} closer than that to `p`?
func _near_tree(field: Array, p: Vector2, apart: Dictionary) -> bool:
	for e in field:
		var d: float = apart.get(TREE_SIZE[e[1]], 0.0)
		if d > 0.0 and p.distance_squared_to(e[0]) < d * d:
			return true
	return false


## Both ends of a log of this look on dry, open ground.
func _log_room(p: Vector2, look: int) -> bool:
	var rec: Dictionary = Trees.FALLEN[look]
	if not (map.natural_ground(p + rec.a * U) and map.natural_ground(p + rec.b * U)):
		return false
	var mine := _shape("log", p + rec.a * U, p + rec.b * U, rec.thick)
	for y in range(-1, 2):   # nor across a palm or tree the island puts by hand
		for x in range(-1, 2):
			for th in _placed.get(_cell_of(p) + Vector2i(x, y), []):
				if th.def.look in ["tree", "palm"] and conflict(mine, trunk_shape([th.pos, th.kind, maxi(th.get("species", 0), 0)])):
					return false
	return true


## Three fallen dry trees near every start point, so a new survivor always has wood that costs nothing.
func spawn_logs() -> Array:
	_logs_lock.lock()   # squares are built on several threads at once: only one may fill the list
	if _spawn_logs.is_empty():
		for spawn in map.spawns:
			var h := Vector2i(spawn)
			var made := 0
			for n in 600:
				if made >= T.SPAWN_LOGS:
					break
				var p: Vector2 = (spawn + Vector2.from_angle(TAU * _rand(h.x, n, 84)) * lerpf(T.SPAWN_LOG_RING[0], T.SPAWN_LOG_RING[1], _rand(h.y, n, 85))).round()
				var look := _species("fallen", p)
				if ground_at(p) != "" and trail_distance(p) >= TRAIL_CLEAR and not near_crossing(p, 130.0) and not _is_bare(p) \
						and _log_room(p, look) and not _spawn_logs.any(func(e): return p.distance_squared_to(e[0]) < 260.0 * 260.0) \
						and not _tree_field(Rect2(p, Vector2.ONE), {}).any(func(e): return p.distance_squared_to(e[0]) < 110.0 * 110.0) and _log_clear(p, look):
					_spawn_logs.append([p, look])
					made += 1
	_logs_lock.unlock()
	return _spawn_logs


## Would a log of this look lie across no trunk or palm?
func _log_clear(p: Vector2, look: int) -> bool:
	var mine := trunk_shape([p, "fallen_tree", look])
	# only the ground a trunk could reach it from, not whole squares: this runs while the island loads
	var near: Rect2 = mine.box.grow_individual(30.0, 20.0, 30.0, TRUNK_UP + 20.0)
	var memo := {}
	for e in _tree_field(near, memo):
		if TREE_SIZE[e[1]] != "fallen" and conflict(mine, trunk_shape([e[0], e[1], _species(TREE_SIZE[e[1]], e[0])])):
			return false
	for rule in rules.spread:
		for q in _spread(near, rule, memo):
			if _trunk_ok(q) and not _is_bare(q) and conflict(mine, trunk_shape([q, rule.kind, 0])):
				return false
	return true


## The leaves of the forest roof: those of the big tree of the place's family.
func _roof_look(p: Vector2, r: float) -> int:
	match family_of(p):
		"pale":
			return 2
		"pine":
			return 3
	return 0 if r < 0.53 else 1   # kapok or fig


## Extra leaves (no trunk) over forests, so the roof is closed.
func _fill_roof(d: Dictionary, rect: Rect2, rule: Dictionary) -> void:
	var grid: float = rule.grid
	var salt: int = rule.salt
	var memo := {}   # the covering test walks the same neighbours over and over
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var p := (Vector2(x, y) + Vector2(_rand(x, y, salt), _rand(x, y, salt + 1))) * grid
			if rect.has_point(p) and _crown_wanted(Vector2i(x, y), p, rule, memo) and _covered(p, rule, 2, memo):
				d.roof.append([p, rule.kind, _roof_look(p, _rand(x, y, salt + 2))])


## May a loose crown of this grid square be there at all?
func _crown_wanted(cell: Vector2i, p: Vector2, rule: Dictionary, memo: Dictionary) -> bool:
	if memo.has(cell):
		return memo[cell]
	var wanted: bool = ground_at(p) == rule.ground and not near_crossing(p, 90.0) and not _is_bare(p)
	if wanted and zones != null and (zones.burnt(p) or family_of(p) == "pine" or zones.age(p) in ["clearing", "young"] or zones.depth(p) < T.FOREST_RIM):
		wanted = false
	if wanted:
		wanted = not _keep_clear.any(func(k): return p.distance_squared_to(k[0]) < pow(k[1] + 40.0, 2))
	memo[cell] = wanted
	return wanted


## Is the lower edge of a loose crown at `p` hidden by crowns in front of it? If not it would hang in the air
## with no tree under it, so it is left out. Trunked trees count, and other loose crowns that are covered too.
func _covered(p: Vector2, rule: Dictionary, deep: int, memo: Dictionary) -> bool:
	var key := Vector3i(int(p.x), int(p.y), deep)
	if memo.has(key):
		return memo[key]
	var half: float = Trees.TREES.big[0].crowns[0][0].size.x * U * 0.45
	var hidden := 0
	for side in [-0.5, 0.0, 0.5]:
		var at: Vector2 = p + ROOF_UP + Vector2(side * half, half * 0.62)
		if _hides(at, p, rule, deep, memo):
			hidden += 1
			if hidden == 2:
				break
	memo[key] = hidden >= 2
	return hidden >= 2


func _hides(at: Vector2, above: Vector2, rule: Dictionary, deep: int, memo: Dictionary) -> bool:
	var half: float = Trees.TREES.big[0].crowns[0][0].size.x * U * 0.45
	var c := _cell_of(at)
	for j in range(0, 2):   # trunked big trees stand below their crowns
		for t in _standing(c + Vector2i(0, j)).solids:
			if t[0].y > above.y - 20.0 and O.KINDS[t[1]].look == "tree" and at.distance_squared_to(t[0] + BIG_UP) < half * half:
				return true
	var grid: float = rule.grid
	var salt: int = rule.salt
	var from := ((at - ROOF_UP) / grid).floor()
	for y in range(int(from.y) - 1, int(from.y) + 2):
		for x in range(int(from.x) - 1, int(from.x) + 2):
			var q := (Vector2(x, y) + Vector2(_rand(x, y, salt), _rand(x, y, salt + 1))) * grid
			if q.y <= above.y + 20.0 or at.distance_squared_to(q + ROOF_UP) >= half * half:
				continue
			if _crown_wanted(Vector2i(x, y), q, rule, memo) and (deep == 0 or _covered(q, rule, deep - 1, memo)):
				return true
	return false


func _add_feature(d: Dictionary, field: Array, f: Array) -> void:
	var p: Vector2 = f[1]
	var n: int = f[2]
	var g := ground_at(p)
	if g == "":
		return
	var fr: Dictionary = rules.features
	for i in 7:     # a small patch of bushes, rocks and tufts round the spot
		var q := p + Vector2(_rand(n, i, 91) - 0.5, _rand(n, i, 92) - 0.5) * Vector2(150, 100)
		if trail_distance(q) < 75.0 or near_crossing(q, 40.0) or not map.natural_ground(q) or _is_bare(q):
			continue
		var kind: String = fr.rocky if (f[0] == 1 or (g == "sand" and i % 2 == 0)) else (fr.front if i < 4 else fr.back)
		var list: Array = O.KINDS[kind].sprites
		d.bits.append([q, list[int(_rand(n, i, 93) * list.size())], kind])
	if f[0] >= 2 and _trunk_ok(p) and not _is_bare(p):    # and a tree to see from further off
		if g == "sand" or f[0] == 3:
			if not _near_tree(field, p, {"big": 96.0, "medium": 96.0, "small": 70.0}):
				if _stays(fr.beach_tree, p):
					_add_solid(d, fr.beach_tree, p)
		elif not _near_tree(field, p, T.TREE_APART[TREE_SIZE[fr.tree]]):
			_add_tree(d, fr.tree, p)


## The small things that never block: bushes, rocks, grass tufts. Uneven on purpose.
func _scatter(d: Dictionary, rect: Rect2) -> void:
	var rule: Dictionary = rules.scatter
	var grid: float = rule.grid
	var salt: int = rule.salt
	var most := 0.0
	for g in _scatter_most:
		most = maxf(most, _scatter_most[g])
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var p := (Vector2(x, y) + Vector2(_rand(x, y, salt), _rand(x, y, salt + 1))) * grid
			if not rect.has_point(p):
				continue
			var roll := _rand(x, y, salt + 2)
			if roll >= most:
				continue
			var g := ground_at(p)
			if not rule.ground.has(g) or roll >= _scatter_most[g] or trail_distance(p) < 70.0 or near_crossing(p, 40.0) or _is_bare(p):
				continue
			if g != "ridge" and not map.natural_ground(p):
				continue
			var area := ""
			if zones != null:
				if zones.burnt(p):
					continue   # nothing grows on the burnt ground
				area = zones.area(p)
			var here: Dictionary = rule.ground[g]
			for m in _pick(here.mix, here.noise, p * here.zoom, []):
				if roll < m[1]:
					if area == "White Sands" and m[0] != "rock":
						break
					var list: Array = O.KINDS[m[0]].sprites
					d.bits.append([p, list[int(_rand(x, y, salt + 3) * list.size())], m[0]])
					break


## Scenery the island puts in a chosen place.
func _add_placed(d: Dictionary, th: Dictionary) -> void:
	var p: Vector2 = th.pos
	var h := Vector2i(p)
	var def: Dictionary = th.def
	match def.look:
		"tree", "palm":
			_add_solid(d, th.kind, p, th.get("species", -1))
		"young", "fallen":
			_add_tree(d, th.kind, p, th.get("species", -1))
		"roof":
			d.roof.append([p, th.kind, 0 if _rand(h.x, h.y, 141) < 0.53 else 1])
		"flat":
			d.bits.append([p, def.sprites[int(_rand(h.x, h.y, 40) * def.sprites.size())], th.kind, true])   # true: placed by hand, always drawn


## Where a snapped pine's picture goes: its ground line is 3 pixels above the bottom.
static func snapped_rect(foot: Vector2, which: int) -> Rect2:
	var size: Vector2 = SNAPPED[which].get_size()
	return Rect2((foot - Vector2(floorf(size.x * 0.5), size.y - 3.0) * U).round(), size * U)


## The standing small and medium trees within `radius` of `p`: their young records.
func young_near(p: Vector2, radius: float) -> Array:
	var out: Array = []
	var c0 := _cell_of(p - Vector2(radius, radius))
	var c1 := _cell_of(p + Vector2(radius, radius))
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			for t in cell(Vector2i(x, y)).young:
				if not t[1] in ["fallen_tree", "snapped_tree"] and p.distance_squared_to(t[0]) < radius * radius and not _off(Vector2i(t[0])):
					out.append(t)
	return out


## Felled, or kept away.
func _off(key: Vector2i) -> bool:
	return cut.has(key) or gone.has(key)


## The circles a tree record blocks with: [[middle, radius]]. A fallen log has a row of them, end to end.
func circles(t: Array, grown := true) -> Array:
	if t[1] == "fallen_tree":
		var rec: Dictionary = Trees.FALLEN[t[2]]
		var r: float = rec.thick
		var steps := ceili(rec.a.distance_to(rec.b) * U / (r * 0.7))
		steps += steps % 2   # an odd count of circles, so the middle one is the middle of the log
		var row: Array = []
		for i in steps + 1:
			row.append([t[0] + rec.a.lerp(rec.b, float(i) / steps) * U, r])
		return row
	return [[t[0], block_of(t) if grown else float(O.KINDS[t[1]].block)]]


## The radius a standing tree or palm blocks with.
func block_of(t: Array) -> float:
	var r := float(O.KINDS[t[1]].block)
	return r if is_palm(t) else r * tree_scale(t[0])


## Is a standing trunk or a log within `room` of `p`?
func near_trunk(p: Vector2, room: float) -> bool:
	return not trees_near(p, room + BLOCK_REACH).filter(func(tree):
		return not tree.size.ends_with("_palm") and tree.circles.any(func(c): return p.distance_to(c[0]) < c[1] + room)).is_empty()


# --- material spots: [pos, item, rank]. Which are picked is the world's business. ---

func _materials(d: Dictionary, rect: Rect2, rule_list: Array, extra := false) -> void:
	if not extra:
		for s in _mat_spots:   # spots an island puts by hand (islands/*.gd): rank 0, so they are never left empty
			if rect.has_point(s[1]):
				d.mats.append([s[1], s[0], 0.0])
	for rule in rule_list:
		if rule.get("at", "") == "rock":
			for b in d.bits:
				if b[2] == "rock" and _rand(int(b[0].x), int(b[0].y), rule.salt) < rule.chance * _mat_share(b[0], rule.item):
					var had: int = d.mats.size()
					_add_spot(d, rule, b[0] + Vector2(0, -6))
					if d.mats.size() > had:
						d.mats[-1].append(Vector2i(b[0]))   # it grows on that rock: gone while the rock is
		elif rule.has("at"):
			for t in d.solids + d.young:
				var at_it: bool = t[1] in ["giant_tree", "medium_tree"] if rule.at == "tree" else O.KINDS[t[1]].look == rule.at
				if not at_it:
					continue
				var h := Vector2i(t[0])
				if _rand(h.x, h.y, rule.salt) >= rule.chance * _mat_share(t[0], rule.item):
					continue
				var far: float = lerpf(rule.ring[0], rule.ring[1], _rand(h.x, h.y, rule.salt + 100))
				if rule.at == "tree":   # further out from a fatter trunk, nearer a thin one
					far += O.KINDS[t[1]].block - 22.0
				# to the front of the trunk, where it can be seen and reached
				var at: Vector2 = t[0] + Vector2.from_angle(PI * (0.08 + 0.84 * _rand(h.x, h.y, rule.salt + 200))) * far
				var before: int = d.mats.size()
				_add_spot(d, rule, at)
				if (rule.at == "palm" or (rule.at == "tree" and rule.item in ["vine", "moss"])) and d.mats.size() > before:
					d.mats[-1].append(h)    # it hangs on that tree: gone while the tree is
		else:
			var grid: float = rule.grid
			var salt: int = rule.salt
			for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
				for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
					if _rand(x, y, salt + 2) >= rule.chance * (_mat_share((Vector2(x, y) + Vector2(0.5, 0.5)) * grid, rule.item) if zones != null else 1.0) \
							or (rule.has("areas") and (zones == null or not zones.area((Vector2(x, y) + Vector2(0.5, 0.5)) * grid) in rule.areas)):
						continue
					var p := (Vector2(x, y) + Vector2(_rand(x, y, salt), _rand(x, y, salt + 1))) * grid
					if rect.has_point(p):
						_add_spot(d, rule, p)


## Flint on the beach nearest every spawn: rank 0, so there is always something on these spots.
func _spawn_flint_in(d: Dictionary, rect: Rect2) -> void:
	for p in spawn_flint():
		if rect.has_point(p) and not _taken(d, p):
			d.mats.append([p, "flint", 0.0])


func spawn_flint() -> Array:
	_flint_lock.lock()   # squares are built on several threads at once: only one may fill the list
	if _flint_spots.is_empty():
		for spawn in map.spawns:
			var beach := _beach_near(spawn)
			if beach == Vector2.INF:
				continue
			var made := 0
			var h := Vector2i(spawn)
			for n in 200:
				if made >= T.SPAWN_FLINT:
					break
				var p: Vector2 = (beach + Vector2.from_angle(TAU * _rand(h.x, n, 82)) * T.SPAWN_FLINT_SPREAD * sqrt(_rand(h.y, n, 83))).round()
				if _flint_can_lie(p) and not _flint_spots.any(func(q): return p.distance_squared_to(q) < 60.0 * 60.0):
					_flint_spots.append(p)
					made += 1
	_flint_lock.unlock()
	return _flint_spots


## The closest bit of sand to `from`, or INF where there is none within reach.
func _beach_near(from: Vector2) -> Vector2:
	for r in range(200, 3000, 40):
		for i in 48:
			var p := from + Vector2.from_angle(TAU * i / 48.0) * r
			if _flint_can_lie(p):
				return p
	return Vector2.INF


func _flint_can_lie(p: Vector2) -> bool:
	if ground_at(p) != "sand" or not map.wild_ground(p) or near_crossing(p, 40.0) or _is_bare(p):
		return false
	return not _use_at.any(func(at): return p.distance_squared_to(at) < T.MAT_CLEAR * T.MAT_CLEAR)


## Is there a trunk, a log or another material at `p`?
func _taken(d: Dictionary, p: Vector2) -> bool:
	return _in_tree(d, p, 12.0) or d.mats.any(func(m): return p.distance_squared_to(m[0]) < 24.0 * 24.0)


func _in_tree(d: Dictionary, p: Vector2, more: float) -> bool:
	for t in d.solids + d.young:
		for c in circles(t, false):   # where things grow never depends on a tree's size
			if p.distance_squared_to(c[0]) < (c[1] + more) * (c[1] + more):
				return true
	return false


func _add_spot(d: Dictionary, rule: Dictionary, p: Vector2) -> void:
	p = p.round()
	if rule.has("ground") and not ground_at(p) in rule.ground:
		return
	if rule.has("near") and not _near(p, rule.near, rule.within):
		return
	if near_crossing(p, 40.0) or _is_bare(p) or not map.wild_ground(p):
		return
	if zones != null and rule.item in PLANT_ITEMS and zones.burnt(p):
		return
	for at in _use_at:
		if p.distance_squared_to(at) < T.MAT_CLEAR * T.MAT_CLEAR:
			return
	if _in_tree(d, p, 3.0):
		return
	for m in d.mats:
		if p.distance_squared_to(m[0]) < 24.0 * 24.0:
			return
	var h := Vector2i(p)
	var item: String = rule.item
	if item == "stone" and ground_at(p) == "sand" and _rand(h.x, h.y, 81) < T.FLINT_SHARE:
		item = "flint"   # found among the beach stones
	d.mats.append([p, item, _rand(h.x, h.y, 80)])


func _mat_share(p: Vector2, item: String) -> float:
	return zones.material(p, item) if zones != null else 1.0


## Is there `what` within `r` of `p`?
func _near(p: Vector2, what: String, r: float) -> bool:
	if what == "inland":
		for i in 8:
			if ground_at(p + Vector2.from_angle(TAU * i / 8.0) * r) in ["grass", "forest"]:
				return true
		return false
	var set_of: Array = _water if what == "water" else (_volcano if what == "volcano" else _mountains)
	for e in set_of:
		if not e.rect.grow(r).has_point(p):
			continue
		var poly: PackedVector2Array = e.poly
		for i in poly.size():
			if Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()]).distance_squared_to(p) < r * r:
				return true
	return false


## Square `k` as plain lines, to compare two builds of an island object by object.
func describe(k: Vector2i) -> PackedStringArray:
	var out := PackedStringArray()
	var d := cell(k)
	for t in d.solids:
		var def: Dictionary = O.KINDS[t[1]]
		if def.look == "tree":
			out.append("tree %s %d" % [t[0], t[2]])
		else:
			out.append("palm %s %d %.4f" % [t[0], PalmArt.picture(t[2], t[0]), t[3]])
	for t in d.roof:
		out.append("roof %s %d" % [t[0], t[2]])
	for t in d.bits:
		out.append("bit %s %s" % [t[0], t[1]])
	for t in d.young:
		out.append("young %s %s %d" % [t[0], t[1], t[2]])
	return out


# --- trees that can be cut ---------------------------------------------------

## A palm record: [foot, kind, picture, gust phase]. Pictures 0..5 go young, young, middle, middle, big, big.
func is_palm(t: Array) -> bool:
	return O.KINDS[t[1]].look == "palm"


## Its line in T.TREE_SIZES, "" for what can't be cut.
func size_of(t: Array) -> String:
	if is_palm(t):
		return "thick_palm" if t[2] >= 4 else "thin_palm"
	return TREE_SIZE.get(t[1], "")


## Coconuts a full palm holds: fixed by where it stands, so every screen knows it.
func coconut_cap(t: Array) -> int:
	var h := Vector2i(t[0])
	var row: Array = T.PALM_COCONUTS[t[2] >> 1]
	if _rand(h.x, h.y, 150) >= row[0]:
		return 0
	return row[1] + mini(int(_rand(h.x, h.y, 151) * (row[2] - row[1] + 1)), row[2] - row[1])


## The standing palms within `radius` of `p`, as trees_near gives them.
func palms_near(p: Vector2, radius: float) -> Array:
	return trees_near(p, radius).filter(func(tree): return tree.size.ends_with("_palm"))


## Is `p` within `reach` of a middle-sized or big palm that stands?
func under_palm(p: Vector2, reach: float) -> bool:
	return palms_near(p, reach).any(func(tree): return tree.look >= 2)


## The standing trees within `radius` of `p`, fallen ones too: {pos, key, size, look, block, circles}.
func trees_near(p: Vector2, radius: float) -> Array:
	var out: Array = []
	var c0 := _cell_of(p - Vector2(radius, radius))
	var c1 := _cell_of(p + Vector2(radius, radius))
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			var d := cell(Vector2i(x, y))
			for list in [d.solids, d.young]:
				for t in list:
					if p.distance_squared_to(t[0]) < radius * radius and size_of(t) != "" and not _off(Vector2i(t[0])):
						out.append({"pos": t[0], "key": Vector2i(t[0]), "size": size_of(t), "look": t[2],
							"block": block_of(t), "circles": circles(t)})
	return out


## The record of the tree (standing or not) with its foot at `key`, [] if there is none.
func tree_at(key: Vector2i) -> Array:
	var d := cell(_cell_of(Vector2(key)))
	for list in [d.solids, d.young]:
		for t in list:
			if Vector2i(t[0]) == key and size_of(t) != "":
				return t
	return []


## The middle of the hole a felled big tree leaves in the leaf roof.
func hole_of(key: Vector2i) -> Vector2:
	return Vector2(key) + BIG_UP * tree_scale(Vector2(key))


func in_hole(p: Vector2) -> bool:
	for key in big:
		if p.distance_squared_to(hole_of(key)) < T.ROOF_HOLE * T.ROOF_HOLE:
			return true
	return false


## The holes that show inside `view` (at most `most`, the shader's limit).
func holes_in(view: Rect2, most := 48) -> PackedVector2Array:
	var out := PackedVector2Array()
	var wide := view.grow(T.ROOF_HOLE)
	for key in big:
		var at := hole_of(key)
		if wide.has_point(at) and out.size() < most:
			out.append(at)
	return out


# --- what the game asks -----------------------------------------------------

## Is there a trunk, a log (or a big tree's stump) here? One that `from` is already inside doesn't count.
func blocked(p: Vector2, from := Vector2.INF) -> bool:
	if not solid:
		return false
	var c0 := _cell_of(p - Vector2(BLOCK_REACH, BLOCK_REACH))
	var c1 := _cell_of(p + Vector2(BLOCK_REACH, BLOCK_REACH))
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			var d := cell(Vector2i(x, y))
			for t in d.solids:
				var block: float = O.KINDS[t[1]].block * (tree_scale(t[0]) if O.KINDS[t[1]].look == "tree" else 1.0)
				if p.distance_squared_to(t[0]) < block * block and not from.distance_squared_to(t[0]) < block * block \
						and not gone.has(Vector2i(t[0])) and not (cut.has(Vector2i(t[0])) and is_palm(t)):
					return true
			for t in d.young:
				if absf(p.x - t[0].x) > BLOCK_REACH or absf(p.y - t[0].y) > BLOCK_REACH or _off(Vector2i(t[0])):
					continue
				var parts := circles(t)
				var hit := func(q: Vector2) -> bool: return parts.any(func(c): return q.distance_squared_to(c[0]) < c[1] * c[1])
				if hit.call(p) and not hit.call(from):   # already in it (an old save): walk out freely
					return true
			for rock in d.get("rocks", []):
				if absf(p.x - rock[0].x) < rock[1] and _in_rock(p, rock) and not _in_rock(from, rock):
					return true
	return false


func _cells_in(view: Rect2) -> Array:
	var out: Array = []
	var c0 := _cell_of(view.position)
	var c1 := _cell_of(view.end)
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			out.append(cell(Vector2i(x, y)))
	return out


## Shade under the leaves, then bushes, rocks and tufts: everything flat on the ground.
func draw_ground(ci: CanvasItem, view: Rect2) -> void:
	var near := _cells_in(view)
	var wide := view.grow(160.0)
	var shade := Color(0, 0, 0, SHADE)
	scenery.draw(ci, near)
	if burnt_art != null:
		burnt_art.draw_ground(ci, view)
	for d in near:   # a flat leafy shadow at the foot of the smaller trees
		for t in d.young:
			if wide.has_point(t[0]) and not _off(Vector2i(t[0])):
				_draw_small_shade(ci, t)
	for d in near:
		for list in [d.solids, d.roof]:
			for t in list:
				var look: String = O.KINDS[t[1]].look
				if wide.has_point(t[0]) and look in ["tree", "roof"] and not _off(Vector2i(t[0])) \
						and not in_hole(t[0] + (BIG_UP * tree_scale(t[0]) if look == "tree" else ROOF_UP)) and not (look == "tree" and is_burnt(t[0])):
					var r: Rect2 = Trees.TREES.big[t[2]].crowns[_crown_of(t[0])][0]
					var s := tree_scale(t[0]) if look == "tree" else 1.0
					ci.draw_texture_rect_region(Trees.ATLAS, Rect2(t[0] + (Vector2(14, -22) - r.size * U * 0.5) * s, r.size * U * s), r, shade)
	for key in big:    # sunlight reaches the ground through the hole in the roof
		var at := Vector2(key)
		if wide.has_point(at):
			var s: Rect2 = Trees.SUN
			ci.draw_texture_rect_region(Trees.ATLAS, Rect2((at + Vector2(0, -18) - s.size * U * 0.5).round(), s.size * U), s)
	for d in near:
		for b in d.bits:
			if wide.has_point(b[0]) and b[2] == "rock":
				_draw_rock(ci, b)
			elif wide.has_point(b[0]) and b.size() > 3:
				var r: Rect2 = b[1]
				ci.draw_texture_rect_region(A.ATLAS, Rect2((b[0] - Vector2(r.size.x * 0.5, r.size.y) * U).round(), r.size * U), r)


func is_burnt(p: Vector2) -> bool:
	return zones != null and zones.burnt(p)


## The shade at the foot of a small or medium tree: [middle, width, height], [] for what casts none.
func _small_shade(t: Array) -> Array:
	if t[1] in ["fallen_tree", "snapped_tree"] or is_burnt(t[0]):
		return []
	var w: float = Trees.TREES[TREE_SIZE[t[1]]][t[2]].crowns[_crown_of(t[0])][0].size.x * U * tree_scale(t[0])
	return [t[0] + Vector2(w * 0.09, 0.0), w, roundf(w * 0.56)]


func _draw_small_shade(ci: CanvasItem, t: Array) -> void:
	var s := _small_shade(t)
	if not s.is_empty():
		var half := Vector2(s[1], s[2]) * 0.5
		ci.draw_texture_rect(shade_picture(), Rect2((s[0] - half).round(), half * 2.0), false, Color(0, 0, 0, SHADE))


## A ragged ellipse, the same shape _leafy tells _light_at about.
static func shade_picture() -> Texture2D:
	if _shade == null:
		var img := Image.create(48, 28, false, Image.FORMAT_RGBA8)
		for y in 28:
			for x in 48:
				if _leafy(Vector2((x + 0.5) / 24.0 - 1.0, (y + 0.5) / 14.0 - 1.0)):
					img.set_pixel(x, y, Color.WHITE)
		_shade = ImageTexture.create_from_image(img)
	return _shade


static func _leafy(v: Vector2) -> bool:
	var a := v.angle()
	return v.length() < 0.88 + 0.06 * sin(5.0 * a) + 0.05 * sin(9.0 * a + 1.0)


## The material spots inside `rect`: [pos, item, rank].
func mats_in(rect: Rect2) -> Array:
	var out: Array = []
	for d in _cells_in(rect.grow(MAT_STRAY)):
		for m in d.mats:
			if rect.has_point(m[0]) and not (m.size() > 3 and (_off(m[3]) or broken.has(m[3]))):
				out.append(m)
	return out


## Trunks, whole trees, logs and palms, to be sorted with the survivors: adds [y, what, record].
func gather(view: Rect2, things: Array) -> void:
	for d in _cells_in(view):
		for t in d.solids:
			if view.has_point(t[0]) and not gone.has(Vector2i(t[0])):
				things.append([t[0].y, "trunk" if O.KINDS[t[1]].look == "tree" else "decor_palm", t])
		for t in d.young:
			if view.has_point(t[0]) and not gone.has(Vector2i(t[0])):
				things.append([t[0].y, "young", t])
		for b in d.get("bushes", []):
			if view.has_point(b[0]):
				things.append([b[0].y + 12.0, "berry_bush", b])


## The colour of the ground under the grass at a tree's foot, with the patches on it and the leaves' shade.
func grass_tint(t: Array, half: float) -> Color:
	var key := Vector2i(t[0])
	if _tints_at != Vector2i(cut.size(), gone.size()):   # a crown went, so its shade did
		_tints_at = Vector2i(cut.size(), gone.size())
		_grass_tints.clear()
	if not _grass_tints.has(key):
		var sum := Color(0, 0, 0, 0)
		for x in [-half, 0.0, half]:
			var p: Vector2 = t[0] + Vector2(x * U * tree_scale(t[0]), 4.0)
			var c: Color = scenery.colour_at(cell(_cell_of(p)), p, map.ground_colour(p))
			sum += c.darkened(1.0 - _light_at(p))
		_grass_tints[key] = TreeGrass.tint(sum / 3.0)
	return _grass_tints[key]


## How much light the crowns over `p` leave: each one's shade on the ground, as draw_ground lays it.
func _light_at(p: Vector2) -> float:
	var light := 1.0
	for d in _cells_in(Rect2(p, Vector2.ZERO).grow(200.0)):
		for t in d.young:
			var s := _small_shade(t)
			if not s.is_empty() and not _off(Vector2i(t[0])) and _leafy((p - s[0]) / (Vector2(s[1], s[2]) * 0.5)):
				light *= 1.0 - SHADE
		for list in [d.solids, d.roof]:
			for t in list:
				var look: String = O.KINDS[t[1]].look
				var s := tree_scale(t[0]) if look == "tree" else 1.0
				if not look in ["tree", "roof"] or _off(Vector2i(t[0])) or (look == "tree" and is_burnt(t[0])) or in_hole(t[0] + (BIG_UP * s if look == "tree" else ROOF_UP)):
					continue
				var r: Rect2 = Trees.TREES.big[t[2]].crowns[_crown_of(t[0])][0]
				var corner: Vector2 = t[0] + (Vector2(14, -22) - r.size * U * 0.5) * s
				var at: Vector2 = ((p - corner) / (U * s)).floor()
				if Rect2(Vector2.ZERO, r.size).has_point(at):
					light *= 1.0 - SHADE * TreeGrass.pixels.get_pixelv(Vector2i(r.position + at)).a
	return light


## A trunk or stump picture with its grass in the ground's colour.
func _draw_foot(ci: CanvasItem, dst: Rect2, r: Rect2, ground: Color, tint: Color) -> void:
	ci.draw_texture_rect_region(TreeGrass.bare, dst, r, tint)
	ci.draw_texture_rect_region(TreeGrass.blades, dst, r, ground * tint)


## A big tree's trunk or stump. see_through: you're standing behind it, so draw it faint.
func draw_trunk(ci: CanvasItem, t: Array, me: Vector2) -> void:
	var key := Vector2i(t[0])
	var state: Dictionary = now.get(key, {})
	if is_burnt(t[0]):
		burnt_art.draw_tree(ci, t[0], "big", cut.has(key) or state.get("gone", false), me)
		return
	var down: bool = cut.has(key) or state.get("gone", false)   # falling: fall_view.gd draws what broke off
	var tree: Dictionary = Trees.TREES.big[t[2]]
	var r: Rect2 = tree.stump if down else tree.trunk
	var s := tree_scale(t[0])
	var dst := Rect2((t[0] - tree.foot * U * s).round(), r.size * U * s)
	var behind: bool = not down and me.y < t[0].y and dst.grow_individual(-48.0 * s, 0.0, -48.0 * s, 0.0).has_point(me + Vector2(0, -16))
	var tint := Color(1, 1, 1, 0.45 if behind else 1.0)
	_draw_foot(ci, dst, r, grass_tint(t, tree.half), tint)
	if not down:
		_draw_vines(ci, key, "big", t[2], dst, tint, s)
	_draw_cuts(ci, tree, dst, state, tint)


## The vines on a standing trunk: over the bark, under the cuts.
func _draw_vines(ci: CanvasItem, key: Vector2i, size: String, kind: int, dst: Rect2, tint: Color, s: float) -> void:
	var grown: Array = Vines.spots(self, key)
	if grown.is_empty():
		return
	var frame: int = vine_frame.call(key, grown) if vine_frame.is_valid() else 0
	if frame >= 0:
		Vines.draw(ci, Vines.picture(self, key, size, kind), dst, frame, tint, s)


func _draw_cuts(ci: CanvasItem, tree: Dictionary, dst: Rect2, state: Dictionary, tint: Color) -> void:
	for c in state.get("cuts", []):    # [side, depth 1..3]: the cut pictures face right
		var flip: bool = c[0] < 0.0
		var cr: Rect2 = tree.cuts[c[1] - 1]
		ci.draw_texture_rect_region(Trees.ATLAS, Rect2(dst.position, Vector2(-dst.size.x if flip else dst.size.x, dst.size.y)), cr, tint)


## A small or medium tree or its stump, or a fallen dry tree. Faint while you stand behind a standing one.
func draw_young(ci: CanvasItem, t: Array, me: Vector2) -> void:
	var key := Vector2i(t[0])
	var state: Dictionary = now.get(key, {})
	var down: bool = cut.has(key) or state.get("gone", false)
	if t[1] == "fallen_tree":
		if not down:
			var rec: Dictionary = Trees.FALLEN[t[2]]
			var r: Rect2 = (rec.moss if t[3] else rec.dry)[state.get("stage", 0)]
			var jolt := Vector2(state.get("shake", 0) * 2 - 3 if state.has("shake") else 0, 0)
			if is_burnt(t[0]):
				burnt_art.draw_log(ci, t[0])
			else:   # its shadow lies beside it
				ci.draw_texture_rect_region(Trees.ATLAS, Rect2((t[0] - rec.foot * U + Vector2(4, 6)).round(), r.size * U), r, Color(0, 0, 0, SHADE))
				ci.draw_texture_rect_region(Trees.ATLAS, Rect2((t[0] - rec.foot * U + jolt).round(), r.size * U), r)
		return
	if is_burnt(t[0]):
		burnt_art.draw_tree(ci, t[0], TREE_SIZE[t[1]], down, me)
		return
	if t[1] == "snapped_tree" and not down:
		var jolt := Vector2(state.get("shake", 0) * 2 - 3 if state.has("shake") else 0, 0)
		var pic := snapped_rect(t[0] + jolt, t[2])
		var hides: bool = me.y < t[0].y and pic.grow_individual(-pic.size.x * 0.25, 0.0, -pic.size.x * 0.25, 0.0).has_point(me + Vector2(0, -16))
		ci.draw_texture_rect(SNAPPED[t[2]], pic, false, Color(1, 1, 1, 0.45 if hides else 1.0))
		return
	var tree: Dictionary = Trees.TREES[TREE_SIZE[t[1]]][t[2]]
	if t[1] == "snapped_tree":   # what is left: a young pine's stump
		tree = Trees.TREES.small[3]
	var r: Rect2 = tree.stump if down else tree.trunk
	var s := tree_scale(t[0])
	var dst := Rect2((t[0] - tree.foot * U * s).round(), r.size * U * s)
	var ground := grass_tint(t, tree.half)
	if down:
		_draw_foot(ci, dst, r, ground, Color.WHITE)
		return
	var crown: Rect2 = tree.crowns[_crown_of(t[0])][state.get("shake", 0)]
	var at := Rect2((t[0] + (Vector2(0, -tree.up * U) - crown.size * U * 0.5) * s).round(), crown.size * U * s)
	var behind: bool = me.y < t[0].y and (at.grow(-12.0).has_point(me + Vector2(0, -16)) or dst.grow_individual(-dst.size.x * 0.3, 0.0, -dst.size.x * 0.3, 0.0).has_point(me + Vector2(0, -16)))
	var tint := Color(1, 1, 1, 0.45 if behind else 1.0)
	_draw_foot(ci, dst, r, ground, tint)
	_draw_vines(ci, key, TREE_SIZE[t[1]], t[2], dst, tint, s)
	_draw_cuts(ci, tree, dst, state, tint)
	ci.draw_texture_rect_region(Trees.ATLAS, at, crown, tint)


## `kind` picks the palm's look; `phase` sets when its gust comes. Mostly at rest. `spot` is where it grows, when
## that is not `p`: it picks which of the look's pictures it wears.
func draw_palm(ci: CanvasItem, p: Vector2, kind: int, phase: float, clock: float, me := Vector2.INF, tint := Color.WHITE, jolt := 0.0, spot := Vector2.INF) -> void:
	var art: Dictionary = PalmArt.PALMS[PalmArt.picture(kind, p if spot == Vector2.INF else spot)]
	var r: Rect2 = art.frame
	r.position.x += r.size.x * palm_frame(phase, clock)
	var dst := Rect2(p - art.foot * U + Vector2(jolt, 0), r.size * U)
	var behind := me.y < p.y and dst.grow(-r.size.x * 0.4).has_point(me + Vector2(0, -16))
	ci.draw_texture_rect_region(PalmArt.ATLAS, dst, r, Color(tint, tint.a * (0.5 if behind else 1.0)))


## The wind frame of a palm at `clock`. Mostly at rest.
static func palm_frame(phase: float, clock: float) -> int:
	var gust := sin(clock * 0.5 + phase) + 0.35 * sin(clock * 2.6 + phase * 3.0)
	return clampi(2 + roundi(maxf(0.0, gust - 0.7) * 3.0), 0, A.FRAMES - 1)


## A palm that grows here: standing with its cuts, or its stump.
func draw_wild_palm(ci: CanvasItem, t: Array, clock: float, me := Vector2.INF) -> void:
	var key := Vector2i(t[0])
	var state: Dictionary = now.get(key, {})
	var art: Dictionary = PalmArt.PALMS[PalmArt.picture(t[2], t[0])]
	var dst := Rect2(t[0] - art.foot * U, (art.frame as Rect2).size * U)
	if cut.has(key) or state.get("gone", false):
		ci.draw_texture_rect_region(PalmArt.ATLAS, dst, art.stump)
		return
	var jolt := 0.0 if not state.has("shake") else (U if state.shake == 1 else -U)
	draw_palm(ci, t[0], t[2], t[3], clock, me, Color.WHITE, jolt)
	dst.position.x += jolt
	for c in state.get("cuts", []):
		ci.draw_texture_rect_region(PalmArt.ATLAS, dst, (art.cuts_left if c[0] < 0.0 else art.cuts)[c[1] - 1])


## The leaf roof (drawn on its own node above everyone, with the see-through shader).
func draw_canopy(ci: CanvasItem, view: Rect2) -> void:
	var list: Array = []
	for d in _cells_in(view):
		for t in d.solids:
			if view.has_point(t[0]) and O.KINDS[t[1]].look == "tree":
				var key := Vector2i(t[0])
				var state: Dictionary = now.get(key, {})
				if _off(key) or state.get("gone", false) or is_burnt(t[0]):
					continue
				var tree: Dictionary = Trees.TREES.big[t[2]]
				var shift := Vector2(state.get("lean", 0.0) * LEAN_SHIFT, 0.0)
				var s := tree_scale(t[0])
				list.append([t[0].y + 0.5, t[0] + Vector2(0, -tree.up * U * s) + shift, tree.crowns[_crown_of(t[0])][state.get("shake", 0)], s])
		for t in d.roof:
			if view.has_point(t[0]):
				list.append([t[0].y, t[0] + ROOF_UP, Trees.TREES.big[t[2]].crowns[_crown_of(t[0])][0], 1.0])
	list.sort_custom(func(a, b): return a[0] < b[0])
	for e in list:
		var r: Rect2 = e[2]
		ci.draw_texture_rect_region(Trees.ATLAS, Rect2((e[1] - r.size * U * e[3] * 0.5).round(), r.size * U * e[3]), r)


## True when this spot is under the leaves.
func under_canopy(p: Vector2) -> bool:
	if in_hole(p):
		return false
	var c0 := _cell_of(p + Vector2(-CROWN_REACH * T.OLD_FOREST_TREE_SIZE, 0))
	var c1 := _cell_of(p + Vector2(CROWN_REACH, 390) * T.OLD_FOREST_TREE_SIZE)
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			var d := cell(Vector2i(x, y))
			if _under(d.solids, p) or _under(d.roof, p):
				return true
	return false


## Asked for every person and loose thing in every frame, and nearly every trunk is nowhere near: that is checked first.
func _under(list: Array, p: Vector2) -> bool:
	for t in list:
		var from: Vector2 = p - t[0]
		if absf(from.x) >= CROWN_REACH * T.OLD_FOREST_TREE_SIZE or from.y > CROWN_REACH * T.OLD_FOREST_TREE_SIZE or from.y < -390.0 * T.OLD_FOREST_TREE_SIZE:
			continue
		var look: String = O.KINDS[t[1]].look
		if (look != "tree" and look != "roof") or _off(Vector2i(t[0])) or (look == "tree" and is_burnt(t[0])):
			continue
		var tree: Dictionary = Trees.TREES.big[t[2]]
		var s := tree_scale(t[0]) if look == "tree" else 1.0
		var up: float = tree.up * U * s if look == "tree" else -ROOF_UP.y
		if ((from + Vector2(0, up)) / (tree.crown * U * s * 0.45)).length_squared() < 1.0:
			return true
	return false
