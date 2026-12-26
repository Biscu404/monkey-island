extends RefCounted
## Something washes ashore: a piece of the plane lands on a random stretch of sea beach. The host decides where,
## when and what is in it (the static functions). Each screen lays out the junk and flies the gulls itself (one of
## these objects, `wash_view` in world.gd). S.wash is sent with the other slow parts (island_parts.gd): either
## {next} while the sea is empty, or the piece: {pos, heavy_pos, heavy, poly, along, seed, piece, flip, angle,
## inside, born}. S.wash_last (host only) holds the last three places.

const T = preload("res://scripts/tune.gd")
const Art = preload("res://scripts/art.gd")

const PIECES := ["engine", "body", "cockpit", "tail", "wing"]
const JUNK := ["scraps", "scraps", "scraps", "scraps", "suitcase_shut", "suitcase_open", "seats"]
const GULLS := [preload("res://art/things/gull_up.png"), preload("res://art/things/gull_down.png")]
const GULL_SHADOW := preload("res://art/things/gull_shadow.png")
const SoundMarks = preload("res://scripts/noise.gd")

static var _coasts := {}   # island id -> [{poly, lengths, total}] : the sea coast, by length
static var _spots := {}    # island id -> [Vector2i(land polygon, step along it)]: beach a piece may land on


# =====================================================================
#  The coast
# =====================================================================

static func coast(map) -> Array:
	if not _coasts.has(map.id):
		var out := []
		for e in map.land:
			var poly: PackedVector2Array = e.poly
			var lengths := PackedFloat32Array([0.0])
			for i in poly.size():
				lengths.append(lengths[i] + poly[i].distance_to(poly[(i + 1) % poly.size()]))
			out.append({"poly": poly, "lengths": lengths, "total": lengths[-1]})
		_coasts[map.id] = out
	return _coasts[map.id]


## The point `along` the edge of land polygon `i`: [on the waterline, the way inland, the way along].
static func shore(map, i: int, along: float) -> Array:
	var c: Dictionary = coast(map)[i]
	along = fposmod(along, c.total)
	var lengths: PackedFloat32Array = c.lengths
	var k := clampi(lengths.bsearch(along, false) - 1, 0, c.poly.size() - 1)
	var a: Vector2 = c.poly[k]
	var b: Vector2 = c.poly[(k + 1) % c.poly.size()]
	var dir := (b - a).normalized()
	var at := a + dir * (along - lengths[k])
	var inland := dir.orthogonal()
	if not Geometry2D.is_point_in_polygon(at + inland * 2.0, c.poly):
		inland = -inland
	return [at, inland, dir]


## Every stretch of beach that passes the rules which never change. Worked out once: the walk from the start
## alone takes a moment.
static func spots(map) -> Array:
	if _spots.has(map.id):
		return _spots[map.id]
	var reach := _reachable(map)
	var out := []
	var all := coast(map)
	for i in all.size():
		for k in int(all[i].total / T.WASH_STEP):
			var s := shore(map, i, (k + 0.5) * T.WASH_STEP)
			var at: Vector2 = s[0]
			var inland: Vector2 = s[1]
			var out_to_sea: Vector2 = at - inland * 8.0   # other land there: this edge is no coast
			if map.land.any(func(e): return map._in(e, out_to_sea)):
				continue
			if _beach(map, at + inland * T.WASH_UP.x) and _walked(reach, at + inland * T.WASH_UP.x):
				out.append(Vector2i(i, k))
	_spots[map.id] = out
	return out


## Sand you can stand on, inside the red line and far enough from it and from every start.
static func _beach(map, p: Vector2) -> bool:
	if map.decor.ground_at(p) != "sand" or not map.open_ground(p):
		return false
	for at in map.spawns:
		if p.distance_to(at) < T.WASH_FROM_START:
			return false
	for i in map.border.size() - 1:
		if Geometry2D.get_closest_point_to_segment(p, map.border[i], map.border[i + 1]).distance_to(p) < T.WASH_FROM_BORDER:
			return false
	return true


## The squares that can be walked to from the start.
static func _reachable(map) -> Dictionary:
	var first := Vector2i((map.spawns[0] / T.WASH_WALK_GRID).floor())
	var seen := {first: true}
	var tried := {first: true}
	var todo: Array = [first]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var n: Vector2i = c + d
			if not tried.has(n):
				tried[n] = true
				if map.open_ground((Vector2(n) + Vector2(0.5, 0.5)) * T.WASH_WALK_GRID):
					seen[n] = true
					todo.append(n)
	return seen


