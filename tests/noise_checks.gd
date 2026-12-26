extends RefCounted
## Sounds you can see: who hears what, what they are told, and the marks on screen. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Sounds = preload("res://scripts/noise.gd")
const Traps = preload("res://scripts/traps.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_noise.save"

var t
var w
var n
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
	w.set_physics_process(false)
	n = w.sounds
	ann = w.S.players["Ann"]
	w._join_player(61, "Bob")
	bob = w.S.players["Bob"]
	bob.peer = 0   # nobody on the other end: nothing is sent
	_telling()
	_from_the_game()
	_marks()
	_footsteps()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _reset() -> void:
	ann.pos = w.map.test_ground
	bob.pos = ann.pos + Vector2(30, 0)
	for p in [ann, bob]:
		p.asleep = false
		p.down = false
		p.act = ""
		p.cs = ""
	n.marks.clear()
	n.own.clear()
	n.recent.clear()
	n.step_next.clear()
	w.S.alarms.clear()


func _telling() -> void:
	_reset()
	var here: Vector2 = ann.pos
	check(Sounds.event_for(ann, "chop", here + Vector2(901, 0), 900.0, 1).is_empty(), "out of range is not heard")
	var far := Sounds.event_for(ann, "chop", here + Vector2(850, 0), 900.0, 1)
	check(far.get("d", -1) == 0 and not far.has("at") and far.s == 1, "off screen: only the direction, and faint")
	check(far.keys().size() == 4, "nothing else is told: no name, no spot")
	check(Sounds.event_for(ann, "chop", here + Vector2(0, 800), 900.0, 1).d == 4, "below is step 4 of 16")
	check(Sounds.event_for(ann, "chop", here + Vector2(0, -800), 900.0, 1).d == 12, "above is step 12 of 16")
	var close := Sounds.event_for(ann, "chop", here + Vector2(100, 40), 900.0, 1)
	check(close.get("at") == here + Vector2(100, 40) and not close.has("d") and close.s == 3, "on screen: the spot, and strong")
	check(Sounds.event_for(ann, "talk", here + Vector2(300, 0), 600.0, 1).is_empty(), "close talk stays a speech bubble")
	check(not Sounds.event_for(ann, "talk", here + Vector2(500, 0), 600.0, 1).is_empty(), "further talk is a mark")
	check(Sounds.range_of("chop", {"quiet_work": true}) == T.CHOP_NOISE_RANGE * 0.5, "the quiet work hook halves chopping")
	check(T.NOISE.has("help"), "the help call is ready")

	_reset()
	w.noise("chop", ann.pos + Vector2(100, 0), bob)
	check(n.marks.size() == 1 and n.marks[0].k == "chop", "a noise in range reaches an awake survivor")
	var id: int = n.marks[0].id
	n.tick(0.5)
	w.noise("chop", ann.pos + Vector2(100, 0), bob)
	check(n.marks.size() == 1 and n.marks[0].id == id, "a repeat refreshes the same mark")
	_reset()
	w.noise("chop", ann.pos + Vector2(100, 0), ann)
	check(n.marks.is_empty() and n.own.size() == 1, "the maker gets only their own faint ripple")
	_reset()
	ann.asleep = true
	w.noise("chop", ann.pos + Vector2(100, 0), bob)
	check(n.marks.is_empty(), "sleepers hear nothing")


func _from_the_game() -> void:
	_reset()
	var a: Vector2 = ann.pos + Vector2(200, -40)
	var alarm := {"id": 1, "kind": "can_alarm", "a": a, "b": a + Vector2(0, 80), "pos": a + Vector2(0, 40), "owner": "Ann", "noise": "can", "left": 4, "quiet": true, "last": -100.0}
	w.S.alarms.append(alarm)
	bob.pos = a + Vector2(10, 40)
	Traps.walked(w, a + Vector2(-10, 40), bob.pos, bob)
	check(n.marks.is_empty(), "moss keeps an alarm silent")
	alarm.quiet = false
	Traps.walked(w, a + Vector2(-10, 40), bob.pos, bob)
	check(n.marks.size() == 1 and n.marks[0].k == "can", "a tripped alarm is seen")

	_reset()
	bob.pos = ann.pos + Vector2(500, 0)
	w.toasts.clear()
	w._on_chat(61, "hello")
	check(n.marks.size() == 1 and n.marks[0].k == "talk" and w.bubbles.get("Bob", {}).is_empty(), "talk at 500: a mark, no words")
	_reset()
	w._on_chat(61, "hello")
	check(n.marks.is_empty() and w.bubbles.get("Bob", {}).get("text", "") == "hello", "talk close by: the words, no mark")

	_reset()
	var third: Dictionary = bob.duplicate(true)
	bob.pos = ann.pos + Vector2(300, 0)
	third.pos = bob.pos + Vector2(20, 0)
	w._land(bob, third, 1.0, false)
	check(n.marks.size() == 1 and n.marks[0].k == "fight", "a fight nearby is seen")

	_reset()
	w._fx("chop", ann.pos)
	var sent: Dictionary = bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	check(not sent.fx.any(func(f): return f.kind == "chop"), "chip markers are not in the shared snapshot")


func _marks() -> void:
	_reset()
	var i := 0
	for kind in ["step", "chop", "talk", "break", "fight", "bridge", "help"]:
		i += 1
		n.hear({"k": kind, "s": 2, "id": i, "d": i})
	var kept: Array = n.marks.map(func(m): return m.k)
	check(kept.size() == 5 and not "step" in kept and not "chop" in kept and "help" in kept, "five marks at most, the least important dropped")
	n.marks.clear()
	for i2 in 6:
		n.hear({"k": "chop", "s": 1, "id": 100 + i2, "d": i2})
		n.marks[-1].born += i2 * 0.001
	check(n.marks.size() == 5 and n.marks.all(func(m): return m.id != 100), "then the oldest goes first")

	_reset()
	var size := Vector2(1280, 720)
	var taken: Array = [Rect2(0, 0, 280, 222), Rect2(1030, 0, 250, 116), Rect2(542, 590, 196, 120)]
	for d in [0, 4, 8, 9, 10, 12, 15]:
		n.marks.clear()
		n.hear({"k": "chop", "s": 1, "id": 1, "d": d})
		n.hear({"k": "fight", "s": 1, "id": 2, "d": d})
		var marks: Array = n.edge_marks(size, ann.pos, 1.5, taken)
		var ok: bool = marks.size() == 2 and marks[0].at.distance_to(marks[1].at) >= 27.0
		for m in marks:
			ok = ok and Rect2(Vector2.ZERO, size).has_point(m.at) and not taken.any(func(r): return r.has_point(m.at))
		check(ok, "edge marks from step %d stay on screen, apart and clear of the HUD" % d)
	n.marks.clear()
	n.hear({"k": "chop", "s": 1, "id": 1, "at": ann.pos + Vector2(50, 0)})
	check(n.edge_marks(size, ann.pos, 1.5, taken).is_empty(), "a spot on screen has no edge mark")
	check(n.edge_marks(size, ann.pos + Vector2(2000, 0), 1.5, taken).size() == 1, "walk away and it moves to the edge")
	for kind in T.NOISE:
		if Sounds.symbol(kind) == null or Sounds.symbol(kind).get_size() != Vector2(16, 16):
			check(false, "symbol for %s is 16 x 16" % kind)


## Under the trees, somebody you can't see is heard walking.
func _footsteps() -> void:
	_reset()
	var spot := Vector2.INF
	for x in range(-2400, 2401, 40):
		for y in range(-2400, 2401, 40):
			var at: Vector2 = w.map.test_ground + Vector2(x, y)
			if spot == Vector2.INF and w.map.decor.under_canopy(at + Vector2(0, -16)):
				spot = at
	check(spot != Vector2.INF, "there is leaf roof on the test island")
	if spot == Vector2.INF:
		return
	ann.pos = spot + Vector2(200, 0)
	while w.map.decor.under_canopy(ann.pos + Vector2(0, -16)) and ann.pos.distance_to(spot) < 245.0:
		ann.pos += Vector2(5, 0)
	bob.pos = spot
	bob.peer = 61
	n.stepped(bob)
	check(n.marks.size() == 1 and n.marks[0].k == "step", "a hidden walker's step is heard")
	n.marks.clear()
	n.tick(0.5)
	n.stepped(bob)
	check(n.marks.is_empty(), "at most one mark a second")
	n.tick(0.6)
	bob["sneaking"] = true
	n.stepped(bob)
	check(n.marks.is_empty() == (bob.pos.distance_to(ann.pos) > T.NOISE_CROUCH_STEP), "a crouched step carries only a short way")
	n.marks.clear()
	bob.erase("sneaking")
	bob.peer = 0
