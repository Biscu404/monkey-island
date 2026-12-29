extends RefCounted
## One computer survivor: who it is (traits from a seed), what it remembers, what it is doing, and the hands and
## feet that do it. It acts only through the server functions a player's keys reach.

const T = preload("res://scripts/tune.gd")
const Traps = preload("res://scripts/traps.gd")
const Memory = preload("res://scripts/bots/memory.gd")
const Senses = preload("res://scripts/bots/senses.gd")
const Brain = preload("res://scripts/bots/brain.gd")
const Craft = preload("res://scripts/craft.gd")

const LINES := {
	"angry": ["Back off!", "You will regret that.", "Not again."],
	"afraid": ["Stay back.", "Leave me alone!", "Please, no."],
	"grateful": ["Thanks.", "That was kind.", "Thank you!"],
	"hungry": ["I'm so hungry.", "Anything to eat?"],
	"thirsty": ["I need water."],
	"helping": ["Hold on.", "I've got you."],
}

var mgr            # bots.gd
var w
var name: String
var peer: int
var tr: Dictionary          # greed, courage, kindness, grudge, curiosity, skill
var rng := RandomNumberGenerator.new()
var mem: Memory

var alive := true
var dead_for := 0.0
var think_rate := T.BOT_THINK_FAR
var next_think := 0.0
var waiting_since := -1.0

var goal := ""
var target := {}            # what the goal is aimed at
var why := ""
var top: Array = []         # [[goal, score] x3]
var doing := ""             # the current step, for the reason panel
var in_sight := {}          # names seen at the last look
var food_seen: Array = []
var stones_seen: Array = []
var blocked_until := {}     # goal or place -> mgr.now until which it is left alone

var path := PackedVector2Array()
var path_i := 0
var path_to := Vector2.INF
var _progress_at := Vector2.INF   # where it was when it last got somewhere
var _progress_t := 0.0
var _stuck_for := 0.0
var _replanned := false
var _goal_t := 0.0
var _laid := -1   # the ground id of the coconut I put down to crack
var _laid_at := Vector2.ZERO

var hit_by := ""
var hit_at := -INF
var mood := "calm"
var last_say := -INF
var _gift_at := -INF
var _react_at := 0.0        # nothing done about a new danger before this
var _guard_until := 0.0
var _seen_swing := false
var _aim_off := 0.0
var _explore_to := Vector2.INF
var _flee_to := Vector2.INF
var _flee_at := -INF


func _init(manager, nm: String, peer_: int, seed_: int) -> void:
	mgr = manager
	w = manager.w
	name = nm
	peer = peer_
	tr = Brain.traits(seed_)
	rng.seed = seed_ ^ 0x5eed
	mem = Memory.new()


## Washed up (again): a new survivor with no memories.
func wake(now: float) -> void:
	alive = true
	dead_for = 0.0
	mem = Memory.new()
	mem.grudge_holding = tr.grudge
	if mgr.wide():
		for k in mgr.known_places():
			mem.see_place(k.key, k.kind, k.pos, true, w.S.time)
	goal = ""
	target = {}
	in_sight.clear()
	blocked_until.clear()
	_clear_path()
	hit_by = ""
	hit_at = -INF
	mood = "calm"
	next_think = now + rng.randf() * 0.5
	waiting_since = -1.0   # the time spent dead is not time spent waiting to think


func body() -> Dictionary:
	return w.S.players.get(name, {})


func is_blocked(key: String) -> bool:
	return blocked_until.get(key, 0.0) > mgr.now


func leave_alone(key: String, secs := T.BOT_GIVE_UP) -> void:
	blocked_until[key] = mgr.now + secs


# =====================================================================
#  Thinking
# =====================================================================

func think() -> void:
	var p := body()
	if p.is_empty() or p.down or Traps.tied(p):
		return
	think_rate = mgr.rate_for(p.pos)
	Senses.look(self, p)
	Brain.decide(self, p)
	_mood(p)


