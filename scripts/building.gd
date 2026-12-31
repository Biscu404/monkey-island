extends RefCounted
## The new building system (experimental): a frame, what is put on it decides what it becomes, and improvements on
## finished things. Switched by S.building ("old"/"new", F1, World). The host decides; clients use the same checks
## for their hints and pictures. The tables are T.FITS and T.GROUPS.

const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Fire = preload("res://scripts/fire.gd")
const Craft = preload("res://scripts/craft.gd")
const Debug = preload("res://scripts/debug.gd")
const Art = preload("res://scripts/art.gd")
const Animals = preload("res://scripts/animals.gd")
const Stockpile = preload("res://scripts/stockpile.gd")
const Gate = preload("res://scripts/gate.gd")
const Roof = preload("res://scripts/roof.gd")
const Damage = preload("res://scripts/damage.gd")
const Improve = preload("res://scripts/improvements.gd")

static var fits: Array = T.FITS   # tests add a row to try the improvement places


static func on(w) -> bool:
	return w.S.get("building", "old") == "new"


## May a new outline of `kind` be put down with the switch where it is? What is already there is never touched.
static func offered(w, kind: String) -> bool:
	if kind in ["stone_wall", Gate.KIND]:
		return false   # only ever grows out of a frame (or a leaf wall)
	if kind in ["frame", Stockpile.KIND, Roof.KIND] or kind in T.WHEEL_NEW_HOME:
		return on(w)
	if kind in ["leaf_wall", "log_wall"]:
		return not on(w)
	return true


## Things that sit on the wall squares: walls, and the frame they grow from.
static func on_grid(kind: String) -> bool:
	var def := Craft.def(kind)
	return def.has("wall") or def.has("grid")


static func fit(id: String) -> Dictionary:
	for f in fits:
		if f.id == id:
			return f
	return {}


# --- needs that take one of several materials ---------------------------------------

## "palm leaf", or "vine or fibre" for a group.
static func word(k: String) -> String:
	return str(T.GROUPS[k].label if T.GROUPS.has(k) else T.ITEMS[k].label).to_lower()


## The key of `need` that `item` would count towards: itself, or a group it belongs to. "" if neither.
static func need_key(need: Dictionary, item: String) -> String:
	if need.get(item, 0) > 0:
		return item
	for g in T.GROUPS:
		if need.get(g, 0) > 0 and item in T.GROUPS[g].items:
			return g
	return ""


## One `item` goes in. A group turns into the real thing at once, so what is built always says what is in it.
static func take(cost: Dictionary, need: Dictionary, item: String) -> void:
	var k := need_key(need, item)
	need[k] -= 1
	if k == item:
		return
	cost[k] -= 1
	if cost[k] <= 0:
		cost.erase(k)
		need.erase(k)
	cost[item] = cost.get(item, 0) + 1
	need[item] = need.get(item, 0)


# --- what E does --------------------------------------------------------------------

## The row `item` would start on finished build `b` for `p`, or {}. Only the owner replaces something.
static func starts(w, p: Dictionary, b: Dictionary, item: String) -> Dictionary:
	if not on(w) or not b.done or b.has("fit") or Fire.burning(b):
		return {}
	for f in fits:
		if not (b.kind in f.on and item in f.start):
			continue
		var replaces: bool = b.kind != "frame" if f.has("into") else b.get("fits", {}).has(f.place)
		if replaces and (b.owner != p.name or b.get("fits", {}).get(f.get("place", ""), "") == f.id):
			continue
		return f
	return {}


## What E would do at this build with what `p` carries: {act, slot}, with "fit" when it would start something and
## "pile" when the part comes out of that stockpile, or {} for nothing.
static func use(w, p: Dictionary, b: Dictionary) -> Dictionary:
	if not b.done:
		var i: int = w._slot_with(p, func(k): return Craft.fits(w, b, k) != "")
		if i >= 0:
			return {"act": "add", "slot": i}
		return _from_pile(w, p, b, func(k): return Craft.fits(w, b, k) != "")
	if b.kind == Stockpile.KIND:
		return Stockpile.use(w, p, b)
	var waiting: bool = b.has("fit") and not Fire.burning(b)
	var wanted := func(k): return need_key(b.fit.need, k) != ""
	if waiting:   # once started, any slot counts
		var i: int = w._slot_with(p, wanted)
		if i >= 0:
			return {"act": "add", "slot": i}
		if b.kind != "campfire":   # there, cooking what you hold comes first
			var drawn := _from_pile(w, p, b, wanted)
			if not drawn.is_empty():
				return drawn
	var mend := Damage.repair_use(w, p, b)
	if not mend.is_empty():
		return mend
	if b.kind == "crafting_table":
		return {}
	if b.kind == "snare":
		return Animals.snare_use(w, p, b)
	var first := Improve.use_first(w, p, b)
	if not first.is_empty():
		return first
	var sel: int = w._sel(p)   # only the selected thing starts something, so nothing is used up by accident
	var row := {} if sel < 0 or p.slots[sel] == null else starts(w, p, b, p.slots[sel].type)
	# clay keeps its old work on a wall and starts the daub with it; stone and tie at a campfire go before a
	# branch or a fish in the other hand
	if row.get("id", "") in ["daub", "hearth", "spit"]:
		return {"act": "add", "slot": sel, "fit": row.id}
	var u := Fire.use(w, p, b)
	if not u.is_empty():
		return u
	if waiting and b.kind == "campfire":
		var drawn := _from_pile(w, p, b, wanted)
		if not drawn.is_empty():
			return drawn
	if not row.is_empty():
		return {"act": "add", "slot": sel, "fit": row.id}
	var shelf := Improve.use_shelf(w, p, b)
	if not shelf.is_empty():
		return shelf
	return Gate.use(w, p, b) if b.kind == Gate.KIND else {}


