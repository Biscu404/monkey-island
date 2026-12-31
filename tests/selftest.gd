extends SceneTree
## Headless rules check. Run:
##   Godot_console.exe --headless --path "D:\Monkey Island" -s res://tests/selftest.gd

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")

const TEST_SAVE := "user://selftest.save"   # never touches the real island

var w
var fails := 0


func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


## Runs the host forward by `sec` seconds right now (no real waiting).
func sim(sec: float) -> void:
	var t := 0.0
	while t < sec:
		w._simulate(0.02)
		t += 0.02


## Did a hit for `range_` (times `mult`) take `p` down from full health?
func hurt_by(p: Dictionary, range_: Array, mult := 1.0) -> bool:
	var lost: float = 100.0 - p.hp
	return lost >= range_[0] * mult - 0.5 and lost <= range_[1] * mult + 0.5


## Selecting a slot, using it, fighting with it, and switching in the middle of a swing.
func _slot_checks(ann: Dictionary, bob: Dictionary) -> void:
	fresh(ann, bob)
	check(w._sel(bob) == 0 and bob.slots.size() == T.HAND_SLOTS, "slot 1 is selected at the start")
	bob.slots = [{"type": "can", "born": w.S.time}, {"type": "can", "born": w.S.time}]
	bob.hunger = 40.0
	w._on_cmd(99, "slot", 1)
	check(bob.sel == 1 and bob.act == "" and bob.slots[1] != null, "the first press only selects, it eats nothing")
	w._on_cmd(99, "slot", 1)
	check(bob.act == "eat" and bob.act_target.slot == 1, "pressing the selected number again eats that slot's item")
	w._on_cmd(99, "slot", 0)
	await wait(T.TIME_EAT + 0.3)
	check(bob.slots[1] == null and bob.slots[0] != null and bob.hunger > 40.0, "selecting mid-meal doesn't change what is eaten")
	bob.slots = [null, null]
	w._on_cmd(99, "slot", 1)
	check(bob.sel == 1 and bob.act == "", "an empty slot can be selected")
	w._on_cmd(99, "slot", 7)
	check(bob.sel == 1, "a slot that doesn't exist is ignored")

	# fighting: branch selected, branch carried but not selected, something that is no weapon, empty slot
	fresh(ann, bob)
	ann.pos = bob.pos + Vector2(-46, 0)
	bob.aim = Vector2(-1, 0)
	bob.slots = [{"type": "coconut", "born": w.S.time}, {"type": "branch", "born": 0.0}]
	check(w._weapon(bob).label == "Fists", "a branch in the other slot doesn't count")
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(ann.hp == 100.0, "with a coconut selected you can't reach like a branch")
	sim(1.0)
	w._on_cmd(99, "slot", 1)
	check(w._weapon(bob).label == "Branch" and w._fight_item(bob) == "branch", "selecting the branch fights with it")
	bob.sel = 0
	bob.slots[0] = null
	check(w._weapon(bob).label == "Fists" and w._fight_item(bob) == "", "an empty slot is bare hands")

	# switching during a swing only counts from the next one
	w._on_cmd(99, "slot", 1)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(0.1)
	w._on_cmd(99, "slot", 0)
	check(bob.sel == 0 and w._fight_item(bob) == "branch", "switching mid-swing keeps the branch in this swing")
	sim(T.WEAPONS.branch.wind)
	check(hurt_by(ann, T.WEAPONS.branch.quick), "that swing still hits like a branch")
	sim(1.0)
	check(w._fight_item(bob) == "" and w._weapon(bob).label == "Fists", "afterwards you are bare handed")
	ann.hp = 100.0
	ann.pos = bob.pos + Vector2(-46, 0)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(0.1)
	w._on_cmd(99, "slot", 1)
	sim(T.FIST.wind)
	check(ann.hp == 100.0, "drawing the branch mid-punch doesn't lengthen that punch")

	# drop and give act on the selected slot only
	fresh(ann, bob)
	bob.slots = [{"type": "can", "born": 0.0}, {"type": "stone", "born": 0.0}]
	bob.sel = 1
	var on_ground: int = w.S.ground.size()
	w._on_cmd(99, "drop", 0)
	check(bob.slots[1] == null and bob.slots[0] != null and w.S.ground.size() == on_ground + 1, "G drops the selected item")
	bob.sel = 1
	w._on_cmd(99, "give", 0)
	check(bob.act == "", "an empty selected slot has nothing to give")
	w.S.ground.pop_back()


## The fight timings in real seconds, so a changed number shows up here.
func _timing_checks(ann: Dictionary, bob: Dictionary) -> void:
	fresh(ann, bob)   # a quick fist strike lands 0.30 s after the press
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(0.26)
	check(ann.hp == 100.0, "a quick punch has not landed at 0.26 s")
	sim(0.08)
	check(ann.hp < 100.0, "a quick punch has landed by 0.34 s")

	fresh(ann, bob)   # a heavy takes HEAVY_HOLD to charge, then swings shortly after you let go
	w._on_cmd(99, "strike_down", 0)
	sim(T.HEAVY_HOLD - 0.05)
	check(not bob.heavy, "not charged just before HEAVY_HOLD")
	sim(0.1)
	check(bob.heavy and ann.hp == 100.0, "charged at HEAVY_HOLD, and waiting for you")
	w._on_cmd(99, "strike_up", 0)
	sim(T.HEAVY_RELEASE_WIND - 0.05)
	check(ann.hp == 100.0, "a released heavy can be seen coming")
	sim(0.1)
	check(ann.hp < 100.0, "a heavy lands HEAVY_RELEASE_WIND after letting go")

	fresh(ann, bob)   # a heavy you keep holding swings by itself at HEAVY_MAX_HOLD
	w._on_cmd(99, "strike_down", 0)
	sim(T.HEAVY_MAX_HOLD + T.HEAVY_RELEASE_WIND - 0.07)
	check(ann.hp == 100.0, "a held heavy has not swung before HEAVY_MAX_HOLD")
	sim(0.12)
	check(ann.hp < 100.0, "a held heavy swings by itself")
	w._on_cmd(99, "strike_up", 0)

	fresh(ann, bob)   # the shield stays yellow (parry) for 0.45 s
	w._on_cmd(1, "guard_down", 0)
	sim(0.1)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(0.32)
	check(bob.cs == "stagger" and w.S.fx.back().kind == "parry", "a shield raised 0.40 s before the hit still parries")
	w._on_cmd(1, "guard_up", 0)

	fresh(ann, bob)
	w._on_cmd(1, "guard_down", 0)
	sim(0.22)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(0.32)
	check(w.S.fx.back().kind == "block", "a shield raised 0.52 s before the hit only blocks")
	w._on_cmd(1, "guard_up", 0)
	sim(1.0)
	fresh(ann, bob)   # fists are a close scuffle: reach 32
	ann.pos = bob.pos + Vector2(-37, 0)
	bob.aim = Vector2(-1, 0)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(0.4)
	check(ann.hp == 100.0, "a fist no longer reaches 37 units")
	sim(1.0)


