extends RefCounted
## Night, part 1: the sky clock, the four looks, how dark and how far you see, what gives light. Run by
## selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Night = preload("res://scripts/night.gd")
const Animals = preload("res://scripts/animals.gd")
const Debug = preload("res://scripts/debug.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_night.save"

var t          # the self-test (check)
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_looks()
	_no_jumps()
	_world()
	_clock()
	_saving()
	_lights()
	_picture()
	_close()


func _sky(sec: float) -> Dictionary:
	return {"sky": sec}


func _looks() -> void:
	check(Night.cycle() == 6000.0, "night: one round is 100 real minutes")
	check(T.SKY_LOOKS.map(func(l): return l[0]) == ["sunrise", "day", "sunset", "night"], "night: the four looks in order")
	check(T.SKY_LOOKS.map(func(l): return l[1]) == [600.0, 3600.0, 600.0, 1200.0], "night: their lengths")
	for c in [[0, "sunrise"], [599, "sunrise"], [600, "day"], [4199, "day"], [4200, "sunset"], [4799, "sunset"], [4800, "night"], [5999, "night"], [6000, "sunrise"]]:
		check(Night.look(_sky(c[0])) == c[1], "night: at %d it is %s" % c)
	for s in [300.0, 600.0, 2000.0, 4200.0, 4400.0, 4500.0, 6300.0]:
		check(Night.darkness(_sky(s)) == 0.0 and Night.sight(_sky(s)) == INF, "night: light at %d: darkness exactly 0, no limit to sight" % s)
	check(is_equal_approx(Night.darkness(_sky(150)), 0.5) and is_equal_approx(Night.darkness(_sky(4650)), 0.5), "night: half dark half way through getting light or dark")
	for s in [4800.0, 5500.0, 5999.0]:
		check(Night.darkness(_sky(s)) == 1.0 and Night.sight(_sky(s)) == 200.0 and Night.is_night(_sky(s)), "night: all dark at %d, you see 200" % s)
	check(not Night.is_night(_sky(4799)) and not Night.is_night(_sky(0)), "night: is_night only in the night look")
	check(is_equal_approx(Night.sight(_sky(4500.001)), 700.0), "night: sight starts to shrink from 700")
	for s in [600.0, 2400.0, 4200.0]:
		check(Night.is_plain(Night.colours(_sky(s))), "night: plain daylight at %d, nothing is drawn" % s)
	check(Night.colours(_sky(300)).near == T.SKY_SUNRISE and Night.colours(_sky(4500)).near == T.SKY_SUNSET, "night: sunrise and sunset colours")
	check(Night.colours(_sky(150)).near == T.SKY_DUSK and Night.colours(_sky(4650)).edge == T.SKY_DUSK, "night: the dusk colour is passed through")
	var night := Night.colours(_sky(5000))
	check(night.near == T.NIGHT_NEAR and night.edge == T.NIGHT_EDGE and night.haze == Color.BLACK and night.night == 1.0, "night: the night colours")
	check(Night.colours(_sky(2000)).haze == Color.BLACK, "night: no haze by day")
	var open := Night.around(night, 0.0)
	var leaves := Night.around(night, 1.0)
	check(open.near == T.NIGHT_NEAR and open.near_r == 70.0 and open.edge_r == 400.0, "night: the light round you in the open")
	check(leaves.near == T.LEAF_NEAR and leaves.near_r == 30.0 and leaves.edge_r == 190.0, "night: less light under the leaves")
	check(Night.around(Night.colours(_sky(4650)), 1.0).near == T.SKY_DUSK, "night: leaves don't change the colour before it is night")


func _no_jumps() -> void:
	var was := Night.colours(_sky(0))
	var seen := Night.sight(_sky(0))
	var worst := 0.0
	var sight_worst := 0.0
	for i in range(1, 6002):
		var now := Night.colours(_sky(float(i)))
		for k in ["near", "edge", "haze"]:
			var d: Color = now[k] - was[k]
			worst = maxf(worst, maxf(absf(d.r), maxf(absf(d.g), absf(d.b))))
		var far := minf(Night.sight(_sky(float(i))), T.SIGHT_DUSK)
		sight_worst = maxf(sight_worst, absf(far - minf(seen, T.SIGHT_DUSK)))
		was = now
		seen = Night.sight(_sky(float(i)))
	check(worst < 0.012, "night: colours never jump (most in one second: %.4f)" % worst)
	check(sight_worst < 2.0, "night: how far you see never jumps (%.2f)" % sight_worst)


func _world() -> void:
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)   # time moves only when a check says so
	w.set_process(false)
	ann = w.S.players["Ann"]


