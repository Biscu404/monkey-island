extends RefCounted
## Cutting trees down: fallen dry trees, small, medium and big. All of it is decided by the host; `w` is the world.
## What a size needs and gives is T.TREE_SIZES.
## S.chips: tree (Vector2i of its foot) -> {pos, size, side, first, by {name: strength}, axes {name: kind}, paid, left}
## S.falls: [{key, pos, size, side, kind, t}] - trees on their way down
## S.cut:   key -> world time it came down.  S.big: key -> true for the big ones among them.
## side is +1 or -1: for chips, the side of the trunk the first cut is on; for a fall, the way the tree goes.

const Vines := preload("res://scripts/vines.gd")
const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Debug = preload("res://scripts/debug.gd")
const Traps = preload("res://scripts/traps.gd")

static var roll_override := -1.0   # tests fix the coconut's luck with this


## A coconut that falls with its palm: is the water lost?
static func spills() -> bool:
	return (roll_override if roll_override >= 0.0 else randf()) < T.COCONUT_SPILL


static func full(size: String) -> int:
	return T.TREE_SIZES[size].need


## The most one survivor can do to a tree.
static func most(p: Dictionary, axe: String, size: String) -> int:
	if size == "big" and (T.TOOLS.get(axe, {}).get("fells_alone", false) or Debug.on(p, "alone")):
		return full(size)
	return T.TREE_SIZES[size].most


static func total(chip: Dictionary) -> int:
	var n := 0.0
	for nm in chip.by:
		n += float(chip.by[nm])
	return mini(int(n + 0.001), full(chip.size))


static func falling(w, key: Vector2i) -> bool:
	return w.S.falls.any(func(f): return f.key == key)


## The nearest point of a tree to `from`: {d (from its bark), at}. A fallen log is several circles.
static func nearest(tree: Dictionary, from: Vector2) -> Dictionary:
	var best := {"d": INF, "at": tree.pos}
	for c in tree.circles:
		var d: float = from.distance_to(c[0]) - c[1]
		if d < best.d:
			best = {"d": d, "at": c[0]}
	return best


## The standing tree a swing from `p` would reach: the nearest within the weapon's reach and arc, {} if none.
static func aimed(w, p: Dictionary) -> Dictionary:
	var weapon: Dictionary = w._weapon(p)
	var best := {}
	var bd: float = weapon.reach
	for tree in w.map.decor.trees_near(p.pos, weapon.reach + 110.0):
		var n := nearest(tree, p.pos)
		var v: Vector2 = n.at - p.pos
		if n.d > bd or not w.map.inside(tree.pos) or falling(w, tree.key):
			continue
		if n.d > 8.0 and absf(p.aim.angle_to(v)) > deg_to_rad(weapon.arc) * 0.5:
			continue
		bd = n.d
		best = tree
	return best


## A swing with an axe that reached no survivor, or did (`reached`): then it never cuts. True if a tree was in the way.
static func strike(w, p: Dictionary, reached: bool) -> bool:
	var tree := aimed(w, p)
	if tree.is_empty() or reached:
		return false
	if float(p.get("fought", 0.0)) > 0.0:
		w._tell(p, "Not right after a fight.")
		return true
	var axe: String = p.swing_item
	var key: Vector2i = tree.key
	var chip: Dictionary = w.S.chips.get(key, {})
	var mine := float(chip.get("by", {}).get(p.name, 0.0))
	var size: String = tree.size
	var cap := most(p, axe, size)
	if size == "big" and cap < full(size) and _alone(w, p, chip):
		var told: Array = w.told_big.get(key, [])
		if not p.name in told:
			told.append(p.name)
			w.told_big[key] = told
			w._tell(p, "Too thick for one. Find someone to help.")
	if mine >= cap:
		w._tell(p, "Needs a second axe")
		w._fx("bounce", tree.pos)
		return true
	var kind: String = T.TREE_SIZES[size].ap
	# nothing is taken yet (_settle does that when it falls), but you need the points for every hit
	if kind != "" and not p.name in chip.get("paid", []) and not w._can_pay(p, kind):
		return true
	if chip.is_empty():
		var side := signf(p.pos.x - tree.pos.x)
		if side == 0.0:
			side = -signf(p.face)
		chip = {"pos": tree.pos, "size": size, "side": side, "first": p.name, "by": {}, "axes": {}, "paid": [], "left": 0.0}
		w.S.chips[key] = chip
	var swings: Dictionary = chip.get_or_add("swings", {})
	swings[p.name] = int(swings.get(p.name, 0)) + 1
	chip.by[p.name] = minf(cap, mine + float(T.TOOLS[axe].cut) * Sk.cut_mult(w.level(p, "building")) / Sk.hands_mult(w.level(p, "survival")))
	chip.axes[p.name] = axe
	chip.left = T.CUT_HEAL_SECS
	w._fx("chop", tree.pos)
	w.noise("chop", tree.pos, p)
	w.sounds.chop(tree.pos, size, p)
	if total(chip) >= full(size):
		settle(w, T.TREE_SIZES[size].ap, chip, p.name)
		_start(w, key, chip, p.name)
	return true


