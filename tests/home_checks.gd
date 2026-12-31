extends RefCounted
## The home (scripts/home.gd): seat, mat, bed, the twelve kinds round a fire, the four cosy levels, the time you
## take with you, the bed under a roof and the switch. Run by selftest.gd --only=home_checks, on the small island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Craft = preload("res://scripts/craft.gd")
const Home = preload("res://scripts/home.gd")
const Bridge = preload("res://scripts/bridge.gd")
const Roof = preload("res://scripts/roof.gd")
const Sk = preload("res://scripts/skills.gd")
const Art = preload("res://scripts/art.gd")
const Parts = preload("res://scripts/island_parts.gd")

const SAVE := "user://selftest_home.save"
const HOUR := T.DAY / 24.0

var t
var w
var ann: Dictionary
var bob: Dictionary
var fire: Dictionary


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
	w._join_player(62, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	_building()
	_levels()
	_hunger_and_thirst()
	_taking_it()
	_healing()
	_bed()
	_switched_off()
	_telling()
	_test_tools()
	_saving()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _reset(mode := "new") -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.S.corpses.clear()
	w.deck.clear()
	w.map.walls.clear()
	w.roofs = {}
	w.drawing.clear()
	w.homes_here.clear()
	w.S.building = mode
	w.S.speed = 1.0
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 62
	for p in [ann, bob]:
		for k in ["home_at", "home_in", "cosy_lv", "cosy_left", "slept", "sxp"]:
			p.erase(k)
		p.slots = [null, null]
		p.sel = 0
		p.act = ""
		p.cs = ""
		p.down = false
		p.asleep = false
		p.known = {}
		p.made = {}
		p.input = Vector2.ZERO
		p.hp = 100.0
		p.hunger = 100.0
		p.thirst = 100.0
		p.calm_t = 100.0
		p.pos = w.map.test_ground
		w.points[p.name] = 40
		w.paid[p.name] = T.SURVIVOR_MAX
	bob.pos = w.map.test_ground + Vector2(900, 0)
	fire = _made("campfire", Vector2(0, -40), {"branch": 2})
	fire["fuel"] = 1.0e9
	fire["out"] = false


func _made(kind: String, from: Vector2, cost := {}) -> Dictionary:
	var b := {"id": w.S.next_id, "kind": kind, "pos": w.map.test_ground + from, "owner": "Ann", "cost": cost.duplicate(), "need": {},
		"paid": 0, "placed": w.S.time, "done": true}
	w.S.next_id += 1
	w.S.builds.append(b)
	return b


func _chest(from: Vector2) -> Dictionary:
	var st := {"id": w.S.next_id, "kind": "chest", "pos": w.map.test_ground + from, "owner": "Ann", "items": []}
	w.S.next_id += 1
	w.S.stashes.append(st)
	return st


## The first `n` of: seat, mat, bed, table, chest, walls, roof, floor.
func _kinds(n: int) -> void:
	var adds := [
		func(): _made("seat", Vector2(-60, 0)),
		func(): _made("mat", Vector2(60, 0)),
		func(): _made("bed", Vector2(0, 60)),
		func(): _made("crafting_table", Vector2(-90, 0)),
		func(): _chest(Vector2(90, 0)),
		func():
			for i in 8:
				_made("leaf_wall", Vector2(i * 20 - 70, -120)),
		func():
			for i in 4:
				_made("hut_roof", Vector2(i * 40 - 60, -80)),
		func():
			for i in 6:
				w.deck[Bridge.cell(w.map.test_ground) + Vector2i(i - 3, 3)] = Bridge.PLANK,
	]
	for i in n:
		adds[i].call()


func _mask() -> int:
	return Home.kinds_at(w, fire)


## `secs` real seconds of `p` standing still, at `speed` times world time.
func _live(p: Dictionary, secs: float, speed := 1.0, step := 0.5) -> void:
	var done := 0.0
	while done < secs - 0.001:
		var dt := minf(step, secs - done)
		w._tick_player(p, dt, dt * speed)
		done += dt


# --- the three builds -------------------------------------------------------------

func _building() -> void:
	_reset()
	fire["out"] = true
	w.S.builds.clear()
	var home: Array = Craft.wheel(w).filter(func(g): return g.name == "Home")
	check(home.size() == 1 and home[0].ids == ["seat", "mat", "bed"], "the new wheel has a Home group")
	for kind in ["seat", "mat", "bed"]:
		w.S.builds.clear()
		w._on_build(1, kind, ann.pos + Vector2(40, 0))
		check(w.S.builds.size() == 1 and w.S.builds[0].kind == kind, "%s can be placed" % kind)
		var b: Dictionary = w.S.builds[0]
		var parts: Array = []
		for k in b.need:
			for n in int(b.need[k]):
				parts.append("moss" if k == "soft" else k)
		for item in parts:
			ann.slots = [w._new_item(item), null]
			ann.sel = 0
			ann.pos = b.pos + Vector2(-20, 0)
			w._use_build(ann, b)
			w._finish(ann)
		check(b.done and not b.cost.has("soft"), "%s is finished, with real things in its cost" % kind)
		check(not w.map.walls.has(Vector2i((b.pos / T.WALL_SIZE).floor())), "%s doesn't block the way" % kind)
	check(w.S.builds[0].cost == {"log": 1, "branch": 1, "moss": 2}, "a bed can be stuffed with moss")
	_reset()
	var at: Vector2 = w.snap_build("frame", ann.pos + Vector2(50, 0))
	_made("frame", at - w.map.test_ground)
	check(w.place_error(ann, "seat", at + Vector2(T.WALL_SIZE, 0)) == "", "a seat can stand next to a wall")
	_reset("old")
	w.S.builds.clear()
	w._on_build(1, "seat", ann.pos + Vector2(40, 0))
	check(w.S.builds.is_empty() and Craft.wheel(w) == T.WHEEL, "switch off: no Home group and no seat")


# --- what counts ------------------------------------------------------------------

func _levels() -> void:
	for pair in [[0, 0], [1, 0], [2, 1], [4, 2], [6, 3], [8, 4]]:
		_reset()
		_kinds(pair[0])
		check(Home.count(_mask()) == pair[0] and Home.level(_mask()) == pair[1], "%d kinds give level %d" % pair)
	check(T.HOME_KINDS.size() == 12, "there are twelve kinds")
	_reset()
	_chest(Vector2(40, 0))
	_chest(Vector2(80, 0))
	check(Home.count(_mask()) == 1, "two chests count once")
	_reset()
	for i in 7:
		_made("log_wall" if i % 2 else "stone_wall", Vector2(i * 20, 60))
	check(Home.count(_mask()) == 0, "seven walls are nothing")
	_made("gate", Vector2(-40, 60))
	check(Home.count(_mask()) == 1, "the eighth, a gate, makes them a kind")
	_reset()
	var sign := _made("sign", Vector2(40, 0))
	var flag := _made("flag", Vector2(-40, 0))
	flag["cloth"] = 7
	check(Home.count(_mask()) == 0, "an empty sign and flag don't count")
	for key in ["sign:%d" % sign.id, "cloth:7"]:
		var pic = w.drawing._blank(key)
		pic.pix[5] = 1
		w.drawing.pics[key] = pic
	check(Home.count(_mask()) == 2, "drawn ones do")
	_reset()
	var lamp := _made("frame", Vector2(40, 0))
	lamp["lit"] = true
	var shelf := _made("leaf_wall", Vector2(-40, 0))
	shelf["shelf"] = [w._new_item("shell")]
	check(Home.count(_mask()) == 2, "a burning lamp and a shelf with something on it count")
	lamp["lit"] = false
	shelf.shelf.clear()
	check(Home.count(_mask()) == 0, "dark and empty they don't")
	_reset()
	_made("seat", Vector2(0, -40 + T.HOME_RADIUS + 4))
	var seat := _made("mat", Vector2(0, 0))
	seat["done"] = false
	_made("bed", Vector2(30, 0))["burn"] = 5.0
	check(Home.count(_mask()) == 0, "too far, unfinished or on fire doesn't count")
	_reset()
	_kinds(2)
	Home.tick(w)
	check(w.homes_here.size() == 1 and Home.level(fire.home) == 1, "a burning fire with two kinds is a home")
	fire["out"] = true
	Home.tick(w)
	check(w.homes_here.is_empty() and not fire.has("home"), "a cold fire is none")
	fire["embers"] = 30.0
	Home.tick(w)
	check(w.homes_here.size() == 1, "embers count")
	_reset()
	_kinds(8)
	Home.tick(w)
	check(w.homes_here[0].lv == 4, "eight kinds, level 4")
	w.S.builds.erase(w.S.builds.filter(func(b): return b.kind == "seat")[0])
	Home.tick(w)
	check(w.homes_here[0].lv == 3, "break one and it is level 3 at the next look")


# --- hunger and thirst -------------------------------------------------------------

func _home(kinds: int) -> void:
	_reset()
	_kinds(kinds)
	Home.tick(w)


func _hunger_and_thirst() -> void:
	_home(4)
	w._tick_player(ann, 0.01, T.DAY * 0.5)
	check(absf(ann.hunger - 65.0) < 0.2 and ann.thirst < 0.2, "level 2: food lasts longer, water not yet")
	_home(6)
	w._tick_player(ann, 0.01, T.DAY * 0.25)
	check(absf(ann.hunger - 82.5) < 0.2 and absf(ann.thirst - 65.0) < 0.2, "level 3: both last longer")
	_home(6)
	ann["sxp"] = Sk.survivor_xp_for(T.SURVIVOR_MAX)
	var needs: float = Sk.need_mult(T.SURVIVOR_MAX)
	var mult := Home.need_mult({"home_at": 3}, needs, "food")
	check(mult >= T.HOME_NEED_FLOOR and mult < needs, "with Survival they multiply, never below half")
	check(Home.need_mult({"home_at": 3}, 0.6, "food") == T.HOME_NEED_FLOOR, "the floor")


# --- taking it with you -----------------------------------------------------------

func _away(p: Dictionary) -> void:
	p.pos = w.map.test_ground + Vector2(600, 0)


func _taking_it() -> void:
	for speed in [1.0, 10.0, 600.0]:
		_home(4)
		_live(ann, 9.0, speed)
		check(float(ann.get("cosy_left", 0.0)) == 0.0, "nothing to take after 9 seconds")
		_live(ann, 1.0, speed)
		check(absf(ann.cosy_left - 3.0 * HOUR) < 0.01 and ann.cosy_lv == 2, "ten seconds fill it, at x%d" % int(speed))
		_away(ann)
		_live(ann, 1.5 * HOUR / speed, speed, HOUR / speed / 20.0)
		check(Home.view(ann) == [2, false, 10], "half used up after 1.5 game hours, at x%d" % int(speed))
		_live(ann, 1.6 * HOUR / speed, speed, HOUR / speed / 20.0)
		check(Home.view(ann)[0] == 0, "gone after three, at x%d" % int(speed))
	_home(4)
	_live(ann, 6.0)
	_away(ann)
	_live(ann, 1.0)
	ann.pos = w.map.test_ground
	_live(ann, 6.0)
	check(float(ann.get("cosy_left", 0.0)) == 0.0, "leaving starts the ten seconds again")
	_home(2)
	_live(ann, 20.0)
	check(Home.view(ann) == [1, true, Home.STEPS], "a camp shows at home")
	_away(ann)
	_live(ann, 0.5)
	check(Home.view(ann)[0] == 0, "and gives nothing to take")
	_home(4)
	ann["cosy_lv"] = 4
	ann["cosy_left"] = 6.0 * HOUR
	_live(ann, 30.0)
	check(ann.cosy_lv == 4 and ann.cosy_left < 6.0 * HOUR, "a weaker camp doesn't shorten a level 4 bonus into its own")
	check(absf(ann.cosy_left - (6.0 * HOUR - 30.0)) < 1.0, "it only runs on")
	_home(4)
	_live(ann, 11.0)
	fire["out"] = true
	Home.tick(w)
	_live(ann, 1.0, HOUR)
	check(ann.cosy_lv == 2 and ann.cosy_left < 3.0 * HOUR, "the fire goes out: the time starts running")
	var left: float = ann.cosy_left
	ann.asleep = true
	_live(ann, 5.0, HOUR)
	check(ann.cosy_left == left, "it stands still while you are offline")
	ann.asleep = false
	_home(4)
	_live(bob, 1.0)
	bob.pos = w.map.test_ground
	_live(bob, 11.0)
	check(bob.cosy_lv == 2, "a stranger gets the same as the builder")
	check(not w._new_survivor("Cy", bob.pos, 0).has("cosy_left"), "death ends it: a new survivor has none")
	_reset()
	_kinds(2)
	var other := _made("campfire", Vector2(30, -40), {"branch": 2})
	other["fuel"] = 1.0e9
	other["out"] = false
	Home.tick(w)
	check(Home.at_home(w, ann) == 1, "two fires don't add up")


# --- healing ----------------------------------------------------------------------

func _gain(secs: float) -> float:
	ann.hp = 10.0
	_live(ann, secs, 10.0)
	return ann.hp - 10.0


func _healing() -> void:
	_reset()
	var plain := _gain(10.0)
	_home(2)
	check(absf(_gain(10.0) - plain * 2.0) < 0.1, "a camp: health comes back twice as fast")
	_home(8)
	check(absf(_gain(10.0) - plain * 3.0) < 0.1, "a dream home: three times")
	ann.calm_t = 0.0
	_live(ann, 49.0, 0.0)
	check(Home.heal_mult(ann, 1.0) == 1.0, "not 49 seconds after a hit")
	_live(ann, 10.0, 0.0)
	check(Home.heal_mult(ann, 1.0) == 1.0, "nor 59")
	_live(ann, 1.0, 0.0)
	check(Home.heal_mult(ann, 1.0) == 3.0, "back after 60")
	ann["sxp"] = Sk.survivor_xp_for(T.SURVIVOR_MAX)
	check(Home.heal_mult(ann, 3.5) == 3.5 and Home.heal_mult(ann, 1.75) == 3.0, "with Survival the larger of the two counts")
	ann.hunger = 20.0
	check(_gain(10.0) == 0.0, "no healing while hungry, home or not")


# --- the bed ------------------------------------------------------------------------

func _bed() -> void:
	_reset()
	var bed := _made("bed", Vector2(0, 0))
	ann.pos = bed.pos + Vector2(30, 0)
	ann.hp = 50.0
	ann.hunger = 5.0
	ann.asleep = true
	_live(ann, 10.0, 10.0)
	check(ann.hp == 50.0, "a bed under the open sky heals nobody")
	var roof := _made("hut_roof", Vector2.ZERO)
	roof.pos = Roof.snap(bed.pos)
	_made("frame", w.snap_build("frame", bed.pos + Vector2(T.WALL_SIZE * 0.5, T.WALL_SIZE * 0.5)) - w.map.test_ground)
	w._index_walls()
	check(Roof.group_at(w, bed.pos) >= 0, "the bed is under the roof")
	_live(ann, 10.0, 10.0)
	check(absf(ann.hp - (50.0 + T.REGEN_HP_PER_DAY / T.DAY * 100.0)) < 0.05 and ann.slept, "under a roof you heal asleep, hungry too")
	w._join_player(1, "Ann")
	check(not ann.has("slept") and not ann.asleep, "and are told once when you come back")
	ann.asleep = true
	ann.hp = 50.0
	ann.pos = bed.pos + Vector2(T.BED_REACH + 8.0, 0)
	_live(ann, 10.0, 10.0)
	check(ann.hp == 50.0, "not away from the bed")
	ann.asleep = false


# --- the switch, the network, the test tools, saving -----------------------------------

func _switched_off() -> void:
	_home(8)
	_live(ann, 11.0)
	w.S.building = "old"
	Home.tick(w)
	_live(ann, 0.5)
	check(w.homes_here.is_empty() and not fire.has("home") and Home.view(ann)[0] == 0, "switch off: no cosy levels")


func _telling() -> void:
	_home(4)
	_live(ann, 11.0)
	var sent: Dictionary = Parts.light(w.S.players)
	check(not sent.Ann.has("cosy_left") and not sent.Ann.has("home_at"), "your bonus is in nobody's snapshot")
	check(Home.view(ann) == [2, true, Home.STEPS] and Home.says(Home.view(ann)) == T.HOME_TIPS[1], "the icon at home")
	check(fire.cosy_said == 2, "the home's level has been said")
	_away(ann)
	_live(ann, 0.5)
	check(Home.says(Home.view(ann)) == "Still warm from home.", "and away from it")


func _test_tools() -> void:
	for n in T.HOME_LEVELS:
		_reset()
		w.S.builds.clear()
		Home.build_here(w, ann, n)
		Home.tick(w)
		check(w.homes_here.size() == 1 and Home.count(Home.kinds_at(w, w.S.builds[0])) == n, "F1 builds a home of %d kinds" % n)
	_live(ann, 11.0)
	Home.minute_left(w, ann)
	check(ann.cosy_left == 60.0, "one minute left")


func _saving() -> void:
	_home(4)
	_live(ann, 11.0)
	_away(ann)
	w._save()
	var builds: int = w.S.builds.size()
	var left: float = ann.cosy_left
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(w.S.builds.size() == builds and ann.cosy_lv == 2 and ann.cosy_left == left, "saved and loaded")
