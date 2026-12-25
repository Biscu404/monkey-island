extends RefCounted
## Burying, markers, how long a grave stands, and what is saved and sent. Run by tests/selftest.gd.

const World = preload("res://scripts/world.gd")
const Graves = preload("res://scripts/graves.gd")
const Parts = preload("res://scripts/island_parts.gd")
const T = preload("res://scripts/tune.gd")
const SAVE := "user://grave_checks.save"

var t
var w
var ann: Dictionary


func run(selftest) -> void:
	t = selftest
	_world()
	_drag_and_bury()
	_marker_and_drawing()
	_save_and_sent()
	_ages_and_fall()
	_admin_buttons()
	_close()


func _world() -> void:
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)
	ann = w.S.players["Ann"]
	w.points["Ann"] = 99
	w.S.corpses.clear()
	w.S.ground.clear()


func _close() -> void:
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _hold(kind: String) -> void:
	ann.slots[0] = null if kind == "" else w._new_item(kind)
	ann.sel = 0


## Stands Ann on open grass or sand, away from every grave.
func _stand(from := Vector2.INF) -> void:
	var start: Vector2 = ann.pos
	for r in range(0, 2000, 40):
		for a in 16:
			var at: Vector2 = start + Vector2.from_angle(a * TAU / 16.0) * r
			if (from == Vector2.INF or at.distance_to(from) > 120.0) and Graves.ground_error(w, at) == "" \
					and w.map.walkable(at + Vector2(-22, 0)) and w.map.decor.trees_near(at, 30.0).is_empty():
				ann.pos = at.round()
				return
	t.check(false, "no open ground found")


func _body(id: int, nm := "Maya") -> Dictionary:
	var c := {"id": id, "name": nm, "pos": ann.pos, "color": ann.color, "died": w.S.time, "bot": false, "days": 9}
	w.S.corpses.append(c)
	return c


func _finish() -> void:
	ann.act_t = ann.act_len
	w._finish(ann)


func _drag_and_bury() -> void:
	_stand()
	var c := _body(900001)
	_hold("")
	Graves.grab(w, ann, c.id)
	t.check(ann.drag == c.id and c.by == "Ann", "E takes hold of a body")
	t.check(is_equal_approx(w._move_mult(ann), T.DRAG_SPEED), "dragging is half speed")
	var bob := {"name": "Bob", "pos": ann.pos, "drag": 0, "asleep": false, "peer": 0}
	Graves.grab(w, bob, c.id)
	t.check(c.by == "Ann" and bob.drag == 0, "one body, one carrier")
	Graves.grab(w, ann, c.id)
	t.check(ann.drag == 0 and not c.has("by"), "E again lets go")
	Graves.grab(w, ann, c.id)
	ann.down = true
	Graves.tick(w)
	t.check(ann.drag == 0 and not c.has("by"), "a carrier who is knocked down lets go")
	ann.down = false
	c.pos = ann.pos

	Graves.start_burying(w, ann)
	t.check(ann.act == "" and w.S.graves.is_empty(), "without a stick nothing is buried")
	_hold("digging_stick")
	Graves.start_burying(w, ann)
	t.check(ann.act == "bury" and is_equal_approx(ann.act_len + T.HOLD_TAP, T.BURY_SECS), "holding E with a stick starts burying")
	w._on_cmd(1, "unhold", null)
	t.check(ann.act == "" and w.S.graves.is_empty(), "stopping halfway buries nothing")
	Graves.start_burying(w, ann)
	var bully: Dictionary = w._new_survivor("Bo", ann.pos + Vector2(20, 0), 0)
	w.S.players["Bo"] = bully
	w._land(bully, ann, 1.0, false)
	t.check(ann.act == "", "being hit stops the burial")
	ann.cs = ""
	ann.hp = 100.0
	ann.act = ""
	w.S.players.erase("Bo")
	var points: int = w.points["Ann"]
	var uses: int = ann.slots[0].get("uses", T.TOOLS.digging_stick.uses)
	Graves.start_burying(w, ann)
	_finish()
	t.check(w.S.graves.size() == 1 and w.S.corpses.is_empty(), "the body is buried")
	t.check(ann.slots[0].uses == uses - 1 and w.points["Ann"] == points, "one dig of the stick, no points")
	t.check(Graves.ground_error(w, ann.pos + Vector2(20, 0)) != "", "no second grave within 40")
	var sea: Vector2 = w.map.bounds.position + Vector2(4, 4)
	t.check(Graves.ground_error(w, sea) != "", "no grave in the sea")


func _marker_and_drawing() -> void:
	var g: Dictionary = w.S.graves[0]
	t.check(w.place_error(ann, "grave_marker", g.pos) == "", "a marker goes on a free mound")
	t.check(w.place_error(ann, "grave_marker", g.pos + Vector2(T.INTERACT_RANGE + 20.0, 0)) != "", "a marker goes nowhere else")
	w._on_build(1, "grave_marker", g.pos + Vector2(8, 4))
	var b: Dictionary = Graves.marker_of(w, g)
	t.check(not b.is_empty() and b.pos == g.pos, "it snaps onto the mound")
	t.check(w.place_error(ann, "grave_marker", g.pos) != "", "one marker to a mound")
	b.done = true
	b.need = {}
	Graves.tick(w)
	t.check(g.has("visit"), "a finished marker starts the count")
	_hold("pen_charcoal")
	w._use_build(ann, b)
	t.check(w.drawing.views.has(1) and w.drawing.views[1].write, "a dipped pen draws on the board")
	var key: String = w.drawing.pic_key(b)
	w.drawing._on_stroke(1, Vector2i(16, 10), Vector2i(20, 14), T.PEN_SIZES[0], false, 1)
	var pic = w.drawing._picture(key)
	t.check(pic.pix[10 * pic.wide + 16] > 0 and pic.pix[10 * pic.wide + 16] != T.CLOTH_CUT, "the ink is on the board")
	t.check(pic.pix[0] == T.CLOTH_CUT, "nothing is drawn outside the planks")
	w.drawing.close(1)
	_hold("resin")
	w._use_build(ann, b)
	t.check(b.get("sealed", false), "resin seals it")
	_hold("pen_charcoal")
	w._use_build(ann, b)
	t.check(not w.drawing.views[1].write, "a sealed board takes no ink")
	w.drawing.close(1)