static func _walked(reach: Dictionary, p: Vector2) -> bool:
	var c := Vector2i((p / T.WASH_WALK_GRID).floor())
	for y in range(-1, 2):
		for x in range(-1, 2):
			if reach.has(c + Vector2i(x, y)):
				return true
	return false


# =====================================================================
#  The host's rules
# =====================================================================

static func _awake_within(w, p: Vector2, radius: float) -> bool:
	return w.S.players.values().any(func(q): return not q.asleep and q.pos.distance_to(p) < radius)


static func _near_built(w, p: Vector2) -> bool:
	var r: float = T.WASH_FROM_BUILDS
	for e in w.S.builds + w.S.stashes + w.S.alarms:
		if e.has("pos") and p.distance_to(e.pos) < r:
			return true
	for cell in w.S.deck:
		if p.distance_to((Vector2(cell) + Vector2(0.5, 0.5)) * T.WALL_SIZE) < r:
			return true
	return false


## A landing on one stretch of beach (from spots()), or {} if a rule says no.
static func _try(w, spot: Vector2i, along: float, people: bool, spacing: bool) -> Dictionary:
	var s := shore(w.map, spot.x, along)
	var pos: Vector2 = s[0] + s[1] * randf_range(T.WASH_UP.x, T.WASH_UP.y)
	if not _beach(w.map, pos) or _near_built(w, pos):
		return {}
	if people and _awake_within(w, pos, T.WASH_FROM_AWAKE):
		return {}
	if spacing and w.S.get("wash_last", []).any(func(at): return pos.distance_to(at) < T.WASH_APART):
		return {}
	var heavy: Vector2 = pos + s[2] * T.WASH_HEAVY_OFF * (1.0 if randf() < 0.5 else -1.0)
	if not w.map.open_ground(heavy):
		heavy = pos + s[1] * T.WASH_HEAVY_OFF * 0.6
	if not w.map.open_ground(heavy):
		return {}
	return {"pos": pos, "heavy_pos": heavy, "poly": spot.x, "along": along}


static func _put(w, at: Dictionary) -> void:
	var inside := {"cloth": randi_range(T.WASH_CLOTH.x, T.WASH_CLOTH.y)}
	for i in randi_range(T.WASH_THINGS.x, T.WASH_THINGS.y) - int(inside.cloth):
		var kind: String = T.WASH_LOOT.pick_random()
		inside[kind] = int(inside.get(kind, 0)) + 1
	at.merge({"heavy": true, "seed": randi(), "piece": randi() % PIECES.size(), "flip": randf() < 0.5,
		"angle": randf_range(-0.35, 0.35), "inside": inside, "born": w.S.time})
	w.S.wash = at
	var last: Array = w.S.get("wash_last", [])
	last.append(at.pos)
	w.S["wash_last"] = last.slice(maxi(0, last.size() - 3))


## A random place: every metre of usable beach has the same chance. False when no try passed every rule.
static func land(w, people := true) -> bool:
	var all := spots(w.map)
	if all.is_empty():
		return false
	for i in T.WASH_TRIES:
		var spot: Vector2i = all.pick_random()
		var at := _try(w, spot, (spot.y + randf()) * T.WASH_STEP, people, true)
		if not at.is_empty():
			_put(w, at)
			return true
	return false


## The admins' test button: the closest beach to `p` a piece may lie on. It ignores who is near and where the
## last ones lay.
static func land_near(w, p: Vector2) -> bool:
	var all := spots(w.map).duplicate()
	var mid := func(s: Vector2i) -> float: return p.distance_squared_to(shore(w.map, s.x, (s.y + 0.5) * T.WASH_STEP)[0])
	var far := {}
	for s in all:
		far[s] = mid.call(s)
	all.sort_custom(func(a, b): return far[a] < far[b])
	for spot in all:
		var at := _try(w, spot, (spot.y + 0.5) * T.WASH_STEP, false, false)
		if not at.is_empty():
			_put(w, at)
			return true
	return false


static func take_away(w) -> void:
	w.S.wash = {"next": w.S.time + _gap()}


static func _gap() -> float:
	return randf_range(T.WASH_GAP_DAYS.x, T.WASH_GAP_DAYS.y) * T.DAY


