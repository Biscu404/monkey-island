extends RefCounted
## The computer survivors of one island (host only). They are ordinary survivors in S.players, marked `bot`, with
## negative peer ids (so they never take a connection, never get a message and never clash with a real player), and
## they act only through the server functions a player's keys reach: _on_cmd, _on_build, _on_chat, p.input and
## _set_aim. Everything a bot knows or feels is kept here, never in S, so it is not sent or saved.

const T = preload("res://scripts/tune.gd")
const Bot = preload("res://scripts/bots/bot.gd")
const Route = preload("res://scripts/bots/route.gd")
const Senses = preload("res://scripts/bots/senses.gd")
const BotPanel = preload("res://scripts/bots/panel.gd")

var w
var route                    # the walk grid, made with the first bot
var list: Array = []         # Bot, in the order they take turns
var by_name := {}
var names := {}              # every name a bot has used on this island: left out of the save
var now := 0.0               # seconds of simulation since the first bot
var budget_ms := T.BOT_BUDGET_MS   # tests raise it so that a run does not depend on how fast the PC is
var think_all_near := false  # speed runs: every bot thinks as often as if a player were close
var panel_bot := ""          # whose reasons are shown (host only)
var panel: Node2D
var seed_base := T.BOT_SEED # the stage runs change it, so each run has its own characters
var _next_id := 1
var _rr := 0
var _stones: Array = []       # every stone spot on the island, listed once: they never move
var _stones_made := false
var _places: Array = []
var _places_made := false
var _cut_seen := {}
var _cut_check := 0.0
var _walls_seen := {}
var _sense_timer := 0.0

# what the stage runs report
var stats := {"thinks": 0, "think_usec": 0, "steps": 0, "waits": 0, "wait_secs": 0.0, "wait_max": 0.0,
	"deaths": [], "events": {}, "goal_secs": {}, "stuck": 0, "stuck_max": 0.0, "stuck_log": [], "replans": 0, "errors": 0,
	"strange": []}


func _init(world) -> void:
	w = world


# =====================================================================
#  Starting them: from the F1 menu or the command line
# =====================================================================

## `--bots N`. An online server ignores bots unless it was started with this, and allows BOT_SERVER_MAX at most.
static func start_from_line(world, n: int) -> void:
	if world.island_id not in T.BOT_ISLANDS:
		print("[mi] bots only run on the small test island or Sector 1: ignored --bots")
		return
	if world.dedicated:
		n = mini(n, T.BOT_SERVER_MAX)
	_ensure(world)
	world.bots.set_count(n)


## The F1 menu: only the host of a test island, never an online server.
static func from_menu(world, p: Dictionary, peer: int, what: String, arg: Variant) -> void:
	if world.dedicated or peer != 1 or world.island_id not in T.BOT_ISLANDS:
		world._tell(p, "Bots can only be switched on by the host of the small test island or Sector 1.")
		return
	if what == "bot_panel":
		if world.bots != null:
			world.bots.next_panel()
	elif arg is int and arg in T.BOT_CHOICES:
		_ensure(world)
		world.bots.set_count(arg)
		world._tell(p, "Bots: %d." % arg)


static func _ensure(world) -> void:
	if world.bots == null:
		world.bots = load("res://scripts/bots/bots.gd").new(world)


func set_count(n: int) -> void:
	while list.size() > n:
		remove(list.back().name)
	while list.size() < n:
		add()


func add() -> RefCounted:
	if route == null:
		route = Route.new(w.map)
		_walls_seen = w.map.walls.duplicate()
		_cut_seen = w.S.get("cut", {}).duplicate()
	var nm := _new_name()
	var b := Bot.new(self, nm, -_next_id, seed_base + _next_id * 7919)
	_next_id += 1
	list.append(b)
	by_name[nm] = b
	names[nm] = true
	join(b)
	return b


func _new_name() -> String:
	var k := 0
	while true:
		var base: String = T.BOT_NAMES[k % T.BOT_NAMES.size()]
		var nm: String = base if k < T.BOT_NAMES.size() else "%s%d" % [base, k / T.BOT_NAMES.size() + 1]
		if not by_name.has(nm) and not w.S.players.has(nm) and w.keys.get(nm, "") == "":
			return nm
		k += 1
	return ""


## Puts the bot's body on the island, as a player joining would.
func join(b) -> void:
	w.respawn_at.erase(b.name)   # the wait is counted here, in game steps
	var nm: String = w._join_player(b.peer, b.name)
	var p: Dictionary = w.S.players[nm]
	p["bot"] = true
	b.wake(now)


