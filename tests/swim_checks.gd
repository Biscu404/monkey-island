extends RefCounted
## Swimming: stamina, going under, what is refused, the currents and the things that wash ashore. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Currents = preload("res://scripts/currents.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_swim.save"

var t
var w
var map
var ann: Dictionary
var area: Rect2


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	seed(7)
	_numbers()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "sector1"
	w.save_path = SAVE
	t.root.add_child(w)
	w.set_physics_process(false)
	w.set_process(false)
	map = w.map
	ann = w.S.players["Ann"]
	area = Rect2(map.sector[0], Vector2.ZERO)
	for v in map.sector:
		area = area.expand(v)
	_stamina()
	_under()
	_refused()
	_sea()
	_flotsam()
	w.queue_free()


## The same numbers as art-lab/swimming/swirls.js, with the coast running straight along x.
func _numbers() -> void:
	var coast := func(p: Vector2) -> float: return p.x
	check(absf(Currents.rnd(3, -7, 11, 23) - 0.11650618491694331) < 1e-9 and absf(Currents.rnd(-100, 250, 4000, 37) - 0.9859582711942494) < 1e-9, "swirls: the 32-bit sums match the drawing's")
	var same := true
	for r in [[1200, 300, 5, 11.604, 0], [1600, -400, 17.5, 73.567, 0], [2000, 900, 33, 21.938, 0], [2300, 100, 71, 216.407, -172.911],
			[2600, -1500, 120.25, -36.808, 2.326], [2900, 2000, 400, -116.195, -58.839], [800, 700, 9, 0, 0]]:
		var got: Vector2 = Currents.push(Vector2(r[0], r[1]), r[2], coast)
		if got.distance_to(Vector2(r[3], r[4])) > 0.01:
			same = false
			print("  push at ", r, " gave ", got)
	check(same, "swirls: the same push for the same place and time as the drawing")


## A place in the sea about `d` units from the shore, with `out` more units of sector beyond it.
func _sea_point(d: float, out := 0.0) -> Vector2:
	for i in 200000:
		var p := area.position + Vector2(randf(), randf()) * area.size
		if absf(map.shore.coast(p) - d) < 25.0 and map.swimming(p) and map.inside(p) and (out == 0.0 or map.inside(p + _seaward(p) * out)):
			return p
	check(false, "found a place %d units out" % d)
	return Vector2.ZERO


func _seaward(p: Vector2) -> Vector2:
	var e := 24.0
	return Vector2(map.shore.coast(p + Vector2(e, 0)) - map.shore.coast(p - Vector2(e, 0)),
		map.shore.coast(p + Vector2(0, e)) - map.shore.coast(p - Vector2(0, e))).normalized()


func _fresh(at: Vector2) -> void:
	w._stand(ann)
	ann.erase("drift")
	ann.erase("swim")
	ann.pos = at
	ann.hp = 100.0
	ann.hunger = 100.0
	ann.thirst = 100.0
	ann.stam = w._stam_cap(ann)
	for i in ann.slots.size():
		ann.slots[i] = null


func _lasts(at: Vector2) -> float:
	var s := 0.0
	while s < 200.0 and not ann.has("drift"):
		w._swim_tick(ann, 0.1)
		ann.pos = at
		s += 0.1
	return s


func _stamina() -> void:
	var at := _sea_point(600.0)
	_fresh(at)
	var full := _lasts(at)
	check(absf(full - 50.0) < 0.5, "full stamina swims 50 s (%.1f)" % full)
	_fresh(at)
	ann.hunger = 0.0
	var starved := _lasts(at)
	check(absf(starved - 20.0) < 0.5, "starving, 20 s (%.1f)" % starved)
	_fresh(at)
	ann["stam_max"] = 150.0
	ann.stam = 150.0
	var strong := _lasts(at)
	check(absf(strong - 75.0) < 0.5, "150 stamina, 75 s (%.1f)" % strong)
	ann.erase("stam_max")


func _under() -> void:
	var bad := 0
	for i in 200:
		var from := _sea_point(randf_range(400.0, 1700.0))
		var to: Vector2 = map.ashore(from)
		if not map.walkable(to) or not map.inside(to) or map.shore.coast(to) < -300.0 or map.in_water(to):
			bad += 1
	check(bad == 0, "going under always ends on dry open sand inside the border (%d of 200 did not)" % bad)
	var from := _sea_point(700.0)
	_fresh(from)
	ann.stam = 0.05
	ann.slots[0] = {"type": "branch", "n": 3}
	var ground: int = w.S.ground.size()
	for i in 80:
		w._swim_tick(ann, 0.1) if not ann.has("drift") else w._drift(ann, 0.1)
	check(not ann.has("drift") and map.walkable(ann.pos), "you come round on the beach")
	check(ann.hp == 75.0 and ann.thirst == 80.0 and ann.stam == 20.0, "with 25 health and 20 water gone and 20 stamina (%s %s %s)" % [ann.hp, ann.thirst, ann.stam])
	check(ann.slots[0] == null and w.S.flotsam.size() == 1, "one thing you carried is in the sea")
	w._flotsam_tick(61.0)
	check(w.S.flotsam.is_empty() and w.S.ground.size() == ground + 1 and map.walkable(w.S.ground[-1].pos), "and washes up a minute later")
	_fresh(from)
	ann.hp = 20.0
	ann.stam = 0.05
	for i in 80:
		w._swim_tick(ann, 0.1) if not ann.has("drift") else w._drift(ann, 0.1)
	check(ann.down and ann.bleed > 0.0 and ann.down_cause == "starving", "with little health you collapse instead, never dead")
	_fresh(from)