static func tick(w) -> void:
	if not w.map.D.get("washup", false):
		return
	var st: Dictionary = w.S.wash
	if st.has("pos"):
		if w.S.time >= st.born + T.WASH_STAYS_DAYS * T.DAY and not _awake_within(w, st.pos, T.WASH_HELD_BY):
			take_away(w)
	elif not st.has("next"):
		st["next"] = w.S.time + _gap()
	elif w.S.time >= st.next and w.S.players.values().any(func(q): return not q.asleep):
		if not land(w):
			st["next"] = w.S.time + T.WASH_RETRY


## Things still to be had from it (the heavy part counts as one).
static func left(st: Dictionary) -> int:
	var n := 1 if st.get("heavy", false) else 0
	for k in st.get("inside", {}):
		n += st.inside[k]
	return n


## What E would work on within `within` of the piece: {kind, id, far}, or {}.
static func target(st: Dictionary, p: Vector2) -> Dictionary:
	if not st.has("pos"):
		return {}
	var far: float = p.distance_to(st.pos) - T.WASH_REACH
	if st.heavy:
		var h: float = p.distance_to(st.heavy_pos) - T.WASH_HEAVY_REACH
		if h < far and h < T.INTERACT_RANGE:
			return {"kind": "wash_heavy", "id": 0, "far": h}
	if far < T.INTERACT_RANGE:
		return {"kind": "wash", "id": 0, "far": far}
	return {}


## E at the piece.
static func search(w, p: Dictionary) -> void:
	var st: Dictionary = w.S.wash
	if not st.has("pos") or left(st) - int(st.heavy) <= 0:
		w._tell(p, "Nothing left in it.")
	elif w._free_slot(p) < 0:
		w._tell(p, "Your hands are full.")
	else:
		w._start(p, "wash_search", T.TIME_SEARCH, "Searching it", {"born": st.born})


static func finish_search(w, p: Dictionary, t: Dictionary) -> void:
	var st: Dictionary = w.S.wash
	var kinds := []
	if st.get("born", -1.0) == t.born:
		for k in st.inside:
			for n in st.inside[k]:
				kinds.append(k)
	var slot: int = w._free_slot(p)
	if kinds.is_empty() or slot < 0:
		w._tell(p, "Nothing left in it." if kinds.is_empty() else "Your hands are full.")
		return
	var kind: String = kinds.pick_random()
	st.inside[kind] -= 1
	p.slots[slot] = w._new_item(kind)
	w._tell(p, "Found: %s! (%d left)" % [T.ITEMS[kind].label, kinds.size() - 1])


static func pull_cost(w, p: Dictionary) -> int:
	return 0 if not w.S.ap_on or w.Debug.on(p, "ap") else T.WASH_PULL_COST


## E at the heavy part. Somebody already pulling: it comes free for both, at once and for nothing.
static func pull(w, p: Dictionary) -> void:
	var st: Dictionary = w.S.wash
	if not st.get("heavy", false):
		w._tell(p, "It's already free.")
		return
	for q in w.S.players.values():
		if q.name != p.name and q.act == "wash_pull" and not q.asleep and q.act_target.get("born") == st.born:
			q.act = ""
			_free(w)
			for who in [p, q]:
				w._tell(who, "You pulled it free together: no points.")
			return
	if int(w.points.get(p.name, 0)) < pull_cost(w, p):
		w._tell(p, "Not enough points to pull alone: waiting for a second person.")
	w._start(p, "wash_pull", T.WASH_PULL_SECS, "Pulling (a second person makes it free)", {"born": st.born})


## Nobody came: it costs points.
static func finish_pull(w, p: Dictionary, t: Dictionary) -> void:
	var st: Dictionary = w.S.wash
	if not st.get("heavy", false) or st.born != t.born:
		return
	var cost := pull_cost(w, p)
	var have := int(w.points.get(p.name, 0))
	if have < cost:
		w._tell(p, "It takes %d points alone (you have %d), or a second person." % [cost, have])
		return
	if cost > 0:
		w.points[p.name] = have - cost
	_free(w)
	w._tell(p, "You pulled it free." if cost == 0 else "You pulled it free (%d points)." % cost)


static func _free(w) -> void:
	var st: Dictionary = w.S.wash
	st["heavy"] = false
	for kind in T.WASH_HEAVY_DROPS:
		for i in T.WASH_HEAVY_DROPS[kind]:
			w._drop_at(st.heavy_pos, w._new_item(kind))