func set_goal(g: String, t: Dictionary, reason: String, ranked: Array) -> void:
	var changed: bool = g != goal or t.get("name", t.get("key", "")) != target.get("name", target.get("key", ""))
	goal = g
	target = t
	why = reason
	top = ranked
	if changed:
		_clear_path()
		_goal_t = 0.0
		_explore_to = Vector2.INF
		_flee_to = Vector2.INF


func _mood(p: Dictionary) -> void:
	var m := "calm"
	if goal == "flee":
		m = "afraid"
	elif goal == "fight":
		m = "angry"
	elif goal == "help":
		m = "helping"
	elif mgr.now - _gift_at < 8.0:
		m = "grateful"
	elif p.thirst < 20.0:
		m = "thirsty"
	elif p.hunger < 20.0:
		m = "hungry"
	if m == mood:
		return
	mood = m
	if LINES.has(m) and mgr.now - last_say >= T.BOT_SPEECH_GAP:
		last_say = mgr.now
		var lines: Array = LINES[m]
		w._on_chat(peer, lines[rng.randi_range(0, lines.size() - 1)])


## Something done to this bot.
func happened(what: String, by: String, from: Vector2) -> void:
	var now: float = w.S.time
	mem.remember(what, by, now, tr.courage)
	var r: Dictionary = mem.person(by, now)
	r.pos = from
	r.seen = now
	if what in ["hit", "downed"]:
		hit_by = by
		hit_at = mgr.now
		mem.see_place("danger:%s" % by, "danger", from, true, now)
		_react_after()
	elif what in ["given", "revived"]:
		_gift_at = mgr.now


## A sound: it cannot tell who, only where.
func heard(kind: String, pos: Vector2) -> void:
	if kind in ["hit", "heavy", "back", "down", "guardbreak", "parry", "block"]:
		mem.see_place("danger:%d:%d" % [int(pos.x / 100.0), int(pos.y / 100.0)], "danger", pos, true, w.S.time)


## Danger interrupts at once, after the time it takes to react.
func _react_after() -> void:
	var secs: float = lerpf(T.BOT_REACT.x, T.BOT_REACT.y, tr.skill)
	if _react_at < mgr.now:
		_react_at = mgr.now + secs
	next_think = minf(next_think, _react_at)


# =====================================================================
#  Doing: every step
# =====================================================================

func act(dt: float) -> void:
	var p := body()
	if p.is_empty():
		return
	mgr.stats.goal_secs[goal] = mgr.stats.goal_secs.get(goal, 0.0) + dt
	_goal_t += dt
	p.input = Vector2.ZERO
	if p.down or Traps.tied(p):
		doing = "down" if p.down else "tied up"
		_stuck_for = 0.0
		return
	if p.act != "":   # busy: stand and finish it
		doing = p.act_label.to_lower()
		_stuck_for = 0.0
		return
	match goal:
		"drink": _do_drink(p)
		"eat": _do_eat(p)
		"crack": _do_crack(p)
		"find_food": _do_find_food(p)
		"explore": _do_explore(p)
		"flee": _do_flee(p)
		"fight": _do_fight(p, false)
		"take_food": _do_fight(p, true)
		"help": _do_help(p)
		_:
			doing = "resting"
	if p.input == Vector2.ZERO:
		_stuck_for = 0.0
	else:
		_check_progress(p, dt)


# --- slots --------------------------------------------------------------------

## The slot holding "food" (eatable now), "drink", "coconut", "stone" or "junk" (droppable), or -1.
func slot_with(p: Dictionary, kind: String) -> int:
	for i in p.slots.size():
		var it = p.slots[i]
		if it == null:
			continue
		var d: Dictionary = T.ITEMS[it.type]
		var ok := false
		match kind:
			"food": ok = w._usable(it) and d.food > 0.0
			"drink": ok = w._usable(it) and d.water > 0.0 and w._is_drink(it)
			"coconut": ok = it.type == "coconut"
			"stone": ok = it.type == "stone"
			"junk": ok = not (w._usable(it) or it.type == "coconut" or it.type == "stone")
		if ok:
			return i
	return -1


## The number key: select, then again to eat or drink it.
func _use_slot(p: Dictionary, i: int) -> void:
	if p.cs == "":
		w._on_cmd(peer, "slot", i)


