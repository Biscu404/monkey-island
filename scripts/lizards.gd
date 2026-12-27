extends RefCounted
## Lizards (animals.gd keeps their homes; the loose ones are in S.loose with "kind": "lizard"). The host decides
## everything. A lizard is {id, pos, st, face, t, to, back, look, notail, dead}; numbers are in tune.gd.

const T = preload("res://scripts/tune.gd")

const OUT := ["rest", "walk", "flee", "eat"]   # can be seen, grabbed and hit


static func is_loose(a: Dictionary) -> bool:
	return a.get("kind", "") == "lizard"


static func look_of(d: Dictionary) -> String:
	return d.get("look", "grey")


## Has its tail at this world time (`d` is a lizard or the item in a hand).
static func tailed(d: Dictionary, now: float) -> bool:
	return float(d.get("notail", 0.0)) <= now


static func sheet(look: String, tail: bool) -> String:
	return "lizard_%s%s" % [look, "" if tail else "_notail"]


## A colour from the row of `area`.
static func roll(area: String) -> String:
	var shares: Array = T.LIZARD_SHARES.get(area, [25, 25, 25, 25])
	var n := randi() % 100
	for i in shares.size():
		n -= int(shares[i])
		if n < 0:
			return T.LIZARD_COLOURS[i]
	return T.LIZARD_COLOURS[0]


static func _row(w, home: Dictionary) -> String:
	var area: String = w.map.area_at(home.pos)
	return area if T.LIZARD_SHARES.has(area) else home.get("area", "")


## What a lizard has on top of the other animals.
static func fresh(w, home: Dictionary) -> Dictionary:
	return {"look": roll(_row(w, home)), "notail": 0.0, "dead": 0.0}


# --- stones ---------------------------------------------------------------------

## {at: where it sits, from: the stone's foot} beside `rock`, or {} if that is no place for the sun.
static func _seat(w, rock: Dictionary, area: String) -> Dictionary:
	for side in [1.0, -1.0]:
		var at: Vector2 = rock.foot + Vector2(side * (rock.rx + 8.0), 4.0)
		if w.map.walkable(at) and not w.map.decor.under_canopy(at) and not w.map.steep(at) \
				and not (w.map.hills != null and w.map.hills.in_rock(at)) and (area == "" or w.map.area_at(at) == area):
			return {"at": at, "from": rock.foot}
	return {}


## The sunny seats within `reach` of `p`, nearest first.
static func seats(w, p: Vector2, reach: float, area: String) -> Array:
	var rocks: Array = w.map.decor.rocks_near(p, reach)
	rocks.sort_custom(func(a, b): return p.distance_squared_to(a.foot) < p.distance_squared_to(b.foot))
	var out: Array = []
	for r in rocks:
		var s := _seat(w, r, area)
		if not s.is_empty():
			out.append(s)
			if out.size() >= T.LIZARD_STONES:
				break
	return out


## A home picks its stones; with none near it moves to the nearest in its area, and failing that to a log or trunk.
static func _settle(w, home: Dictionary) -> void:
	var area: String = w.map.area_at(home.pos)
	var found := seats(w, home.pos, T.LIZARD_STONE_REACH, area)
	var reach: float = T.LIZARD_STONE_REACH
	while found.is_empty() and reach < T.LIZARD_STONE_FAR:
		reach *= 2.0
		found = seats(w, home.pos, reach, area)
		if not found.is_empty():
			home.pos = found[0].at
			found = seats(w, home.pos, T.LIZARD_STONE_REACH, area)
	if found.is_empty():
		var logs: Array = w.map.decor.trees_near(home.pos, T.LIZARD_STONE_FAR)
		var lying: Array = logs.filter(func(x): return x.size == "fallen")
		if not lying.is_empty():
			logs = lying
		logs.sort_custom(func(x, y): return home.pos.distance_squared_to(x.pos) < home.pos.distance_squared_to(y.pos))
		var at: Vector2 = home.pos if logs.is_empty() else w.map.near_walkable(logs[0].pos + Vector2(18, 4), 8.0)
		found = [{"at": at, "from": at + Vector2(-18, -4)}]
		home.pos = at
	home["stones"] = found


## Somebody came near a sleeping home: its stones are looked up again (one may have been broken).
static func wake(w, home: Dictionary) -> void:
	_settle(w, home)
	for i in home.a.size():
		var a: Dictionary = home.a[i]
		if a.back <= w.S.time:
			var s: Dictionary = home.stones[i % home.stones.size()]
			a.pos = s.at
			a.to = s.at
			a.st = "sleep" if w.Animals.night(w) else "rest"


