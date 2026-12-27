extends RefCounted
## The food supply, the food and water spots, fishing a spot empty and hunger while offline. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_food.save"

var t          # the self-test (check)
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_world("big")
	_big_places()
	_supply()
	_close()
	_world("small")
	_small_places()
	_picking()
	_water()
	_fishing()
	_offline()
	_saving()
	_close()
	_world("sector1")
	_bushes()
	_close()


func _world(which: String) -> void:
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = which
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)   # time moves only when a check says so
	ann = w.S.players["Ann"]


func _close() -> void:
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# --- helpers -------------------------------------------------------------------

func _keys(res: String) -> Array:
	return w.map.stocks.keys().filter(func(k): return w.map.stocks[k].res == res)


func _thing(use: String, key := "") -> Dictionary:
	for th in w.map.usable:
		if th.use == use and (key == "" or th.key == key):
			return th
	return {}


## Ann stands at a spot with empty hands and presses E. Returns what she started doing.
func _press(th: Dictionary) -> String:
	ann.pos = th.stand
	ann.act = ""
	ann.slots = [null, null]
	ann.sel = 0
	if th.use == "fish":   # casting takes a rod in the selected slot
		ann.slots = [null, {"type": "fishing_rod", "born": w.S.time, "uses": 999}]
		ann.sel = 1
	w.S.ground.clear()
	w.S.picked.clear()
	for m in w.spots_near(th.stand, T.INTERACT_RANGE):   # a material lying there must not steal the E
		w.S.picked[m.key] = w.S.time
	w._on_cmd(1, "interact", 0)
	return ann.act


## Makes `n` survivors, all awake or all asleep, and nothing else counts.
func _people(n: int, asleep := false) -> void:
	w.S.players.clear()
	for i in n:
		w.S.players["P%d" % i] = {"name": "P%d" % i, "asleep": asleep, "seen": w.S.time}


func _empty_food() -> void:
	for k in w.S.stock:
		if w.map.stocks[k].res != "water":
			w.S.stock[k] = 0.0


# --- checks ---------------------------------------------------------------------

func _big_places() -> void:
	check(_keys("coconut").is_empty() and _keys("berries").is_empty() and _keys("fish").size() == 5, "big island: the planned food places, and no coconut or berry stocks")
	check(w.map.spawns.all(func(s): return not w.map.decor.palms_near(s, 2500.0).is_empty()), "there are palms near every start")
	check(_keys("water").size() == 11, "big island: all 11 planned drinking spots work (%d)" % _keys("water").size())
	check(w.map.usable.filter(func(th): return th.use == "fish").size() == 10, "all 10 planned fishing spots can be fished")
	var stuck: Array = []
	for th in w.map.usable:
		if th.has("key") and not w.map.walkable(th.stand):
			stuck.append(th.name)
	check(stuck.is_empty(), "you can stand at every food and water spot %s" % str(stuck))
	var wrong: Array = []
	for th in w.map.usable:
		if th.has("key") and w.find_target(th.stand).get("kind", "") != th.use:
			wrong.append(th.name)
	check(wrong.is_empty(), "E at every spot finds that spot %s" % str(wrong))


func _supply() -> void:
	var saved: Dictionary = w.S.players.duplicate()
	for n in [1, 30]:
		_people(n)
		_empty_food()
		for i in 3:
			w._grow(3600.0)
		var half: float = w.food_held()
		for i in 3:
			w._grow(3600.0)
		var all := 0.0
		for k in w.map.stocks:
			if w.map.stocks[k].res != "water":
				all += w.stock_cap(k) * w.portion_food(k)
		check(absf(half - all * 0.5) < 1.0 and absf(w.food_held() - all) < 1.0, "%d survivors: empty food spots are half full after 3 hours and full after 6 (%d food)" % [n, w.food_held()])
	w.S.players = saved


func _small_places() -> void:
	for res in ["fish", "water"]:
		check(not _keys(res).is_empty(), "the small test island has a %s spot" % res)
	for k in w.map.stocks:
		check(w.S.stock.get(k, 0.0) >= 1.0, "a new island starts with something at %s" % k)