## The slot least worth holding: junk, else a second coconut or stone (one of each is enough), or -1.
func _spare_slot(p: Dictionary) -> int:
	var i := slot_with(p, "junk")
	if i >= 0:
		return i
	for kind in ["coconut", "stone"]:
		var first := slot_with(p, kind)
		for j in range(first + 1, p.slots.size()):
			if first >= 0 and p.slots[j] != null and p.slots[j].type == kind:
				return j
	return -1


## Makes a free slot, dropping what is least use. False if nothing can be spared.
func _make_room(p: Dictionary, keep_stone: bool) -> bool:
	if w._free_slot(p) >= 0:
		return true
	var i := _spare_slot(p)
	if i < 0 and not keep_stone:
		i = slot_with(p, "stone")
	if i < 0:
		return false
	if p.sel != i:
		w._on_cmd(peer, "slot", i)
	else:
		w._on_cmd(peer, "drop", 0)
	return false


# --- walking ------------------------------------------------------------------

func _clear_path() -> void:
	path = PackedVector2Array()
	path_i = 0
	path_to = Vector2.INF
	_progress_at = Vector2.INF
	_progress_t = 0.0
	_replanned = false


## Walks towards `to`. True once within `near`. A place with no way to it is given up on.
func _go(p: Dictionary, to: Vector2, near: float, key := "") -> bool:
	if p.pos.distance_to(to) <= near:
		_clear_path()
		return true
	if path_to.distance_to(to) > 24.0 or path_i >= path.size():
		path = mgr.route.path(p.pos, to)
		path_i = 0
		path_to = to
		if path.is_empty():
			_give_up(key, "no way there")
			return false
	while path_i < path.size() - 1 and p.pos.distance_to(path[path_i]) < 14.0:
		path_i += 1
	var next: Vector2 = path[path_i]
	if p.pos.distance_to(next) < 6.0:
		_clear_path()
		return p.pos.distance_to(to) <= near + 16.0
	p.input = (next - p.pos).normalized()
	_face(p, p.input)
	return false


func _face(p: Dictionary, dir: Vector2) -> void:
	if dir != Vector2.ZERO:
		w._set_aim(p, dir)


## Not getting anywhere for BOT_STUCK_SECS: plan again once, then leave this goal for a while.
func _check_progress(p: Dictionary, dt: float) -> void:
	if _progress_at == Vector2.INF or p.pos.distance_to(_progress_at) >= T.BOT_STUCK_MOVE:
		_progress_at = p.pos
		_progress_t = 0.0
		_stuck_for = 0.0
		return
	_progress_t += dt
	_stuck_for += dt
	mgr.stats.stuck_max = maxf(mgr.stats.stuck_max, _stuck_for)
	if _progress_t < T.BOT_STUCK_SECS:
		return
	if not _replanned:
		_replanned = true
		mgr.stats.replans += 1
		mgr.route.changed(p.pos)   # something may be in the way that the grid does not know
		path_to = Vector2.INF
		_progress_t = 0.0
	else:
		mgr.stats.stuck += 1
		_log("stuck", "at %s while: %s" % [p.pos.round(), why])
		_give_up(target.get("key", ""), "stuck")


func _give_up(key: String, _because: String) -> void:
	if key != "":
		leave_alone(key)
	else:
		leave_alone(goal, 5.0)
	_clear_path()
	_explore_to = Vector2.INF
	_flee_to = Vector2.INF
	next_think = mgr.now
	goal = ""


func _log(what: String, text: String) -> void:
	if mgr.stats.strange.size() < 200:
		mgr.stats.strange.append({"t": mgr.now, "name": name, "what": what, "text": text})


# --- the goals ----------------------------------------------------------------

