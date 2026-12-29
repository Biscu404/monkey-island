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
	_starts()
	_respawns()
	_old_save()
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
	t.check(m.spawns.size() == 7 and m.spawns.all(func(s): return m.inside(s) and m.walkable(s) and m.area_at(s) != ""), "seven starts, each on walkable ground")
	var all: Array = []
	for i in 8:
		all.append(_join("P%d" % i, 200 + i))
	var near := all.all(func(p): return p.pos.distance_to(m.spawns[p.start]) < T.SECTOR_SPAWN_SPREAD * 2.0 and m.walkable(p.pos))
	var used := {}
	for p in all:
		used[p.start] = used.get(p.start, 0) + 1
	t.check(used.size() == 7 and used.values().max() <= 2, "eight first starts use all seven places, never more than two at one %s" % str(used))
	var apart := true
	for a in all:
		for b in all:
			apart = apart and (a == b or a.pos.distance_to(b.pos) >= T.SECTOR_SPAWN_APART)
	t.check(near and apart, "each stands by their own start, not on top of another")
	t.check(w.points["P0"] == 70, "a new survivor starts with 70 action points")
	for p in all:
		p.asleep = true
		p.peer = 0
	w.peer_names.clear()


## Walking times from every start, round the water and the rocks, and the host's "all together".
func _starts() -> void:
	var m = w.map
	const G := 96.0
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(Vector2i((m.bounds.position / G).floor()), Vector2i((m.bounds.size / G).ceil()))
	grid.cell_size = Vector2(G, G)
	grid.offset = Vector2(G, G) * 0.5
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for y in range(grid.region.position.y, grid.region.end.y):
		for x in range(grid.region.position.x, grid.region.end.x):
			var c := Vector2i(x, y)
			if not m.open_ground((Vector2(c) + Vector2(0.5, 0.5)) * G):
				grid.set_point_solid(c)
	var cell := func(p: Vector2) -> Vector2i:
		var at := Vector2i((p / G).floor())
		for r in 4:
			for dy in range(-r, r + 1):
				for dx in range(-r, r + 1):
					var c := at + Vector2i(dx, dy)
					if grid.is_in_boundsv(c) and not grid.is_point_solid(c):
						return c
		return at
	var water: Array = m.usable.filter(func(th): return th.use == "water").map(func(th): return th.stand)
	var food: Array = m.usable.filter(func(th): return th.has("key") and th.key.get_slice(":", 0) in ["berries", "fish"]).map(func(th): return th.stand)
	food.append_array(m.decor.palms_near(m.spawns[0], 100000.0).map(func(x): return x.pos).filter(func(x): return m.inside(x)))
	food.append_array(m.animal_homes.map(func(h): return h.pos))
	food.append(m.wreck)
	var walk := func(from: Vector2, spots: Array) -> float:
		var best := INF
		for to in spots:
			if from.distance_to(to) / T.MOVE_SPEED >= best:
				continue
			var path := grid.get_point_path(cell.call(from), cell.call(to))
			if path.is_empty():
				continue
			var length := 0.0
			for i in path.size() - 1:
				length += path[i].distance_to(path[i + 1])
			best = minf(best, length / T.MOVE_SPEED)
		return best
	for i in m.spawns.size():
		var from: Vector2 = m.spawns[i]
		var shore: Vector2 = m.near_walkable(m.lake_edge(from))
		var drink: float = walk.call(from, water + [shore])
		var eat: float = walk.call(from, food)
		t.check(drink <= 80.0 and eat <= 100.0, "start %d: water in %d s, food in %d s on foot" % [i + 1, int(minf(drink, 999.0)), int(minf(eat, 999.0))])
		t.check(w.S.ground.any(func(g): return g.item.type == "branch" and g.pos.distance_to(from) < 300.0) and w.S.ground.any(func(g): return g.item.type == "stone" and g.pos.distance_to(from) < 300.0), "start %d: a loose branch and stone in sight" % [i + 1])
	var sips := {"Grove spring": 4, "Ford 1": 6, "Crash Beach rain pool": 6}
	for spot in T.SECTOR_WATER:   # that each can be walked to is checked with every other spot, in _border
		var found: Array = m.usable.filter(func(th): return th.use == "water" and th.name == spot)
		t.check(found.size() == 1 and found[0].pos.distance_to(T.SECTOR_WATER[spot] * m.scale) < 300.0 and w.stock_cap(found[0].key) == sips[spot] * T.PORTIONS.water, "%s has moved and holds the same sips" % spot)
	w.S.together = true
	var same := true
	for i in 8:
		same = same and _join("T%d" % i, 400 + i).start == 0
	t.check(same, "all together: every first survivor on Crash Beach")
	w.S.together = false
	for i in 8:
		w.S.players.erase("T%d" % i)
		w.peer_names.erase(400 + i)