## Both fighters ready: side by side 26 units apart (a faces b), full health and stamina, empty hands, nothing pending.
func fresh(a: Dictionary, b: Dictionary, keep_pos := false) -> void:
	for p in [a, b]:
		p.hp = 100.0
		p.stam = T.STAM_MAX
		p.hunger = 70.0
		p.thirst = 70.0
		p.cs = ""
		p.cs_t = 0.0
		p.heavy = false
		p.want_strike = false
		p.want_guard = false
		p.guard_t = 99.0
		p.guard_cd = 0.0
		p.buf = ""
		p.down = false
		p.want_aim = Vector2.ZERO
		p.downs = 0
		p.calm_t = 0.0
		p.act = ""
		p.input = Vector2.ZERO
		p.asleep = false
		p.slots = [null, null]
		p.sel = 0
		p.swing = 0.0
	w.S.fx.clear()
	if not keep_pos:
		a.pos = w.map.test_ground
		b.pos = w.map.test_ground + Vector2(26, 0)
	a.aim = (b.pos - a.pos).normalized()
	b.aim = (a.pos - b.pos).normalized()


## Health regrows a hair while the clock runs, so compare with a little room.
func near(a: float, b: float) -> bool:
	return absf(a - b) < 0.5


func wait(sec: float) -> void:
	# counted in game ticks, not wall-clock: a slow first frame makes the game fall behind the real clock
	var end := Engine.get_physics_frames() + ceili(sec * Engine.physics_ticks_per_second)
	while Engine.get_physics_frames() < end:
		await process_frame


func _initialize() -> void:
	var err := DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	print("removed old test save: ", err)
	w = World.new()
	w.setup(true, "Ann", false)
	w.save_path = TEST_SAVE
	root.add_child(w)
	_run.call_deferred()


