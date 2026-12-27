extends RefCounted
## Crouching (Ctrl), the small sound marks and the three views. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Animals = preload("res://scripts/animals.gd")
const Sounds = preload("res://scripts/noise.gd")

const SAVE := "user://selftest_crouch.save"

var t
var w
var ann: Dictionary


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
	_keys()
	_changes()
	_speed_and_standing()
	_heard()
	_seen_by_animals()
	_marks()
	_zoom()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _fresh() -> void:
	ann.sneaking = false
	ann["crouch_q"] = []
	ann["crouch_wait"] = 0.0
	ann["crouch_dips"] = []
	ann["crouch_clock"] = 0.0
	ann.cs = ""
	ann.hurt = 0.0
	ann.down = false
	ann.asleep = false
	w.crouch_held = false
	w.my_crouch_until = -1.0


func _tick(secs: float) -> Array:
	var seen: Array = [ann.sneaking]
	for i in int(round(secs / 0.01)):
		Sk.sneak_tick(ann, 0.01)
		if ann.sneaking != seen.back():
			seen.append(ann.sneaking)
	return seen


func _press(secs: float) -> void:
	w.crouch_press()
	w.clock += secs
	_tick(secs)
	w.crouch_release()
	w.clock += 1.0
	_tick(1.0)


func _keys() -> void:
	_fresh()
	_press(0.1)
	check(ann.sneaking, "a tap crouches and you stay down")
	_press(0.1)
	check(not ann.sneaking, "the next tap stands you up")
	w.crouch_press()
	check(ann.sneaking, "down the moment Ctrl goes down")
	w.clock += 0.3
	_tick(0.3)
	w.crouch_release()
	_tick(0.2)
	check(not ann.sneaking, "held longer than a tap: up on release")


func _changes() -> void:
	_fresh()
	for i in 10:
		Sk.crouch_ask(ann, i % 2 == 0)
		_tick(0.1)
	check(int(ann.get("wiggles", 0)) == 1, "four dips within two seconds are one wiggle")
	_fresh()
	var seen: Array = [ann.sneaking]
	Sk.crouch_ask(ann, true)
	seen.append(ann.sneaking)
	for i in range(1, 10):
		Sk.crouch_ask(ann, i % 2 == 0)
	var rest := _tick(1.5)
	rest.pop_front()
	seen.append_array(rest)
	check(seen.size() >= 8 and not ann.sneaking, "quick changes are each shown in turn and end where asked (%d)" % seen.size())


func _speed_and_standing() -> void:
	_fresh()
	ann.xp = {}
	ann.run = false
	Sk.crouch_ask(ann, true)
	check(is_equal_approx(Sk.pace(ann), T.CROUCH_MULT), "crouched is half walking speed")
	for cs in ["wind", "guard", "step", "throw"]:
		_fresh()
		ann.sneaking = true
		ann.cs = cs
		_tick(0.02)
		check(not ann.sneaking, "%s stands you up" % cs)
	_fresh()
	ann.sneaking = true
	ann.hurt = 0.3
	_tick(0.02)
	check(not ann.sneaking, "being hit stands you up")


func _heard() -> void:
	_fresh()
	check(Sounds.range_of("step", {"sneaking": true}) == T.NOISE_CROUCH_STEP, "a crouched step carries 130")
	check(Sounds.range_of("step", {}) == 250.0, "a walking step carries 250")
	check(T.NOISE_CROUCH_STEP == 130.0 and T.NOISE_CROUCH_STEP > w.REVEAL_RADIUS, "further than the see-through circle")


func _seen_by_animals() -> void:
	var p := {"cs": "", "run": false, "input": Vector2(1, 0), "sneaking": true}
	check(Animals.notice_range(p) == T.NOTICE_CREEP, "animals notice the crouched from close only")
	p.sneaking = false
	p.cs = "guard"
	check(Animals.notice_range(p) == T.NOTICE_WALK, "guard up is walking, not creeping")


func _marks() -> void:
	var near := Vector2(1, 0)
	var half := Vector2(T.NOISE_VIEW.x * 0.5, 0)
	var edge := Vector2(T.NOISE_VIEW.x, 0)
	check(absf(Sounds.ring_size("step", near) - 30.0) < 0.2, "beside you the ring is 30")
	check(is_equal_approx(Sounds.ring_size("step", half), 21.0), "half way it is 21")
	check(is_equal_approx(Sounds.ring_size("step", edge), 12.0), "at the edge it is 12")
	check(is_equal_approx(Sounds.ring_size("help", edge), 30.0) and is_equal_approx(Sounds.ring_size("fall", edge), 30.0), "help and fall keep their size")
	check(Sounds.disc_size("step", 1) == 10.0 and Sounds.disc_size("help", 1) == 14.0, "edge discs are small, help always the biggest")
	var q := {"pos": Vector2.ZERO}
	check(not Sounds.in_view(q, Vector2(T.NOISE_VIEW.x + 1, 0)) and not Sounds.event_for(q, "step", Vector2(T.NOISE_VIEW.x + 1, 0), 999.0, 1).has("at"), "outside the normal view no spot is sent")


func _zoom() -> void:
	w._zoom_tick(0.1, ann.pos)
	check(w.zoom_target == T.ZOOM_NORMAL, "you start at the normal view")
	for i in 4:
		w.zoom_step(1)
	check(w.zoom_target == T.ZOOM_IN, "zooming in stops at IN")
	for i in 6:
		w.zoom_step(-1)
	check(w.zoom_target == T.ZOOM_OUT, "zooming out stops at OUT")
	w.zoom_wheel(1, 1.0, 10000)
	w.zoom_wheel(1, 1.0, 10100)
	check(w.zoom_target == T.ZOOM_OUT, "two notches of the wheel do nothing")
	w.zoom_wheel(1, 1.0, 10200)
	check(w.zoom_target == T.ZOOM_NORMAL, "the third steps the view")
	for t in [20000, 21000, 22000]:
		w.zoom_wheel(1, 1.0, t)
	check(w.zoom_target == T.ZOOM_NORMAL, "notches far apart don't add up")

	w._on_debug(1, "mode", true)
	for i in 20:
		w.zoom_step(-1)
	check(w.zoom_target == T.ADMIN_ZOOM_FAR and not w.admin_map, "an admin zooms far out and still sees the land")
	w.toggle_map()
	check(w.admin_map and w.zoom_target == w._zoom_whole(), "M opens the admin map on the whole island")
	w.toggle_map()
	check(not w.admin_map and w.zoom_now == T.ADMIN_ZOOM_FAR, "M again goes back to the view of the land you had")
	w.toggle_map()
	w._on_debug(1, "mode", false)
	w._zoom_tick(0.1, ann.pos)
	check(not w.admin_map and w.zoom_target == T.ZOOM_NORMAL, "leaving admin mode closes the map and the far view")
