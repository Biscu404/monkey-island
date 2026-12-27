extends RefCounted
## The seven skills and the Survival level: XP, what they change, and old saves. Run from selftest.gd.

const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Craft = preload("res://scripts/craft.gd")
const XpLog = preload("res://scripts/xp_log.gd")

const SAVE := "user://selftest_skills.save"


static func _ticks(w, sec: float) -> void:
	var t := 0.0
	while t < sec:
		w._simulate(0.02)
		t += 0.02


static func _clean(p: Dictionary) -> void:
	p.erase("var")
	p.xp = {}
	p["sxp"] = 0
	p.slots = [null, null]
	p.sel = 0
	p.act = ""
	p.cs = ""
	p.hp = 100.0
	p.stam = T.STAM_MAX
	p.hurt = 0.0


static func run(World, root: Node, check: Callable) -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	root.add_child(w)
	w._join_player(99, "Bob")
	var ann: Dictionary = w.S.players["Ann"]
	var bob: Dictionary = w.S.players["Bob"]
	bob.peer = 0
	ann.peer = 0
	_clean(ann)
	_clean(bob)

	# --- levels and numbers
	check.call(Sk.ORDER == ["foraging", "fishing", "building", "crafting", "fighting", "defence", "sneaking"], "the seven skills, in order")
	check.call(Sk.xp_for_level(10) == 1625 and Sk.xp_for_level(20) == 5750 and Sk.level_of(49) == 0 and Sk.level_of(50) == 1, "XP for a level")
	check.call(Sk.survivor_xp_for(1) == 100 and Sk.survivor_xp_for(2) == 250 and Sk.survivor_level(999999) == 40 and Sk.survivor_xp_for(40) == 43000, "Survival levels cost 100 + 50 x level, up to 40")
	check.call(Sk.refill(0) == 5 and Sk.refill(1) == 6 and Sk.refill(20) == 12 and Sk.refill(40) == 25, "a refill gives 5, 12 and 25 points at levels 0, 20 and 40")
	check.call(is_equal_approx(Sk.cast_time(10.0, 20), 6.0) and is_equal_approx(Sk.catch_chance(0.5, 20), 0.9) and is_equal_approx(Sk.cast_time(10.0, 0), 10.0), "fishing: every level a share of the level 20 numbers")
	check.call(is_equal_approx(Sk.guard_arc(T.GUARD_ARC, 20), T.GUARD_ARC + 40.0) and is_equal_approx(Sk.seen_distance(0), 160.0) and is_equal_approx(Sk.seen_distance(20), 96.0), "defence and sneaking numbers")

	# --- XP only for what really finished
	ann.slots = [{"type": "fishing_rod", "born": w.S.time, "uses": 99}, null]
	var spot: Dictionary = w.map.thing("fish", 0)
	ann.pos = spot.stand
	w.S.stock[spot.key] = 50.0
	w.points["Ann"] = 50
	Craft.notice(w, ann, true)
	w._on_cmd(1, "interact", 0)
	check.call(ann.act == "fish", "casting")
	ann.act = ""   # called off
	_ticks(w, 0.1)
	check.call(Sk.skill_level(ann.xp, "fishing") == 0 and not ann.xp.has("fishing"), "a cast that was called off gives no XP")
	w._on_cmd(1, "interact", 0)
	w.S.stock[spot.key] = 0.0
	ann.act_len = 0.01
	_ticks(w, 0.1)
	check.call(not ann.xp.has("fishing"), "a cast that could not land gives no XP")
	w.S.stock[spot.key] = 50.0
	w._on_cmd(1, "interact", 0)
	ann.act_len = 0.01
	_ticks(w, 0.1)
	var got := int(ann.xp.get("fishing", 0))
	check.call(got == T.XP_CATCH or got == T.XP_EMPTY_CAST, "a finished cast gives 15 for a fish, 5 for none (%d)" % got)

	# a blueprint placed and called off: nothing
	_clean(ann)
	ann.pos = w.map.test_ground
	bob.pos = ann.pos + Vector2(400, 0)
	Craft.notice(w, ann, true)
	w._on_build(1, "campfire", ann.pos + Vector2(60, 0))
	check.call(w.S.builds.size() == 1, "a campfire outline is placed")
	if not w.S.builds.is_empty():
		w._call_off(w.S.builds[0])
	check.call(ann.xp.is_empty() and ann.sxp == 0, "a refunded blueprint gives no XP")

	# build finished: 10 a point to whoever placed it, 2 to a helper for each part
	_clean(bob)
	bob.pos = ann.pos
	w._on_build(1, "campfire", ann.pos + Vector2(60, 0))
	var b: Dictionary = w.S.builds[0]
	bob.pos = b.pos + Vector2(30, 0)
	Craft.notice(w, bob, true)
	for k in ["branch", "branch", "stone", "stone"]:
		bob.slots[0] = {"type": k, "born": w.S.time}
		bob.known[k] = true
		w._use_build(bob, b)
		bob.act_len = 0.01
		_ticks(w, 0.1)
	check.call(b.done and int(ann.xp.get("building", 0)) == 20 and int(bob.xp.get("building", 0)) == 8, "a 2-point build: 20 to the placer, 2 a part to the helper (%d, %d)" % [int(ann.xp.get("building", 0)), int(bob.xp.get("building", 0))])
	# breaking somebody else's finished build
	_clean(bob)
	bob.pos = b.pos + Vector2(30, 0)
	w._on_cmd(99, "finish", 0)
	check.call(bob.act == "break", "Bob starts breaking it")
	bob.act_len = 0.01
	_ticks(w, 0.1)
	check.call(w.S.builds.is_empty() and int(bob.xp.get("building", 0)) == T.XP_BREAK, "breaking another's finished build gives 10")

	# a sturdy build takes longer to break, a skilled breaker is quicker
	ann.xp["building"] = Sk.xp_for_level(20)
	check.call(is_equal_approx(Sk.break_secs(w, bob, {"owner": "Ann"}, 8.0), 8.0 * 1.6), "others need 60% longer for a level 20 builder's build")
	check.call(is_equal_approx(Sk.break_secs(w, ann, {"owner": "Ann"}, 8.0), 8.0), "your own build is as it was")

	# --- the first time an item is held
	_clean(ann)
	ann.known = {}
	ann.slots = [{"type": "branch", "born": w.S.time}, {"type": "branch", "born": w.S.time}]
	Craft.notice(w, ann)
	Craft.notice(w, ann)
	check.call(int(ann.xp.get("foraging", 0)) == T.XP_NEW_ITEM, "a new item gives 20 foraging once, however many")

	# --- at most 100 per skill from one other survivor per real day
	_clean(ann)
	w.given = {}
	for i in 50:
		w.variety.clear()
		Sk.earn(w, ann, "melee", T.XP_HEAVY, "Bob")
		Sk.earn(w, ann, "ranged", T.XP_HEAVY, "Bob")
	check.call(int(ann.xp.get("melee", 0)) + int(ann.xp.get("ranged", 0)) == 100 and ann.sxp == 100, "100 from one person, melee and ranged together")
	Sk.earn(w, ann, "defence", 10, "Bob")
	Sk.earn(w, ann, "melee", 5, "Cy")
	check.call(int(ann.xp.get("defence", 0)) == 10 and int(ann.xp.melee) >= 55, "another skill and another person still count")
	w.given.day -= 1
	var before := int(ann.xp.melee)
	Sk.earn(w, ann, "melee", 5, "Bob")
	check.call(int(ann.xp.melee) == before + 5, "the next real day it starts again")

	# the test survivor gives nothing
	_clean(ann)
	bob["dummy"] = true
	Sk.earn(w, ann, "melee", 5, "Bob")
	Sk.earn(w, bob, "melee", 5)
	check.call(ann.xp.is_empty() and bob.xp.get("melee", 0) == 0, "no XP from or for the test survivor")
	bob.erase("dummy")

	# --- fighting: two bars
	_clean(ann)
	for i in 100:
		Sk.earn(w, ann, "melee", T.XP_HEAVY)
	check.call(Sk.bar_level(ann.xp, "melee") > 0 and Sk.bar_level(ann.xp, "ranged") == 0, "100 melee hits leave the ranged level alone")
	var st := Sk.stats(ann.xp, "fighting")
	check.call(st[2][1] == "0%" and st[3][1] == "0%" and st[4][1] != "0%", "and every ranged number but the stamina cost")
	_clean(ann)
	for i in 100:
		Sk.earn(w, ann, "ranged", T.XP_HEAVY)
	st = Sk.stats(ann.xp, "fighting")
	check.call(Sk.bar_level(ann.xp, "melee") == 0 and st[0][1] == "0%" and st[1][1] == "0%", "and the reverse")
	ann.xp = {"melee": 999999, "ranged": 999999}
	check.call(Sk.bar_level(ann.xp, "melee") == 10 and Sk.skill_level(ann.xp, "fighting") == 10, "the fighting bars stop at level 10")
	var highest := true
	for r in range(2, 6):
		highest = highest and Sk.roll_up(r, 5.0, 10) <= 5.0 and Sk.roll_up(r, 5.0, 10) >= r
	check.call(highest and is_equal_approx(Sk.roll_up(5.0, 5.0, 10), 5.0) and is_equal_approx(Sk.roll_up(5.0, 5.0, 0), 5.0), "the highest damage at melee and ranged 10 equals the highest at 0")

	w.variety.clear()
	# a real hit, block and parry
	_clean(ann)
	_clean(bob)
	w.given = {}
	ann.pos = w.map.test_ground
	bob.pos = ann.pos + Vector2(25, 0)
	ann.aim = Vector2.RIGHT
	ann["want_aim"] = Vector2.RIGHT
	bob.aim = Vector2.RIGHT   # back turned
	bob["want_aim"] = Vector2.RIGHT
	w._press_strike(ann)
	w._on_cmd(1, "strike_up", 0)
	_ticks(w, T.FIST.wind + 0.1)
	check.call(int(ann.xp.get("melee", 0)) == T.XP_QUICK and not ann.xp.has("ranged"), "a quick hit: 3 melee XP")
	_ticks(w, 1.0)
	bob.hurt = 0.0
	bob.pos = ann.pos + Vector2(25, 0)
	bob.aim = Vector2.LEFT
	bob["want_aim"] = Vector2.LEFT
	bob.want_guard = true
	w._raise_guard(bob)
	w._press_strike(ann)
	w._on_cmd(1, "strike_up", 0)
	_ticks(w, T.FIST.wind + 0.1)
	var d := int(bob.xp.get("defence", 0))
	check.call(d == T.XP_PARRY or d == T.XP_BLOCK, "a parry gives 10 defence, a block 3 (%d)" % d)

	# --- survivor levels pay points once, also after death
	_clean(ann)
	w.variety.clear()
	w.paid = {}
	w.points["Ann"] = 0
	Sk.earn(w, ann, "foraging", 250)
	check.call(int(w.points["Ann"]) == 2 * T.SURVIVOR_AP and int(w.paid["Ann"]) == 2, "two survivor levels pay 10 points")
	ann.sxp = 0
	w.variety.clear()
	Sk.earn(w, ann, "foraging", 250)
	check.call(int(w.points["Ann"]) == 2 * T.SURVIVOR_AP, "earning them again pays nothing")
	ann.xp = {"fishing": 400, "melee": 200}
	ann.sxp = 800
	w._die(ann, "test")
	w.respawn_at.clear()
	w._join_player(1, "Ann")
	ann = w.S.players["Ann"]
	ann.peer = 0
	check.call(int(ann.xp.get("fishing", 0)) == 100 and int(ann.xp.get("melee", 0)) == 50 and ann.sxp == 200 and not ann.xp.has("_sxp"), "a new survivor keeps 25% of each bar and of the survivor XP")
	var had := int(w.points["Ann"])
	w.variety.clear()
	Sk.earn(w, ann, "foraging", 50)
	check.call(int(w.points["Ann"]) == had, "a level paid before death is not paid again")

	# the share kept at death grows with the Survival level, inside a level too
	var at := func(lv: float) -> int:
		var low := int(lv)
		return Sk.survivor_xp_for(low) + roundi((lv - low) * (Sk.survivor_xp_for(low + 1) - Sk.survivor_xp_for(low)))
	var wrong: Array = []
	for row in [[0, 25.0], [5, 25.0], [10, 35.0], [15, 38.5], [20, 42.0], [30, 50.0], [40, 55.0]]:
		if absf(Sk.keep_share(at.call(row[0])) * 100.0 - row[1]) > 0.01:
			wrong.append(row[0])
	check.call(wrong.is_empty() and is_equal_approx(Sk.keep_share(999999), 0.55), "25%% kept up to level 5, then 35, 38.5, 42, 50 and 55%% %s" % [wrong])
	var most := 0
	var drops := 0
	for sxp in range(0, 43001, 50):
		var lost: int = sxp - Sk.kept(sxp, Sk.keep_share(sxp))
		if lost < most - 1:
			drops += 1
		most = maxi(most, lost)
	check.call(drops == 0, "the XP lost never goes down as the Survival XP goes up (%d)" % drops)
	var five: Dictionary = Sk.legacy({"sxp": 1000, "xp": {}})
	var forty: Dictionary = Sk.legacy({"sxp": 43000, "xp": {"fishing": 5750}})
	check.call(five._sxp == 250 and Sk.survivor_level(five._sxp) == 2 and forty._sxp == 23650 and Sk.survivor_level(forty._sxp) == 29 and Sk.level_of(forty.fishing) == 14, "dying at level 5 leaves 2, at 40 leaves 29, and a skill at 20 leaves 14")
	var twice: Dictionary = Sk.legacy({"sxp": forty._sxp, "xp": {}})
	check.call(twice._sxp == Sk.kept(23650, Sk.keep_share(23650)) and twice._sxp < int(23650 * 0.55), "a second death uses the lower level's share")

	# refill: by level, and 15 survival XP for having played
	ann.sxp = Sk.survivor_xp_for(10)
	ann.xp = {}
	ann["played"] = true
	w.paid["Ann"] = 10
	w.points["Ann"] = 0
	w.S.ap_clock = 0.0
	w._advance_points(w._refill_secs() + 1.0)
	check.call(int(w.points["Ann"]) == Sk.refill(10) and ann.sxp == Sk.survivor_xp_for(10) + T.XP_REFILL and ann.xp.is_empty(), "a refill at level 10 gives 9 points and 15 XP straight to the Survival level")
	w._advance_points(w._refill_secs())
	check.call(ann.sxp == Sk.survivor_xp_for(10) + T.XP_REFILL, "not again without playing in between")

	# --- luck never gives food; survival never shrinks the food supply
	check.call(T.LUCK_DROPS.values().all(func(k): return T.ITEMS[k].food == 0.0 and T.ITEMS[k].water == 0.0), "luck never gives food or water")
	var grown := []
	for sxp in [0, Sk.survivor_xp_for(40)]:
		ann.sxp = sxp
		for key in w.map.stocks:
			w.S.stock[key] = 0.0
		w._grow(3600.0)
		grown.append(w.food_held())
	check.call(grown[0] > 0.0 and is_equal_approx(grown[0], grown[1]), "the food supply doesn't change with the Survival level")
	ann.hunger = 80.0
	ann.thirst = 80.0
	ann.asleep = false
	w._tick_player(ann, 0.01, T.DAY / 10.0)
	check.call(is_equal_approx(ann.hunger, 80.0 - T.HUNGER_PER_DAY / 10.0 * 0.7), "at Survival level 40 hunger drops 30% slower")

	_survival(w, ann, bob, check)

	# --- crafting: more uses, saved on the tool
	_clean(ann)
	ann.xp = {"crafting": Sk.xp_for_level(20)}
	var axe := {"type": "flint_axe", "born": 0.0, "uses": 30}
	Sk.crafted(w, "Ann", {"points": 1}, [axe], [])
	check.call(axe.uses == 48 and axe.max == 48, "a tool made at Crafting 20 has 60% more uses, and remembers them")

	# --- sneaking
	_clean(ann)
	_clean(bob)
	ann["crouch_wait"] = 0.0
	Sk.crouch_ask(ann, true)
	check.call(ann.sneaking and is_equal_approx(Sk.pace(ann), 0.5), "crouched is half speed")
	ann.hurt = 0.2
	Sk.sneak_tick(ann, 0.1)
	check.call(not ann.sneaking, "being hit stands you up")
	ann.hurt = 0.0
	ann.slots[1] = null
	ann.sneaking = true
	var palm: Vector2 = w.map.decor.palms_near(w.map.spawns[0], 4000.0).filter(func(x): return x.look >= 2)[0].pos
	ann.pos = palm
	check.call(Sk.unseen(w, palm + Vector2(300, 0), ann) and not Sk.unseen(w, palm + Vector2(100, 0), ann), "under a palm you are only seen from close")

	# --- a save from before the eight skills
	w.S.erase("skills")
	ann.xp = {"fishing": 300, "fighting": 90, "sneaking": 40, "gathering": 10}
	ann.erase("sxp")
	w.S.legacy["Gone"] = {"fishing": 40, "medicine": 9}
	w.paid = {}
	w._save()
	var w2 = World.new()
	w2.setup(true, "Ann", false)
	w2.island_id = "small"
	w2.save_path = SAVE
	root.add_child(w2)
	var old: Dictionary = w2.S.players["Ann"]
	check.call(old.xp == {"fishing": 300} and old.sxp == 300, "an old save keeps its Fishing XP, as survivor XP too, and drops the rest (%s)" % str(old.xp))
	check.call(w2.S.legacy["Gone"] == {"fishing": 40, "_sxp": 40} and w2.S.skills == 1, "and the XP waiting for a new survivor, once")
	w.queue_free()
	w2.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