func _run() -> void:
	await process_frame
	# without a writable save the checks further down crash half way and never quit: stop here instead
	w._save()
	if not str_to_var(FileAccess.get_file_as_string(TEST_SAVE)) is Dictionary:
		print("FAIL can't write and read back ", ProjectSettings.globalize_path(TEST_SAVE), " (is the user folder writable?)")
		quit(1)
		return
	# -- --only=fire_checks,campfire_checks runs just those files
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			for file in a.substr(7).split(","):
				await load("res://tests/%s.gd" % file).new().run(self)
			print("RESULT: ", "ALL PASS" if fails == 0 else "%d FAILED" % fails)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
			quit(fails)
			return
	var ann: Dictionary = w.S.players["Ann"]
	check(ann.xp is Dictionary and ann.xp.is_empty(), "new survivors start with no skill XP")
	# a second (local, fake) survivor to fight and steal
	w._join_player(99, "Bob")
	var bob: Dictionary = w.S.players["Bob"]
	bob.peer = 0   # a fake survivor: nobody to send toasts to

	var nut_palms: Array = w.map.decor.palms_near(w.map.spawns[0], 4000.0).filter(func(x): return w.coconuts(x.key) > 0)
	ann.pos = nut_palms[0].pos + Vector2(0, 10)
	w._on_cmd(1, "interact", 0)
	check(ann.act == "palm", "pressing E at a palm starts climbing")
	await wait(T.TIME_PICK + 0.3)
	check(ann.slots[0] != null and ann.slots[0].type == "coconut", "coconut lands in slot 1")

	ann.pos = w.map.wreck + Vector2(0, 40)
	w._on_cmd(1, "interact", 0)
	await wait(T.TIME_SEARCH + 0.3)
	check(ann.slots[1] != null and ann.slots[1].type in T.WRECK_LOOT, "searching the wreck gives a can, a bottle or steel")
	check(w._wreck_left() == 18, "wreck loot went down by one")

	w._on_cmd(1, "interact", 0)
	check(ann.act == "", "hands full blocks a third item")

	var before: float = ann.hunger
	ann.slots[0] = w._new_item("half_coconut")
	w._on_cmd(1, "slot", 0)   # slot 1 is selected, so this eats
	await wait(T.TIME_EAT + 0.3)
	check(ann.hunger > before and ann.slots[0].type == "shell", "eating half a coconut fills hunger and leaves the shell")
	ann.slots[0] = null

	ann.pos = w.map.test_ground + Vector2(0, 120)
	var held: Array = ann.slots.duplicate()
	w._on_build(1, "leaf_stash", ann.pos)
	for i in 2:
		ann.slots = [{"type": "palm_leaf", "born": 0.0}, null]
		w._on_cmd(1, "interact", 0)
		await wait(T.TIME_ADD + 0.3)
	ann.slots = held
	ann.sel = 0
	check(w.S.stashes.size() == 1, "stash built")
	w._on_cmd(1, "store", 0)
	check(ann.act == "", "an empty selected slot has nothing to store")
	w._on_cmd(1, "slot", 1)
	w._on_cmd(1, "store", 0)
	await wait(T.TIME_STORE + 0.3)
	check(w.S.stashes[0].items.size() == 1 and ann.slots[1] == null, "item stored in stash")

	bob.pos = w.map.test_ground + Vector2(10, 120)
	w._on_cmd(99, "interact", 0)
	await wait(T.TIME_TAKE + 0.3)
	check(bob.slots[0] != null and w.S.stashes[0].items.is_empty(), "Bob can steal from Ann's stash")

	# --- combat: strike / guard / step (the server decides every hit; sim() runs the host for real-time-free seconds)
	var branches := 0
	var stones := 0
	for g in w.S.ground:
		branches += int(g.item.type == "branch")
		stones += int(g.item.type == "stone")
	check(branches == 2 and stones == 2, "two branches and two stones lie near the start")

	ann.pos = w.map.spring + Vector2(0, 20)
	bob.pos = ann.pos + Vector2(20, 0)
	w._on_cmd(1, "interact", 0)
	await wait(0.5)
	fresh(ann, bob, true)
	ann.act = "water"
	ann.act_len = 3.0
	bob.aim = Vector2(-1, 0)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	check(bob.cs == "wind" and ann.hp == 100.0, "a strike winds up first: no damage yet")
	sim(T.FIST.wind + 0.05)
	check(ann.act == "" and hurt_by(ann, T.FIST.quick), "light fist hit: damage, and it interrupts the action")
	check(w.S.fx.size() > 0 and w.S.fx[0].kind == "hit", "a hit marker is sent for everyone nearby to see")
	sim(1.0)
	check(bob.cs == "" and is_equal_approx(ann.pos.distance_to(bob.pos), 20.0 + T.KNOCKBACK), "hit pushes the target back")

	fresh(ann, bob)
	bob.asleep = true
	ann.aim = Vector2(1, 0)
	w._on_cmd(1, "strike_down", 0)
	w._on_cmd(1, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(bob.hp == 100.0, "sleeping bodies can't be hit")
	bob.asleep = false
	check(w.S.fx.back().kind == "miss", "a swing at nothing shows a miss")

	fresh(ann, bob)   # guard beats strike: the block costs stamina, no damage
	ann.aim = Vector2(1, 0)
	w._on_cmd(1, "guard_down", 0)
	check(ann.cs == "guard", "right mouse raises the guard")
	sim(0.4)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(ann.hp == 100.0 and is_equal_approx(ann.stam, T.STAM_MAX - T.BLOCK_COST) and w.S.fx.back().kind == "block", "guard blocks a light strike (costs stamina)")

	fresh(ann, bob)   # a guard raised just as the hit lands is a parry
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(0.15)
	w._on_cmd(1, "guard_down", 0)
	sim(0.2)
	check(ann.hp == 100.0 and bob.cs == "stagger" and w.S.fx.back().kind == "parry", "parry staggers the attacker")
	sim(T.PARRY_STAGGER + 0.1)
	check(bob.cs == "", "the stagger wears off")

	fresh(ann, bob)   # heavy beats guard
	w._on_cmd(1, "guard_down", 0)
	sim(0.4)
	w._on_cmd(99, "strike_down", 0)
	sim(T.FIST.wind + 0.05)
	check(bob.cs == "wind" and not bob.heavy and ann.hp == 100.0, "holding past the light wind-up does not fire; it keeps charging")
	sim(T.HEAVY_HOLD - T.FIST.wind + 0.05)
	check(bob.heavy and w.S.fx.back().kind == "charge", "holding long enough charges a heavy (with a pop everyone sees)")
	w._on_cmd(99, "strike_up", 0)
	sim(T.HEAVY_RELEASE_WIND + 0.05)
	check(ann.cs == "stagger" and ann.hp == 100.0 and ann.stam < T.STAM_MAX - T.GUARD_BREAK_STAM + 1.0, "heavy breaks the guard")

	fresh(ann, bob)   # a guard raised just in time parries a heavy too; a swing leaves no instant guard
	w._on_cmd(99, "strike_down", 0)
	sim(T.HEAVY_HOLD + 0.05)
	w._on_cmd(99, "strike_up", 0)
	sim(0.1)
	w._on_cmd(1, "guard_down", 0)
	sim(T.HEAVY_RELEASE_WIND)
	check(ann.hp == 100.0 and bob.cs == "stagger" and w.S.fx.back().kind == "parry", "a timed guard parries a heavy")

	fresh(ann, bob)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind * 0.5)
	w._set_aim(bob, Vector2(0, 1))
	sim(0.05)
	check(absf(bob.aim.angle_to(Vector2(-1, 0))) < deg_to_rad(T.STRIKE_TURN * 0.1), "mid-swing the aim turns slowly: %s" % bob.aim)
	sim(T.FIST.wind * 0.5 + T.FIST.recover)
	w._on_cmd(99, "guard_down", 0)
	check(bob.cs != "guard", "no guard straight after your own swing")
	sim(T.STRIKE_GUARD_DELAY + 0.05)
	check(bob.cs == "guard", "the guard comes up after the short pause")
	w._on_cmd(99, "guard_up", 0)

	fresh(ann, bob)   # a hold shorter than the heavy time is a light strike, fired on release
	w._on_cmd(99, "strike_down", 0)
	sim(T.FIST.wind + 0.05)
	w._on_cmd(99, "strike_up", 0)
	sim(0.05)
	check(not bob.heavy and hurt_by(ann, T.FIST.quick), "a medium hold is still a light strike")

	fresh(ann, bob)   # step beats heavy
	w._on_cmd(99, "strike_down", 0)
	sim(T.HEAVY_HOLD + 0.05)
	w._on_cmd(99, "strike_up", 0)
	sim(0.1)
	w._on_cmd(1, "step", 0)
	check(ann.cs == "step", "space starts a step")
	sim(T.HEAVY_RELEASE_WIND + 0.3)
	check(ann.hp == 100.0 and ann.pos.distance_to(bob.pos) > 100.0 and ann.stam < T.STAM_MAX, "stepping out of a heavy: no hit, stamina spent")

	fresh(ann, bob)   # hits from behind do extra damage
	ann.aim = Vector2(-1, 0)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(hurt_by(ann, T.FIST.quick, T.BACK_MULT), "hit from behind does extra damage")

	fresh(ann, bob)   # a guard doesn't cover your back
	ann.aim = Vector2(-1, 0)
	w._on_cmd(1, "guard_down", 0)
	sim(0.4)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(ann.hp < 100.0, "guarding doesn't stop a hit from behind")

	fresh(ann, bob)   # weapons: reach differs, fists are the fallback
	ann.pos = bob.pos + Vector2(-46, 0)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(ann.hp == 100.0, "fists can't reach 55 units")
	sim(1.0)
	bob.slots[1] = {"type": "branch", "born": 0.0}
	w._on_cmd(99, "slot", 1)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.WEAPONS.branch.wind + 0.05)
	check(hurt_by(ann, T.WEAPONS.branch.quick), "a branch reaches further")
	sim(1.0)   # let the swing finish
	bob.slots[1] = null
	bob.sel = 0
	bob.slots[0] = {"type": "can", "born": 0.0}
	check(w._weapon(bob).label == "Fists", "any other held item fights like a fist")
	bob.slots[0] = {"type": "stone", "born": 0.0}
	w._on_cmd(99, "slot", 0)
	check(bob.act == "", "a stone can't be eaten")
	await _slot_checks(ann, bob)
	_timing_checks(ann, bob)

	fresh(ann, bob)   # stamina: a hungry fighter has less of it, and an empty one can't strike
	ann.hunger = 0.0
	w._tick_player(ann, 0.02, 0.0)
	check(ann.stam <= w.stam_max(ann) * T.STAM_HUNGRY_FLOOR + 0.01, "hungry: smaller stamina pool")
	ann.hunger = 70.0
	bob.stam = 3.0
	w._on_cmd(99, "strike_down", 0)
	check(bob.cs == "", "no stamina, no strike")
	w._on_cmd(99, "strike_up", 0)

	# knockout: downed, not dead. Rob, revive, bleed out, finish off.
	fresh(ann, bob)
	ann.slots[0] = {"type": "can", "born": 0.0}
	bob.slots = [null, null]
	ann.hp = 1.0
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(w.S.players.has("Ann") and ann.down and ann.hp == 0.0, "0 HP in a fight = downed, not dead")
	sim(1.0)
	ann.pos = bob.pos + Vector2(-26, 0)   # (the hit pushed them back: step close again)
	check(w.find_target(bob.pos, "Bob").get("kind", "") == "downed", "a downed survivor can be interacted with")
	w._on_cmd(99, "interact", 0)
	check(bob.act == "rob", "E on a downed survivor starts robbing")
	sim(T.TIME_ROB + 0.1)
	check(bob.slots[0] != null and bob.slots[0].type == "can" and ann.slots[0] == null, "robbed their hand slots")
	w._on_cmd(99, "revive", 0)
	check(bob.act == "revive", "C starts a revive")
	sim(T.REVIVE_TIME + 0.1)
	check(not ann.down and near(ann.hp, T.REVIVE_HP), "revived: back up with some health")
	bob.stam = 100.0
	ann.pos = bob.pos + Vector2(-26, 0)
	bob.aim = Vector2(-1, 0)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(ann.hp < T.REVIVE_HP and w.S.fx.back().kind == "hit", "a revived survivor can be hurt again at once")
	sim(1.0)
	fresh(ann, bob)
	ann.xp["fishing"] = 100
	ann.hp = 1
	ann.slots[0] = {"type": "can", "born": 0.0}
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(ann.down and w.S.players.has("Ann"), "downed again")
	ann.pos = bob.pos + Vector2(-26, 0)
	sim(1.0)
	w._on_cmd(99, "finish", 0)
	check(bob.act == "finish", "X starts finishing them off")
	sim(T.FINISH_TIME + 0.1)
	check(not w.S.players.has("Ann") and w.S.ground.size() >= 1, "finished off: survivor is deleted, items drop")
	check(w.S.corpses.size() == 1 and w.S.corpses[0].name == "Ann", "a corpse marks where Ann died")
	# starting over: a new survivor with 25% of the old XP, full health, random beach, after the cooldown
	check(w._join_player(98, "Ann") == "", "cooldown blocks an immediate restart")
	w.respawn_at.clear()
	w._join_player(1, "Ann")
	ann = w.S.players["Ann"]
	check(ann.hp == 100.0 and ann.slots[0] == null and ann.pos.distance_to(w.map.spawns[w.map.nearest_spawn(ann.pos)]) < 450.0, "new survivor: full health, empty hands, on one of the 8 beaches")
	check(int(ann.xp.get("fishing", 0)) == 25, "new survivor keeps 25% of the old skill XP")
	ann.xp = {}
	w._join_player(98, "Cy")
	var cy: Dictionary = w.S.players["Cy"]
	cy.hp = 0.0
	cy.hunger = 0.0
	cy.thirst = 0.0
	w._tick_player(cy, 0.01, 0.01)
	check(w.S.players.has("Cy") and cy.down, "starving at 0 health is a collapse first")
	cy.down_t = w.bleed_time(cy)
	w._tick_player(cy, 0.01, 0.01)
	check(not w.S.players.has("Cy") and w.S.corpses.size() == 2, "dying of hunger/thirst/hp 0 is permanent too")
	w.S.time += T.CORPSE_DAYS * T.DAY + 10.0
	w._spoil()
	check(w.S.corpses.is_empty(), "old corpses fade away")
	w._join_player(96, "Dee")
	var dee: Dictionary = w.S.players["Dee"]
	dee.peer = 0
	w._down(dee, w.S.players["Bob"])
	dee.down_t = T.BLEED_OUT[0] - 0.05
	sim(0.1)
	check(not w.S.players.has("Dee") and w.S.corpses.size() == 1, "a downed survivor nobody helps bleeds out and dies for good")

	for k in w.S.stock:
		w.S.stock[k] = 0.0
	w.S.speed = 600.0
	await wait(1.0)
	check(w.food_held() > 0.0, "food grows back on world time")
	for k in w.S.stock:
		w.S.stock[k] = w.stock_cap(k)

	# fishing: stand on the jetty, E casts, fish land in a hand and give Fishing XP
	ann.slots = [{"type": "fishing_rod", "born": w.S.time, "uses": 999}, null]
	ann.sel = 0
	ann.act = ""
	ann.pos = w.map.fish_stand
	w.S.stock[w.map.thing("fish", 0).key] = 200.0   # plenty: what a spot holds is checked in food_checks.gd
	check(w.find_target(ann.pos).get("kind", "") == "fish", "the jetty is a fishing spot")
	w._on_cmd(1, "interact", 0)
	check(ann.act == "fish" and is_equal_approx(ann.act_len, T.FISH_TIME), "E on the jetty casts (10 s at Fishing 0)")
	var casts := 0
	while ann.slots[1] == null and casts < 60:
		if ann.act == "":
			w._on_cmd(1, "interact", 0)
		ann.act_len = 0.05   # don't wait 10 s per cast in the test
		casts += 1
		await wait(0.12)
	check(ann.slots[1] != null and ann.slots[1].type == "fish", "a cast lands a raw fish (after %d casts)" % casts)
	check(int(ann.xp.get("fishing", 0)) >= T.XP_CATCH, "a fish gives Fishing XP")
	ann.slots[1].born = w.S.time - T.DAY * 1.01
	check(w._rotten(ann.slots[1]), "raw fish rots after a day")
	ann.xp["fishing"] = Sk.xp_for_level(5)
	ann.slots = [{"type": "fishing_rod", "born": w.S.time, "uses": 999}, null]
	ann.act = ""
	ann["sxp"] = 0   # the Survival level speeds hands up too: leave only Fishing
	w._on_cmd(1, "interact", 0)
	check(is_equal_approx(ann.act_len, T.FISH_TIME * 0.9), "Fishing 5 casts 10% faster")
	casts = 0
	while ann.slots[1] == null and casts < 60:
		if ann.act == "":
			w._on_cmd(1, "interact", 0)
		ann.act_len = 0.05
		casts += 1
		await wait(0.12)
	check(ann.slots[1] != null and is_equal_approx(float(ann.slots[1].get("keep", 1.0)), 1.25), "Fishing 5 fish stay fresh 25% longer")
	ann.xp = {}

	# give: hand the held item to the nearest survivor
	w.S.players["Bob"].asleep = false
	bob.slots = [null, null]
	bob.act = ""
	ann.act = ""
	ann.slots = [{"type": "coconut", "born": w.S.time}, null]
	bob.pos = ann.pos + Vector2(26, 0)
	w._on_cmd(1, "give", 0)
	check(ann.act == "give" and ann.act_label == "Giving to Bob", "Q starts a visible give to Bob")
	await wait(T.TIME_GIVE + 0.3)
	check(ann.slots[0] == null and bob.slots[0] != null and bob.slots[0].type == "coconut", "Bob gets the coconut")
	bob.pos = ann.pos + Vector2(400, 0)
	ann.slots[0] = {"type": "can", "born": 0.0}
	w._on_cmd(1, "give", 0)
	check(ann.act == "", "can't give to someone far away")
	bob.pos = ann.pos + Vector2(26, 0)
	bob.slots = [{"type": "can", "born": 0.0}, {"type": "can", "born": 0.0}]
	w._on_cmd(1, "give", 0)
	check(ann.act == "", "can't give to someone with full hands")
	bob.slots = [null, null]
	w._on_cmd(1, "give", 0)
	ann.pos += Vector2(0, -5)   # tiny step: moving cancels
	ann.input = Vector2(1, 0)
	await wait(0.1)
	ann.input = Vector2.ZERO
	check(ann.act == "" and ann.slots[0] != null and bob.slots[0] == null, "moving cancels a give")

	# time speed: only admins (and you on your own island)
	var sp: float = w.S.speed
	w._on_cmd(99, "speed", 1)
	check(w.S.speed == sp, "a normal player can't change the time speed")
	w._on_cmd(1, "speed", 1)
	check(w.S.speed == sp, "not even the host in player mode")
	w._on_debug(1, "mode", true)
	w._on_cmd(1, "speed", 1)
	check(w.S.speed != sp, "you can on your own island")

	# names belong to whoever first joined with them (secret key on their PC)
	w._on_peer_disconnected(99)
	check(w.S.players["Bob"].asleep, "Bob falls asleep when he leaves")
	check(w._join_player(50, "Cat", "key-cat") == "Cat", "new name is free")
	w._on_peer_disconnected(50)
	check(w._join_player(51, "Cat", "key-other") == "Cat2", "someone else can't wake Cat's body")
	check(w.S.players["Cat"].asleep, "Cat stays asleep")
	check(w._join_player(52, "Cat", "key-cat") == "Cat", "Cat's owner wakes Cat")
	check(not w.S.players["Cat"].asleep, "Cat is awake again")
	check(w._join_player(53, "Cat", "key-cat") == "Cat" and w.S.players["Cat"].peer == 53, "owner reconnecting takes over the body")
	w.admins = ["Cat", "Bob"]
	sp = w.S.speed
	w._on_debug(53, "mode", true)
	w._on_cmd(53, "speed", 1)
	check(w.S.speed != sp, "an admin listed in admins.txt can change the time speed")
	sp = w.S.speed
	w._on_cmd(99, "speed", 1)
	check(w.S.speed == sp, "a listed name with no key yet isn't trusted as admin")
	w.points["Cat"] = 7
	w._join_player(54, "Tom", "key-cat")
	check(w.points["Tom"] == 7 and not w.points.has("Cat"), "a new name keeps your points, not a fresh start")
	w._join_player(55, "Cat", "key-cat")
	check(w.points["Cat"] == 7 and not w.points.has("Tom"), "and they come back with the old name")
	w._save()
	var saved = str_to_var(FileAccess.get_file_as_string(TEST_SAVE))
	check(saved.keys.get("Cat", "") == "key-cat" and not w.S.has("keys"), "keys are saved but never broadcast")

	# --- the full-size island: scale, speed, passability, test build
	var m = w.map
	check(absf(T.MAP_SCALE / m.D.RECOMMENDED_SCALE - 1.0) < 0.001, "map scale matches the plan route (93,600 units for S1 to S4)")
	check(T.MOVE_SPEED == 173.0, "normal walk speed is 173 units per second")
	check(m.spawns.size() == 8, "8 beach spawns")
	var all_walk := true
	for sp_pos in m.spawns:
		all_walk = all_walk and m.walkable(sp_pos)
	check(all_walk, "every spawn is on walkable ground")
	var route_ok := true
	var rl := 0.0
	for i in m.route.size():
		route_ok = route_ok and m.walkable(m.route[i])
		if i > 0:
			rl += m.route[i].distance_to(m.route[i - 1])
	check(route_ok and absf(rl - 93600.0) < 936.0, "S1 to S4 route is walkable and 93,600 units long (+-1%%): %d" % int(rl))
	# 45 s of walking on clear ground: 7,785 units straight and diagonal, at speed x1
	w.S.speed = 1.0
	ann = w.S.players["Ann"]
	m.decor.solid = false   # a straight line across the island meets trees: this times the speed only
	for dir in [Vector2(1, 0), Vector2(1, 1).normalized()]:
		fresh(ann, bob)
		ann.input = dir
		ann.hunger = 100.0
		ann.thirst = 100.0
		var p0: Vector2 = ann.pos
		var t := 0.0
		while t < 45.0:
			ann.hunger = 100.0
			ann.thirst = 100.0
			ann.stam = T.STAM_MAX
			w._simulate(0.02)
			t += 0.02
		var d: float = ann.pos.distance_to(p0)
		check(absf(d - 7785.0) < 80.0, "45 s of walking covers about 7,785 units (%s): %d" % ["straight" if dir.y == 0.0 else "diagonal", int(d)])
	ann.input = Vector2.ZERO
	m.decor.solid = true
	# solid things stop you
	var lake_c: Vector2 = Vector2(11025.0, 7590.0) * m.scale
	check(not m.walkable(lake_c), "the Central Lake blocks walking")
	check(not m.walkable(m.spawns[0] + Vector2(-3000, 0)), "the sea blocks walking")
	var mv: Vector2 = m.move(m.spawns[0], Vector2(-9000, 0))
	check(m.walkable(mv), "moving into the sea slides along the shore instead of through it")
	check(m.area_at(m.spawns[0]) != "", "the test HUD can name where a spawn is")
	# the test-build jump key (server side)
	ann.pos = m.test_ground
	w._on_debug(1, "mode", true)
	w._on_cmd(1, "tp", 3)
	check(ann.pos.distance_to(m.spawns[3]) < 1.0, "test build: the jump command puts you at spawn S4")

	# teleport: admins only, lands on ground, never in water or rock
	ann.pos = m.test_ground
	w._on_teleport(1, m.spawns[5] + Vector2(0, 40))
	check(ann.pos.distance_to(m.spawns[5]) < 300.0, "teleport puts the host where they click")
	w._on_teleport(1, Vector2(11025.0, 7590.0) * m.scale)
	check(m.walkable(ann.pos), "teleport onto water or rock lands on the nearest ground, or stays put")
	var stood: Vector2 = ann.pos
	w._on_teleport(1, m.bounds.position - Vector2(20000, 20000))
	check(ann.pos == stood, "teleport far out to sea is refused")
	bob = w.S.players["Bob"]
	bob.peer = 99
	bob.pos = m.test_ground
	bob.asleep = false
	bob.down = false
	w._on_teleport(99, m.spawns[5])
	check(bob.pos == m.test_ground, "someone who is not an admin cannot teleport")

	_check_decor(m)
	_check_islands()
	_check_points()

	print("RESULT: ", "ALL PASS" if fails == 0 else "%d FAILED" % fails)
	w.queue_free()
	await process_frame
	await load("res://tests/materials_checks.gd").new().run(self)
	load("res://tests/food_checks.gd").new().run(self)
	load("res://tests/craft_checks.gd").new().run(self)
	load("res://tests/tree_checks.gd").new().run(self)
	load("res://tests/rock_checks.gd").new().run(self)
	load("res://tests/scenery_checks.gd").run(World, check)
	load("res://tests/ground_checks.gd").run(World, check)
	load("res://tests/make_checks.gd").new().run(self)
	await load("res://tests/feedback_checks.gd").new().run(self)
	load("res://tests/debug_checks.gd").new().run(self)
	load("res://tests/playtest_checks.gd").new().run(self)
	load("res://tests/fire_checks.gd").new().run(self)
	load("res://tests/campfire_checks.gd").new().run(self)
	load("res://tests/sprint_checks.gd").new().run(self)
	load("res://tests/crouch_checks.gd").new().run(self)
	load("res://tests/draw_checks.gd").new().run(self)
	load("res://tests/overlap_checks.gd").new().run(self)
	load("res://tests/flag_checks.gd").new().run(self)
	await load("res://tests/sector_checks.gd").new().run(self)
	load("res://tests/area_checks.gd").new().run(self)
	load("res://tests/trap_checks.gd").new().run(self)
	load("res://tests/animal_checks.gd").new().run(self)
	load("res://tests/chicken_checks.gd").new().run(self)
	load("res://tests/lizard_checks.gd").new().run(self)
	load("res://tests/hole_checks.gd").new().run(self)
	load("res://tests/grave_checks.gd").new().run(self)
	await load("res://tests/bughunt_checks.gd").new().run(self)
	load("res://tests/noise_checks.gd").new().run(self)
	load("res://tests/parts_checks.gd").new().run(self)
	await load("res://tests/land_checks.gd").new().run(self)
	load("res://tests/friendly_checks.gd").new().run(self)
	load("res://tests/hill_checks.gd").new().run(self)
	load("res://tests/sea_checks.gd").new().run(self)
	load("res://tests/swim_checks.gd").new().run(self)
	load("res://tests/pose_checks.gd").new().run(self)
	load("res://tests/ui_checks.gd").new().run(self)
	load("res://tests/book_checks.gd").new().run(self)
	load("res://tests/settings_checks.gd").new().run(self)
	load("res://tests/sound_checks.gd").new().run(self)
	load("res://tests/music_checks.gd").new().run(self)
	load("res://tests/skill_checks.gd").run(World, root, check)
	load("res://tests/plant_checks.gd").new().run(self)
	load("res://tests/night_checks.gd").new().run(self)
	load("res://tests/combat_checks.gd").new().run(self)
	load("res://tests/washup_checks.gd").new().run(self)
	load("res://tests/touch_checks.gd").new().run(self)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	quit(fails)


