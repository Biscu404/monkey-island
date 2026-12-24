extends RefCounted
## Tying up and rattle alarms. The host decides; clients use the same checks for their hints.

const T = preload("res://scripts/tune.gd")

const LABELS := {"reset": "Setting the alarm", "muffle": "Stuffing it with moss"}


# --- tying up ---------------------------------------------------------------------

static func tied(p: Dictionary) -> bool:
	return float(p.get("tied", 0.0)) > 0.0


## Rope on a knocked-down survivor. They stop bleeding, and are up again when the knots give.
static func tie(w, p: Dictionary, q: Dictionary, slot: int) -> void:
	if not q.down:
		w._tell(p, "Only someone knocked down can be tied up.")
		return
	if float(q.get("tie_wait", 0.0)) > 0.0:
		w._tell(p, "%s was tied a moment ago and won't let you again." % q.name)
		return
	if p.slots[slot] == null or p.slots[slot].type != "rope":
		w._tell(p, "Keep the rope selected.")
		return
	p.slots[slot] = null
	w._emptied(p, slot)
	q.down = false
	q["tied"] = T.TIE_SECS
	q.hp = T.REVIVE_HP
	q.stam = T.STAM_MAX * T.REVIVE_STAM_FRAC
	_still(q)
	w._tell(q, "%s tied you up. The knots give in %d s, or someone can cut you loose. You can still talk." % [p.name, int(T.TIE_SECS)])
	w._tell(p, "You tied %s up." % q.name)
	print("[mi] tie %s by %s" % [q.name, p.name])


static func release(w, q: Dictionary, by := "") -> void:
	q["tied"] = 0.0
	q["tie_wait"] = T.TIE_AGAIN
	w._tell(q, "%s cut you loose." % by if by != "" else "You worked the knots open.")


static func tick(w, p: Dictionary, dt: float) -> void:
	p["tie_wait"] = maxf(0.0, float(p.get("tie_wait", 0.0)) - dt)
	if tied(p):
		p.tied = float(p.tied) - dt
		if p.tied <= 0.0:
			release(w, p)


static func _still(q: Dictionary) -> void:
	q.cs = ""
	q.act = ""
	q.want_strike = false
	q.want_guard = false
	q.buf = ""
	q.input = Vector2.ZERO


# --- rattle alarms ----------------------------------------------------------------

## Why a line from `a` to `b` can't be strung, or "".
static func line_error(w, p: Dictionary, a: Vector2, b: Vector2) -> String:
	if p.pos.distance_to(a) > T.BUILD_REACH or p.pos.distance_to(b) > T.BUILD_REACH:
		return "Too far away: place both ends closer to you."
	if a.distance_to(b) < T.ALARM_MIN:
		return "The two ends are too close together."
	if a.distance_to(b) > T.ALARM_MAX:
		return "The rope doesn't reach that far."
	if not w.map.walkable(a) or not w.map.walkable(b):
		return "Nothing can stand there."
	var mine: int = w.S.get("alarms", []).filter(func(e): return e.owner == p.name).size()
	mine += w.S.builds.filter(func(e): return e.owner == p.name and e.has("a")).size()
	if mine >= T.ALARM_PER_PLAYER:
		return "You already have %d alarms. Take one down first." % T.ALARM_PER_PLAYER
	return ""


static func rattles(e: Dictionary) -> int:
	return int(T.ALARMS[e.noise].rattles)


## How far `p` is from the rope.
static func distance(e: Dictionary, p: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, e.a, e.b))


## A finished outline becomes an alarm.
static func string_up(w, b: Dictionary) -> void:
	var noise: String = T.BUILDS[b.kind].line
	w.S.alarms.append({"id": b.id, "kind": b.kind, "a": b.a, "b": b.b, "pos": b.pos, "owner": b.owner, "noise": noise,
		"left": int(T.ALARMS[noise].rattles), "quiet": false, "last": 0.0})


## Somebody walked from `was` to `now`: any rope in between shakes.
static func walked(w, was: Vector2, now: Vector2) -> void:
	for e in w.S.get("alarms", []):
		if e.left <= 0 or e.quiet:
			continue
		if was.distance_squared_to(e.pos) > T.ALARM_MAX * T.ALARM_MAX:
			continue
		var hit = Geometry2D.segment_intersects_segment(was, now, e.a, e.b)
		if hit == null or absf(w.clock - float(e.last)) < T.ALARM_AGAIN:   # abs: the clock restarts with the game
			continue
		e.last = w.clock
		e.left -= 1
		var def: Dictionary = T.ALARMS[e.noise]
		w._fx(def.fx, hit)
		for q in w.S.players.values():
			var d: float = q.pos.distance_to(hit)
			if d <= def.range and d > 40.0:
				w._tell(q, "You hear %s %s." % [def.sound, _way(q.pos, hit)])


static func _way(from: Vector2, to: Vector2) -> String:
	var names := ["to the east", "to the south-east", "to the south", "to the south-west", "to the west", "to the north-west", "to the north", "to the north-east"]
	return names[posmod(roundi((to - from).angle() / (TAU / 8.0)), 8)]


## What E would do at this alarm: {act, slot}, or {}.
static func use(w, p: Dictionary, e: Dictionary) -> Dictionary:
	var sel: int = w._sel(p)
	if not e.quiet and sel >= 0 and p.slots[sel] != null and p.slots[sel].type == "moss":
		return {"act": "muffle", "slot": sel}
	if e.quiet or e.left < rattles(e):
		return {"act": "reset", "slot": -1}
	return {}


static func finish(w, p: Dictionary, act: String, id: int) -> bool:
	var e: Dictionary = w._find_by_id(w.S.alarms, id)
	if e.is_empty():
		w._tell(p, "It's gone.")
		return false
	var u := use(w, p, e)
	if u.get("act", "") != act:
		w._tell(p, "That doesn't work now.")
		return false
	if act == "muffle":
		p.slots[u.slot] = null
		w._emptied(p, u.slot)
		e.quiet = true
		w._tell(p, "Stuffed with moss: it won't make a sound until it is set again.")
	else:
		e.quiet = false
		e.left = rattles(e)
		w._tell(p, "The alarm is set.")
	return true


## Taken down: half of what went in drops where you stand.
static func take_down(w, p: Dictionary, e: Dictionary) -> void:
	w.S.alarms.erase(e)
	var used: Array = []
	var cost: Dictionary = w.cost_of(e.kind)
	for k in cost:
		for n in cost[k]:
			used.append(k)
	for n in used.size() / 2:
		w._drop_at(p.pos, w._new_item(used[n * 2]))
	if w._held_type(p) != "snips":
		w._tell_near(p, "%s took down a %s." % [p.name, T.BUILDS[e.kind].label.to_lower()])