## The Survival level's bonuses, and the variety rule.
static func _survival(w, ann: Dictionary, bob: Dictionary, check: Callable) -> void:
	_clean(ann)
	_clean(bob)
	w.variety.clear()
	w.paid = {}
	# a maxed skill still raises the Survival level
	ann.xp = {"fishing": Sk.xp_for_level(20)}
	Sk.earn(w, ann, "fishing", 50)
	check.call(ann.sxp == 50 and ann.xp.fishing == Sk.xp_for_level(20), "a maxed skill still raises the Survival level")
	ann.sxp = Sk.survivor_xp_for(40)
	check.call(Sk.survivor_level(ann.sxp + 5000) == 40, "level 40 is the end")

	# cooking and the rest count once, straight to the Survival level
	_clean(ann)
	Sk.earn(w, ann, "survival", T.XP_COOK)
	check.call(ann.sxp == T.XP_COOK and ann.xp.is_empty(), "cooking counts once")

	# the +30% bonus: every 250 in one skill in a day moves it
	_clean(ann)
	w.variety.clear()
	Sk.earn(w, ann, "foraging", 250)
	check.call(ann.xp.foraging == 250, "250 from level 0 is all full")
	var bonus: String = w.variety["Ann"].bonus
	check.call(bonus in T.XP_BONUS_POOL and bonus != "foraging", "and another skill gets the bonus (%s)" % bonus)
	ann.xp = {}
	Sk.earn(w, ann, bonus, 100)
	check.call(ann.xp[bonus] == 130, "the bonus skill gets 30% more")
	var never := true
	for i in 60:
		w.variety.clear()
		Sk.earn(w, ann, ["foraging", "melee", "defence", "sneaking"][i % 4], 250)
		never = never and w.variety["Ann"].bonus in T.XP_BONUS_POOL
	check.call(never, "the bonus never lands on a fighting skill")
	w.variety["Ann"].left = 0.5
	Sk.variety_tick(w, ann, 1.0)
	check.call(w.variety["Ann"].bonus == "" and ann["var"].bonus == "", "the bonus runs out while playing")

	_levels_a_day(w, ann, check)
	_record(w, ann, check)

	# walking, stamina and hands at level 40
	_clean(ann)
	ann.sxp = Sk.survivor_xp_for(40)
	bob.sxp = 0
	check.call(is_equal_approx(Sk.pace(ann), 1.1) and is_equal_approx(Sk.pace(bob), 1.0), "walking at level 40 is 10% faster")
	ann.cs = "guard"
	check.call(is_equal_approx(Sk.pace(ann), 1.0), "but not while guarding or striking")
	ann.cs = ""
	check.call(is_equal_approx(w.stam_max(ann), T.STAM_MAX * 1.5) and is_equal_approx(w.stam_max(bob), T.STAM_MAX), "the stamina bar is 150 at level 40")
	w._start(ann, "gather", 10.0, "x")
	var gather: float = ann.act_len
	w._start(ann, "break", 10.0, "x")
	var breaking: float = ann.act_len
	w._start(ann, "take", 10.0, "x")
	check.call(is_equal_approx(gather, 9.0) and is_equal_approx(breaking, 10.0) and is_equal_approx(ann.act_len, 10.0), "faster hands, but not for breaking or stealing")
	ann.act = ""