func _picking() -> void:
	check(T.ITEMS.coconut.food == 20.0 and T.ITEMS.berries.food == 10.0 and T.ITEMS.berries.spoil_days == 2.0, "coconut 20 food, berries 10 food that spoils after 2 days")


func _people_back() -> void:
	w.S.players = {"Ann": ann}
	ann.asleep = false


func _water() -> void:
	var th := _thing("water")
	var k: String = th.key
	var cap: float = w.stock_cap(k)
	w.S.stock[k] = cap
	w.points["Ann"] = 7
	ann.thirst = 20.0
	check(_press(th) == "water", "E drinks at a water spot")
	w._finish(ann)
	check(ann.thirst == 20.0 + T.SPRING_SIP and w.S.stock[k] == cap - 1.0 and w.points["Ann"] == 7, "a sip is 25 water, free of points")
	w.S.stock[k] = 0.0
	check(_press(th) == "", "a dry spot gives nothing")
	var food: float = w.food_held()
	for i in 3:
		w._grow(3600.0)
	check(absf(w.S.stock[k] - cap * 0.5) < 0.01, "half full after 3 hours")
	for i in 3:
		w._grow(3600.0)
	check(absf(w.S.stock[k] - cap) < 0.01, "full again after about 6 hours")
	check(w.food_held() >= food, "drinking water is not part of the food supply")


func _fishing() -> void:
	var th := _thing("fish")
	var k: String = th.key
	w.set_ap(true, 6)
	w.S.stock[k] = 0.0
	w.points["Ann"] = 7
	check(_press(th) == "" and w.points["Ann"] == 7, "a fished-out spot can't be cast at, and costs nothing")
	w.S.stock[k] = 1.0
	check(_press(th) == "fish", "a spot with a fish can be cast at")
	w.S.stock[k] = 0.0   # someone else caught it during the cast
	w._finish(ann)
	check(ann.slots[0] == null and w.points["Ann"] == 7, "fished out mid-cast: no fish and no point")
	w.S.stock[k] = 40.0
	var casts := 0
	while ann.slots[0] == null and casts < 60:
		if ann.act == "":
			_press(th)
		w._finish(ann)
		w.points["Ann"] = 7
		casts += 1
	var taken: float = 40.0 - w.S.stock[k]
	check(ann.slots[0] != null and taken == (2.0 if ann.slots[0].type == "big_fish" else 1.0), "a catch takes a fish out of the spot")


func _offline() -> void:
	_people_back()
	w._join_player(41, "Zed")
	var zed: Dictionary = w.S.players["Zed"]
	zed.asleep = true
	zed.peer = 0
	zed.hunger = 70.0
	zed.thirst = 70.0
	zed.hp = 55.0
	w._tick_player(zed, 1.0, T.DAY * 0.3)
	check(absf(zed.hunger - (70.0 - T.HUNGER_PER_DAY * 0.1)) < 0.01 and absf(zed.thirst - (70.0 - T.THIRST_PER_DAY * 0.1)) < 0.01, "offline, hunger and thirst drop at a third of the speed")
	w._tick_player(zed, 1.0, T.DAY * 30.0)
	check(zed.hunger == T.OFFLINE_FLOOR and zed.thirst == T.OFFLINE_FLOOR, "they stop at 10")
	check(w.S.players.has("Zed") and zed.hp == 55.0, "nobody dies of them while offline")
	zed.hunger = 4.0
	w._tick_player(zed, 1.0, T.DAY)
	check(zed.hunger == 4.0, "a bar already under 10 stays where it was")
	w.S.players.erase("Zed")


func _saving() -> void:
	var k: String = _keys("fish")[0]
	w.S.stock[k] = 3.5
	w._save()
	w.S = {}
	w._load_or_new()
	check(absf(w.S.stock[k] - 3.5) < 0.001, "what is left at a spot is saved")
	w.S.erase("stock")
	w._save()
	w.S = {}
	w._load_or_new()
	check(w.S.has("stock") and w.S.stock.size() == w.map.stocks.size() and w.S.stock[k] >= 1.0, "an island saved before this update gets stocked spots")


