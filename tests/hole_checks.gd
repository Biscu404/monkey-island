extends RefCounted
## The digging stick: holes, fresh earth and the secret. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Holes = preload("res://scripts/holes.gd")
const Craft = preload("res://scripts/craft.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_holes.save"

var t
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_world()
	_dig_and_close()
	_limit_and_cover()
	_secret_and_save()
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


func _close() -> void:
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _hold(kind: String, slot := 0) -> void:
	ann.slots[slot] = null if kind == "" else w._new_item(kind)
	ann.sel = slot


## Stands on open soft ground with nothing to pick up, at least `apart` from `from`.
func _bare_ground(from := Vector2.INF, apart := 0.0) -> void:
	var start: Vector2 = ann.pos
	for r in range(0, 2000, 40):
		for a in 16:
			var at: Vector2 = start + Vector2.from_angle(a * TAU / 16.0) * r
			if from != Vector2.INF and at.distance_to(from) < apart:
				continue
			ann.pos = at
			if Holes.soft(w, at) and w.find_target(at, "Ann").get("kind", "") == "dig":
				return
	ann.pos = start
	check(false, "holes: there is bare soft ground")


## Press E and let the action run out.
func _e(cmd := "interact") -> void:
	w._on_cmd(1, cmd, 0)
	if ann.act != "":
		w._finish(ann)


func _dig_and_close() -> void:
	_hold("")
	_bare_ground_with_stick()
	var at: Vector2 = ann.pos
	_e()
	check(w.S.holes.size() == 1 and w.S.holes[0].open, "holes: E with the stick digs an open hole")
	check(ann.slots[0].uses == T.TOOLS.digging_stick.uses - 1, "holes: a dig uses 1 of the stick")
	ann.slots[1] = w._new_item("stone")
	for i in 4:
		ann.slots[1] = w._new_item("stone")
		ann.sel = 1
		_e("store")
	check(w.S.holes[0].items.size() == T.HOLE_PLACES, "holes: a hole holds 3 things")
	ann.slots[1] = null
	ann.sel = 1
	_e()
	check(w.S.holes[0].items.size() == 2, "holes: E takes one back")
	_e("hold")
	check(not w.S.holes[0].open and w.S.earth.size() == 1, "holes: holding E fills it in and leaves fresh earth")
	ann.slots[1] = null
	ann.sel = 0
	ann.pos = at + Vector2(T.HOLE_FIND - 5.0, 0)
	Holes.dig(w, ann)
	check(w.S.holes.size() == 1 and w.S.holes[0].open and w.S.earth.is_empty(), "holes: digging close by opens the same hole")
	Holes.tick(w, T.HOLE_OPEN_SECS + 1.0)
	check(not w.S.holes[0].open and w.S.holes[0].items.size() == 2, "holes: it fills itself in with what is in it")


func _bare_ground_with_stick() -> void:
	_hold("digging_stick")
	_bare_ground()


func _limit_and_cover() -> void:
	_hold("digging_stick")
	for i in 3:
		_bare_ground(ann.pos, 100.0)
		_e()
		var h: Dictionary = Holes.open_at(w, ann.pos, "Ann")
		if not h.is_empty():
			h.items.append(w._new_item("stone"))
			Holes.close(w, h)
	check(Holes.owned(w, "Ann") == T.HOLE_MAX, "holes: no more than 3 each")
	var spot: Vector2 = w.S.earth.back().pos
	ann.pos = spot
	_hold("moss")
	var before: int = w.S.earth.size()
	Holes.cover(w, ann)
	check(w.S.earth.size() == before - 1 and ann.slots[0] == null, "holes: moss covers fresh earth and is used up")
	w.S.time += T.HOLE_EARTH_DAYS * T.DAY + 1.0
	Holes.tick(w, 0.1)
	check(w.S.earth.is_empty(), "holes: fresh earth is gone after a day")


func _secret_and_save() -> void:
	var h: Dictionary = w.S.holes[0]
	Holes._fresh(w, h.pos)
	var other := Holes.view(w, "Bob", h.pos)
	check(other.holes.is_empty() and other.earth.size() == 1 and other.earth[0].keys() == ["id", "pos"], "holes: others get only anonymous fresh earth")
	var shot: Dictionary = bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	check(not shot.has("holes") and not shot.has("earth"), "holes: not in the snapshot")
	var parts: Dictionary = w.Parts.all(w.S)
	check(not parts.has("holes") and not parts.has("earth"), "holes: not in the island's parts")
	var n: int = w.S.holes.size()
	w._save()
	w._load_or_new()
	check(w.S.holes.size() == n and w.S.holes[0].items.size() == 2, "holes: saved and loaded with what is in them")
