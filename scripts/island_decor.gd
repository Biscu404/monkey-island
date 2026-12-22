extends RefCounted
## Trees, palms, bushes, rocks and grass on the island. Nothing is stored: each CELL square is worked out from the
## map data and one fixed seed when it is first needed, so the server and every player get the same island, and a
## new T.MAP_SCALE still works. Giant tree trunks and palm trunks block walking (`blocked`); everything else is
## only looks. Trunks keep TREE_GAP apart, so two can never close a passage and you can always walk round them.

const A = preload("res://scripts/decor_art.gd")

const SEED := 20261222
const CELL := 1024.0
const U := 2.0                      # world units per art pixel

const TREE_GRID := 64.0             # one possible trunk per square of this size ...
const TREE_GAP := 96.0              # ... and two trunks are never closer than this
const PALM_GRID := 72.0
const PALM_GAP := 68.0
const TRUNK_R := 22.0
const PALM_R := 12.0
const CANOPY_UP := Vector2(0, -118) # centre of a giant tree's leaves, from the foot of its trunk

const TRAIL_CLEAR := 110.0          # no trunk or palm closer than this to the middle of a trail
const SPAWN_CLEAR := 230.0
const FEATURE_EVERY := 1000.0       # on the S1 -> S4 walk, something to look at about every 8 seconds

var map                             # island_map.gd
var solid := true                   # off only in the self-test, to time walking in a straight line
var cells := {}                     # Vector2i -> {trees, palms, roof, bits}
var _tasks := {}                    # Vector2i -> task id: squares being worked out in the background
var _done := {}                     # their results, until the game takes them
var _lock := Mutex.new()
var _trail_segs := {}               # Vector2i -> [[a, b]]
var _features := {}                 # Vector2i -> [[kind, pos, variant]]
var _keep_clear: Array = []         # [[pos, radius]]
var _forest: Array = []
var _grass: Array = []
var _ridge: Array = []
var _land: Array = []
var _mood := FastNoiseLite.new()    # open land: thick / open / clear
var _group := FastNoiseLite.new()   # beaches: groups of palms with open sand between


func _init(m) -> void:
	map = m
	_mood.seed = SEED
	_mood.frequency = 1.0 / 1500.0
	_group.seed = SEED + 1
	_group.frequency = 1.0 / 520.0
	for p in map.D.FORESTS:
		_forest.append(map._entry(map._poly(p)))
	for set_of in [map.D.GRASS, map.D.MEADOW]:
		for p in set_of:
			_grass.append(map._entry(map._poly(p)))
	for p in map.D.RIDGES:
		_ridge.append(map._entry(map._poly(p)))
	_land = map.land
	for s in map.spawns:
		_keep_clear.append([s, SPAWN_CLEAR])
	_keep_clear.append([map.wreck, 280.0])
	_keep_clear.append([map.spring, 190.0])
	_keep_clear.append([map.fish_stand, 190.0])
	_keep_clear.append([map.test_ground, 320.0])
	for p in map.palms:
		_keep_clear.append([p, 140.0])
	for s in map.sites:
		_keep_clear.append([s.pos, 90.0])
	for t in map.D.TRAILS:
		_add_trail(t)
	_add_trail(map.D.ROUTE)
	_add_trail(map.D.CRASH_PATH)
	_plan_features()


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
	var gone := 0.0
	var next := 500.0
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
			next += FEATURE_EVERY * (0.75 + 0.5 * _rand(n, 3, 90))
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


## "forest", "grass", "sand" or "" (water, mountain).
func ground_at(p: Vector2) -> String:
	if not _in_any(_land, p):
		return ""
	if _in_any(_ridge, p):
		return "ridge"
	if _in_any(_forest, p):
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
	for off in [Vector2.ZERO, Vector2(52, 0), Vector2(-52, 0), Vector2(0, 52), Vector2(0, -52)]:
		if not map.walkable_ground(p + off):
			return false
	return true


# --- building one square -------------------------------------------------------

