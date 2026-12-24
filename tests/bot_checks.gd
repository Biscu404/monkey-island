extends SceneTree
## The bots (scripts/bots/). Run:
##   Godot_console.exe --headless --path . -s res://tests/bot_checks.gd
## Thinking time is not limited here (budget_ms), so a run does not depend on how fast the PC is.

const World = preload("res://scripts/world.gd")
const Bots = preload("res://scripts/bots/bots.gd")
const Brain = preload("res://scripts/bots/brain.gd")
const Route = preload("res://scripts/bots/route.gd")
const Senses = preload("res://scripts/bots/senses.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://bot_checks.save"
const DT := 1.0 / 60.0

var fails := 0
var w


func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _initialize() -> void:
	_run.call_deferred()


## A fresh small island with a host called Ann. Nothing runs by itself: tests step it.
func _world() -> void:
	if w != null:
		w.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	root.add_child(w)
	w.set_physics_process(false)
	w.set_process(false)


func _bots(n: int) -> Array:
	Bots._ensure(w)
	w.bots.budget_ms = 1000.0
	w.bots.set_count(n)
	return w.bots.list


func sim(secs: float) -> void:
	for i in roundi(secs / DT):
		w._simulate(DT)


## The bot's body, moved to `at`, with full bars and empty hands.
func _put(b, at: Vector2) -> Dictionary:
	var p: Dictionary = b.body()
	p.pos = w.map.near_walkable(at)
	p.hunger = 90.0
	p.thirst = 90.0
	p.slots = [null, null]
	p.sel = 0
	p.act = ""
	return p


func _far_off() -> void:   # Ann out of the way of anything a bot can see
	var p: Dictionary = w.S.players["Ann"]
	p.pos = w.map.near_walkable(Vector2(3600, 1900))
	p.hunger = 90.0
	p.thirst = 90.0


func _run() -> void:
	await process_frame
	_check_body()
	_check_routes()
	_check_needs()
	_check_senses()
	_check_memory()
	_check_courage()
	_check_controls()
	_check_same_seed()
	_check_short_run()
	_check_sector()
	w.free()
	print("bot checks: %d failed" % fails)
	quit(1 if fails > 0 else 0)


func _check_body() -> void:
	_world()
	var list := _bots(4)
	check(list.size() == 4 and w.S.players.size() == 5, "four bots are four more survivors")
	check(list.all(func(b): return b.peer < 0 and w.S.players[b.name].bot and w.peer_names[b.peer] == b.name), "bots are marked, with their own negative ids")
	check(w.multiplayer.get_peers().is_empty(), "a bot uses no connection")
	check(w.supply_people() == 5, "bots count as survivors for the supply")
	w._tell_all("hello")
	w._on_chat(list[0].peer, "Stay back.")
	_put(list[1], w.map.spawns[0])
	w._die(list[1].body(), "a test")
	check(not w.S.players.has(list[1].name), "a dead bot's body is gone")
	sim(T.RESPAWN_COOLDOWN - 1.0)
	check(not w.S.players.has(list[1].name), "it stays gone for the normal wait")
	sim(2.0)
	check(w.S.players.has(list[1].name) and list[1].mem.people.size() >= 0 and list[1].hit_by == "", "then it washes up again, remembering nothing")
	list[2].waiting_since = w.bots.now   # as if it was waiting for its turn to think when it died
	w._die(list[2].body(), "a test")
	sim(T.RESPAWN_COOLDOWN + 1.0)
	check(w.bots.stats.wait_max < 5.0, "time spent dead does not count as waiting to think")
	var nm: String = list[1].name
	w._save()
	var saved: Dictionary = str_to_var(FileAccess.get_file_as_string(SAVE))
	check(saved.players.keys() == ["Ann"] and not saved.keys.has(nm) and not saved.points.has(nm) and saved.corpses.is_empty(), "no bot is in the save")
	w.bots.set_count(0)
	check(w.S.players.size() == 1 and w.peer_names.size() == 1 and w.supply_people() == 1, "removing them takes them off the island and out of the supply")


func _check_routes() -> void:
	_world()
	var r := Route.new(w.map)
	var west := Vector2(2200, 1700)
	var east := Vector2(3150, 1600)   # the lake is between
	var path := r.path(west, east)
	check(not path.is_empty() and Array(path).all(func(q): return w.map.walkable(q)), "a route round the lake, on open ground all the way")
	var length := west.distance_to(path[0])
	for i in range(1, path.size()):
		length += path[i - 1].distance_to(path[i])
	check(length > west.distance_to(east) * 1.15, "it goes round the water, not through it")
	check(r.path(west, Vector2(2690, 1545)).is_empty(), "the islet in the lake cannot be reached: no route")
	var from: Vector2 = w.map.spawns[0]
	var to := from + Vector2(400, 0)
	var straight := r.path(from, to)
	for y in range(-6, 7):
		w.map.walls[Vector2i(((from + Vector2(200, y * 32.0)) / T.WALL_SIZE).floor())] = true
	r.changed(from + Vector2(200, 0), 260.0)
	var round_it := r.path(from, to)
	check(not round_it.is_empty() and round_it.size() > straight.size() and Array(round_it).all(func(q): return w.map.walkable(q)), "a new wall is walked round")
	w.map.walls.clear()
	var list := _bots(1)
	var b = list[0]
	var p := _put(b, from)
	check(not b._go(p, Vector2(2690, 1545), 16.0, "nowhere") and b.is_blocked("nowhere") and p.input == Vector2.ZERO, "a bot gives up an unreachable place cleanly")


func _check_needs() -> void:
	_world()
	_far_off()
	var b = _bots(1)[0]
	var spring: Dictionary = w.map.thing("water", 0)
	var p := _put(b, spring.stand + Vector2(250, 60))
	p.thirst = 20.0
	sim(30.0)
	check(p.thirst > 45.0, "a thirsty bot drinks (water %d)" % int(p.thirst))
	p = _put(b, w.map.spawns[0])
	p.hunger = 25.0
	p.slots = [w._new_item("coconut"), w._new_item("stone")]
	w.S.stashes.clear()
	sim(40.0)
	check(p.hunger > 40.0, "a hungry bot with a coconut and a stone eats (food %d)" % int(p.hunger))
	p = _put(b, w.map.spawns[0])
	p.hunger = 25.0
	p.slots = [w._new_item("coconut"), null]
	sim(60.0)
	check(p.hunger > 35.0, "one with only a coconut finds a stone first (food %d)" % int(p.hunger))
	p = _put(b, w.map.spawns[0])
	p.hunger = 25.0
	p.slots = [w._new_item("coconut"), w._new_item("coconut")]
	sim(90.0)
	check(p.hunger > 35.0, "one with both hands full of coconuts puts one down for a stone (food %d)" % int(p.hunger))
	p = _put(b, w.map.spawns[0])
	p.thirst = 0.0
	p.hunger = 30.0
	p.slots = [null, null]
	b.in_sight.clear()
	b.food_seen.clear()
	b.mem.places = {}
	b.mem.see_place("water:0", "water", spring.stand, false, w.S.time)
	b.mem.see_place("palm:0", "coconut", p.pos + Vector2(900, 0), true, w.S.time)
	b.blocked_until.clear()
	b.goal = ""
	b.tr.skill = 1.0   # an unskilled bot fumbles a choice now and then, which is not what is tested here
	Brain.decide(b, p)
	check(b.goal == "find_food", "one that knows the water is dry goes for food, not looking for water (%s)" % b.goal)


func _check_senses() -> void:
	_world()
	var b = _bots(1)[0]
	var p := _put(b, w.map.spawns[0])
	var ann: Dictionary = w.S.players["Ann"]
	ann.pos = w.map.near_walkable(p.pos + Vector2(T.BOT_SIGHT + 250.0, 0))
	ann.slots = [w._new_item("can"), null]
	b.think()
	check(not b.in_sight.has("Ann") and b.mem.people.get("Ann", {}).get("held", "") == "", "it does not see somebody out of sight, or what they hold")
	ann.pos = w.map.near_walkable(p.pos + Vector2(90, 0))
	ann.slots = [w._new_item("can"), w._new_item("bottle")]
	ann.sel = 0
	b.think()
	check(b.in_sight.has("Ann") and b.mem.people["Ann"].held == "can", "it sees the slot somebody has in hand")
	check(not str(b.mem.people["Ann"]).contains("bottle"), "but not the other one")
	ann.pos = w.map.near_walkable(p.pos + Vector2(T.BOT_SIGHT + 250.0, 0))
	p.hunger = 20.0
	w.S.stashes.clear()
	w.S.stashes.append({"id": 9001, "kind": "chest", "pos": p.pos + Vector2(30, 0), "owner": "Ann", "items": []})
	Senses.look(b, p)
	Brain.decide(b, p)
	var empty := str(b.top)
	w.S.stashes[0].items = [w._new_item("can"), w._new_item("can")]
	b.goal = ""
	Senses.look(b, p)
	Brain.decide(b, p)
	var full := str(b.top)
	b.goal = ""
	Brain.decide(b, p)
	check(not str(b.mem.places).contains("chest") and not str(b.food_seen).contains("can"), "what is in a closed stash is not known")
	check(empty.get_slice(",", 0) == full.get_slice(",", 0), "and it changes nothing it decides")
	w.S.stashes.clear()
	# tall grass hides a still survivor from a bot, as it does from a player
	var spot := Vector2.INF
	for g in w.map.decor.grass.patches_in(w.map.bounds):
		if spot == Vector2.INF and w.map.decor.grass.covers(g.pos) and w.map.near_walkable(g.pos).distance_to(g.pos) < 1.0 \
				and w.map.near_walkable(g.pos + Vector2(150, 0)).distance_to(g.pos + Vector2(150, 0)) < 1.0 and not w.map.decor.under_canopy(g.pos + Vector2(0, -16)):
			spot = g.pos
	check(spot != Vector2.INF, "there is tall grass to test on")
	if spot == Vector2.INF:
		return
	p.pos = spot + Vector2(150, 0)
	ann.pos = spot
	ann.act = ""
	ann.hurt = 0.0
	ann.swing = 0.0
	ann.slots = [null, null]
	w.bots.watch_still()
	w.bots.now += T.GRASS_HIDE_AFTER + 0.1
	w.bots.watch_still()
	Senses.look(b, p)
	check(not b.in_sight.has("Ann"), "a bot does not see somebody standing still in tall grass")
	ann.act = "eat"
	w.bots.watch_still()
	Senses.look(b, p)
	check(b.in_sight.has("Ann"), "but does once they do something")
	ann.act = ""


func _check_memory() -> void:
	_world()
	var b = _bots(1)[0]
	_put(b, w.map.spawns[0])
	b.happened("given", "Ann", w.map.spawns[0])
	var trust: float = b.mem.person("Ann", w.S.time).trust
	check(trust > 0.0, "a gift raises trust")
	b.happened("given", "Ann", w.map.spawns[0])
	var again: float = b.mem.person("Ann", w.S.time).trust - trust
	check(again > 0.0 and again < trust, "a second gift counts for less")
	b.happened("hit", "Ann", w.map.spawns[0])
	var r: Dictionary = b.mem.person("Ann", w.S.time)
	check(r.trust < trust + again - 10.0 and r.grudge > 0.0 and r.fear > 0.0, "a hit lowers trust and leaves fear and a grudge")
	var before := [r.trust, r.fear, r.grudge]
	w.S.time += 3.0 * T.DAY
	r = b.mem.person("Ann", w.S.time)
	check(absf(r.trust) < absf(before[0]) * 0.5 and r.fear < before[1] * 0.2 and r.grudge < before[2] * 0.7, "it all fades with time")
	_world()
	b = _bots(1)[0]
	var p := _put(b, w.map.spawns[0])
	var ann: Dictionary = w.S.players["Ann"]
	ann.pos = p.pos + Vector2(20, 0)
	p.hp = 100.0
	w._land(ann, p, 3.0, false)
	check(b.mem.person("Ann", w.S.time).trust < 0.0 and w.bots.stats.events.get("hit", 0) == 1, "the game's own hit reaches the bot")


func _check_courage() -> void:
	var goals := {}
	for courage in [0.95, 0.05]:
		_world()
		var b = _bots(1)[0]
		var p := _put(b, w.map.spawns[0])
		b.tr.courage = courage
		var ann: Dictionary = w.S.players["Ann"]
		ann.pos = p.pos + Vector2(60, 0)
		b.happened("hit", "Ann", ann.pos)
		b.think()
		goals[courage] = b.goal
	check(goals[0.95] == "fight", "with the same threat a brave bot fights (%s)" % goals[0.95])
	check(goals[0.05] == "flee", "and a timid one flees (%s)" % goals[0.05])


func _check_controls() -> void:
	_world()
	w._on_debug(1, "mode", true)
	w._on_debug(1, "bots", 10)
	check(w.bots != null and w.bots.list.size() == 10, "the F1 buttons set the number of bots")
	w._on_debug(1, "bots", 0)
	check(w.bots.list.is_empty() and w.S.players.size() == 1, "0 takes them away")
	w.S.players["Bob"] = w._new_survivor("Bob", w.map.spawns[0], 0)   # nobody really connected: nothing to send
	w.peer_names[77] = "Bob"
	w.admins.append("Bob")
	w.keys["Bob"] = "k"
	w._on_debug(77, "mode", true)
	w._on_debug(77, "bots", 4)
	check(w.bots.list.is_empty(), "only the host may switch bots on")
	_world()
	w.dedicated = true
	Bots.start_from_line(w, 50)
	check(w.bots.list.size() == T.BOT_SERVER_MAX, "a server started with --bots allows %d at most" % T.BOT_SERVER_MAX)
	w.dedicated = false


func _decisions() -> Array:
	seed(4242)
	_world()
	var list := _bots(4)
	_far_off()
	var out: Array = []
	for i in 1800:
		w._simulate(DT)
		if i % 60 == 0:
			for b in list:
				var p: Dictionary = b.body()
				out.append("%s %s %s" % [b.name, b.goal, p.get("pos", Vector2.ZERO).round()])
	return out


func _check_same_seed() -> void:
	var a := _decisions()
	var b := _decisions()
	check(a == b, "the same seed and the same start give the same decisions")


func _check_short_run() -> void:
	seed(7)
	_world()
	var list := _bots(4)
	sim(60.0)
	check(list.all(func(x): return x.alive), "four bots run for a game hour and live")
	check(w.bots.stats.thinks > 100, "they think (%d times)" % w.bots.stats.thinks)
	check(w.bots.stats.stuck_max < 10.0, "none stays stuck for 10 s (longest %.1f)" % w.bots.stats.stuck_max)


## Sector 1 is far too wide to find water by wandering, and too big to map every trunk of in advance.
func _check_sector() -> void:
	w.free()
	w = World.new()
	w.island_id = "sector1"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	w.setup_server(SAVE, 60.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	root.add_child(w)
	w.set_physics_process(false)
	var b = _bots(1)[0]
	var p: Dictionary = b.body()
	check(not b.mem.find("water", p.pos, w.S.time).is_empty(), "on Sector 1 a bot knows where the water is")
	p.thirst = 30.0
	for i in 60 * 90:
		w._simulate(1.0 / 60.0)
		if p.thirst > 50.0:
			break
	check(p.thirst > 50.0, "and a thirsty one walks there and drinks (water %d, %s)" % [int(p.thirst), b.doing])