func remove(nm: String) -> void:
	var b = by_name.get(nm)
	if b == null:
		return
	list.erase(b)
	by_name.erase(nm)
	for bl in w.S.builds.duplicate():   # a half-made coconut: what went in drops, the blueprint goes
		if bl.owner == nm and not bl.done:
			w._call_off(bl)
	w.S.players.erase(nm)
	w.peer_names.erase(b.peer)
	w.points.erase(nm)
	w.points_sent.erase(b.peer)
	w.keys.erase(nm)
	w.respawn_at.erase(nm)
	w.S.legacy.erase(nm)
	w.bubbles.erase(nm)
	if panel_bot == nm:
		panel_bot = ""


func drop_all() -> void:
	for b in list.duplicate():
		remove(b.name)


## world._die: the body is gone. The same number washes up again after the normal wait, remembering nothing.
func died(nm: String, cause: String) -> void:
	var b = by_name.get(nm)
	if b == null:
		return
	stats.deaths.append({"name": nm, "cause": cause, "at": now})
	b.dead_for = 0.0
	b.alive = false


## Takes the bots out of a copy of the save: none remain after loading.
func leave_out_of(out: Dictionary) -> void:
	for key in ["players", "legacy"]:
		var d: Dictionary = out[key].duplicate()
		for nm in names:
			d.erase(nm)
		out[key] = d
	for key in ["keys", "points"]:
		var d: Dictionary = out[key].duplicate()
		for nm in names:
			d.erase(nm)
		out[key] = d
	out["builds"] = out.builds.filter(func(x): return not names.has(x.owner))
	out["corpses"] = out.corpses.filter(func(c): return not c.get("bot", false))


## A wide island: things are far apart and bots know where its water and food places are, as a map shows them.
func wide() -> bool:
	return not w.map.sector.is_empty()


## The water and food places of a wide island, told to a bot as it washes up. The lake counts as one place.
func known_places() -> Array:
	if not _places_made:
		_places_made = true
		for spawn in w.map.spawns:   # the palms by the start points that have coconuts
			var near: Array = w.map.decor.palms_near(spawn, 1200.0).filter(func(t): return w.map.decor.coconut_cap([t.pos, "palm", t.look]) > 0)
			near.sort_custom(func(a, b): return spawn.distance_squared_to(a.pos) < spawn.distance_squared_to(b.pos))
			for t in near.slice(0, 4):
				_places.append({"key": "palm:%d,%d" % [t.key.x, t.key.y], "kind": "coconut", "pos": t.pos + Vector2(0, 20)})
		for spawn in w.map.spawns:   # and the nearest berry bushes to each
			var bushes: Array = w.map.decor.bushes_near(spawn, 1500.0)
			bushes.sort_custom(func(a, b): return spawn.distance_squared_to(a.pos) < spawn.distance_squared_to(b.pos))
			for t in bushes.slice(0, 4):
				_places.append({"key": "berries:%d,%d" % [t.key.x, t.key.y], "kind": "berries", "pos": t.pos})
		var kinds := {"water": "water", "wreck": "wreck"}
		for th in w.map.usable:
			if th.use in kinds and w.map.inside(th.stand):
				_places.append({"key": "%s:%d" % [th.use, th.id], "kind": kinds[th.use], "pos": th.stand})
		if w.map.lake_key != "":
			var from: Vector2 = w.map.spawns[0]
			var edge: Vector2 = w.map.lake_edge(from)
			_places.append({"key": "water:-1", "kind": "water", "pos": edge + (from - edge).normalized() * (T.LAKE_REACH * 0.5)})
	return _places


## The stone spots within `radius`. Listing them once costs far less than asking the island on every look,
## except on a wide island, where the list would take far too long to make.
func stone_spots(pos: Vector2, radius: float) -> Array:
	if wide():
		var near: Array = []
		for m in w.map.decor.mats_in(Rect2(pos - Vector2(radius, radius), Vector2(radius, radius) * 2.0)):
			if m[1] == "stone" and pos.distance_to(m[0]) <= radius:
				near.append({"pos": m[0], "key": Vector2i(m[0]), "rank": m[2]})
		return near
	if not _stones_made:
		_stones_made = true
		for m in w.map.decor.mats_in(w.map.bounds):
			if m[1] == "stone":
				_stones.append({"pos": m[0], "key": Vector2i(m[0]), "rank": m[2]})
	return _stones.filter(func(s): return pos.distance_to(s.pos) <= radius)


# =====================================================================
#  Tall grass: it hides from a bot what it hides from a player
# =====================================================================

var _still := {}   # name -> [where, since when]; a screen keeps its own copy of this to draw by (tall_grass.gd)


## Note who has been standing still. Acting, hitting, being hurt or carrying a lit torch gives you away.
func watch_still() -> void:
	for q in w.S.players.values():
		var busy: bool = q.swing > 0.0 or q.hurt > 0.0 or q.act != "" or q.slots.any(func(it): return it != null and it.type == "torch_lit")
		var was: Array = _still.get(q.name, [q.pos, now])
		if busy or was[0].distance_squared_to(q.pos) > 0.04:
			was = [q.pos, now]
		_still[q.name] = was