## Full XP until 3 levels are gained in a day, then a slow drop to 65% (skills.gd, XP_DAY_LEVELS).
static func _levels_a_day(w, ann: Dictionary, check: Callable) -> void:
	# from level 10, three levels are all full
	_clean(ann)
	w.variety.clear()
	ann.xp = {"fishing": Sk.xp_for_level(10)}
	Sk.earn(w, ann, "fishing", 975)
	var v: Dictionary = w.variety["Ann"]
	check.call(ann.xp.fishing == 1625 + 975 and is_equal_approx(v.gained.fishing, 3.0), "975 XP from level 10 is three levels, all full")
	var shares := [4.0, 5.0, 6.0, 8.0].map(func(n): return snappedf(Sk.day_share(n, 10), 0.001))
	check.call(shares == [0.883, 0.767, 0.65, 0.65] and Sk.day_share(3.0, 10) == 1.0 and Sk.day_share(8.0, 4) == 1.0, "after 4, 5, 6 and 8 levels: 88.3, 76.7, 65, 65%% (%s)" % str(shares))
	v.gained.fishing = 4.0
	ann.sxp = 0
	var had := int(ann.xp.fishing)
	Sk.earn(w, ann, "fishing", 60)
	check.call(ann.xp.fishing - had == 53 and ann.sxp == 53, "88.3%% of 60 is 53, the Survival level too (%d)" % (ann.xp.fishing - had))

	# up to level 5 is free
	_clean(ann)
	w.variety.clear()
	Sk.earn(w, ann, "fishing", 500)
	v = w.variety["Ann"]
	check.call(ann.xp.fishing == 500 and is_zero_approx(v.gained.fishing), "up to level 5 is full and counts nothing")
	Sk.earn(w, ann, "fishing", 600)
	check.call(ann.xp.fishing == 1100 and is_equal_approx(v.gained.fishing, 3.0), "and from there levels 5 to 8 are full")

	# each bar has its own count
	Sk.earn(w, ann, "foraging", 10)
	ann.xp["melee"] = Sk.xp_for_level(6)
	Sk.earn(w, ann, "melee", 200)
	check.call(is_equal_approx(v.gained.fishing, 3.0) and is_zero_approx(v.gained.foraging) and v.gained.melee > 0.9 and not v.gained.has("ranged"), "one bar's count leaves the others alone")

	# a new real day
	v.gained.fishing = 7.0
	v.day -= 1
	w.S.speed = 600.0
	had = ann.xp.fishing
	Sk.earn(w, ann, "fishing", 20)
	w.S.speed = 1.0
	check.call(ann.xp.fishing - had == 20 and v.gained.fishing < 0.1 and v.gained.size() == 1, "a new real day starts again, whatever the island's speed")

	# small amounts keep their fraction
	_clean(ann)
	w.variety.clear()
	v = Sk.variety_of(w, "Ann")
	ann.xp = {"fishing": Sk.xp_for_level(12)}
	v.gained["fishing"] = 6.0
	for i in 100:
		Sk.earn(w, ann, "fishing", 2)
	check.call(ann.xp.fishing - Sk.xp_for_level(12) == 130, "2 XP at a time at 65%%, 100 times, is 130 (%d)" % (ann.xp.fishing - Sk.xp_for_level(12)))

	# bonus and drop together
	w.variety.clear()
	v = Sk.variety_of(w, "Ann")
	ann.xp = {"fishing": Sk.xp_for_level(12)}
	v.gained["fishing"] = 5.0
	v.bonus = "fishing"
	v.left = 100.0
	Sk.earn(w, ann, "fishing", 100)
	check.call(ann.xp.fishing - Sk.xp_for_level(12) == 99 and v.carry.fishing > 0.6, "the bonus and 76.7%% make 99 of 100 (%d)" % (ann.xp.fishing - Sk.xp_for_level(12)))

	# new items and cooking are full and count nothing; the screens are told
	v.bonus = ""
	v.gained["fishing"] = 6.0
	had = ann.xp.fishing
	Sk.earn(w, ann, "fishing", T.XP_NEW_ITEM, "", true)
	ann.sxp = 0
	Sk.earn(w, ann, "survival", T.XP_COOK)
	check.call(ann.xp.fishing - had == T.XP_NEW_ITEM and ann.sxp == T.XP_COOK and v.gained.fishing == 6.0, "new items and cooking are full and count nothing")
	Sk.variety_tick(w, ann, 0.02)
	check.call(ann["var"].day.fishing == [65, 0] and ann["var"].reset > 0 and ann["var"].reset <= 1440, "the screens are told the percent and the minutes to the reset (%s)" % str(ann["var"].day))
	v.gained["fishing"] = 1.55
	Sk.variety_tick(w, ann, 0.02)
	check.call(ann["var"].day.fishing == [100, 14], "and the tenths of a level left (%s)" % str(ann["var"].day))
	v.gained["fishing"] = 2.99
	Sk.variety_tick(w, ann, 0.02)
	check.call(ann["var"].day.fishing == [100, 1], "never 0.0 while it is still full")

	# dying keeps the counts, and below level 5 it is still full
	v.gained["fishing"] = 6.0
	ann.xp = {"fishing": Sk.xp_for_level(3)}
	Sk.earn(w, ann, "fishing", 40)
	check.call(ann.xp.fishing == Sk.xp_for_level(3) + 40 and v.gained.fishing == 6.0, "below level 5 is full, also late in the day")

	# a bar at its highest level still counts
	ann.xp = {"melee": Sk.xp_for_level(10)}
	Sk.earn(w, ann, "melee", Sk.xp_to_next(9) * 2)
	check.call(is_equal_approx(v.gained.melee, 2.0), "a full bar still counts levels (%s)" % str(v.gained.melee))

	# an old save has no counts
	w.variety["Ann"] = {"day": Sk.real_day(), "n": {"fishing": 900}, "carry": {}, "bonus": "", "left": 0.0}
	ann.xp = {"fishing": Sk.xp_for_level(12)}
	Sk.earn(w, ann, "fishing", 100)
	check.call(ann.xp.fishing == Sk.xp_for_level(12) + 100 and w.variety["Ann"].gained.fishing > 0.0, "an old save starts at 0")