func _clock() -> void:
	check(w.S.sky == T.SKY_START and Night.darkness(w.S) == 0.0, "night: a new island starts in the morning, light")
	for speed in [1.0, 10.0, 600.0]:
		w.S.speed = speed
		w.S.sky = 1000.0
		for i in 20:
			w._simulate(0.5)
		check(is_equal_approx(w.S.sky, 1010.0), "night: the sky counts real seconds at x%d (%.2f)" % [int(speed), w.S.sky])
	w.S.paused = true
	w._simulate(5.0)
	check(is_equal_approx(w.S.sky, 1010.0), "night: a paused island stops the sky")
	w.S.erase("paused")

	Debug.run(w, ann, "sky", "night")
	check(Night.is_night(w.S), "night: the F1 night button")
	check(Animals.night(w), "night: chickens sleep by the sky")
	var world_time: float = w.S.time
	Debug.run(w, ann, "sky", "day")
	check(Night.look(w.S) == "day" and not Animals.night(w) and w.S.time == world_time, "night: the sky buttons leave the world clock alone")
	w.S.time = floorf(w.S.time / T.DAY) * T.DAY + 23.0 * 3600.0
	check(not Animals.night(w), "night: the world hour no longer sends chickens to sleep")
	for name in ["sunrise", "sunset"]:
		Debug.run(w, ann, "sky", name)
		check(Night.look(w.S) == name and Night.darkness(w.S) == 0.0, "night: the F1 %s button shows its colours" % name)
	w.S.sky = 1000.0
	Debug.run(w, ann, "sky_fast", true)
	w._simulate(0.5)
	check(is_equal_approx(w.S.sky, 1000.0 + 0.5 * T.SKY_FAST), "night: fast sky")
	Debug.run(w, ann, "all_off", null)
	check(not w.S.has("sky_fast"), "night: turning all cheats off stops the fast sky")


func _saving() -> void:
	w.S.sky = 5123.0
	var sent: Dictionary = bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	check(sent.sky == 5123.0, "night: everyone is sent the sky, so someone joining at night sees night")
	w._join_player(2, "Bob")
	check(w.S.players.has("Bob") and w.S.sky == 5123.0, "night: joining at night changes nothing")
	w.S.players.erase("Bob")
	w._save()
	w.S.sky = 0.0
	w._load_or_new()
	check(w.S.sky == 5123.0, "night: the sky is saved with the island")
	w.S.erase("sky")
	w._save()
	w._load_or_new()
	check(w.S.sky == T.SKY_START, "night: an island saved before night starts in the morning")
	ann = w.S.players["Ann"]


func _lights() -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	ann.asleep = false
	var view := Rect2(ann.pos - Vector2(600, 400), Vector2(1200, 800))
	check(Night.lights(w, view, ann.pos).is_empty(), "night: nothing lit, no lights")
	for i in 30:
		w.S.builds.append({"id": 8000 + i, "kind": "campfire", "pos": ann.pos + Vector2(10 * (30 - i), 0), "owner": "Ann", "done": true, "out": false, "fuel": 100.0})
	var found := Night.lights(w, view, ann.pos)
	check(found.size() == T.NIGHT_MAX_LIGHTS and found[0].x == ann.pos.x + 10.0 and found[0].z == T.FIRE_LOW_LIGHT, "night: at most 24 lights, nearest first, a low fire's radius")
	w.S.builds.clear()
	w.S.ground.append({"id": 1, "pos": ann.pos + Vector2(50, 0), "item": {"type": "torch_lit", "left": 100.0, "born": w.S.time}})
	ann.slots = [{"type": "torch_lit", "left": 100.0, "born": w.S.time}, null]
	found = Night.lights(w, view, ann.pos)
	check(found.size() == 2 and found[0].z == 150.0 and found[1].z == 150.0, "night: a torch, carried or on the ground, lights 150")
	w.S.ground.clear()
	ann.slots = [null, null]
	w.S.builds.append({"id": 8100, "kind": "campfire", "pos": ann.pos + Vector2(40, 0), "owner": "Ann", "done": true, "out": true, "fuel": 100.0})
	check(Night.lights(w, view, ann.pos).is_empty(), "night: an unlit campfire gives no light")
	var fire: Dictionary = w.S.builds[0]
	fire["embers"] = 10.0
	found = Night.lights(w, view, ann.pos)
	check(found.size() == 1 and found[0].z == T.FIRE_EMBER_LIGHT, "night: embers glow a little")
	fire.out = false
	fire["big"] = true
	check(Night.lights(w, view, ann.pos)[0].z == T.FIRE_BIG_LIGHT, "night: a big fire lights further")
	w.S.builds.clear()


func _picture() -> void:
	var pictures := {}
	for s in [300.0, 2400.0, 4500.0, 5400.0]:
		var img := Night.paint_sky(s)
		check(img.get_width() == 52 and img.get_height() == 52, "night: the sky picture is the clock window's size")
		pictures[img.get_data().hex_encode()] = true
	check(pictures.size() == 4, "night: the four looks have four different sky pictures")


func _close() -> void:
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