func hidden_in_grass(q: Dictionary) -> bool:
	return _still.has(q.name) and now - _still[q.name][1] >= T.GRASS_HIDE_AFTER and w.map.decor.grass.covers(q.pos)


# =====================================================================
#  Every step
# =====================================================================

func step(dt: float) -> void:
	now += dt
	stats.steps += 1
	if list.is_empty():
		return
	_watch_ground(dt)
	watch_still()
	for b in list:
		if not b.alive:
			b.dead_for += dt
			if b.dead_for >= T.RESPAWN_COOLDOWN:
				join(b)
	_think_turns()
	for b in list:
		if b.alive:
			b.act(dt)


## Bots take turns: at most `budget_ms` of thinking per step, the rest wait for the next one.
func _think_turns() -> void:
	var n := list.size()
	var used := 0
	var budget := int(budget_ms * 1000.0)
	var last := -1
	for k in n:
		var i := (_rr + k) % n
		var b = list[i]
		if not b.alive or now < b.next_think:
			continue
		if used >= budget:
			if b.waiting_since < 0.0:
				b.waiting_since = now
				stats.waits += 1
			continue
		if b.waiting_since >= 0.0:
			var waited: float = now - b.waiting_since
			stats.wait_secs += waited
			stats.wait_max = maxf(stats.wait_max, waited)
			b.waiting_since = -1.0
		var t0 := Time.get_ticks_usec()
		b.think()
		var took := int(Time.get_ticks_usec() - t0)
		used += took
		stats.thinks += 1
		stats.think_usec += took
		b.next_think = now + 1.0 / b.think_rate
		last = i
	if last >= 0:
		_rr = (last + 1) % n


## A player within BOT_NEAR: think more often.
func rate_for(pos: Vector2) -> float:
	if think_all_near:
		return T.BOT_THINK_NEAR
	for p in w.S.players.values():
		if not p.get("bot", false) and not p.asleep and p.pos.distance_to(pos) <= T.BOT_NEAR:
			return T.BOT_THINK_NEAR
	return T.BOT_THINK_FAR


# =====================================================================
#  What changes the ground, and what happens to them
# =====================================================================

func walls_changed() -> void:
	if route == null:
		return
	for c in _walls_seen:
		if not w.map.walls.has(c):
			route.changed((Vector2(c) + Vector2(0.5, 0.5)) * T.WALL_SIZE)
	for c in w.map.walls:
		if not _walls_seen.has(c):
			route.changed((Vector2(c) + Vector2(0.5, 0.5)) * T.WALL_SIZE)
	_walls_seen = w.map.walls.duplicate()


func terrain_changed(pos: Vector2) -> void:
	if route != null:
		route.changed(pos)


## Small trees cut or grown back since last looked.
func _watch_ground(dt: float) -> void:
	_cut_check -= dt
	if _cut_check > 0.0:
		return
	_cut_check = 1.0
	var cut: Dictionary = w.S.get("cut", {})
	if cut.size() == _cut_seen.size() and cut.keys().all(func(k): return _cut_seen.has(k)):
		return
	for k in _cut_seen:
		if not cut.has(k):
			route.changed(Vector2(k))
	for k in cut:
		if not _cut_seen.has(k):
			route.changed(Vector2(k))
	_cut_seen = cut.duplicate()


## hit, downed, robbed, given, revived: what `by` did to `to`. Only the one it happened to remembers it.
func event(what: String, by: String, to: String) -> void:
	stats.events[what] = stats.events.get(what, 0) + 1
	var b = by_name.get(to)
	if b == null or not b.alive:
		return
	var from: Dictionary = w.S.players.get(by, {})
	b.happened(what, by, from.get("pos", w.S.players[to].pos))


## A sound, heard as far as the game already carries it.
func noise(kind: String, pos: Vector2) -> void:
	var reach := 0.0
	match kind:
		"chop": reach = T.CHOP_NOISE_RANGE
		"crack": reach = T.BREAK_NOISE_RANGE
		"rattle": reach = T.ALARMS.shell.range
		"clank": reach = T.ALARMS.can.range
		"hit", "heavy", "back", "down", "guardbreak", "parry", "block": reach = T.CHAT_RANGE
		_:
			return
	for b in list:
		if b.alive and w.S.players[b.name].pos.distance_to(pos) <= reach:
			b.heard(kind, pos)


# =====================================================================
#  The reason panel (host)
# =====================================================================

## Off, then each living bot in turn, then off again.
func next_panel() -> void:
	var living: Array = list.filter(func(b): return b.alive).map(func(b): return b.name)
	var i := living.find(panel_bot)
	panel_bot = "" if living.is_empty() or i == living.size() - 1 else living[i + 1]
	if panel == null and not w.dedicated and w.is_inside_tree():
		panel = BotPanel.new()
		panel.bots = self
		w.add_child(panel)
