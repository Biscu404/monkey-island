extends RefCounted
## Sprint (Shift) and the dash out of it. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Animals = preload("res://scripts/animals.gd")
const Art = preload("res://scripts/art.gd")
const Pose = preload("res://scripts/pose.gd")

const SAVE := "user://selftest_sprint.save"
const SPRINT := T.MOVE_SPEED * T.SPRINT_MULT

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
	_speed_and_cost()
	_restart()
	_flow()
	_dash()
	_fighting()
	_bigger_bar()
	_walls()
	_around()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


## Ann rested on open ground (no trees in the way), walking right, Shift held.
func _ready_to_run(food := 100.0, stam := -1.0) -> void:
	w.map.decor.solid = false
	ann.pos = w.map.test_ground
	ann.hp = 100.0
	ann.hunger = food
	ann.thirst = 100.0
	ann.cs = ""
	ann.dash = false
	ann.run = false
	ann.winded = false
	ann.ease = 0.0
	ann.buf = ""
	ann.act = ""
	ann.want_guard = false
	ann.stam = w._stam_cap(ann) if stam < 0.0 else stam
	ann.stam_wait = 0.0
	ann.input = Vector2.RIGHT
	ann.shift = true


## One server tick for Ann alone, always from the same spot so no shore gets in the way. Returns the distance.
func _tick(dt := 0.02) -> float:
	ann.pos = w.map.test_ground
	w._tick_player(ann, dt, 0.0)
	return ann.pos.distance_to(w.map.test_ground)


func _go(secs: float, dt := 0.02) -> float:
	var d := 0.0
	for i in roundi(secs / dt):
		d += _tick(dt)
	return d


func _speed_and_cost() -> void:
	_ready_to_run()
	var d := _go(10.0)
	check(absf(d - 10.0 * SPRINT) < 5.0, "10 s of sprint covers 10 x walk x 1.35: %d" % int(d))
	check(ann.stam < 0.1, "and empties a full bar (%.2f left)" % ann.stam)
	check(absf(_tick() - T.MOVE_SPEED * 0.02) < 0.01 and not ann.run, "at 0 you walk")
	_ready_to_run(0.0)
	d = 0.0
	var secs := 0.0
	while _tick() > T.MOVE_SPEED * 0.02 + 0.01 and secs < 20.0:
		secs += 0.02
	check(absf(secs - 4.0) < 0.1, "with no food the sprint lasts 4 s: %.2f" % secs)
	_ready_to_run()
	ann.input = Vector2.ZERO
	_go(2.0)
	check(ann.stam == w._stam_cap(ann) and not ann.run, "standing still with Shift costs nothing")


func _restart() -> void:
	_ready_to_run(100.0, 1.0)
	_go(0.2)
	check(ann.stam == 0.0 and ann.winded, "the bar empties")
	ann.stam = 19.0
	ann.stam_wait = 5.0
	_tick()
	check(not ann.run, "no sprint at 19 after emptying it, Shift kept held")
	ann.stam = 20.0
	_tick()
	check(ann.run, "sprint again at 20")
	_ready_to_run(100.0, 15.0)
	_tick()
	check(ann.run, "with 15 left and never emptied it goes on")


func _flow() -> void:
	for dt in [0.05, 1.0 / 60.0]:
		_ready_to_run()
		var shortest := INF
		for i in roundi(1.0 / dt):
			shortest = minf(shortest, _tick(dt))
		w._on_cmd(1, "step", 0)
		check(ann.cs == "step" and ann.dash and ann.step_dir == Vector2.RIGHT, "a step while sprinting is a sprint dash")
		var dashed := 0.0
		for i in roundi(1.55 / dt):
			var one := _tick(dt)
			dashed += one
			shortest = minf(shortest, one)
		check(shortest >= SPRINT * dt - 0.01, "sprint, dash, sprint at %d ticks a second: no tick is shorter than a sprint tick" % roundi(1.0 / dt))
		check(dashed > SPRINT * 1.55 + 10.0, "and the dash is faster than the sprint")
	# the step pressed again during the recovery (buffered) is a dash too, without a slower tick
	_ready_to_run()
	_go(0.5)
	w._on_cmd(1, "step", 0)
	_go(0.4)
	w._on_cmd(1, "step", 0)
	var least := INF
	var again := false
	for i in 40:
		least = minf(least, _tick())
		again = again or ann.cs == "step"
	check(again and least >= SPRINT * 0.02 - 0.01, "a buffered step out of a dash dashes again, no slow tick")


