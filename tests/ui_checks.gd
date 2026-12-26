extends RefCounted
## The wooden HUD's rules: the pixel letters, when a low bar speaks, what the marker and the build reach
## says and how messages are kept. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Hud = preload("res://scripts/hud.gd")
const Pix = preload("res://scripts/pix.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_ui.save"

var t          # the self-test (check)


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_letters()
	_warnings()
	_prompt_and_messages()


func _letters() -> void:
	var missing := ""
	for ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:;!?'()-+/%ăâîșțĂÂÎȘȚ":
		if not Pix.Data.GLYPHS.has(ch):
			missing += ch
	check(missing == "", "pixel letters: missing " + missing)
	check(Pix.width("ab") > Pix.width("a") and Pix.width("") == 0.0, "pixel letters: widths")


func _warnings() -> void:
	var said := {}
	check(Hud.warning(said, "water", 60.0) == "", "warnings: a full bar says nothing")
	check(Hud.warning(said, "water", 24.0) == "Your throat is dry. Find water soon.", "warnings: under 25")
	check(Hud.warning(said, "water", 20.0) == "", "warnings: only once")
	check(Hud.warning(said, "water", 9.0) == "You need water now.", "warnings: one more under 10")
	check(Hud.warning(said, "water", 0.0) == "", "warnings: and only once")
	Hud.warning(said, "water", 30.0)
	check(Hud.warning(said, "water", 9.0) == "", "warnings: a sip that stays under 35 doesn't bring them back")
	Hud.warning(said, "water", 36.0)
	check(Hud.warning(said, "water", 24.0) != "", "warnings: back above 35, then low again, speaks again")
	check(Hud.warning(said, "food", 5.0) == "You're starving. Eat now.", "warnings: joining nearly empty says the worse one")


func _prompt_and_messages() -> void:
	var w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)
	w.set_process(false)

	w.toasts.clear()
	for msg in ["one", "two", "three", "four", "two"]:
		w._toast(msg)
	check(w.toasts.map(func(x): return x.text) == ["three", "four", "two"], "messages: three at most, the same one once: %s" % [w.toasts.map(func(x): return x.text)])

	var ann: Dictionary = w.S.players["Ann"]
	ann.slots = [null, null]
	w.S.ground.clear()
	w.S.builds.clear()
	var wall := {"id": 9003, "kind": "leaf_wall", "pos": w.snap_build("leaf_wall", ann.pos + Vector2(40, 0)), "owner": "Ann", "done": true, "have": {}, "on": [], "hp": 100.0}

	# one mark, only on a thing E acts on
	var table := {"id": 9004, "kind": "crafting_table", "pos": ann.pos + Vector2(20, 0), "owner": "Ann", "done": true, "have": {}, "on": [], "hp": 100.0}
	w.S.builds.append(table)
	var mark: Dictionary = w.marker(ann)
	check(not mark.is_empty() and mark.at.x == roundf(table.pos.x), "marker: over the table E would use: %s" % [mark])
	ann.act = "busy"
	check(w.marker(ann).is_empty(), "marker: none while you act")
	ann.act = ""

	# the pixel circle is the server's circle, to within one pixel
	var off := 0.0
	for p in World.reach_edge(T.BUILD_REACH):
		off = maxf(off, absf(p.length() - T.BUILD_REACH))
	check(off <= World.REACH_PIXEL, "reach: drawn where the server draws the line (off by %.1f)" % off)

	# a chest may touch a wall, from either side, but not stand in it
	w.S.builds.clear()
	w.S.builds.append(wall)
	var near: float = T.WALL_SIZE * 0.5 + T.STASH_HALF
	for d in [Vector2(-near, 0), Vector2(near, 0), Vector2(0, -near), Vector2(0, near)]:
		var said: String = w.place_error(ann, "chest", wall.pos + d)
		check(not said.begins_with("Too close to something already") and not said.begins_with("Too far"), "chest: touches a wall at %s: %s" % [d, said])
	# a trunk would answer first: move the wall and Ann to where none is near
	var home: Vector2 = ann.pos
	for i in 400:
		var shift := Vector2(i % 20 - 10, i / 20 - 10) * 24.0
		var spot: Vector2 = wall.pos + shift
		if w.map.walkable(spot + Vector2(near - 2.0, 0)) and not w.map.decor.near_trunk(spot + Vector2(near - 2.0, 0), 20.0):
			wall.pos = spot
			ann.pos = home + shift
			break
	check(w.place_error(ann, "chest", wall.pos + Vector2(near - 2.0, 0)) == "Too close to something already there.", "chest: not inside a wall")
	ann.pos = home
	w.S.builds.clear()
	w.S.stashes.append({"id": 9005, "kind": "chest", "pos": wall.pos + Vector2(-near, 0), "owner": "Ann", "items": []})
	check(w.place_error(ann, "leaf_wall", wall.pos) != "Too close to a stash.", "wall: goes up right beside a chest")
	w.S.stashes.clear()

	var small: Rect2 = w.slot_rect(0, 2, Vector2(1280, 720))
	check(is_equal_approx(small.size.x, 68.0 * T.UI_SCALE) and w.slot_at(small.get_center(), 2, Vector2(1280, 720)) == 0, "slots: clicks land on the smaller slots")

	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