## Who a tree or rock that comes down counts for: whoever swung at it twice or more, and whoever swung last.
## One accidental swing costs nothing.
static func payers(work: Dictionary, last: String) -> Array:
	return work.by.keys().filter(func(nm): return nm == last or int(work.get("swings", {}).get(nm, 0)) >= 2)


## The one place points are taken, for trees and rocks, when it comes down: each pays the full price of AP_COSTS[kind]
## (never below 0). `paid` is who already paid at the first hit in an older save.
static func settle(w, kind: String, work: Dictionary, last: String) -> void:
	if kind == "":
		return
	for nm in payers(work, last):
		var p: Dictionary = w.S.players.get(nm, {})
		if nm in work.get("paid", []) or p.is_empty() or Debug.on(p, "ap") or p.get("dummy", false):
			continue
		w.points[nm] = maxi(0, int(w.points.get(nm, 0)) - w.ap_cost(kind))


## Nobody else has cut it and nobody else is standing by.
static func _alone(w, p: Dictionary, chip: Dictionary) -> bool:
	if chip.get("by", {}).keys().any(func(nm): return nm != p.name):
		return false
	for q in w.S.players.values():
		if q != p and not q.asleep and not q.down and q.pos.distance_to(p.pos) < T.BIG_ALONE:
			return false
	return true


static func _start(w, key: Vector2i, chip: Dictionary, last: String) -> void:
	# a big tree falls to the side of its first cut; a smaller one falls away from whoever cut it
	var side: float = chip.side if chip.size == "big" else -chip.side
	var t: Array = w.map.decor.tree_at(key)
	var nuts: int = w.coconuts_of(t) if not t.is_empty() and w.map.decor.is_palm(t) else 0
	w.S.falls.append({"key": key, "pos": chip.pos, "size": chip.size, "side": side, "kind": t[2] if not t.is_empty() else 0, "t": 0.0, "nuts": nuts})
	w.S.chips.erase(key)
	var worn := payers(chip, last)
	for nm in chip.axes:
		var p: Dictionary = w.S.players.get(nm, {})
		if not p.is_empty():
			if nm in worn:
				wear(w, p, chip.axes[nm], T.TREE_SIZES[chip.size].wear)
			if chip.size != "fallen":
				Sk.earn(w, p, "building", T.XP_FELL)
	if chip.size != "fallen":
		w._fx("fall", chip.pos)


## `uses` off the tool of this kind that `p` carries (the one in hand first).
static func wear(w, p: Dictionary, axe: String, uses: int) -> void:
	var order := [w._sel(p)]
	order.append_array(range(p.slots.size()))
	for i in order:
		if i < 0 or p.slots[i] == null or p.slots[i].type != axe:
			continue
		var it: Dictionary = p.slots[i]
		it["uses"] = int(it.get("uses", T.TOOLS[axe].uses)) - uses
		if it.uses <= 0:
			p.slots[i] = null
			w._emptied(p, i)
			w._tell(p, "Your %s broke." % T.ITEMS[axe].label.to_lower())
		return


