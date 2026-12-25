extends RefCounted
## The campfire you look after: real seconds, low and big, embers, charcoal from logs, water and fire that hurts.
## Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Fire = preload("res://scripts/fire.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_campfire.save"

var t
var w
var ann: Dictionary
var b: Dictionary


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
	w.set_physics_process(false)
	w.set_process(false)
	ann = w.S.players["Ann"]
	ann.pos = w.map.test_ground
	_clock()
	_fuel()
	_sizes()
	_embers()
	_charcoal()
	_water()
	_hurts()
	_old_saves()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


## A new campfire beside Ann: finished, lit unless told otherwise.
func _fire(lit := true) -> Dictionary:
	w.S.builds.clear()
	ann.hp = 100.0
	ann.down = false
	ann.asleep = false
	ann.tied = 0.0
	ann.burn_cd = 0.0
	ann.act = ""
	ann.pos = w.map.test_ground
	ann.slots = [null, null]
	ann.sel = 0
	b = {"id": w.S.next_id, "kind": "campfire", "pos": ann.pos + Vector2(30, 0), "owner": "Ann",
		"cost": T.BUILDS.campfire.cost.duplicate(), "need": {}, "done": false, "fuel": 0.0, "out": false, "paid": 0, "placed": w.S.time}
	w.S.next_id += 1
	w.S.builds.append(b)
	w._complete(b)
	if lit:
		b.out = false
		Fire.resize(b)
	return b


func _hold(kind: String) -> void:
	ann.slots = [null if kind == "" else w._new_item(kind), null]
	ann.sel = 0


## Press E and let the action run its full time.
func _e() -> String:
	w._on_cmd(1, "interact", 0)
	var act: String = ann.act
	if act != "":
		w._finish(ann)
	return act


func _put(kind: String) -> String:
	_hold(kind)
	return _e()


func _clock() -> void:
	for speed in [1.0, 10.0, 600.0]:
		_fire()
		w.S.speed = speed
		sim(10.0)
		check(absf(b.fuel - 110.0) < 0.05, "10 real seconds burn 10 seconds of wood at x%d" % int(speed))
	w.S.speed = 1.0
	_fire()
	w.S["paused"] = true
	sim(5.0)
	check(b.fuel == 120.0, "a paused island burns nothing")
	w.S.erase("paused")


func _fuel() -> void:
	_fire(false)
	check(b.fuel == 120.0 and b.out, "a new fire has 2 branches, 120 seconds")
	check(_put("log") == "feed" and b.fuel == 420.0, "a log adds 300")
	for i in 7:
		_put("log")
	check(b.fuel == 2520.0, "a new fire plus 8 logs burns 42 minutes")
	check(_put("log") == "" and b.fuel == 2520.0, "another log doesn't fit")
	for i in 3:
		_put("branch")
	check(b.fuel == 2700.0 and _put("branch") == "", "nothing goes over 2,700")
	b.fuel = 2400.0
	check(_put("log") == "feed" and b.fuel == 2700.0, "a log fits once there is room")
	_fire()
	check(_put("resin") == "" and b.fuel == 120.0, "resin can't be put on a fire")


func _sizes() -> void:
	_fire()
	check(not b.big and Fire.light_radius(b) == T.FIRE_LOW_LIGHT, "a new fire is low")
	b.fuel = 239.0
	Fire.resize(b)
	check(not b.big, "low at 239")
	b.fuel = 240.0
	Fire.resize(b)
	check(b.big and Fire.light_radius(b) == T.FIRE_BIG_LIGHT, "big at 240")
	w._burn(120.0)
	check(b.fuel == 120.0 and b.big, "still big at 120")
	w._burn(1.0)
	check(not b.big, "low at 119")


func _embers() -> void:
	_fire()
	w._burn(120.0)
	check(b.out and b.fuel == 0.0 and b.embers == 120.0 and Fire.light_radius(b) == T.FIRE_EMBER_LIGHT, "no fuel left: embers")
	check(_put("torch") == "" and _put("fish") == "", "embers light no torch and cook nothing")
	w._burn(119.0)
	var points: int = w.points.get("Ann", 0)
	check(_put("branch") == "feed" and not b.out and b.embers == 0.0 and b.fuel == 60.0 and w.points.get("Ann", 0) == points,
		"a branch at 119 seconds brings it back, free")
	w._burn(60.0)
	w._burn(121.0)
	check(_put("branch") == "feed" and b.out and Fire.light_radius(b) == 0.0, "at 121 it stays cold")


func _charcoal() -> void:
	_fire()
	_put("log")
	w._burn(119.0)
	check(int(b.get("char", 0)) == 0, "a log gives nothing at 119 seconds")
	w._burn(1.0)
	check(b.char == 2, "and 2 pieces at 120")
	_hold("")
	check(w.build_use(ann, b).get("act", "") != "charcoal" and Fire.charcoal_in(b) == 0, "no charcoal out of flames")
	for n in [3, 4]:
		_fire()
		for i in n:
			_put("log")
		w._burn(120.0)
		check(b.char == 6, "%d logs give 6 pieces" % n)
	_fire()
	w._burn(120.0)
	_hold("")
	check(Fire.charcoal_in(b) == 0 and int(b.get("char", 0)) == 0, "branches only: none, and none from embers")