## Stands at a usable thing and presses E on it. If E would do something else there, it is left for a while.
func _press_at(p: Dictionary, kind: String, key: String) -> void:
	var t: Dictionary = w.find_target(p.pos, p.name)
	if t.get("kind", "") != kind:
		if t.get("kind", "") in ["ground", "spot"] and w._free_slot(p) >= 0:
			w._on_cmd(peer, "interact", 0)   # something in the way: pick it up
		else:
			_give_up(key, "something else is in the way")
		return
	w._on_cmd(peer, "interact", 0)
	if p.act == "":
		_give_up(key, "it did nothing")


func _do_drink(p: Dictionary) -> void:
	var i := slot_with(p, "drink")
	if i >= 0:
		doing = "drinking from its slot"
		_use_slot(p, i)
		return
	if not target.has("pos"):
		return
	doing = "walking to water"
	if _go(p, target.pos, 16.0, target.key):
		if w.stock_left(w.water_key(int(target.key.get_slice(":", 1)))) <= 0:   # -1 is the lake shore
			mem.see_place(target.key, "water", target.pos, false, w.S.time)
			_give_up(target.key, "dry")
			return
		doing = "drinking"
		_press_at(p, "water", target.key)


func _do_eat(p: Dictionary) -> void:
	var i := slot_with(p, "food")
	if i >= 0:
		doing = "eating"
		_use_slot(p, i)


func _do_find_food(p: Dictionary) -> void:
	if not target.has("pos"):
		return
	var kind: String = target.kind
	if not _make_room(p, true):
		doing = "making room"
		if w._free_slot(p) < 0 and _spare_slot(p) < 0:
			_give_up("find_food", "no room")
		return
	doing = "walking to " + {"item": "food on the ground", "coconut": "a palm", "berries": "berries", "wreck": "the wreck"}[kind]
	if kind == "item":
		if _go(p, target.pos, T.INTERACT_RANGE - 20.0, target.key):
			var there: bool = w.plants.get(target.point.id, {}).get("stage", 0) == 3 if target.point.kind == "plant" else not w._find_by_id(w.S.ground, target.point.id).is_empty()
			if not there:
				_give_up(target.key, "gone")
				return
			w._on_cmd(peer, "interact", target.point)
			if p.act == "":
				_give_up(target.key, "could not pick it up")
		return
	if _go(p, target.pos, 16.0, target.key):
		var use := {"coconut": "palm", "berries": "berries", "wreck": "wreck"}
		var empty := false
		if kind == "wreck":
			empty = w._wreck_left() <= 0
		else:
			var at: PackedStringArray = target.key.get_slice(":", 1).split(",")
			var foot := Vector2i(int(at[0]), int(at[1]))
			empty = (w.coconuts(foot) if kind == "coconut" else w.berries_on(foot)) <= 0
		if empty:
			mem.see_place(target.key, kind, target.pos, false, w.S.time)
			_give_up(target.key, "bare")
			return
		_press_at(p, use[kind], target.key)


## The coconut I put down to crack, or {}.
func _laid_coconut() -> Dictionary:
	for g in w.S.ground:
		if g.id == _laid and g.item.type == "coconut":
			return g
	return {}


## A half of the coconut I cracked that still lies where it broke, or {}.
func _cracked_half() -> Dictionary:
	if _laid < 0:
		return {}
	for g in w.S.ground:
		if g.item.type == "half_coconut" and g.pos.distance_to(_laid_at) <= 40.0:
			return g
	return {}


## Is my coconut, or what I cracked out of it, still on the ground?
func coconut_down() -> bool:
	return not _laid_coconut().is_empty() or not _cracked_half().is_empty()