func _dash() -> void:
	# the bar runs out with the dash: an even slow-down to walking
	_ready_to_run(100.0, T.STEP_COST + 0.5)
	_tick()
	w._on_cmd(1, "step", 0)
	var steps: Array = []
	for i in 40:
		steps.append(_tick())
	var even := true
	for i in range(14, steps.size()):
		even = even and steps[i] <= steps[i - 1] + 0.01 and steps[i] >= T.MOVE_SPEED * 0.02 - 0.01
	check(ann.stam < 1.0 and even, "a dash that empties the bar slows down, never below walking")
	check(steps[14] > T.MOVE_SPEED * 0.02 + 0.5 and absf(steps[39] - T.MOVE_SPEED * 0.02) < 0.01, "from over walking to walking")
	# Shift let go during the dash
	_ready_to_run()
	_tick()
	w._on_cmd(1, "step", 0)
	_go(0.1)
	ann.shift = false
	_go(0.2)
	check(ann.cs == "recover" and absf(_tick() - T.MOVE_SPEED * 0.02) < 0.01, "without Shift you come out walking, not at 0.7")
	# no 20 stamina needed coming out of a dash
	_ready_to_run(100.0, T.STEP_COST + 8.0)
	_tick()
	w._on_cmd(1, "step", 0)
	_go(0.4)
	check(ann.run and ann.stam > 0.0 and ann.stam < 8.0, "out of a dash with a little stamina you sprint on")
	# a step from walking is as before
	_ready_to_run()
	ann.shift = false
	ann.input = Vector2.RIGHT
	w._on_cmd(1, "step", 0)
	var from: Vector2 = ann.pos
	ann.input = Vector2.ZERO
	for i in 30:
		w._tick_player(ann, 0.02, 0.0)
		if ann.cs != "step":
			break
	check(not ann.dash and absf(ann.pos.distance_to(from) - T.STEP_DIST) < 8.0 and ann.cs_len == T.STEP_RECOVER,
		"a step from walking covers the same distance and recovery: %d" % int(ann.pos.distance_to(from)))
	# dashing over and over is no travel trick
	_ready_to_run()
	var far := 0.0
	for i in 2000:
		if ann.cs == "" and ann.stam >= T.STEP_COST and ann.run:
			w._on_cmd(1, "step", 0)
		far += _tick()
		if ann.stam < T.STEP_COST:
			break
	_ready_to_run()
	var plain := 0.0
	var used: float = ann.stam
	while ann.stam > 0.0:
		plain += _tick()
	check(far / used < plain / used, "dashing again and again covers less ground per bar (%d against %d)" % [int(far), int(plain)])


func _fighting() -> void:
	_ready_to_run()
	_tick()
	w._on_cmd(1, "strike_down", 0)
	w._on_cmd(1, "strike_up", 0)
	_tick()
	check(ann.cs == "wind" and not ann.run, "a strike ends the sprint at once")
	_go(1.0)
	check(ann.run, "and Shift still held starts it again")
	w._on_cmd(1, "guard_down", 0)
	_tick()
	check(ann.cs == "guard" and not ann.run, "so does the guard")
	w._on_cmd(1, "guard_up", 0)
	_ready_to_run()
	_go(10.1)
	w._on_cmd(1, "strike_down", 0)
	w._on_cmd(1, "strike_up", 0)
	w._on_cmd(1, "step", 0)
	check(ann.cs == "", "after a full sprint a strike or a step is refused")


func _bigger_bar() -> void:
	ann.stam_max = 150.0
	_ready_to_run()
	check(ann.stam == 150.0 and w._stam_cap(ann) == 150.0, "stam_max 150: the bar follows")
	var d := _go(12.0)
	check(absf(d - 12.0 * SPRINT) < 6.0 and absf(ann.stam - 30.0) < 0.5, "and so does the sprint")
	ann.shift = false
	_go(10.0)
	check(ann.stam == 150.0, "and the refill")
	ann.erase("stam_max")


func _walls() -> void:
	var safe := true
	for dt in [0.02, 0.2]:
		for dir in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			_ready_to_run()
			w.map.decor.solid = true
			ann.input = dir
			for i in roundi(9.0 / dt):
				if ann.cs == "" and ann.run and i % 7 == 0:
					w._on_cmd(1, "step", 0)
				w._tick_player(ann, dt, 0.0)
				safe = safe and w.map.wadeable(ann.pos, ann.pos)
	check(safe, "sprinting and dashing never puts anyone into deep water, rock or a trunk, also at 5 ticks a second")


func _around() -> void:
	ann.run = true
	ann.input = Vector2.RIGHT
	check(Animals.notice_range(ann) == T.NOTICE_SPRINT, "animals notice a sprinter from further")
	check(w.sounds.range_of("step", ann) == T.NOISE_SPRINT_STEP, "hidden steps carry further while sprinting")
	ann.run = false
	check(Animals.notice_range(ann) == T.NOTICE_WALK and w.sounds.range_of("step", ann) == T.NOISE.step.range, "walking is as before")
	check(T.CHICKEN_RUN >= SPRINT * 1.15 - 0.01, "a chicken outruns a sprinter")
	var p := {"cs": "", "cs_t": 0.0, "cs_len": 0.25, "act": "", "swing": 0.0, "face": 1.0, "step_dir": Vector2.RIGHT, "run": true, "dash": false}
	var shapes: Array = []
	for f in 4:
		var cells := Pose.cells(Pose.of(p, true, f, 0.0, true), Art.LEGS)
		check(cells.has(Pose.hand(Pose.of(p, true, f, 0.0, true))) and not cells in shapes, "sprint frame %d is its own picture" % f)
		shapes.append(cells)
	p.cs = "step"
	p.dash = true
	for k in [0.0, 0.5, 0.9]:
		p.cs_t = k * 0.25
		var pose := Pose.of(p, false, 0, 0.0, true)
		check(Pose.cells(pose, Art.LEGS).has(Pose.hand(pose)), "dash frame at %.1f draws, the item stays in the hand" % k)