static func _nearest_seat(stones: Array, p: Vector2) -> Dictionary:
	var best := {}
	for s in stones:
		if best.is_empty() or p.distance_squared_to(s.at) < p.distance_squared_to(best.at):
			best = s
	return best


# --- living ---------------------------------------------------------------------

## In tall grass or under leaves: a lizard must not give such a person away.
static func _hidden(w, pos: Vector2) -> bool:
	return w.map.decor.grass.covers(pos) or w.map.decor.under_canopy(pos)


## Walking or sprinting close enough. Standing still or creeping never counts.
static func _startler(w, a: Dictionary, people: Array) -> Dictionary:
	for p in people:
		if p.get("sneaking", false) or p.input.length() <= 0.1:
			continue
		var reach: float = T.LIZARD_NOTICE_SPRINT if p.get("run", false) else T.LIZARD_NOTICE_WALK
		if _hidden(w, p.pos):
			reach = minf(reach, T.LIZARD_NOTICE_HIDDEN)
		if p.pos.distance_to(a.pos) < reach:
			return p
	return {}


## Runs for the nearest stone, or away from `from` when it has none.
static func startle(w, a: Dictionary, stones: Array, from: Vector2) -> void:
	a.st = "flee"
	var s := _nearest_seat(stones, a.pos)
	if not s.is_empty():
		a.to = s.at
		a["hole"] = s.from
		return
	a.erase("hole")
	var away: Vector2 = (a.pos - from).normalized() if a.pos != from else Vector2.RIGHT
	a.to = a.pos + away * T.LIZARD_FLEE_AWAY


static func _shed(w, a: Dictionary) -> void:
	a.notail = w.S.time + T.LIZARD_TAIL_DAYS * T.DAY
	a.st = "shed"
	a.t = T.LIZARD_SHED_SECS


## True when it got there.
static func _go(w, a: Dictionary, dist: float) -> bool:
	var next: Vector2 = a.pos.move_toward(a.to, dist)
	if absf(a.to.x - a.pos.x) > 1.0:
		a.face = signf(a.to.x - a.pos.x)
	if not w.map.walkable(next):
		a.to = a.pos
		a.erase("hole")
		return true
	a.pos = next
	return a.pos.distance_to(a.to) < 1.0


static func _hands_on(people: Array, id: int) -> bool:
	return people.any(func(p): return p.act == "lizard_catch" and p.act_target.get("id", -1) == id)


static func tick_one(w, a: Dictionary, stones: Array, people: Array, dt: float, sleeps: bool) -> void:
	if _hands_on(people, a.id):
		return
	var night: bool = sleeps and w.Animals.night(w)
	if a.st == "sleep":
		if not night:
			a.st = "rest"
			a.t = 2.0
		return
	if a.st == "shed":
		a.t -= dt
		if a.t <= 0.0:
			startle(w, a, stones, a.pos)
		return
	var who := _startler(w, a, people)
	if a.st == "hide":
		a.t = T.LIZARD_HIDE_SECS if not who.is_empty() else a.t - dt
		if a.t <= 0.0:
			a.st = "rest"
			a.t = 2.0
		return
	if not who.is_empty() and a.st != "flee":
		startle(w, a, stones, who.pos)
	match a.st:
		"flee":
			if _go(w, a, T.LIZARD_RUN * dt):
				if a.has("hole"):
					a.st = "hide"
					a.t = T.LIZARD_HIDE_SECS
					a.face = 1.0 if a.pos.x >= a.hole.x else -1.0
				else:
					a.st = "rest"
					a.t = 3.0
			return
		"walk":
			if _go(w, a, T.LIZARD_WALK * dt):
				a.st = "eat"
				a.t = T.LIZARD_EAT_SECS
			return
		"eat":
			a.t -= dt
			if a.t <= 0.0:
				a.st = "rest"
				a.t = randf_range(T.LIZARD_REST[0], T.LIZARD_REST[1])
			return
	var seat := _nearest_seat(stones, a.pos)
	if night:
		if not seat.is_empty() and a.pos.distance_to(seat.at) > 4.0:
			a.to = seat.at
			if not _go(w, a, T.LIZARD_WALK * dt):
				return
		a.st = "sleep"
		return
	a.t -= dt
	if a.t > 0.0:
		return
	a.t = randf_range(T.LIZARD_REST[0], T.LIZARD_REST[1])
	if randf() * 100.0 >= T.LIZARD_WALK_PERCENT:
		return
	var away: bool = not seat.is_empty() and a.pos.distance_to(seat.at) > 20.0
	a.to = seat.at if away else a.pos + Vector2.from_angle(randf() * TAU) * randf_range(T.LIZARD_WALK_MIN, T.LIZARD_WALK_MAX)
	if w.map.walkable(a.to):
		a.st = "walk"