static func tick(w, dt: float) -> void:
	for p in w.S.players.values():
		if p.get("fought", 0.0) > 0.0:
			p.fought = maxf(0.0, p.fought - dt)
	for key in w.S.chips.keys():
		w.S.chips[key].left -= dt
		if w.S.chips[key].left <= 0.0:
			w.S.chips.erase(key)   # a cut left alone closes up
	for f in w.S.falls.duplicate():
		f.t += dt
		if f.t >= fall_secs(f.size):
			w.S.falls.erase(f)
			land(w, f, true)


static func fall_secs(size: String) -> float:
	return T.LEAN_SECS + T.FALL_SECS if size == "big" else (0.0 if size == "fallen" else T.SMALL_FALL_SECS)


## The crash: the stump, what lies along the trunk, and (for a big one) whoever stood there.
static func land(w, f: Dictionary, live: bool) -> void:
	var size: String = f.size
	var rule: Dictionary = T.TREE_SIZES[size]
	var t: Array = w.map.decor.tree_at(f.key)
	# the vines still on it come down too: ask before it counts as cut, which takes its spots away
	var vines: int = 0
	if size in ["big", "medium"]:
		var share: float = w._mat_share()
		vines = Vines.spots(w.map.decor, f.key).filter(func(m): return w._spot_ready(Vector2i(m[0]), m[2], share, m[1])).size()
	w.set_cut(f.key, w.S.time, size == "big")
	var foot := Vector2(f.key)
	var drops: Array = []
	for n in rule.logs:
		drops.append("log")
	for n in randi_range(rule.leaves[0], rule.leaves[1]):
		drops.append("palm_leaf")
	if rule.resin and randf() < T.TREE_RESIN_CHANCE:
		drops.append("resin")
	var length: float = {"big": T.FALL_LENGTH, "medium": T.MEDIUM_FALL_LENGTH, "thin_palm": T.THIN_PALM_FALL_LENGTH,
		"thick_palm": T.THICK_PALM_FALL_LENGTH}.get(size, T.SMALL_FALL_LENGTH)
	var s: float = 1.0 if size.ends_with("_palm") or size == "fallen" else w.map.decor.tree_scale(foot)
	length *= s   # a bigger tree reaches further
	var wide: float = T.FALL_WIDTH * 0.42 * s if size == "big" else 12.0
	var log: Array = w.map.decor.circles(t) if size == "fallen" and not t.is_empty() else []
	for i in drops.size():
		var along := lerpf(T.TREE_ROOM * 0.9, length - 10.0, (i + randf()) / drops.size())
		var want := foot + Vector2(f.side * along, randf_range(-wide, wide))
		if not log.is_empty():   # it lies where the trunk lay
			want = log[0][0].lerp(log[-1][0], (i + randf()) / drops.size())
		w.S.ground.append({"id": w.S.next_id, "pos": _free_spot(w, foot, want), "item": w._new_item(drops[i])})
		w.S.next_id += 1
	for i in vines:   # in the heap at the foot
		var want := foot + Vector2(randf_range(-28.0, 28.0), randf_range(8.0, 22.0))
		w.S.ground.append({"id": w.S.next_id, "pos": _free_spot(w, foot, want), "item": w._new_item("vine")})
		w.S.next_id += 1
	if size.ends_with("_palm"):
		_coconuts_fall(w, f, foot, length, live)
	if not live or size != "big":
		return
	w._fx("crash", foot)
	w.noise("fall", foot)
	var hurt: bool = T.TREE_HURT > 0.0 and not w.S.get("trees_safe", false)
	for q in w.S.players.values():
		if q.asleep:
			continue
		var v: Vector2 = q.pos - foot
		if hurt and not q.down and not Traps.tied(q) and not Debug.on(q, "god") \
				and v.x * f.side >= 0.0 and v.x * f.side <= length and absf(v.y) <= T.FALL_WIDTH * 0.5 * s:
			q.hp -= T.TREE_HURT
			q.hurt = T.HURT_FLASH
			q.act = ""
			w.drawing.interrupt(q, "a falling tree")
			w._fx("heavy", q.pos, int(T.TREE_HURT))
			if q.hp <= 0.0:
				w._down(q, {"name": "a falling tree", "peer": 0, "asleep": false})


