extends RefCounted
## Bugs found by the bug hunt, one check each. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_bughunt.save"

var t          # the self-test (check)
var w
var ann: Dictionary
var bob: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	_wipe()
	_open()
	w._join_player(61, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 0
	_meal_swapped_away()
	await _debug_menu_fits()
	_close()
	_unreadable_save()
	await _host_dies()
	_wipe()


func _open(networked := false) -> void:
	w = World.new()
	w.setup(true, "Ann", networked)
	w.island_id = "small"
	w.save_path = SAVE
	t.root.add_child(w)
	w.set_physics_process(false)


func _close() -> void:
	t.root.remove_child(w)
	w.free()


func _wipe() -> void:
	for f in [SAVE, SAVE + ".unreadable"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _sim(sec: float) -> void:
	var at := 0.0
	while at < sec:
		w._simulate(0.02)
		at += 0.02


## Eating, then the food leaves your hand and something else lands in that slot before the meal is over.
func _meal_swapped_away() -> void:
	bob.slots = [w._new_item("berries"), null]
	bob.sel = 0
	bob.hunger = 40.0
	ann.slots = [w._new_item("rope"), null]
	ann.sel = 0
	ann.pos = w.map.test_ground
	bob.pos = w.map.test_ground + Vector2(20, 0)
	w._on_cmd(61, "slot", 0)
	w._on_cmd(61, "drop", 0)
	ann.act = "give"
	ann.act_t = 0.0
	ann.act_len = 0.02
	ann.act_target = {"to": "Bob", "slot": 0}
	_sim(T.TIME_EAT + 0.3)
	var rope: bool = bob.slots.any(func(it): return it != null and it.type == "rope")
	check(rope, "a meal that was dropped doesn't eat what was handed to you in its place")
	check(bob.hunger <= 40.0, "and feeds you nothing")


## Every tab of the F1 menu stays as wide as the menu is meant to be: any wider and it runs off the screen.
func _debug_menu_fits() -> void:
	w._send_debug("mode", true)
	w.toggle_debug()
	var menu = w.debug_ui
	var wide: Array = []
	for i in menu.tabs.get_tab_count():
		menu.tabs.current_tab = i
		await t.process_frame
		await t.process_frame
		if menu.size.x > menu.WIDTH:
			wide.append("%s %d" % [menu.tabs.get_tab_title(i), menu.size.x])
	check(wide.is_empty(), "every F1 tab fits the menu's width %s" % ", ".join(wide))
	w.toggle_debug()
	w._send_debug("mode", false)


## A save the game can't read is put aside, never written over.
func _unreadable_save() -> void:
	_wipe()
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string("{ \"half\": a save cut off")
	f.close()
	_open()
	w._save()
	_close()
	var kept := FileAccess.get_file_as_string(SAVE + ".unreadable")
	check(kept.begins_with("{ \"half\""), "a save that can't be read is kept aside before a new island is written")


## Dying as the host of a game others can join must not take the island down with you.
func _host_dies() -> void:
	for networked in [true, false]:
		_wipe()
		_open(networked)
		var left: Array = []
		w.leave.connect(func(why): left.append(why))
		w._join_player(61, "Bob")
		w.S.players["Bob"].peer = 0
		w._die(w.S.players["Ann"], "bled out")
		await t.process_frame
		if not networked:
			check(left.size() == 1, "practising alone, dying still takes you back to the menu")
			_close()
			continue
		check(left.is_empty(), "the host dying doesn't close the island")
		_sim(1.0)
		check(not w.S.players.has("Ann") and w.S.players.has("Bob"), "the host stays dead for the wait, others carry on")
		w.set("back_at", 0)   # the wait is over
		_sim(0.1)
		check(w.S.players.has("Ann") and w._player_of(1) == w.S.players.get("Ann"), "then the host washes up again and can play")
		_close()