func _do_crack(p: Dictionary) -> void:
	var laid := _laid_coconut()
	var coconut := slot_with(p, "coconut")
	var stone := slot_with(p, "stone")
	var half := _cracked_half()
	if laid.is_empty() and not half.is_empty():   # cracked: take up both halves before going anywhere else
		doing = "picking up the halves"
		if p.cs != "":   # still finishing the swing
			return
		if _make_room(p, false) and _go(p, half.pos, T.INTERACT_RANGE - 20.0, "crack"):
			w._on_cmd(peer, "interact", {"kind": "ground", "id": half.id})
			if p.act == "":
				_laid = -1
		return
	if stone < 0:
		if stones_seen.is_empty():
			var known: Array = mem.find("stone", p.pos, w.S.time).filter(func(m): return not is_blocked(m.key))
			if known.is_empty():
				_give_up("crack", "no stone")
				return
			doing = "walking to where a stone was"
			if _go(p, known[0].pos, 40.0, known[0].key):
				mem.places.erase(known[0].key)
			return
		var near: Dictionary = stones_seen[0]
		for st in stones_seen:
			if p.pos.distance_to(st.pos) < p.pos.distance_to(near.pos):
				near = st
		if w._free_slot(p) < 0:
			var junk := _spare_slot(p)
			if junk < 0:
				junk = slot_with(p, "food")
			if junk >= 0:
				doing = "making room for a stone"
				if p.sel != junk:
					w._on_cmd(peer, "slot", junk)
				else:
					w._on_cmd(peer, "drop", 0)
			else:
				_give_up("crack", "no room")
			return
		doing = "fetching a stone"
		var key := "stone:%d:%d" % [int(near.pos.x), int(near.pos.y)]
		if _go(p, near.pos, T.INTERACT_RANGE - 20.0, key):
			w._on_cmd(peer, "interact", near.point)
			if p.act == "":
				leave_alone(key)
				stones_seen.erase(near)
		return
	if laid.is_empty():
		if coconut < 0:
			if _laid < 0:   # after a crack there is simply nothing left to do here
				_give_up("crack", "the coconut is gone")
		elif p.sel != coconut:
			w._on_cmd(peer, "slot", coconut)
		else:
			doing = "putting the coconut down"
			var next: int = w.S.next_id
			w._on_cmd(peer, "drop", 0)
			_laid = next
			_laid_at = p.pos
		return
	if p.sel != stone:
		w._on_cmd(peer, "slot", stone)
		return
	doing = "cracking the coconut"
	if _go(p, laid.pos, T.AT_FEET, "crack") and p.cs == "":
		var near: float = w._weapon(p).reach + 16.0
		if w.S.players.values().any(func(q): return q.name != name and p.pos.distance_to(q.pos) <= near):
			doing = "waiting for room to swing"   # never hit somebody over a coconut
			return
		_face(p, (laid.pos - p.pos).normalized())
		w._on_cmd(peer, "strike_down", 0)
		w._on_cmd(peer, "strike_up", 0)


func _do_explore(p: Dictionary) -> void:
	if _explore_to == Vector2.INF:
		for n in 8:
			var at: Vector2 = p.pos + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(300.0, 900.0)
			if w.map.walkable(at) and mgr.route.reachable(p.pos, at):
				_explore_to = at
				break
		if _explore_to == Vector2.INF:
			return
	if goal == "explore":
		doing = "looking around"
	if _go(p, _explore_to, 30.0):
		_explore_to = Vector2.INF


func _do_flee(p: Dictionary) -> void:
	var r: Dictionary = mem.person(target.get("name", ""), w.S.time)
	var from: Vector2 = r.pos
	if mgr.now < _react_at:
		doing = "startled"
		return
	if _flee_to == Vector2.INF or mgr.now - _flee_at > 1.5 or p.pos.distance_to(_flee_to) < 30.0:
		var best := Vector2.INF
		var bd: float = p.pos.distance_to(from)
		var away: float = (p.pos - from).angle()
		for k in 8:
			var at: Vector2 = p.pos + Vector2.from_angle(away + TAU * k / 8.0) * 420.0
			if at.distance_to(from) > bd and w.map.walkable(at) and mgr.route.reachable(p.pos, at):
				bd = at.distance_to(from)
				best = at
		_flee_to = best
		_flee_at = mgr.now
	doing = "running from %s" % target.get("name", "")
	if _flee_to != Vector2.INF:
		_go(p, _flee_to, 24.0)
	else:
		_face(p, (from - p.pos).normalized())
		doing = "cornered"


