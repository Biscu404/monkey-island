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


## Food grown in a tenth of a day from empty spots.
func _grown(n: int, asleep := false) -> float:
	_people(n, asleep)
	_empty_food()
	for i in 144:
		w._grow(60.0)
	return w.food_held()


# --- checks ---------------------------------------------------------------------

func _big_places() -> void:
	check(_keys("coconut").size() == 5 and _keys("berries").size() == 5 and _keys("fish").size() == 5, "big island: 5 coconut groves, 5 berry patches and 5 fishing places hold stock")
	check(_keys("water").size() == 11, "big island: all 11 planned drinking spots work (%d)" % _keys("water").size())
	var bushes := 0.0
	for k in _keys("berries"):
		bushes += w.map.stocks[k].portions
	check(bushes == 28 * T.PORTIONS.berries, "berry patches are sized by their planned bushes")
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
	var five := _grown(5)
	var thirty := _grown(30)
	check(absf(five / 5.0 - T.SUPPLY_SHARE * T.HUNGER_PER_DAY * 0.1) < 0.2, "5 survivors: food grows %d%% of what they burn (%.1f each)" % [roundi(T.SUPPLY_SHARE * 100), five / 5.0])
	check(absf(thirty / 30.0 - five / 5.0) < 0.2, "30 survivors get the same share each (%.1f)" % (thirty / 30.0))
	var sleeping := _grown(30, true)
	check(absf(sleeping - thirty * T.OFFLINE_RATE) < 1.0, "a sleeping survivor burns, and grows, a third as much")
	for n in [5, 30]:
		_people(n)
		_empty_food()
		for i in 24 * 6:
			w._grow(3600.0)
		var hold: float = T.SUPPLY_HOLD_DAYS * T.SUPPLY_SHARE * n * T.HUNGER_PER_DAY * (T.SUPPLY_PLAY_SHARE + (1.0 - T.SUPPLY_PLAY_SHARE) * T.OFFLINE_RATE)
		check(w.food_held() <= w.food_limit() + 0.5 and w.food_held() > w.food_limit() * 0.9, "%d survivors: the spots fill up to their limit and stop (%d of %d food)" % [n, w.food_held(), w.food_limit()])
		check(w.food_limit() >= hold - 0.5 and w.food_limit() <= maxf(hold, _floor()), "%d survivors: the limit is about a day and a half of food (%d)" % [n, w.food_limit()])
	# someone who hasn't played for more than 3 days stops counting
	_people(2, true)
	w.S.players.P1.seen = w.S.time - (T.SUPPLY_FORGET_DAYS + 0.1) * T.DAY
	check(w.supply_people() == 1, "a survivor gone for over 3 days stops counting")
	w.S.players = saved


## One portion at every spot (two crabs at their rocks): the least the island can hold.
func _floor() -> float:
	var out := 0.0
	for k in w.map.stocks:
		if w.map.stocks[k].res != "water":
			out += w.portion_food(k) * w._least(k)
	return out


func _small_places() -> void:
	for res in ["coconut", "berries", "fish", "water"]:
		check(not _keys(res).is_empty(), "the small test island has a %s spot" % res)
	for k in w.map.stocks:
		check(w.S.stock.get(k, 0.0) >= 1.0, "a new island starts with something at %s" % k)


func _picking() -> void:
	for res in [["palm", "coconut", "coconut"], ["berries", "berries", "berries"]]:
		var th := _thing(res[0])
		w.S.stock[th.key] = 2.0
		w.points["Ann"] = 7
		check(_press(th) == res[0], "E picks %s" % res[2])
		w._finish(ann)
		check(ann.slots[0] != null and ann.slots[0].type == res[1] and w.S.stock[th.key] == 1.0 and w.points["Ann"] == 7, "%s: one comes off the spot, free of points" % res[1])
		w.S.stock[th.key] = 0.9
		check(_press(th) == "", "%s: an empty spot gives nothing" % res[1])
		_people_back()
		w._grow(T.DAY * 0.5)
		check(w.S.stock[th.key] >= 1.0, "%s: an empty spot fills up again" % res[1])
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
	var k: String = _keys("berries")[0]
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
