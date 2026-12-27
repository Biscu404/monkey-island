extends RefCounted
## The three hills and the bank (hills.gd): rock stops you, slopes don't, slow strips, building, things and old
## saves. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Shots = preload("res://scripts/shots.gd")
const Route = preload("res://scripts/bots/route.gd")
const Data = preload("res://scripts/hills_data.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_hills.save"
const ROCKS := ["table_rock", "rocky_hill"]
const STEP := 12.0     # the sampling grid, world units

var t
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_world()
	for name in ROCKS:
		_walk_at_it(name)
		_ring_width(name)
		_both_slopes(name)
	_bank_and_soft()
	_building()
	_places()
	_landing()
	_scenery()
	_bot()
	_old_save()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _world(fresh := true) -> void:
	if fresh:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "sector1"
	w.save_path = SAVE
	t.root.add_child(w)
	w.set_physics_process(false)
	w.set_process(false)
	ann = w.S.players["Ann"]


func _mid(name: String) -> Vector2:
	return w.map.hills.mids[name]


func _polys(name: String, key: String) -> Array:
	return Data.HILLS[name][key].map(func(p): return Transform2D(0.0, _mid(name)) * p)


func _in(polys: Array, p: Vector2) -> bool:
	return polys.any(func(poly): return Geometry2D.is_point_in_polygon(p, poly))


func _box(name: String) -> Rect2:
	var r := Rect2(_mid(name), Vector2.ZERO)
	for poly in _polys(name, "blocked"):
		for p in poly:
			r = r.expand(p)
	return r


## Straight at the middle from 16 sides: only through a slope do you get on top, never into the rock.
func _walk_at_it(name: String) -> void:
	var top := _polys(name, "top")
	var slopes := _polys(name, "slopes")
	var box := _box(name)
	var bad: Array = []
	var stopped := 0
	w.map.decor.solid = false
	for k in 16:
		var dir := Vector2.from_angle(TAU * k / 16.0)
		var p: Vector2 = w.map.near_walkable(box.get_center() + dir * box.size * 0.75)
		var by_slope := false
		for i in 900:
			var aim := (_mid(name) - p).limit_length(8.0)
			p = w.map.move(p, aim)
			by_slope = by_slope or _in(slopes, p)
			if w.map.hills.in_rock(p):
				bad.append([k, "in rock"])
				break
		if _in(top, p) and not by_slope:
			bad.append([k, "climbed the rock"])
		if not _in(top, p):
			stopped += 1
	check(bad.is_empty() and stopped >= 10, "%s: the rock stops you (%d of 16 sides stopped) %s" % [name, stopped, str(bad)])
	w.map.decor.solid = true


## No open ground outside comes within 80 of the top, except by a slope.
func _ring_width(name: String) -> void:
	var top := _polys(name, "top")
	var slopes := _polys(name, "slopes")
	var ledge: Array = []   # the outlines leave a sliver of the top between it and the rock
	for poly in top:
		ledge.append_array(Geometry2D.offset_polygon(poly, 25.0))
	var near_slope: Array = []
	for s in slopes:
		near_slope.append_array(Geometry2D.offset_polygon(s, 100.0))
	var rim := PackedVector2Array()
	for poly in top:
		for i in poly.size():
			var a: Vector2 = poly[i]
			var b: Vector2 = poly[(i + 1) % poly.size()]
			for n in maxi(1, ceili(a.distance_to(b) / STEP)):
				var q := a.lerp(b, float(n) / ceili(maxf(1.0, a.distance_to(b) / STEP)))
				if not _in(near_slope, q):
					rim.append(q)
	var thin := INF
	var where := Vector2.ZERO
	for q in rim:
		for k in 24:
			var at := q + Vector2.from_angle(TAU * k / 24.0) * 79.0
			if not _in(ledge, at) and not w.map.hills.in_rock(at) and not _in(near_slope, at) and w.map.natural_ground(at):
				thin = 79.0
				where = at - _mid(name)
	check(thin == INF, "%s: the rock ring is at least 80 wide all round (thin spot %s)" % [name, str(where)])


## A walk on the bot's grid from below to the top, with each slope shut in turn.
func _both_slopes(name: String) -> void:
	var slopes := _polys(name, "slopes")
	var top: Vector2 = w.map.near_walkable(_mid(name))
	var below: Vector2 = w.map.near_walkable(Vector2(_box(name).get_center().x, _box(name).end.y + 200.0))
	for shut in slopes.size():
		var entry := {"poly": slopes[shut], "rect": Rect2(_mid(name) - Vector2(4000, 4000), Vector2(8000, 8000))}
		w.map.blocks.append(entry)
		var route = Route.new(w.map)
		check(route.reachable(below, top), "%s: with slope %d shut the other still leads to the top" % [name, shut])
		w.map.blocks.erase(entry)
	var both := []
	for s in slopes:
		both.append({"poly": s, "rect": Rect2(_mid(name) - Vector2(4000, 4000), Vector2(8000, 8000))})
	w.map.blocks.append_array(both)
	check(not Route.new(w.map).reachable(below, top), "%s: with both slopes shut there is no way up" % name)
	for e in both:
		w.map.blocks.erase(e)


## Seconds to walk `dist` straight down from `from`.
func _walk_secs(from: Vector2, dist: float) -> float:
	ann.pos = from
	ann.cs = ""
	ann.input = Vector2.DOWN
	ann.shift = false
	var secs := 0.0
	while ann.pos.y < from.y + dist and secs < 20.0:
		ann.hunger = 100.0
		ann.thirst = 100.0
		w._tick_player(ann, 0.02, 0.0)
		secs += 0.02
	ann.input = Vector2.ZERO
	return secs


func _bank_and_soft() -> void:
	w.map.decor.solid = false
	var bank := _mid("small_bank")
	var across := _walk_secs(bank + Vector2(0, -150), 300.0)
	var beside := _walk_secs(bank + Vector2(900, -150), 300.0)
	var strip := 0.0
	for y in range(-150, 150):
		strip += 1.0 if w.map.hills.is_slow(bank + Vector2(0, y)) else 0.0
	var speed := 300.0 / beside
	var want := beside + strip / speed * (1.0 / T.SLOPE_PACE - 1.0)
	check(strip >= 40.0 and absf(across - want) < 0.1, "crossing the bank takes longer (%.2f s, beside %.2f s)" % [across, beside])
	var soft := _mid("soft_hill")
	var over := _walk_secs(soft + Vector2(0, -400), 800.0)
	var flat := _walk_secs(soft + Vector2(1400, -400), 800.0)
	check(absf(over - flat) < 0.05, "the soft hill is as quick as flat ground (%.2f s and %.2f s)" % [over, flat])
	w.map.decor.solid = true


func _building() -> void:
	var top: Vector2 = w.map.near_walkable(_mid("table_rock"))
	w.map.decor.solid = false
	ann.pos = top
	var err: String = w.place_error(ann, "campfire", top + Vector2(40, 0))
	check(err == "", "you can build on top of Table Rock (%s)" % err)
	for name in ROCKS + ["small_bank"]:
		var list := _polys(name, "slopes" if name != "small_bank" else "slow")
		for poly in list:
			var mid := Vector2.ZERO
			for p in poly:
				mid += p / poly.size()
			ann.pos = mid
			check(w.place_error(ann, "campfire", mid) == "Too steep to build here.", "%s: nothing is built on a slope or bank" % name)
	w.map.decor.solid = true


func _places() -> void:
	var bad := []
	for home in w.map.animal_homes:
		if w.map.hills.keeps_off(home.pos):
			bad.append(home.key)
	for p in w.map.spawns:
		if w.map.hills.keeps_off(p):
			bad.append("start")
	for th in w.map.things:
		if w.map.hills.keeps_off(th.pos):
			bad.append(th.name if th.has("name") else th.kind)
	check(bad.is_empty(), "no animal home, start or food spot lies in rock or on a slope %s" % str(bad))


func _landing() -> void:
	var rock: Vector2 = _polys("table_rock", "blocked")[0][0].lerp(_mid("table_rock"), 0.03)
	for n in 200:
		if w.map.hills.in_rock(rock):
			break
		rock = rock.lerp(_mid("table_rock"), 0.005)
	w.S.ground.clear()
	Shots.lay(w, rock, w._new_item("branch"))
	w._drop_at(rock, w._new_item("stone"))
	check(w.map.hills.in_rock(rock) and w.S.ground.size() == 2 and w.S.ground.all(func(g): return w.map.walkable(g.pos)),
		"what is thrown or dropped into rock lands where it can be picked up")


func _scenery() -> void:
	var bad := 0
	var in_front := 0
	for name in ROCKS:
		var box := _box(name).grow(100.0)
		var c0 := Vector2i((box.position / w.map.decor.CELL).floor())
		var c1 := Vector2i((box.end / w.map.decor.CELL).floor())
		for y in range(c0.y, c1.y + 1):
			for x in range(c0.x, c1.x + 1):
				var d: Dictionary = w.map.decor.cell(Vector2i(x, y))
				for list in [d.solids, d.young]:
					for tree in list:
						var p: Vector2 = tree[0]
						if w.map.hills.keeps_off(p):
							bad += 1
						elif not _in(_polys(name, "top"), p):
							for up in range(10, 101, 10):
								if w.map.hills.in_rock(p - Vector2(0, up)):
									in_front += 1
									break
				for list in [d.bits, d.mats]:
					for thing in list:
						if w.map.hills.keeps_off(thing[0]):
							bad += 1
	check(bad == 0, "no plant, rock or loose item on rock or slopes (%d)" % bad)
	check(in_front == 0, "no tree within 100 in front of a cliff (%d)" % in_front)
	var over := 0
	for name in ["table_rock", "rocky_hill", "soft_hill", "small_bank"]:
		for g in w.map.decor.grass.patches_in(_box(name)):
			for j in range(-9, 10):
				for i in range(-9, 10):
					var q: Vector2 = g.pos + Vector2(i * g.rx, j * g.ry) / 10.0
					if w.map.decor.grass.inside(g, q) and w.map.hills.keeps_off(q):
						over += 1
	check(over == 0, "no tall grass over rock, slopes or the bank (%d)" % over)


func _bot() -> void:
	var start: Vector2 = w.map.spawns[0]
	for i in w.map.spawns.size():
		if w.map.spawns[i].distance_to(_mid("table_rock")) < start.distance_to(_mid("table_rock")):
			start = w.map.spawns[i]
	var top: Vector2 = w.map.near_walkable(_mid("table_rock"))
	var path: PackedVector2Array = Route.new(w.map).path(start, top)
	check(path.size() > 1 and path[path.size() - 1].distance_to(top) < 60.0 and Array(path).all(func(p): return not w.map.hills.in_rock(p)),
		"a bot walks from the nearest start to the top of Table Rock")


func _old_save() -> void:
	var rock: Vector2 = _polys("table_rock", "blocked")[0][0].lerp(_mid("table_rock"), 0.03)
	for n in 200:
		if w.map.hills.in_rock(rock):
			break
		rock = rock.lerp(_mid("table_rock"), 0.005)
	var cost: Dictionary = w.Craft.parts(w, "campfire")
	w.S.builds.append({"id": w.S.next_id, "kind": "campfire", "pos": rock, "owner": "Ann", "done": true, "need": {}, "cost": cost.duplicate(),
		"paid": 0, "placed": w.S.time, "fuel": 0.0, "out": true})
	w.S.next_id += 1
	ann.pos = rock
	var far: Vector2 = w.map.test_ground
	w.S.ground.clear()
	w.S.ground.append({"id": w.S.next_id, "pos": far, "item": w._new_item("stone")})
	w.S.next_id += 1
	w.S.erase("hills")
	w._save()
	w.free()
	_world(false)
	var back: int = w.S.ground.filter(func(g): return g.pos.distance_to(rock) < 1500.0).size()
	var parts := 0
	for k in cost:
		parts += int(cost[k])
	check(not w.S.builds.any(func(b): return b.pos == rock) and back >= parts and parts > 0,
		"a build inside the new rock is taken down, its materials beside it (%d of %d)" % [back, parts])
	check(w.map.walkable(ann.pos) and not w.map.steep(ann.pos), "a survivor inside the new rock is set on free ground")
	check(w.S.ground.any(func(g): return g.pos == far), "what lay elsewhere stays where it was")
