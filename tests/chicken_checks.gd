extends RefCounted
## Carrying sleeping chickens home, the pen, petting and eggs. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Animals = preload("res://scripts/animals.gd")
const Chickens = preload("res://scripts/chickens.gd")
const Night = preload("res://scripts/night.gd")
const Fire = preload("res://scripts/fire.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_chickens.save"

var t
var w
var ann: Dictionary
var bob: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_world()
	_wild()
	_carrying()
	_jumping()
	_loose()
	_close()
	_world()
	_pen()
	_mornings()
	_petting()
	_eggs()
	_alarm()
	_breaking()
	_close()


func _world() -> void:
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)
	w._join_player(99, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 0
	bob.pos = ann.pos + Vector2(3000, 0)


func _close() -> void:
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# --- helpers ---------------------------------------------------------------------

func _sky(name: String) -> void:
	Night.jump(w.S, name)
	w.S["hen_look"] = Night.look(w.S)


func _still(p: Dictionary) -> void:
	p.input = Vector2.ZERO
	p.run = false
	p["sneaking"] = false


func _tick(secs: float) -> void:
	for i in int(round(secs / 0.05)):
		Chickens.tick(w, 0.05)


func _flock() -> Dictionary:
	for key in w.S.homes:
		if w.S.homes[key].kind == "chicken":
			return w.S.homes[key]
	return {}


func _animals(secs: float) -> void:
	for i in int(round(secs / 0.05)):
		Animals.tick(w, 0.05, 0.0)


## A sleeping flock with Ann standing still far enough off to have it awake in the world.
func _asleep_flock() -> Dictionary:
	_sky("night")
	var home := _flock()
	_still(ann)
	ann.pos = home.pos + Vector2(300, 0)
	home.awake = false
	home["up"] = 0.0
	_animals(0.5)
	return home


func _wild() -> void:
	var home := _asleep_flock()
	var a: Dictionary = home.a[0]
	check(home.a.all(func(c): return c.st == "sleep" and c.pos.distance_to(home.pos) <= T.CHICKEN_BED + 4.0), "at night the flock sleeps on the ground round its home")
	ann.pos = a.pos + Vector2(60, 0)
	ann.sneaking = true
	ann.input = Vector2.LEFT
	_animals(0.5)
	check(a.st == "sleep", "crouching does not wake them")
	_still(ann)
	_animals(0.5)
	check(a.st == "sleep", "standing still does not wake them")
	check(Chickens.near(w, a.pos + Vector2(20, 0)).get("st", "") == "sleep", "a sleeping chicken can be picked up")
	ann.input = Vector2.LEFT
	_animals(0.3)
	check(home.a.all(func(c): return c.st != "sleep"), "walking close wakes the whole flock")
	check(Chickens.near(w, a.pos).is_empty(), "an awake one can't be picked up")
	_still(ann)
	ann.pos = home.pos + Vector2(600, 0)
	_animals(T.CHICKEN_CALM_SECS + 8.0)
	check(a.st == "sleep", "left alone they go back and sleep")
	home = _asleep_flock()
	a = home.a[0]
	ann.pos = a.pos + Vector2(20, 0)
	ann.aim = Vector2.LEFT
	Animals.strike(w, ann, 40.0, 90.0)
	check(not Animals.alive(w, a), "a sleeping chicken can be killed")
	w.S.ground.clear()


func _carrying() -> void:
	var home := _asleep_flock()
	for c in home.a:
		c.back = 0.0
	_animals(0.2)
	var a: Dictionary = home.a[1]
	ann.pos = a.pos + Vector2(16, 0)
	check(Chickens.pick_up(w, ann, a.id) and Chickens.carrying(ann), "picked up")
	check(not Animals.alive(w, a), "it is missing from its flock")
	bob.pos = ann.pos
	check(not Chickens.pick_up(w, bob, a.id) and not Chickens.carrying(bob), "two can't pick up the same one")
	check(not Chickens.pick_up(w, ann, home.a[2].id), "one at a time")
	ann.slots[0] = w._new_item("berries")
	ann.sel = 0
	w._on_cmd(ann.peer, "drop", 0)
	check(ann.slots[0] != null, "hands full: the slots can't be used")
	bob.pos = ann.pos + Vector2(3000, 0)
	_tick(1.0)
	check(ann.hen.upset == 0.0, "standing still changes nothing")
	ann.input = Vector2.RIGHT
	_tick(1.9)
	check(Chickens.stage(ann.hen.upset) == 0, "walking: asleep for two seconds")
	_tick(0.2)
	check(Chickens.stage(ann.hen.upset) == 1, "walking: stirring")
	_tick(2.0)
	check(Chickens.stage(ann.hen.upset) == 2, "walking: flapping after four seconds")
	ann.sneaking = true
	_still_crouch(0.3)
	var was: float = ann.hen.upset
	_still_crouch(1.1)
	check(absf(was - ann.hen.upset - 12.5) < 2.0, "crouching calms 12.5 a second after a moment")
	was = ann.hen.upset
	for i in 20:   # tapping Ctrl fast
		ann.sneaking = i % 2 == 1
		ann.input = Vector2.ZERO
		_tick(0.2)
	check(absf(was - ann.hen.upset) < 0.1, "tapping crouch neither calms nor upsets")
	ann.hen.upset = 90.0
	ann.sneaking = true
	for i in 10:
		ann.input = Vector2.RIGHT if i % 2 == 0 else Vector2.LEFT
		_tick(0.2)
	was = ann.hen.upset
	for i in 5:
		ann.input = Vector2.RIGHT if i % 2 == 0 else Vector2.LEFT
		_tick(0.2)
	check(absf(was - ann.hen.upset - 25.0) < 2.0, "rocking calms twice as fast")
	_still(ann)
	ann.hen.upset = 0.0
	Chickens.dashed(w, ann)
	check(ann.hen.upset == 25.0, "a dash upsets it at once")
	ann.input = Vector2.RIGHT
	ann.run = true
	_tick(1.0)
	check(absf(ann.hen.upset - 58.0) < 2.0, "sprinting upsets 33 a second")
	_still(ann)
	Chickens.put_down(w, ann)
	check(not Chickens.carrying(ann) and w.S.loose.size() == 1 and w.S.loose[0].st == "flee", "put down awake, it runs")
	w.S.loose.clear()


func _still_crouch(secs: float) -> void:
	ann.input = Vector2.ZERO
	_tick(secs)


func _jumping() -> void:
	_sky("night")
	Chickens.give(w, ann)
	ann.input = Vector2.RIGHT
	_tick(8.2)
	check(not Chickens.carrying(ann) and w.S.loose.size() == 1, "after eight seconds of walking it jumps out")
	_still(ann)
	for how in ["hurt", "down", "asleep"]:
		w.S.loose.clear()
		Chickens.give(w, ann)
		ann[how] = 0.2 if how == "hurt" else true
		_tick(0.05)
		check(not Chickens.carrying(ann) and w.S.loose.size() == 1, "it jumps out: " + how)
		ann[how] = 0.0 if how == "hurt" else false


func _loose() -> void:
	_sky("night")
	w.S.loose.clear()
	_still(ann)
	Chickens.give(w, ann)
	Chickens.put_down(w, ann)
	var a: Dictionary = w.S.loose[0]
	check(a.st == "sleep", "put down asleep it stays asleep")
	a.st = "rest"
	_tick(T.HEN_SIT_SECS + 0.5)
	check(a.st == "sleep", "left alone at night it sits and sleeps")
	Chickens.give(w, ann)
	var id: int = ann.hen.id
	w._save()
	w._load_or_new()
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	var copies: int = w.S.loose.filter(func(c): return c.id == id).size()
	check(copies == 1 and not Chickens.carrying(ann), "saved while carried it is loose after loading, once")
	ann.asleep = false
	bob.asleep = false
	ann.pos += Vector2(2000, 0)
	bob.pos = ann.pos
	_tick(T.HEN_GONE_SECS + 1.0)
	check(w.S.loose.is_empty(), "with nobody about it is gone after a minute")


func _build_pen() -> Dictionary:
	ann.pos = w.map.spawns[0]
	var b := Chickens.debug_pen(w, ann)
	if not b.is_empty():
		ann.pos = b.pos + Vector2(0, 46)
	return b


func _do(p: Dictionary, b: Dictionary, held := false) -> String:
	var c := Chickens.choose(w, p, b)
	var act: String = c.hold if held else c.tap
	if act != "":
		Chickens.press(w, p, b, held)
		p.act = ""
		Chickens.finish(w, p, act, {"id": b.id})
	return act


func _pen() -> void:
	_sky("day")
	_still(ann)
	var b := _build_pen()
	check(not b.is_empty(), "a pen can stand on sunny ground")
	if b.is_empty():
		return
	for c in Chickens.pen_cells(b.pos):
		check(w.map.walls.has(c), "the pen blocks walking")
	var out := {"id": 999, "bad": 0, "skip": false, "petted": {}}
	b.hens.clear()
	b.food = 0
	b.water = 0
	check(_do(ann, b) == "", "nothing to do at an empty pen with empty hands")
	Chickens.give(w, ann)
	for i in 3:
		check(_do(ann, b) == "pen_in", "chicken put in")
		Chickens.give(w, ann)
	check(b.hens.size() == 3 and _do(ann, b) == "", "it holds three")
	ann.erase("hen")
	ann.slots[0] = w._new_item("berries")
	ann.sel = 0
	check(_do(ann, b) == "pen_feed" and b.food == 1 and ann.slots[0] == null, "berries go in the bowl")
	ann.slots[0] = w._new_item("bottle")
	check(_do(ann, b) == "pen_water" and b.water == T.PEN_DRINKS, "one use of water fills the bowl")
	ann.slots[0] = null
	b.eggs = [w.S.time]
	check(_do(ann, b) == "pen_egg" and ann.slots[0].type == "egg" and b.eggs.is_empty(), "an egg is taken")
	ann.slots[0] = null
	check(_do(ann, b) == "pen_pet", "then petting")
	b.hens[0].bad = 3
	check(_do(ann, b) == "pen_take" and b.hens.size() == 2, "the dead one is taken out first")
	check(w.S.ground.filter(func(g): return g.item.type == "feather_white").size() >= 2, "and leaves feathers")
	w.S.ground.clear()
	check(_do(ann, b, true) == "pen_out" and ann.hen.upset == T.HEN_PANIC and b.hens.size() == 1, "lifted out by day, already flapping")
	_tick(10.0)
	check(Chickens.carrying(ann) and ann.hen.upset >= T.HEN_DAY_FLOOR, "a day chicken never calms below 25")
	ann.erase("hen")
	_sky("night")
	check(_do(ann, b, true) == "pen_out" and ann.hen.upset == 0.0, "lifted out asleep at night")
	ann.erase("hen")


func _pen_with(hens: int) -> Dictionary:
	var b: Dictionary = w.S.builds.filter(func(x): return x.kind == "chicken_pen")[0]
	b.hens.clear()
	for i in hens:
		b.hens.append({"id": 900 + i, "bad": 0, "skip": false, "petted": {}})
	b.eggs.clear()
	b.food = 6
	b.water = 6
	ann["up_t"] = T.PEN_OWNER_SECS
	ann.asleep = false
	return b


func _mornings() -> void:
	_sky("day")
	var b := _pen_with(3)
	Chickens.morning(w)
	check(b.eggs.size() == 3 and b.food == 3 and b.water == 3, "three fed chickens lay three eggs")
	Chickens.morning(w)
	check(b.eggs.size() == 3 and b.food == 0, "full nest: they still eat")
	for lack in ["food", "water"]:
		b = _pen_with(1)
		b[lack] = 0
		Chickens.morning(w)
		check(b.hens[0].bad == 1 and b.lack == lack and b.eggs.is_empty(), "no %s: sad and no egg" % lack)
		Chickens.morning(w)
		check(b.hens[0].bad == 2, "two bad mornings: sick")
		b[lack] = 6
		Chickens.morning(w)
		check(b.hens[0].bad == 0 and b.eggs.size() == 1, "one good morning: well again")
		b[lack] = 0
		for i in 3:
			Chickens.morning(w)
		check(b.hens[0].bad == 3 and Chickens.living(b).is_empty(), "three bad mornings: dead")
	b = _pen_with(1)
	w.S.builds.append({"id": 5000, "kind": "leaf_shade", "pos": b.pos, "done": true, "owner": "Ann", "cost": {}, "need": {}})
	Chickens.morning(w)
	check(b.hens[0].bad == 1 and b.lack == "sun", "shade: sad")
	w.S.builds.pop_back()
	b = _pen_with(2)
	b.water = 0
	ann.asleep = true
	for i in 6:
		Chickens.morning(w)
	check(b.hens[0].bad == 0 and b.food == 6, "owner offline with something missing: everything waits")
	b.water = 6
	for i in 6:
		Chickens.morning(w)
	check(b.eggs.size() == 3 and b.hens[0].bad == 0, "owner offline: they lay until the nest is full, nothing dies")
	ann.asleep = false
	var born = ann.born
	b = _pen_with(1)
	b.water = 0
	ann.born = born + 1   # that survivor died, this is a new one
	for i in 4:
		Chickens.morning(w)
	check(b.hens[0].bad == 0, "a dead owner's chickens don't die")
	ann.born = born
	ann["up_t"] = 300.0
	Chickens.morning(w)
	check(b.hens[0].bad == 0, "owner back five minutes ago: not counted yet")
	b = _pen_with(1)
	b.water = 0
	b.hens[0].skip = true
	Chickens.morning(w)
	check(b.hens[0].bad == 0, "one just put in skips its first count")


func _petting() -> void:
	_sky("day")
	var b := _pen_with(2)
	ann.slots = [null, null, null]
	ann.pos = b.pos + Vector2(0, 46)
	check(_do(ann, b) == "pen_pet" and _do(ann, b) == "pen_pet" and _do(ann, b) == "", "each chicken once a morning")
	Chickens.morning(w)
	check(not Chickens.pettable(w, ann, b).is_empty(), "again the next day")
	b.hens[0].bad = 2
	b.hens[1].bad = 2
	check(Chickens.pettable(w, ann, b).is_empty(), "a sick one can't be petted")
	b.hens[0].bad = 0
	_sky("night")
	check(Chickens.pettable(w, ann, b).is_empty(), "nor a sleeping one")
	_sky("day")
	w.S.ground.clear()
	seed(7)
	for i in 40:
		b = _pen_with(1)
		b.hens[0].petted = {"Ann": int(w.S.mornings)}
		Chickens.morning(w)
	var n: int = w.S.ground.filter(func(g): return g.get("pen", -1) == b.id).size()
	check(n == T.PEN_FEATHERS, "petted chickens leave a feather now and then, two waiting at most")
	w.S.ground.clear()


func _eggs() -> void:
	check(T.ITEMS.egg.food == 10 and T.ITEMS.egg.spoil_days == 6.0, "raw egg")
	check(T.ITEMS.cooked_egg.food == 20 and T.ITEMS.cooked_egg.spoil_days == 2.0, "cooked egg")
	check(T.COOKS_INTO.egg == "cooked_egg", "an egg cooks")
	for kind in ["egg", "cooked_egg"]:
		check(w._usable(w._new_item(kind)), kind + " can be eaten")
		ann.slots = [w._new_item(kind), null, null]
		ann.sel = 0
		ann.hunger = 20.0
		w._on_cmd(ann.peer, "slot", 0)
		for i in 200:
			w._tick_player(ann, 0.05, 0.0)
		check(ann.slots[0] == null and ann.hunger > 20.0, kind + " eaten")
	var finish := func(p):
		for i in 200:
			w._tick_player(p, 0.05, 0.0)
	# given, taken off a downed survivor, stashed, spoiled, cooked
	bob.pos = ann.pos + Vector2(20, 0)
	ann.aim = Vector2.RIGHT
	ann.face = 1.0
	ann.slots = [w._new_item("egg"), null, null]
	bob.slots = [null, null, null]
	w._on_cmd(ann.peer, "give", null)
	finish.call(ann)
	check(bob.slots.any(func(it): return it != null and it.type == "egg"), "an egg can be given")
	ann.slots = [null, null, null]
	bob.down = true
	bob.bleed = 60.0
	w._on_cmd(ann.peer, "interact", null)
	finish.call(ann)
	check(ann.slots.any(func(it): return it != null and it.type == "egg"), "and taken off a downed survivor")
	bob.down = false
	w.S.stashes.append({"id": 8800, "kind": "leaf_stash", "owner": "Ann", "pos": ann.pos, "items": []})
	ann.sel = 0
	ann.act = ""
	w._start(ann, "store", 0.1, "Storing", {"id": 8800, "slot": 0})
	finish.call(ann)
	check(w.S.stashes.back().items.size() == 1, "and stashed")
	w.S.time += 7.0 * T.DAY
	w._spoil()
	check(w.S.stashes.back().items.is_empty(), "and it spoils")
	w.S.stashes.pop_back()
	var fire := {"id": 8801, "kind": "campfire", "pos": ann.pos, "owner": "Ann", "done": true, "out": false, "fuel": 1000.0}
	w.S.builds.append(fire)
	ann.slots = [w._new_item("egg"), null, null]
	check(Fire.finish(w, ann, "cook", 8801) and ann.slots[0].type == "cooked_egg", "and cooks over a fire")
	w.S.builds.erase(fire)


func _alarm() -> void:
	_sky("night")
	var b := _pen_with(2)
	_still(ann)
	bob.asleep = false
	ann.pos = b.pos + Vector2(70, 0)
	ann.input = Vector2.LEFT
	bob.pos = b.pos + Vector2(3000, 0)
	_tick(0.5)
	check(not b.alarm, "the owner does not set them off")
	ann.pos = b.pos + Vector2(3000, 0)
	bob.pos = b.pos + Vector2(70, 0)
	bob.sneaking = true
	bob.input = Vector2.LEFT
	_tick(0.5)
	check(not b.alarm, "nor a stranger creeping")
	bob.sneaking = false
	_tick(0.5)
	check(b.alarm, "a stranger walking by wakes them")
	_still(bob)
	_tick(T.PEN_ALARM_SECS + 0.5)
	check(not b.alarm, "and they sleep again")


func _breaking() -> void:
	var b := _pen_with(2)
	b.eggs = [w.S.time]
	w.S.loose.clear()
	w.S.ground.clear()
	ann.pos = b.pos + Vector2(0, 46)
	w._break(ann, b)
	check(w.S.loose.size() == 2, "a broken pen lets the chickens out")
	check(w.S.ground.any(func(g): return g.item.type == "egg") and w.S.ground.any(func(g): return g.item.type == "berries"), "eggs and berries fall")
	check(not Chickens.pen_cells(b.pos).any(func(c): return w.map.walls.has(c)), "and the way is open")
