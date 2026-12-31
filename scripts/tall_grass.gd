extends RefCounted
## Tall grass: patches you can hide yourself or a stash in, and burn with a lit torch. Where they grow comes from
## the seed, like the rest of the scenery; only which ones have burned is kept (world.gd: S.burnt) and sent.
## A patch is {key: its square, pos, rx, ry}.

const T = preload("res://scripts/tune.gd")

var decor                    # island_decor.gd
var map
var burnt := {}              # square -> true while its fire burns, false once black. Set by the world
var _patches := {}             # square -> patch or {}: worked out once
var _lock := Mutex.new()      # scenery asks from background threads too
var _clumps := {}            # square -> [[piece, foot, mirrored]] (drawing only, main thread)
var _still := {}             # player name -> [last position, time it stopped]
var _rows := {}               # [square, burnt] -> [[sort line, mesh]]


func _init(d) -> void:
	decor = d
	map = d.map


## The patch grown in square `k` of the grass grid, or {}. Safe on any thread.
func patch(k: Vector2i) -> Dictionary:
	_lock.lock()
	var known = _patches.get(k)
	_lock.unlock()
	if known != null:
		return known
	var g := _grow(k)
	_lock.lock()
	_patches[k] = g
	_lock.unlock()
	return g


func _grow(k: Vector2i) -> Dictionary:
	for placed in map.D.get("grass_patches", []):   # by hand (the small test island)
		if Vector2i((placed[0] / T.GRASS_GRID).floor()) == k:
			return {"key": k, "pos": placed[0], "rx": placed[1], "ry": placed[2]}
	var p: Vector2 = (Vector2(k) + Vector2(0.2, 0.2) + Vector2(decor._rand(k.x, k.y, 380), decor._rand(k.x, k.y, 381)) * 0.6) * T.GRASS_GRID
	var share := 1.0
	if decor.zones != null and decor.zones.sector:
		share = 0.0 if decor.zones.burnt(p) else decor.zones.table(p).tall * decor.zones.part(p).get("tall", 1.0)
	if decor._rand(k.x, k.y, 382) > T.GRASS_CHANCE * share or decor.ground_at(p, false) != "grass" or decor._is_bare(p):
		return {}
	var rx: float = 55.0 + 55.0 * decor._rand(k.x, k.y, 383)
	var ry: float = 38.0 + 27.0 * decor._rand(k.x, k.y, 384)
	for s in map.spawns:
		if p.distance_to(s) < T.GRASS_FROM_START:
			return {}
	var grow := T.GRASS_BIG if decor._rand(k.x, k.y, 388) < T.GRASS_BIG_CHANCE else 1.0
	if grow > 1.0 and not _fits(p, rx * grow, ry * grow):
		grow = 1.0   # no room for a big one: a small one as before
	if not _fits(p, rx * grow, ry * grow):
		return {}
	if map.hills != null and map.hills.touches(p, rx * grow, ry * grow):
		return {}
	return {"key": k, "pos": p, "rx": rx * grow, "ry": ry * grow}


## Is there room for a patch this size: all grass, clear of water, crossings and food?
func _fits(p: Vector2, rx: float, ry: float) -> bool:
	for off in [Vector2.ZERO, Vector2(rx, 0), Vector2(-rx, 0), Vector2(0, ry), Vector2(0, -ry),
			Vector2(rx, ry) * 0.7, Vector2(-rx, ry) * 0.7, Vector2(rx, -ry) * 0.7, Vector2(-rx, -ry) * 0.7]:
		var q: Vector2 = p + off
		if decor.ground_at(q, false) != "grass" or not map.wild_ground(q) or decor.near_crossing(q, 30.0):
			return false
	for th in map.usable:
		if p.distance_to(th.stand) < T.GRASS_FROM_FOOD + rx:
			return false
	return true


## The patches that reach into `rect`.
func patches_in(rect: Rect2) -> Array:
	var out: Array = []
	var area := rect.grow(260.0)
	var c0 := Vector2i((area.position / T.GRASS_GRID).floor())
	var c1 := Vector2i((area.end / T.GRASS_GRID).floor())
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			var g := patch(Vector2i(x, y))
			if not g.is_empty():
				out.append(g)
	return out


static func inside(g: Dictionary, p: Vector2, grow := 0.0) -> bool:
	var d: Vector2 = p - g.pos
	return pow(d.x / (g.rx + grow), 2) + pow(d.y / (g.ry + grow), 2) < 1.0