## The debug menu's buttons.
static func debug(w, p: Dictionary, what: String) -> void:
	if not w.map.D.get("washup", false):
		w._tell(p, "Nothing washes ashore on this island.")
		return
	match what:
		"random":
			if not land(w, false):
				w._tell(p, "No beach passed the rules. Try again.")
		"near":
			if not land_near(w, p.pos):
				w._tell(p, "No legal beach found.")
		"goto":
			if w.S.wash.has("pos"):
				p.pos = w.map.near_walkable(w.S.wash.pos + Vector2(0, 70))
			else:
				w._tell(p, "Nothing is ashore.")
		"away":
			if w.S.wash.has("pos"):
				take_away(w)


## The line under the debug menu's info switch.
static func info(st: Dictionary, now: float) -> String:
	if st.has("pos"):
		return "Ashore at %d, %d (%.1f h left)" % [int(st.pos.x), int(st.pos.y), maxf(0.0, st.born + T.WASH_STAYS_DAYS * T.DAY - now) / 3600.0]
	if st.has("next"):
		return "Next washes ashore in %.1f h" % (maxf(0.0, st.next - now) / 3600.0)
	return ""


# =====================================================================
#  A screen's side: junk and gulls
# =====================================================================

var junk: Array = []       # [[pos, name, flip, angle]]
var _junk_key := []
var gulls := 0.0           # how many gulls show, easing towards gull_count: they never pop
var _at := Vector2.ZERO    # the last piece, for the gulls still flying off it
var reach := -1.0          # how far this screen notices gulls now, easing between beach and inland