static func _from_pile(w, p: Dictionary, b: Dictionary, wanted: Callable) -> Dictionary:
	var pile := Stockpile.source(w, p, b, wanted)
	return {} if pile.is_empty() else {"act": "add", "slot": -1, "pile": pile.id}


## The item `u` would put in: from a slot, or the top of a stockpile.
static func part(w, p: Dictionary, u: Dictionary) -> Dictionary:
	return w._find_by_id(w.S.builds, u.pile).items.back() if u.has("pile") else p.slots[u.slot]


## ...and that item is gone from where it was.
static func spend(w, p: Dictionary, u: Dictionary) -> void:
	if u.has("pile"):
		w._find_by_id(w.S.builds, u.pile).items.pop_back()
		return
	p.slots[u.slot] = null
	w._emptied(p, u.slot)


# --- putting a part in --------------------------------------------------------------

## The part `u` points at goes onto finished build `b`: into what is started there, or starting it.
static func add(w, p: Dictionary, b: Dictionary, u: Dictionary) -> void:
	var thing := part(w, p, u)
	var item: String = thing.type
	var started: bool = b.has("fit")
	var row := fit(b.fit.id) if started else starts(w, p, b, item)
	if row.is_empty():
		return
	var f: Dictionary = b.fit if started else {"id": row.id, "cost": row.parts.duplicate(), "need": row.parts.duplicate(),
		"parts": [], "paid": 0, "by": p.name}
	var left := 0
	for k in f.need:
		left += f.need[k]
	if left == 1 and row.has("into") and not w._is_wall(b.kind) and w._is_wall(row.into) and w._someone_in(b.pos):
		w._tell(p, "Someone is standing there.")
		return
	if not started:
		if row.id == "shelf" and b.get("fits", {}).get("hook", "") != "shelf" and Improve.shelves(w, b.owner) >= T.SHELF_EACH:
			w._tell(p, "%d shelves each is the most." % T.SHELF_EACH)
			return
		var cost := 0 if not w.S.ap_on or Debug.on(p, "free") or Debug.on(p, "ap") else int(row.points)
		if cost > int(w.points.get(p.name, 0)):
			w._tell(p, "Not enough points: that costs %d, you have %d." % [cost, int(w.points.get(p.name, 0))])
			return
		if cost > 0:
			w.points[p.name] -= cost
		f.paid = cost
		b["fit"] = f
		if row.id == "daub":   # the clay alone works at once, as it always has
			b["clay"] = w.S.time + T.CLAY_DAYS * T.DAY
	take(f.cost, f.need, item)
	f.parts.append(thing)
	spend(w, p, u)
	if b.owner != p.name and int(row.points) > 0:   # a free one gives no XP, or two friends could farm it
		Sk.earn(w, p, "building", T.XP_PART)
	if left == 1:
		_complete(w, b, row)


