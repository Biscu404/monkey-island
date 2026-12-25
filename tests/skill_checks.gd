extends RefCounted
## The seven skills and the Survival level: XP, what they change, and old saves. Run from selftest.gd.

const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Craft = preload("res://scripts/craft.gd")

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
	ann["want_sneak"] = true
	ann["sneak_broken"] = false
	Sk.sneak_tick(ann)
	check.call(ann.sneaking and is_equal_approx(Sk.pace(ann), 0.5), "Ctrl sneaks at half speed")
	Sk.break_sneak(ann)
	Sk.sneak_tick(ann)
	check.call(not ann.sneaking, "being hit ends it, even with Ctrl still down")
	ann.want_sneak = false
	Sk.sneak_tick(ann)
	ann.want_sneak = true
	ann.slots[1] = {"type": "torch_lit", "born": 0.0, "left": 100.0}
	Sk.sneak_tick(ann)
	check.call(not ann.sneaking, "no sneaking with a lit torch")
	ann.slots[1] = null
	ann.want_sneak = false
	Sk.sneak_tick(ann)
	ann.want_sneak = true
	Sk.sneak_tick(ann)
	var palm: Vector2 = w.map.palms[0]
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

	# 80% after 250 in a day, kept through death, over the next day
	_clean(ann)
	w.variety.clear()
	Sk.earn(w, ann, "foraging", 250)
	check.call(ann.xp.foraging == 250, "the first 250 of a day count fully")
	var bonus: String = w.variety["Ann"].bonus
	check.call(bonus in T.XP_BONUS_POOL and bonus != "foraging", "and another skill gets the bonus (%s)" % bonus)
	ann.xp = {}
	Sk.earn(w, ann, "foraging", 100)
	check.call(ann.xp.foraging == 80 and ann.sxp == 330, "then 80%, the Survival level too")
	ann.xp = {}
	Sk.earn(w, ann, "foraging", T.XP_NEW_ITEM, "", true)
	check.call(ann.xp.foraging == T.XP_NEW_ITEM, "a new item is always full")
	ann.xp = {}
	Sk.earn(w, ann, bonus, 100)
	check.call(ann.xp[bonus] == 130, "the bonus skill gets 30% more")
	w.variety["Ann"].day -= 1
	ann.xp = {}
	Sk.earn(w, ann, "foraging", 100)
	check.call(ann.xp.foraging == 100, "the next real day it is full again")
	var never := true
	for i in 60:
		w.variety.clear()
		Sk.earn(w, ann, ["foraging", "melee", "defence", "sneaking"][i % 4], 250)
		never = never and w.variety["Ann"].bonus in T.XP_BONUS_POOL
	check.call(never, "the bonus never lands on a fighting skill")
	w.variety["Ann"].left = 0.5
	Sk.variety_tick(w, ann, 1.0)
	check.call(w.variety["Ann"].bonus == "" and ann["var"].bonus == "", "the bonus runs out while playing")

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
