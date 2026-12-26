extends RefCounted
## Mining the grey rocks with a pickaxe. All of it is decided by the host; `w` is the world.
## What a size needs and gives is T.MINE_ROCKS; the rocks themselves grow from the seed (island_decor.gd).
## S.mines:  rock (Vector2i of its foot) -> {mid, size, first, by {name: strength}, swings, tools {name: kind}, sides {name: -1|1}, paid, left}
## S.broken: rock -> world time it broke. Sent when it changes, never in the snapshot.

const T = preload("res://scripts/tune.gd")
const Debug = preload("res://scripts/debug.gd")
const Felling = preload("res://scripts/felling.gd")
const Plants = preload("res://scripts/plants.gd")


## The most one survivor can do to a rock.
static func most(p: Dictionary, size: String) -> int:
	var rule: Dictionary = T.MINE_ROCKS[size]
	return rule.need if Debug.on(p, "alone") else rule.most


static func total(work: Dictionary) -> int:
	var n := 0
	for nm in work.by:
		n += int(work.by[nm])
	return mini(n, T.MINE_ROCKS[work.size].need)


## From `from` to the rock's edge.
static func gap(rock: Dictionary, from: Vector2) -> float:
	var v: Vector2 = from - rock.mid
	var k := Vector2(v.x / rock.rx, v.y / rock.ry).length()
	return 0.0 if k <= 1.0 else v.length() * (1.0 - 1.0 / k)


## The rock a swing from `p` would reach: the nearest within the pickaxe's reach and arc, {} if none.
static func aimed(w, p: Dictionary) -> Dictionary:
	var weapon: Dictionary = w._weapon(p)
	var best := {}
	var bd: float = weapon.reach
	for rock in w.map.decor.rocks_near(p.pos, weapon.reach + 90.0):
		var d := gap(rock, p.pos)
		var v: Vector2 = rock.mid - p.pos
		if d > bd or not w.map.inside(rock.foot):
			continue
		if d > 8.0 and absf(p.aim.angle_to(v)) > deg_to_rad(weapon.arc) * 0.5:
			continue
		bd = d
		best = rock
	return best


## A swing with a pickaxe. It never mines when it reached somebody (`reached`). True if a rock was in the way.
static func strike(w, p: Dictionary, reached: bool) -> bool:
	var rock := aimed(w, p)
	if rock.is_empty() or reached:
		return false
	if float(p.get("fought", 0.0)) > 0.0:
		w._tell(p, "Not right after a fight.")
		return true
	var tool: String = p.swing_item
	var rule: Dictionary = T.MINE_ROCKS[rock.size]
	if int(T.TOOLS[tool].grade) < int(rule.grade):
		w._tell(p, "Too hard for this pickaxe")
		w._fx("bounce", rock.mid)
		w._fx("mine", rock.mid, 1)
		return true
	var key: Vector2i = rock.key
	var work: Dictionary = w.S.mines.get(key, {})
	var mine := int(work.get("by", {}).get(p.name, 0))
	var cap := most(p, rock.size)
	if mine >= cap:
		w._tell(p, "Needs a second pickaxe")
		w._fx("bounce", rock.mid)
		return true
	# nothing is taken yet (that happens when it breaks), but you need the points for every hit
	if rule.ap != "" and not w._can_pay(p, rule.ap):
		return true
	var side := 1 if p.pos.x >= rock.mid.x else -1
	if work.is_empty():
		work = {"mid": rock.mid, "size": rock.size, "first": p.name, "by": {}, "swings": {}, "tools": {}, "sides": {}, "paid": [], "left": 0.0}
		w.S.mines[key] = work
	work.by[p.name] = mini(cap, mine + int(T.TOOLS[tool].mine))
	work.swings[p.name] = int(work.swings.get(p.name, 0)) + 1
	work.tools[p.name] = tool
	work.sides.get_or_add(p.name, side)
	work.left = T.CUT_HEAL_SECS
	w._fx("mine", rock.mid)
	w.noise("mine", rock.mid, p)
	if total(work) >= int(rule.need):
		_break(w, key, work, p)
	return true


## It falls apart: who swung pays and wears a pickaxe, and the stones lie round it.
static func _break(w, key: Vector2i, work: Dictionary, last: Dictionary) -> void:
	var rule: Dictionary = T.MINE_ROCKS[work.size]
	Felling.settle(w, rule.ap, work, last.name)
	for nm in Felling.payers(work, last.name):
		var p: Dictionary = w.S.players.get(nm, {})
		if not p.is_empty():
			Felling.wear(w, p, work.tools[nm], 1)
	w.S.mines.erase(key)
	w.set_broken(key, w.S.time)   # first, so the stones may lie where it stood
	var foot := Vector2(key)
	var drops: Array = []
	for i in int(rule.stones):
		drops.append("stone")
	if randf() < float(rule.flint):
		drops.append("flint")
	for i in drops.size():
		var far := 14.0 + 10.0 * sqrt(rule.stones) * randf()
		var want := foot + Vector2.from_angle(TAU * (i + randf() * 0.6) / drops.size()) * Vector2(far, far * 0.6) - Vector2(0, 8)
		var at: Vector2 = Felling._free_spot(w, foot, want)
		if not Felling._free(w, at) or not Felling._reached(w, foot, at):
			at = last.pos   # nowhere else to reach: at the miner's feet
		w.S.ground.append({"id": w.S.next_id, "pos": at, "item": w._new_item(drops[i])})
		w.S.next_id += 1
	w._fx("rockfall", work.mid, int(rule.stones))


static func tick(w, dt: float) -> void:
	for key in w.S.mines.keys():
		w.S.mines[key].left -= dt
		if w.S.mines[key].left <= 0.0:
			w.S.mines.erase(key)   # a rock left alone closes up


## Broken rocks come back after some game days, never onto anyone and never while somebody awake could see it.
static func grow(w) -> void:
	for key in w.S.broken.keys():
		if w.S.time - w.S.broken[key] >= T.ROCK_DAYS * T.DAY and _room(w, key):
			w.clear_broken(key)


static func _room(w, key: Vector2i) -> bool:
	var rock: Dictionary = w.map.decor.rock_at(key)
	if rock.is_empty():
		return true
	var room: float = rock.rx + T.ROCK_BACK_ROOM
	var mid: Vector2 = rock.mid
	for p in w.S.players.values():
		if p.pos.distance_to(mid) < room or (not p.asleep and p.pos.distance_to(mid) < T.ROCK_UNSEEN):
			return false
	for home in w.S.get("homes", {}).values():
		if home.get("a", []).any(func(a): return a.pos.distance_to(mid) < room):
			return false
	for e in w.S.ground + w.S.builds + w.S.stashes + w.S.graves:
		if e.pos.distance_to(mid) < room:
			return false
	return not Plants.near(w, mid, room)


## Where the cracks of the half-mined rocks are: rock -> [[side, step 1..3]]. A big rock's run in from each miner's side.
static func cracks(state: Dictionary) -> Dictionary:
	var out := {}
	var mines: Dictionary = state.get("mines", {})
	for key in mines:
		var work: Dictionary = mines[key]
		var rule: Dictionary = T.MINE_ROCKS[work.size]
		var list: Array = []
		if int(rule.people) > 1:
			for nm in work.by:
				list.append([work.sides[nm], clampi(ceili(int(work.by[nm]) * 3.0 / int(rule.most)), 1, 3)])
		else:
			list.append([work.sides[work.first], clampi(ceili(total(work) * 3.0 / int(rule.need)), 1, 3)])
		out[key] = list
	return out
