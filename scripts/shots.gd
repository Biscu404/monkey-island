extends RefCounted
## Everything that flies. For now: throwing what you hold (Z). The host decides every flight and every hit; the
## other screens get each flight once (start, direction, speed, kind) and draw it themselves. Numbers: tune.gd.

const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Art = preload("res://scripts/art.gd")
const Traps = preload("res://scripts/traps.gd")
const Lizards = preload("res://scripts/lizards.gd")
const Fire = preload("res://scripts/fire.gd")
const Debug = preload("res://scripts/debug.gd")


## Where a throw aimed at `target` from `from` would come down, before anything stops it.
static func reach_point(from: Vector2, target: Vector2) -> Vector2:
	return from + (target - from).limit_length(T.THROW_RANGE)


## The host got a wish to throw at `target`: start the wind-up, if the thrower is able to.
static func press(w, p: Dictionary, target: Vector2) -> void:
	if p.cs != "" or p.down or p.asleep or Traps.tied(p) or not target.is_finite():
		return
	var i: int = w._sel(p)
	if i < 0 or p.slots[i] == null:
		return
	var cost := Sk.strike_cost(T.THROW_COST, w.level(p, "fighting"))
	if p.stam < cost:
		w._tell(p, "Out of breath! Wait a moment.")
		return
	w._spend(p, cost)
	p.act = ""
	p.want_strike = false
	p.heavy = false
	p.swing_item = p.slots[i].type
	p["throw_slot"] = i
	p["throw_item"] = p.slots[i]
	p["throw_at"] = target
	if target.distance_to(p.pos) > 1.0:
		p["want_aim"] = (target - p.pos).normalized()
	w._enter(p, "throw", Sk.windup_time(T.THROW_WIND, w.level(p, "ranged")))


## The wind-up is over: the item leaves the hand, if it is still there.
static func release(w, p: Dictionary) -> void:
	var i: int = p.get("throw_slot", -1)
	var item = p.get("throw_item")
	var target: Vector2 = p.get("throw_at", p.pos)
	p.erase("throw_item")
	w._enter(p, "recover", T.THROW_RECOVER)
	if i < 0 or i >= p.slots.size() or item == null or not is_same(p.slots[i], item):
		return
	p.slots[i] = null
	w._emptied(p, i)
	var to: Vector2 = reach_point(p.pos, target) - p.pos
	var dir: Vector2 = to.normalized() if to.length() > 1.0 else p.aim
	var breaks := false
	if T.THROW_WEARS.has(item.type) and T.TOOLS.has(item.type):
		item["uses"] = int(item.get("uses", T.TOOLS[item.type].uses)) - 1
		breaks = item.uses <= 0
	var s := {"id": w.S.next_id, "by": p.name, "pos": p.pos, "dir": dir, "left": to.length(), "item": item,
		"breaks": breaks, "passed": []}
	w.S.next_id += 1
	w.S.shots.append(s)
	w.shot_started(s.id, p.pos, dir, to.length(), item.type)


## The damage a thrown `kind` does: [smallest, biggest], or [] for what is no weapon.
static func damage(kind: String) -> Array:
	if T.THROW_DAMAGE.has(kind):
		return T.THROW_DAMAGE[kind]
	if kind == "cutlass" or (T.TOOLS.has(kind) and T.TOOLS[kind].has("cut")):   # any axe: half its quick damage
		var q: Array = T.WEAPONS[kind].quick
		return [int(q[0] / 2), int(ceil(q[1] / 2.0))]
	return []


## Trees, rocks and walls stop a flight. Water does not.
static func _solid(w, at: Vector2, from: Vector2) -> bool:
	return w.map.decor.blocked(at, from) or w.map.walled(at) or w.map._in_lone_tree(at)


## `dt` real seconds (0 while the island is paused): every flight moves on, and ends in somebody or on the ground.
static func tick(w, dt: float) -> void:
	if dt <= 0.0:
		return
	for s in w.S.shots.duplicate():
		var move := minf(T.THROW_SPEED * dt, s.left)
		var steps := maxi(1, int(ceil(move / T.THROW_STEP)))
		var done := false
		for n in steps:
			var next: Vector2 = s.pos + s.dir * (move / steps)
			if _solid(w, next, s.pos):
				done = true
				break
			if Lizards.shot(w, s.pos, next):
				s.pos = next
				done = true
				break
			var hit := _first_in_path(w, s, s.pos, next)
			s.left -= move / steps
			s.pos = next
			if not hit.is_empty():
				if _strike(w, s, hit):
					done = true
					break
				s.passed.append(hit.name)   # stepped out of its way
		if done or s.left <= 0.01:
			_end(w, s)