# --- berry bushes ----------------------------------------------------------------

func _all_bushes() -> Array:
	var out: Array = []
	var box := Rect2(w.map.sector[0], Vector2.ZERO)
	for p in w.map.sector:
		box = box.expand(p)
	var decor = w.map.decor
	decor.ask(box)   # on the other threads: one at a time takes minutes
	decor.finish()
	for d in decor._cells_in(box):
		out.append_array(d.get("bushes", []))
	return out


func _bushes() -> void:
	var map = w.map
	var all := _all_bushes()
	var areas := {}
	for b in all:
		areas[map.zones.area(b[0])] = areas.get(map.zones.area(b[0]), 0) + 1
	print("    bushes: %d %s" % [all.size(), areas])
	check(all.size() >= 1800 and all.size() <= 2800, "sector 1 has %d berry bushes" % all.size())
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var tries := 0
	var fed := 0
	var dry := ["Boulder Fields", "White Sands", "Crab Rocks"]
	while tries < 200:
		var p: Vector2 = map.bounds.position + Vector2(rng.randf(), rng.randf()) * map.bounds.size
		if map.decor.ground_at(p) in ["", "ridge"] or not map.wild_ground(p) or map.zones.shown_sand(p) or map.zones.burnt(p) or map.zones.area(p) in dry or map.steep(p):
			continue
		tries += 1
		if all.any(func(b): return p.distance_to(b[0]) < 1400.0):
			fed += 1
	check(fed >= 180, "a bush within 1400 of %d of 200 grass places" % fed)
	var bad: Array = []
	for b in all:
		var p: Vector2 = b[0]
		var d: Dictionary = map.decor.cell(map.decor._cell_of(p))
		if map.zones.shown_sand(p) or map.is_water(p) or map.zones.burnt(p) or map.steep(p) or map.decor.near_crossing(p, 0.0) or map.decor._in_tree(d, p, 8.0):
			bad.append(p)
	check(bad.is_empty(), "no bush on sand, water, burnt ground, a slope, a crossing or a trunk %s" % str(bad.slice(0, 5)))
	var again = w.map.decor.get_script().new(map)
	check(all.all(func(b): return again.bush_cap(Vector2i(b[0])) == b[1]), "a second screen grows the same bushes with the same handfuls")

	var near: Array = map.decor.bushes_near(map.spawns[0], 4000.0)
	var b: Dictionary = near[0]
	var other: Dictionary = near[1]
	ann.pos = b.pos
	ann.slots = [null, null]
	var had: int = w.berries_on(b.key)
	check(had == b.cap and w.find_target(b.pos).get("key") == b.key, "E at a bush finds that bush")
	ann.act_target = w.find_target(b.pos)
	ann.act = "berries"
	w._finish(ann)
	check(ann.slots[0] != null and ann.slots[0].type == "berries" and w.berries_on(b.key) == had - 1 and w.berries_on(other.key) == other.cap, "one handful off that bush only")
	while w.berries_on(b.key) > 0:
		w.take_coconut(b.key)
	w._save()
	w.S = {}
	w._load_or_new()
	check(w.berries_on(b.key) == 0, "a bare bush is saved")
	w.coco = w.S.coco.duplicate(true)
	check(w.coco.has(b.key), "and is in what a joiner is sent")
	w.S.time += T.FOOD_REFILL_HOURS * 3600.0 / b.cap + 1.0
	check(w.berries_on(b.key) == 1, "one handful is back first")
	w.S.time += T.FOOD_REFILL_HOURS * 3600.0
	w._refill_palms()
	check(w.berries_on(b.key) == b.cap and not w.S.coco.has(b.key), "full after its hours, and forgotten")
	w.S.stashes.append({"id": 999, "kind": "leaf_stash", "pos": b.pos + Vector2(20, 0), "owner": "Ann", "items": []})
	check(w.bush_hidden(b.pos) and w.find_target(b.pos).get("key") != b.key, "a stash on it hides the bush")
	w.S.stashes.pop_back()
	check(not w.bush_hidden(b.pos) and w.find_target(b.pos).get("key") == b.key, "and it comes back")