## Every coconut that still hung comes down where the crown lands and splits: it holds, and gives two halves, or
## the water runs out and only the shell and husk are left.
static func _coconuts_fall(w, f: Dictionary, foot: Vector2, length: float, live: bool) -> void:
	w._set_coco(f.key, {})   # it grows back full
	var spilled := false
	for i in int(f.get("nuts", 0)):
		var lost := spills()
		spilled = spilled or lost
		var want := foot + Vector2(f.side * length * randf_range(0.7, 1.05), randf_range(-32.0, 32.0))
		for kind in (["shell", "husk"] if lost else ["half_coconut", "half_coconut"]):
			var at := _free_spot(w, foot, want + Vector2(randf_range(-9.0, 9.0), randf_range(-6.0, 6.0)))
			w.S.ground.append({"id": w.S.next_id, "pos": at, "item": w._new_item(kind)})
			w.S.next_id += 1
		if lost and live:
			w._fx("splash", want)
	if live and int(f.get("nuts", 0)) > 0:
		w.noise("crack", foot + Vector2(f.side * length, 0.0))


## `want`, or the free ground nearest it that can be walked to from the stump: never water, a build or a trunk.
static func _free_spot(w, foot: Vector2, want: Vector2) -> Vector2:
	for r in 14:
		for i in (1 if r == 0 else 12):
			var p := want + Vector2.from_angle(TAU * i / 12.0) * r * 14.0
			if _free(w, p) and _reached(w, foot, p):
				return p
	return foot + Vector2(0, 30)


static func _free(w, p: Vector2) -> bool:
	if not w.map.walkable(p) or not w.map.inside(p):
		return false
	for e in w.S.builds + w.S.stashes:
		if p.distance_to(e.pos) < 30.0:
			return false
	return true


## No water, rock or wall between the stump and `p`.
static func _reached(w, foot: Vector2, p: Vector2) -> bool:
	var n := ceili(foot.distance_to(p) / 12.0)
	for i in range(1, n + 1):
		var at := foot.lerp(p, float(i) / n)
		if not w.map.walkable_ground(at) or w.map.walled(at):
			return false
	return true


## A save made while trees were coming down: they are down.
static func finish_all(w) -> void:
	for f in w.S.falls.duplicate():
		w.S.falls.erase(f)
		land(w, f, false)


## The test survivor doing the second axe's half: walks to the nearest giant and cuts from the far side of it.
static func dummy_tick(w, d: Dictionary, dt: float) -> void:
	if not d.has("dbg"):
		d["dbg"] = {"ap": true}
	d.input = Vector2.ZERO
	if not d.slots.any(func(it): return it != null and it.type == "stone_axe"):
		d.slots[0] = w._new_item("stone_axe")
	for i in d.slots.size():
		if d.slots[i] != null and d.slots[i].type == "stone_axe":
			d.sel = i
	var tree := {}
	var bd := 1200.0
	for t in w.map.decor.trees_near(d.pos, bd):
		var dist: float = d.pos.distance_to(t.pos) - (400.0 if w.S.chips.has(t.key) else 0.0)   # one already begun first
		if t.size == "big" and dist < bd and not falling(w, t.key):
			bd = dist
			tree = t
	if tree.is_empty():
		return
	var chip: Dictionary = w.S.chips.get(tree.key, {})
	if int(chip.get("by", {}).get(d.name, 0)) >= most(d, "stone_axe", "big"):
		return
	var side := 1.0
	if not chip.is_empty():
		side = -chip.side
	var want: Vector2 = tree.pos + Vector2(side * 62.0, 4.0)
	if d.pos.distance_to(want) > 8.0:
		if signf(d.pos.x - tree.pos.x) != side and absf(d.pos.y - tree.pos.y) < 44.0:
			want = tree.pos + Vector2(signf(d.pos.x - tree.pos.x) * 52.0, 70.0)   # round the front of the trunk
		d.input = (want - d.pos).normalized()
		return
	w._set_aim(d, (tree.pos - d.pos).normalized())
	d["dummy_t"] = maxf(0.0, d.get("dummy_t", 0.0) - dt)
	if d.cs == "" and d.dummy_t <= 0.0:
		d.stam = w.stam_max(d)
		d.dummy_t = 0.9
		w._press_strike(d)
		d.want_strike = false