## The hidden record (xp_log.gd).
static func _record(w, ann: Dictionary, check: Callable) -> void:
	check.call(w.xp_log == null, "Practise alone writes no record")
	var dir := "user://selftest_stats"
	var abs := ProjectSettings.globalize_path(dir)
	DirAccess.make_dir_recursive_absolute(abs)
	for f in DirAccess.get_files_at(abs):
		DirAccess.remove_absolute(abs.path_join(f))
	var log = XpLog.new()
	log.dir = dir
	var now := Time.get_unix_time_from_system()
	var old := "xp-%s.jsonl" % Time.get_date_string_from_unix_time(int(now - 31 * 86400))
	var keep := "xp-%s.jsonl" % Time.get_date_string_from_unix_time(int(now - 29 * 86400))
	for f in [old, keep]:
		FileAccess.open(abs.path_join(f), FileAccess.WRITE).store_string("{}\n")
	log.clean(now)
	check.call(not FileAccess.file_exists(abs.path_join(old)) and FileAccess.file_exists(abs.path_join(keep)), "a record 31 days old is deleted")
	DirAccess.remove_absolute(abs.path_join(keep))

	var t: int = int(now / T.XP_LOG_BLOCK) * T.XP_LOG_BLOCK
	log.add("Ann", "fishing", 10.0, 10, 100, 0.5, 6, t + 1.0)
	log.add("Ann", "fishing", 10.0, 7, 70, 0.9, 7, t + 61.0)
	log.add("Ann", "melee", 3.0, 3, 100, 0.1, 2, t + 400.0)
	log.flush(t + 500.0)
	check.call(DirAccess.get_files_at(abs).is_empty(), "nothing is written before the block is over")
	log.flush(t + T.XP_LOG_BLOCK)
	var file := "xp-%s.jsonl" % Time.get_date_string_from_unix_time(t)
	var text := FileAccess.get_file_as_string(abs.path_join(file))
	var lines := Array(text.strip_edges().split("\n")).map(func(l): return JSON.parse_string(l))
	lines.sort_custom(func(a, b): return a.bar < b.bar)
	var f0: Dictionary = lines[0]
	check.call(lines.size() == 2 and f0.bar == "fishing" and f0.plain == 20.0 and f0.got == 17.0 and f0.low == 70.0 and f0.lv == 7.0 \
			and f0.t == float(t) and f0.mins == 1.0 and f0.gained == 0.9 and lines[1].mins == 2.0, "one line per skill per block with the right numbers (%s)" % text)
	check.call(f0.who == "Ann".sha256_text().substr(0, 8) and not text.contains("Ann"), "the player's name is not in it")

	# the game writes it for what was earned, not for what skips the rule
	w.xp_log = log
	_clean(ann)
	w.variety.clear()
	Sk.earn(w, ann, "defence", 10)
	Sk.earn(w, ann, "defence", 20, "", true)
	log.close()
	text = FileAccess.get_file_as_string(abs.path_join("xp-%s.jsonl" % Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()))))
	check.call(text.contains('"bar":"defence"') and text.contains('"got":10,'), "earned XP reaches the record")
	w.xp_log = null
	for f in DirAccess.get_files_at(abs):
		DirAccess.remove_absolute(abs.path_join(f))
	DirAccess.remove_absolute(abs)
