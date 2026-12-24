extends RefCounted
## Sector 1: the border, the food count, the places you can't build and the start. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Bridge = preload("res://scripts/bridge.gd")

var t      # the selftest, for check()
var w


func run(tree) -> void:
	t = tree
	w = World.new()
	w.name = "SectorWorld"
	w.island_id = "sector1"
	w.setup_server("user://sector_check.save", 0.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://sector_check.save"))
	t.root.add_child(w)
	w.set_process(false)
	w.set_physics_process(false)
	_start()
	_border()
	_supply()
	_no_build()
	_bags_lake_smoke()
	_islet()
	w.queue_free()
	await t.process_frame


func _join(nm: String, peer: int) -> Dictionary:
	w._join_player(peer, nm, nm + "-key")
	return w.S.players[nm]


func _start() -> void:
	var m = w.map
	t.check(w.S.speed == T.SECTOR_SPEED and w.S.island == "sector1", "a new sector 1 island runs at x10")
	t.check(m.spawns.size() == 1 and m.area_at(m.spawns[0]) != "", "one start")
	var all: Array = []
	for i in 8:
		all.append(_join("P%d" % i, 200 + i))
	var near := all.all(func(p): return p.pos.distance_to(m.spawns[0]) < T.SECTOR_SPAWN_SPREAD * 2.0 and m.walkable(p.pos))
	var apart := true
	for a in all:
		for b in all:
			apart = apart and (a == b or a.pos.distance_to(b.pos) >= T.SECTOR_SPAWN_APART)
	t.check(near and apart, "eight survivors start on Crash Beach, spread out")
	t.check(w.points["P0"] == 70, "a new survivor starts with 70 action points")
	for p in all:
		p.asleep = true
		p.peer = 0
	w.peer_names.clear()


## Every place you can walk to from the start, on a 48-unit grid.
func _flood() -> Dictionary:
	var m = w.map
	const G := 48.0
	var first := Vector2i((m.spawns[0] / G).floor())
	var seen := {first: true}
	var todo: Array = [first]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			var p := (Vector2(n) + Vector2(0.5, 0.5)) * G
			if not seen.has(n) and m.open_ground(p):
				seen[n] = true
				todo.append(n)
	return seen


func _near_flood(seen: Dictionary, p: Vector2, within: float) -> bool:
	const G := 48.0
	var r := ceili(within / G)
	var c := Vector2i((p / G).floor())
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			var k := c + Vector2i(x, y)
			if seen.has(k) and ((Vector2(k) + Vector2(0.5, 0.5)) * G).distance_to(p) <= within:
				return true
	return false


func _border() -> void:
	var m = w.map
	# walking straight at the line, at many places along it (bridges and fords included), never gets across
	var crossed := Vector2.INF
	var tried := 0
	for i in m.border.size() - 1:
		var a: Vector2 = m.border[i]
		var b: Vector2 = m.border[i + 1]
		var n := int(a.distance_to(b) / 150.0)
		var out: Vector2 = (b - a).normalized().orthogonal()
		if m.inside((a + b) * 0.5 + out * 40.0):
			out = -out
		for k in n:
			var at := a.lerp(b, (k + 0.5) / n)
			var from := at - out * 60.0
			if not m.walkable(from):
				continue
			tried += 1
			var to: Vector2 = m.move(from, out * 200.0)
			if not m.inside(to):
				crossed = at / m.scale
	t.check(tried > 100 and crossed == Vector2.INF, "nobody walks across the border (%d places tried) %s" % [tried, "" if crossed == Vector2.INF else str(crossed)])
	t.check(not m.crossings.any(func(c): return c.name in ["Ford 1", "West Bridge"]), "no ford or bridge at the border")
	var seen := _flood()
	var out_of: Array = seen.keys().filter(func(k): return not m.inside((Vector2(k) + Vector2(0.5, 0.5)) * 48.0))
	t.check(out_of.is_empty(), "nothing outside the border is reachable from the start")
	var lost: Array = []
	for th in m.usable:
		if not _near_flood(seen, th.stand, T.INTERACT_RANGE + th.reach):
			lost.append(th.name)
	t.check(lost.is_empty(), "every food, water and bag spot can be walked to %s" % str(lost))
	for kind in T.SECTOR_LANDMARKS:
		var p: Vector2 = T.SECTOR_LANDMARKS[kind] * m.scale
		t.check(m.inside(p) and _near_flood(seen, p, 200.0), "the %s can be walked to" % kind.replace("_", " "))
	t.check(m.D.TRAILS.is_empty() and w.IslandMap.get_map("big").D.TRAILS.is_empty(), "no paths on the big island or in sector 1")


func _supply() -> void:
	var m = w.map
	var names: Array = m.usable.map(func(th): return th.name)
	t.check(not names.has("Gulf shore") and names.has("Crash Beach") and names.has("Southwest hook"), "only spots inside the sector are stocked")
	var all_in: bool = m.usable.all(func(th): return m.inside(th.stand))
	var keys: Array = m.stocks.keys().filter(func(k): return not (k.begins_with("coconut:Beach palm") or k.begins_with("berries:Beach berries") or k.begins_with("berries:Inland berries")))
	keys.sort()
	t.check(all_in and keys == ["berries:Big Berry Meadow", "chicken:Berry Meadow edge", "chicken:South Meadows", "coconut:Crash Beach", "coconut:Southwest hook", "crab:South beach", "crab:Southwest hook", "fish:Central Lake", "fish:Hook Bay", "fish:West river mouth",
		"water:Central Lake", "water:Crash Beach rain pool", "water:Ford 1", "water:Grove spring"], "the sector's stocks: %s" % str(keys))
	var start: Vector2 = m.spawns[0]
	var near: Array = m.usable.filter(func(th): return th.has("key") and th.use in ["palm", "berries"] and th.stand.distance_to(start) < 2000.0)
	t.check(near.size() >= 3, "a grove and two berry patches within 12 seconds of the start (%d)" % near.size())
	var west: Dictionary = m.usable.filter(func(th): return th.name == "West river mouth spot 1")[0]
	t.check(m.inside(west.pos) and not m.walkable_ground(west.pos) and m.open_ground(west.stand), "the West Bay fishing spot is in the water off a bank inside")
	var outside := 0
	for th in m.usable:
		for s in w.spots_near(th.stand, 900.0):
			outside += int(not m.inside(s.pos))
	for i in m.border.size() - 1:
		for s in w.spots_near(m.border[i].lerp(m.border[i + 1], 0.5), 700.0):
			outside += int(not m.inside(s.pos))
	t.check(outside == 0, "no material spot past the border")


func _no_build() -> void:
	var m = w.map
	var p := _join("Bo", 300)
	p.slots = [null, null]
	var pool: Dictionary = m.usable.filter(func(th): return th.name == "Crash Beach rain pool")[0]
	var palm: Dictionary = m.usable.filter(func(th): return th.name == "Crash Beach")[0]
	for spot in [["on the start beach", m.spawns[0] + Vector2(300, 200)], ["by the rain pool", pool.pos + Vector2(150, 0)], ["by the coconut palm", palm.pos + Vector2(0, 190)]]:
		var at: Vector2 = m.near_walkable(spot[1])
		p.pos = at + Vector2(0, 40)
		t.check(w.place_error(p, "campfire", at).begins_with("You can't build here"), "no building " + spot[0])
	var free: Vector2 = m.near_walkable(m.spawns[0] + Vector2(T.NO_BUILD_BEACH + 250.0, 0))
	p.pos = free + Vector2(0, 40)
	t.check(not w.place_error(p, "campfire", free).begins_with("You can't build here"), "building is fine a little further off")
	w.peer_names.erase(300)


func _bags_lake_smoke() -> void:
	var m = w.map
	var p := _join("Cy", 301)
	var got: Array = []
	for bag in m.bags:
		p.slots = [null, null]
		p.pos = bag.pos + Vector2(0, 30)
		w._on_cmd(301, "interact", null)
		var secs := 0.0
		while p.act != "" and secs < 10.0:
			w._simulate(0.02)
			secs += 0.02
		got.append(p.slots[0].type if p.slots[0] != null else "")
		t.check(absf(secs - T.TIME_SEARCH) < 0.1, "searching a bag takes %d s at x10 too" % int(T.TIME_SEARCH))
		p.slots = [null, null]
		w._on_cmd(301, "interact", null)
		t.check(p.act == "", "%s is empty the second time" % bag.name)
	got.sort()
	var want: Array = T.SECTOR_BAGS.values()
	want.sort()
	t.check(got == want, "each of the four bags gave its one thing: %s" % str(got))
	# drinking from the lake shore
	var shore := Vector2.INF
	for n in 40 * 400:   # walk up line after line until a bit of bank with nothing lying on it
		var at: Vector2 = Vector2(11000, 10200) * m.scale + Vector2((n / 400 - 20) * 40.0, -(n % 400) * 10.0)
		if m.at_lake(at) and m.walkable(at) and w.find_target(at, p.name).get("kind", "") == "water":
			shore = at
			break
	p.pos = shore
	p.thirst = 20.0
	var sips: int = w.stock_left(m.lake_key)
	w._on_cmd(301, "interact", null)
	for i in int(T.TIME_SPRING / 0.02) + 5:
		w._simulate(0.02)
	t.check(shore != Vector2.INF and p.thirst > 40.0 and w.stock_left(m.lake_key) == sips - 1, "you can drink from the lake shore")
	# a shell is filled at the shore too
	p.slots = [w._new_item("shell"), null]
	p.pos = shore
	w._on_cmd(301, "interact", null)
	for i in int(T.TIME_SPRING / 0.02) + 5:
		w._simulate(0.02)
	t.check(p.slots[0] != null and p.slots[0].type == "shell_water", "you can fill a shell at the lake shore")
	p.slots = [null, null]
	# smoke at the screen's edge
	w.S.builds.append({"id": 900, "kind": "campfire", "pos": m.spawns[0], "done": true, "out": false, "fuel": 1000.0, "owner": "Cy"})
	var size := Vector2(1280, 720)
	var near: Array = w.smoke_marks(size, m.spawns[0] + Vector2(2000, 0), 1.5)
	var far: Array = w.smoke_marks(size, m.spawns[0] + Vector2(9000, 0), 1.5)
	t.check(w.smoke_marks(size, m.spawns[0], 1.5).is_empty(), "no smoke mark for a fire on screen")
	t.check(near.size() == 1 and far.size() == 1 and near[0].alpha > far[0].alpha and near[0].at.x < 100.0, "smoke shows at the edge toward the fire and fades with distance")
	t.check(w.smoke_marks(size, m.spawns[0] + Vector2(T.SMOKE_RANGE + 100.0, 0), 1.5).is_empty(), "too far away: no smoke")
	w.S.builds.clear()


## The islet lies inside the sector, and a bridge from the south bank reaches it.
func _islet() -> void:
	var m = w.map
	var built := false
	for off in [0, 1, -1, 2, -2, 3, -3, 4, -4]:
		var at := Vector2(41383 + off * T.WALL_SIZE, 39000)
		while m.natural_ground(at) and at.y < 40000:
			at.y += 4.0
		var c: Vector2i = Bridge.cell(at)
		while not Bridge.wet(m, c):
			c.y += 1
		var water: Array[Vector2i] = []
		while Bridge.wet(m, c) and water.size() < 12:
			water.append(c)
			c.y += 1
		var bank := c
		water.reverse()
		w.deck.clear()
		if Bridge.place_error(w, Bridge.SUPPORT, bank) != "":
			continue
		Bridge.lay(w, bank, Bridge.SUPPORT)
		var ok := true
		for i in water.size():
			var kind: int = Bridge.SUPPORT if i == 3 else Bridge.PLANK
			ok = ok and Bridge.place_error(w, kind, water[i]) == ""
			Bridge.lay(w, water[i], kind)
		var shore_cell: Vector2i = water[-1] + Vector2i.UP   # the islet's own bank needs a support too, to step off
		ok = ok and Bridge.place_error(w, Bridge.SUPPORT, shore_cell) == ""
		Bridge.lay(w, shore_cell, Bridge.SUPPORT)
		var pos := Bridge.centre(bank)
		for i in (water.size() + 2) * 4:
			pos = m.move(pos, Vector2(0, -T.WALL_SIZE / 4.0))
		if ok and m.on_islet(pos) and m.inside(pos):
			built = true
			break
	t.check(built, "a bridge inside sector 1 reaches the islet")
	w.deck.clear()