static func _complete(w, b: Dictionary, row: Dictionary) -> void:
	var f: Dictionary = b.fit
	b.erase("fit")
	if row.has("into"):
		if b.kind == "leaf_wall":   # the branches stay as the frame; the old leaves and ties drop beside it
			var kept := {"branch": b.cost.get("branch", 0)}
			for place in b.get("fit_cost", {}):
				for k in b.fit_cost[place]:
					kept[k] = kept.get(k, 0) + b.fit_cost[place][k]
			for k in b.cost.keys():
				_drop(w, b.pos, k, b.cost[k] - kept.get(k, 0))
				b.cost[k] = kept.get(k, 0)
				if b.cost[k] <= 0:
					b.cost.erase(k)
		for place in b.get("fits", {}).keys():   # what doesn't go on the new kind comes off
			if not row.into in fit(b.fits[place]).on:
				_take_off(w, b, place)
		b.kind = row.into
		b.erase("hurt")
	else:
		if not b.has("fits"):
			b["fits"] = {}
			b["fit_cost"] = {}
		if b.fits.has(row.place):   # a new one in the same place replaces the old one
			_take_off(w, b, row.place)
		b.fits[row.place] = row.id
		b.fit_cost[row.place] = f.cost.duplicate()
	for k in f.cost:
		b.cost[k] = b.cost.get(k, 0) + f.cost[k]
	b.need = {}
	if w._is_wall(b.kind):
		w._index_walls()
	if int(row.points) > 0:
		Sk.earn(w, w.S.players.get(b.owner, {}), "building", T.XP_BUILD_POINT * int(row.points))
	if row.has("into"):
		w._tell_all("%s's %s is finished." % [b.owner, Craft.label(b.kind).to_lower()])


## The finished improvement in `place` comes off: its parts and what was on it drop.
static func _take_off(w, b: Dictionary, place: String) -> void:
	Improve.removed(w, b, b.fits[place])
	var old: Dictionary = b.fit_cost[place]
	for k in old:
		_drop(w, b.pos, k, old[k])
		b.cost[k] -= old[k]
		if b.cost[k] <= 0:
			b.cost.erase(k)
	b.fits.erase(place)
	b.fit_cost.erase(place)


static func _drop(w, at: Vector2, kind: String, n: int) -> void:
	for i in n:
		w._drop_at(at, w._new_item(kind))


## What has been started on `b` and can be taken off again by `p` with X, before the build itself.
static func removable(p: Dictionary, b: Dictionary) -> bool:
	return b.get("done", false) and b.has("fit") and p.name in [b.fit.by, b.owner]


## A started improvement goes away: its parts drop and whoever paid gets the points back.
static func call_off(w, b: Dictionary) -> void:
	var f: Dictionary = b.fit
	b.erase("fit")
	Improve.removed(w, b, "daub" if f.id == "daub" else "")
	for it in f.parts:
		w._drop_at(b.pos, it)
	if int(f.paid) > 0 and w.points.has(f.by):
		w.points[f.by] += int(f.paid)


## What the unfinished thing on `b` is called: the outline itself, or what has been started on it.
static func started_label(b: Dictionary) -> String:
	var row := fit(b.fit.id)
	return Craft.label(row.into) if row.has("into") else str(row.id).replace("_", " ").capitalize()


# --- pictures (stand-ins until the Aseprite drawings are in) ------------------------

## The parts of a started wall over whatever it stands on.
static func draw_started(ci: CanvasItem, b: Dictionary) -> void:
	var row := fit(b.fit.id)
	if not row.has("into"):
		Improve.draw_started(ci, b, row)
		return
	var cost: Dictionary = b.fit.cost
	var need: Dictionary = b.fit.need
	if row.into == "stone_wall":
		Art.stone_wall(ci, Vector2.ZERO, Color(1, 1, 1, 0.3), int(cost.stone - need.stone), int(cost.clay - need.clay))
		return
	if row.into == Gate.KIND:
		Art.gate_parts(ci, Vector2.ZERO, Color.WHITE, int(cost.plank - need.plank), int(cost.rope - need.rope))
		return
	Art.build_layer(ci, Vector2.ZERO, row.into, row.into + "_outline", Color(1, 1, 1, 0.6))
	var shown := cost.duplicate()
	var missing := need.duplicate()
	if shown.has("fibre"):   # no picture of its own: it ties like a vine
		shown["vine"] = shown.fibre
		missing["vine"] = missing.fibre
	for part in Art.part_files(row.into, shown, missing):
		Art.build_layer(ci, Vector2.ZERO, row.into, part)


## Small pale pictures of what a started thing would still take, only of materials you have held.
static func draw_wanted(ci: CanvasItem, at: Vector2, me: Dictionary, b: Dictionary) -> void:
	var wanted: Array = []
	var known: Dictionary = me.get("known", {})
	for k in b.fit.need:
		for n in int(b.fit.need[k]):
			var options: Array = T.GROUPS[k].items if T.GROUPS.has(k) else [k]
			var seen := options.filter(func(item): return known.has(item))
			if not seen.is_empty():
				wanted.append(seen[0])
	if wanted.is_empty():
		return
	var half := wanted.size() * 8.0 + 4.0   # on a sign of their own, so they never look like part of a wall behind
	Art.round_rect(ci, Rect2(at + Vector2(-half, -9.0), Vector2(half * 2.0, 18.0)), Color("4f3624"), 4, Color("241811"), 1)
	for i in wanted.size():
		Art.item(ci, at + Vector2((i - (wanted.size() - 1) / 2.0) * 16.0, 0), wanted[i], 0.7)
