extends RefCounted
## Cutting trees down, small and giant. All of it is decided by the host; `w` is the world.
## S.chips: tree (Vector2i of its foot) -> {pos, giant, side, first, by {name: strength}, axes {name: kind}, paid, left}
## S.falls: [{key, pos, giant, side, kind, t, axes}] - trees on their way down
## S.cut:   key -> world time it came down.  S.big: key -> true for the giants among them.
## side is +1 or -1: for chips, the side of the trunk the first cut is on; for a fall, the way the tree goes.

const T = preload("res://scripts/tune.gd")
const Debug = preload("res://scripts/debug.gd")
const Traps = preload("res://scripts/traps.gd")


static func full(giant: bool) -> int:
	return T.GIANT_HITS if giant else T.SMALL_HITS


## The most one survivor can do to a tree.
static func most(p: Dictionary, axe: String, giant: bool) -> int:
	if not giant:
		return T.SMALL_HITS
	if T.TOOLS.get(axe, {}).get("fells_alone", false) or Debug.on(p, "alone"):
		return T.GIANT_HITS
	return T.GIANT_ONE_MOST


static func total(chip: Dictionary) -> int:
	var n := 0
	for nm in chip.by:
		n += int(chip.by[nm])
	return mini(n, full(chip.giant))


static func falling(w, key: Vector2i) -> bool:
	return w.S.falls.any(func(f): return f.key == key)


## The standing tree a swing from `p` would reach: the nearest within the weapon's reach and arc, {} if none.
static func aimed(w, p: Dictionary) -> Dictionary:
	var weapon: Dictionary = w._weapon(p)
	var best := {}
	var bd: float = weapon.reach
	for tree in w.map.decor.trees_near(p.pos, weapon.reach + 30.0):
		var v: Vector2 = tree.pos - p.pos
		var d: float = v.length() - tree.block     # from the bark, not the middle
		if d > bd or not w.map.inside(tree.pos) or falling(w, tree.key):
			continue
		if d > 8.0 and absf(p.aim.angle_to(v)) > deg_to_rad(weapon.arc) * 0.5:
			continue
		bd = d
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
	var mine := int(chip.get("by", {}).get(p.name, 0))
	var cap := most(p, axe, tree.giant)
	if mine >= cap:
		w._tell(p, "Needs a second axe")
		w._fx("bounce", tree.pos)
		return true
	if chip.is_empty() or not p.name in chip.paid:
		var kind := "chop_giant" if tree.giant else "chop"
		if not w._can_pay(p, kind):
			return true
		if not Debug.on(p, "ap") and not p.get("dummy", false):
			w.points[p.name] = int(w.points.get(p.name, 0)) - w.ap_cost(kind)
	if chip.is_empty():
		var side := signf(p.pos.x - tree.pos.x)
		if side == 0.0:
			side = -signf(p.face)
		chip = {"pos": tree.pos, "giant": tree.giant, "side": side, "first": p.name, "by": {}, "axes": {}, "paid": [], "left": 0.0}
		w.S.chips[key] = chip
	if not p.name in chip.paid:
		chip.paid.append(p.name)
		for q in w.S.players.values():
			if q.name != p.name and q.pos.distance_to(tree.pos) <= T.CHOP_NOISE_RANGE:
				w._tell(q, "You hear chopping nearby...")
	chip.by[p.name] = mini(cap, mine + int(T.TOOLS[axe].cut))
	chip.axes[p.name] = axe
	chip.left = T.CUT_HEAL_SECS
	w._fx("chop", tree.pos)
	if total(chip) >= full(tree.giant):
		_start(w, key, chip)
	return true


static func _start(w, key: Vector2i, chip: Dictionary) -> void:
	# a giant falls to the side of its first cut; a small tree falls away from whoever cut it
	var side: float = chip.side if chip.giant else -chip.side
	w.S.falls.append({"key": key, "pos": chip.pos, "giant": chip.giant, "side": side,
		"kind": w.map.decor.species_at(key) if chip.giant else 0, "t": 0.0})
	w.S.chips.erase(key)
	var uses: int = T.GIANT_WEAR if chip.giant else 1
	for nm in chip.axes:
		var p: Dictionary = w.S.players.get(nm, {})
		if not p.is_empty():
			_wear(w, p, chip.axes[nm], uses)
	w._fx("fall", chip.pos)