## Fight somebody: to drive them off, or (`rob`) to take what they hold once they are down.
func _do_fight(p: Dictionary, rob: bool) -> void:
	var nm: String = target.get("name", "")
	var q: Dictionary = w.S.players.get(nm, {})
	if q.is_empty() or (not in_sight.has(nm) and w.S.time - mem.person(nm, w.S.time).seen > 180.0):
		_give_up(goal, "lost them")
		return
	var at: Vector2 = q.pos if in_sight.has(nm) else mem.person(nm, w.S.time).pos
	var d: float = p.pos.distance_to(at)
	if q.down or Traps.tied(q):
		if not rob:
			_give_up("fight", "they are down")
			return
		if not _make_room(p, false):
			return
		doing = "robbing %s" % nm
		if _go(p, at, T.INTERACT_RANGE - 25.0, "take_food"):
			var t: Dictionary = w.find_target(p.pos, p.name)
			if t.get("kind", "") != "downed":
				_give_up("take_food", "something else is in the way")
				return
			w._on_cmd(peer, "interact", 0)
			if p.act == "":
				_give_up("take_food", "nothing to take")
			else:
				_log("robbery", "took from %s: %s" % [nm, why])
				leave_alone("take_food", 60.0)
		return
	if mgr.now < _react_at:
		doing = "startled"
		return
	_reflex(p, q, d)
	if p.cs == "guard":
		_face(p, (at - p.pos).normalized())
		return
	var reach: float = w._weapon(p).reach
	doing = "closing on %s" % nm
	if d > reach * 0.85:
		_go(p, at, reach * 0.8, goal)
		return
	_face(p, (at - p.pos).normalized().rotated(_aim_off))
	doing = "fighting %s" % nm
	if p.cs == "wind":
		if not p.heavy and not (q.cs == "guard"):
			p.want_strike = false
	elif p.cs == "" and p.stam >= T.STRIKE_COST + 10.0 and rng.randf() < 0.03 + 0.08 * tr.skill:
		_aim_off = rng.randf_range(-T.BOT_AIM_ERROR, T.BOT_AIM_ERROR) * (1.0 - tr.skill)
		_face(p, (at - p.pos).normalized().rotated(_aim_off))
		w._on_cmd(peer, "strike_down", 0)
		if not (q.cs == "guard"):   # a tap. Against a shield it holds, for a heavy
			w._on_cmd(peer, "strike_up", 0)


## Guard or step when the other one winds up, after the time it takes to notice.
func _reflex(p: Dictionary, q: Dictionary, d: float) -> void:
	if p.cs == "guard" and mgr.now >= _guard_until:
		w._on_cmd(peer, "guard_up", 0)
	if q.cs != "wind" or d > w._weapon(q).reach + 20.0:
		_seen_swing = false
		return
	if _seen_swing:
		return
	if q.cs_t < lerpf(T.BOT_REACT.x, T.BOT_REACT.y, tr.skill) * 0.5:
		return
	_seen_swing = true
	if rng.randf() > 0.25 + 0.6 * tr.skill:
		return
	if q.heavy and p.stam >= T.STEP_COST:
		w._on_cmd(peer, "step", 0)
	elif not q.heavy and p.cs == "" and p.guard_cd <= 0.0:
		w._on_cmd(peer, "guard_down", 0)
		_guard_until = mgr.now + 0.6


func _do_help(p: Dictionary) -> void:
	var nm: String = target.get("name", "")
	var q: Dictionary = w.S.players.get(nm, {})
	if q.is_empty() or not q.down:
		_give_up("help", "no need")
		return
	doing = "going to help %s" % nm
	if _go(p, q.pos, T.INTERACT_RANGE - 25.0, "help"):
		var near: Dictionary = w.downed_near(p)
		if near.get("name", "") != nm:
			_give_up("help", "somebody else is in the way")
			return
		if w.has_method("starving") and w.call("starving", q):   # where the starving are knocked down, they need food or water in our hand
			var give := slot_with(p, "food")
			if give < 0:
				give = slot_with(p, "drink")
			if give < 0:
				_give_up("help", "nothing to give them")
				return
			if p.sel != give:
				w._on_cmd(peer, "slot", give)
				return
		w._on_cmd(peer, "revive", 0)
		if p.act == "":
			_give_up("help", "could not")