## The patch `p` stands in, or {}.
func at(p: Vector2, grow := 0.0) -> Dictionary:
	for g in patches_in(Rect2(p, Vector2.ZERO)):
		if inside(g, p, grow):
			return g
	return {}


## Is `p` in grass that can hide something (burnt grass can't)?
func covers(p: Vector2) -> bool:
	var g := at(p)
	return not g.is_empty() and not burnt.has(g.key)


# --- who has been standing still -----------------------------------------

## Call every frame for everyone: `busy` is anything that gives them away (hitting, talking, a lit torch).
func watch(nm: String, p: Vector2, busy: bool, clock: float) -> void:
	var was: Array = _still.get(nm, [p, clock])
	if busy or was[0].distance_squared_to(p) > 0.04:
		was = [p, clock]
	_still[nm] = was


func still_for(nm: String, clock: float) -> float:
	return clock - _still[nm][1] if _still.has(nm) else 0.0


func hides(nm: String, p: Vector2, clock: float) -> bool:
	return still_for(nm, clock) >= T.GRASS_HIDE_AFTER and covers(p)


# --- drawing --------------------------------------------------------------

## Broad clumps in loose uneven rows, lower ones round the rim: one calm shape.
func clumps(g: Dictionary) -> Array:
	if _clumps.has(g.key):
		return _clumps[g.key]
	var out: Array = []
	var n := 0
	var row := 0
	var y: float = -g.ry + 9.0
	while y <= g.ry + 6.0:
		var x: float = -g.rx + (row % 2) * 22.0
		while x <= g.rx:
			n += 1
			var p := Vector2(x + (decor._rand(g.key.x, n, 385) - 0.5) * 16.0, y + (decor._rand(g.key.y, n, 386) - 0.5) * 12.0)
			x += 44.0
			var far: float = pow(p.x / g.rx, 2) + pow(p.y / g.ry, 2)
			if far > 1.1:
				continue
			var roll: float = decor._rand(n, g.key.x + g.key.y, 387)
			var piece := "tall_grass_%d" % (1 + int(roll * 3.0))
			if far > 0.62:
				piece = "tall_grass_edge_2" if roll > 0.8 else "tall_grass_edge_1"
			elif roll > 0.9:
				piece = "fern_1"
			elif roll > 0.78:
				piece = "tall_grass_seed"
			out.append([piece, (g.pos + p + Vector2(0, 8)).round(), roll * 7.0 - floorf(roll * 7.0) < 0.5, row])
		y += 22.0
		row += 1
	_clumps[g.key] = out
	return out


## The patch as one mesh per row of clumps: [[sort line, mesh]], in coordinates round its middle. People walk
## between the rows, and a whole row is one draw however many clumps it has. Burnt grass is its stubble.
func rows(g: Dictionary) -> Array:
	var black := burnt.has(g.key)
	var key := [g.key, black]
	if _rows.has(key):
		return _rows[key]
	var by_row := {}
	for c in clumps(g):
		by_row.get_or_add(c[3], []).append(c)
	var Scenery = decor.Scenery
	var out: Array = []
	for row in by_row:
		var pos := PackedVector2Array()
		var uv := PackedVector2Array()
		var idx := PackedInt32Array()
		var line := 0.0
		for c in by_row[row]:
			var r: Rect2 = Scenery.regions["tall_grass_burnt" if black else c[0]]
			var at: Vector2 = c[1] - g.pos - Vector2(floorf(r.size.x * 0.5), r.size.y) * 2.0
			var far: Vector2 = at + r.size * 2.0
			var u: Vector2 = r.position / Vector2(Scenery.atlas.get_size())
			var v: Vector2 = r.end / Vector2(Scenery.atlas.get_size())
			if c[2]:   # mirrored
				var swap := u.x
				u.x = v.x
				v.x = swap
			var n := pos.size()
			pos.append_array([at, Vector2(far.x, at.y), far, Vector2(at.x, far.y)])
			uv.append_array([u, Vector2(v.x, u.y), v, Vector2(u.x, v.y)])
			idx.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
			line += c[1].y
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = pos
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_INDEX] = idx
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.append([line / by_row[row].size(), mesh])
	_rows[key] = out
	return out


## One row. `shake` moves it sideways.
func draw_row(ci: CanvasItem, g: Dictionary, mesh: ArrayMesh, shake: float) -> void:
	ci.draw_mesh(mesh, decor.Scenery.atlas, Transform2D(0.0, g.pos + Vector2(shake, 0)))
