extends SceneTree
## Headless rules check. Run:
##   Godot_console.exe --headless --path "D:\Monkey Island" -s res://tests/selftest.gd

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")

var w
var fails := 0


func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func wait(sec: float) -> void:
	var end := Time.get_ticks_msec() + int(sec * 1000)
	while Time.get_ticks_msec() < end:
		await process_frame


func _initialize() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(World.SAVE_PATH))
	w = World.new()
	w.setup(true, "Ann", false)
	root.add_child(w)
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var ann: Dictionary = w.S.players["Ann"]
	# a second (local, fake) survivor to fight and steal
	w._join_player(99, "Bob")
	var bob: Dictionary = w.S.players["Bob"]

	ann.pos = T.PALMS[0] + Vector2(0, 10)
	w._on_cmd(1, "interact", 0)
	check(ann.act == "palm", "pressing E at a palm starts climbing")
	await wait(T.TIME_PICK + 0.3)
	check(ann.slots[0] != null and ann.slots[0].type == "coconut", "coconut lands in slot 1")

	ann.pos = T.WRECK_POS + Vector2(0, 40)
	w._on_cmd(1, "interact", 0)
	await wait(T.TIME_SEARCH + 0.3)
	check(ann.slots[1] != null and ann.slots[1].type in ["can", "bottle"], "searching the wreck gives a can or bottle")
	check(w._wreck_left() == 15, "wreck loot went down by one")

	w._on_cmd(1, "interact", 0)
	check(ann.act == "", "hands full blocks a third item")

	var before: float = ann.hunger
	w._on_cmd(1, "use", 0)
	await wait(T.TIME_EAT + 0.3)
	check(ann.hunger > before and ann.slots[0] == null, "eating the coconut fills hunger and empties the slot")

	ann.pos = Vector2(0, 120)
	w._on_cmd(1, "build", 0)
	await wait(T.TIME_BUILD + 0.3)
	check(w.S.stashes.size() == 1, "stash built")
	w._on_cmd(1, "store", 0)
	await wait(T.TIME_STORE + 0.3)
	check(w.S.stashes[0].items.size() == 1 and ann.slots[1] == null, "item stored in stash")

	bob.pos = Vector2(10, 120)
	w._on_cmd(99, "interact", 0)
	await wait(T.TIME_TAKE + 0.3)
	check(bob.slots[0] != null and w.S.stashes[0].items.is_empty(), "Bob can steal from Ann's stash")

	ann.pos = T.SPRING_POS + Vector2(0, 20)
	bob.pos = ann.pos + Vector2(20, 0)
	w._on_cmd(1, "interact", 0)
	await wait(0.5)
	w._on_cmd(99, "attack", 0)
	check(ann.act == "" and ann.hp < 100, "getting hit interrupts and hurts")

	bob.asleep = true
	var hp: float = bob.hp
	ann.cd = 0
	w._on_cmd(1, "attack", 0)
	check(bob.hp == hp, "sleeping bodies can't be hit")
	bob.asleep = false

	ann.hp = 5
	ann.slots[0] = {"type": "can", "born": 0.0}
	ann.cd = 0
	bob.cd = 0
	bob.pos = ann.pos + Vector2(10, 0)
	w._on_cmd(99, "attack", 0)
	check(ann.hp == 100 and ann.slots[0] == null and w.S.ground.size() >= 1, "knocked out: drops items, wakes at wreck")

	var food0: float = w.S.food_acc
	var palms0 := 0
	for n in w.S.palms:
		palms0 += n
	w.S.speed = 600.0
	await wait(1.0)
	var palms1 := 0
	for n in w.S.palms:
		palms1 += n
	check(palms1 > palms0 or w.S.food_acc > food0, "coconuts regrow on world time")

	print("RESULT: ", "ALL PASS" if fails == 0 else "%d FAILED" % fails)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(World.SAVE_PATH))
	quit(fails)