func _refused() -> void:
	_fresh(_sea_point(700.0))
	ann.slots[0] = {"type": "coconut", "n": 2}
	ann.slots[1] = {"type": "branch", "n": 5}
	ann["sel"] = 0
	var before := var_to_str([ann.slots, w.S.ground, ann.act, ann.cs, ann.pos, ann.stam, w.S.ap if w.S.has("ap") else 0])
	for c in ["strike_down", "guard_down", "crouch", "step", "slot", "add_to", "table", "interact", "hold", "store", "give", "gather", "dig", "bury",
			"parts", "hole_store", "pickup", "eat", "use", "fish", "water", "wear", "take", "plant", "rob", "revive", "finish", "tie", "cook"]:
		w._on_cmd(1, c, 0)
	w._on_throw(1, ann.pos + Vector2(100, 0))
	check(before == var_to_str([ann.slots, w.S.ground, ann.act, ann.cs, ann.pos, ann.stam, w.S.ap if w.S.has("ap") else 0]), "nothing but talking, dropping and the map while swimming")
	w._on_cmd(1, "drop", 0)
	check(ann.slots[0] == null or ann.slots[0].n == 1, "you can drop things")
	check(w.S.flotsam.size() >= 1, "and they are not lost at sea")


## Swims from `p` for up to `secs`, towards the open sea or home, until `done`. True if it got there.
func _swim(p: Vector2, home: bool, secs: float, done: Callable) -> bool:
	var time := randf() * 1000.0
	var s := 0.0
	while s < secs:
		var d: float = map.shore.coast(p)
		if done.call(d):
			return true
		var dir := _seaward(p) * (-1.0 if home else 1.0)
		p += (dir * T.MOVE_SPEED * map.wade_mult(p) + Currents.push(p, time + s, map.shore.coast)) * 0.1
		s += 0.1
	return false


func _sea() -> void:
	var out := func(d: float) -> bool: return d >= T.SWIM_DEPTH
	var shore := func(d: float) -> bool: return d <= T.WADE_DEPTH
	var reached := 0
	var from900 := 0
	var home1400 := 0
	var home1600 := 0
	var back := 0
	for i in 100:
		var far := _sea_point(1750.0, 900.0)
		reached += int(_swim(far, false, 200.0, func(d): return d > 3450.0))
		reached += int(_swim(far, false, 200.0, func(d): return d > 3450.0))
		from900 += int(_swim(_sea_point(900.0, 1000.0), false, 60.0, out))
		home1400 += int(_swim(_sea_point(1400.0, 500.0), true, 50.0, shore))
		home1600 += int(_swim(_sea_point(1600.0, 500.0), true, 50.0, shore))
		back += int(_swim(_sea_point(T.SWIM_DEPTH + randf_range(250.0, 650.0), 200.0), true, 45.0, func(d): return d <= T.SWIM_DEPTH))
	check(reached == 0, "the deep sea can't be crossed (%d of 200 got past 3450, the reach of the last swirls)" % reached)
	check(from900 == 100, "swimming out from 900 always reaches the dark water (%d)" % from900)
	check(home1400 == 100, "home from 1400 always works (%d)" % home1400)
	check(home1600 >= 2 and home1600 <= 30, "home from 1600 about 1 time in 10 (%d)" % home1600)
	check(back >= 25 and back <= 55, "about 38 of 100 get back to the edge of the deep water (%d)" % back)
	if not map.islet.is_empty():
		var mid: Vector2 = map.islet.rect.get_center()
		var swims := false
		for k in 64:
			for i in 60:
				var p := mid + Vector2.from_angle(TAU * k / 64.0) * i * 8.0
				swims = swims or map.swimming(p) and not map._is_sea(p)
		check(not swims, "no swimming in the lake: the islet stays out of reach")


func _flotsam() -> void:
	w.S["flotsam"] = []
	w._drop_at(_sea_point(800.0), {"type": "branch", "n": 2})
	w._save()
	var saved: Dictionary = str_to_var(FileAccess.get_file_as_string(SAVE))
	check(saved.get("flotsam", []).size() == 1 and saved.flotsam[0].item.n == 2, "things on their way ashore are saved")
