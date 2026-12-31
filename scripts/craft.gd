extends RefCounted
## One way to make things. Everything is picked on the wheel (B), put down as a yellow blueprint and filled part
## by part with E (world.gd). Planks and rope are the exception: they are made on the crafting table, through its
## menu. Also: what a survivor has discovered, for the wheel.
## The host decides; clients use the same checks to draw menus and hints. Recipes are in tune.gd.

const T = preload("res://scripts/tune.gd")
const Sk = preload("res://scripts/skills.gd")
const Debug = preload("res://scripts/debug.gd")
const Building = preload("res://scripts/building.gd")
const Workshop = preload("res://scripts/workshop.gd")


# --- recipes --------------------------------------------------------------------

## A building (today's or one of the new system's), not a recipe.
static func is_build(id: String) -> bool:
	return T.BUILDS.has(id) or T.NEW_BUILDS.has(id)


## A building's own line in tune.gd.
static func build_def(id: String) -> Dictionary:
	return T.BUILDS[id] if T.BUILDS.has(id) else T.NEW_BUILDS[id]

## The wheel's groups as this island has it: with the new building system the frame stands in for the walls.
static func wheel(w) -> Array:
	if w.S.get("building", "old") != "new":
		return T.WHEEL
	var out: Array = T.WHEEL.map(func(g): return {"name": g.name, "ids": T.WHEEL_NEW_BUILDING} if g.name == "Building" else g)
	out.insert(3, {"name": "Home", "ids": T.WHEEL_NEW_HOME})
	return out

## The recipe called `id`, or {}.
static func recipe(id: String) -> Dictionary:
	for r in T.RECIPES:
		if r.id == id:
			return r
	return {}


## Everything that goes into `id` (a recipe or a building) at this island's prices.
static func parts(w, id: String) -> Dictionary:
	if id == Workshop.MEND:   # any worn tool and its piece: workshop.gd says which
		return {}
	if id in Workshop.BENCH:
		return Building.fit(id).parts
	if id == "plant":   # on the wheel, but not a thing: it takes what you hold (plants.gd)
		return {}
	if w.S.get("prices", "A") == "B" and T.PRICES_B.has(id):
		return T.PRICES_B[id]
	if is_build(id):
		return build_def(id).cost
	return recipe(id).parts


## The thing a recipe or building gives, for its name and picture.
static func makes(id: String) -> String:
	return id if is_build(id) or Workshop.is_card(id) else recipe(id).makes


static func label(id: String) -> String:
	if id == "plant":
		return "Plant"
	if Workshop.is_card(id):
		return Workshop.LABELS[id]
	if is_build(id):
		return build_def(id).label
	var r := recipe(id)
	return r.get("label", T.ITEMS[r.makes].label)


## "table" or "ground": where `id` is put together.
static func place_of(id: String) -> String:
	return "ground" if is_build(id) else recipe(id).at


## What world.gd needs to know about a blueprint of `id`: a building's own line in tune.gd, or for a small thing
## the same fields with nothing special in them.
static func def(id: String) -> Dictionary:
	if is_build(id):
		return build_def(id)
	return {"label": label(id), "gap": T.ITEM_BLUEPRINT_GAP, "breakable": false, "item": true}


## Action points `id` costs: paid when its blueprint is placed, or when the table finishes it.
static func points(w, id: String) -> int:
	if not w.S.ap_on:
		return 0
	if id == "plant":
		return int(T.AP_COSTS.plant)
	if id in Workshop.BENCH:
		return int(Building.fit(id).points)
	return int(build_def(id).points) if is_build(id) else int(recipe(id).get("points", 0))


## Every id that makes the same thing as `id` (the three kinds of tinder), `id` included.
static func variants(id: String) -> Array:
	if is_build(id) or id == "plant":
		return [id]
	var out: Array = []
	for r in T.RECIPES:
		if r.makes == recipe(id).makes and r.get("onto", "") == recipe(id).get("onto", ""):
			out.append(r.id)
	return out


## Every recipe and building there is.
static func all_ids() -> Array:
	var out: Array = T.RECIPES.map(func(r): return r.id)
	out.append_array(T.BUILDS.keys())
	return out


static func table_ids() -> Array:
	return T.RECIPES.filter(func(r): return r.at == "table").map(func(r): return r.id)


## "2 fibre": parts and how many of each.
static func need_text(need: Dictionary) -> String:
	var out: Array = []
	for k in need:
		if need[k] > 0:
			out.append("%d %s" % [need[k], Building.word(k)])
	return ", ".join(out)


# --- discovery ------------------------------------------------------------------