static func tick_home(w, home: Dictionary, people: Array, dt: float) -> void:
	if not home.has("stones"):
		_settle(w, home)
	for a in home.a:
		if a.back <= w.S.time:
			tick_one(w, a, home.stones, people, dt, true)


## The loose ones think as often as the homes do, and are gone when nobody has been near for a while.
static func tick(w, dt: float, people: Array) -> void:
	for a in w.S.get("loose", []).duplicate():
		if not is_loose(a):
			continue
		if a.dead > 0.0:
			if w.S.time >= a.dead:
				w.S.loose.erase(a)
			continue
		if dt <= 0.0:
			continue
		a.acc = float(a.get("acc", 0.0)) + dt
		if a.acc < T.ANIMAL_STEP - 0.001:
			continue
		var step: float = a.acc
		a.acc = 0.0
		if people.any(func(p): return p.pos.distance_to(a.pos) < T.LIZARD_LOOSE_ALONE):
			a.alone = 0.0
			tick_one(w, a, a.stones, people, step, false)
		else:
			a.alone += step
			if a.alone >= T.LIZARD_LOOSE_GONE:
				w.S.loose.erase(a)


# --- on the ground --------------------------------------------------------------

## A lizard that reaches the ground is never an item: it is alive and runs.
static func loose(w, pos: Vector2, item: Dictionary) -> void:
	var at: Vector2 = w.map.near_walkable(w.map.ashore(pos) if w.map.swimming(pos) else pos, 8.0)
	var rocks: Array = w.map.decor.rocks_near(at, T.LIZARD_LOOSE_STONE)
	rocks.sort_custom(func(a, b): return at.distance_squared_to(a.foot) < at.distance_squared_to(b.foot))
	var stones: Array = []
	for r in rocks:
		var s := _seat(w, r, "")
		if not s.is_empty():
			stones = [s]
			break
	var a := {"kind": "lizard", "id": w.S.next_id, "look": look_of(item), "notail": float(item.get("notail", 0.0)), "dead": 0.0,
		"pos": at, "to": at, "st": "rest", "t": 0.0, "face": 1.0, "back": 0.0, "alone": 0.0, "stones": stones}
	w.S.next_id += 1
	var from := at + Vector2(-1, 0)
	var near := INF
	for p in w.S.players.values():
		if p.pos.distance_to(at) < near:
			near = p.pos.distance_to(at)
			from = p.pos
	startle(w, a, stones, from)
	var all: Array = w.S.loose.filter(is_loose)
	if all.size() >= T.LIZARD_LOOSE_MAX:
		w.S.loose.erase(all[0])
	w.S.loose.append(a)


# --- catching and hitting -------------------------------------------------------

## Every lizard that can be seen, with its stones: [{a, stones, loose}].
static func _out(w) -> Array:
	var list: Array = []
	for key in w.S.homes:
		var home: Dictionary = w.S.homes[key]
		if home.kind != "lizard" or not home.awake:
			continue
		for a in home.a:
			if a.back <= w.S.time and a.st in OUT:
				list.append({"a": a, "stones": home.get("stones", []), "loose": false})
	for a in w.S.get("loose", []):
		if is_loose(a) and a.dead <= 0.0 and a.st in OUT:
			list.append({"a": a, "stones": a.stones, "loose": true})
	return list


## The lizard within reach of a hand at `pos`, or {}. A client knows only what it is shown.
static func near(w, pos: Vector2, only := -1) -> Dictionary:
	var best := {}
	var bd: float = T.LIZARD_GRAB
	var list: Array = _out(w) if w.is_host else w.seen.filter(func(e): return e.kind == "lizard" and e.st in OUT).map(func(e): return {"a": e})
	for c in list:
		if (only < 0 or c.a.id == only) and pos.distance_to(c.a.pos) <= bd:
			bd = pos.distance_to(c.a.pos)
			best = {"id": c.a.id, "pos": c.a.pos, "a": c.a, "stones": c.get("stones", []), "loose": c.get("loose", false)}
	return best


## E with an empty hand: creeping takes the time and gets the whole lizard, anything else only its tail.
static func press(w, p: Dictionary, id: int) -> void:
	var c := near(w, p.pos, id)
	if c.is_empty():
		return
	if p.get("sneaking", false):
		w._start(p, "lizard_catch", T.LIZARD_CATCH_SECS, "Catching", {"id": id})
		return
	if not tailed(c.a, w.S.time):
		startle(w, c.a, c.stones, p.pos)
		return
	var slot := _hand(w, p)
	if slot < 0:
		startle(w, c.a, c.stones, p.pos)
		return
	var tail: Dictionary = w._new_item("lizard_tail")
	tail["look"] = look_of(c.a)
	p.slots[slot] = tail
	p.sel = slot
	_shed(w, c.a)
	if not p.get("tail_told", false):
		p["tail_told"] = true
		w._tell(p, "Only the tail! Creep up next time.")