func _save_and_sent() -> void:
	var g: Dictionary = w.S.graves[0]
	var key: String = w.drawing.pic_key(Graves.marker_of(w, g))
	var before: PackedByteArray = w.drawing._picture(key).pix.duplicate()
	var sent: Dictionary = bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	t.check(not sent.has("graves") and not var_to_str(sent).contains(key), "the 20 Hz update carries no graves and no pictures")
	t.check("graves" in Parts.LISTS, "graves go out when they change")
	w._save()
	w._load_or_new()
	ann = w.S.players["Ann"]
	g = w.S.graves[0]
	var b: Dictionary = Graves.marker_of(w, g)
	t.check(g.name == "Maya" and g.days == 9 and b.sealed, "name, days and seal survive the save")
	t.check(w.drawing._picture(key).pix == before, "the drawing survives the save")


func _ages_and_fall() -> void:
	var g: Dictionary = w.S.graves[0]
	var b: Dictionary = Graves.marker_of(w, g)
	ann.pos = g.pos + Vector2(2000, 0)
	g.visit -= 24.0 * T.DAY
	Graves.tick(w)
	t.check(not g.has("fall"), "it stands for 25 days")
	Graves.visit(w, b)
	t.check(Graves.days_left(w, g) > 24.0, "opening it starts the count again")
	g.visit -= 26.0 * T.DAY
	Graves.tick(w)
	t.check(not g.has("fall"), "it waits for somebody to see it")
	ann.pos = g.pos + Vector2(60, 0)
	ann.asleep = false
	Graves.tick(w)
	t.check(g.has("fall") and Graves.falling(w, b), "then it falls, once")
	var fall: float = g.fall
	t.check(w.break_target(ann).get("id", -1) != b.id, "a falling marker can't be broken")
	Graves.tick(w)
	t.check(g.fall == fall, "the fall is one event")
	w._save()
	w._load_or_new()
	ann = w.S.players["Ann"]
	t.check(w.S.graves.size() == 1 and w.S.graves[0].has("fall"), "a save halfway through a fall loads")
	var key: String = w.drawing.pic_key(Graves.marker_of(w, w.S.graves[0]))
	w.S.time += (T.GRAVE_FALL_SECS + 0.1) * maxf(1.0, w.S.speed)
	Graves.tick(w)
	t.check(w.S.graves.is_empty() and not w.S.builds.any(func(x): return x.kind == "grave_marker"), "afterwards grave and marker are gone")
	t.check(not w.drawing.to_save().has(key), "and its picture leaves the save")

	Graves.add(w, 910000, ann.pos, "Bare", 0)
	w.S.graves[0].since -= 5.1 * T.DAY
	Graves.tick(w)
	t.check(w.S.graves.is_empty(), "a mound without a marker sinks after 5 days")

	for i in T.GRAVE_MAX + 1:
		var made: Dictionary = Graves.add(w, 920000 + i, Vector2(100000 + i * 50, 0), "n", 1)
		w.S.builds.append({"id": 930000 + i, "kind": "grave_marker", "pos": made.pos, "done": true, "cloth": 940000 + i, "grave": made.id, "need": {}, "cost": {}, "owner": "Ann"})
		if i < T.GRAVE_MAX:
			made["visit"] = w.S.time - (100.0 if i == 7 else 1.0)
	Graves.tick(w)
	t.check(w.S.graves.size() == T.GRAVE_MAX and w.S.graves.all(func(x): return x.id != 920007), "the 81st removes the longest unvisited")

	w.S.erase("graves")
	w._save()
	w._load_or_new()
	t.check(w.S.graves is Array and w.S.graves.is_empty(), "a save from before graves loads")


func _admin_buttons() -> void:
	ann = w.S.players["Ann"]
	_stand()
	w.S.graves.clear()
	w.S.builds.clear()
	w.S.corpses.clear()
	ann.asleep = false
	w.peer_names[1] = "Ann"
	w._send_debug("mode", true)
	w._send_debug("grave_body", null)
	t.check(w.S.corpses.size() == 1, "F1 places a body")
	w._send_debug("grave_marked", null)
	t.check(w.S.graves.size() == 1 and not Graves.marker_of(w, w.S.graves[0]).is_empty(), "F1 places a marked grave")
	var since: float = w.S.graves[0].since
	w._send_debug("grave_age", null)
	t.check(is_equal_approx(since - w.S.graves[0].since, 20.0 * T.DAY), "F1 makes it older")
	w._send_debug("grave_fall", null)
	t.check(w.S.graves[0].has("fall"), "F1 lets it fall")