func _respawns() -> void:
	var m = w.map
	var ok := true
	for body in [m.spawns[0], m.spawns[4], m.spawns[6], m.spawns[2] + Vector2(3000, -2000), Vector2(9000, 11000) * m.scale]:
		var allowed: Array = range(m.spawns.size()).filter(func(i): return m.spawns[i].distance_to(body) >= T.RESPAWN_FROM_BODY)
		var got := {}
		for n in 200:
			got[w._start_away_from(body)] = true
		ok = ok and allowed.size() >= 2 and got.size() == allowed.size() and allowed.all(func(i): return got.has(i))
	t.check(ok, "after a death: never within %d of the body, and every start that far is used" % int(T.RESPAWN_FROM_BODY))
	var p := _join("Di", 500)
	p.pos = m.spawns[1]
	w._die(p, "test")
	w.respawn_at.clear()
	p = _join("Di", 500)
	t.check(p.pos.distance_to(m.spawns[1]) > T.RESPAWN_FROM_BODY - T.SECTOR_SPAWN_SPREAD * 2.0 and w.S.died_at.is_empty(), "the next survivor starts away from where the last one died")
	w.S.players.erase("Di")
	w.peer_names.erase(500)


## A sector 1 save from before the other starts.
func _old_save() -> void:
	var p: Dictionary = w.S.players["P0"]
	p.known = {"branch": true}
	p.erase("start")
	for k in ["together", "died_at", "starts_seeded"]:
		w.S.erase(k)
	w.S.stock.erase("water:South Beach rain pool")
	var before: int = w.S.ground.size()
	w._save()
	w.S = {}
	w._load_or_new()
	t.check(w.S.players["P0"].known.has("branch"), "an old save loads and its survivor keeps what they knew")
	t.check(w.stock_left("water:South Beach rain pool") == int(T.SECTOR_RAIN_POOL.sips * T.PORTIONS.water), "the new rain pool starts full")
	t.check(w.S.ground.size() == before + 12, "the six other starts get their branch and stone once")
	w._save()
	w.S = {}
	w._load_or_new()
	t.check(w.S.ground.size() == before + 12, "and not again")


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
	t.check(not names.has("Gulf shore") and names.has("Crash Beach rain pool") and names.has("Central Lake"), "only spots inside the sector are stocked")
	var all_in: bool = m.usable.all(func(th): return m.inside(th.stand))
	var keys: Array = m.stocks.keys().filter(func(k): return not k.begins_with("berries"))
	keys.sort()
	t.check(all_in and keys == ["fish:Central Lake", "fish:Hook Bay", "fish:West river mouth",
		"water:Central Lake", "water:Crash Beach rain pool", "water:Ford 1", "water:Grove spring", "water:Rivers", "water:South Beach rain pool"], "the sector's stocks: %s" % str(keys))
	var start: Vector2 = m.spawns[0]
	var near: Array = m.decor.bushes_near(start, 2000.0)
	t.check(near.size() >= 8 and m.decor.palms_near(start, 2000.0).size() >= 4, "palms and berry bushes within 12 seconds of the start (%d)" % near.size())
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
	for spot in [["on the start beach", m.spawns[0] + Vector2(300, 200)], ["by the rain pool", pool.pos + Vector2(150, 0)]]:
		var at: Vector2 = m.near_walkable(spot[1])
		p.pos = at + Vector2(0, 40)
		t.check(w.place_error(p, "campfire", at).begins_with("You can't build here"), "no building " + spot[0])
	var free: Vector2 = m.near_walkable(m.spawns[0] + Vector2(T.NO_BUILD_START + 250.0, 0))
	p.pos = free + Vector2(0, 40)
	t.check(not w.place_error(p, "campfire", free).begins_with("You can't build here"), "building is fine a little further off")
	t.check(m.spawns.all(func(s): return m.build_banned(s)), "no building at any start")
	var open: Array = m.usable.filter(func(th): return th.get("key", "") in T.SECTOR_OPEN_SPOTS)
	t.check(T.SECTOR_OPEN_SPOTS.all(func(k): return open.any(func(th): return th.key == k)) and open.all(func(th): return m.build_banned(th.pos)), "no building round the open water and food spots")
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
	# and from any river bank, out of one stock of its own
	var bank := Vector2.INF
	for band in m.rivers:
		for q in band.poly:
			for off in [Vector2(30, 0), Vector2(-30, 0), Vector2(0, 30), Vector2(0, -30)]:
				var at: Vector2 = q + off
				if bank == Vector2.INF and m.at_river(at) and not m.at_lake(at) and m.walkable(at) and w.find_target(at, p.name).get("id", 0) == -2:
					bank = at
	t.check(bank != Vector2.INF, "there is a river bank to drink from")
	if bank != Vector2.INF:
		p.pos = bank
		p.thirst = 20.0
		var river: int = w.stock_left(m.river_key)
		var lake_left: int = w.stock_left(m.lake_key)
		w._on_cmd(301, "interact", null)
		for i in int(T.TIME_SPRING / 0.02) + 5:
			w._simulate(0.02)
		t.check(p.thirst > 40.0 and w.stock_left(m.river_key) == river - 1 and w.stock_left(m.lake_key) == lake_left, "you can drink from a river bank")
		p.slots = [w._new_item("shell"), null]
		p.sel = 0
		p.pos = bank
		w._on_cmd(301, "interact", null)
		for i in int(T.TIME_SPRING / 0.02) + 5:
			w._simulate(0.02)
		t.check(p.slots[0] != null and p.slots[0].type == "shell_water", "you can fill a shell at a river")
		p.slots = [null, null]
	var out: Vector2 = m.spawns[0]
	var steps := 0
	while not m._is_sea(out) and steps < 2000:
		out.y += 10.0
		steps += 1
	t.check(not m.at_river(out), "the sea is not a river")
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