## Possible trunk in grid square (x, y): [wanted, pos, priority]. Wanted depends on what the ground is there.
func _candidate(x: int, y: int, grid: float, salt: int, memo: Dictionary) -> Array:
	var key := Vector3i(x, y, salt)
	if memo.has(key):
		return memo[key]
	var p := (Vector2(x, y) + Vector2(_rand(x, y, salt), _rand(x, y, salt + 1))) * grid
	var chance := 0.0
	var g := ground_at(p)
	if salt == 10:                  # giant trees: packed in forests, groves and lone trees in open land
		if g == "forest":
			chance = 0.92
		elif g == "grass":
			var m := _mood.get_noise_2dv(p)
			chance = 0.6 if m > 0.28 else (0.035 if m > -0.12 else 0.0)
	elif g == "sand":               # palms: groups on the beach, the odd one alone
		chance = 0.75 if _group.get_noise_2dv(p) > 0.22 else 0.012
	var out := [chance > 0.0 and _rand(x, y, salt + 2) < chance, p, _rand(x, y, salt + 3)]
	memo[key] = out
	return out


## Spread without rows or clumps: a candidate stays only if no wanted one within `gap` has a higher priority.
func _spread(rect: Rect2, grid: float, gap: float, salt: int, memo: Dictionary) -> Array:
	var out: Array = []
	var reach := ceili(gap / grid)
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var c := _candidate(x, y, grid, salt, memo)
			if not c[0] or not rect.has_point(c[1]):
				continue
			var keep := true
			for j in range(-reach, reach + 1):
				for i in range(-reach, reach + 1):
					if i == 0 and j == 0:
						continue
					var o := _candidate(x + i, y + j, grid, salt, memo)
					if o[0] and o[2] > c[2] and c[1].distance_squared_to(o[1]) < gap * gap:
						keep = false
			if keep:
				out.append(c[1])
	return out


## The square at `k`, from the background work if it was asked for early, else worked out now.
func cell(k: Vector2i) -> Dictionary:
	if cells.has(k):
		return cells[k]
	if _tasks.has(k):
		_take(k)
	else:
		cells[k] = _build(k)
	return cells[k]


## Work out the squares just beyond the screen on other threads, so walking never waits for them.
func prefetch(view: Rect2) -> void:
	for k in _tasks.keys():
		if WorkerThreadPool.is_task_completed(_tasks[k]):
			_take(k)
	var c0 := _cell_of(view.position - Vector2(CELL, CELL))
	var c1 := _cell_of(view.end + Vector2(CELL, CELL))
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


## Reads the map and nothing that changes, so it is safe on any thread.
func _build(k: Vector2i) -> Dictionary:
	var rect := Rect2(Vector2(k) * CELL, Vector2(CELL, CELL))
	var d := {"trees": [], "palms": [], "roof": [], "bits": []}
	if not rect.intersects(map.bounds):
		return d
	var memo := {}
	for p in _spread(rect, TREE_GRID, TREE_GAP, 10, memo):
		if _trunk_ok(p):
			_add_tree(d, p)
	for p in _spread(rect, PALM_GRID, PALM_GAP, 20, memo):
		if _trunk_ok(p) and not d.trees.any(func(t): return p.distance_to(t[0]) < 60.0):
			_add_palm(d, p)
	_fill_roof(d, rect)
	for f in _features.get(k, []):
		_add_feature(d, f)
	_scatter(d, rect)
	d.bits.sort_custom(func(a, b): return a[0].y < b[0].y)
	return d


func _add_tree(d: Dictionary, p: Vector2) -> void:
	var h := Vector2i(p)
	d.trees.append([p, int(_rand(h.x, h.y, 40) * A.BLOBS.size()), int(_rand(h.x, h.y, 41) * A.TRUNKS.size())])


func _add_palm(d: Dictionary, p: Vector2) -> void:
	var h := Vector2i(p)
	var r := _rand(h.x, h.y, 42)
	var size := 0 if r < 0.2 else (1 if r < 0.62 else 2)     # small, middle, large
	d.palms.append([p, size * 2 + int(_rand(h.x, h.y, 43) * 2.0), _rand(h.x, h.y, 44) * TAU])