## Action points: refills, costs, death and the two modes.
func _check_points() -> void:
	var hour := 3600.0
	w._join_player(70, "Pip")
	w._join_player(71, "Rex")
	var pip: Dictionary = w.S.players["Pip"]
	var rex: Dictionary = w.S.players["Rex"]
	pip.peer = 0
	rex.peer = 0
	check(w.points["Pip"] == 70 and w.S.ap_on and w.S.ap_hours == 6, "new player: 70 points, action points mode, refill every 6 hours")

	w.set_ap(true, 6)
	w.S.ap_clock = 0.0
	w.S.speed = 1.0
	w._advance_points(6.0 * hour - 10.0)
	check(w.points["Pip"] == 70, "no refill before the time is up")
	w._advance_points(20.0)
	check(w.points["Pip"] == 75, "+5 at the refill")
	w._advance_points(18.0 * hour)
	check(w.points["Pip"] == 90, "three refills add 15, with no limit on saving")
	w.S.ap_clock = 6.0 * hour - 1.0
	w.S.speed = 600.0
	w._simulate(0.02)
	check(w.points["Pip"] == 95, "the admin time speed brings refills sooner")
	w.S.speed = 1.0
	pip.asleep = true
	w._advance_points(6.0 * hour)
	check(w.points["Pip"] == 100, "a sleeping player is refilled too")
	pip.asleep = false

	# fishing costs a point per try; you are told when you can't pay
	pip.slots = [{"type": "fishing_rod", "born": w.S.time, "uses": 999}, null]
	pip.pos = w.map.fish_stand
	w.S.stock[w.map.thing("fish", 0).key] = 200.0
	w.points["Pip"] = 0
	w._on_cmd(70, "interact", 0)
	check(pip.act == "", "no points, no fishing")
	check(w._cost_note("fish") == " (1 point)" and w._cost_note("palm") == "", "the cost shows next to fishing, nothing next to free actions")
	w.points["Pip"] = 2
	w._on_cmd(70, "interact", 0)
	check(pip.act == "fish" and w.points["Pip"] == 2, "casting starts, not yet charged")
	pip.act = ""
	check(w.points["Pip"] == 2, "a cast you walk away from costs nothing")
	w._on_cmd(70, "interact", 0)
	w._finish(pip)
	check(w.points["Pip"] == 1, "a finished cast costs 1 point, fish or no fish")

	# free things stay free, and fighting works with 0 points
	w.points["Pip"] = 0
	pip.slots = [{"type": "can", "born": w.S.time}, null]
	w._on_cmd(70, "slot", 0)
	check(pip.act == "eat", "eating is free")
	pip.act = ""
	fresh(pip, rex)
	w._on_cmd(70, "strike_down", 0)
	w._on_cmd(70, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(rex.hp < 100.0 and w.points["Pip"] == 0, "attacking with 0 points works and costs nothing")

	# death keeps the points, with a floor of 10
	w.points["Pip"] = 3
	w.points["Rex"] = 33
	w._die(pip, "test")
	w._die(rex, "test")
	check(w.points["Pip"] == 10 and w.points["Rex"] == 33, "after dying: keep your points, never fewer than 10")
	w.respawn_at.clear()
	w._join_player(70, "Pip")
	w.S.players["Pip"].peer = 0
	check(w.points["Pip"] == 10, "the new survivor does not get a fresh start")

	# points are private, saved with the world, and refill while the island is closed
	w.S.ap_clock = 0.0
	w._save()
	var on_disk: Dictionary = str_to_var(FileAccess.get_file_as_string(TEST_SAVE))
	check(on_disk.points["Rex"] == 33 and not w.S.has("points"), "balances are saved but never broadcast")
	on_disk.ap_real -= 13.0 * hour
	var f := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	f.store_string(var_to_str(on_disk))
	f.close()
	w.points = {}
	w._load_or_new()
	check(w.points["Rex"] == 43 and w.points["Pip"] == 20, "13 hours closed = two refills, offline and dead players included")

	# the other mode: real time
	w.set_ap(false, 24)
	check(not w.S.ap_on and w.S.ap_clock < 24.0 * hour, "the host can switch to real time")
	w._join_player(72, "Sol")
	var sol: Dictionary = w.S.players["Sol"]
	sol.peer = 0
	sol.slots = [{"type": "fishing_rod", "born": w.S.time, "uses": 999}, null]
	sol.pos = w.map.fish_stand
	w.points["Sol"] = 0
	w._on_cmd(72, "interact", 0)
	check(sol.act == "fish" and w._cost_note("fish") == "", "real time: fishing needs no points and shows no cost")
	w._finish(sol)
	check(w.points["Sol"] == 0, "real time: nothing is charged")

	# the test keys are for the host and admins only
	w.set_ap(true, 12)
	w.admins = []
	w._on_cmd(72, "ap_give", 0)
	check(w.points["Sol"] == 0, "a normal player can't give themselves points")
	w._join_player(1, "Hal")
	w.my_name = "Hal"
	w._on_debug(1, "mode", true)
	w._on_cmd(1, "ap_give", 0)
	var had: int = w.points[w.my_name]
	w._on_cmd(1, "ap_give", 0)
	check(w.points[w.my_name] == had + 10, "the host's test key adds 10")
	w._on_cmd(1, "ap_zero", 0)
	check(w.points[w.my_name] == 0, "the host's test key sets 0")


## Both islands load and come out the same twice; the small one has one of every kind near its spawn.
func _check_islands() -> void:
	for id in World.IslandMap.ISLANDS:
		var a = World.IslandMap.new(id)
		var b = World.IslandMap.new(id)
		var same := str(a.things) == str(b.things)
		var squares: Array = []
		for p in a.spawns.slice(0, 3):   # a few spawns are enough, a square takes a while to grow
			for y in range(-1, 2):
				for x in range(-1, 2):
					squares.append(Vector2i((p / a.decor.CELL).floor()) + Vector2i(x, y))
		var grown := 0
		for k in squares:
			same = same and str(a.decor.cell(k)) == str(b.decor.cell(k))
			grown += a.decor.cell(k).solids.size()
		check(same and grown > 0 and not a.spawns.is_empty() and a.walkable(a.spawns[0]), "the %s island loads and is the same every time (%d trunks near its spawns)" % [id, grown])
	var m = World.IslandMap.get_map("small")
	var nearest := {}   # kind -> closest one to the spawn
	var note := func(kind: String, p: Vector2) -> void:
		nearest[kind] = minf(nearest.get(kind, INF), p.distance_to(m.spawns[0]))
	for th in m.things:
		note.call(th.kind, th.pos)
	var first := Vector2i((m.bounds.position / m.decor.CELL).floor())
	var last := Vector2i((m.bounds.end / m.decor.CELL).floor())
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var d: Dictionary = m.decor.cell(Vector2i(x, y))
			for t in d.solids + d.roof:
				note.call(t[1], t[0])
			for t in d.bits:
				note.call(t[2], t[0])
			for t in d.mats:
				note.call(t[1] + "_spot", t[0])
			for t in d.young:
				note.call(t[1], t[0])
	var missing: Array = []
	for kind in World.IslandMap.O.KINDS:
		if not World.IslandMap.O.KINDS[kind].get("built", false) and not World.IslandMap.O.KINDS[kind].get("sector_only", false) and nearest.get(kind, INF) > 1300.0:
			missing.append(kind)
	check(missing.is_empty(), "the small island has every kind of object within 10 s of the spawn %s" % ("" if missing.is_empty() else str(missing)))
	var far := 0.0
	var blocked := 0
	for th in m.things:
		if th.def.get("block", 0.0) == 0.0 and not m.walkable(th.stand):   # trunks block, as they should
			blocked += 1
			print("  cannot stand at ", th.kind, " ", th.stand)
	check(blocked == 0, "you can stand at every object on the small island")
	var across: float = maxf(m.bounds.size.x, m.bounds.size.y) / T.MOVE_SPEED
	check(across > 18.0 and across < 27.0, "the small island is about 23 s across (%d s)" % roundi(across))
	check(m.walkable(m.test_ground) and m.decor.cell(Vector2i((m.test_ground / m.decor.CELL).floor())).solids.all(func(t): return t[0].distance_to(m.test_ground) > 300.0), "the building ground is flat and empty")
	# a route from the spawn to the lake, over the ford and the log, and to the far shore of the stream
	for c in m.crossings:
		check(m.walkable(c.pos), "%s can be crossed" % c.name)
	# hosting it: its own save, its own weapons, fishing and drinking work
	var w2 = World.new()
	w2.setup(true, "Tess", false)
	w2.island_id = "small"
	w2.save_path = "user://selftest_small.save"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(w2.save_path))
	root.add_child(w2)
	check(w2.S.island == "small" and w2.map.decor.palms_near(w2.map.wreck, 100000.0).size() >= 3 and w2.S.ground.size() == 5, "hosting the small island: its palms, loose weapons and the one on the islet")
	var uses := {}
	for th in m.usable:
		uses[w2.find_target(th.stand).get("kind", "")] = true
	check(uses.has("wreck") and uses.has("water") and uses.has("fish"), "wreck, spring and fishing spot can all be used")
	check(World.SAVE_PATHS.big != World.SAVE_PATHS.small, "each island keeps its own save")
	w2.queue_free()
	load("res://tests/scenery_checks.gd").grass(World, w2, check)
	load("res://tests/scenery_checks.gd").rock(w2, check)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://selftest_small.save"))


