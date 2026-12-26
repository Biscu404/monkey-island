extends RefCounted
## Materials, building, the campfire, cooking, breaking and saving them. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Plants = preload("res://scripts/plants.gd")

const SAVE := "user://selftest_materials.save"
const MATS := ["branch", "stone", "palm_leaf", "vine", "moss", "dry_grass"]

var t          # the self-test (check, sim)
var w
var ann: Dictionary
var bob: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)   # time moves only when a check says so
	w._join_player(61, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 0
	_picking()
	_amounts()
	_building()
	_stash()
	_wall()
	_fire()
	_cooking()
	_breaking()
	_saving()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	_big_island()


# --- helpers -------------------------------------------------------------------

func _reset() -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.S.picked.clear()
	w.S.fx.clear()
	w.map.walls.clear()
	for p in [ann, bob]:
		p.act = ""
		p.cs = ""
		p.slots = [null, null]
		p.sel = 0
		p.stash = 0
		p.asleep = false
		p.down = false
		p.input = Vector2.ZERO
		p.hp = 100.0
		p.hunger = 70.0
		p.thirst = 70.0
		w.points[p.name] = 40
	w.set_ap(true, 6)
	w.S.speed = 1.0
	ann.pos = w.map.test_ground
	bob.pos = w.map.test_ground + Vector2(0, 40)


func _item(kind: String) -> Dictionary:
	return {"type": kind, "born": w.S.time}


func _interact(peer: int, p: Dictionary) -> String:
	w._on_cmd(peer, "interact", 0)
	var did: String = p.act
	if did != "":
		w._finish(p)
	return did


## The nearest ready spot of a material to the spawn.
func _spot(kind: String) -> Dictionary:
	var best := {}
	for s in w.spots_near(w.map.spawns[0], 1300.0):
		if s.item == kind and s.ready and (best.is_empty() or s.pos.distance_to(w.map.spawns[0]) < best.pos.distance_to(w.map.spawns[0])):
			best = s
	return best


## Places an outline 60 units east of Ann and returns it ({} if refused).
func _place(kind: String, off := Vector2(60, 0)) -> Dictionary:
	var n: int = w.S.builds.size()
	w._on_build(1, kind, ann.pos + off)
	return w.S.builds[-1] if w.S.builds.size() > n else {}


## Puts every material an outline still needs into it, by Ann.
func _fill(b: Dictionary) -> void:
	var guard := 0
	while not b.is_empty() and not b.done and guard < 20:
		guard += 1
		for k in b.need:
			if b.need[k] > 0:
				ann.slots = [_item(k), null]
				ann.sel = 0
				break
		ann.pos = b.pos + Vector2(-40, 0)
		_interact(1, ann)


# --- the checks ----------------------------------------------------------------

func _picking() -> void:
	_reset()
	for k in MATS:
		check(T.ITEMS.has(k) and T.ITEMS[k].food == 0.0 and T.ITEMS[k].water == 0.0 and T.ITEMS[k].spoil_days == 0.0, "%s is an item you can't eat and that doesn't rot" % k)
		var s := _spot(k)
		check(not s.is_empty(), "%s can be found within 10 s of the small island's spawn" % k)
		if s.is_empty():
			continue
		check(w.map.walkable(s.pos), "you can stand where the %s is" % k)
		ann.pos = s.pos
		ann.slots = [null, null]
		var stock: Dictionary = w.S.stock.duplicate()
		w._on_cmd(1, "interact", 0)
		check(ann.act == "gather" and ann.act_len >= 2.0 and ann.act_len <= 4.0, "picking up %s takes 2 to 4 s, with a bar (%s)" % [k, ann.act])
		if ann.act != "gather":
			continue
		Plants.roll_override = 0.99   # no strange seed, which would fill the second slot
		w._finish(ann)
		Plants.roll_override = -1.0
		check(ann.slots[0] != null and ann.slots[0].type == k and ann.slots[1] == null, "one %s in one slot" % k)
		check(w.points["Ann"] == 40, "picking up %s costs no action points" % k)
		check(w.spots_near(s.pos, 5.0).all(func(x): return not x.ready), "a picked %s spot is empty" % k)
		if k == "palm_leaf":
			check(w.S.stock == stock, "pulling a palm leaf leaves the coconuts")

	# two players at one spot: only one gets it
	_reset()
	var s := _spot("stone")
	ann.pos = s.pos
	bob.pos = s.pos
	w._on_cmd(1, "interact", 0)
	w._on_cmd(61, "interact", 0)
	w._finish(ann)
	w._finish(bob)
	check(ann.slots[0] != null and bob.slots[0] == null, "a spot gives one thing, to whoever finishes first")

	_reset()
	ann.pos = s.pos
	ann.slots = [_item("can"), _item("can")]
	w._on_cmd(1, "interact", 0)
	check(ann.act != "gather", "full hands can't pick anything up")


func _amounts() -> void:
	_reset()
	var s := _spot("branch")
	ann.pos = s.pos
	_interact(1, ann)
	var half := T.DAY * T.MAT_REGROW_DAYS
	w.S.time += half - 60.0
	check(not w.spots_near(s.pos, 5.0)[0].ready, "not grown back just before half a day")
	w.S.time += 120.0
	check(w.spots_near(s.pos, 5.0)[0].ready, "grown back after half a game day")
	check(is_equal_approx(T.MAT_REGROW_DAYS, 0.5), "spots grow back in half a day")

	var count := func() -> int:
		return w.spots_near(w.map.spawns[0], 2000.0).filter(func(x): return x.ready).size()
	var two: int = count.call()
	bob.asleep = true
	var one: int = count.call()
	bob.asleep = false
	for i in 5:
		w._join_player(80 + i, "Extra%d" % i)
		w.S.players["Extra%d" % i].peer = 0
	var seven: int = count.call()
	for i in 5:
		w.S.players.erase("Extra%d" % i)
		w.peer_names.erase(80 + i)
	check(one > 0 and two > one and seven > two, "more players, more to pick up: %d / %d / %d" % [one, two, seven])


func _building() -> void:
	_reset()
	check(T.BUILDS.campfire.cost == {"branch": 2, "stone": 2} and T.BUILDS.campfire.points == 2, "campfire: 2 branches, 2 stones, 2 points")
	check(T.BUILDS.leaf_stash.cost == {"palm_leaf": 2} and T.BUILDS.leaf_stash.points == 1, "leaf stash: 2 palm leaves, 1 point")
	check(T.BUILDS.leaf_wall.cost == {"branch": 2, "vine": 1, "moss": 1, "palm_leaf": 1} and T.BUILDS.leaf_wall.points == 1, "leaf wall: 2 branches, vine, moss, palm leaf, 1 point")

	w.points["Ann"] = 1
	check(_place("campfire").is_empty() and w.points["Ann"] == 1, "not enough points: no outline")
	w.points["Ann"] = 40
	check(_place("campfire", Vector2(T.BUILD_REACH + 60.0, 0)).is_empty(), "too far away to place")
	var b := _place("campfire")
	check(not b.is_empty() and not b.done and w.points["Ann"] == 38, "placing the outline pays the points")
	check(_place("campfire").is_empty() and w.points["Ann"] == 38, "nothing can be built on top of it")

	# Bob adds to Ann's outline; nobody takes anything back
	bob.pos = b.pos + Vector2(0, 40)
	bob.slots = [_item("can"), _item("stone")]
	check(_interact(61, bob) == "add" and bob.slots[1] == null and bob.slots[0] != null and b.need.stone == 1, "anyone can add: the needed item goes in, the rest stays in hand")
	check(w.points["Bob"] == 40, "adding costs nothing")
	bob.slots = [null, null]
	_interact(61, bob)
	check(bob.slots == [null, null] and b.need.stone == 1, "nothing can be taken out of an outline")

	# both bring the last stone: the second keeps theirs
	ann.pos = b.pos + Vector2(-40, 0)
	ann.slots = [_item("stone"), null]
	bob.slots = [_item("stone"), null]
	w._on_cmd(1, "interact", 0)
	w._on_cmd(61, "interact", 0)
	w._finish(ann)
	w._finish(bob)
	check(b.need.stone == 0 and ann.slots[0] == null and bob.slots[0] != null, "two players on one outline: no material is wasted")
	_fill(b)
	check(b.done, "it is built when everything is in")

	_reset()
	w.set_ap(false, 6)
	w.points["Ann"] = 0
	check(not _place("campfire").is_empty() and w.points["Ann"] == 0, "real time: building needs no points")


func _stash() -> void:
	_reset()
	var b := _place("leaf_stash")
	check(not b.is_empty() and w.points["Ann"] == 39, "leaf stash outline: 1 point")
	check(_place("leaf_stash", Vector2(-60, -30)).is_empty(), "one stash each, outline included")
	bob.pos = b.pos + Vector2(0, 30)
	bob.slots = [_item("palm_leaf"), null]
	_interact(61, bob)
	_fill(b)
	check(w.S.stashes.size() == 1 and w.S.builds.is_empty() and w.S.stashes[0].owner == "Ann", "two palm leaves make Ann's stash, even with Bob's help")
	ann.pos = w.S.stashes[0].pos + Vector2(-20, 0)
	ann.slots = [_item("can"), null]
	w._on_cmd(1, "store", 0)
	w._finish(ann)
	bob.pos = w.S.stashes[0].pos + Vector2(20, 0)
	bob.slots = [null, null]
	_interact(61, bob)
	check(bob.slots[0] != null and bob.slots[0].type == "can", "the stash stores and can be robbed, as before")
	w._on_cmd(1, "finish", 0)
	check(ann.act != "break", "a leaf stash can't be broken")


func _wall() -> void:
	_reset()
	var b := _place("leaf_wall")
	check(not b.is_empty() and w.map.walkable(b.pos), "an unfinished wall doesn't block")
	bob.pos = b.pos
	for k in ["branch", "branch", "vine", "moss"]:
		ann.pos = b.pos + Vector2(-40, 0)
		ann.slots = [_item(k), null]
		_interact(1, ann)
	ann.slots = [_item("palm_leaf"), null]
	_interact(1, ann)
	check(not b.done and ann.slots[0] != null, "a wall can't be finished on top of someone")
	bob.pos = w.map.test_ground + Vector2(0, 200)
	_fill(b)
	check(b.done and not w.map.walkable(b.pos), "a finished wall blocks walking")
	var from: Vector2 = b.pos + Vector2(-60, 0)
	check(w.map.move(from, Vector2(120, 0)).x < b.pos.x - 10.0, "you stop at the wall")

	# a line of walls leaves no gap
	ann.pos = b.pos + Vector2(-50, 0)
	var line := [b]
	for i in [1, 2]:
		var n := _place("leaf_wall", b.pos + Vector2(0, T.WALL_SIZE * i) - ann.pos)
		check(not n.is_empty() and is_equal_approx(n.pos.x, b.pos.x), "walls line up (%d)" % i)
		_fill(n)
		line.append(n)
		ann.pos = b.pos + Vector2(-50, 0)
	var open := false
	for y in range(0, int(T.WALL_SIZE * 2) + 1, 3):
		var at: Vector2 = b.pos + Vector2(-60, y)
		if w.map.move(at, Vector2(120, 0)).x > b.pos.x:
			open = true
	check(line.size() == 3 and not open, "a line of walls has no gap")


func _fire() -> void:
	_reset()
	var b := _place("campfire")
	_fill(b)
	var branch: float = T.FUEL.branch
	check(is_equal_approx(branch, 60.0), "a branch burns 60 seconds")
	check(b.out and is_equal_approx(b.fuel, 2.0 * branch), "a new fire has its two branches laid and is not lit yet")
	b.out = false   # lighting is checked in fire_checks.gd
	w._burn(branch)
	check(w.fire_lit(b) and is_equal_approx(b.fuel, branch), "one branch burned in 60 seconds")
	bob.pos = b.pos + Vector2(30, 0)
	bob.slots = [_item("branch"), null]
	_interact(61, bob)
	check(bob.slots[0] == null and is_equal_approx(b.fuel, 2.0 * branch), "anyone can add a branch")
	w._burn(2.0 * branch + 1.0)
	w._burn(T.EMBER_SECS)   # past the embers, where a branch would bring it back
	check(not w.fire_lit(b), "no wood left: the fire goes out")
	bob.slots = [_item("dry_grass"), null]
	_interact(61, bob)
	check(not w.fire_lit(b) and bob.slots[0] != null, "dry grass alone lights nothing without a branch on the fire")
	bob.slots = [_item("branch"), null]
	_interact(61, bob)
	check(not w.fire_lit(b) and bob.slots[0] == null, "a branch on a dead fire doesn't light it")
	bob.slots = [_item("fire_bow"), _item("tinder")]
	_interact(61, bob)
	_interact(61, bob)
	check(w.fire_lit(b) and bob.slots[1] == null, "tinder and a fire bow light it again")
	w.S.speed = 60.0
	var fuel: float = b.fuel
	w._simulate(1.0)
	check(is_equal_approx(fuel - b.fuel, 1.0), "fires burn in real seconds, whatever the island's time speed")


func _cooking() -> void:
	_reset()
	check(is_equal_approx(T.ITEMS.cooked_fish.food, 25.0) and is_equal_approx(T.ITEMS.fish.food, 0.7 * T.ITEMS.cooked_fish.food), "cooked fish feeds 25, raw 70% of that")
	check(is_equal_approx(T.ITEMS.big_fish.food, 0.7 * T.ITEMS.cooked_big_fish.food), "the same for a big fish")
	var b := _place("campfire")
	_fill(b)
	b.out = false
	ann.pos = b.pos + Vector2(-30, 0)
	ann.slots = [_item("fish"), null]
	var born: float = ann.slots[0].born
	ann.slots[0]["keep"] = 1.25
	check(_interact(1, ann) == "cook" and ann.slots[0].type == "cooked_fish", "you can cook a fish on a fire")
	check(ann.slots[0].born == born and ann.slots[0].keep == 1.25, "cooking doesn't change how long it keeps")
	ann.hunger = 40.0
	w._on_cmd(1, "slot", 0)
	w._finish(ann)
	check(is_equal_approx(ann.hunger, 65.0), "eating the cooked fish")
	ann.slots = [_item("big_fish"), null]
	_interact(1, ann)
	check(ann.slots[0].type == "cooked_big_fish", "big fish cook too")
	w._burn(b.fuel + 1.0)
	ann.slots = [_item("fish"), null]
	_interact(1, ann)
	check(ann.slots[0].type == "fish", "a dead fire cooks nothing")


func _breaking() -> void:
	for kind in ["campfire", "leaf_wall"]:
		_reset()
		var b := _place(kind)
		_fill(b)
		ann.pos = b.pos + Vector2(-35, 0)
		ann.slots = [null, null]
		w.S.ground.clear()
		w.points["Ann"] = 0
		w._on_cmd(1, "finish", 0)
		check(ann.act == "break" and is_equal_approx(ann.act_len, T.TIME_BREAK) and T.TIME_BREAK >= 5.0, "breaking a %s by hand is slow" % kind)
		for i in int(2.0 / 0.02):
			w._simulate(0.02)
		check(w.S.fx.any(func(f): return f.kind == "crack"), "and loud")
		w._finish(ann)
		var total := 0
		for k in T.BUILDS[kind].cost:
			total += T.BUILDS[kind].cost[k]
		check(w.S.builds.is_empty() and w.S.ground.size() == total / 2, "half the materials drop (%d of %d)" % [w.S.ground.size(), total])
		check(w.points["Ann"] == 0 and (kind != "leaf_wall" or w.map.walkable(b.pos)), "breaking costs nothing and the way is open")

	# an outline with nothing in it can be taken away by whoever placed it, and only then
	_reset()
	var b := _place("leaf_wall")
	bob.pos = b.pos + Vector2(35, 0)
	w._on_cmd(61, "finish", 0)
	check(bob.act != "break", "someone else can't remove your outline")
	ann.pos = b.pos + Vector2(-35, 0)
	w._on_cmd(1, "finish", 0)
	w._finish(ann)
	check(w.S.builds.is_empty() and w.S.ground.is_empty(), "you can remove your own empty outline")


func _saving() -> void:
	_reset()
	var fire := _place("campfire")
	_fill(fire)
	ann.pos = w.map.test_ground
	var wall := _place("leaf_wall", Vector2(0, -60))
	_fill(wall)
	ann.pos = w.map.test_ground
	var half := _place("leaf_wall", Vector2(0, 70))
	ann.slots = [_item("moss"), null]
	ann.pos = half.pos + Vector2(-30, 0)
	_interact(1, ann)
	var s := _spot("stone")
	ann.pos = s.pos
	ann.slots = [null, null]
	_interact(1, ann)
	w._save()
	w.map.walls.clear()
	w._load_or_new()
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	var kinds: Array = w.S.builds.map(func(b): return [b.kind, b.done])
	check(kinds == [["campfire", true], ["leaf_wall", true], ["leaf_wall", false]], "builds are saved with the world")
	check(w.S.builds[2].need.moss == 0 and w.S.builds[0].fuel > 0.0, "with what was put in and the fuel left")
	check(not w.map.walkable(w.S.builds[1].pos), "a saved wall still blocks")
	check(w.spots_near(s.pos, 5.0).all(func(x): return not x.ready), "picked spots stay picked")

	var old: Dictionary = str_to_var(FileAccess.get_file_as_string(SAVE))
	old.erase("builds")
	old.erase("picked")
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(var_to_str(old))
	f.close()
	w._load_or_new()
	check(w.S.builds.is_empty() and w.S.picked.is_empty(), "a save from before building loads fine")


## One survivor, fresh island: the four common materials within 30 s of every beach, vines and moss in the nearest forest.
func _big_island() -> void:
	var b = World.new()
	b.setup(true, "Solo", false)
	b.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(b)
	b.set_physics_process(false)
	var reach := T.MOVE_SPEED * 23.0   # in a straight line: 30 s of walking allows for going round things
	for i in b.map.spawns.size():
		var at: Vector2 = b.map.spawns[i]
		var n := {}
		for s in b.spots_near(at, reach):
			if s.ready:
				n[s.item] = n.get(s.item, 0) + 1
		var ok := true
		for k in ["branch", "stone", "palm_leaf", "dry_grass"]:
			ok = ok and n.get(k, 0) >= 3
		check(ok, "beach S%d has branches, stone, palm leaves and dry grass close by %s" % [i + 1, n])
		# the nearest forest, from its closest edge
		var edge := Vector2.INF
		for flat in b.map.D.FORESTS:
			var poly: PackedVector2Array = b.map._poly(flat)
			for j in poly.size():
				var q := Geometry2D.get_closest_point_to_segment(at, poly[j], poly[(j + 1) % poly.size()])
				if q.distance_to(at) < edge.distance_to(at):
					edge = q
		var deep := {}
		for s in b.spots_near(edge, 2500.0):
			if s.ready:
				deep[s.item] = deep.get(s.item, 0) + 1
		check(deep.get("vine", 0) >= 3 and deep.get("moss", 0) >= 3, "S%d's nearest forest has vines and moss (%d, %d)" % [i + 1, deep.get("vine", 0), deep.get("moss", 0)])
	b.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