## Does this survivor see `id` on the wheel? The starters always; anything else once one of its parts has been held.
static func discovered(w, p: Dictionary, id: String) -> bool:
	if Debug.on(p, "free") or T.STARTERS.has(id) or id == "plant" or id == Workshop.MEND:
		return true
	if id in Workshop.BENCH:
		return parts(w, id).keys().any(func(k): return p.get("known", {}).has(k))
	var made: Dictionary = p.get("made", {})
	var known: Dictionary = p.get("known", {})
	return variants(id).any(func(v): return made.has(v) or parts(w, v).keys().any(func(k): return known.has(k)))


## Remembers what is in `p`'s hands, and says so when that puts something new on the wheel.
static func notice(w, p: Dictionary, quiet := false) -> void:
	if not p.has("known"):
		p["known"] = {}
		p["made"] = {}
	var fresh: Array = []
	for it in p.slots:
		if it != null and not p.known.has(it.type):
			fresh.append(it.type)
	if fresh.is_empty():
		return
	var before := (all_ids() + T.NEW_BUILDS.keys()).filter(func(id): return discovered(w, p, id))
	for k in fresh:
		p.known[k] = true
	if quiet:
		return
	Sk.earn(w, p, "foraging", T.XP_NEW_ITEM * fresh.reduce(func(a, k): return a if k in a else a + [k], []).size(), "", true)
	var new_names: Array = []
	for id in (all_ids() + T.NEW_BUILDS.keys()).filter(func(x): return Building.offered(w, x)):
		var word: String = label(id).to_lower()
		if discovered(w, p, id) and not before.has(id) and not before.any(func(b): return label(b).to_lower() == word) and not new_names.has(word):
			new_names.append(word)
	var at_table := table_ids().map(func(id): return label(id).to_lower())
	var on_table := new_names.filter(func(word): return at_table.has(word))
	var on_wheel := new_names.filter(func(word): return not at_table.has(word))
	if on_wheel.size() > 3:
		w._tell(p, "%d new things on your wheel." % on_wheel.size())
	elif not on_wheel.is_empty():
		w._tell(p, "New on your wheel: %s." % ", ".join(on_wheel))
	if not on_table.is_empty():
		w._tell(p, "New at the crafting table: %s." % ", ".join(on_table))


static func made(w, p: Dictionary, id: String) -> void:
	if not p.has("made"):
		notice(w, p, true)
	p.made[id] = true


# --- blueprints of small things, on the ground -------------------------------------

## The recipe a blueprint would turn into if `item` went in: its own id if it takes it, a sibling recipe (tinder
## from grass instead of husk) if that one takes it and everything already in, else "".
static func fits(w, b: Dictionary, item: String) -> String:
	if Building.need_key(b.need, item) != "":
		return b.kind
	if b.done or is_build(b.kind):
		return ""
	var as_item := item
	var have: Dictionary = b.cost
	var left: Dictionary = b.need
	if takes_knife(b.kind):   # think of the knife as the stone it stands for
		have = _renamed(b.cost, KNIFE, "stone")
		left = _renamed(b.need, KNIFE, "stone")
		if item == KNIFE:
			as_item = "stone"
		if left.get(as_item, 0) > 0:
			return b.kind
	for id in variants(b.kind):
		var cost := parts(w, id)
		if cost.get(as_item, 0) > have.get(as_item, 0) - left.get(as_item, 0) and have.keys().all(func(k): return cost.get(k, 0) >= have[k] - left.get(k, 0)):
			return id
	return ""


const KNIFE := "flint_knife"


## Tinder: a knife does for the stone, and comes back the same.
static func takes_knife(id: String) -> bool:
	return not is_build(id) and recipe(id).get("knife", false)


static func _renamed(d: Dictionary, from: String, to: String) -> Dictionary:
	if not d.has(from):
		return d
	var out := d.duplicate()
	out[to] = out[from]
	out.erase(from)
	return out


## Makes `b` ready to take `item`, switching to the sibling recipe if that is what `item` belongs to.
static func adapt(w, b: Dictionary, item: String) -> void:
	var id := fits(w, b, item)
	if id == "" or parts(w, id).keys().any(func(k): return T.GROUPS.has(k)):   # a bed: its stuffing has already turned into what went in
		return
	var knife: bool = takes_knife(b.kind) and (item == KNIFE or b.cost.has(KNIFE))
	if knife:
		b.cost = _renamed(b.cost, KNIFE, "stone")
		b.need = _renamed(b.need, KNIFE, "stone")
	var cost: Dictionary = parts(w, id).duplicate()
	var need: Dictionary = cost.duplicate()
	for k in b.cost:
		var put_in: int = b.cost[k] - b.need.get(k, 0)
		if put_in > 0:
			need[k] -= put_in
	b.kind = id
	b.cost = _renamed(cost, "stone", KNIFE) if knife else cost
	b.need = _renamed(need, "stone", KNIFE) if knife else need