## Extra leaves (no trunk) over forests, so the roof is closed.
func _fill_roof(d: Dictionary, rect: Rect2) -> void:
	var grid := 150.0
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var p := (Vector2(x, y) + Vector2(_rand(x, y, 30), _rand(x, y, 31))) * grid
			if not rect.has_point(p) or ground_at(p) != "forest" or near_crossing(p, 90.0):
				continue
			var clear := false
			for k in _keep_clear:
				if p.distance_squared_to(k[0]) < pow(k[1] + 40.0, 2):
					clear = true
			if not clear:
				d.roof.append([p, int(_rand(x, y, 32) * A.BLOBS.size())])


func _add_feature(d: Dictionary, f: Array) -> void:
	var p: Vector2 = f[1]
	var n: int = f[2]
	var g := ground_at(p)
	if g == "":
		return
	for i in 7:     # a small patch of bushes, rocks and tufts round the spot
		var q := p + Vector2(_rand(n, i, 91) - 0.5, _rand(n, i, 92) - 0.5) * Vector2(150, 100)
		if trail_distance(q) < 75.0 or near_crossing(q, 40.0) or not map.walkable_ground(q):
			continue
		var list: Array = A.ROCKS if (f[0] == 1 or (g == "sand" and i % 2 == 0)) else (A.BUSHES if i < 4 else A.TUFTS)
		d.bits.append([q, list[int(_rand(n, i, 93) * list.size())]])
	if f[0] >= 2 and _trunk_ok(p):    # and a tree to see from further off
		var near := false
		for t in d.trees:
			near = near or p.distance_to(t[0]) < TREE_GAP
		for t in d.palms:
			near = near or p.distance_to(t[0]) < PALM_GAP
		if not near:
			if g == "sand" or f[0] == 3:
				_add_palm(d, p)
			else:
				_add_tree(d, p)


## The small things that never block: bushes, rocks, grass tufts. Uneven on purpose.
func _scatter(d: Dictionary, rect: Rect2) -> void:
	var grid := 56.0
	for y in range(floori(rect.position.y / grid), ceili(rect.end.y / grid)):
		for x in range(floori(rect.position.x / grid), ceili(rect.end.x / grid)):
			var p := (Vector2(x, y) + Vector2(_rand(x, y, 50), _rand(x, y, 51))) * grid
			if not rect.has_point(p):
				continue
			var roll := _rand(x, y, 52)
			if roll > 0.45:
				continue
			var g := ground_at(p)
			if g == "" or trail_distance(p) < 70.0 or near_crossing(p, 40.0):
				continue
			if g != "ridge" and not map.walkable_ground(p):
				continue
			var m := _mood.get_noise_2dv(p * 1.7)
			var list: Array = []
			match g:
				"forest":
					list = A.BUSHES if roll < 0.07 else (A.TUFTS if roll < 0.16 else [])
				"grass":
					if m > 0.15:
						list = A.BUSHES if roll < 0.09 else (A.TUFTS if roll < 0.44 else (A.ROCKS if roll < 0.45 else []))
					elif m > -0.2:
						list = A.TUFTS if roll < 0.2 else (A.BUSHES if roll < 0.225 else (A.ROCKS if roll < 0.235 else []))
					else:
						list = A.TUFTS if roll < 0.07 else []
				"sand":
					list = A.ROCKS if roll < 0.008 else (A.TUFTS if roll < 0.02 and _group.get_noise_2dv(p) > 0.2 else [])
				"ridge":
					list = A.ROCKS if roll < 0.3 else []
			if not list.is_empty():
				d.bits.append([p, list[int(_rand(x, y, 53) * list.size())]])


# --- what the game asks -----------------------------------------------------

