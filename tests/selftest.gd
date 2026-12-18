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


## Both fighters ready: side by side 30 units apart (a faces b), full health and stamina, empty hands, nothing pending.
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
		p.immune_t = 0.0
		p.act = ""
		p.input = Vector2.ZERO
		p.asleep = false
		p.slots = [null, null]
	w.S.fx.clear()
	if not keep_pos:
		a.pos = Vector2(0, 0)
		b.pos = Vector2(30, 0)
	a.aim = (b.pos - a.pos).normalized()
	b.aim = (a.pos - b.pos).normalized()


## Health regrows a hair while the clock runs, so compare with a little room.
func near(a: float, b: float) -> bool:
	return absf(a - b) < 0.5


func wait(sec: float) -> void:
	var end := Time.get_ticks_msec() + int(sec * 1000)
	while Time.get_ticks_msec() < end:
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
	# skills: 8 skills, 20 levels each, XP curve 50 + 25 x level
	check(Sk.ORDER.size() == 8, "there are 8 skills")
	var full := true
	for id in Sk.ORDER:
		full = full and Sk.SKILLS[id].levels.size() == Sk.MAX_LEVEL
	check(full, "every skill has 20 levels")
	check(Sk.xp_for_level(10) == 1625 and Sk.xp_for_level(20) == 5750, "XP to reach 10 and 20")
	check(Sk.level_of(0) == 0 and Sk.level_of(49) == 0 and Sk.level_of(50) == 1 and Sk.level_of(99999) == 20, "level from XP")
	var ann: Dictionary = w.S.players["Ann"]
	check(ann.xp is Dictionary and ann.xp.is_empty(), "new survivors start with no skill XP")
	# a second (local, fake) survivor to fight and steal
	w._join_player(99, "Bob")
	var bob: Dictionary = w.S.players["Bob"]
	bob.peer = 0   # a fake survivor: nobody to send toasts to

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

	# --- combat: strike / guard / step (the server decides every hit; sim() runs the host for real-time-free seconds)
	var sticks := 0
	var rocks := 0
	for g in w.S.ground:
		sticks += int(g.item.type == "stick")
		rocks += int(g.item.type == "rock")
	check(sticks == 2 and rocks == 2, "two sticks and two rocks lie near the start")

	ann.pos = T.SPRING_POS + Vector2(0, 20)
	bob.pos = ann.pos + Vector2(20, 0)
	w._on_cmd(1, "interact", 0)
	await wait(0.5)
	fresh(ann, bob, true)
	ann.act = "spring"
	ann.act_len = 3.0
	bob.aim = Vector2(-1, 0)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	check(bob.cs == "wind" and ann.hp == 100.0, "a strike winds up first: no damage yet")
	sim(T.FIST.wind + 0.05)
	check(ann.act == "" and near(ann.hp, 100.0 - T.FIST.damage), "light fist hit: damage, and it interrupts the action")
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
	sim(0.3)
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

	fresh(ann, bob)   # a hold shorter than the heavy time is a light strike, fired on release
	w._on_cmd(99, "strike_down", 0)
	sim(T.FIST.wind + 0.05)
	w._on_cmd(99, "strike_up", 0)
	sim(0.05)
	check(not bob.heavy and near(ann.hp, 100.0 - T.FIST.damage), "a medium hold is still a light strike")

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
	check(near(ann.hp, 100.0 - T.FIST.damage * T.BACK_MULT), "hit from behind does extra damage")

	fresh(ann, bob)   # a guard doesn't cover your back
	ann.aim = Vector2(-1, 0)
	w._on_cmd(1, "guard_down", 0)
	sim(0.4)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(ann.hp < 100.0, "guarding doesn't stop a hit from behind")

	fresh(ann, bob)   # weapons: reach differs, fists are the fallback
	ann.pos = bob.pos + Vector2(-70, 0)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(ann.hp == 100.0, "fists can't reach 70 units")
	sim(1.0)
	bob.slots[1] = {"type": "stick", "born": 0.0}
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.WEAPONS.stick.wind + 0.05)
	check(near(ann.hp, 100.0 - T.WEAPONS.stick.damage), "a stick reaches further and hits harder")
	bob.slots[1] = null
	bob.slots[0] = {"type": "can", "born": 0.0}
	check(w._weapon(bob).label == "Fists", "any other held item fights like a fist")
	bob.slots[0] = {"type": "rock", "born": 0.0}
	w._on_cmd(99, "use", 0)
	check(bob.act == "", "a rock can't be eaten")

	fresh(ann, bob)   # stamina: a hungry fighter has less of it, and an empty one can't strike
	ann.hunger = 0.0
	w._tick_player(ann, 0.02, 0.0)
	check(ann.stam <= T.STAM_MAX * T.STAM_HUNGRY_FLOOR + 0.01, "hungry: smaller stamina pool")
	ann.hunger = 70.0
	bob.stam = 3.0
	w._on_cmd(99, "strike_down", 0)
	check(bob.cs == "", "no stamina, no strike")
	w._on_cmd(99, "strike_up", 0)

	# knockout: downed, not dead. Rob, revive (immune to the attacker), bleed out, finish off.
	fresh(ann, bob)
	ann.slots[0] = {"type": "can", "born": 0.0}
	bob.slots = [null, null]
	ann.hp = 10.0
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(w.S.players.has("Ann") and ann.down and ann.hp == 0.0, "0 HP in a fight = downed, not dead")
	sim(1.0)
	ann.pos = bob.pos + Vector2(-30, 0)   # (the hit pushed them back: step close again)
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
	ann.pos = bob.pos + Vector2(-30, 0)
	bob.aim = Vector2(-1, 0)
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(near(ann.hp, T.REVIVE_HP) and w.S.fx.back().kind == "immune", "a revived survivor is immune to whoever downed them")
	sim(1.0)
	fresh(ann, bob)
	ann.xp["fishing"] = 100
	ann.hp = 5
	ann.slots[0] = {"type": "can", "born": 0.0}
	w._on_cmd(99, "strike_down", 0)
	w._on_cmd(99, "strike_up", 0)
	sim(T.FIST.wind + 0.05)
	check(ann.down and w.S.players.has("Ann"), "downed again")
	ann.pos = bob.pos + Vector2(-30, 0)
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
	check(ann.hp == 100.0 and ann.slots[0] == null and ann.pos.distance_to(T.SPAWN_POS) > 100.0, "new survivor: full health, empty hands, random beach")
	check(int(ann.xp.get("fishing", 0)) == 25, "new survivor keeps 25% of the old skill XP")
	ann.xp = {}
	w._join_player(98, "Cy")
	var cy: Dictionary = w.S.players["Cy"]
	cy.hp = 0.0
	cy.hunger = 0.0
	cy.thirst = 0.0
	w._tick_player(cy, 0.01, 0.01)
	check(not w.S.players.has("Cy") and w.S.corpses.size() == 2, "dying of hunger/thirst/hp 0 is permanent too")
	w.S.time += T.CORPSE_DAYS * T.DAY + 10.0
	w._spoil()
	check(w.S.corpses.is_empty(), "old corpses fade away")
	w._join_player(96, "Dee")
	var dee: Dictionary = w.S.players["Dee"]
	dee.peer = 0
	w._down(dee, w.S.players["Bob"])
	dee.down_t = T.BLEED_OUT - 0.05
	sim(0.1)
	check(not w.S.players.has("Dee") and w.S.corpses.size() == 1, "a downed survivor nobody helps bleeds out and dies for good")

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

	# fishing: stand on the jetty, E casts, fish land in a hand and give Fishing XP
	ann.slots = [null, null]
	ann.act = ""
	ann.pos = T.FISH_SPOT
	check(w.find_target(ann.pos).get("kind", "") == "fish", "the jetty is a fishing spot")
	w._on_cmd(1, "interact", 0)
	check(ann.act == "fish" and is_equal_approx(ann.act_len, T.FISH_TIME), "E on the jetty casts (10 s at Fishing 0)")
	var casts := 0
	while ann.slots[0] == null and casts < 60:
		if ann.act == "":
			w._on_cmd(1, "interact", 0)
		ann.act_len = 0.05   # don't wait 10 s per cast in the test
		casts += 1
		await wait(0.12)
	check(ann.slots[0] != null and ann.slots[0].type == "fish", "a cast lands a raw fish (after %d casts)" % casts)
	check(int(ann.xp.get("fishing", 0)) == T.FISH_XP, "a fish gives 10 Fishing XP")
	ann.slots[0].born = w.S.time - T.DAY * 1.01
	check(w._rotten(ann.slots[0]), "raw fish rots after a day")
	check(Sk.fish_time(T.FISH_TIME, 1) < T.FISH_TIME and Sk.fish_chance(T.FISH_CHANCE, 2) > T.FISH_CHANCE and Sk.big_fish_chance(3) > 0.0 and Sk.big_fish_chance(2) == 0.0, "levels 1-3: faster, more reliable, big fish")
	ann.xp["fishing"] = Sk.xp_for_level(4)
	ann.slots = [null, null]
	ann.act = ""
	w._on_cmd(1, "interact", 0)
	check(is_equal_approx(ann.act_len, T.FISH_TIME * 0.9), "Fishing 4 casts 10% faster")
	casts = 0
	while ann.slots[0] == null and casts < 60:
		if ann.act == "":
			w._on_cmd(1, "interact", 0)
		ann.act_len = 0.05
		casts += 1
		await wait(0.12)
	check(ann.slots[0] != null and float(ann.slots[0].get("keep", 1.0)) == 1.25, "Fishing 4 fish stay fresh 25% longer")
	var lv_xp := {}
	Sk.add_xp(lv_xp, "fishing", 999999)
	check(lv_xp.fishing == Sk.xp_for_level(Sk.MAX_LEVEL), "XP stops at level 20")

	# give: hand the held item to the nearest survivor
	w.S.players["Bob"].asleep = false
	bob.slots = [null, null]
	bob.act = ""
	ann.act = ""
	ann.slots = [{"type": "coconut", "born": w.S.time}, null]
	bob.pos = ann.pos + Vector2(30, 0)
	w._on_cmd(1, "give", 0)
	check(ann.act == "give" and ann.act_label == "Giving to Bob", "G starts a visible give to Bob")
	await wait(T.TIME_GIVE + 0.3)
	check(ann.slots[0] == null and bob.slots[0] != null and bob.slots[0].type == "coconut", "Bob gets the coconut")
	bob.pos = ann.pos + Vector2(400, 0)
	ann.slots[0] = {"type": "can", "born": 0.0}
	w._on_cmd(1, "give", 0)
	check(ann.act == "", "can't give to someone far away")
	bob.pos = ann.pos + Vector2(30, 0)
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
	w._on_cmd(53, "speed", 1)
	check(w.S.speed != sp, "an admin listed in admins.txt can change the time speed")
	sp = w.S.speed
	w._on_cmd(99, "speed", 1)
	check(w.S.speed == sp, "a listed name with no key yet isn't trusted as admin")
	w._save()
	var saved = str_to_var(FileAccess.get_file_as_string(TEST_SAVE))
	check(saved.keys.get("Cat", "") == "key-cat" and not w.S.has("keys"), "keys are saved but never broadcast")

	print("RESULT: ", "ALL PASS" if fails == 0 else "%d FAILED" % fails)
	w.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	quit(fails)