func _water() -> void:
	_fire()
	_put("log")
	w._burn(60.0)
	check(_put("shell_water") == "douse" and b.out and b.embers == 0.0 and b.fuel == 360.0, "water puts it out cold, the wood stays")
	w._burn(500.0)
	check(int(b.get("char", 0)) == 0 and b.fuel == 360.0, "cold pauses the log's clock")
	ann.slots = [w._new_item("torch_lit"), null]
	check(_e() == "ignite", "it can be lit again")
	w._burn(59.0)
	check(int(b.get("char", 0)) == 0, "not ready after 59 more")
	w._burn(1.0)
	check(b.char == 2, "ready after 60 more")
	_hold("shell_water")
	_e()
	_hold("")
	check(_e() == "charcoal" and ann.slots[0].type == "charcoal" and b.char == 1 and b.fuel > 0.0, "charcoal comes out of a doused fire that still has wood")
	_fire()
	w._burn(120.0)
	b.char = 2
	check(Fire.charcoal_in(b) == 0, "none from embers")
	_put("shell_water")
	check(Fire.charcoal_in(b) == 2 and b.doused, "right after water it can be taken")


## Ann stands in the fire for `secs`, the fire rules only, in steps of `dt`.
func _stand(secs: float, dt: float) -> void:
	for i in roundi(secs / dt) + 1:
		Fire.tick(w, dt)


func _hurts() -> void:
	for dt in [0.02, 0.05, 0.25]:
		_fire()
		ann.pos = b.pos
		_stand(10.0, dt)
		check(ann.hp == 78.0, "10 seconds in a fire cost 22 health in steps of %s (lost %d)" % [dt, int(100.0 - ann.hp)])
	_fire()
	ann.pos = b.pos + Vector2(21, 0)
	_stand(3.0, 0.02)
	check(ann.hp == 100.0, "nothing at 21 units")
	ann.pos = b.pos
	for who in ["asleep", "down"]:
		ann[who] = true
		_stand(3.0, 0.02)
		ann[who] = false
		check(ann.hp == 100.0, "nothing while " + who)
	ann.tied = 100.0
	_stand(3.0, 0.02)
	ann.tied = 0.0
	check(ann.hp == 100.0, "nothing while tied")
	_fire()
	ann.pos = b.pos
	_stand(0.2, 0.02)
	ann.pos = b.pos + Vector2(50, 0)
	_stand(0.2, 0.02)
	ann.pos = b.pos
	_stand(0.2, 0.02)
	check(ann.hp == 98.0, "stepping out and back costs no extra")
	_fire()
	w._burn(120.0)
	ann.pos = b.pos
	_stand(3.0, 0.02)
	check(ann.hp == 100.0, "embers don't hurt")
	_fire()
	ann.pos = b.pos
	ann.hp = 1.0
	_stand(0.1, 0.02)
	check(ann.down and ann.down_by == "", "fire knocks you down, with nobody named")
	check(Fire.into_fire(w, b.pos + Vector2(40, 0), b.pos + Vector2(30, 0)) and not Fire.into_fire(w, b.pos, b.pos + Vector2(10, 0)),
		"bots and animals don't step into flames, but may step out")


func _old_saves() -> void:
	_fire()
	b.fuel = 12.0 * 3600.0
	var spent := {"id": b.id + 1, "kind": "campfire", "pos": b.pos + Vector2(80, 0), "owner": "Ann", "cost": {}, "need": {}, "done": true, "fuel": 0.0, "out": true}
	w.S.next_id += 2
	w.S.builds.append(spent)
	w.S.erase("fire_secs")
	Fire.convert_old(w.S)
	check(b.fuel == 120.0 and not b.big, "an old burning fire with 2 branches has 120 seconds")
	check(Fire.charcoal_in(spent) == T.OLD_CHARCOAL, "an old burnt-out fire keeps its charcoal")
	Fire.convert_old(w.S)
	check(b.fuel == 120.0, "converted once")
	w.S.erase("fire_secs")
	b.fuel = 12.0 * 3600.0
	w._save()
	var again = World.new()
	again.is_host = true
	again.dedicated = true
	again.island_id = "test"
	again.save_path = SAVE
	t.root.add_child(again)
	var old: Array = again.S.builds.filter(func(x): return x.id == b.id)
	check(old.size() == 1 and again.fire_lit(old[0]) and old[0].fuel == 120.0, "an old save loads with its fire burning")
	again.queue_free()


## This file drives its own world (selftest.sim drives selftest's).
func sim(sec: float) -> void:
	for i in roundi(sec / 0.02):
		w._simulate(0.02)