## `uses` off the axe of this kind that `p` carries (the one in hand first).
static func _wear(w, p: Dictionary, axe: String, uses: int) -> void:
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
		if f.t >= (T.LEAN_SECS + T.FALL_SECS if f.giant else T.SMALL_FALL_SECS):
			w.S.falls.erase(f)
			land(w, f, true)


## The crash: the stump, what lies along the trunk, and (for a giant) whoever stood there.
static func land(w, f: Dictionary, live: bool) -> void:
	w.set_cut(f.key, w.S.time, f.giant)
	var foot := Vector2(f.key)
	var drops: Array = []
	for n in (T.GIANT_LOGS if f.giant else T.TREE_LOGS):
		drops.append("log")
	for n in randi_range(T.TREE_LEAVES[0], T.TREE_LEAVES[1]):
		drops.append("palm_leaf")
	if not f.giant and randf() < T.TREE_RESIN_CHANCE:
		drops.append("resin")
	var length: float = T.FALL_LENGTH if f.giant else T.SMALL_FALL_LENGTH
	var wide: float = T.FALL_WIDTH * 0.42 if f.giant else 12.0
	for i in drops.size():
		var along := lerpf(T.TREE_ROOM * 0.8, length - 10.0, (i + randf()) / drops.size())
		var want := foot + Vector2(f.side * along, randf_range(-wide, wide))
		w.S.ground.append({"id": w.S.next_id, "pos": _free_spot(w, foot, want), "item": w._new_item(drops[i])})
		w.S.next_id += 1
	if not live or not f.giant:
		return
	w._fx("crash", foot)
	var hurt: bool = T.TREE_HURT > 0.0 and not w.S.get("trees_safe", false)
	for q in w.S.players.values():
		if q.asleep:
			continue
		var v: Vector2 = q.pos - foot
		if hurt and not q.down and not Traps.tied(q) and not Debug.on(q, "god") \
				and v.x * f.side >= 0.0 and v.x * f.side <= T.FALL_LENGTH and absf(v.y) <= T.FALL_WIDTH * 0.5:
			q.hp -= T.TREE_HURT
			q.hurt = T.HURT_FLASH
			q.act = ""
			w.drawing.interrupt(q, "a falling tree")
			w._fx("heavy", q.pos, int(T.TREE_HURT))
			if q.hp <= 0.0:
				w._down(q, {"name": "a falling tree", "peer": 0, "asleep": false})
		var to: Vector2 = foot - q.pos
		if to.length() <= T.FALL_HEARD:
			var where := ""
			if to.length() > 240.0:
				const WAYS := ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"]
				where = " to the " + WAYS[posmod(roundi(to.angle() / (PI / 4.0)), 8)]
			w._tell(q, "A giant tree fell%s" % where)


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
		if t.giant and dist < bd and not falling(w, t.key):
			bd = dist
			tree = t
	if tree.is_empty():
		return
	var chip: Dictionary = w.S.chips.get(tree.key, {})
	if int(chip.get("by", {}).get(d.name, 0)) >= most(d, "stone_axe", true):
		return
	var side := 1.0
	if not chip.is_empty():
		side = -chip.side
	var want: Vector2 = tree.pos + Vector2(side * 52.0, 4.0)
	if d.pos.distance_to(want) > 8.0:
		if signf(d.pos.x - tree.pos.x) != side and absf(d.pos.y - tree.pos.y) < 44.0:
			want = tree.pos + Vector2(signf(d.pos.x - tree.pos.x) * 40.0, 60.0)   # round the front of the trunk
		d.input = (want - d.pos).normalized()
		return
	w._set_aim(d, (tree.pos - d.pos).normalized())
	d["dummy_t"] = maxf(0.0, d.get("dummy_t", 0.0) - dt)
	if d.cs == "" and d.dummy_t <= 0.0:
		d.stam = T.STAM_MAX
		d.dummy_t = 0.9
		w._press_strike(d)
		d.want_strike = false