## The last part went in: the thing is made. It goes into `p`'s hands, and so does the tool that was only used.
static func finish(w, p: Dictionary, b: Dictionary) -> void:
	w.S.builds.erase(b)
	var r := recipe(b.kind)
	if r.has("onto"):
		_tie_on(w, p, b, r)
		return
	var born: float = w.S.time
	for it in b.get("parts", []):
		if T.ITEMS[it.type].spoil_days > 0.0:
			born = minf(born, it.born)
	var out: Array = []
	for n in int(r.get("count", 1)):
		var it: Dictionary = w._new_item(r.makes)
		if r.has("color"):
			it["color"] = r.color
		if T.ITEMS[r.makes].spoil_days > 0.0:
			it.born = born   # cracking a coconut doesn't make it keep longer
		out.append(it)
	var tools: Array = b.get("parts", []).filter(func(it): return it.type == r.get("keep", "") or it.type == KNIFE and r.get("knife", false))
	var spare: Dictionary = Sk.crafted(w, b.get("owner", p.name), r, out, b.get("parts", []).filter(func(it): return not tools.has(it)))
	for it in tools:
		out.insert(1, it)   # your stone, knife or flint comes back, ahead of a second half
	if not spare.is_empty():
		out.append(spare)
	for it in out:
		var slot: int = w._free_slot(p)
		if slot < 0:
			w._drop_at(p.pos, it)
		else:
			p.slots[slot] = it
			if it == out[0]:
				p.sel = slot
	made(w, p, b.kind)
	notice(w, p)
	w._tell(p, "Made: %s." % T.ITEMS[r.makes].label.to_lower())


## Something tied onto a tool: the tool that went in comes back, a little more than it was.
static func _tie_on(w, p: Dictionary, b: Dictionary, r: Dictionary) -> void:
	for it in b.get("parts", []):
		if it.type != r.onto:
			continue
		if r.id in ["rod_lure", "rod_lure_tail"]:
			it["lure"] = T.LURE_CASTS
		var slot: int = w._free_slot(p)
		if slot < 0:
			w._drop_at(p.pos, it)
		else:
			p.slots[slot] = it
			p.sel = slot
	made(w, p, b.kind)
	var spare: Dictionary = Sk.crafted(w, b.get("owner", p.name), r, [], b.get("parts", []))
	if not spare.is_empty():
		w._drop_at(p.pos, spare)
	w._tell(p, "Made: %s." % label(b.kind).to_lower())


# --- the crafting table -----------------------------------------------------------
# What lies on a table is b.on; what it has made and nobody has picked up yet is b.ready. Anyone may use both.

static func _counts(items: Array) -> Dictionary:
	var out := {}
	for it in items:
		out[it.type] = out.get(it.type, 0) + 1
	return out


## The card the things on this table are on the way to, or "". The one they were put there for wins: stone alone
## could be a stone axe, a stone pickaxe, a whetstone or a mending.
static func table_plan(w, b: Dictionary) -> String:
	var items: Array = b.get("on", [])
	if items.is_empty():
		return ""
	for id in [b.get("plan", "")] + table_ids():
		if id != "" and _holds(w, id, items):
			return id
	return ""


static func _holds(w, id: String, items: Array) -> bool:
	if id == Workshop.MEND:
		return Workshop.mend_holds(items)
	var need := parts(w, id)
	var have := _counts(items)
	return have.keys().all(func(k): return need.get(k, 0) >= have[k])


## Why slot `i` can't go on this table towards `id`, or "" if it can.
static func put_error(w, p: Dictionary, b: Dictionary, i: int, id: String) -> String:
	if i < 0 or i >= p.slots.size() or p.slots[i] == null:
		return "That slot is empty."
	if not Workshop.cards(w, b).has(id):
		return "The table can't make that."
	if not b.get("ready", []).is_empty():
		return "Pick up what is on the table first."
	var on: Array = b.get("on", [])
	if not on.is_empty() and table_plan(w, b) != id:
		return "Finish the %s first, or take it back." % label(table_plan(w, b)).to_lower()
	var kind: String = p.slots[i].type
	if id == Workshop.MEND:
		return Workshop.mend_error(p.slots[i], on) if Building.on(w) else "Mending is off."
	if parts(w, id).get(kind, 0) <= _counts(on).get(kind, 0):
		return "%s doesn't need %s." % [label(id), T.ITEMS[kind].label.to_lower()]
	return ""


## The slot E would put on the table for `id`: the selected one if it fits, else any that does. -1 if none.
static func put_slot(w, p: Dictionary, b: Dictionary, id: String) -> int:
	for i in [w._sel(p)] + range(p.slots.size()):
		if i >= 0 and put_error(w, p, b, i, id) == "":
			return i
	return -1