static func _hand(w, p: Dictionary) -> int:
	var slot: int = w._sel(p)
	if slot < 0 or p.slots[slot] != null:
		slot = w._free_slot(p)
	if slot < 0:
		w._tell(p, "Your hands are full.")
	return slot


## The creeping catch ran its full time. False if it was no longer there.
static func finish(w, p: Dictionary, id: int) -> bool:
	var c := near(w, p.pos, id)
	if c.is_empty():
		w._tell(p, "It got away.")
		return false
	var slot := _hand(w, p)
	if slot < 0:
		return false
	var item: Dictionary = w._new_item("lizard")
	item["look"] = look_of(c.a)
	item["notail"] = float(c.a.get("notail", 0.0))
	p.slots[slot] = item
	p.sel = slot
	if c.loose:
		w.S.loose.erase(c.a)
	else:
		c.a.back = w.S.time + T.LIZARD_BACK_DAYS * T.DAY
	w._tell(p, "Caught a lizard!")
	return true


## A blow or a thrown thing: the first takes the tail, the next one kills.
static func hit(w, c: Dictionary, from: Vector2) -> void:
	var a: Dictionary = c.a
	if tailed(a, w.S.time):
		_shed(w, a)
		return
	a.st = "dead"
	a.dead = w.S.time + T.LIZARD_DEAD_SECS
	if not c.loose:
		a.back = w.S.time + T.LIZARD_BACK_DAYS * T.DAY
	w._drop_at(a.pos, w._new_item("meat"))


static func strike(w, p: Dictionary, reach: float, arc: float) -> bool:
	var struck := false
	for c in _out(w):
		var v: Vector2 = c.a.pos - p.pos
		var d := v.length()
		if d > reach + T.ANIMAL_BODY or (d > 8.0 and absf(p.aim.angle_to(v)) > deg_to_rad(arc) * 0.5):
			continue
		hit(w, c, p.pos)
		struck = true
	return struck


## A flight from `from` to `to` that passes through a lizard hits it. True if it did.
static func shot(w, from: Vector2, to: Vector2) -> bool:
	for c in _out(w):
		if c.a.pos.distance_to(Geometry2D.get_closest_point_to_segment(c.a.pos, from, to)) <= T.ANIMAL_BODY:
			hit(w, c, from)
			return true
	return false


# --- in the stash ---------------------------------------------------------------

static func in_stash(st: Dictionary) -> bool:
	return st.items.any(func(it): return it.type == "lizard")


## A lizard eats the flies: what rots beside it gets back half of the `passed` world time, never past now.
static func keep_food(w, passed: float) -> void:
	if passed <= 0.0:
		return
	for st in w.S.stashes:
		if not in_stash(st):
			continue
		for it in st.items:
			if it.has("born") and w._shelf_life(it) > 0.0:
				it.born = minf(it.born + passed * T.LIZARD_KEEP, maxf(it.born, w.S.time))


# --- the debug menu --------------------------------------------------------------

static func debug(w, p: Dictionary, what: String) -> void:
	if what == "lizard_five":
		var at: Vector2 = w.map.near_walkable(p.pos + p.get("aim", Vector2(1, 0)) * 60.0, 10.0)
		var home: Dictionary = {"kind": "lizard", "pos": at, "max": 0, "awake": true, "a": []}
		w.S.homes["test:lizard"] = home
		_settle(w, home)
		for i in 5:
			var spot: Vector2 = w.map.near_walkable(at + Vector2((i - 2) * 24.0, 0), 8.0)
			var a := {"id": w.S.next_id, "pos": spot, "to": spot, "st": "rest", "t": 5.0, "face": 1.0, "back": 0.0}
			a.merge(fresh(w, home))
			a.look = T.LIZARD_COLOURS[i % T.LIZARD_COLOURS.size()]
			w.S.next_id += 1
			home.a.append(a)
		return
	for c in _out(w):
		if c.a.pos.distance_to(p.pos) > T.LIZARD_DEBUG_REACH:
			continue
		if what == "lizard_notails" and tailed(c.a, w.S.time):
			_shed(w, c.a)
		elif what == "lizard_startle":
			startle(w, c.a, c.stones, p.pos)