## Is there a trunk here?
func blocked(p: Vector2) -> bool:
	if not solid:
		return false
	var r := TRUNK_R + 1.0
	var c0 := _cell_of(p - Vector2(r, r))
	var c1 := _cell_of(p + Vector2(r, r))
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			var d := cell(Vector2i(x, y))
			for t in d.trees:
				if p.distance_squared_to(t[0]) < TRUNK_R * TRUNK_R:
					return true
			for t in d.palms:
				if p.distance_squared_to(t[0]) < PALM_R * PALM_R:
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
	var shade := Color(0, 0, 0, 0.24)
	for d in near:
		for list in [d.trees, d.roof]:
			for t in list:
				if wide.has_point(t[0]):
					var r: Rect2 = A.BLOBS[t[1]]
					ci.draw_texture_rect_region(A.ATLAS, Rect2(t[0] - r.size * U * 0.5 + Vector2(14, -22), r.size * U), r, shade)
	for d in near:
		for b in d.bits:
			if wide.has_point(b[0]):
				var r: Rect2 = b[1]
				ci.draw_texture_rect_region(A.ATLAS, Rect2((b[0] - Vector2(r.size.x * 0.5, r.size.y) * U).round(), r.size * U), r)


## Trunks and palms, to be sorted with the survivors: adds [y, "trunk" or "decor_palm", record].
func gather(view: Rect2, things: Array) -> void:
	for d in _cells_in(view):
		for t in d.trees:
			if view.has_point(t[0]):
				things.append([t[0].y, "trunk", t])
		for t in d.palms:
			if view.has_point(t[0]):
				things.append([t[0].y, "decor_palm", t])


## see_through: you're standing behind it, so draw it faint.
func draw_trunk(ci: CanvasItem, t: Array, me: Vector2) -> void:
	var r: Rect2 = A.TRUNKS[t[2]]
	var dst := Rect2(t[0] - Vector2(r.size.x * 0.5, r.size.y - 4.0) * U, r.size * U)
	var behind: bool = me.y < t[0].y and dst.has_point(me + Vector2(0, -16))
	ci.draw_texture_rect_region(A.ATLAS, dst, r, Color(1, 1, 1, 0.45 if behind else 1.0))


## `kind` picks the palm; `phase` sets when its gust comes. Mostly at rest.
func draw_palm(ci: CanvasItem, p: Vector2, kind: int, phase: float, clock: float, me := Vector2.INF) -> void:
	var rec: Array = A.PALMS[kind]
	var r: Rect2 = rec[0]
	var gust := sin(clock * 0.5 + phase) + 0.35 * sin(clock * 2.6 + phase * 3.0)
	var frame := clampi(2 + roundi(maxf(0.0, gust - 0.7) * 3.0), 0, A.FRAMES - 1)
	r.position.x += r.size.x * frame
	var dst := Rect2(p - rec[1] * U, r.size * U)
	var behind := me.y < p.y and dst.grow(-r.size.x * 0.4).has_point(me + Vector2(0, -16))
	ci.draw_texture_rect_region(A.ATLAS, dst, r, Color(1, 1, 1, 0.5 if behind else 1.0))


## The leaf roof (drawn on its own node above everyone, with the see-through shader).
func draw_canopy(ci: CanvasItem, view: Rect2) -> void:
	var list: Array = []
	for d in _cells_in(view):
		for t in d.trees:
			if view.has_point(t[0]):
				list.append([t[0].y + 0.5, t[0] + CANOPY_UP, t[1]])
		for t in d.roof:
			if view.has_point(t[0]):
				list.append([t[0].y, t[0] + CANOPY_UP, t[1]])
	list.sort_custom(func(a, b): return a[0] < b[0])
	for e in list:
		var r: Rect2 = A.BLOBS[e[2]]
		ci.draw_texture_rect_region(A.ATLAS, Rect2((e[1] - r.size * U * 0.5).round(), r.size * U), r)


## True when this spot is under the leaves.
func under_canopy(p: Vector2) -> bool:
	var c0 := _cell_of(p + Vector2(-140, 0))
	var c1 := _cell_of(p + Vector2(140, 230))
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			var d := cell(Vector2i(x, y))
			for list in [d.trees, d.roof]:
				for t in list:
					var half: Vector2 = A.BLOBS[t[1]].size * U * 0.45
					if ((p - t[0] - CANOPY_UP) / half).length_squared() < 1.0:
						return true
	return false