## A "put", "takeback" or "pickup" at this table that ran its full time. `arg`: {slot, recipe, n}.
static func table_finish(w, p: Dictionary, b: Dictionary, act: String, arg: Dictionary) -> void:
	var on: Array = b.get("on", [])
	var ready: Array = b.get("ready", [])
	if act == "takeback" or act == "pickup":
		var list: Array = on if act == "takeback" else ready
		var n: int = arg.get("n", -1)
		var free: int = w._free_slot(p)
		if n < 0 or n >= list.size():
			w._tell(p, "Someone got there first.")
		elif free < 0:
			w._tell(p, "Your hands are full.")
		else:
			p.slots[free] = list.pop_at(n)
			p.sel = free
			if on.is_empty():
				b.erase("plan")
			notice(w, p)
		return
	var i: int = arg.get("slot", -1)
	var id: String = arg.get("recipe", "")
	var why := put_error(w, p, b, i, id)
	if why != "":
		w._tell(p, why)
		return
	var all: Array = on + [p.slots[i]]
	var full: bool
	if id == Workshop.MEND:
		full = all.size() == 2
	else:
		var need := parts(w, id)
		var have := _counts(all)
		full = need.keys().all(func(k): return have.get(k, 0) >= need[k])
	var cost := 0 if Debug.on(p, "ap") or Debug.on(p, "free") else points(w, id)
	if full and cost > int(w.points.get(p.name, 0)):
		w._tell(p, "Not enough points: that costs %d, you have %d." % [cost, int(w.points.get(p.name, 0))])
		return
	p.slots[i] = null
	w._emptied(p, i)
	if not full:
		b["on"] = all
		b["plan"] = id
		return
	if cost > 0:
		w.points[p.name] -= cost
	b["on"] = []
	b.erase("plan")
	if id in Workshop.BENCH:
		Workshop.build(w, p, b, id, all)
		return
	if id == Workshop.MEND:
		ready.append(Workshop.mend(all))
		b["ready"] = ready
		return
	var r := recipe(id)
	var out: Array = []
	for n in Workshop.count(b, id):
		out.append(w._new_item(r.makes))
	var spare: Dictionary = Sk.crafted(w, p.name, r, out, all)
	ready.append_array(out)
	if not spare.is_empty():
		ready.append(spare)
	b["ready"] = ready
	made(w, p, id)


# --- saves from the dragging system ------------------------------------------------

## A half-made thing in a hand, a stash or on the ground is turned back into its parts, and the points come back.
static func unmake_old(w) -> void:
	for b in w.S.builds:
		if b.done or b.has("quantity"):
			continue
		# the same material taken twice: the extra one comes back
		for k in b.need:
			while b.need[k] < 0:
				var extra: Array = b.get("parts", []).filter(func(it): return it.type == k)
				var back: Dictionary = extra.back() if not extra.is_empty() else w._new_item(k)
				b.get("parts", []).erase(back)
				w._drop_at(b.pos, back)
				b.need[k] += 1
		# a campfire from when it took dry grass: the grass comes back, and it needs only wood and stone
		if b.kind == "campfire" and b.get("cost", {}).has("dry_grass"):
			for n in int(b.cost.dry_grass) - int(b.need.get("dry_grass", 0)):
				w._drop_at(b.pos, w._new_item("dry_grass"))
			b.cost.erase("dry_grass")
			b.need.erase("dry_grass")
			if b.has("parts"):
				b["parts"] = b.parts.filter(func(it): return it.type != "dry_grass")
			if b.need.values().all(func(n): return n <= 0):
				b.done = true
				b.erase("parts")
				b.fuel = b.cost.branch * T.FUEL.branch
				b.out = true
	# batch blueprints: what was put in comes back onto the ground, and the points that were not used up
	for b in w.S.builds.duplicate():
		if not b.has("quantity"):
			continue
		for part in b.get("stock", []):
			w._drop_at(b.pos, part)
		if w.points.has(b.owner):
			w.points[b.owner] += int(b.get("paid", 0))
		w.S.builds.erase(b)
	for p in w.S.players.values():
		for i in p.slots.size():
			var half = p.slots[i]
			if half == null or half.type != "unfinished":
				continue
			p.slots[i] = null
			for part in half.parts:
				var free: int = w._free_slot(p)
				if free < 0:
					w._drop_at(p.pos, part)
				else:
					p.slots[free] = part
			if w.points.has(p.name):
				w.points[p.name] += int(half.get("paid", 0))
	for st in w.S.stashes:
		var kept: Array = []
		for it in st.items:
			kept.append_array(it.parts if it.type == "unfinished" else [it])
		st.items = kept
	for g in w.S.ground.duplicate():
		if g.item.type == "unfinished":
			w.S.ground.erase(g)
			for part in g.item.parts:
				w._drop_at(g.pos, part)