## The junk along the waterline, the same on every screen: it comes from one number the host sends.
static func layout(map, st: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = st.seed
	var out := []
	for i in rng.randi_range(T.WASH_JUNK.x, T.WASH_JUNK.y):
		var away := pow(rng.randf(), 2.0) * T.WASH_JUNK_REACH * (1.0 if rng.randf() < 0.5 else -1.0)
		var s := shore(map, st.poly, st.along + away)
		var at: Vector2 = s[0] + s[1] * rng.randf_range(4.0, 80.0) + s[2] * rng.randf_range(-20.0, 20.0)
		var one := [at, JUNK[rng.randi() % JUNK.size()], rng.randf() < 0.5, rng.randf_range(-0.5, 0.5)]
		if map.decor.ground_at(at) == "sand" and map.natural_ground(at):
			out.append(one)
	return out


## How many gulls a screen centred on `centre` should see: one far off, five close by.
static func gull_count(st: Dictionary, centre: Vector2, far := T.WASH_GULL_RANGE_BEACH) -> int:
	if not st.has("pos") or left(st) <= 0:
		return 0
	var d: float = centre.distance_to(st.pos)
	if d >= far:
		return 0
	return clampi(1 + int((far - d) / (far / 5.0)), 1, 5)


## Moves `reach` towards the range for the ground under `centre`. Water and bridges keep the last one.
func _ease_reach(map, centre: Vector2, dt: float) -> void:
	var ground: String = map.decor.ground_at(centre)
	if reach < 0.0:
		reach = T.WASH_GULL_RANGE_BEACH if ground == "sand" or ground == "" else T.WASH_GULL_RANGE_INLAND
	elif ground != "":
		reach = move_toward(reach, T.WASH_GULL_RANGE_BEACH if ground == "sand" else T.WASH_GULL_RANGE_INLAND,
				dt * T.WASH_GULL_RANGE_EASE)


func fly(map, st: Dictionary, centre: Vector2, dt: float) -> void:
	var key := [st.get("born"), st.get("seed")] if st.has("pos") else []
	if key != _junk_key:
		_junk_key = key
		junk = layout(map, st) if st.has("pos") else []
	if st.has("pos"):
		_at = st.pos
	# GULL SOUND: play it here when `gulls` leaves 0, once the sound system is in.
	_ease_reach(map, centre, dt)
	var want := gull_count(st, centre, reach)
	var rate := T.WASH_GULL_FADE if want > 0 else T.WASH_GULL_LEAVE
	gulls = move_toward(gulls, float(want), dt * rate)


static func _sprite(ci: CanvasItem, tex: Texture2D, at: Vector2, scale: float, flip: bool, angle: float, col := Color.WHITE) -> void:
	ci.draw_set_transform(at, angle, Vector2(-scale if flip else scale, scale))
	ci.draw_texture(tex, -Vector2(tex.get_size()) / 2.0, col)
	ci.draw_set_transform(Vector2.ZERO)


## Junk and gull shadows, on the ground. `built` are the places of builds: no junk on them.
func draw_ground(ci: CanvasItem, screen: Rect2, built: Array, art: Dictionary, t: float) -> void:
	for j in junk:
		if screen.has_point(j[0]) and not built.any(func(b): return j[0].distance_to(b) < 40.0):
			_sprite(ci, art[j[1]], j[0], 1.4, j[2], j[3])
	if gulls > 0.0 and screen.grow(T.WASH_SHADOWS).has_point(_at):
		for i in 5:
			if gulls > i:
				_sprite(ci, GULL_SHADOW, _circle(i, t) + Vector2(20, 50), 2.0, false, 0.0, Color(1, 1, 1, 0.35 * minf(1.0, gulls - i)))


## Where gull `i` is in its circle above the piece. It never lands.
func _circle(i: int, t: float) -> Vector2:
	var a := t * (0.9 - i * 0.09) * (1.0 if i % 2 == 0 else -1.0) + i * 2.3
	return _at + Vector2(cos(a), sin(a) * 0.55) * (80.0 + i * 55.0) + Vector2(0, -90)


func _gull(ci: CanvasItem, at: Vector2, i: int, alpha: float, scale: float, t: float) -> void:
	_sprite(ci, GULLS[int(t * 3.0 + i * 0.7) % 2], at, scale, sin(t * 0.7 + i) < 0.0, 0.0, Color(1, 1, 1, alpha))


## The gulls over the piece, above leaves and people.
func draw_above(ci: CanvasItem, screen: Rect2, t: float) -> void:
	if gulls > 0.0 and screen.has_point(_at):
		for i in 5:
			if gulls > i:
				_gull(ci, _circle(i, t), i, minf(1.0, gulls - i), 2.0, t)


## Where the gull mark of a piece too far off to see sits at the screen's edge, clear of the boxes in `taken`,
## in HUD pixels: {at, to, radius, alpha}, or {} for none. It looks like a sound mark (noise.gd).
func edge_mark(size: Vector2, centre: Vector2, zoom: float, taken: Array) -> Dictionary:
	var half := size / 2.0
	var d := (_at - centre) * zoom
	if gulls <= 0.0 or (absf(d.x) <= half.x and absf(d.y) <= half.y):
		return {}
	var room := half - Vector2.ONE * T.NOISE_EDGE
	var to := d.normalized()
	var at := half + to * minf(room.x / maxf(absf(to.x), 0.001), room.y / maxf(absf(to.y), 0.001))
	var flat := absf(at.y - half.y) >= room.y - 0.5
	for r in taken:
		at = SoundMarks._clear(at, r.grow(14.0), size, flat)
	# the more gulls (the closer the piece), the bigger the disc: the same three sizes as sounds
	var strength := clampi(int((gulls + 1.0) / 2.0), 1, 3)
	return {"at": at, "to": to, "radius": float(T.NOISE_DISC[strength - 1]) * SoundMarks.size_mult, "alpha": minf(1.0, gulls)}


## Draws the mark and returns the room it takes, so sound marks can stand beside it (empty for no mark).
func draw_edge(ci: CanvasItem, size: Vector2, centre: Vector2, zoom: float, taken: Array, t: float) -> Rect2:
	var m := edge_mark(size, centre, zoom, taken)
	if m.is_empty():
		return Rect2()
	var at: Vector2 = m.at.round()
	var to: Vector2 = m.to
	var u: float = m.radius / 20.0
	ci.draw_circle(at, m.radius, Color(0.1, 0.15, 0.2, 0.72 * m.alpha))
	var side := to.orthogonal() * 6.0 * u
	ci.draw_colored_polygon(PackedVector2Array([at + to * 30.0 * u, at + to * 21.0 * u + side, at + to * 21.0 * u - side]),
			Color(1.0, 0.95, 0.82, m.alpha))
	_gull(ci, at, 0, m.alpha, 1.1 * SoundMarks.size_mult, t)
	return Rect2(at - Vector2.ONE * m.radius, Vector2.ONE * m.radius * 2.0)