## The nearest standing, awake survivor within T.THROW_HIT of the stretch from `a` to `b`, never the thrower.
static func _first_in_path(w, s: Dictionary, a: Vector2, b: Vector2) -> Dictionary:
	var best := {}
	var bd := INF
	for q in w.S.players.values():
		if q.name == s.by or q.asleep or q.down or Traps.tied(q) or s.passed.has(q.name):
			continue
		var near := Geometry2D.get_closest_point_to_segment(q.pos, a, b)
		if q.pos.distance_to(near) <= T.THROW_HIT and a.distance_to(near) < bd:
			bd = a.distance_to(near)
			best = q
	return best


## What reaches `q`. False if they stepped out of the way, so it flies on.
static func _strike(w, s: Dictionary, q: Dictionary) -> bool:
	if q.cs == "step" and q.cs_t < T.STEP_IFRAMES:
		w._fx("dodge", q.pos)
		return false
	var range_ := damage(s.item.type)
	if range_.is_empty():   # no weapon: it just drops at their feet
		return true
	var a: Dictionary = w.S.players.get(s.by, {})
	if a.is_empty():   # the thrower died while it flew
		a = {"name": s.by, "pos": s.pos, "aim": s.dir, "asleep": true, "peer": 0, "calm_t": 0.0}
	a["fought"] = T.FOUGHT_SECS
	q["fought"] = T.FOUGHT_SECS
	a["calm_t"] = 0.0
	q.calm_t = 0.0
	w._land(a, q, Sk.roll_up(float(randi_range(range_[0], range_[1])), float(range_[1]), w.level(a, "ranged")), false, s.dir)
	return true


## A flight is over: one ordinary item lies on the ground (or a shell of water is spent putting out a fire).
static func _end(w, s: Dictionary) -> void:
	w.S.shots.erase(s)
	w.shot_ended(s.id)
	var item: Dictionary = s.item
	if item.type == "shell_water" and _douse(w, s.pos):
		return
	if s.breaks:
		var p: Dictionary = w.S.players.get(s.by, {})
		if not p.is_empty():
			w._tell(p, "Your %s broke." % T.ITEMS[item.type].label.to_lower())
		return
	lay(w, s.pos, item)


## Puts `item` on the ground at `at`, or on the closest ground you can walk on.
static func lay(w, at: Vector2, item: Dictionary) -> void:
	if item.type == "lizard":   # never an item on the ground
		Lizards.loose(w, at, item)
		return
	w.S.ground.append({"id": w.S.next_id, "pos": w.map.near_walkable(at, T.THROW_SHORE_STEP), "item": item})
	w.S.next_id += 1


static func _douse(w, at: Vector2) -> bool:
	for e in w.S.builds + w.S.stashes:
		if at.distance_to(e.pos) > T.THROW_DOUSE:
			continue
		var lit: bool = e.get("kind", "") == "campfire" and e.get("done", false) and (not e.get("out", true) or float(e.get("embers", 0.0)) > 0.0)
		if not (lit or Fire.burning(e)):
			continue
		Fire.douse(w, e)
		return true
	return false


## A loaded island has nothing in the air: whatever was flying lies where it had got to.
static func settle(w) -> void:
	for s in w.S.shots:
		if not s.breaks:
			lay(w, s.pos, s.item)
	w.S.shots.clear()


# --- drawing --------------------------------------------------------------------

## The flights this screen was told about: {id: {from, dir, dist, kind, t0}}. Drawn by its own clock.
static func draw_flights(w, ci: CanvasItem) -> void:
	for id in w.flights.keys():
		var f: Dictionary = w.flights[id]
		var gone: float = (w.clock - f.t0) * T.THROW_SPEED
		if gone > f.dist + T.THROW_SPEED:   # the end never arrived
			w.flights.erase(id)
			continue
		var k := clampf(gone / maxf(f.dist, 1.0), 0.0, 1.0)
		var on_ground: Vector2 = f.from + f.dir * minf(gone, f.dist)
		Art.ellipse(ci, on_ground + Vector2(0, 4), 6, 2.5, Art.SHADOW)
		Art.item(ci, on_ground + Vector2(0, -18.0 - sin(k * PI) * T.THROW_ARC), f.kind)


## The thin line your own screen shows while Z is held.
static func draw_aim(ci: CanvasItem, from: Vector2, target: Vector2) -> void:
	var up := Vector2(0, -18)
	var end := reach_point(from, target)
	ci.draw_line(from + up, end + up, Color(1, 1, 1, 0.55), 1.0)
	ci.draw_arc(end + up, 3.0, 0.0, TAU, 12, Color(1, 1, 1, 0.7), 1.0)