## Trees and palms: the same island every time, trails and spawns clear, nothing sealed in.
func _check_decor(m) -> void:
	var again = m.Decor.new(m)
	var probe: Vector2 = Vector2(5300, 4700) * m.scale        # inside the Great Forest
	var k := Vector2i((probe / again.CELL).floor())
	var trees := 0
	var same := true
	var gap := INF
	var near: Array = []
	for y in range(-1, 2):
		for x in range(-1, 2):
			var a: Dictionary = m.decor.cell(k + Vector2i(x, y))
			var b: Dictionary = again.cell(k + Vector2i(x, y))
			same = same and str(a) == str(b)
			for t in a.solids + a.young:
				if t[1] in ["giant_tree", "medium_tree", "small_tree"]:
					near.append(t[0])
	trees = near.size()
	for i in near.size():
		for j in range(i + 1, near.size()):
			gap = minf(gap, near[i].distance_to(near[j]))
	check(same, "trees come out the same every time (map data and a fixed seed)")
	check(trees > 150, "the Great Forest is dense: %d trunks in 9 squares" % trees)
	check(gap >= T.TREE_APART.small.medium - 1.5, "trunks keep their distance, so you can walk round each: closest %d" % int(gap))
	var blocked_at := Vector2.INF
	for flat in m.D.TRAILS + [m.D.ROUTE, m.D.CRASH_PATH]:
		for i in range(0, flat.size() - 2, 2):
			var a: Vector2 = Vector2(flat[i], flat[i + 1]) * m.scale
			var b: Vector2 = Vector2(flat[i + 2], flat[i + 3]) * m.scale
			for n in int(a.distance_to(b) / 30.0) + 1:
				var p: Vector2 = a.move_toward(b, n * 30.0)
				if m.decor.blocked(p) or m.decor.blocked(p + (b - a).orthogonal().normalized() * 60.0):
					blocked_at = p
	check(blocked_at == Vector2.INF, "no trunk on or right beside any trail %s" % ("" if blocked_at == Vector2.INF else str(blocked_at / m.scale)))
	for c in m.crossings:
		for n in range(-20, 21):
			if m.decor.blocked(c.pos + c.n * (c.hl * n / 20.0)):
				blocked_at = c.pos
	check(blocked_at == Vector2.INF, "bridges and fords are clear of trunks")
	# from every spawn, walking round the trunks, you get well away from it
	for i in m.spawns.size():
		var start: Vector2 = m.spawns[i]
		var seen := {Vector2i.ZERO: true}
		var open: Array = [Vector2i.ZERO]
		var out := false
		while not open.is_empty() and not out:
			var c: Vector2i = open.pop_back()
			for d in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]:
				var nx: Vector2i = c + d
				var p: Vector2 = start + Vector2(nx) * 40.0
				if seen.has(nx) or not m.walkable(p):
					continue
				seen[nx] = true
				open.append(nx)
				out = out or m.decor.trail_distance(p) < 60.0 and p.distance_to(start) > 250.0 or p.distance_to(start) > 1500.0
		check(out, "spawn S%d is not walled in" % (i + 1))

